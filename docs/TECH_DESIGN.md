# Frostline Core Technical Design

## Technical Goal

Create a Unity 6.5 PC prototype with a deterministic, inspectable simulation core. v1 is a simplified side-view tile colony sim: visible cells, worker errands, heat, breathable air, smoke, water/ice, resources, pathing, professions, population pressure, building upgrades, and tech unlocks.

## Architecture

- `Assets/UnityProject/Scripts/Simulation/`: authoritative C# simulation for tiles, workers, errands, resources, heat, air, smoke, water, buildings, population, and tech.
- `Assets/UnityProject/Scripts/Presentation/`: side-view map renderer, worker visual controller, building visual controller, overlays, and effects.
- `Assets/UnityProject/Scripts/UI/`: Chinese HUD, tool palette, colony overview, task queue, profession roster, alerts, event log, and hover tooltip.
- `Assets/UnityProject/Scenes/`: playable Unity scenes.
- `Assets/UnityProject/Art/`: Unity-ready art imported from generated asset sheets and final approved assets.
- `tools/`: local asset preparation and validation helpers.

## Simulation Rules

- Fixed prototype step: one tick per manual step or autoplay interval.
- UI and rendering do not own authoritative state.
- Target update order: errands -> worker movement -> building operation -> item transfer -> heat diffusion -> air/smoke diffusion -> water/ice update -> needs/failure checks.
- Every critical state change records a short Chinese event entry for player-facing diagnostics.

## Data Model Sketch

- Tile: terrain type, solid/open, floor/wall/door/ladder, temperature, air amount, smoke amount, water/ice amount, item stack, building id, hidden event id.
- Worker: position, task, profession, skill, hunger, fatigue, body temperature, breath state, inventory, traits.
- Profession: job permissions, task priorities, speed multipliers, accident modifiers, environment tolerance.
- Trait: positive/negative modifiers affecting work speed, needs, safety, morale, and task eligibility.
- Errand: type, target tile, priority, required skill, reserved worker.
- Building: type, level, inputs, outputs, byproducts, operating worker, maintenance state, upgrade requirements.
- Resource: coal, grain, timber, stone, tools, medicine, clean water, dirty water, ice.
- Tech: branch, tier, unlock requirements, unlocked buildings/actions/modifiers.
- Population event: trigger requirements, candidate workers, resource demands, accept/delay/reject consequences.
- External route: secondary later system for relay logistics and special resources.

## Performance Target

- First Unity slice: 48 x 28 visible tile map.
- Expansion target: 80 x 45 tile map.
- Start with 8 workers, later scale to 20 workers.
- 200 active errands without visible frame drops.
- Pause/manual step/autoplay controls.
- Save/load comes after the first interactive Unity loop is stable.

## Verification

- Unity opens `D:\codexgame` without creating a nested project.
- First scene enters Play Mode without compile errors.
- Edit-mode tests cover simulation determinism: dig, build, haul, furnace heat, smoke accumulation, vent clearing, tech unlock, building upgrade, and population capacity.
- Play-mode smoke verifies the scene renders a side-view base with Chinese HUD and interactive tools.
- Manual QA screenshots are recorded in `docs/EVIDENCE_LEDGER.md`.

## Implementation Boundary

Do not implement exact real-world gas/liquid physics, multiplayer, monetization, or online services during v1. The tile sim should be simplified, readable, deterministic, and fun rather than physically exact.
