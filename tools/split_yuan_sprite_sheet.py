from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_SHEET = ROOT / "art" / "generated" / "yuan_runtime_sprite_sheet.png"

ASSET_MAP = [
    ("Assets/tiles/tile_frozen_earth.png", 0, 0),
    ("Assets/tiles/tile_coal_vein.png", 1, 0),
    ("Assets/tiles/tile_timber_floor.png", 2, 0),
    ("Assets/tiles/tile_ladder.png", 3, 0),
    ("Assets/facilities/facility_earth_furnace.png", 0, 1),
    ("Assets/facilities/facility_flue_vent.png", 1, 1),
    ("Assets/facilities/facility_storage.png", 2, 1),
    ("Assets/facilities/facility_research_desk.png", 3, 1),
    ("Assets/workers/worker_digger.png", 0, 2),
    ("Assets/workers/worker_builder.png", 1, 2),
    ("Assets/workers/worker_hauler.png", 2, 2),
    ("Assets/workers/worker_furnace_tender.png", 3, 2),
    ("Assets/workers/worker_researcher.png", 0, 3),
    ("Assets/workers/worker_guard.png", 1, 3),
    ("Assets/tiles/tile_water.png", 2, 3),
    ("Assets/tiles/tile_bed.png", 3, 3),
]


def remove_green(image: Image.Image) -> Image.Image:
    rgba = image.convert("RGBA")
    pixels = rgba.load()
    width, height = rgba.size
    for y in range(height):
        for x in range(width):
            r, g, b, a = pixels[x, y]
            green_dominant = g > 135 and g > r * 1.45 and g > b * 1.45
            bright_key = g > 180 and r < 120 and b < 120
            if green_dominant or bright_key:
                pixels[x, y] = (r, g, b, 0)
            elif g > r + 36 and g > b + 36:
                neutral = int((r + b) * 0.5)
                pixels[x, y] = (r, min(g, neutral + 24), b, a)
    return rgba


def alpha_bbox(image: Image.Image) -> tuple[int, int, int, int]:
    alpha = image.getchannel("A")
    bbox = alpha.getbbox()
    if bbox is None:
        return (0, 0, image.width, image.height)
    left, top, right, bottom = bbox
    pad = 8
    return (
        max(0, left - pad),
        max(0, top - pad),
        min(image.width, right + pad),
        min(image.height, bottom + pad),
    )


def split(sheet_path: Path) -> None:
    sheet = Image.open(sheet_path).convert("RGBA")
    cell_w = sheet.width // 4
    cell_h = sheet.height // 4
    for rel_path, col, row in ASSET_MAP:
        crop = sheet.crop((col * cell_w, row * cell_h, (col + 1) * cell_w, (row + 1) * cell_h))
        cutout = remove_green(crop)
        cutout = cutout.crop(alpha_bbox(cutout))
        out = ROOT / rel_path
        out.parent.mkdir(parents=True, exist_ok=True)
        cutout.save(out)
        print(out)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--sheet", type=Path, default=DEFAULT_SHEET)
    args = parser.parse_args()
    split(args.sheet)


if __name__ == "__main__":
    main()
