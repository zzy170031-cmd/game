# Asset Production Plan

## Goal

Produce a complete first-pass asset set inside `D:\codexgame` so the Unity prototype can run and look like a Yuan-dynasty northern frontier colony sim without relying on external asset packs.

## Asset Strategy

Use three levels of assets:

- `Codex vector assets`: deterministic SVG/PNG pairs created directly by Codex. These are editable and license-clean.
- `Codex imagegen assets`: higher-polish concept art and raster replacements generated from the Art Bible.
- `Unity procedural visuals`: fallback/debug visuals for overlays such as heat, smoke, breathable air, pathing, and errands.

For v1, an asset is production-usable if it is readable, consistent, technically integrated, and supports the colony-sim systems.

## Style Lock

- Camera: side-view/cutaway or 2.5D-readable tile view, not a top-down strategy board.
- Palette: cold blue-gray snow, dark timber, rammed earth, leather/felt, amber furnace heat, muted cinnabar danger.
- Shape: readable Yuan frontier silhouettes: earth furnace, brick flue shafts, ceramic smoke ducts, timber beams, ladders, doors, storage jars, carts, bundled tools, wicker baskets, stone troughs, wooden sluices.
- Characters: compact but human, with fur-trimmed robes, felt hats, boots, belts, tools, and clear work poses.
- UI: quiet colony-management interface, not a mobile ad dashboard.

## Required Asset Set For Unity Grid Prototype

Terrain and construction tiles:

- `tile_frozen_earth`
- `tile_excavated_empty`
- `tile_rammed_earth_wall`
- `tile_timber_floor`
- `tile_ladder`
- `tile_wood_door`
- `tile_water`
- `tile_ice`
- `overlay_heat`
- `overlay_smoke`
- `overlay_breathable_air`

Facilities:

- `facility_earth_furnace`
- `facility_flue_vent`
- `facility_bellows`
- `facility_granary`
- `facility_kitchen`
- `facility_workshop`
- `facility_dormitory_bed`
- `facility_water_channel` as a stone trough, wooden sluice, or ceramic drain, never as a modern pipe.
- `facility_storage_jar`
- `facility_latrine`

Workers:

- `worker_digger_idle/walk/work`
- `worker_builder_idle/walk/work`
- `worker_hauler_idle/walk/carry`
- `worker_furnace_tender_idle/walk/work`
- `worker_researcher_idle/walk/work`
- `worker_guard_idle/walk/work`
- `worker_cook_idle/walk/work`
- `worker_medic_idle/walk/work`

Resources and statuses:

- `icon_coal`
- `icon_grain`
- `icon_timber`
- `icon_stone`
- `icon_tools`
- `icon_medicine`
- `icon_clean_water`
- `icon_dirty_water`
- `icon_cold`
- `icon_smoke`
- `icon_hunger`
- `icon_unreachable`

UI:

- `ui_tool_palette`
- `ui_colony_overview`
- `ui_task_queue`
- `ui_worker_card`
- `ui_overlay_toggle`
- `ui_alert_strip`
- `ui_event_scroll`

Concept boards:

- Yuan cutaway gameplay screen.
- Worker role sheet.
- Facility/tile sheet.
- External relay logistics sheet.

## QA Checklist

An asset passes only if:

- it uses the locked Yuan frontier palette;
- it follows `docs/HISTORICAL_ASSET_RULES.md`;
- it is readable at gameplay scale;
- it has no text unless explicitly listed;
- it does not resemble a reference game's protected expression;
- it supports gameplay readability before decoration;
- it can be imported by Unity without errors;
- it is listed in `Assets/ASSET_MANIFEST.md`.

## Replacement Policy

High-polish AI raster assets may replace vector assets later, but only when:

- they preserve the same gameplay meaning;
- they pass the same QA checklist;
- the manifest records the replacement path and generation prompt;
- the deterministic source/fallback remains available.
