mod input;
mod player;
mod ui;
mod world;

use bevy::prelude::*;

pub fn run() {
    App::new()
        .insert_resource(ClearColor(Color::srgb(0.015, 0.015, 0.035)))
        .insert_resource(AmbientLight {
            color: Color::srgb(1.0, 0.88, 0.72),
            brightness: 90.0,
            ..default()
        })
        .add_plugins(DefaultPlugins.set(WindowPlugin {
            primary_window: Some(Window {
                title: "The Last Lighthouse".into(),
                fit_canvas_to_parent: true,
                ..default()
            }),
            ..default()
        }))
        .init_resource::<input::PlayerInput>()
        .init_resource::<input::TouchState>()
        .init_resource::<player::CameraOrbit>()
        .add_systems(Startup, (world::setup, player::setup, ui::setup))
        .add_systems(
            Update,
            (
                input::gather,
                player::movement,
                player::camera,
                ui::joystick,
            )
                .chain(),
        )
        .run();
}
