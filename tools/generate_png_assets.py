from __future__ import annotations

from pathlib import Path
from typing import Iterable

from PIL import Image, ImageDraw, ImageFilter, ImageFont


ROOT = Path(__file__).resolve().parents[1]
BUILDING_DIR = ROOT / "Assets" / "art" / "final" / "buildings"
ICON_DIR = ROOT / "Assets" / "icons"
UI_DIR = ROOT / "Assets" / "ui"
SCALE = 3


def hex_to_rgba(value: str, alpha: int = 255) -> tuple[int, int, int, int]:
    value = value.lstrip("#")
    return (int(value[0:2], 16), int(value[2:4], 16), int(value[4:6], 16), alpha)


def font(size: int, bold: bool = False) -> ImageFont.ImageFont:
    candidates = [
        "C:/Windows/Fonts/arialbd.ttf" if bold else "C:/Windows/Fonts/arial.ttf",
        "C:/Windows/Fonts/segoeuib.ttf" if bold else "C:/Windows/Fonts/segoeui.ttf",
    ]
    for candidate in candidates:
        try:
            return ImageFont.truetype(candidate, size * SCALE)
        except OSError:
            pass
    return ImageFont.load_default()


def canvas(width: int, height: int) -> tuple[Image.Image, ImageDraw.ImageDraw]:
    image = Image.new("RGBA", (width * SCALE, height * SCALE), (0, 0, 0, 0))
    return image, ImageDraw.Draw(image)


def p(points: Iterable[tuple[int, int]]) -> list[tuple[int, int]]:
    return [(x * SCALE, y * SCALE) for x, y in points]


def rect(x: int, y: int, w: int, h: int) -> tuple[int, int, int, int]:
    return (x * SCALE, y * SCALE, (x + w) * SCALE, (y + h) * SCALE)


def center_text(draw: ImageDraw.ImageDraw, xy: tuple[int, int], text: str, fill: str, size: int, bold: bool = True) -> None:
    fnt = font(size, bold)
    sx, sy = xy[0] * SCALE, xy[1] * SCALE
    box = draw.textbbox((0, 0), text, font=fnt)
    draw.text((sx - (box[2] - box[0]) / 2, sy - (box[3] - box[1]) / 2), text, font=fnt, fill=hex_to_rgba(fill))


def save(image: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image = image.resize((image.width // SCALE, image.height // SCALE), Image.Resampling.LANCZOS)
    image.save(path)


def building(path: Path, accent: str, symbol: str) -> None:
    image, draw = canvas(256, 256)
    shadow = Image.new("RGBA", image.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.polygon(p([(58, 100), (128, 62), (198, 100), (128, 140)]), fill=(0, 0, 0, 90))
    sd.polygon(p([(58, 100), (128, 140), (128, 210), (58, 168)]), fill=(0, 0, 0, 90))
    sd.polygon(p([(198, 100), (128, 140), (128, 210), (198, 168)]), fill=(0, 0, 0, 90))
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(4 * SCALE)))

    draw.polygon(p([(54, 92), (128, 52), (202, 92), (128, 132)]), fill=hex_to_rgba("#cbdbe2"), outline=hex_to_rgba("#e8f4f7"))
    draw.line(p([(54, 92), (128, 52), (202, 92), (128, 132), (54, 92)]), fill=hex_to_rgba("#e8f4f7"), width=4 * SCALE)
    draw.polygon(p([(54, 92), (128, 132), (128, 204), (54, 162)]), fill=hex_to_rgba("#2f4953"))
    draw.polygon(p([(202, 92), (128, 132), (128, 204), (202, 162)]), fill=hex_to_rgba("#4f6670"))
    draw.line(p([(54, 92), (128, 132), (128, 204), (54, 162), (54, 92)]), fill=hex_to_rgba("#b7ced7"), width=4 * SCALE)
    draw.line(p([(202, 92), (128, 132), (128, 204), (202, 162), (202, 92)]), fill=hex_to_rgba("#b7ced7"), width=4 * SCALE)
    draw.polygon(p([(74, 110), (128, 140), (128, 184), (74, 154)]), fill=hex_to_rgba("#1c2a30", 120))
    draw.polygon(p([(182, 110), (128, 140), (128, 184), (182, 154)]), fill=hex_to_rgba("#7892a0", 80))
    draw.rounded_rectangle(rect(111, 126, 34, 50), radius=6 * SCALE, fill=hex_to_rgba(accent), outline=hex_to_rgba("#ffe6bd"), width=3 * SCALE)
    draw.ellipse(rect(112, 135, 32, 32), fill=hex_to_rgba("#111a1f", 90))
    center_text(draw, (128, 151), symbol, "#fff4da", 24)
    save(image, path)


def icon(path: Path, accent: str, symbol: str, shape: str) -> None:
    image, draw = canvas(256, 256)
    if shape == "diamond":
        draw.polygon(p([(128, 28), (228, 128), (128, 228), (28, 128)]), fill=hex_to_rgba("#243942"), outline=hex_to_rgba("#c5d8df"))
        draw.line(p([(128, 28), (228, 128), (128, 228), (28, 128), (128, 28)]), fill=hex_to_rgba("#c5d8df"), width=8 * SCALE)
    elif shape == "hex":
        draw.polygon(p([(76, 34), (180, 34), (232, 128), (180, 222), (76, 222), (24, 128)]), fill=hex_to_rgba("#243942"), outline=hex_to_rgba("#c5d8df"))
        draw.line(p([(76, 34), (180, 34), (232, 128), (180, 222), (76, 222), (24, 128), (76, 34)]), fill=hex_to_rgba("#c5d8df"), width=8 * SCALE)
    else:
        draw.ellipse(rect(32, 32, 192, 192), fill=hex_to_rgba("#243942"), outline=hex_to_rgba("#c5d8df"), width=8 * SCALE)
    draw.ellipse(rect(64, 64, 128, 128), fill=hex_to_rgba(accent, 235))
    draw.ellipse(rect(84, 84, 88, 88), fill=hex_to_rgba("#101a1f", 82))
    center_text(draw, (128, 130), symbol, "#fff4da", 46)
    save(image, path)


def ui_panel(path: Path) -> None:
    image, draw = canvas(512, 320)
    draw.rounded_rectangle(rect(8, 8, 496, 304), radius=12 * SCALE, fill=hex_to_rgba("#18252b"), outline=hex_to_rgba("#8fb0bd"), width=4 * SCALE)
    draw.rectangle(rect(24, 24, 464, 48), fill=hex_to_rgba("#263a43"))
    draw.rectangle(rect(28, 88, 456, 2), fill=hex_to_rgba("#ff9b42"))
    for y, w, a in [(110, 180, 92), (140, 320, 58), (170, 260, 58)]:
        draw.rectangle(rect(32, y, w, 16), fill=hex_to_rgba("#8fb0bd", a))
    save(image, path)


def ui_warning(path: Path) -> None:
    image, draw = canvas(512, 96)
    draw.rounded_rectangle(rect(6, 10, 500, 76), radius=8 * SCALE, fill=hex_to_rgba("#33191a"), outline=hex_to_rgba("#f46060"), width=4 * SCALE)
    draw.polygon(p([(28, 48), (58, 22), (88, 48), (58, 74)]), fill=hex_to_rgba("#f46060"))
    draw.rectangle(rect(112, 34, 360, 8), fill=hex_to_rgba("#f6c7a4", 128))
    draw.rectangle(rect(112, 54, 280, 8), fill=hex_to_rgba("#f6c7a4", 76))
    save(image, path)


def ui_route(path: Path) -> None:
    image, draw = canvas(512, 180)
    draw.rounded_rectangle(rect(8, 8, 496, 164), radius=10 * SCALE, fill=hex_to_rgba("#1d2b32"), outline=hex_to_rgba("#8fb0bd"), width=4 * SCALE)
    draw.ellipse(rect(44, 64, 52, 52), fill=hex_to_rgba("#a6b4ff"))
    draw.ellipse(rect(416, 64, 52, 52), fill=hex_to_rgba("#5e7985"))
    draw.line(p([(104, 90), (180, 36), (304, 144), (408, 90)]), fill=hex_to_rgba("#c9dce3"), width=7 * SCALE)
    draw.rectangle(rect(132, 30, 250, 14), fill=hex_to_rgba("#8fb0bd", 114))
    draw.rectangle(rect(132, 136, 180, 14), fill=hex_to_rgba("#8fb0bd", 64))
    save(image, path)


def ui_badge(path: Path) -> None:
    image, draw = canvas(256, 128)
    draw.polygon(p([(24, 64), (64, 18), (192, 18), (232, 64), (192, 110), (64, 110)]), fill=hex_to_rgba("#1d2b32"), outline=hex_to_rgba("#c9dce3"))
    draw.line(p([(24, 64), (64, 18), (192, 18), (232, 64), (192, 110), (64, 110), (24, 64)]), fill=hex_to_rgba("#c9dce3"), width=5 * SCALE)
    draw.polygon(p([(72, 64), (96, 38), (160, 38), (184, 64), (160, 90), (96, 90)]), fill=hex_to_rgba("#ff9b42"))
    draw.ellipse(rect(110, 46, 36, 36), fill=hex_to_rgba("#fff4da", 140))
    save(image, path)


def main() -> None:
    buildings = [
        ("building_heat_core.png", "#ff9b42", "H"),
        ("building_shelter.png", "#7fb6c7", "S"),
        ("building_workshop.png", "#c9a15a", "W"),
        ("building_depot.png", "#8fb0bd", "D"),
        ("building_oxygen_unit.png", "#73d4d1", "O"),
        ("building_generator.png", "#ffd166", "G"),
        ("building_greenhouse.png", "#7ac77e", "F"),
        ("building_transport_depot.png", "#a6b4ff", "T"),
        ("building_heater_relay.png", "#ffb05f", "R"),
        ("building_maintenance.png", "#d0d7dc", "M"),
    ]
    icons = [
        ("icon_fuel.png", "#ff9b42", "F", "hex"),
        ("icon_food.png", "#7ac77e", "+", "circle"),
        ("icon_oxygen.png", "#73d4d1", "O", "circle"),
        ("icon_power.png", "#ffd166", "P", "diamond"),
        ("icon_metal.png", "#9eabb2", "M", "hex"),
        ("icon_parts.png", "#c9a15a", "*", "hex"),
        ("icon_water_ice.png", "#8fd3ff", "I", "diamond"),
        ("icon_cold_danger.png", "#5aa7ff", "!", "diamond"),
        ("icon_route_danger.png", "#f46060", "!", "hex"),
        ("icon_repair.png", "#d0d7dc", "R", "circle"),
    ]

    for filename, accent, symbol in buildings:
        building(BUILDING_DIR / filename, accent, symbol)
    for filename, accent, symbol, shape in icons:
        icon(ICON_DIR / filename, accent, symbol, shape)
    ui_panel(UI_DIR / "ui_panel_frame.png")
    ui_warning(UI_DIR / "ui_warning_strip.png")
    ui_route(UI_DIR / "ui_route_card.png")
    ui_badge(UI_DIR / "ui_phase_badge.png")
    print(f"Generated {len(buildings) + len(icons) + 4} PNG runtime assets.")


if __name__ == "__main__":
    main()
