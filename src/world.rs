//! Greybox of one lighthouse floor: the craft room (floor 3 in the design
//! doc). A round room — the tower is a cylinder — with a central ladder
//! column, a doorway alcove for the future stairwell, a workbench, and a
//! few crates. All primitive meshes, no external assets, mobile-friendly
//! lighting (no shadows).

use bevy::prelude::*;
use std::f32::consts::TAU;

/// Wall ring centerline radius.
const WALL_RADIUS: f32 = 6.75;
const WALL_HEIGHT: f32 = 3.5;
const WALL_SEGMENTS: usize = 20;

/// How far the player capsule may wander (wall minus capsule radius).
pub const WALK_RADIUS_MAX: f32 = 6.2;
/// Keep-out around the central ladder column.
pub const WALK_RADIUS_MIN: f32 = 0.95;
/// Orbit camera clamp so it doesn't leave the room.
pub const CAMERA_RADIUS_MAX: f32 = 6.3;

pub fn setup(
    mut commands: Commands,
    mut meshes: ResMut<Assets<Mesh>>,
    mut materials: ResMut<Assets<StandardMaterial>>,
) {
    let floor_mat = materials.add(StandardMaterial {
        base_color: Color::srgb(0.34, 0.29, 0.25),
        perceptual_roughness: 0.95,
        ..default()
    });
    let ceiling_mat = materials.add(StandardMaterial {
        base_color: Color::srgb(0.26, 0.24, 0.23),
        perceptual_roughness: 0.95,
        ..default()
    });
    let wall_mat = materials.add(StandardMaterial {
        base_color: Color::srgb(0.43, 0.39, 0.34),
        perceptual_roughness: 0.9,
        ..default()
    });
    let door_mat = materials.add(StandardMaterial {
        base_color: Color::srgb(0.16, 0.15, 0.17),
        perceptual_roughness: 0.8,
        ..default()
    });
    let column_mat = materials.add(StandardMaterial {
        base_color: Color::srgb(0.5, 0.42, 0.3),
        perceptual_roughness: 0.7,
        ..default()
    });
    let bench_mat = materials.add(StandardMaterial {
        base_color: Color::srgb(0.45, 0.33, 0.2),
        perceptual_roughness: 0.85,
        ..default()
    });
    let crate_mat = materials.add(StandardMaterial {
        base_color: Color::srgb(0.36, 0.38, 0.42),
        perceptual_roughness: 0.85,
        ..default()
    });

    // Floor and ceiling disks.
    commands.spawn((
        Mesh3d(meshes.add(Cylinder::new(7.0, 0.2))),
        MeshMaterial3d(floor_mat),
        Transform::from_xyz(0.0, -0.1, 0.0),
    ));
    commands.spawn((
        Mesh3d(meshes.add(Cylinder::new(7.0, 0.2))),
        MeshMaterial3d(ceiling_mat),
        Transform::from_xyz(0.0, WALL_HEIGHT + 0.1, 0.0),
    ));

    // Wall ring: overlapping box segments. Segment 0 (at +Z) is the dark
    // doorway alcove where the stairwell will connect floors later.
    let seg_mesh = meshes.add(Cuboid::new(2.25, WALL_HEIGHT, 0.3));
    for i in 0..WALL_SEGMENTS {
        let a = i as f32 / WALL_SEGMENTS as f32 * TAU;
        let mat = if i == 0 { &door_mat } else { &wall_mat };
        let mut tf = Transform::from_xyz(
            a.sin() * WALL_RADIUS,
            WALL_HEIGHT * 0.5,
            a.cos() * WALL_RADIUS,
        );
        tf.rotate_y(a);
        commands.spawn((Mesh3d(seg_mesh.clone()), MeshMaterial3d(mat.clone()), tf));
    }

    // Central column: the ladder shaft running through every floor.
    commands.spawn((
        Mesh3d(meshes.add(Cylinder::new(0.55, WALL_HEIGHT + 0.2))),
        MeshMaterial3d(column_mat),
        Transform::from_xyz(0.0, WALL_HEIGHT * 0.5, 0.0),
    ));

    // Workbench against the wall.
    let bench_angle = 4.2_f32;
    let mut bench_tf = Transform::from_xyz(
        bench_angle.sin() * 5.6,
        0.45,
        bench_angle.cos() * 5.6,
    );
    bench_tf.rotate_y(bench_angle);
    commands.spawn((
        Mesh3d(meshes.add(Cuboid::new(1.8, 0.9, 0.7))),
        MeshMaterial3d(bench_mat),
        bench_tf,
    ));

    // A few supply crates.
    let crate_mesh = meshes.add(Cuboid::new(0.65, 0.65, 0.65));
    for (x, y, z, spin) in [
        (2.4, 0.325, -4.6, 0.3),
        (3.1, 0.325, -4.2, 0.9),
        (2.7, 0.975, -4.45, 0.1),
    ] {
        let mut tf = Transform::from_xyz(x, y, z);
        tf.rotate_y(spin);
        commands.spawn((Mesh3d(crate_mesh.clone()), MeshMaterial3d(crate_mat.clone()), tf));
    }

    // Warm main light plus a cool fill; shadows stay off for mobile.
    commands.spawn((
        PointLight {
            color: Color::srgb(1.0, 0.85, 0.65),
            intensity: 600_000.0,
            range: 22.0,
            shadows_enabled: false,
            ..default()
        },
        Transform::from_xyz(2.0, 3.0, 1.0),
    ));
    commands.spawn((
        PointLight {
            color: Color::srgb(0.7, 0.8, 1.0),
            intensity: 220_000.0,
            range: 18.0,
            shadows_enabled: false,
            ..default()
        },
        Transform::from_xyz(-2.5, 2.6, -1.5),
    ));
}
