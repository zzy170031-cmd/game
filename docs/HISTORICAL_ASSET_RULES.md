# Historical Asset Rules

## Scope

These rules are mandatory for all runtime art, concept boards, UI frames, icons, and generated prompts. The game is set in a Yuan-dynasty northern frontier settlement, so every visible asset must feel plausible for a late 13th to 14th century border work camp.

## Allowed Visual Vocabulary

- Construction: rammed earth, packed stone, brick, clay, timber, rope lashings, hide/felt weather covers.
- Heating and smoke: clay earth furnace, brazier, brick flue shaft, ceramic chimney cap, smoke hatch.
- Water and ice: stone trough, wooden sluice, timber-lined channel, ceramic drain section, frozen water seam.
- Storage and food: ceramic jars, grain sacks, wicker baskets, wooden barrels, hanging dried food.
- Work tools: wooden-handled iron pickaxe, shovel, hammer, adze, hand saw, rope, basket, brush, inkstone, scroll.
- Clothing and roles: felt hats, cloth robes, leather belts, boots, fur trim, leather/lamellar armor for guards, spear or polearm.
- UI: carved dark wood, aged bronze, parchment, rope binding, muted cinnabar seal marks, jade-gray trim.

## Forbidden Anachronisms

- Modern industrial pipes, metal elbow fittings, flanges, pressure gauges, valves, boilers, tanks, factory machines.
- Electrical lamps, cables, batteries, screens, glass dashboards, warning LEDs.
- Guns, modern explosives, sci-fi devices, western medieval fantasy armor, fantasy magic crystals.
- Modern typography or English text inside image assets.

## Replacement Map

- Industrial pipe -> brick flue shaft, ceramic smoke duct, clay chimney cap.
- Modern water pipe -> stone trough, wooden sluice, timber-lined channel, ceramic drain.
- Gauge dashboard -> token slots, abacus-like counters, carved UI badges.
- Electric lamp -> oil lantern, brazier, furnace glow.
- Steel machine -> timber frame, rope pulley, hand bellows, clay/brick furnace.

## QA Gate

An asset can enter `Assets/` only if:

- its material language is on the allowed list;
- it does not contain a forbidden anachronism;
- it is readable at gameplay scale;
- it has no watermark, logo, or accidental readable text;
- it supports a real gameplay role.
