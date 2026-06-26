# Engine Decision: Unity Mainline

## Decision

Use Unity 6.5 `6000.5.1f1` as the active engine for Frostline Core / 霜线边关.

The earlier Godot prototype is deprecated and should only be treated as temporary design evidence until the first Unity scene is validated.

## Why

- Unity is now installed locally through Unity Hub.
- The Unity Personal license is active.
- The user wants the project linked to GitHub and continued through Unity.
- `D:\codexgame` now contains Unity `Assets`, `Packages`, and `ProjectSettings` at the root.
- Existing docs and generated art remain useful and can be migrated into Unity workflows.

## Current Tooling

- Active engine: Unity 6.5 `6000.5.1f1`.
- Unity executable: `C:\Program Files\Unity\Hub\Editor\6000.5.1f1\Editor\Unity.exe`.
- Unity project root: `D:\codexgame`.
- Repository target: `https://github.com/zzy170031-cmd/game`.

## Constraints

- Do not create nested Unity projects under `D:\codexgame`.
- Do not continue new gameplay work in Godot.
- Keep all project source, docs, art, tools, and build outputs under `D:\codexgame`.
- Keep the game Chinese-first and period-appropriate for a Yuan frontier setting.
- Do not add online services, payments, analytics, or external publishing without explicit approval.

## Migration Notes

- `D:\codexgame\My project` was a temporary Unity Hub template and is ignored by Git.
- Unity Hub should add/open `D:\codexgame` directly.
- Godot is no longer required locally after the Unity root and first scene validation. Legacy Godot files remain only as migration evidence until explicitly cleaned.
