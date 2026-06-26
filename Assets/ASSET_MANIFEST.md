# 霜线边关资产清单

本项目当前 Unity 运行页只允许使用元代北方边关可成立的资产语言。运行页禁止出现现代工业钢管、压力表、阀门、电线、电灯、屏幕、锅炉、储罐、工厂机器、枪械、科幻件或西式奇幻道具。

详细规则见 `docs/HISTORICAL_ASSET_RULES.md`。

## 当前 Unity 运行资产

### 背景

- `Assets/backgrounds/bg_yuan_frontier_cutaway.png` - 元代北方边塞雪山、驿站与地下剖面背景，用作运行页主背景层。

### 地块

- `Assets/tiles/tile_frozen_earth.png` - 冻土/山体可挖地块。
- `Assets/tiles/tile_coal_vein.png` - 煤脉。
- `Assets/tiles/tile_timber_floor.png` - 木地板。
- `Assets/tiles/tile_ladder.png` - 木梯。
- `Assets/tiles/tile_water.png` - 石槽/木槽蓄水与融雪水路。
- `Assets/tiles/tile_bed.png` - 木床与草铺。

### 设施

- `Assets/facilities/facility_earth_furnace.png` - 夯土地炉。
- `Assets/facilities/facility_flue_vent.png` - 砖/陶烟道。
- `Assets/facilities/facility_storage.png` - 陶瓮、木桶、竹筐仓储。
- `Assets/facilities/facility_research_desk.png` - 纸卷、算筹、木案组成的研造桌。

### 居民职业

- `Assets/workers/worker_digger.png` - 挖工，镐与煤石。
- `Assets/workers/worker_builder.png` - 匠作，木柱与绳结。
- `Assets/workers/worker_hauler.png` - 搬运，背篓与煤炭。
- `Assets/workers/worker_furnace_tender.png` - 炉工，火钳与煤篮。
- `Assets/workers/worker_researcher.png` - 书吏/研造，纸卷与袍服。
- `Assets/workers/worker_guard.png` - 护军，皮甲/札甲与长兵。

### 道具与覆盖层

- `Assets/props/prop_lantern.png` - 纸/陶/铜灯笼。
- `Assets/props/prop_surface_hut.png` - 雪覆木构驿舍。
- `Assets/props/prop_watchtower.png` - 木构望楼。
- `Assets/props/prop_grain_jars.png` - 陶瓮、木桶、竹筐。
- `Assets/props/prop_timber_rope_bundle.png` - 木料与草绳。
- `Assets/props/prop_coal_basket.png` - 煤篮。
- `Assets/props/prop_hidden_relic.png` - 地层遗物/旧烽燧残件。
- `Assets/props/prop_timber_support.png` - 木支架。
- `Assets/overlays/overlay_smoke_puff.png` - 烟气。
- `Assets/overlays/overlay_cold_air.png` - 冷气团。
- `Assets/overlays/overlay_ice_fissure.png` - 冰裂/冻层异常。

### UI 资产

- `Assets/ui/ui_top_bar_frame.png` - 木/纸/墨边顶栏框。
- `Assets/ui/ui_tool_button_frame.png` - 工具按钮框。
- `Assets/ui/ui_resource_counter_frame.png` - 资源计数框。
- `Assets/ui/ui_event_panel_frame.png` - 事件/侧栏面板框。

## 源图与切图工具

- `art/concepts/yuan_colony_cutaway_gameplay_historical_v2.png` - 元代寒地剖面玩法概念图。
- `art/generated/yuan_runtime_sprite_sheet_historical_v2.png` - 当前地块、设施、居民雪碧表。
- `art/generated/yuan_environment_prop_sheet_historical_v2.png` - 当前 UI、道具、环境覆盖层雪碧表。
- `art/generated/bg_yuan_frontier_cutaway_source.png` - 当前 Unity 背景图源图备份。
- `tools/split_yuan_sprite_sheet.py` - 从居民/设施/地块雪碧表切出 Unity PNG。
- `tools/split_yuan_prop_sheet.py` - 从 UI/道具/覆盖层雪碧表切出 Unity PNG。
- `tools/build_asset_preview.py` - 生成 `art/generated/historical_runtime_assets_preview.png` 预览板。

## 质量门槛

- 风格：中式寒地边关，材质以夯土、木梁、陶器、石槽、草绳、毡布、皮革、手锻铁器、纸卷、炭薪、积雪、烟尘为主。
- 可读性：所有运行资产在格子尺寸下必须能区分玩法职责。
- 一致性：同一批运行资产必须来自同一时代、同一材质语汇、同一光照方向。
- 运行集：Unity `FrostlinePlayableSlice` 只加载本清单中的当前运行资产。
