//! Touch HUD: title/hint text and the virtual joystick that appears under
//! the finger while the left-half move touch is held.

use bevy::prelude::*;

use crate::input::{TouchState, STICK_RADIUS};

const KNOB_RADIUS: f32 = 22.0;

#[derive(Component)]
pub struct StickBase;

#[derive(Component)]
pub struct StickKnob;

pub fn setup(mut commands: Commands) {
    commands.spawn((
        Text::new("THE LAST LIGHTHOUSE — greybox: craft room floor"),
        TextFont {
            font_size: 15.0,
            ..default()
        },
        TextColor(Color::srgba(1.0, 0.9, 0.75, 0.85)),
        Node {
            position_type: PositionType::Absolute,
            left: Val::Px(12.0),
            top: Val::Px(10.0),
            ..default()
        },
    ));
    commands.spawn((
        Text::new("left: move · right: drag to look  (desktop: WASD + hold mouse)"),
        TextFont {
            font_size: 12.0,
            ..default()
        },
        TextColor(Color::srgba(1.0, 1.0, 1.0, 0.45)),
        Node {
            position_type: PositionType::Absolute,
            left: Val::Px(12.0),
            top: Val::Px(32.0),
            ..default()
        },
    ));

    commands.spawn((
        StickBase,
        Node {
            position_type: PositionType::Absolute,
            width: Val::Px(STICK_RADIUS * 2.0),
            height: Val::Px(STICK_RADIUS * 2.0),
            ..default()
        },
        BackgroundColor(Color::srgba(1.0, 1.0, 1.0, 0.06)),
        BorderRadius::MAX,
        Visibility::Hidden,
    ));
    commands.spawn((
        StickKnob,
        Node {
            position_type: PositionType::Absolute,
            width: Val::Px(KNOB_RADIUS * 2.0),
            height: Val::Px(KNOB_RADIUS * 2.0),
            ..default()
        },
        BackgroundColor(Color::srgba(1.0, 1.0, 1.0, 0.18)),
        BorderRadius::MAX,
        Visibility::Hidden,
    ));
}

pub fn joystick(
    state: Res<TouchState>,
    touches: Res<Touches>,
    mut base: Query<(&mut Node, &mut Visibility), (With<StickBase>, Without<StickKnob>)>,
    mut knob: Query<(&mut Node, &mut Visibility), (With<StickKnob>, Without<StickBase>)>,
) {
    let active = state
        .move_id
        .and_then(|id| touches.get_pressed(id))
        .map(|t| (state.move_origin, t.position()));

    for (mut node, mut vis) in &mut base {
        match active {
            Some((origin, _)) => {
                *vis = Visibility::Visible;
                node.left = Val::Px(origin.x - STICK_RADIUS);
                node.top = Val::Px(origin.y - STICK_RADIUS);
            }
            None => *vis = Visibility::Hidden,
        }
    }
    for (mut node, mut vis) in &mut knob {
        match active {
            Some((origin, pos)) => {
                let d = (pos - origin).clamp_length_max(STICK_RADIUS);
                *vis = Visibility::Visible;
                node.left = Val::Px(origin.x + d.x - KNOB_RADIUS);
                node.top = Val::Px(origin.y + d.y - KNOB_RADIUS);
            }
            None => *vis = Visibility::Hidden,
        }
    }
}
