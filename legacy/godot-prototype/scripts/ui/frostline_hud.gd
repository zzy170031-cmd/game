extends CanvasLayer
class_name FrostlineHud

signal step_requested
signal autoplay_toggled(enabled: bool)
signal reset_requested

const ICON_PATHS := {
	"fuel": "res://assets/icons/icon_fuel.png",
	"food": "res://assets/icons/icon_food.png",
	"oxygen": "res://assets/icons/icon_oxygen.png",
	"power": "res://assets/icons/icon_power.png",
	"metal": "res://assets/icons/icon_metal.png",
	"parts": "res://assets/icons/icon_parts.png",
	"water_ice": "res://assets/icons/icon_water_ice.png",
	"route": "res://assets/icons/icon_route_danger.png",
}
const PATH_UI_WARNING := "res://assets/ui/ui_warning_strip.png"
const PATH_UI_PHASE_BADGE := "res://assets/ui/ui_phase_badge.png"

var phase_label: Label
var result_label: Label
var status_label: Label
var region_label: RichTextLabel
var route_label: RichTextLabel
var event_log: RichTextLabel
var autoplay_button: Button
var warning_banner: TextureRect
var resource_value_labels: Dictionary = {}
var event_count := 0
var icons: Dictionary = {}
var ui_warning: Texture2D
var ui_phase_badge: Texture2D

func _ready() -> void:
	_load_hud_textures()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	root.add_child(_build_top_bar())
	root.add_child(_build_command_panel())
	root.add_child(_build_system_panel())

func update_from_snapshot(snapshot: Dictionary) -> void:
	var phase := String(snapshot.phase)
	phase_label.text = "%s\n%d TICKS" % [phase.to_upper(), int(snapshot.phase_ticks_left)]
	warning_banner.visible = phase == "Peak" or String(snapshot.failure_reason) != ""

	if bool(snapshot.victory):
		result_label.text = "SURVIVED"
		result_label.add_theme_color_override("font_color", Color("#7ac77e"))
	elif String(snapshot.failure_reason) != "":
		result_label.text = "COLLAPSE"
		result_label.add_theme_color_override("font_color", Color("#f46060"))
	else:
		result_label.text = "IN PROGRESS"
		result_label.add_theme_color_override("font_color", Color("#dbe9ee"))

	status_label.text = "Tick %d  |  Heat core %s" % [
		int(snapshot.tick),
		"online" if bool(snapshot.heat_core_online) else "offline",
	]
	if String(snapshot.failure_reason) != "":
		status_label.text += "\n%s" % String(snapshot.failure_reason)

	var resources: Dictionary = snapshot.resources
	for key in resource_value_labels.keys():
		var value_label: Label = resource_value_labels[key]
		value_label.text = "%.0f" % float(resources.get(key, 0.0))

	var regions_text := "[b]Base Regions[/b]\n"
	for region in snapshot.regions:
		var temp := float(region.temperature)
		regions_text += "[color=%s]■[/color] %s  %.1f C  %.0f%% O2  %d residents\n" % [
			_temp_color_hex(temp),
			String(region.name),
			temp,
			float(region.oxygen),
			int(region.residents),
		]
	region_label.text = regions_text

	var routes_text := "[b]External Lines[/b]\n"
	for route in snapshot.routes:
		routes_text += "[color=#a6b4ff]■[/color] %s  %s  ETA %d  OK %d  Risk %d\n" % [
			String(route.name),
			String(route.resource),
			int(route.eta),
			int(route.deliveries),
			int(route.disruptions),
		]
	route_label.text = routes_text

func append_event(message: String) -> void:
	if message.begins_with("Scenario reset"):
		event_log.text = ""
		event_count = 0
	event_count += 1
	event_log.append_text("[color=#8fb0bd]%02d[/color] %s\n" % [event_count, message])

func _on_autoplay_toggled(enabled: bool) -> void:
	autoplay_button.text = "Autoplay On" if enabled else "Autoplay Off"
	autoplay_toggled.emit(enabled)

func _build_top_bar() -> PanelContainer:
	var panel := _make_panel(Color("#101a1f", 0.92), Color("#8fb0bd", 0.70), Vector2(0, 84))
	panel.anchor_left = 0.0
	panel.anchor_top = 0.0
	panel.anchor_right = 1.0
	panel.anchor_bottom = 0.0
	panel.offset_left = 16.0
	panel.offset_top = 12.0
	panel.offset_right = -16.0
	panel.offset_bottom = 96.0

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	panel.add_child(row)

	var title_box := VBoxContainer.new()
	title_box.custom_minimum_size = Vector2(230, 0)
	row.add_child(title_box)

	var title := Label.new()
	title.text = "Frostline Core"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#f2f7f9"))
	title_box.add_child(title)

	status_label = Label.new()
	status_label.text = "Tick 0 | Heat core online"
	status_label.add_theme_color_override("font_color", Color("#9fb9c4"))
	title_box.add_child(status_label)

	var phase_box := Control.new()
	phase_box.custom_minimum_size = Vector2(138, 62)
	row.add_child(phase_box)
	var phase_art := _make_texture(ui_phase_badge, Vector2(138, 62), 1.0)
	phase_box.add_child(phase_art)
	phase_label = Label.new()
	phase_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	phase_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	phase_label.text = "WARNING\n20 TICKS"
	phase_label.add_theme_font_size_override("font_size", 13)
	phase_label.add_theme_color_override("font_color", Color("#fff4da"))
	phase_box.add_child(phase_label)

	result_label = Label.new()
	result_label.custom_minimum_size = Vector2(120, 44)
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	result_label.text = "IN PROGRESS"
	result_label.add_theme_font_size_override("font_size", 14)
	row.add_child(result_label)

	var resource_strip := HBoxContainer.new()
	resource_strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resource_strip.add_theme_constant_override("separation", 8)
	row.add_child(resource_strip)
	for item in [
		["fuel", "Fuel"],
		["food", "Food"],
		["oxygen", "O2"],
		["power", "Power"],
		["metal", "Metal"],
		["parts", "Parts"],
	]:
		resource_strip.add_child(_make_resource_chip(String(item[0]), String(item[1])))

	return panel

func _build_command_panel() -> PanelContainer:
	var panel := _make_panel(Color("#111d23", 0.88), Color("#8fb0bd", 0.58), Vector2(360, 184))
	panel.anchor_left = 0.0
	panel.anchor_top = 0.0
	panel.offset_left = 16.0
	panel.offset_top = 112.0
	panel.offset_right = 376.0
	panel.offset_bottom = 296.0

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)

	var header := Label.new()
	header.text = "Command"
	header.add_theme_font_size_override("font_size", 18)
	header.add_theme_color_override("font_color", Color("#f2f7f9"))
	box.add_child(header)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	box.add_child(buttons)

	var step_button := _make_button("Step Tick", icons["power"])
	step_button.pressed.connect(func() -> void: step_requested.emit())
	buttons.add_child(step_button)

	autoplay_button = _make_button("Autoplay Off", icons["route"])
	autoplay_button.toggle_mode = true
	autoplay_button.toggled.connect(_on_autoplay_toggled)
	buttons.add_child(autoplay_button)

	var reset_button := _make_button("Reset", icons["parts"])
	reset_button.pressed.connect(func() -> void: reset_requested.emit())
	buttons.add_child(reset_button)

	warning_banner = _make_texture(ui_warning, Vector2(320, 54), 0.95)
	warning_banner.visible = false
	box.add_child(warning_banner)

	var next_actions := Label.new()
	next_actions.text = "Next controls: Boost Heat | Route Safety | Repair Route | Assign Workers"
	next_actions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	next_actions.add_theme_color_override("font_color", Color("#9fb9c4"))
	box.add_child(next_actions)

	return panel

func _build_system_panel() -> PanelContainer:
	var panel := _make_panel(Color("#111d23", 0.90), Color("#8fb0bd", 0.58), Vector2(408, 560))
	panel.anchor_left = 1.0
	panel.anchor_top = 0.0
	panel.anchor_right = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = -424.0
	panel.offset_top = 112.0
	panel.offset_right = -16.0
	panel.offset_bottom = -16.0

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	region_label = _make_rich_label(Vector2(0, 126))
	box.add_child(region_label)

	route_label = _make_rich_label(Vector2(0, 120))
	box.add_child(route_label)

	var log_title := Label.new()
	log_title.text = "Event Log"
	log_title.add_theme_color_override("font_color", Color("#f2f7f9"))
	log_title.add_theme_font_size_override("font_size", 16)
	box.add_child(log_title)

	event_log = _make_rich_label(Vector2(0, 240))
	event_log.scroll_following = true
	box.add_child(event_log)

	return panel

func _make_panel(bg: Color, border: Color, min_size: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = min_size
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_right = 6
	style.corner_radius_bottom_left = 6
	style.content_margin_left = 12
	style.content_margin_top = 10
	style.content_margin_right = 12
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _make_resource_chip(key: String, label_text: String) -> PanelContainer:
	var chip := _make_panel(Color("#18252b", 0.95), Color("#334b55", 0.9), Vector2(92, 54))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	chip.add_child(row)

	row.add_child(_make_texture(icons[key], Vector2(28, 28), 1.0))

	var text_box := VBoxContainer.new()
	row.add_child(text_box)
	var name_label := Label.new()
	name_label.text = label_text
	name_label.add_theme_font_size_override("font_size", 11)
	name_label.add_theme_color_override("font_color", Color("#9fb9c4"))
	text_box.add_child(name_label)

	var value_label := Label.new()
	value_label.text = "0"
	value_label.add_theme_font_size_override("font_size", 16)
	value_label.add_theme_color_override("font_color", Color("#f2f7f9"))
	text_box.add_child(value_label)
	resource_value_labels[key] = value_label
	return chip

func _make_button(text: String, icon: Texture2D) -> Button:
	var button := Button.new()
	button.text = text
	button.icon = icon
	button.custom_minimum_size = Vector2(104, 36)
	return button

func _make_texture(texture: Texture2D, min_size: Vector2, alpha: float) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.custom_minimum_size = min_size
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.modulate = Color(1, 1, 1, alpha)
	return rect

func _make_rich_label(min_size: Vector2) -> RichTextLabel:
	var label := RichTextLabel.new()
	label.bbcode_enabled = true
	label.fit_content = false
	label.custom_minimum_size = min_size
	label.add_theme_color_override("default_color", Color("#dbe9ee"))
	return label

func _temp_color_hex(value: float) -> String:
	if value < 0.0:
		return "#5aa7ff"
	if value < 8.0:
		return "#ffd166"
	return "#73d4d1"

func _load_hud_textures() -> void:
	for key in ICON_PATHS.keys():
		icons[key] = _load_png_texture(String(ICON_PATHS[key]))
	ui_warning = _load_png_texture(PATH_UI_WARNING)
	ui_phase_badge = _load_png_texture(PATH_UI_PHASE_BADGE)

func _load_png_texture(path: String) -> Texture2D:
	var image := Image.new()
	var err := image.load(path)
	if err != OK:
		push_error("Failed to load HUD texture: %s" % path)
		image = Image.create_empty(8, 8, false, Image.FORMAT_RGBA8)
		image.fill(Color.MAGENTA)
	return ImageTexture.create_from_image(image)
