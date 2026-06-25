# Codex Production Policy

## Principle

Codex is the primary production tool for this project. External software is used as runtime, build, validation, or post-processing infrastructure only.

## Codex-Owned Output

Codex is responsible for producing and maintaining:

- gameplay design documents and acceptance gates;
- Unity C# source code, scenes, UI, and tests;
- UI layout, text, interaction rules, and implementation;
- art direction, prompt templates, generated assets, QA rules, and asset integration;
- build scripts, validation scripts, evidence logs, and release notes;
- red-team reviews and corrective plans.

## External Tool Roles

- Unity Editor: opens, runs, profiles, validates, and exports the game.
- .NET SDK: optionally validates pure C# mirror simulation logic when useful.
- Image generation: creates UI/art assets from Codex-authored prompts.
- Image post-processing tools: crop, resize, remove backgrounds, atlas-pack, and verify alpha/size constraints.
- Git: records project state and integration checkpoints.

## Human Approval Points

Human approval is required for:

- system-level tool installation or account/license steps for any optional engine/tool;
- installing system-level software;
- publishing, uploading, or distributing builds;
- adding online services, analytics, payments, account systems, or external sends;
- deleting or resetting project data.

## Forbidden Drift

Do not let helper tools become the creative or design authority. Generated art, code, and UI must follow the project docs:

- `docs/GDD-lite.md`
- `docs/TECH_DESIGN.md`
- `docs/ART_BIBLE.md`
- `docs/EVIDENCE_LEDGER.md`

## Asset Rule

AI-generated assets may be final assets only if they pass Art QA. Failed generations remain in `art/generated/` or are discarded; only approved assets move to `art/final/` or `Assets/Art/Final/`.

## Feature Asset Gate

Every new gameplay feature must ship with matching visual assets or clearly marked runtime placeholder assets in the same development pass.

Required for each feature:

- gameplay/system implementation;
- at least one visible tile, facility, worker, icon, overlay, or UI asset representing the feature;
- generated source/runtime files under `Assets/`;
- an `Assets/ASSET_MANIFEST.md` update;
- Unity validation showing code and assets load.

Do not treat a gameplay system as complete if it only exists in code and has no visual representation path.

