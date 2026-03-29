extends PanelContainer

@onready var dig_btn: Button = $HBoxContainer/DigBtn
@onready var build_btn: Button = $HBoxContainer/BuildBtn
@onready var cancel_btn: Button = $HBoxContainer/CancelBtn

var build_popup: PanelContainer = null

func _ready() -> void:
	dig_btn.pressed.connect(_on_dig)
	build_btn.pressed.connect(_on_build)
	cancel_btn.pressed.connect(_on_cancel)
	_create_build_popup()

func _create_build_popup() -> void:
	build_popup = PanelContainer.new()
	build_popup.visible = false

	# Solid opaque background
	var bg = StyleBoxFlat.new()
	bg.bg_color = Color(0.12, 0.11, 0.14, 1.0)
	bg.border_color = Color(0.35, 0.3, 0.25, 1.0)
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(4)
	bg.set_content_margin_all(8)
	build_popup.add_theme_stylebox_override("panel", bg)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 6)
	margin.add_theme_constant_override("margin_right", 6)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	build_popup.add_child(margin)

	# Use a GridContainer — 4 columns for a compact layout
	var grid = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	margin.add_child(grid)

	var items = [
		["Ladder", Enums.ToolMode.BUILD_LADDER, "res://assets/sprites/ui/build_ladder.png", Enums.TileType.LADDER],
		["Wall", Enums.ToolMode.BUILD_WALL, "res://assets/sprites/ui/build_wall.png", Enums.TileType.BUILT_WALL],
		["Floor", Enums.ToolMode.BUILD_FLOOR, "res://assets/sprites/ui/build_floor.png", Enums.TileType.FLOOR],
		["Door", Enums.ToolMode.BUILD_DOOR, "res://assets/sprites/ui/build_door.png", Enums.TileType.DOOR],
		["Crate", Enums.ToolMode.BUILD_CRATE, "res://assets/sprites/ui/build_crate.png", Enums.TileType.STORAGE_CRATE],
		["Bed", Enums.ToolMode.BUILD_BED, "res://assets/sprites/ui/build_bed.png", Enums.TileType.BED],
		["Torch", Enums.ToolMode.BUILD_TORCH, "res://assets/sprites/ui/build_torch.png", Enums.TileType.TORCH],
		["Pillar", Enums.ToolMode.BUILD_PILLAR, "res://assets/sprites/ui/build_pillar.png", Enums.TileType.PILLAR],
		["Farm", Enums.ToolMode.BUILD_MUSHROOM_FARM, "res://assets/sprites/ui/build_mushroom_farm.png", Enums.TileType.MUSHROOM_FARM],
		["Scavenger", Enums.ToolMode.BUILD_SCAVENGER_POST, "res://assets/sprites/ui/build_scavenger_post.png", Enums.TileType.SCAVENGER_POST],
		["Well", Enums.ToolMode.BUILD_WELL, "res://assets/sprites/ui/build_well.png", Enums.TileType.WELL],
		["Research", Enums.ToolMode.BUILD_RESEARCH_STATION, "res://assets/sprites/ui/build_research_station.png", Enums.TileType.RESEARCH_STATION],
		["Generator", Enums.ToolMode.BUILD_GENERATOR, "res://assets/sprites/ui/build_generator.png", Enums.TileType.GENERATOR],
		["Cable", Enums.ToolMode.BUILD_POWER_CABLE, "res://assets/sprites/ui/build_power_cable.png", Enums.TileType.POWER_CABLE],
		["Light", Enums.ToolMode.BUILD_ELECTRIC_LIGHT, "res://assets/sprites/ui/build_electric_light.png", Enums.TileType.ELECTRIC_LIGHT],
	]

	for item in items:
		var cell_container = VBoxContainer.new()
		cell_container.alignment = BoxContainer.ALIGNMENT_CENTER
		cell_container.add_theme_constant_override("separation", 1)

		var btn = Button.new()
		btn.custom_minimum_size = Vector2(48, 48)
		btn.tooltip_text = item[0] + _get_cost_text(item[3])
		var icon_tex = load(item[2])
		if icon_tex:
			btn.icon = icon_tex
			btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			btn.expand_icon = true
		else:
			btn.text = item[0].substr(0, 3)
		var mode = item[1]
		btn.pressed.connect(func(): _on_build_option(mode))
		cell_container.add_child(btn)

		var label = Label.new()
		label.text = item[0]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 9)
		label.add_theme_color_override("font_color", Color(0.7, 0.65, 0.6))
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell_container.add_child(label)

		grid.add_child(cell_container)

	add_child(build_popup)

func _get_cost_text(tile_type: int) -> String:
	var costs = ResourceTypes.BUILD_COSTS.get(tile_type, {})
	if costs.size() == 0:
		return ""
	var parts = []
	for key in costs:
		var display = key.replace("_", " ").capitalize()
		# Short names
		match key:
			"scrap_metal": display = "Metal"
			"salvaged_wood": display = "Wood"
			"crystal_shards": display = "Crystal"
		parts.append(str(costs[key]) + " " + display)
	return "\n" + ", ".join(parts)

func _on_dig() -> void:
	AudioManager.play_ui("ui_click")
	_hide_build_popup()
	get_parent().set_tool(Enums.ToolMode.DIG)

func _on_build() -> void:
	AudioManager.play_ui("ui_click")
	if build_popup.visible:
		_hide_build_popup()
	else:
		_show_build_popup()

func _on_cancel() -> void:
	AudioManager.play_ui("ui_click")
	_hide_build_popup()
	get_parent().set_tool(Enums.ToolMode.CANCEL)

func _on_build_option(mode: int) -> void:
	AudioManager.play_ui("ui_click")
	_hide_build_popup()
	get_parent().set_tool(mode)

func _show_build_popup() -> void:
	build_popup.visible = true
	var btn_rect = build_btn.get_global_rect()
	build_popup.position = Vector2(
		btn_rect.position.x - position.x - 40,
		-build_popup.size.y - 4
	)

func _hide_build_popup() -> void:
	build_popup.visible = false

func update_selection(tool_mode: int) -> void:
	dig_btn.button_pressed = (tool_mode == Enums.ToolMode.DIG)
	var is_build = tool_mode in [
		Enums.ToolMode.BUILD_WALL, Enums.ToolMode.BUILD_LADDER,
		Enums.ToolMode.BUILD_CRATE, Enums.ToolMode.BUILD_BED,
		Enums.ToolMode.BUILD_FLOOR, Enums.ToolMode.BUILD_DOOR,
		Enums.ToolMode.BUILD_TORCH, Enums.ToolMode.BUILD_PILLAR,
		Enums.ToolMode.BUILD_MUSHROOM_FARM, Enums.ToolMode.BUILD_SCAVENGER_POST,
		Enums.ToolMode.BUILD_WELL, Enums.ToolMode.BUILD_RESEARCH_STATION,
		Enums.ToolMode.BUILD_GENERATOR, Enums.ToolMode.BUILD_POWER_CABLE,
		Enums.ToolMode.BUILD_ELECTRIC_LIGHT,
	]
	build_btn.button_pressed = is_build
	cancel_btn.button_pressed = (tool_mode == Enums.ToolMode.CANCEL)
	if not is_build:
		_hide_build_popup()
