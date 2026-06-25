# Frostline Core Development Roadmap

## North Star

Build a Unity 6.5 PC single-player Yuan frontier colony-sim vertical slice fully produced by Codex: design, code, UI, simulation, art assets, tests, validation scripts, and evidence logs.

The first playable slice must feel closer to an engineering colony sandbox than a crisis-management screen:

- the player sees a side-view/cutaway tile base inside frozen earth;
- the player marks tiles for digging and places room/facility blueprints;
- workers visibly execute errands based on priority, skill, pathing, and needs;
- heat, breathable air, smoke, water/ice, items, and room layout create continuous problems;
- Yuan-dynasty northern frontier art direction is visible in buildings, clothing, tools, materials, and logistics.

Feature delivery rule: every gameplay system added in code must include matching visible assets or approved runtime placeholder assets in the same pass.

## Phase 0 - Production Foundation

Goal: make the project executable, inspectable, and Codex-driven.

Status: complete.

Delivered:

- Unity project root at `D:\codexgame`.
- Engine decision record.
- Art Bible.
- Evidence ledger.
- Unity `Assets`, `Packages`, and `ProjectSettings` structure.
- Former Godot prototype deprecated after Unity migration.

## Phase 1 - Direction Reset: Colony Sim

Goal: stop optimizing the old blizzard operations prototype and define the ONI-like core.

Codex outputs:

- Gameplay intro rewritten around tile digging, worker errands, heat, air, smoke, water, and production chains.
- Profession/tile-depth design added.
- Population/progression/SLG design added.
- GDD updated so external relay routes are secondary.
- Technical design updated with a planned grid simulation.
- Product slice updated around dig/build/priority/vent/assign-worker tools.
- Yuan art direction retained but remapped to engineering systems.

Acceptance:

- Docs clearly state that 80% of play time is internal base engineering.
- External transport/SLG is explicitly secondary.
- First playable acceptance requires workers, tiles, furnace heat, smoke, and ventilation.
- First playable acceptance now also requires professions, traits, population pressure, building upgrades, and tech progression.

Status: complete.

## Phase 2 - Grid Simulation Foundation

Goal: introduce the first real colony-sim loop under tests before replacing the visible scene.

Codex outputs:

- Unity C# grid simulation under `Assets/UnityProject/Scripts/`.
- Unity play-mode/edit-mode validation for grid behavior.
- Deterministic tile map: terrain, open space, floors, walls, doors, ladders.
- Basic pathfinding over walkable tiles.
- Errand queue: dig, haul, build.
- Workers with position, current errand, carried item, hunger/fatigue placeholder.
- Worker professions, skills, traits, and job priority table.
- Item stacks: coal, grain, timber, stone, tools.

Acceptance:

- A smoke test can mark dig/build orders and verify workers complete them.
- Workers cannot work through blocked paths.
- Profession and skill affect errand choice or completion speed.
- Items can be hauled to storage.
- All behavior is deterministic enough for repeatable tests.

Status: first smoke pass complete for dig/build/haul, professions, research, furnace upgrade/refuel, ventilation, and population event. Dedicated blocked-path tests and visible scene integration are still pending.

## Phase 3 - Atmosphere And Heat

Goal: make the base feel like a living engineering system.

Codex outputs:

- Per-tile temperature.
- Simplified breathable air and smoke values.
- Earth furnace: consumes coal, emits heat and smoke.
- Vent/flue tile: moves smoke toward outside/exhaust.
- Door/wall insulation effects.
- Overlay modes for heat, air, and smoke.

Acceptance:

- Furnace makes nearby rooms warmer.
- Smoke accumulates in enclosed rooms.
- Ventilation reduces smoke if connected to exhaust.
- Workers can fail or warn due to cold/smoke exposure.

## Phase 4 - Yuan Frontier Life Loop

Goal: turn engineering systems into a colony loop instead of a tech demo.

Codex outputs:

- Dormitory, kitchen, granary, workshop, latrine/dirty area.
- Food chain: grain -> cooking -> meals -> hunger recovery.
- Maintenance chain: timber/iron/tools -> repair facilities.
- Resident needs: hunger, rest, breath, temperature safety.
- Role priorities: digger, builder, hauler, furnace tender, cook, repairer.
- Population growth: refugees, relay-node migration, rescue candidates.
- Capacity model: beds, food, heat, breathable air, hygiene, medicine.
- Building upgrades: emergency -> stable -> efficient.
- Tech progression: firecraft, waterworks, civil engineering, agriculture/animal husbandry, medicine, mechanics, relay logistics.

Acceptance:

- A bad layout can fail through hunger, smoke, cold, or unreachable rooms.
- A good layout can run stably for a target cycle count.
- Accepting population beyond capacity can create a real failure chain.
- At least one tech unlock changes layout options.
- At least one building upgrade changes input/output/byproduct behavior.
- Failure explanation points to the dominant chain.

## Phase 5 - Yuan Art Pass 2

Goal: replace modern-industrial placeholders with a Chinese Yuan frontier identity.

Codex outputs:

- Cutaway tile art: frozen earth, rammed earth wall, timber floor, ladder, door.
- Facilities: earth furnace, flue, bellows, granary, kitchen, workshop, dormitory, water channel.
- Workers: artisan, hauler, furnace tender, medic, relay courier, cook.
- UI: tool palette, tile inspector, worker card, alert strip, overlay toggles.
- Concept boards: gameplay screen, workers, relay logistics, tile/facility sheet.

Acceptance:

- Scene reads as a Yuan northern relay settlement, not modern sci-fi.
- Workers and facilities are recognizable at gameplay scale.
- Art supports system readability before decoration.

## Phase 6 - External Relay Layer

Goal: add SLG-like relay logistics only after the internal base loop works.

Codex outputs:

- Small external route panel.
- Relay nodes that unlock special resources, animals, refugees, or tools.
- Weather/road events that modify delivery timing.
- No PvP, no alliance, no monetized timers.

Acceptance:

- External relay choices matter but do not replace base engineering.
- The player can ignore relay for short periods and still keep working inside the base.

## Phase 7 - Playable Vertical Slice

Goal: a 30-60 minute playable prototype loop.

Codex outputs:

- Scenario tuning.
- Save/load for scenario state.
- Tutorial prompts for first run.
- Balanced early-game tasks and failure cases.
- QA checklist and known issues.

Acceptance:

- New game can be played from initial dig orders to a stable settlement.
- Stable/fail evaluation is possible.
- The player has enough feedback to understand consequences.
- A tester can run the project using README instructions.

## Always Forbidden

- Online multiplayer.
- PvP, alliances, cross-server war, leaderboards.
- Gacha, VIP, IAP, paid speedups, stamina, ad monetization.
- Direct copying of reference game UI, names, characters, buildings, icons, or proprietary visual symbols.
- Unverifiable "looks done" claims without Unity validation evidence.
