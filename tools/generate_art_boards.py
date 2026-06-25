from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "art" / "concepts"
ASSETS = ROOT / "Assets"


def rgba(value: str, alpha: int = 255) -> tuple[int, int, int, int]:
    value = value.lstrip("#")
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


def paste_fit(base: Image.Image, path: Path, box: tuple[int, int, int, int], alpha: int = 255) -> None:
    x, y, w, h = box
    image = fit(path, (w, h))
    if alpha < 255:
        image.putalpha(image.getchannel("A").point(lambda p: p * alpha // 255))
    base.alpha_composite(image, (x, y))


def text(draw: ImageDraw.ImageDraw, xy: tuple[int, int], value: str, size: int, fill: str, bold: bool = False) -> None:
    draw.text(xy, value, font=font(size, bold), fill=rgba(fill))


def panel(draw: ImageDraw.ImageDraw, box: tuple[int, int, int, int], fill: str = "#111d23", outline: str = "#8fb0bd") -> None:
    draw.rounded_rectangle(box, radius=8, fill=rgba(fill, 226), outline=rgba(outline, 150), width=2)


def gameplay_mockup() -> Path:
    image = Image.new("RGBA", (1280, 720), rgba("#0c151a"))
    draw = ImageDraw.Draw(image)

    for y in range(0, 720, 42):
        draw.line((0, y, 1280, y + 24), fill=rgba("#8fb0bd", 18), width=1)
    ridge = [(0, 326), (160, 268), (340, 312), (520, 250), (720, 318), (920, 282), (1280, 330), (1280, 720), (0, 720)]
    draw.polygon(ridge, fill=rgba("#14242b"))
    draw.line((0, 326, 1280, 330), fill=rgba("#c9dce3", 60), width=3)

    panel(draw, (16, 12, 1264, 96), "#101a1f")
    text(draw, (36, 24), "Frostline Core - 美术示意 / 运营屏幕", 24, "#f2f7f9", True)
    text(draw, (38, 60), "目标：基地工程生存 + 外部运输 SLG 压力", 15, "#9fb9c4")

    resource_items = [
        ("icons/icon_fuel.png", "Fuel 170"),
        ("icons/icon_food.png", "Food 115"),
        ("icons/icon_oxygen.png", "O2 105"),
        ("icons/icon_power.png", "Power 60"),
        ("icons/icon_parts.png", "Parts 14"),
    ]
    x = 420
    for icon_path, label in resource_items:
        panel(draw, (x, 25, x + 118, 78), "#18252b", "#334b55")
        paste_fit(image, ASSETS / icon_path, (x + 8, 34, 34, 34))
        text(draw, (x + 48, 39), label, 15, "#f2f7f9", True)
        x += 126

    panel(draw, (16, 112, 382, 296), "#111d23")
    text(draw, (36, 132), "Command", 20, "#f2f7f9", True)
    for idx, label in enumerate(["Step Tick", "Boost Heat", "Route Safety", "Repair"]):
        bx = 36 + (idx % 2) * 162
        by = 172 + (idx // 2) * 54
        draw.rounded_rectangle((bx, by, bx + 148, by + 38), radius=6, fill=rgba("#253941"), outline=rgba("#8fb0bd", 120), width=1)
        text(draw, (bx + 16, by + 8), label, 14, "#dbe9ee", True)
    paste_fit(image, ASSETS / "ui/ui_warning_strip.png", (34, 258, 320, 54), 230)

    deck = (38, 426, 710, 610)
    draw.rectangle(deck, fill=rgba("#18252b"))
    draw.rectangle(deck, outline=rgba("#8fb0bd"), width=2)
    draw.line((72, 522, 638, 522), fill=rgba("#ffb35c", 130), width=8)
    draw.line((72, 522, 638, 522), fill=rgba("#ffe2b8", 80), width=3)

    building_dir = ASSETS / "art/final/buildings"
    paste_fit(image, building_dir / "building_shelter.png", (78, 452, 126, 126))
    paste_fit(image, building_dir / "building_workshop.png", (258, 452, 126, 126))
    paste_fit(image, building_dir / "building_depot.png", (438, 452, 126, 126))
    draw.ellipse((114, 470, 298, 654), fill=rgba("#ff9b42", 42))
    paste_fit(image, building_dir / "building_heat_core.png", (132, 488, 148, 148))
    paste_fit(image, building_dir / "building_oxygen_unit.png", (610, 430, 82, 82), 120)
    paste_fit(image, building_dir / "building_generator.png", (614, 525, 82, 82), 120)
    paste_fit(image, building_dir / "building_greenhouse.png", (46, 526, 82, 82), 120)
    text(draw, (74, 630), "基地层：温度 / 氧气 / 电力 / 维修 / 居民工作", 16, "#dbe9ee")

    panel(draw, (752, 344, 1226, 626), "#111d23")
    paste_fit(image, building_dir / "building_transport_depot.png", (780, 382, 92, 92))
    nodes = [(840, 428), (982, 380), (1064, 502), (1188, 444)]
    for a, b in zip(nodes, nodes[1:]):
        draw.line((a[0], a[1], b[0], b[1]), fill=rgba("#88a8b8"), width=6)
        draw.line((a[0], a[1], b[0], b[1]), fill=rgba("#e8f4f7", 80), width=2)
    for i, point in enumerate(nodes, 1):
        draw.ellipse((point[0] - 20, point[1] - 20, point[0] + 20, point[1] + 20), fill=rgba("#243942"), outline=rgba("#c4d7df"), width=2)
        draw.ellipse((point[0] - 7, point[1] - 7, point[0] + 7, point[1] + 7), fill=rgba("#ffb35c"))
        text(draw, (point[0] - 14, point[1] + 28), f"N{i}", 13, "#ffffff")
    text(draw, (784, 548), "Ice Road Alpha   ETA 6   Fuel line", 15, "#dbe9ee")
    text(draw, (784, 574), "Depot Run Beta   ETA 9   Food line", 15, "#dbe9ee")
    text(draw, (784, 604), "外部 SLG 层：路线风险、发车时机、资源回补", 15, "#9fb9c4")

    for x in range(-80, 1280, 86):
        draw.line((x, 0, x + 180, 720), fill=rgba("#e8f4f7", 35), width=2)

    path = OUT / "frostline_gameplay_mockup.png"
    OUT.mkdir(parents=True, exist_ok=True)
    image.convert("RGB").save(path, quality=95)
    return path


def asset_board() -> Path:
    image = Image.new("RGBA", (1600, 1000), rgba("#0c151a"))
    draw = ImageDraw.Draw(image)
    text(draw, (48, 36), "Frostline Core - 基础美术资产板", 34, "#f2f7f9", True)
    text(draw, (50, 86), "冷色工业生存 + 琥珀热源 + 红色路线危险。SVG 为源文件，PNG 为 Godot 运行资产。", 20, "#9fb9c4")

    sections = [
        ("Buildings", ASSETS / "art/final/buildings", 48, 150, 5, 170),
        ("Resource Icons", ASSETS / "icons", 48, 630, 5, 118),
        ("UI Frames", ASSETS / "ui", 1030, 150, 2, 240),
    ]
    for title, folder, sx, sy, cols, cell in sections:
        text(draw, (sx, sy - 42), title, 24, "#f2f7f9", True)
        files = sorted(folder.glob("*.png"))
        for idx, path in enumerate(files):
            col = idx % cols
            row = idx // cols
            x = sx + col * cell
            y = sy + row * (cell + 42)
            panel(draw, (x, y, x + cell - 18, y + cell - 18), "#111d23")
            paste_fit(image, path, (x + 18, y + 14, cell - 54, cell - 54))
            label = path.stem.replace("building_", "").replace("icon_", "").replace("ui_", "").replace("_", " ")
            text(draw, (x + 8, y + cell - 2), label[:22], 14, "#dbe9ee")

    palette = [
        ("Ice", "#8fb0bd"),
        ("Metal", "#243942"),
        ("Heat", "#ff9b42"),
        ("Life", "#7ac77e"),
        ("Oxygen", "#73d4d1"),
        ("Risk", "#f46060"),
    ]
    text(draw, (1030, 710), "Palette", 24, "#f2f7f9", True)
    for idx, (name, color) in enumerate(palette):
        x = 1030 + (idx % 3) * 170
        y = 760 + (idx // 3) * 86
        draw.rounded_rectangle((x, y, x + 138, y + 48), radius=6, fill=rgba(color))
        text(draw, (x, y + 56), name, 16, "#dbe9ee")

    path = OUT / "frostline_basic_asset_board.png"
    OUT.mkdir(parents=True, exist_ok=True)
    image.convert("RGB").save(path, quality=95)
    return path


def main() -> None:
    print(gameplay_mockup())
    print(asset_board())


if __name__ == "__main__":
    main()
