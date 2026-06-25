# Frostline Core GDD-lite

## One-Sentence Pitch

A PC single-player Yuan-dynasty northern frontier colony simulation where the player digs into frozen earth, builds rooms, assigns workers, and manages heat, breathable air, smoke, water, food, labor, and maintenance through visible engineering systems.

Chinese gameplay intro for product review and Codex continuation: `docs/GAMEPLAY_INTRO.zh-CN.md`.

Detailed system design:

- `docs/PROFESSION_AND_TILE_SYSTEM.zh-CN.md`
- `docs/POPULATION_PROGRESSION_SLG_SYSTEM.zh-CN.md`

## Design Pillars

1. Colony engineering first: the main fun is digging, building, piping, venting, heating, storing, farming, and watching workers execute orders.
2. Simulation over crisis timers: cold, smoke, stale air, water, food, fatigue, pathing, and maintenance should create problems continuously.
3. Yuan frontier material culture: furnaces, flues, bellows, clay pipes, timber rooms, rammed earth, animals, carts, and relay workers express the theme.
4. Every collapse must be diagnosable: the player should know whether failure came from heat, air, smoke, food, pathing, labor, or logistics.

## Core Loop

1. Inspect tile states: temperature, breathable air, smoke, water, resources, reachability, and worker stress.
2. Place dig/build/haul/repair blueprints.
3. Workers choose errands by priority, skill, distance, and reachability.
4. Facilities transform inputs into outputs and byproducts.
5. Heat, smoke, air, water, and items move through rooms and channels.
6. New bottlenecks appear; the player redesigns layout, vents, flues, storage, and schedules.

## MVP Scope

- One 2D tile-based underground/semi-underground relay-station map.
- Diggable terrain, buildable floors/walls/doors/ladders.
- Worker errands: dig, haul, build, operate, repair, clean.
- Worker professions, skills, traits, and job priorities.
- Population growth through initial households, refugees, relay-node migration, and rescue events.
- Cell states: temperature, breathable air, smoke/stale air, water/ice.
- Facilities: earth furnace, flue vent, bellows, granary, kitchen, dormitory, workshop.
- Resources: coal, grain, timber, iron, tools, medicine, water/ice.
- Building upgrades: simple emergency versions -> stable craft versions -> efficient specialized versions.
- Tech branches: firecraft, waterworks, civil engineering, agriculture/animal husbandry, medicine, mechanics, relay logistics.
- External relay route: small secondary panel only after the base loop works.

## Non-Goals

- No online multiplayer.
- No alliances or PvP.
- No gacha, VIP, IAP, paid speedups, or mobile timer loops.
- No high-fidelity fluid simulation in v1; use simplified but visible tile diffusion.
- No deep social-law or faction-council system in v1.
- No direct copying from reference games.

## Win And Loss

Win: sustain the settlement through the first winter cycle with residents alive, breathable rooms, stable heat, edible food, and a working furnace chain.

Loss conditions:

- furnace extinguished for too long;
- all residents dead or incapacitated;
- breathable air collapse or smoke poisoning;
- unrecoverable coal, food, or water shortage;
- pathing/maintenance failure that makes critical rooms unreachable.
- population overgrowth exceeding bed, food, heat, breathable-air, hygiene, or medical capacity.

## First Playtest Questions

- Did players understand what caused success or failure?
- Did tile digging, worker errands, air/smoke, and heat feel like the real game?
- Did professions and traits create meaningful staffing decisions?
- Did population growth feel earned rather than arbitrary?
- Did building upgrades and tech create new layout choices instead of pure stat boosts?
- Did the external route stay secondary instead of stealing focus from base engineering?
- Did the art improve readability rather than obscure the engineering state?
