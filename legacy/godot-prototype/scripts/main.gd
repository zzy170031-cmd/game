extends Node2D

const GridSimulationScript = preload("res://scripts/sim/grid_simulation.gd")

const TILE_SIZE = 24
const GRID_ORIGIN = Vector2(38, 150)
const GRID_W = GridSimulationScript.WIDTH * TILE_SIZE
const GRID_H = GridSimulationScript.HEIGHT * TILE_SIZE
const PANEL_X = 1128
const PANEL_W = 430

var simulation
var autoplay = true
var autoplay_accumulator = 0.0
var redraw_accumulator = 0.0
var animation_time = 0.0
var latest_snapshot: Dictionary = {}
var selected_tile = Vector2i(8, 16)
var active_tool = "inspect"
var event_log: Array = []

var tile_textures: Dictionary = {}
var facility_textures: Dictionary = {}
var worker_textures: Dictionary = {}
var overlay_textures: Dictionary = {}
var tool_textures: Dictionary = {}
var prop_textures: Dictionary = {}

var map_cache_texture: Texture2D
var map_cache_dirty = true
var worker_display_positions: Dictionary = {}
var worker_target_positions: Dictionary = {}

var event_markers = [
	{"pos": Vector2i(24, 13), "kind": "ancient_cache", "name": "封存陶匣"},
	{"pos": Vector2i(6, 21), "kind": "ice_pocket", "name": "冰水袋"},
	{"pos": Vector2i(31, 17), "kind": "old_bones", "name": "旧兽骨"},
	{"pos": Vector2i(34, 12), "kind": "stale_air", "name": "浊气腔"},
]

func _ready() -> void:
	DisplayServer.window_set_title("霜线边关")
	_load_art_textures()
	simulation = GridSimulationScript.new()
	simulation.event_logged.connect(_append_event)
	simulation.reset()
	_seed_opening_orders()
	for _i in range(8):
		simulation.step()
	latest_snapshot = simulation.snapshot()
	_sync_worker_targets(true)
	map_cache_dirty = true
	_append_event("开局：挖煤脉、修烟道、运煤、研造火工。")
	queue_redraw()

func _process(delta: float) -> void:
	animation_time += delta
	_update_worker_animation(delta)
	if autoplay:
		autoplay_accumulator += delta
	if autoplay and autoplay_accumulator >= 0.55:
		autoplay_accumulator = 0.0
		_step_simulation(1)
	redraw_accumulator += delta
	if redraw_accumulator >= 0.033:
		redraw_accumulator = 0.0
		queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse_pos = get_local_mouse_position()
		if _handle_button_click(mouse_pos):
			return
		var grid_pos = _screen_to_grid(mouse_pos)
		if _is_valid_grid_pos(grid_pos):
			_apply_tool_to_tile(grid_pos)
			return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE:
				_step_simulation(1)
			KEY_A:
				autoplay = not autoplay
			KEY_D:
				active_tool = "dig"
			KEY_B:
				active_tool = "floor"
			KEY_V:
				active_tool = "vent"
			KEY_R:
				_request_research()
			KEY_U:
				active_tool = "upgrade"
			KEY_P:
				_accept_population()
			KEY_ESCAPE:
				active_tool = "inspect"
		queue_redraw()

func _draw() -> void:
	var viewport_size = get_viewport_rect().size
	_draw_backdrop(viewport_size)
	_draw_top_bar()
	_draw_tool_bar()
	_draw_game_stage()
	_draw_side_panel()
	_draw_bottom_log()
	_draw_screen_vignette(viewport_size)

func _seed_opening_orders() -> void:
	simulation.mark_dig_rect(Vector2i(17, 14), Vector2i(20, 14), 8)
	simulation.place_blueprint(Vector2i(18, 16), "timber_floor", 7)
	simulation.place_blueprint(Vector2i(12, 6), "flue_vent", 8)
	simulation.request_haul_resource("coal", 8, simulation.find_building("earth_furnace"), 9)
	simulation.request_research("firecraft", 7)

func _step_simulation(count: int) -> void:
	for _i in range(count):
		simulation.step()
	latest_snapshot = simulation.snapshot()
	_sync_worker_targets(false)
	map_cache_dirty = true
	queue_redraw()

func _draw_backdrop(viewport_size: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, viewport_size), Color("#0f0c09"), true)
	draw_rect(Rect2(Vector2(16, 16), viewport_size - Vector2(32, 32)), Color("#1c1712"), true)
	draw_rect(Rect2(Vector2(22, 22), viewport_size - Vector2(44, 44)), Color("#2c2117", 0.18), false, 2.0)
	for x in range(0, int(viewport_size.x), 120):
		draw_line(Vector2(x, 136), Vector2(x + 220, viewport_size.y), Color("#b88a52", 0.045), 1.5)

func _draw_top_bar() -> void:
	var resources: Dictionary = latest_snapshot.get("resources", {})
	var capacity: Dictionary = latest_snapshot.get("capacity", {})
	draw_string(ThemeDB.fallback_font, Vector2(38, 52), "霜线边关：元代边塞营地", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#f4ead8"))
	draw_string(ThemeDB.fallback_font, Vector2(40, 80), "挖掘地层、搭建房间、调度居民、维持热量与空气", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#bcae96"))
	var badges = [
		["时刻", str(int(latest_snapshot.get("tick", 0)))],
		["人口", "%d/%d" % [int(capacity.get("population", 0)), int(capacity.get("supported", 0))]],
		["煤", str(int(resources.get("coal", 0)))],
		["粮", str(int(resources.get("grain", 0)))],
		["木", str(int(resources.get("timber", 0)))],
		["石", str(int(resources.get("stone", 0)))],
		["工具", str(int(resources.get("tools", 0)))],
	]
	var x = 548
	for badge in badges:
		_draw_badge(Vector2(x, 38), badge[0], badge[1])
		x += 92

func _draw_badge(pos: Vector2, label: String, value: String) -> void:
	var rect = Rect2(pos, Vector2(78, 46))
	draw_rect(rect, Color("#10150f", 0.94), true)
	draw_rect(rect, Color("#766247", 0.85), false, 1.0)
	draw_string(ThemeDB.fallback_font, pos + Vector2(8, 17), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#ab9f89"))
	draw_string(ThemeDB.fallback_font, pos + Vector2(8, 39), value, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#f6ecd8"))

func _draw_tool_bar() -> void:
	for item in _toolbar_items():
		var rect: Rect2 = item["rect"]
		var tool = String(item["tool"])
		var selected = tool == active_tool
		draw_rect(rect, Color("#222a20" if selected else "#121914", 0.96), true)
		draw_rect(rect, Color("#d4a451" if selected else "#655a49", 0.95), false, 2.0 if selected else 1.0)
		_draw_texture_fit(tool_textures.get(tool, tool_textures.get("dig")), Rect2(rect.position + Vector2(8, 7), Vector2(30, 30)))
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(46, 27), String(item["label"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#eee4d0"))

func _draw_game_stage() -> void:
	var stage_rect = Rect2(GRID_ORIGIN - Vector2(8, 8), Vector2(GRID_W + 16, GRID_H + 16))
	draw_rect(stage_rect, Color("#080907", 0.92), true)
	draw_rect(stage_rect, Color("#6e5c43", 0.75), false, 2.0)
	_draw_cached_map()
	_draw_surface_layer()
	_draw_unexplored_layer()
	_draw_event_markers()
	_draw_room_layer()
	_draw_buildings()
	_draw_workers()
	_draw_selection_and_orders()

func _draw_cached_map() -> void:
	if map_cache_dirty or map_cache_texture == null:
		_rebuild_map_cache()
	draw_texture(map_cache_texture, GRID_ORIGIN)

func _rebuild_map_cache() -> void:
	var image = Image.create(GRID_W, GRID_H, false, Image.FORMAT_RGBA8)
	image.fill(Color("#11100c"))
	for tile in latest_snapshot.get("tiles", []):
		var pos = Vector2i(int(tile["x"]), int(tile["y"]))
		var rect = Rect2i(pos.x * TILE_SIZE, pos.y * TILE_SIZE, TILE_SIZE, TILE_SIZE)
		var terrain = String(tile["terrain"])
		if terrain == "sky":
			image.fill_rect(rect, Color("#263942"))
		elif bool(tile["solid"]):
			if terrain == "coal_vein":
				image.fill_rect(rect, Color("#171616"))
				image.fill_rect(rect.grow(-5), Color("#30302d"))
			else:
				var shade = 0.10 + float((pos.x * 13 + pos.y * 7) % 5) * 0.015
				image.fill_rect(rect, Color("#34261c"))
				image.fill_rect(rect.grow(-1), Color("#6e5134", shade))
		else:
			if pos.x >= 24 and pos.y >= 9:
				image.fill_rect(rect, Color("#241910"))
			else:
				image.fill_rect(rect, Color("#4b3321"))
		if pos.x % 4 == 0:
			image.fill_rect(Rect2i(rect.position, Vector2i(1, TILE_SIZE)), Color("#090806", 0.12))
		if pos.y % 4 == 0:
			image.fill_rect(Rect2i(rect.position, Vector2i(TILE_SIZE, 1)), Color("#090806", 0.12))
	map_cache_texture = ImageTexture.create_from_image(image)
	map_cache_dirty = false

func _draw_surface_layer() -> void:
	var surface_y = GRID_ORIGIN.y + 5 * TILE_SIZE
	draw_line(Vector2(GRID_ORIGIN.x, surface_y), Vector2(GRID_ORIGIN.x + GRID_W, surface_y), Color("#d8cab2", 0.35), 3.0)
	_draw_texture_fit(prop_textures.get("surface_hut"), Rect2(Vector2(78, surface_y - 134), Vector2(220, 134)))
	_draw_texture_fit(prop_textures.get("fence"), Rect2(Vector2(330, surface_y - 88), Vector2(200, 92)))
	_draw_texture_fit(prop_textures.get("fence"), Rect2(Vector2(616, surface_y - 88), Vector2(200, 92)))
	_draw_texture_fit(prop_textures.get("watchtower"), Rect2(Vector2(858, surface_y - 158), Vector2(140, 156)))

func _draw_unexplored_layer() -> void:
	var rect = Rect2(_grid_to_screen(Vector2i(24, 9)), Vector2(15 * TILE_SIZE, 14 * TILE_SIZE))
	draw_rect(rect, Color("#14100c", 0.22), true)
	draw_rect(rect, Color("#af7a43", 0.24), false, 1.5)
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(16, 28), "未探地层", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#d8c39a", 0.84))
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(16, 52), "埋藏事件：封存物 / 冰水袋 / 兽骨 / 古室", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#baad94", 0.78))
	_draw_texture_fit(prop_textures.get("wall_niche"), Rect2(rect.position + Vector2(150, 132), Vector2(98, 84)), Color(1, 1, 1, 0.50))

func _draw_room_layer() -> void:
	_draw_room(Vector2i(2, 10), Vector2i(16, 17))
	_draw_room(Vector2i(2, 18), Vector2i(16, 21))
	_draw_room(Vector2i(17, 14), Vector2i(21, 17))
	_draw_shaft(Vector2i(12, 5), Vector2i(12, 10))
	_draw_texture_fit(prop_textures.get("lantern"), Rect2(_grid_to_screen(Vector2i(5, 11)) + Vector2(-10, -28), Vector2(42, 54)))
	_draw_texture_fit(prop_textures.get("lantern"), Rect2(_grid_to_screen(Vector2i(13, 11)) + Vector2(-10, -28), Vector2(42, 54)))
	_draw_texture_fit(prop_textures.get("jars_baskets"), Rect2(_grid_to_screen(Vector2i(3, 19)) + Vector2(-10, -22), Vector2(78, 68)))
	_draw_texture_fit(prop_textures.get("hanging_supplies"), Rect2(_grid_to_screen(Vector2i(10, 11)) + Vector2(-16, -18), Vector2(70, 66)))
	_draw_texture_fit(prop_textures.get("wall_niche"), Rect2(_grid_to_screen(Vector2i(15, 18)) + Vector2(-16, -18), Vector2(80, 70)))
	_draw_water_channel()

func _draw_room(from_pos: Vector2i, to_pos: Vector2i) -> void:
	var top_left = _grid_to_screen(from_pos)
	var bottom_right = _grid_to_screen(to_pos + Vector2i(1, 1))
	var rect = Rect2(top_left, bottom_right - top_left)
	draw_rect(rect, Color("#7e5432", 0.16), true)
	draw_rect(rect, Color("#b7834c", 0.45), false, 1.5)
	_draw_beam_strip(Vector2(rect.position.x, rect.position.y - 17), rect.size.x)
	_draw_beam_strip(Vector2(rect.position.x, rect.end.y - 17), rect.size.x)
	_draw_texture_fit(prop_textures.get("timber_post"), Rect2(Vector2(rect.position.x - 13, rect.position.y), Vector2(34, rect.size.y)))
	_draw_texture_fit(prop_textures.get("timber_post"), Rect2(Vector2(rect.end.x - 17, rect.position.y), Vector2(34, rect.size.y)))

func _draw_shaft(from_pos: Vector2i, to_pos: Vector2i) -> void:
	var top_left = _grid_to_screen(from_pos)
	var rect = Rect2(top_left + Vector2(-6, -4), Vector2(TILE_SIZE + 12, (to_pos.y - from_pos.y + 1) * TILE_SIZE + 8))
	draw_rect(rect, Color("#17100a", 0.38), true)
	_draw_texture_fit(tile_textures.get("ladder"), rect.grow(-4))

func _draw_beam_strip(pos: Vector2, width: float) -> void:
	var x = pos.x
	while x < pos.x + width:
		var w = min(122.0, pos.x + width - x)
		_draw_texture_fit(prop_textures.get("timber_beam"), Rect2(Vector2(x, pos.y), Vector2(w, 32)))
		x += 112.0

func _draw_water_channel() -> void:
	var base = _grid_to_screen(Vector2i(0, 20))
	var points = [
		base + Vector2(0, 42),
		base + Vector2(96, 42),
		base + Vector2(96, 74),
		base + Vector2(204, 74),
	]
	for i in range(points.size() - 1):
		draw_line(points[i], points[i + 1], Color("#4ba3bd", 0.60), 9.0)
		draw_line(points[i], points[i + 1], Color("#c9f3ff", 0.45), 2.0)

func _draw_buildings() -> void:
	for tile in latest_snapshot.get("tiles", []):
		var building = String(tile["building"])
		if building == "":
			continue
		var rect = _grid_rect(Vector2i(int(tile["x"]), int(tile["y"])))
		match building:
			"earth_furnace":
				_draw_texture_fit(facility_textures.get("earth_furnace"), Rect2(rect.position - Vector2(18, 24), Vector2(66, 66)))
				var flame = 20.0 + 3.0 * sin(animation_time * 4.0)
				draw_circle(rect.get_center() + Vector2(0, 8), flame, Color("#e98a35", 0.13))
				_draw_texture_fit(prop_textures.get("stove_flue"), Rect2(rect.position + Vector2(0, -72), Vector2(56, 78)))
				var smoke_offset = Vector2(sin(animation_time * 1.7) * 4.0, -abs(sin(animation_time * 1.1)) * 5.0)
				_draw_texture_fit(prop_textures.get("smoke_plume"), Rect2(rect.position + Vector2(4, -98) + smoke_offset, Vector2(64, 116)), Color(1, 1, 1, 0.62))
			"flue_vent":
				_draw_texture_fit(facility_textures.get("flue_vent"), Rect2(rect.position - Vector2(16, 24), Vector2(58, 72)))
			"storage":
				_draw_texture_fit(facility_textures.get("storage"), Rect2(rect.position - Vector2(18, 22), Vector2(66, 58)))
			"research_desk":
				_draw_texture_fit(facility_textures.get("research_desk"), Rect2(rect.position - Vector2(18, 22), Vector2(70, 58)))
			"dormitory_bed":
				_draw_texture_fit(tile_textures.get("bed"), Rect2(rect.position - Vector2(15, 16), Vector2(60, 46)))

func _draw_event_markers() -> void:
	for marker in event_markers:
		var pos: Vector2i = marker["pos"]
		var rect = _grid_rect(pos)
		match String(marker["kind"]):
			"ancient_cache":
				draw_rect(rect.grow(-5), Color("#b88445", 0.42), true)
				draw_circle(rect.get_center(), 4, Color("#f0c36d", 0.85))
			"ice_pocket":
				draw_rect(rect.grow(-4), Color("#6db6c9", 0.34), true)
				draw_line(rect.position + Vector2(7, 7), rect.end - Vector2(7, 7), Color("#d6f4ff", 0.65), 1.5)
			"old_bones":
				draw_line(rect.position + Vector2(7, 15), rect.end - Vector2(7, 11), Color("#d8c9a9", 0.75), 2.0)
				draw_line(rect.position + Vector2(17, 8), rect.position + Vector2(11, 20), Color("#d8c9a9", 0.75), 2.0)
			"stale_air":
				draw_circle(rect.get_center(), 7.0, Color("#7b6d59", 0.45))

func _draw_selection_and_orders() -> void:
	for tile in latest_snapshot.get("tiles", []):
		var pos = Vector2i(int(tile["x"]), int(tile["y"]))
		var rect = _grid_rect(pos)
		if bool(tile["dig_order"]):
			draw_line(rect.position + Vector2(4, 4), rect.end - Vector2(4, 4), Color("#f3d36b"), 2.0)
			draw_line(Vector2(rect.end.x - 4, rect.position.y + 4), Vector2(rect.position.x + 4, rect.end.y - 4), Color("#f3d36b"), 2.0)
		if String(tile["blueprint"]) != "":
			draw_rect(rect.grow(-3), Color("#8fd6c7", 0.22), true)
			draw_rect(rect.grow(-3), Color("#8fd6c7", 0.84), false, 1.5)
	if _is_valid_grid_pos(selected_tile):
		draw_rect(_grid_rect(selected_tile).grow(2), Color("#f5d36b"), false, 2.0)

func _draw_workers() -> void:
	for worker in latest_snapshot.get("workers", []):
		if not bool(worker.get("alive", true)):
			continue
		var draw_pos = _worker_draw_position(worker)
		var texture: Texture2D = worker_textures.get(String(worker["profession"]), worker_textures.get("hauler"))
		_draw_texture_fit(texture, Rect2(draw_pos - Vector2(12, 32), Vector2(54, 72)))
		var task: Dictionary = worker["task"]
		var task_type = String(task.get("type", "idle"))
		if task_type != "idle":
			draw_circle(draw_pos + Vector2(26, -10), 5, _task_color(task_type))

func _draw_side_panel() -> void:
	var panel = Rect2(Vector2(PANEL_X, 150), Vector2(PANEL_W, 700))
	draw_rect(panel, Color("#10140f", 0.96), true)
	draw_rect(panel, Color("#715d42", 0.90), false, 1.5)
	_draw_texture_fit(prop_textures.get("ui_corner"), Rect2(panel.position + Vector2(-6, -6), Vector2(84, 84)))
	_draw_texture_fit(prop_textures.get("ui_corner"), Rect2(panel.position + Vector2(panel.size.x - 82, -6), Vector2(84, 84)))
	draw_string(ThemeDB.fallback_font, panel.position + Vector2(22, 34), "地块检查", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#f4ead8"))
	draw_string(ThemeDB.fallback_font, panel.position + Vector2(22, 62), "工具：%s｜%s" % [_tool_label(active_tool), "自动推进" if autoplay else "暂停"], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#bcae96"))
	_draw_tile_info(panel.position + Vector2(22, 98), simulation.get_tile(selected_tile))
	_draw_colony_info(panel.position + Vector2(22, 260))
	_draw_worker_info(panel.position + Vector2(22, 422))

func _draw_tile_info(pos: Vector2, tile: Dictionary) -> void:
	draw_string(ThemeDB.fallback_font, pos, "地块 %s" % str(selected_tile), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#f0c56a"))
	if tile.is_empty():
		return
	var lines = [
		"地形：%s" % _terrain_name(String(tile["terrain"])),
		"实体：%s　挖掘：%s" % ["是" if bool(tile["solid"]) else "否", "是" if bool(tile["dig_order"]) else "否"],
		"建筑：%s　等级：%d" % [_building_name(String(tile["building"])), int(tile["building_level"])],
		"温度：%.1f 度" % float(tile["temperature"]),
		"空气：%.0f　烟尘：%.1f" % [float(tile["air"]), float(tile["smoke"])],
	]
	var y = pos.y + 30
	for line in lines:
		draw_string(ThemeDB.fallback_font, Vector2(pos.x, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#e6dccb"))
		y += 24

func _draw_colony_info(pos: Vector2) -> void:
	var capacity: Dictionary = latest_snapshot.get("capacity", {})
	var tech: Dictionary = latest_snapshot.get("tech_unlocked", {})
	var completed: Dictionary = latest_snapshot.get("completed", {})
	draw_string(ThemeDB.fallback_font, pos, "营地循环", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#f0c56a"))
	var lines = [
		"承载：%d　人口：%d" % [int(capacity.get("supported", 0)), int(capacity.get("population", 0))],
		"铺位/粮/热/气：%d / %d / %d / %d" % [int(capacity.get("beds", 0)), int(capacity.get("food", 0)), int(capacity.get("heat", 0)), int(capacity.get("air", 0))],
		"火工研造：%s" % ("完成" if bool(tech.get("firecraft", false)) else "未完成"),
		"挖/建/运：%d / %d / %d" % [int(completed.get("dig", 0)), int(completed.get("build", 0)), int(completed.get("haul", 0))],
		"看炉：%d　升级：%d" % [int(completed.get("operate_furnace", 0)), int(completed.get("upgrade", 0))],
	]
	var y = pos.y + 30
	for line in lines:
		draw_string(ThemeDB.fallback_font, Vector2(pos.x, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#e6dccb"))
		y += 24

func _draw_worker_info(pos: Vector2) -> void:
	draw_string(ThemeDB.fallback_font, pos, "居民", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#f0c56a"))
	var y = pos.y + 30
	for worker in latest_snapshot.get("workers", []):
		var task: Dictionary = worker["task"]
		var line = "%s　%s　%s" % [_worker_name(String(worker["name"])), _profession_name(String(worker["profession"])), _task_name(String(task.get("type", "idle")))]
		draw_string(ThemeDB.fallback_font, Vector2(pos.x, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#e6dccb"))
		y += 22

func _draw_bottom_log() -> void:
	var rect = Rect2(Vector2(38, 806), Vector2(1058, 50))
	draw_rect(rect, Color("#10140f", 0.94), true)
	draw_rect(rect, Color("#66543d", 0.90), false, 1.0)
	var text = "事件："
	text += String(event_log[-1]) if event_log.size() > 0 else "边塞营地初始化。"
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(14, 31), text, HORIZONTAL_ALIGNMENT_LEFT, 1024, 16, Color("#f0e4d0"))
	draw_string(ThemeDB.fallback_font, Vector2(40, 882), "操作：点击地块查看或下令｜空格推进｜A 自动｜D 挖掘｜B 铺地｜V 烟道｜R 研造｜U 升级｜P 接纳人口", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#bcae96"))

func _draw_screen_vignette(viewport_size: Vector2) -> void:
	draw_rect(Rect2(Vector2(0, 0), Vector2(viewport_size.x, 18)), Color("#000000", 0.25), true)
	draw_rect(Rect2(Vector2(0, viewport_size.y - 18), Vector2(viewport_size.x, 18)), Color("#000000", 0.25), true)
	draw_rect(Rect2(Vector2(0, 0), Vector2(18, viewport_size.y)), Color("#000000", 0.20), true)
	draw_rect(Rect2(Vector2(viewport_size.x - 18, 0), Vector2(18, viewport_size.y)), Color("#000000", 0.20), true)

func _toolbar_items() -> Array:
	var x = 38
	var y = 104
	var w = 134
	var h = 40
	var gap = 10
	return [
		{"tool": "dig", "label": "挖掘", "rect": Rect2(Vector2(x + 0 * (w + gap), y), Vector2(w, h))},
		{"tool": "floor", "label": "铺地", "rect": Rect2(Vector2(x + 1 * (w + gap), y), Vector2(w, h))},
		{"tool": "vent", "label": "烟道", "rect": Rect2(Vector2(x + 2 * (w + gap), y), Vector2(w, h))},
		{"tool": "research", "label": "研造", "rect": Rect2(Vector2(x + 3 * (w + gap), y), Vector2(w, h))},
		{"tool": "upgrade", "label": "升级", "rect": Rect2(Vector2(x + 4 * (w + gap), y), Vector2(w, h))},
		{"tool": "population", "label": "人口", "rect": Rect2(Vector2(x + 5 * (w + gap), y), Vector2(w, h))},
	]

func _handle_button_click(mouse_pos: Vector2) -> bool:
	for item in _toolbar_items():
		if Rect2(item["rect"]).has_point(mouse_pos):
			var tool = String(item["tool"])
			match tool:
				"research":
					_request_research()
				"population":
					_accept_population()
				_:
					active_tool = tool
			queue_redraw()
			return true
	return false

func _apply_tool_to_tile(grid_pos: Vector2i) -> void:
	selected_tile = grid_pos
	match active_tool:
		"dig":
			simulation.mark_dig(grid_pos, 8)
		"floor":
			simulation.place_blueprint(grid_pos, "timber_floor", 7)
		"vent":
			simulation.place_blueprint(grid_pos, "flue_vent", 8)
		"upgrade":
			simulation.request_upgrade_building(grid_pos, "rammed_earth_furnace", 9)
	latest_snapshot = simulation.snapshot()
	map_cache_dirty = true
	queue_redraw()

func _request_research() -> void:
	active_tool = "research"
	simulation.request_research("firecraft", 7)
	latest_snapshot = simulation.snapshot()
	_append_event("已下达火工研造。")

func _accept_population() -> void:
	active_tool = "population"
	if simulation.trigger_refugee_event():
		simulation.accept_refugee(0)
	latest_snapshot = simulation.snapshot()
	queue_redraw()

func _append_event(message: String) -> void:
	event_log.append(_localize_event(message))
	while event_log.size() > 8:
		event_log.pop_front()

func _sync_worker_targets(snap: bool) -> void:
	for worker in latest_snapshot.get("workers", []):
		var key = String(worker["name"])
		var target = _grid_to_screen(Vector2i(worker["pos"]))
		worker_target_positions[key] = target
		if snap or not worker_display_positions.has(key):
			worker_display_positions[key] = target

func _update_worker_animation(delta: float) -> void:
	for key in worker_target_positions.keys():
		var current: Vector2 = worker_display_positions.get(key, worker_target_positions[key])
		var target: Vector2 = worker_target_positions[key]
		worker_display_positions[key] = current.lerp(target, clamp(delta * 8.0, 0.0, 1.0))

func _worker_draw_position(worker: Dictionary) -> Vector2:
	var key = String(worker["name"])
	return worker_display_positions.get(key, _grid_to_screen(Vector2i(worker["pos"])))

func _grid_rect(pos: Vector2i) -> Rect2:
	return Rect2(_grid_to_screen(pos), Vector2(TILE_SIZE, TILE_SIZE))

func _grid_to_screen(pos: Vector2i) -> Vector2:
	return GRID_ORIGIN + Vector2(pos.x * TILE_SIZE, pos.y * TILE_SIZE)

func _screen_to_grid(pos: Vector2) -> Vector2i:
	var local = pos - GRID_ORIGIN
	return Vector2i(floori(local.x / TILE_SIZE), floori(local.y / TILE_SIZE))

func _is_valid_grid_pos(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.y >= 0 and pos.x < GridSimulationScript.WIDTH and pos.y < GridSimulationScript.HEIGHT

func _task_color(task_type: String) -> Color:
	match task_type:
		"dig":
			return Color("#f3d36b")
		"build", "upgrade":
			return Color("#8fd6c7")
		"haul":
			return Color("#c9935b")
		"operate_furnace":
			return Color("#df6d3a")
		"research":
			return Color("#9ea9ff")
	return Color("#edf5f2")

func _draw_texture_fit(texture: Texture2D, rect: Rect2, modulate: Color = Color.WHITE) -> void:
	if texture == null:
		return
	var texture_size = texture.get_size()
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return
	var scale = min(rect.size.x / texture_size.x, rect.size.y / texture_size.y)
	var target_size = texture_size * scale
	var target_pos = rect.position + (rect.size - target_size) * 0.5
	draw_texture_rect(texture, Rect2(target_pos, target_size), false, modulate)

func _load_art_textures() -> void:
	tile_textures = {
		"coal_vein": _load_png_texture("res://assets/tiles/tile_coal_vein.png"),
		"ladder": _load_png_texture("res://assets/tiles/tile_ladder.png"),
		"bed": _load_png_texture("res://assets/tiles/tile_bed.png"),
	}
	facility_textures = {
		"earth_furnace": _load_png_texture("res://assets/facilities/facility_earth_furnace.png"),
		"flue_vent": _load_png_texture("res://assets/facilities/facility_flue_vent.png"),
		"storage": _load_png_texture("res://assets/facilities/facility_storage.png"),
		"research_desk": _load_png_texture("res://assets/facilities/facility_research_desk.png"),
	}
	worker_textures = {
		"digger": _load_png_texture("res://assets/workers/worker_digger.png"),
		"builder": _load_png_texture("res://assets/workers/worker_builder.png"),
		"hauler": _load_png_texture("res://assets/workers/worker_hauler.png"),
		"furnace_tender": _load_png_texture("res://assets/workers/worker_furnace_tender.png"),
		"researcher": _load_png_texture("res://assets/workers/worker_researcher.png"),
		"guard": _load_png_texture("res://assets/workers/worker_guard.png"),
	}
	overlay_textures = {
		"heat": _load_png_texture("res://assets/overlays/overlay_heat.png"),
		"smoke": _load_png_texture("res://assets/overlays/overlay_smoke.png"),
		"air": _load_png_texture("res://assets/overlays/overlay_air.png"),
		"cold": _load_png_texture("res://assets/overlays/overlay_cold.png"),
	}
	tool_textures = {
		"dig": _load_png_texture("res://assets/ui/ui_tool_dig.png"),
		"floor": _load_png_texture("res://assets/ui/ui_tool_build.png"),
		"vent": _load_png_texture("res://assets/ui/ui_tool_build.png"),
		"research": _load_png_texture("res://assets/ui/ui_tool_research.png"),
		"upgrade": _load_png_texture("res://assets/ui/ui_tool_upgrade.png"),
		"population": _load_png_texture("res://assets/ui/ui_tool_population.png"),
	}
	prop_textures = {
		"lantern": _load_png_texture("res://assets/props/prop_lantern.png"),
		"timber_post": _load_png_texture("res://assets/props/prop_timber_post.png"),
		"timber_beam": _load_png_texture("res://assets/props/prop_timber_beam.png"),
		"ui_corner": _load_png_texture("res://assets/props/prop_ui_corner.png"),
		"jars_baskets": _load_png_texture("res://assets/props/prop_jars_baskets.png"),
		"hanging_supplies": _load_png_texture("res://assets/props/prop_hanging_supplies.png"),
		"stove_flue": _load_png_texture("res://assets/props/prop_stove_flue.png"),
		"smoke_plume": _load_png_texture("res://assets/props/prop_smoke_plume.png"),
		"surface_hut": _load_png_texture("res://assets/props/prop_surface_hut.png"),
		"fence": _load_png_texture("res://assets/props/prop_fence.png"),
		"watchtower": _load_png_texture("res://assets/props/prop_watchtower.png"),
		"wall_niche": _load_png_texture("res://assets/props/prop_wall_niche.png"),
	}

func _load_png_texture(path: String) -> Texture2D:
	var image = Image.new()
	var err = image.load(path)
	if err != OK:
		push_error("无法加载运行时美术资源：%s" % path)
		image = Image.create_empty(8, 8, false, Image.FORMAT_RGBA8)
		image.fill(Color.MAGENTA)
	return ImageTexture.create_from_image(image)

func _tool_label(tool: String) -> String:
	return {"inspect": "查看", "dig": "挖掘", "floor": "铺地", "vent": "烟道", "research": "研造", "upgrade": "升级", "population": "人口"}.get(tool, "查看")

func _terrain_name(value: String) -> String:
	return {"sky": "地表寒空", "empty": "开凿空腔", "frozen_earth": "冻土", "coal_vein": "煤脉", "hard_rock": "硬岩"}.get(value, value)

func _building_name(value: String) -> String:
	return {"": "无", "earth_furnace": "土炉", "flue_vent": "烟道", "storage": "仓储", "research_desk": "研造案", "dormitory_bed": "铺位"}.get(value, value)

func _profession_name(value: String) -> String:
	return {"digger": "挖工", "builder": "匠作", "hauler": "搬运", "furnace_tender": "炉工", "researcher": "研造", "guard": "戍卒", "cook": "厨役", "medic": "医工"}.get(value, value)

func _task_name(value: String) -> String:
	return {"idle": "待命", "dig": "挖掘", "build": "建造", "haul": "搬运", "operate_furnace": "看炉", "research": "研造", "upgrade": "升级"}.get(value, value)

func _worker_name(value: String) -> String:
	return {"Batu": "巴图", "Qulan": "忽兰", "Liang": "梁", "Naran": "纳兰", "Temur": "铁木儿", "Hada": "哈达", "Bao": "包", "Sude": "苏德", "Altan": "阿勒坦", "Mergen": "麦尔根", "Saran": "萨仁"}.get(value, value)

func _localize_event(message: String) -> String:
	if message.begins_with("Grid scenario reset"):
		return "边塞驿营已重置，冻土层等待开凿。"
	if message.begins_with("Dug tile"):
		return "完成一处挖掘，回收土石或煤料。"
	if message.begins_with("Built"):
		return "建筑完工。"
	if message.begins_with("Hauled"):
		return "搬运完成，物资已送达。"
	if message.begins_with("Furnace tended"):
		return "炉工看炉：供热上升，烟尘增加。"
	if message.begins_with("Tech unlocked"):
		return "研造完成：火工。"
	if message.begins_with("Earth furnace upgraded"):
		return "土炉已升级为夯土高效炉。"
	if message.begins_with("Refugees reached"):
		return "流民抵达关门，可按承载能力接纳。"
	if message.begins_with("New resident accepted"):
		return "已接纳新居民。"
	if message.begins_with("Build cancelled"):
		return "建造取消：资源不足。"
	if message.begins_with("Upgrade cancelled"):
		return "升级取消：资源不足。"
	return message
