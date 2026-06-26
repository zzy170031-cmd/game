# Frostline Core Evidence Ledger

Use this file to record every meaningful implementation, verification, and review step.

## Current Status

- Active engine: Unity 6.5 `6000.5.1f1`.
- Unity Personal license is active and the project root is `D:\codexgame`.
- Active scene: `Assets/UnityProject/Scenes/FrostlinePlayable.unity`.
- The earlier Godot prototype is legacy evidence only and is not the production runtime.
- Active design target is a Yuan frontier tile-based colony sim inspired by engineering colony sandboxes.
- Current Unity playable slice verifies Chinese-only UI, side-view grid digging/building, professions, heat/smoke/air pressure, population/resource counters, and hidden tile events.
- Current visible main page uses hand-painted Yuan frontier runtime sprites, period-appropriate props, and a side-view room dressing layer.

## Entry Template

### YYYY-MM-DD HH:mm - <short title>

- Owner:
- Gate: G0 / G1 / G2 / G3 / G4 / G5
- Changed:
- Verification:
- Result: pass / conditional / fail
- Evidence:
- Risks:
- Temporary artifacts: keep / cleanup / none
- Next gate:

## Acceptance Checklist

- [x] Godot project imports in headless mode.
- [x] Godot smoke test runs the prototype simulation.
- [x] Tile map supports dig/build/haul orders.
- [x] Workers can perform at least dig, haul, and build jobs.
- [ ] Worker pathing respects blocked/unreachable tiles.
- [x] Furnace consumes coal and produces heat.
- [x] Furnace or fire source produces smoke/stale air.
- [x] Vent/flue system can reduce smoke in enclosed rooms.
- [x] Temperature changes over time per tile or room.
- [ ] Breathable-air or smoke danger can affect workers.
- [ ] Failure explanation UI identifies the main collapse chain.
- [x] Art assets pass Art QA.

### 2026-06-25 22:40 - Unity playable art pass and historical asset guardrails

- Owner: Codex
- Gate: G1
- Changed: Added the Unity `FrostlinePlayable` scene, runtime IMGUI playable slice, editor bootstrap, Yuan frontier runtime sprite sheets, split active assets, Chinese-only playable HUD, historical asset rules, rewritten art prompt template, and current runtime asset board.
- Verification: Unity batchmode compile/import passed; command-line scene bootstrap opened `Assets/UnityProject/Scenes/FrostlinePlayable.unity`; visible Unity editor entered Play mode; `Logs/Editor.log` showed `Frostline playable scene entered play mode`; keyword scan found modern terms only in explicit forbidden-rule lines.
- Result: conditional
- Evidence: `Assets/UnityProject/Scripts/Runtime/FrostlinePlayableSlice.cs`, `Assets/UnityProject/Scenes/FrostlinePlayable.unity`, `art/concepts/yuan_runtime_asset_board.png`, `art/concepts/yuan_playable_visual_target.png`, `art/generated/historical_runtime_assets_preview.png`, `docs/HISTORICAL_ASSET_RULES.md`, `Assets/ASSET_MANIFEST.md`.
- Risks: Current running page is still an IMGUI playable slice; the next visual quality gate should move rendering to SpriteRenderer/Canvas or UI Toolkit for smoother motion, stronger scaling, and less editor-like layout.
- Temporary artifacts: local screenshots/logs under `builds/` are ignored.
- Next gate: convert the playable page from IMGUI prototype to production-style Unity scene rendering and build a Windows development executable.

### 2026-06-25 16:32 - Unity editor installed

- Owner: Codex
- Gate: G0
- Changed: Installed Unity 6000.5.0f1 with winget and updated ProjectVersion/README/TECH_DESIGN.
- Verification: winget list --id Unity.Unity.6000 returned Unity 6000.5.0f1.
- Result: conditional
- Evidence: Unity installed under C:\Program Files\Unity 6000.5.0f1; Unity Hub was not installed because hash verification failed.
- Risks: Unity project has not yet been opened in batchmode.
- Temporary artifacts: none
- Next gate: run Unity batchmode project import/compile validation.


### 2026-06-25 16:39 - Unity batchmode blocked by license

- Owner: Codex
- Gate: G0
- Changed: Ran Unity 6000.5.0f1 batchmode against D:\codexgame and captured builds/unity-import.log.
- Verification: Unity started, recognized project path, connected licensing client, then exited before import.
- Result: conditional
- Evidence: builds/unity-import.log reports 'No valid Unity Editor license found. Please activate your license.'
- Risks: Unity compile/import cannot be verified until a Unity license is activated for this Windows user.
- Temporary artifacts: Unity-created Temp/Logs/UserSettings are ignored by .gitignore; build log kept.
- Next gate: human activates Unity license, then Codex reruns batchmode import/compile.


### 2026-06-25 16:52 - Godot migration complete

- Owner: Codex
- Gate: G1
- Changed: Installed Godot 4.7, migrated project root to Godot, archived Unity scaffold under legacy/unity-scaffold, added project.godot, main scene, HUD, simulation scripts, and Godot smoke test.
- Verification: Godot version returned 4.7.stable.official.5b4e0cb0f; Godot headless import succeeded; godot_smoke.gd completed blizzard loop.
- Result: pass
- Evidence: builds/godot-import.log and builds/godot-smoke.log.
- Risks: visible editor/play-mode interaction still needs human-visible or screenshot verification after opening Godot UI.
- Temporary artifacts: .godot cache, Unity legacy Logs/Temp, and .NET bin/obj ignored by .gitignore.
- Next gate: build first visible interactive Godot prototype pass with Codex-generated UI/art assets.


### 2026-06-25 17:06 - Codex sandbox helper popup stopped

- Owner: Codex
- Gate: G0
- Changed: Confirmed Codex config uses `sandbox_mode = "danger-full-access"` after restart, avoiding repeated launches of `codex-windows-sandbox-setup.exe`.
- Verification: Ran shell commands after 17:06 and checked `C:\Users\CodexTest\.codex\.sandbox\sandbox.2026-06-25.log`; no new setup-helper launch entries were appended after the restart.
- Result: conditional
- Evidence: Before restart, the sandbox log repeatedly spawned `codex-windows-sandbox-setup.exe`; after restart, commands executed without new helper setup records.
- Risks: If Codex Windows sandboxing is re-enabled, the helper may be invoked again. The current durable project workflow should keep this workspace in danger-full-access/trusted mode.
- Temporary artifacts: none
- Next gate: continue project work without calling the broken helper path.


### 2026-06-25 17:14 - Gameplay intro written

- Owner: Codex
- Gate: G1
- Changed: Added `docs/GAMEPLAY_INTRO.zh-CN.md` and linked it from README/GDD.
- Verification: Document describes the player goal, core loop, base-layer simulation, external SLG transport layer, current controls, next controls, win/loss, and visual-readability rules.
- Result: pass
- Evidence: `docs/GAMEPLAY_INTRO.zh-CN.md`, README key-doc link, GDD pointer.
- Risks: Next implementation must keep controls aligned with the documented next-action list.
- Temporary artifacts: none
- Next gate: implement the next player actions after the basic art pass is stable.


### 2026-06-25 17:22 - Basic art runtime pass

- Owner: Codex
- Gate: G1
- Changed: Generated 24 SVG source assets and 24 PNG runtime assets; connected building art to the base view and icon/UI art to the HUD.
- Verification: `tools/generate_vector_assets.ps1` generated SVG source assets; `tools/generate_png_assets.py` generated PNG runtime assets; Godot headless import passed with no script errors; `tools/godot_scene_smoke.gd` loaded the main scene, HUD, and runtime textures; `tools/godot_smoke.gd` completed the survival loop.
- Result: pass
- Evidence: Runtime PNG files under `assets/art/final/buildings`, `assets/icons`, and `assets/ui`; Godot import command produced no errors; scene smoke reported Tick 1, HUD FrostlineHud, runtime textures loaded; smoke test reported Victory true at Tick 110.
- Risks: Visual polish still needs human-visible screenshot/play-mode QA; current assets are first-pass readability art, not final commercial art.
- Temporary artifacts: Godot `.import` cache may be created locally and is ignored if generated.
- Next gate: visible play-mode QA, then implement Boost Heat / Route Safety / Repair Route / Assign Workers.


### 2026-06-25 17:17 - Art concept boards generated

- Owner: Codex
- Gate: G1
- Changed: Added `tools/generate_art_boards.py` and generated two local concept images for gameplay UI direction and basic asset review.
- Verification: Visually inspected `art/concepts/frostline_gameplay_mockup.png` and `art/concepts/frostline_basic_asset_board.png`; regenerated after fixing the asset-board spacing.
- Result: pass
- Evidence: Concept files exist under `art/concepts/`; asset board shows building, icon, UI, and palette groupings without layout overlap.
- Risks: These are art-direction boards, not final production screenshots.
- Temporary artifacts: none
- Next gate: use the boards to decide the next visual iteration before producing higher-fidelity assets.


### 2026-06-25 17:30 - Gameplay direction reset to colony sim

- Owner: Codex
- Gate: G1
- Changed: Rewrote gameplay, GDD, technical design, product slice, README, pipeline, and roadmap direction away from a blizzard operations screen and toward a Yuan frontier tile-based colony sim inspired by engineering-sandbox structure.
- Verification: Documentation now prioritizes tile digging, worker errands, heat, breathable air, smoke, water/ice, pathing, and production chains. External relay logistics is explicitly secondary.
- Result: pass
- Evidence: `docs/GAMEPLAY_INTRO.zh-CN.md`, `docs/GDD-lite.md`, `docs/TECH_DESIGN.md`, `docs/PRODUCT_SLICE_SPEC.md`, `docs/DEVELOPMENT_ROADMAP.md`, `README.md`, `docs/CODEX_PIPELINE.md`.
- Risks: Existing Godot prototype is still the old region/blizzard simulation and must be replaced by a grid sim in the next implementation phase.
- Temporary artifacts: none
- Next gate: implement `grid_simulation.gd` and `godot_grid_smoke.gd`.


### 2026-06-25 18:05 - Yuan cutaway colony concept generated

- Owner: Codex
- Gate: G1
- Changed: Generated `art/concepts/yuan_colony_cutaway_gameplay.png` as the new primary art target for the ONI-like Yuan frontier colony-sim direction.
- Verification: Visually inspected the image; it shows cutaway rooms, workers, earth furnace, smoke/flue shafts, water channel, storage, workshop, surface snow structures, and UI-like tool/inspector framing.
- Result: pass
- Evidence: `art/concepts/yuan_colony_cutaway_gameplay.png`.
- Risks: Concept image is art direction only; in-game implementation still needs tile/facility/worker assets.
- Temporary artifacts: original generated image retained under Codex generated images cache.
- Next gate: produce tile/facility/worker runtime assets matching this concept.


### 2026-06-25 18:20 - Profession, tile, population, and progression systems specified

- Owner: Codex
- Gate: G1
- Changed: Added profession/skill/trait design plus population growth, starting resources, building upgrade, tech evolution, and SLG-style external-node progression design.
- Verification: Linked new docs from README, GDD, technical design, product slice, roadmap, and gameplay intro.
- Result: pass
- Evidence: `docs/PROFESSION_AND_TILE_SYSTEM.zh-CN.md`, `docs/POPULATION_PROGRESSION_SLG_SYSTEM.zh-CN.md`, README, GDD-lite, TECH_DESIGN, PRODUCT_SLICE_SPEC, DEVELOPMENT_ROADMAP.
- Risks: These systems are specified but not implemented in Godot yet.
- Temporary artifacts: none
- Next gate: implement first grid sim with 8 workers, professions, errand assignment, basic capacity estimate, one population event, one building upgrade, and one tech unlock.


### 2026-06-25 18:35 - Grid simulation smoke and runtime assets

- Owner: Codex
- Gate: G2
- Changed: Added `scripts/sim/grid_simulation.gd`, `tools/godot_grid_smoke.gd`, and `tools/generate_grid_runtime_assets.py`; generated grid runtime PNG assets for tiles, facilities, worker professions, overlays, and tool UI.
- Verification: Regenerated grid runtime assets; ran Godot 4.7 headless import, legacy scene smoke, legacy survival smoke, and grid smoke.
- Result: pass
- Evidence: `generate_grid_runtime_assets.py` generated 26 PNG assets; Godot import exited 0; `godot_scene_smoke.gd` loaded the main scene and textures; `godot_smoke.gd` reported Victory true at Tick 110; `godot_grid_smoke.gd` reported Tick 218, Population 9 / supported 10, Firecraft unlocked true, Furnace level 2, and completed dig/build/haul/research/operate_furnace/upgrade.
- Risks: The visible main scene still uses the legacy region/HUD prototype; next phase must render this grid simulation with the new Yuan colony assets. Blocked/unreachable pathing and explicit smoke-collapse failure still need dedicated tests.
- Temporary artifacts: none
- Next gate: connect `grid_simulation.gd` to a visible cutaway tile scene with worker sprites, tool palette, tile inspector, overlays, and population/upgrades panels.


### 2026-06-25 19:17 - Yuan cutaway page art pass

- Owner: Codex
- Gate: G2
- Changed: Replaced the visible main page with a full-Chinese Yuan frontier cutaway colony view; added hand-painted sprite sheets, split scripts, period-appropriate props, surface hut/watchtower/fence dressing, timber room frames, lanterns, storage clutter, smoke plume, stove flue, wall niche, water channel, and dig-event visual markers.
- Verification: Ran `godot_scene_smoke.gd` and `godot_grid_smoke.gd`; launched the Godot window on the second monitor; captured `builds/godot-window-yuan-art-roompass-cn.png`.
- Result: pass
- Evidence: `art/generated/yuan_runtime_sprite_sheet.png`, `art/generated/yuan_environment_prop_sheet.png`, runtime assets under `assets/tiles`, `assets/facilities`, `assets/workers`, `assets/props`, `scripts/main.gd`, `tools/split_yuan_sprite_sheet.py`, `tools/split_yuan_prop_sheet.py`, and Godot smoke outputs.
- Risks: The page is now visually closer to the concept target, but deeper polish still needs animated smoke/fire, room-specific background variants, hover/selection polish, and real excavation event resolution.
- Temporary artifacts: none
- Next gate: implement dig-triggered map events inspired by colony-sim exploration: buried cache, ice pocket, old bones, coal-rich seam, stale-air pocket, and ancient ruin chamber.


### 2026-06-25 20:35 - Unity mainline migration prepared

- Owner: Codex
- Gate: G0
- Changed: Switched project direction from Godot to Unity 6.5 after Unity installation and Personal license activation; copied Unity `Packages` and `ProjectSettings` into `D:\codexgame`; set product name to `霜线边关`; added `Assets/UnityProject/` entry structure; normalized the Unity asset root to `Assets`; documented Unity migration and updated engine, pipeline, technical, asset, and product-slice docs.
- Verification: Confirmed Unity 6.5 `6000.5.1f1` project template content exists under the temporary Hub project and root Unity config now exists under `D:\codexgame`; ran Unity batchmode import for the root project; uninstalled Godot through winget and verified no installed Godot package remained.
- Result: pass for project-structure preparation; Unity Editor open/import validation still pending.
- Evidence: `Packages/manifest.json`, `ProjectSettings/ProjectSettings.asset`, `ProjectSettings/ProjectVersion.txt`, `Assets/UnityProject/README.md`, `docs/UNITY_MIGRATION.md`, `docs/ENGINE_DECISION.md`, `.gitignore`, `builds/unity-root-import-after-assets-rename.log`.
- Risks: `D:\codexgame\My project` remains as a local ignored temporary Hub project; remove it only after the root project opens correctly. Historical Godot files have been moved to `legacy/godot-prototype/` and are no longer the active project path.
- Temporary artifacts: `My project/`, `Library/`, `Temp/`, `Logs/`, and `UserSettings/`, all ignored by Git.
- Next gate: open `D:\codexgame` in Unity Hub, then create the first Unity playable scene.
