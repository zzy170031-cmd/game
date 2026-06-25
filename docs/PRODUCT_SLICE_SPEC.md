# Product Slice Spec

## Screen Goal

The player sees one complete tile-colony screen:

- center: side-view/cutaway tile base with diggable frozen earth, rooms, ladders, doors, furnace, flues, vents, storage, and workers;
- top: resources, cycle/time, temperature/air/smoke overlay toggles;
- left: build/dig/priority tool palette;
- right: colony overview, task queue, risks, professions, and selected-object details when needed;
- bottom: alerts, event log, and population-capacity warnings.

## Player Actions

### Dig

Mark frozen earth tiles for excavation.

### Build

Place blueprints for floors, walls, doors, ladders, furnace, flue vents, storage, kitchen, beds, and water channels.

### Priority

Set job priorities so workers choose important errands first.

### Vent / Seal

Open vents, close doors, or build walls to manage warm air, cold air, and smoke.

### Assign Worker

Set a resident's role preference and job priority: dig, build, haul, operate furnace, research, guard, cook, repair, medicine.

### Upgrade

Upgrade selected buildings when resources, profession skill, and tech unlocks are available.

### Research

Assign a researcher to one of the early branches: firecraft, waterworks, civil engineering, medicine, or relay logistics.

### Population Choice

Accept, delay, or reject refugee/relay candidates based on bed, food, heat, breathable-air, hygiene, and medical capacity.

### Time Controls

Pause, single-step, and autoplay.

## Feedback Requirements

- Resource values must be visible at all times.
- Temperature, breathable air, smoke, and water/ice overlays must be inspectable.
- Worker current errands must be visible or inspectable.
- Worker profession, skill tier, traits, and current priority should be inspectable.
- Population-capacity estimate must warn before accepting new residents.
- Buildings must show missing inputs, blocked outputs, no worker, overheating/freezing, or maintenance warnings.
- Buildings must show level and next upgrade requirements.
- Tech panel must show current branch, progress, and unlocked systems.
- Event log must explain major changes in plain Chinese.
- Victory/failure must be visible without reading logs.

## First Slice Acceptance

- The prototype opens in Unity from `D:\codexgame`.
- The player can interact with all listed actions.
- Actions alter simulation state.
- Workers visibly execute at least dig, haul, and build errands.
- Worker profession/skill affects errand choice or speed.
- At least one population event can add a resident if capacity allows.
- At least one building can upgrade.
- At least one tech branch can unlock a new building or upgrade.
- Furnace produces heat and smoke from coal.
- Ventilation can improve smoke/air state.
- Unity tests pass.
- The visible scene does not look like an empty debug screen.
