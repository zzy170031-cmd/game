# Frostline Core Art Bible

## Style Target

Yuan-dynasty northern frontier survival. Cold 2.5D Chinese-Mongol relay-station management, low saturation, clear silhouettes, readable engineering overlays, and strong contrast around furnace heat, ventilation, labor, food, animals, and route danger.

## Palette

- Snow and ice: desaturated blue-gray and off-white.
- Timber, earth, and felt: dark wood, rammed earth, worn leather, gray-brown felt.
- Furnace heat and life: controlled amber/orange, used sparingly for the central earth furnace, heated flues, lanterns, and warm rooms.
- Route danger: muted cinnabar red, not bright mobile-game red.

## Camera And Shape Language

- 2.5D top-down/isometric-readable assets.
- Buildings must read at 25% scale.
- Primary silhouettes should be simple enough for UI thumbnails.
- No photorealism, no neon sci-fi, no fantasy magic, no mobile ad exaggeration.
- Yuan references should feel like northern relay stations, timber/earth construction, mixed Han-Mongol clothing, and working people under snow rather than palace costume drama.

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
Scene/backdrop: extreme-cold industrial survival base, no branded elements
Style/medium: cold 2.5D stylized game art, low saturation, clean silhouette
Composition/framing: three-quarter top-down view, centered subject, generous padding
Lighting/mood: cold ambient light, subtle amber heat accent only when relevant
Color palette: blue-gray ice, graphite metal, sparing amber heat
Materials/textures: frost, worn steel, insulated pipes, matte machinery
Constraints: no text, no watermark, no copied franchise symbols, readable at small size
Avoid: photorealism, mobile ad look, neon sci-fi, fantasy magic, over-detailed clutter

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
