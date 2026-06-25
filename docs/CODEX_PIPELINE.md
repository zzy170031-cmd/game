# Codex Development Pipeline

## Controller Model

The main Codex thread acts as A0 Controller.

Responsibilities:

- keep scope aligned to the v1 Unity vertical slice;
- create and update docs before widening implementation;
- dispatch bounded lanes only when inputs and verification are clear;
- run or request review before milestone claims;
- record evidence in `docs/EVIDENCE_LEDGER.md`.

## Lanes

1. Spec Lane: maintain GDD-lite and acceptance criteria.
2. Architecture Lane: maintain technical boundaries and data contracts.
3. Implementation Lane: create Unity scenes, C# systems, UI, and tests.
4. Art Lane: generate, QA, and import assets according to Art Bible.
5. QA Lane: verify playable flow, failure readability, and forbidden systems.
6. Integration Lane: keep Git state clean and merge changes intentionally.

## Milestones

- M0 Unity Root: `Assets`, `Packages`, `ProjectSettings`, docs, GitHub linkage.
- M1 Simulation Prototype: tile grid, worker errands, pathing, heat, breathable air, smoke, and resource logic in C# tests.
- M2 Playable Scene: Unity side-view scene with cutaway base tiles, workers, build/dig tools, overlays, and colony dashboard.
- M3 Art Pass: Yuan frontier cutaway colony asset set integrated into Unity.
- M4 Vertical Slice: 30-60 minute playable colony-sim settlement loop.
- M5 QA Package: Windows build, evidence ledger, known issues.

## Stop Conditions

Stop and review if:

- scope drifts into online/PvP/gacha/IAP;
- a system cannot explain player failure;
- generated art diverges from Art Bible;
- Unity cannot import/run/export the project;
- performance target fails with simple stress data.
