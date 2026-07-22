# The Last Lighthouse — Game Design Foundation

A cozy 3D game for mobile, built with the Bevy engine. You are the keeper of
the last lighthouse in space. Ships that get lost in the dark come to you for
help — you keep the light burning, fix what's broken, grow what's needed, and
send travelers safely on their way.

## Engine & platform

- **Engine:** Bevy (Rust), 3D. Native mobile builds (Android + iOS) are the
  target; a WASM build is a nice-to-have for sharing previews in the browser
  (we already have a working Bevy→WASM pipeline in JojosArt to borrow from).
- **Note on this repo:** the current contents are a Godot starter template.
  The Bevy rewrite will replace it with a Cargo workspace once we start
  building; the template stays untouched until then.

## The Lighthouse — floor by floor

The tower is vertical, which is a gift on mobile: each floor is a small,
self-contained scene, loaded one at a time. Bottom to top:

| # | Floor | Purpose |
|---|-------|---------|
| 0 | **Foundation / anchor room** | The old machine that keeps the lighthouse from drifting. Mostly locked at first — the tower's mystery lives down here. |
| 1 | **Docking bay & airlock** | Where lost ships come in, and where the keeper suits up. The airlock is the doorway between walking-inside mode and floating-outside mode. Storage racks for salvage and supplies live here too. |
| 2 | **Bedroom / living quarters** | Sleep (save point), kitchen corner to cook what the greenhouse grows, personal touches. A spare bunk for rescued travelers who need a night's rest. |
| 3 | **Craft room** | Workbench for crafting tools, spare parts, and ship repairs. Pulls materials from storage and salvage. |
| 4 | **Greenhouse** | Food growing under grow-lights. Feeds the keeper — and hungry travelers. |
| 5 | **Star room (electrical & maintenance)** | The tower's heart: power, life support, and the **radio console** that picks up distress calls from lost ships. |
| 6 | **Lamp room** | Interior of the light itself — the great lens and its mechanism, which needs tending. |
| 6+ | **Gallery (top, outside)** | The catwalk around the lamp, open to the stars. Best view in the universe. Doubles as an EVA exit. |

## Outside — EVA

The keeper has a spacesuit and can leave through the airlock to float freely
around the lighthouse in zero-g:

- **Movement:** full 3D float with gentle thruster drift — slow and dreamy,
  not twitchy. Tether points on the hull for players who want safety.
- **Things to do out there:** repair hull damage and solar collectors,
  straighten the antenna array, catch drifting salvage/debris, and just
  float and take in the view.
- **The rock:** the lighthouse stands on a small asteroid — a walkable
  (magnetic-boots) exterior yard with the solar collectors, the antenna
  array, and the landing pad approach lights.

## Core gameplay loops

Every room above earns its place by serving one of these loops:

1. **Keep the light on** — power from the star room, lens upkeep in the lamp
   room, exterior repairs via EVA. If the light dims, ships get lost.
2. **Rescue loop** — a distress call crackles in on the radio → guide the
   ship in with the beacon → it docks in the bay → help them: repair their
   ship (craft room), feed them (greenhouse), let them rest (spare bunk) →
   they leave you salvage, rare materials, and stories.
3. **Homestead loop** — grow food, cook, craft upgrades, sleep, slowly make
   the tower yours.
4. **Mystery** — what is the anchor machine in the foundation? Why is this
   the *last* lighthouse? Unlocks slowly as the keeper repairs deeper levels.

## Areas deliberately added beyond the original four

The original floor list (bedroom, craft room, food growing, star room, top
light) was missing the rooms that make the fiction and the loops work:

- **Airlock + suit room** — without it there's no doorway between the two
  control modes (walking vs. floating), and nowhere for the suit to live.
- **Docking bay** — ships "come in for help," so they need somewhere to
  arrive; it's also the stage for every visitor moment.
- **Radio/comms console** (in the star room) — how the keeper *knows* a ship
  is lost before it appears.
- **Storage** (in the docking bay) — the pantry between salvage coming in
  and crafting/cooking going out.
- **Guest bunk** (in the bedroom) — gives rescued travelers somewhere to be,
  which is where character stories happen.
- **Lamp room vs. gallery split** — an interior lens room to maintain, and
  an exterior catwalk to stand on; one becomes gameplay, the other becomes
  the game's signature vista.
- **Foundation/anchor room** — a bottom floor that answers "why doesn't the
  lighthouse drift?" and holds the long-term mystery.

## Technical foundation (decisions to make early)

- **Camera:** third-person is recommended — the keeper *in his spacesuit*
  floating past the lamp is the money shot, and it reads better on a small
  touchscreen. First-person is a fallback we've already proven in the
  JojosArt gallery.
- **Controls (touch):** left virtual joystick to move, right half-screen
  drag to look — the exact scheme already built and tuned in JojosArt.
  EVA mode adds rise/fall buttons on the right.
- **Scene structure:** one floor = one Bevy state/scene, connected by a
  central ladder/lift. Only the current floor's meshes and lights are
  loaded — the main mobile performance lever.
- **Art direction for mobile:** low-poly, chunky shapes, few materials,
  simple lighting (one warm interior light per floor, cool starlight
  outside). Shadows desktop-only, as in the JojosArt gallery.
- **Gravity trick:** interiors use normal character-controller gravity; the
  EVA state swaps to a free-float controller. The airlock is the explicit
  hand-off point between the two, so neither controller needs to handle the
  other's rules.

## Suggested build order

1. **Skeleton** — Bevy app booting on desktop + Android, touch joystick +
   look controls, one greybox floor to walk around.
2. **The tower** — all floors greyboxed, ladder/lift transitions, floor
   streaming.
3. **EVA** — airlock state switch, float controller, the exterior hull and
   rock, magnetic-boots yard.
4. **First rescue** — one scripted ship: distress call, docking, a simple
   repair-and-feed quest, farewell.
5. **Loops** — power/food/crafting resources connecting the floors.
6. **Polish & mystery** — foundation room, story beats, sound, save system.
