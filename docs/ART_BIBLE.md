# Frostline Core Art Bible

## Style Target

Yuan-dynasty northern frontier survival. Side-view/cutaway Chinese-Mongol relay-station management, low saturation, clear silhouettes, readable colony-sim systems, and strong contrast around furnace heat, smoke, air, labor, food, animals, and route danger.

The art direction must feel like a frontier work settlement, not a modern industrial base. Engineering readability is expressed through period materials: rammed earth, timber, hemp rope, stone, brick, clay stove flues, ceramic storage, wicker baskets, felt, leather, hand-forged tools, paper scrolls, spear, and lamellar/leather armor.

## Palette

- Snow and ice: desaturated blue-gray and off-white.
- Timber, earth, and felt: dark wood, rammed earth, worn leather, gray-brown felt.
- Furnace heat and life: controlled amber/orange, used sparingly for the central earth furnace, heated flues, lanterns, and warm rooms.
- Route danger: muted cinnabar red, not bright mobile-game red.

## Camera And Shape Language

- Side-view or cutaway-readable assets first; small prop sprites may use slight three-quarter side perspective.
- Buildings must read at 25% scale.
- Primary silhouettes should be simple enough for UI thumbnails.
- No photorealism, no neon sci-fi, no fantasy magic, no mobile ad exaggeration.
- Yuan references should feel like northern relay stations, timber/earth construction, mixed Han-Mongol clothing, and working people under snow rather than palace costume drama.

## Historical Asset Constraints

Allowed material language:

- Rammed earth, stone, brick, clay, ceramic jars, wooden troughs, wooden channels, timber beams, hemp rope, wicker baskets, felt, leather, bronze/iron hand tools, paper, inkstone, brush, spear, lamellar/leather armor.

Forbidden anachronisms:

- Modern industrial pipes, elbow pipe fittings, flanges, pressure gauges, valves, electrical lamps, cables, glass screens, boilers, riveted tanks, factory machines, guns, sci-fi devices, western medieval fantasy props.

Period-safe replacements:

- Smoke and ventilation: brick flue shaft, clay stove duct, ceramic chimney cap, smoke hatch.
- Water and ice: stone trough, wooden sluice, timber-lined channel, ceramic drain section.
- Heating: clay-and-brick earth furnace, brazier, lantern, heated kang-like bed area.
- UI frames: carved dark wood, aged bronze corner plates, parchment, rope binding, muted cinnabar seals.

## AI Asset Policy

AI-generated images may become final project assets only after passing Art QA.

Required QA:

- consistent style with this Art Bible;
- no watermark or illegible text;
- transparent edges are clean where transparency is required;
- same camera angle and lighting family as the asset class;
- no copied UI, character, building silhouette, icon, or proprietary symbol from reference games;
- readable at gameplay scale.

## Prompt Template

Use case: stylized-concept
Asset type: Frostline Core game asset
Primary request: <asset name and gameplay role>
Scene/backdrop: Yuan-dynasty northern frontier cutaway colony, no branded elements
Style/medium: side-view hand-painted 2D game art, low saturation, clean silhouette
Composition/framing: centered subject, generous padding, readable at small gameplay scale
Lighting/mood: cold ambient light, subtle amber furnace/lantern accent only when relevant
Color palette: snow blue-gray, ink-dark rock, dark timber, rammed earth, muted cinnabar, aged bronze
Materials/textures: rammed earth, timber, clay, brick, stone, ceramic, wicker, felt, leather, hemp rope, hand-forged iron
Constraints: no text, no watermark, no copied franchise symbols, historically plausible Yuan frontier materials
Avoid: modern industrial pipes, gauges, valves, electrical items, glass screens, boilers, tanks, factory machines, guns, sci-fi, western fantasy, photorealism, mobile ad look, over-detailed clutter

## Initial Asset List

- Buildings: earth furnace, barracks, granary, ventilation tower, bellows shed, stable, workshop, relay gate, heated flue node, maintenance shed.
- Icons: coal, grain, iron, tools, labor, ventilation, water/ice, route danger.
- External nodes: frozen mine, ice lake, abandoned relay post, windbreak ridge, horse-change station.
- Mood art: Yuan frontier relay station under storm, external horse/ox convoy in whiteout.

## Runtime Asset Rule

- Keep SVG as editable source art.
- Generate PNG runtime files with `tools/generate_png_assets.py`.
- Unity imports approved PNG files under `Assets/` as runtime sprites or UI textures; generated source sheets stay under `art/`.

## Current Concept Boards

- `art/concepts/frostline_gameplay_mockup.png` - gameplay screen art direction.
- `art/concepts/frostline_basic_asset_board.png` - first-pass building, icon, UI, and palette board.
- `art/concepts/yuan_colony_cutaway_gameplay.png` - revised primary concept for Yuan frontier cutaway colony-sim gameplay.
- `docs/YUAN_ART_DIRECTION.zh-CN.md` - updated Yuan-dynasty Chinese art direction.
