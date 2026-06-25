from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_SHEET = ROOT / "art" / "generated" / "yuan_environment_prop_sheet.png"

ASSET_MAP = [
    ("Assets/props/prop_lantern.png", 0, 0),
    ("Assets/props/prop_timber_post.png", 1, 0),
    ("Assets/props/prop_timber_beam.png", 2, 0),
    ("Assets/props/prop_ui_corner.png", 3, 0),
    ("Assets/props/prop_jars_baskets.png", 0, 1),
    ("Assets/props/prop_hanging_supplies.png", 1, 1),
    ("Assets/props/prop_stove_flue.png", 2, 1),
    ("Assets/props/prop_smoke_plume.png", 3, 1),
    ("Assets/props/prop_surface_hut.png", 0, 2),
    ("Assets/props/prop_fence.png", 1, 2),
    ("Assets/props/prop_watchtower.png", 2, 2),
    ("Assets/props/prop_wall_niche.png", 3, 2),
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
    cell_h = sheet.height // 3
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
