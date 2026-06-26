from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]

ASSETS = [
    ("冻土", "Assets/tiles/tile_frozen_earth.png"),
    ("煤脉", "Assets/tiles/tile_coal_vein.png"),
    ("木地板", "Assets/tiles/tile_timber_floor.png"),
    ("木梯", "Assets/tiles/tile_ladder.png"),
    ("土炉", "Assets/facilities/facility_earth_furnace.png"),
    ("陶砖烟道", "Assets/facilities/facility_flue_vent.png"),
    ("储物", "Assets/facilities/facility_storage.png"),
    ("研造桌", "Assets/facilities/facility_research_desk.png"),
    ("挖工", "Assets/workers/worker_digger.png"),
    ("匠作", "Assets/workers/worker_builder.png"),
    ("搬运", "Assets/workers/worker_hauler.png"),
    ("火工", "Assets/workers/worker_furnace_tender.png"),
    ("研者", "Assets/workers/worker_researcher.png"),
    ("守卫", "Assets/workers/worker_guard.png"),
    ("石槽", "Assets/tiles/tile_water.png"),
    ("卧榻", "Assets/tiles/tile_bed.png"),
]


def main() -> None:
    cell = 190
    output = Image.new("RGBA", (4 * cell, 4 * cell), (15, 25, 22, 255))
    draw = ImageDraw.Draw(output)

    for index, (label, rel_path) in enumerate(ASSETS):
        image = Image.open(ROOT / rel_path).convert("RGBA")
        image.thumbnail((cell - 40, cell - 54), Image.LANCZOS)

        col = index % 4
        row = index // 4
        origin_x = col * cell
        origin_y = row * cell
        x = origin_x + (cell - image.width) // 2
        y = origin_y + 16

        output.alpha_composite(image, (x, y))
        draw.rectangle(
            (origin_x + 8, origin_y + 8, origin_x + cell - 8, origin_y + cell - 8),
            outline=(94, 118, 105, 255),
            width=2,
        )
        draw.text((origin_x + 16, origin_y + cell - 30), label, fill=(231, 221, 191, 255))

    out_path = ROOT / "art" / "generated" / "historical_runtime_assets_preview.png"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    output.save(out_path)
    print(out_path)


if __name__ == "__main__":
    main()
