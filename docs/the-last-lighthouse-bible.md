# The Last Lighthouse — Project Bible

*A cozy ritual sim meets narrative descent. A keeper tends a dying star at the edge of the void.*

> For the fully illustrated version of the art direction — color swatches, hand-drawn props, the creature sheet, and the porthole-seam diagrams — see [`art-bible.html`](./art-bible.html) / [`art-bible.pdf`](./art-bible.pdf). This document condenses that material into text/tables and adds the project status, implementation log, and roadmap.

---

## 1. Vision & Art Direction

### The One Rule

> **Everything is drawn by a hand that believes.** No clean vectors, no perfect circles — every line should look like it was inked while praying. Wobble is sacred. The dot-grid sketchbook paper is the literal substrate of the Lighthouse: the player is moving *through the keeper's notebook.*

The style has a name: **"Devotional Doodle Sci-Fi"** — three forces held in tension:

| Pillar | Description |
|---|---|
| **Devotional** | Text woven into bodies and walls. Scripture as architecture. The reverent wobble of a hand-drawn line. Illuminated-manuscript energy. |
| **Doodle** | Organic creatures, flowing ink, things half-organism half-object. Spirals, hatching, faces emerging from forms. Loose, alive, unpolished. |
| **Sci-Fi** | A lighthouse-ship in deep void. Containment lattices, signal desks, failing reactors — rendered through the doodle hand, never slick. |

### Master Color Script

The palette **drains** as the star dies, across five acts:

| Act | Star Red | Gold | Amber/Rust | Void Blue | Spirit Pink | Growth Green | Paper |
|---|---|---|---|---|---|---|---|
| **Act 1** — the star is bright | `#c03030` | `#e8a030` | `#c4622d` | `#4a7fa8` | `#d4607a` | `#5a8a3a` | `#f4f1e8` |
| **Act 3** — the star is dimming | `#8a2828` | `#a8782a` | `#8a5030` | `#345a78` | `#9a5060` | `#4a6a32` | `#e0dccf` (grey) |
| **Act 5** — near darkness | `#3a1410` (embers) | `#5a4420` (ash) | — | `#1a2838` (black-blue) | — | — | `#0a0810` (void); the star (`#c8922a`) is **the only glow left** |

By Act 5, color returns only as *light* — everything else has gone to ash and void.

### Environment & Diegetic UI

- Rooms are decaying drawings: the same plate is re-rendered across all 5 acts as the ink fades, the paper yellows/greys, and warmth drains out of every fill.
- **There is no HUD.** All information is diegetic — gauges, dials, and meters are physical objects in the world (the star's own brightness, dots on a page, a needle on a desk), never a floating UI layer.
- Hand-drawn props are the keeper's tools — rendered in the same "living line" style as everything else, never separate icon art.

### The 2D/3D Porthole Seam

**Recommendation: mostly 2D, with 3D reserved as a special effect** in exactly two places:

1. **The void outside the porthole** — sparse 3D starfields and ship silhouettes, deliberately minimal and ink-outlined so they don't clash with the 2D interior.
2. **The star itself** — a real-time shader/3D glow lighting the 2D rooms dynamically. The one truly dimensional thing in a drawn world: thematically, the divine is the only thing with true depth; everything else is the keeper's drawing of it.

This keeps the art budget sane, plays to a hand-drawn strength, runs well on phones, and makes the rare 3D moments (the star, the void) genuinely strike by contrast.

### Production Technique Notes

| Technique | Notes |
|---|---|
| **Living line** | Draw each line 2–3 times with slight variation, cycle at ~6fps under everything → "boiling line" look. Cheap, iconic. |
| **Spine for figures, boil for backgrounds** | Characters use Spine skeletal rigs; backgrounds use the boiling-line loop. Both share the wobbling ink contour. |
| **Color outside the lines** | Crayon/marker fills bleed past the ink — draw color on a separate offset/feathered layer, multiplied under the line. Never a fill-bucket. |
| **Paper is a character** | Dot-grid texture shows through everything at low opacity; spiral binding visible at screen edges in menus. |

### Entity Roster

| Entity | Role |
|---|---|
| **The Breath** | The keeper (and all prior keepers). Streaming-line figure; vertical-flow bones so the body ripples like smoke. |
| **The Crowned Heart** | Appears at moments of choice. "Before you can repair your relationship with others, repair it with yourself." A guardian of the quarters. |
| **The Watcher** | Heart-eyed owl creature in the rafters of the quarters. Does nothing but watch with love; reacts visibly to the keeper's dissolution. |
| **The Burning Tree** | Grows in the grow-bed if tended faithfully across the whole game. Burns without being consumed — a Mosaic image. |
| **The Weeping Guide** | The keeper before you, who finished dissolving. Lives in the Star Chamber. Weeps flowers, speaks only in the player's own sketchbook lines. |
| **The Star Itself** | The heart of the game. Has moods, dims, whispers in the Star Chamber. Not a metaphor for the divine — in the Eckhartian sense, it *is*. |

---

## 2. Mechanics Catalog

The genre: **"cozy ritual sim meets narrative descent."** A loop of daily labor that is secretly spiritual practice. Every system draws from one shared resource — **the star's light** — so each mechanic is satisfying on its own *and* feeds the central tension: the star is always dying, and you cannot run everything.

| Mechanic | Summary | Fun | Effort | Priority |
|---|---|---|---|---|
| **Rewiring the Lighthouse** | Route the star's limited energy through a living circuit board to the lens, engine, grow-lights, radio. A spatial logic puzzle that is also a values puzzle. | ●●●●● | ●●●○○ | Core |
| **The Radio Desk** | Tune through static to find ship signals, old recordings, or the star learning to speak. Transmitting is prayer — you open a channel and become quiet. | ●●●●○ | ●●○○○ | Core |
| **Tending the Star (the Ritual)** | The sacred core loop: a slow rhythmic touch ceremony, "breathing" with the star. Must feel reverent, never gamey — no fail-buzzer, just light that holds or flickers. | ●●●●○ | ●●●○○ | Core |
| **Reading the Walls** | Environmental lore-hunting; tap/hold inscriptions, some hidden until the star flares or dims. Meaning shifts with dissolution stage — same words re-highlight differently by Act 5. | ●●●○○ | ●●○○○ | Core |
| **Growing Food (Hydro-Garden)** | Plant/water/harvest a star-lit garden. As the keeper dissolves they need less food, until the garden grows for guests instead. The Burning Tree can grow here. | ●●●●○ | ●●●○○ | Secondary |
| **Studying the Codices** | A skill tree of contemplative insight (apophasis, kenosis, theosis) rather than combat stats. Costs reading-lamp power — wisdom costs the same resource as everything else. | ●●●○○ | ●●○○○ | Secondary |
| **Caring for Guests** | Stranded passengers live in the Lighthouse; feed them, talk, give them a bunk. The empty monastery slowly becomes a family. | ●●●●○ | ●●●●○ | Secondary |
| **The Keeper's Journal** | A sketchbook the keeper draws into after events, generated from a library of recurring motifs. Doubles as the save system and the emotional record of the dissolution arc. | ●●●●● | ●●●●○ | Stretch / signature |

---

## 3. Project Status

**Engine/stack:** Godot 4.2.1, GDScript. Built on the `ggt-core` scene-management addon (autoloaded `Game`, `Scenes`, `Utils`, `Transitions`) plus `ggt-debug-shortcuts`.

**Existing infrastructure (from the template, prior to this work):**
- Scene transition system (`Game.change_scene_to_file(path, params)` → fade transition → calls `pre_start(params)` then `start()` on the new scene).
- Custom theme (`resources/theme/theme-main.tres`), 2D stretch/expand window config.
- Menu scene (`scenes/menu/`) with Play/Exit buttons, gamepad focus handling, web-export awareness (hides Exit on HTML5).
- Debug shortcuts: restart game, pause/unpause, quit (R/P/Q keys).

**What this session added:** the first real gameplay systems — the shared power/energy economy and three playable scenes (see Implementation Log below). The project name in `project.godot` was updated from the template default to **"The Last Lighthouse,"** and the menu's Play button now launches into the Lighthouse hub instead of a template test scene.

---

## 4. Implementation Log

### Autoloads (`autoloads/`)

**`power_grid.gd` — `PowerGrid`**
The power allocation system. Each system has a fixed draw cost:

```
SYSTEM_COSTS = {
  "lens": 0.30, "radio": 0.15, "grow_lights": 0.20,
  "reading_lamp": 0.10, "quarters": 0.15
}
```

Tracks which systems are powered on, enforces a capacity ceiling (trimming the oldest/lowest-priority systems off when total draw exceeds capacity via `_trim_to_capacity()`), and exposes `toggle(system_id)`, `can_afford(system_id)`, `get_total_draw()`, `get_all_states()`. Emits `power_changed(system_id, is_powered)`.

**`star_energy.gd` — `StarEnergy`**
The dying-star global clock. `energy` runs 1.0 → 0.0, draining each frame at `BASE_DRAIN_RATE = 0.0006`, scaled up by how much of `PowerGrid`'s total draw is active. `act` (1–5) advances as energy crosses `ACT_THRESHOLDS = [0.80, 0.60, 0.35, 0.15]`, each with a name via `get_act_name()` ("The Star Is Bright" → "The Star Dims" → "The Long Cooling" → "Near Darkness" → "The Dark"). `tend(amount)` restores energy (used by the Star Chamber ritual). Emits `energy_changed`, `act_changed`, `star_died`.

**`keeper.gd` — `Keeper`**
Tracks the keeper's own state, derived from the star. `dissolution = 1.0 - StarEnergy.energy`. `hunger` rises at `HUNGER_RATE = 0.00018`/frame, eased 30% when `PowerGrid.is_powered("quarters")`. `eat(nutrition)` reduces hunger. `get_opacity()` interpolates 1.0 → 0.45 as dissolution increases (used to visually fade the keeper sprite). Emits `dissolution_changed`, `keeper_transcended`.

### Scenes (`scenes/`)

**`lighthouse/`** — the hub / room selector. A single hand-drawn `Node2D` (no child UI nodes — everything in `_draw()`), showing a seeded star field background, the title, the current act name, an energy bar, and a list of rooms with power-dot indicators. Two rooms are wired to real scenes (Star Chamber, Power Routing / Lens Room); the rest (Radio, Garden, Quarters, Archive) are stubbed as "— soon" until built.

**`star_chamber/`** — the tending ritual. A breathing star (period oscillates between `BREATH_BASE_PERIOD = 2.4s` and `BREATH_SLOW_PERIOD = 3.8s`); tapping near the star inside the breath window (`TAP_WINDOW_LOW`–`HIGH`, 0.28–0.72 of the cycle) calls `StarEnergy.tend(0.003)` and triggers a glow burst. Energy is shown only as ten dots, never a number, per the "no HUD, no numbers" diegetic principle. Eight rotating inscriptions fade in/out every 9 seconds ("breathe with it," "the light shineth in darkness," "you are the pipe, not the source").

**`power_routing/`** — the Lens Room circuit puzzle. Five system nodes (lens, radio, grow_lights, reading_lamp, quarters) arranged radially around a central star node, connected by animated wires with traveling energy dots. Tapping a node calls `PowerGrid.toggle(system_id)`. Header shows current draw % vs. capacity %.

All three scenes follow the same pattern: a root `Node2D` with a minimal `.tscn` (just the node + script + UID) and the entire visual presentation built in GDScript via `_draw()`/`queue_redraw()`, with touch/mouse hit-testing in `_input()`. This keeps everything hand-drawable and avoids hand-authoring complex scene trees on a touch device (Xogot).

---

## 5. Roadmap / Next Steps

**Remaining mechanics (per the catalog above):**
- **Radio Desk** scene — frequency-dial tuning, ship distress calls, dead-keeper recordings, the "prayer transmission" mechanic.
- **Hydro-Garden** scene — plant/water/harvest loop, the Burning Tree as a long-term tended reward.
- **Quarters** scene — guest care (feeding, talking, bunking pilgrims), home for the Crowned Heart and the Watcher.
- **Archive** scene — collected wall inscriptions from "Reading the Walls," re-highlighted per dissolution stage.
- **Keeper's Journal** — the stretch/signature mechanic: auto-generated sketchbook pages after events, doubling as the save system.
- **Codex/study system** — the contemplative skill tree (apophasis, kenosis, theosis) costing reading-lamp power.

**Art & tech:**
- The global **color-grade LUT / shader** that drains the palette across the 5 acts (per the Master Color Script) — currently the scenes use static colors; this should become a `StarEnergy.act`-driven shader applied across rooms.
- The "living line" boiling-ink animation technique for backgrounds; Spine rigs for the keeper and creatures.
- The 3D porthole-seam effect (starfield + the star itself as the one dimensional object in a 2D world).
- Entity implementation: the Watcher, the Weeping Guide, the Burning Tree, the Crowned Heart — currently only described, not yet built as in-scene objects/encounters.

**Audio:** none implemented yet — ambient void/star hum, breathing-ritual audio cues, and radio static/voices are all open.

**Production:** actual hand-drawn art assets (rooms, props, creatures) still need to replace the current procedural `_draw()` placeholder visuals in the three built scenes.
