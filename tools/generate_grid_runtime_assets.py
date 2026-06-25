from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "Assets"
GRID_DIR = ASSETS / "tiles"
FACILITY_DIR = ASSETS / "facilities"
WORKER_DIR = ASSETS / "workers"
OVERLAY_DIR = ASSETS / "overlays"
UI_DIR = ASSETS / "ui"

SCALE = 4


def c(hex_value: str, alpha: int = 255) -> tuple[int, int, int, int]:
    value = hex_value.lstrip("#")
    return (int(value[0:2], 16), int(value[2:4], 16), int(value[4:6], 16), alpha)


def sc(value: int) -> int:
    return value * SCALE


def box(x: int, y: int, w: int, h: int) -> tuple[int, int, int, int]:
    return (sc(x), sc(y), sc(x + w), sc(y + h))


def pts(values: list[tuple[int, int]]) -> list[tuple[int, int]]:
    return [(sc(x), sc(y)) for x, y in values]


def new(size: tuple[int, int]) -> tuple[Image.Image, ImageDraw.ImageDraw]:
    image = Image.new("RGBA", (sc(size[0]), sc(size[1])), (0, 0, 0, 0))
    return image, ImageDraw.Draw(image)


def save(image: Image.Image, path: Path, size: tuple[int, int]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image = image.resize(size, Image.Resampling.NEAREST)
    image.save(path)


def tile(path: Path, base: str, shade: str, light: str, kind: str) -> None:
    image, draw = new((64, 64))
    draw.rectangle(box(0, 0, 64, 64), fill=c(base))
    if kind == "earth":
        for y in range(8, 64, 9):
            draw.line((sc(0), sc(y), sc(64), sc(y + ((y // 9) % 3) - 1)), fill=c(shade), width=sc(1))
        for x, y in [(9, 18), (28, 34), (48, 14), (52, 48), (18, 53)]:
            draw.rectangle(box(x, y, 2, 2), fill=c(light, 150))
    elif kind == "rock":
        draw.rectangle(box(0, 0, 64, 64), fill=c(base))
        draw.polygon(pts([(8, 42), (16, 15), (36, 7), (55, 25), (50, 52), (25, 58)]), fill=c(shade))
        draw.line(pts([(16, 15), (28, 39), (55, 25)]), fill=c(light, 120), width=sc(1))
    elif kind == "coal":
        draw.rectangle(box(0, 0, 64, 64), fill=c("#171713"))
        draw.polygon(pts([(10, 44), (20, 12), (42, 10), (58, 28), (48, 55), (23, 58)]), fill=c("#282d2c"))
        draw.line(pts([(20, 12), (29, 42), (58, 28)]), fill=c("#64706e", 120), width=sc(1))
        for x, y in [(17, 48), (38, 24), (46, 48)]:
            draw.rectangle(box(x, y, 2, 2), fill=c("#9fb3ae", 130))
    elif kind == "floor":
        draw.rectangle(box(0, 0, 64, 64), fill=c("#5a3d25"))
        for y in [16, 32, 48]:
            draw.line((sc(0), sc(y), sc(64), sc(y)), fill=c("#9c6b3e"), width=sc(1))
        for x in [12, 30, 48]:
            draw.line((sc(x), sc(0), sc(x - 6), sc(64)), fill=c("#2b1d14", 150), width=sc(1))
        draw.rectangle(box(0, 0, 64, 64), outline=c("#8b6240", 180), width=sc(1))
    elif kind == "ladder":
        draw.rectangle(box(0, 0, 64, 64), fill=c("#17211d", 0))
        draw.line((sc(23), sc(6), sc(23), sc(58)), fill=c("#ba874a"), width=sc(4))
        draw.line((sc(41), sc(6), sc(41), sc(58)), fill=c("#ba874a"), width=sc(4))
        for y in range(11, 59, 10):
            draw.line((sc(20), sc(y), sc(44), sc(y)), fill=c("#d7b56d"), width=sc(3))
    elif kind == "water":
        draw.rectangle(box(0, 18, 64, 46), fill=c("#1f6680", 210))
        draw.rectangle(box(0, 46, 64, 18), fill=c("#164455", 210))
        for x in range(-4, 65, 15):
            draw.arc(box(x, 13, 18, 14), 20, 160, fill=c("#8fc7d7", 180), width=sc(1))
    save(image, path, (64, 64))


def facility(path: Path, kind: str) -> None:
    image, draw = new((80, 80))
    if kind == "furnace":
        draw.rectangle(box(20, 38, 40, 25), fill=c("#4a2e1c"), outline=c("#b47a3d"), width=sc(2))
        draw.rectangle(box(26, 28, 28, 14), fill=c("#68523b"), outline=c("#c8a468"), width=sc(1))
        draw.ellipse(box(29, 41, 22, 16), fill=c("#e98633"))
        draw.ellipse(box(34, 45, 12, 9), fill=c("#ffd06b"))
        draw.rectangle(box(36, 9, 8, 22), fill=c("#725b44"))
        draw.rectangle(box(32, 5, 16, 5), fill=c("#9a8060"))
        draw.rectangle(box(18, 62, 44, 6), fill=c("#2b1d14"))
    elif kind == "flue":
        draw.rectangle(box(34, 6, 12, 61), fill=c("#8a7055"), outline=c("#c8b28d"), width=sc(2))
        draw.rectangle(box(26, 62, 28, 7), fill=c("#4c3b2b"))
        for y in [12, 25, 38]:
            draw.arc(box(20, y, 38, 18), 200, 330, fill=c("#aab5b0", 170), width=sc(2))
    elif kind == "storage":
        draw.rectangle(box(13, 48, 54, 15), fill=c("#4a3423"), outline=c("#b9874e"), width=sc(2))
        for x in [18, 34, 50]:
            draw.ellipse(box(x, 27, 12, 25), fill=c("#b48a59"), outline=c("#e0c08b"), width=sc(1))
        draw.rectangle(box(11, 62, 58, 5), fill=c("#2a1d14"))
    elif kind == "research":
        draw.rectangle(box(13, 49, 54, 12), fill=c("#5a3a22"), outline=c("#c29b62"), width=sc(1))
        draw.rectangle(box(25, 29, 30, 19), fill=c("#d7c095"), outline=c("#70593f"), width=sc(1))
        draw.line((sc(40), sc(29), sc(40), sc(48)), fill=c("#8c785e"), width=sc(1))
        draw.rectangle(box(18, 61, 8, 8), fill=c("#3a2618"))
        draw.rectangle(box(54, 61, 8, 8), fill=c("#3a2618"))
    save(image, path, (80, 80))


def worker(path: Path, coat: str, tool: str) -> None:
    image, draw = new((56, 72))
    draw.polygon(pts([(12, 14), (28, 4), (44, 14), (38, 21), (18, 21)]), fill=c("#5b4936"), outline=c("#c0a170"))
    draw.ellipse(box(18, 17, 20, 18), fill=c("#d2ad7d"), outline=c("#3a271b"), width=sc(1))
    draw.polygon(pts([(15, 35), (41, 35), (47, 60), (9, 60)]), fill=c(coat), outline=c("#16201b"))
    draw.rectangle(box(18, 59, 7, 10), fill=c("#2a2019"))
    draw.rectangle(box(31, 59, 7, 10), fill=c("#2a2019"))
    if tool == "pick":
        draw.line((sc(39), sc(32), sc(51), sc(19)), fill=c("#b8c9c9"), width=sc(2))
        draw.line((sc(45), sc(18), sc(55), sc(23)), fill=c("#b8c9c9"), width=sc(2))
    elif tool == "hammer":
        draw.line((sc(40), sc(34), sc(50), sc(23)), fill=c("#c19758"), width=sc(2))
        draw.rectangle(box(47, 18, 7, 8), fill=c("#9eb1b1"))
    elif tool == "coal":
        draw.ellipse(box(40, 39, 10, 10), fill=c("#171713"), outline=c("#8a9a98"), width=sc(1))
    elif tool == "book":
        draw.rectangle(box(39, 35, 12, 10), fill=c("#d5bc8a"), outline=c("#5c442d"), width=sc(1))
    elif tool == "spear":
        draw.line((sc(43), sc(62), sc(51), sc(16)), fill=c("#c19758"), width=sc(2))
        draw.polygon(pts([(51, 15), (56, 23), (48, 23)]), fill=c("#c8d4d4"))
    save(image, path, (56, 72))


def overlay(path: Path, tint: str, kind: str) -> None:
    image, draw = new((64, 64))
    draw.ellipse(box(8, 8, 48, 48), fill=c(tint, 92), outline=c(tint, 210), width=sc(2))
    if kind == "heat":
        draw.polygon(pts([(32, 14), (42, 32), (36, 50), (28, 48), (21, 36)]), fill=c("#ffc46b", 170))
    elif kind == "smoke":
        for x in [17, 28, 39]:
            draw.arc(box(x, 18, 18, 28), 95, 275, fill=c("#d0d6d3", 150), width=sc(2))
    elif kind == "air":
        for y in [22, 32, 42]:
            draw.arc(box(16, y, 34, 11), 180, 350, fill=c("#dbfffa", 160), width=sc(2))
    elif kind == "cold":
        draw.line((sc(32), sc(17), sc(32), sc(48)), fill=c("#dff6ff", 180), width=sc(2))
        draw.line((sc(18), sc(25), sc(46), sc(41)), fill=c("#dff6ff", 180), width=sc(2))
        draw.line((sc(46), sc(25), sc(18), sc(41)), fill=c("#dff6ff", 180), width=sc(2))
    save(image, path, (64, 64))


def ui(path: Path, accent: str, kind: str) -> None:
    image, draw = new((64, 64))
    draw.rounded_rectangle(box(6, 6, 52, 52), radius=sc(5), fill=c("#14201b"), outline=c("#839a91"), width=sc(2))
    draw.ellipse(box(18, 18, 28, 28), fill=c(accent))
    if kind == "dig":
        draw.line((sc(28), sc(40), sc(41), sc(22)), fill=c("#f4f0e8"), width=sc(3))
        draw.line((sc(36), sc(20), sc(48), sc(25)), fill=c("#f4f0e8"), width=sc(3))
    elif kind == "build":
        draw.rectangle(box(21, 34, 23, 8), fill=c("#f4f0e8"))
        draw.rectangle(box(28, 23, 9, 19), fill=c("#f4f0e8"))
    elif kind == "priority":
        draw.polygon(pts([(32, 16), (43, 39), (21, 39)]), fill=c("#f4f0e8"))
        draw.rectangle(box(29, 42, 6, 5), fill=c("#f4f0e8"))
    elif kind == "research":
        draw.rectangle(box(23, 23, 18, 19), fill=c("#f4f0e8"))
        draw.line((sc(32), sc(23), sc(32), sc(42)), fill=c("#5a766f"), width=sc(1))
    elif kind == "people":
        draw.ellipse(box(25, 20, 14, 14), fill=c("#f4f0e8"))
        draw.rectangle(box(22, 35, 20, 10), fill=c("#f4f0e8"))
    elif kind == "upgrade":
        draw.polygon(pts([(32, 17), (45, 31), (37, 31), (37, 45), (27, 45), (27, 31), (19, 31)]), fill=c("#f4f0e8"))
    save(image, path, (64, 64))


def main() -> None:
    tile_specs = [
        ("tile_frozen_earth.png", "#29383a", "#455554", "#9fb4b0", "earth"),
        ("tile_hard_rock.png", "#202928", "#394543", "#82908c", "rock"),
        ("tile_coal_vein.png", "#171713", "#282d2c", "#9fb3ae", "coal"),
        ("tile_timber_floor.png", "#5a3d25", "#9c6b3e", "#d2a66b", "floor"),
        ("tile_ladder.png", "#17211d", "#ba874a", "#d7b56d", "ladder"),
        ("tile_water.png", "#12313a", "#1f6680", "#8fc7d7", "water"),
    ]
    for filename, base, shade, light, kind in tile_specs:
        tile(GRID_DIR / filename, base, shade, light, kind)

    facility(FACILITY_DIR / "facility_earth_furnace.png", "furnace")
    facility(FACILITY_DIR / "facility_flue_vent.png", "flue")
    facility(FACILITY_DIR / "facility_storage.png", "storage")
    facility(FACILITY_DIR / "facility_research_desk.png", "research")

    worker(WORKER_DIR / "worker_digger.png", "#3f5a69", "pick")
    worker(WORKER_DIR / "worker_builder.png", "#66503a", "hammer")
    worker(WORKER_DIR / "worker_hauler.png", "#4d6148", "coal")
    worker(WORKER_DIR / "worker_furnace_tender.png", "#763f2e", "coal")
    worker(WORKER_DIR / "worker_researcher.png", "#3d4c66", "book")
    worker(WORKER_DIR / "worker_guard.png", "#5d493d", "spear")

    overlay(OVERLAY_DIR / "overlay_heat.png", "#e98633", "heat")
    overlay(OVERLAY_DIR / "overlay_smoke.png", "#65706d", "smoke")
    overlay(OVERLAY_DIR / "overlay_air.png", "#69c5bd", "air")
    overlay(OVERLAY_DIR / "overlay_cold.png", "#5aa7d6", "cold")

    ui(UI_DIR / "ui_tool_dig.png", "#8fb0bd", "dig")
    ui(UI_DIR / "ui_tool_build.png", "#c9a15a", "build")
    ui(UI_DIR / "ui_tool_priority.png", "#ffd166", "priority")
    ui(UI_DIR / "ui_tool_research.png", "#69c5bd", "research")
    ui(UI_DIR / "ui_tool_population.png", "#7ac77e", "people")
    ui(UI_DIR / "ui_tool_upgrade.png", "#e98633", "upgrade")

    print("Generated 26 aligned grid runtime assets.")


if __name__ == "__main__":
    main()
