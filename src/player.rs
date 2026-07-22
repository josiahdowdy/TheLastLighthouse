//! The keeper (third-person capsule for now) and the orbit camera.
//!
//! Third person is deliberate: once the spacesuit model exists, seeing the
//! keeper float past the lamp is the game's signature shot. Movement is
//! camera-relative and the body turns to face travel direction.

use bevy::prelude::*;

use crate::input::PlayerInput;
use crate::world;

const SPEED: f32 = 3.5;
const CAMERA_DISTANCE: f32 = 4.0;
/// Camera orbit elevation limits (radians). Upper bound keeps the camera
/// under the ceiling at full distance.
const PITCH_RANGE: (f32, f32) = (-0.25, 0.42);

#[derive(Component)]
pub struct Player;

#[derive(Component)]
pub struct KeeperCamera;

#[derive(Resource)]
pub struct CameraOrbit {
    pub yaw: f32,
    pub pitch: f32,
}

impl Default for CameraOrbit {
    fn default() -> Self {
        Self { yaw: 0.0, pitch: 0.28 }
    }
}

pub fn setup(
    mut commands: Commands,
    mut meshes: ResMut<Assets<Mesh>>,
    mut materials: ResMut<Assets<StandardMaterial>>,
) {
    let suit = materials.add(StandardMaterial {
        base_color: Color::srgb(0.85, 0.86, 0.9),
        perceptual_roughness: 0.6,
        ..default()
    });
    let visor = materials.add(StandardMaterial {
        base_color: Color::srgb(0.95, 0.6, 0.2),
        emissive: LinearRgba::rgb(0.5, 0.25, 0.06),
        ..default()
    });

    commands
        .spawn((
            Player,
            Mesh3d(meshes.add(Capsule3d::new(0.35, 0.9))),
            MeshMaterial3d(suit),
            Transform::from_xyz(0.0, 0.8, 3.0),
        ))
        .with_children(|p| {
            // Visor marks which way the keeper is facing (-Z is forward).
            p.spawn((
                Mesh3d(meshes.add(Cuboid::new(0.3, 0.16, 0.12))),
                MeshMaterial3d(visor),
                Transform::from_xyz(0.0, 0.55, -0.3),
            ));
        });

    commands.spawn((
        KeeperCamera,
        Camera3d::default(),
        Transform::from_xyz(0.0, 2.6, 7.0).looking_at(Vec3::new(0.0, 1.5, 3.0), Vec3::Y),
    ));
}

pub fn movement(
    time: Res<Time>,
    input: Res<PlayerInput>,
    orbit: Res<CameraOrbit>,
    mut player: Query<&mut Transform, With<Player>>,
) {
    let dt = time.delta_secs();
    for mut tf in &mut player {
        // Camera sits at +yaw direction, so the view looks along its negation.
        let forward = Vec3::new(-orbit.yaw.sin(), 0.0, -orbit.yaw.cos());
        let right = forward.cross(Vec3::Y);
        let wish = right * input.move_dir.x + forward * input.move_dir.y;
        if wish.length_squared() < 1e-4 {
            continue;
        }

        let mut pos = tf.translation + wish * SPEED * dt;
        let mut flat = Vec2::new(pos.x, pos.z);
        let r = flat.length();
        if r > world::WALK_RADIUS_MAX {
            flat = flat / r * world::WALK_RADIUS_MAX;
        } else if r > 1e-4 && r < world::WALK_RADIUS_MIN {
            flat = flat / r * world::WALK_RADIUS_MIN;
        }
        pos.x = flat.x;
        pos.z = flat.y;
        tf.translation = pos;

        let target = Transform::default()
            .looking_to(wish.normalize(), Vec3::Y)
            .rotation;
        tf.rotation = tf.rotation.slerp(target, (dt * 12.0).min(1.0));
    }
}

pub fn camera(
    time: Res<Time>,
    input: Res<PlayerInput>,
    mut orbit: ResMut<CameraOrbit>,
    player: Query<&Transform, (With<Player>, Without<KeeperCamera>)>,
    mut cam: Query<&mut Transform, With<KeeperCamera>>,
) {
    orbit.yaw -= input.look_delta.x * 0.005;
    orbit.pitch = (orbit.pitch + input.look_delta.y * 0.004).clamp(PITCH_RANGE.0, PITCH_RANGE.1);

    let Some(ptf) = player.iter().next() else {
        return;
    };
    let target = ptf.translation + Vec3::new(0.0, 0.7, 0.0);

    let dir = Vec3::new(
        orbit.yaw.sin() * orbit.pitch.cos(),
        orbit.pitch.sin(),
        orbit.yaw.cos() * orbit.pitch.cos(),
    );
    let mut pos = target + dir * CAMERA_DISTANCE;

    // Keep the camera inside the room shell and between floor and ceiling.
    let flat = Vec2::new(pos.x, pos.z);
    if flat.length() > world::CAMERA_RADIUS_MAX {
        let f = flat.normalize() * world::CAMERA_RADIUS_MAX;
        pos.x = f.x;
        pos.z = f.y;
    }
    pos.y = pos.y.clamp(0.5, 3.1);

    let t = (time.delta_secs() * 10.0).min(1.0);
    for mut ctf in &mut cam {
        ctf.translation = ctf.translation.lerp(pos, t);
        ctf.look_at(target, Vec3::Y);
    }
}
