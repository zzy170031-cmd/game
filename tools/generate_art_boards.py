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
        "C:/Windows/Fonts/simhei.ttf",
        "C:/Windows/Fonts/arialbd.ttf" if bold else "C:/Windows/Fonts/arial.ttf",
    ]
    for candidate in candidates:
        try:
            return ImageFont.truetype(candidate, size)
        except OSError:
            pass
    return ImageFont.load_default()


def text(draw: ImageDraw.ImageDraw, xy: tuple[int, int], value: str, size: int, fill: str, bold: bool = False) -> None:
    draw.text(xy, value, font=font(size, bold), fill=rgba(fill))


def panel(draw: ImageDraw.ImageDraw, box: tuple[int, int, int, int], fill: str = "#122016", outline: str = "#8f7650") -> None:
    draw.rounded_rectangle(box, radius=8, fill=rgba(fill, 235), outline=rgba(outline, 170), width=2)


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


LABELS = {
    "tile_frozen_earth.png": "冻土",
    "tile_coal_vein.png": "煤脉",
    "tile_timber_floor.png": "木地",
    "tile_ladder.png": "木梯",
    "tile_water.png": "石槽水路",
    "tile_bed.png": "草铺木床",
    "facility_earth_furnace.png": "夯土地炉",
    "facility_flue_vent.png": "陶砖烟道",
    "facility_storage.png": "陶瓮仓",
    "facility_research_desk.png": "研造木案",
    "worker_digger.png": "挖工",
    "worker_builder.png": "匠作",
    "worker_hauler.png": "搬运",
    "worker_furnace_tender.png": "炉工",
    "worker_researcher.png": "书记",
    "worker_guard.png": "护军",
    "prop_grain_jars.png": "粮瓮竹筐",
    "prop_timber_rope_bundle.png": "木料草绳",
    "prop_coal_basket.png": "煤篮",
    "prop_hidden_relic.png": "地层遗物",
    "prop_surface_hut.png": "雪覆驿舍",
    "prop_watchtower.png": "木构望楼",
    "prop_lantern.png": "灯笼",
    "prop_timber_support.png": "木支架",
    "overlay_smoke_puff.png": "烟气",
    "overlay_cold_air.png": "冷气团",
    "overlay_ice_fissure.png": "冰裂异常",
}


def asset_board() -> Path:
    image = Image.new("RGBA", (1600, 1280), rgba("#0f160f"))
    draw = ImageDraw.Draw(image)

    text(draw, (54, 42), "霜线边关 - 元代边塞运行资产板", 36, "#f3ead0", True)
    text(draw, (56, 92), "统一材质：夯土、旧木、陶器、石槽、草绳、炭薪、烟气、积雪。禁止现代钢管、电线、仪表和枪械。", 20, "#cbbd93")

    groups = [
        ("地块", ASSETS / "tiles", 54, 170, 3, 178, [
            "tile_frozen_earth.png",
            "tile_coal_vein.png",
            "tile_timber_floor.png",
            "tile_ladder.png",
            "tile_water.png",
            "tile_bed.png",
        ]),
        ("设施", ASSETS / "facilities", 54, 690, 4, 178, [
            "facility_earth_furnace.png",
            "facility_flue_vent.png",
            "facility_storage.png",
            "facility_research_desk.png",
        ]),
        ("职业", ASSETS / "workers", 820, 170, 3, 178, [
            "worker_digger.png",
            "worker_builder.png",
            "worker_hauler.png",
            "worker_furnace_tender.png",
            "worker_researcher.png",
            "worker_guard.png",
        ]),
        ("道具", ASSETS / "props", 820, 690, 4, 150, [
            "prop_grain_jars.png",
            "prop_timber_rope_bundle.png",
            "prop_coal_basket.png",
            "prop_hidden_relic.png",
            "prop_surface_hut.png",
            "prop_watchtower.png",
            "prop_lantern.png",
            "prop_timber_support.png",
        ]),
    ]

    for title, folder, sx, sy, cols, cell, names in groups:
        text(draw, (sx, sy - 44), title, 26, "#f3ead0", True)
        files = [folder / name for name in names if (folder / name).exists()]
        for idx, path in enumerate(files):
            col = idx % cols
            row = idx // cols
            x = sx + col * cell
            y = sy + row * (cell + 42)
            panel(draw, (x, y, x + cell - 18, y + cell - 18))
            paste_fit(image, path, (x + 14, y + 10, cell - 46, cell - 48))
            label = LABELS.get(path.name, path.stem)
            text(draw, (x + 8, y + cell - 2), label[:16], 16, "#e6d6ad")

    overlay_names = [
        "overlay_smoke_puff.png",
        "overlay_cold_air.png",
        "overlay_ice_fissure.png",
    ]
    text(draw, (820, 1060), "隐藏事件提示", 24, "#f3ead0", True)
    for idx, name in enumerate(overlay_names):
        path = ASSETS / "overlays" / name
        if not path.exists():
            continue
        x = 820 + idx * 236
        y = 1110
        panel(draw, (x, y, x + 210, y + 92))
        paste_fit(image, path, (x + 16, y + 10, 72, 72))
        text(draw, (x + 100, y + 34), LABELS.get(path.name, path.stem), 16, "#e6d6ad")

    OUT.mkdir(parents=True, exist_ok=True)
    path = OUT / "yuan_runtime_asset_board.png"
    image.convert("RGB").save(path, quality=95)
    return path


def playable_board() -> Path:
    image = Image.new("RGBA", (1600, 900), rgba("#0f160f"))
    draw = ImageDraw.Draw(image)
    text(draw, (54, 42), "霜线边关 - 可玩切片视觉目标", 36, "#f3ead0", True)
    text(draw, (56, 94), "画面第一优先级是格子剖面、居民自动工单、烟/热/空气压力、隐藏地块事件。", 20, "#cbbd93")

    concept = ROOT / "art" / "concepts" / "yuan_colony_cutaway_gameplay_historical_v2.png"
    preview = ROOT / "art" / "generated" / "historical_runtime_assets_preview.png"
    screenshot = ROOT / "builds" / "unity_game_view_after_play.png"

    panel(draw, (54, 150, 816, 800))
    if concept.exists():
        paste_fit(image, concept, (80, 178, 710, 590))
    text(draw, (76, 810), "概念方向：山体剖面 + 驿站遗址 + 夯土地炉 + 木构空间", 18, "#e6d6ad")

    panel(draw, (860, 150, 1546, 470))
    if screenshot.exists():
        paste_fit(image, screenshot, (884, 176, 638, 250))
    text(draw, (882, 482), "当前 Unity 运行页：已接入时代资产，下一步转为更精细的 SpriteRenderer/Canvas UI。", 18, "#e6d6ad")

    panel(draw, (860, 540, 1546, 800))
    if preview.exists():
        paste_fit(image, preview, (882, 562, 638, 206))
    text(draw, (882, 812), "运行资产必须同批次、同材质、同光照，不能混入旧工业首版。", 18, "#e6d6ad")

    OUT.mkdir(parents=True, exist_ok=True)
    path = OUT / "yuan_playable_visual_target.png"
    image.convert("RGB").save(path, quality=95)
    return path


def main() -> None:
    print(asset_board())
    print(playable_board())


if __name__ == "__main__":
    main()
