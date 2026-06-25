from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "Assets"
OUT = ROOT / "art" / "concepts" / "yuan_grid_runtime_asset_sheet.png"


def rgba(hex_value: str, alpha: int = 255) -> tuple[int, int, int, int]:
    value = hex_value.lstrip("#")
    return (int(value[0:2], 16), int(value[2:4], 16), int(value[4:6], 16), alpha)


def font(size: int, bold: bool = False) -> ImageFont.ImageFont:
    candidates = [
        "C:/Windows/Fonts/msyhbd.ttc" if bold else "C:/Windows/Fonts/msyh.ttc",
        "C:/Windows/Fonts/arialbd.ttf" if bold else "C:/Windows/Fonts/arial.ttf",
    ]
    for candidate in candidates:
        try:
            return ImageFont.truetype(candidate, size)
        except OSError:
            pass
    return ImageFont.load_default()


def fit(path: Path, size: tuple[int, int]) -> Image.Image:
    image = Image.open(path).convert("RGBA")
    image.thumbnail(size, Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", size, (0, 0, 0, 0))
    canvas.alpha_composite(image, ((size[0] - image.width) // 2, (size[1] - image.height) // 2))
    return canvas


def draw_card(
    base: Image.Image,
    draw: ImageDraw.ImageDraw,
    path: Path,
    label: str,
    box: tuple[int, int, int, int],
) -> None:
    x, y, w, h = box
    draw.rounded_rectangle((x, y, x + w, y + h), radius=8, fill=rgba("#162125"), outline=rgba("#7f9aa3", 150), width=2)
    icon = fit(path, (w - 36, h - 56))
    base.alpha_composite(icon, (x + 18, y + 12))
    draw.text((x + 12, y + h - 32), label, font=font(14, True), fill=rgba("#edf5f6"))


def draw_group(
    base: Image.Image,
    draw: ImageDraw.ImageDraw,
    title: str,
    items: list[tuple[str, str]],
    origin: tuple[int, int],
    cols: int,
    card: tuple[int, int],
) -> int:
    x0, y0 = origin
    draw.text((x0, y0), title, font=font(24, True), fill=rgba("#f4f0e8"))
    cw, ch = card
    gap_x = 18
    gap_y = 20
    for index, (rel_path, label) in enumerate(items):
        col = index % cols
        row = index // cols
        x = x0 + col * (cw + gap_x)
        y = y0 + 44 + row * (ch + gap_y)
        draw_card(base, draw, ASSETS / rel_path, label, (x, y, cw, ch))
    rows = (len(items) + cols - 1) // cols
    return y0 + 44 + rows * (ch + gap_y)


def main() -> None:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    image = Image.new("RGBA", (1600, 1100), rgba("#101714"))
    draw = ImageDraw.Draw(image)

    draw.rectangle((0, 0, 1600, 1100), fill=rgba("#101714"))
    draw.rectangle((0, 0, 1600, 130), fill=rgba("#1d2b28"))
    draw.text((48, 34), "Frostline Core - Yuan Grid Runtime Asset Sheet", font=font(34, True), fill=rgba("#f4f0e8"))
    draw.text(
        (50, 82),
        "Runtime PNGs for the first tile-colony smoke pass: terrain, facilities, professions, overlays, and tool UI.",
        font=font(18),
        fill=rgba("#b8c7c2"),
    )

    tiles = [
        ("tiles/tile_frozen_earth.png", "Frozen Earth"),
        ("tiles/tile_hard_rock.png", "Hard Rock"),
        ("tiles/tile_coal_vein.png", "Coal Vein"),
        ("tiles/tile_timber_floor.png", "Timber Floor"),
        ("tiles/tile_ladder.png", "Ladder"),
        ("tiles/tile_water.png", "Water"),
    ]
    facilities = [
        ("facilities/facility_earth_furnace.png", "Earth Furnace"),
        ("facilities/facility_flue_vent.png", "Flue Vent"),
        ("facilities/facility_storage.png", "Storage"),
        ("facilities/facility_research_desk.png", "Research Desk"),
    ]
    workers = [
        ("workers/worker_digger.png", "Digger"),
        ("workers/worker_builder.png", "Builder"),
        ("workers/worker_hauler.png", "Hauler"),
        ("workers/worker_furnace_tender.png", "Furnace Tender"),
        ("workers/worker_researcher.png", "Researcher"),
        ("workers/worker_guard.png", "Guard"),
    ]
    overlays = [
        ("overlays/overlay_heat.png", "Heat"),
        ("overlays/overlay_smoke.png", "Smoke"),
        ("overlays/overlay_air.png", "Air"),
        ("overlays/overlay_cold.png", "Cold"),
    ]
    tools = [
        ("ui/ui_tool_dig.png", "Dig"),
        ("ui/ui_tool_build.png", "Build"),
        ("ui/ui_tool_priority.png", "Priority"),
        ("ui/ui_tool_research.png", "Research"),
        ("ui/ui_tool_population.png", "Population"),
        ("ui/ui_tool_upgrade.png", "Upgrade"),
    ]

    draw_group(image, draw, "Terrain Tiles", tiles, (48, 170), 6, (142, 142))
    draw_group(image, draw, "Facilities", facilities, (48, 410), 4, (170, 170))
    draw_group(image, draw, "Professions", workers, (48, 704), 6, (142, 156))
    draw_group(image, draw, "Overlays", overlays, (920, 410), 4, (142, 142))
    draw_group(image, draw, "Tool UI", tools, (920, 704), 3, (150, 142))

    palette = [
        ("earth", "#5b4a36"),
        ("timber", "#8a5a32"),
        ("snow air", "#91b8c5"),
        ("coal ink", "#171713"),
        ("heat", "#d77a32"),
        ("cinnabar", "#b93e33"),
    ]
    draw.text((920, 170), "Palette Contract", font=font(24, True), fill=rgba("#f4f0e8"))
    for index, (name, color) in enumerate(palette):
        x = 920 + (index % 3) * 190
        y = 220 + (index // 3) * 96
        draw.rounded_rectangle((x, y, x + 150, y + 46), radius=6, fill=rgba(color), outline=rgba("#d9c8aa", 110), width=2)
        draw.text((x, y + 54), name, font=font(15, True), fill=rgba("#d9e4df"))

    image.convert("RGB").save(OUT, quality=95)
    print(OUT)


if __name__ == "__main__":
    main()
