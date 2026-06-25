# Frostline Core / 霜线边关

`D:\codexgame` is the project root for a Unity 6.5 PC colony-sim prototype set on a Yuan-dynasty northern frontier.

## Current Engine

- Main engine: Unity 6.5 `6000.5.1f1`
- Unity project root: `D:\codexgame`
- GitHub repository: `https://github.com/zzy170031-cmd/game`
- Former Godot prototype content is no longer the active development target.

Open the project from Unity Hub with:

1. `项目`
2. `添加`
3. Select `D:\codexgame`

Do not create another project under `D:\codexgame\My project`. That folder was a temporary Unity Hub template and is ignored by Git.

## Game Goal

Build a playable vertical slice inspired by side-view colony sims:

- dig frozen earth and expand a Yuan frontier settlement;
- assign residents to digging, building, hauling, furnace tending, research, guarding, cooking, and medicine;
- manage heat, smoke, breathable air, food, coal, timber, stone, tools, water, beds, and population capacity;
- discover tile events such as sealed pottery caches, ice-water pockets, old bones, stale-air cavities, and ruined beacon structures;
- keep all UI text Chinese-first and all props period-appropriate.

## Unity Layout

- `Assets/UnityProject/Scenes/` - Unity scenes for the new playable prototype.
- `Assets/UnityProject/Scripts/` - Unity C# gameplay, UI, and simulation code.
- `Assets/UnityProject/Art/` - Unity-imported game art prepared from generated assets.
- `Assets/UnityProject/Prefabs/` - runtime prefabs and UI prefabs.
- `Assets/UnityProject/Settings/` - project-local Unity settings assets.
- `art/` - concept art, generated source sheets, and art direction references.
- `docs/` - GDD, tech design, art bible, production policy, and evidence ledger.
- `tools/` - local production and validation helpers.

## Production Policy

Codex is the primary production tool for design, code, UI, art prompts, generated assets, tests, and validation. Unity, image tools, and Git are supporting infrastructure.

Every gameplay feature must ship with matching visible art or an approved temporary runtime asset in the same development pass.

## First Unity Milestone

The next milestone is a Unity scene that proves the game can run from this root:

- full Chinese HUD;
- side-view diggable grid;
- Yuan frontier room art and props;
- workers with visible professions and tasks;
- right panel changed from debug tile inspection to colony overview, task queue, risks, and professions;
- basic click-to-order digging/building;
- smoke/heat/air/resource state visible enough for playtesting.
