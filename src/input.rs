//! Unifies touch (virtual joystick + look drag) and desktop (WASD + mouse
//! drag) into one `PlayerInput` resource the rest of the game reads.
//!
//! Touch scheme, same as the JojosArt overlays: a touch starting on the left
//! half of the screen becomes the move stick (origin = where the finger
//! landed), a touch starting on the right half drags the camera.

use bevy::input::mouse::MouseMotion;
use bevy::prelude::*;
use bevy::window::PrimaryWindow;

/// Logical-pixel radius at which the virtual stick reports full deflection.
pub const STICK_RADIUS: f32 = 60.0;

#[derive(Resource, Default)]
pub struct PlayerInput {
    /// x = right, y = forward, camera-relative, length <= 1 (analog).
    pub move_dir: Vec2,
    /// Look drag in logical pixels this frame.
    pub look_delta: Vec2,
}

#[derive(Resource, Default)]
pub struct TouchState {
    pub move_id: Option<u64>,
    pub move_origin: Vec2,
    pub look_id: Option<u64>,
}

pub fn gather(
    touches: Res<Touches>,
    keys: Res<ButtonInput<KeyCode>>,
    mouse: Res<ButtonInput<MouseButton>>,
    mut motion: EventReader<MouseMotion>,
    window: Query<&Window, With<PrimaryWindow>>,
    mut state: ResMut<TouchState>,
    mut input: ResMut<PlayerInput>,
) {
    input.move_dir = Vec2::ZERO;
    input.look_delta = Vec2::ZERO;

    let half_width = window
        .iter()
        .next()
        .map(|w| w.width() * 0.5)
        .unwrap_or(400.0);

    // Assign new touches to a role based on which half they started in.
    for t in touches.iter_just_pressed() {
        if t.position().x < half_width && state.move_id.is_none() {
            state.move_id = Some(t.id());
            state.move_origin = t.position();
        } else if state.look_id.is_none() {
            state.look_id = Some(t.id());
        }
    }
    for t in touches.iter_just_released().chain(touches.iter_just_canceled()) {
        if state.move_id == Some(t.id()) {
            state.move_id = None;
        }
        if state.look_id == Some(t.id()) {
            state.look_id = None;
        }
    }
    // Defensive cleanup in case a release event was missed.
    if let Some(id) = state.move_id {
        if touches.get_pressed(id).is_none() {
            state.move_id = None;
        }
    }
    if let Some(id) = state.look_id {
        if touches.get_pressed(id).is_none() {
            state.look_id = None;
        }
    }

    if let Some(t) = state.move_id.and_then(|id| touches.get_pressed(id)) {
        let v = (t.position() - state.move_origin) / STICK_RADIUS;
        let v = v.clamp_length_max(1.0);
        // Screen y grows downward; stick-up means forward.
        input.move_dir += Vec2::new(v.x, -v.y);
    }
    if let Some(t) = state.look_id.and_then(|id| touches.get_pressed(id)) {
        input.look_delta += t.delta();
    }

    // Desktop fallbacks.
    let mut kb = Vec2::ZERO;
    if keys.pressed(KeyCode::KeyW) || keys.pressed(KeyCode::ArrowUp) {
        kb.y += 1.0;
    }
    if keys.pressed(KeyCode::KeyS) || keys.pressed(KeyCode::ArrowDown) {
        kb.y -= 1.0;
    }
    if keys.pressed(KeyCode::KeyD) || keys.pressed(KeyCode::ArrowRight) {
        kb.x += 1.0;
    }
    if keys.pressed(KeyCode::KeyA) || keys.pressed(KeyCode::ArrowLeft) {
        kb.x -= 1.0;
    }
    if kb != Vec2::ZERO {
        input.move_dir += kb.normalize();
    }

    if mouse.pressed(MouseButton::Left) {
        for ev in motion.read() {
            input.look_delta += ev.delta;
        }
    } else {
        motion.clear();
    }

    input.move_dir = input.move_dir.clamp_length_max(1.0);
}
