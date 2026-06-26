# Unity Migration

## Current Decision

The project is moving from the earlier Godot prototype to Unity 6.5.

- Active engine: Unity 6.5 `6000.5.1f1`
- Active Unity root: `D:\codexgame`
- Temporary Hub template: `D:\codexgame\My project`
- Target repository: `https://github.com/zzy170031-cmd/game`

`My project/` is intentionally ignored by Git. The real project should be added in Unity Hub by selecting `D:\codexgame`.

## Preserved Content

The following content remains useful and should be reused by the Unity implementation:

- `docs/` gameplay, art, production, and technical planning;
- `art/` concept boards and generated source sheets;
- `Assets/tiles`, `Assets/facilities`, `Assets/workers`, `Assets/props`, `Assets/ui`, and `Assets/icons` as source visual material;
- gameplay decisions around Yuan frontier setting, side-view digging, professions, resources, heat, smoke, air, and random tile events.

## Deprecated Content

The earlier Godot runtime is no longer the production target and has been moved to `legacy/godot-prototype/`:

- `legacy/godot-prototype/project.godot`
- Godot scene files under `legacy/godot-prototype/scenes/`
- GDScript gameplay under `legacy/godot-prototype/scripts/`
- Godot-only smoke tests under `legacy/godot-prototype/`

These are retained only as migration evidence. The first Unity scene has now been created and validated, so they can be deleted in a cleanup pass when no longer needed for comparison.

## First Unity Implementation Target

Create a Unity scene under `Assets/UnityProject/Scenes/` with:

- Chinese-only HUD;
- side-view grid map;
- Yuan frontier room and prop presentation;
- workers with visible professions;
- colony overview panel instead of debug tile inspection;
- basic dig/build orders;
- visible resource, heat, smoke, air, and population pressure.
