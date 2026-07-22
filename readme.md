# The Last Lighthouse

A cozy 3D game for mobile, built in Rust with the [Bevy](https://bevyengine.org)
engine. You are the keeper of the last lighthouse in space: ships that get
lost in the dark come to you for help.

**Read [`GAME_DESIGN.md`](GAME_DESIGN.md) first** — it holds the full vision:
the floor-by-floor lighthouse layout, the spacesuit/EVA gameplay, the core
loops, and the build order this repo follows.

## Current state — milestone 1 (greybox)

One walkable lighthouse floor (the craft room): a round greybox room with the
central ladder column, a doorway alcove, a workbench, crates, and warm
lighting. Third-person keeper capsule with:

- **Touch:** touch the left half of the screen for a virtual move joystick,
  drag on the right half to orbit the camera.
- **Desktop:** WASD / arrows to move, hold the left mouse button and drag to
  look.

## Run it

```sh
cargo run
```

Requires Rust (stable). On Linux you also need Bevy's usual system
dependencies (`libasound2-dev`, `libudev-dev` on Debian/Ubuntu). The first
build compiles Bevy and takes a few minutes; after that it's quick.

## Project layout

```
Cargo.toml       Bevy crate (lib + thin main, ready for Android/WASM targets later)
src/
  lib.rs         App setup and plugin/system wiring
  world.rs       Greybox floor geometry and lighting
  player.rs      Keeper capsule, movement, orbit camera
  input.rs       Touch joystick + look drag, keyboard/mouse fallbacks
  ui.rs          HUD text and the on-screen joystick visual
GAME_DESIGN.md   The design foundation for the whole game
```

Note: the repository still contains files from the Godot starter template it
began as (`project.godot`, `scenes/`, `addons/`, ...). The game itself is the
Bevy project above; the leftover template files can be removed once we're
sure nothing in them is still wanted.
