extends CanvasLayer

var active_tool: int = Enums.ToolMode.NONE
var world = null
var time_system = null
var _is_dragging := false

@onready var toolbar = $Toolbar
@onready var colonist_panel = $ColonistPanel
@onready var speed_controls = $TopBar/SpeedControls
@onready var mood_label = $TopBar/MoodLabel
@onready var food_label = $TopBar/FoodLabel
@onready var time_label = $TopBar/TimeLabel

func _ready() -> void:
	colonist_panel.visible = false

func _process(_delta: float) -> void:
	mood_label.text = "Mood: %d" % int(GameManager.colony_mood)
	food_label.text = "Metal: %d | Wood: %d | Food: %d | Crystal: %d | Water: %d" % [
		GameManager.get_resource("scrap_metal"),
		GameManager.get_resource("salvaged_wood"),
		GameManager.get_resource("rations"),
		GameManager.get_resource("crystal_shards"),
		GameManager.get_resource("clean_water"),
	]
	if $TileTooltip.world == null and world != null:
		$TileTooltip.world = world
	if time_system:
		time_label.text = "Day %d  %s  [%s]" % [
			time_system.day_count,
			time_system.get_time_string(),
			time_system.get_period().to_upper()
		]

func _unhandled_input(event: InputEvent) -> void:
	if world == null:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_is_dragging = true
				_handle_click(event.global_position)
			else:
				_is_dragging = false
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			active_tool = Enums.ToolMode.NONE
			toolbar.update_selection(active_tool)

	elif event is InputEventMouseMotion and _is_dragging and active_tool != Enums.ToolMode.NONE:
		_handle_click(event.global_position)

func _handle_click(screen_pos: Vector2) -> void:
	if active_tool == Enums.ToolMode.NONE:
		_try_select_colonist(screen_pos)
		return

	var world_pos = _screen_to_world(screen_pos)
	var cell = world.world_to_cell(world_pos)
	if not world.is_in_bounds(cell):
		return

	match active_tool:
		Enums.ToolMode.DIG:
			world.designate_dig(cell)
		Enums.ToolMode.BUILD_WALL:
			world.designate_build(cell, Enums.TileType.BUILT_WALL)
		Enums.ToolMode.BUILD_LADDER:
			world.designate_build(cell, Enums.TileType.LADDER)
		Enums.ToolMode.BUILD_CRATE:
			world.designate_build(cell, Enums.TileType.STORAGE_CRATE)
		Enums.ToolMode.BUILD_BED:
			world.designate_build(cell, Enums.TileType.BED)
		Enums.ToolMode.BUILD_FLOOR:
			world.designate_build(cell, Enums.TileType.FLOOR)
		Enums.ToolMode.BUILD_DOOR:
			world.designate_build(cell, Enums.TileType.DOOR)
		Enums.ToolMode.BUILD_TORCH:
			world.designate_build(cell, Enums.TileType.TORCH)
		Enums.ToolMode.BUILD_PILLAR:
			world.designate_build(cell, Enums.TileType.PILLAR)
		Enums.ToolMode.BUILD_MUSHROOM_FARM:
			world.designate_build(cell, Enums.TileType.MUSHROOM_FARM)
		Enums.ToolMode.BUILD_SCAVENGER_POST:
			world.designate_build(cell, Enums.TileType.SCAVENGER_POST)
		Enums.ToolMode.BUILD_WELL:
			world.designate_build(cell, Enums.TileType.WELL)
		Enums.ToolMode.BUILD_RESEARCH_STATION:
			world.designate_build(cell, Enums.TileType.RESEARCH_STATION)
		Enums.ToolMode.BUILD_GENERATOR:
			world.designate_build(cell, Enums.TileType.GENERATOR)
		Enums.ToolMode.BUILD_POWER_CABLE:
			world.designate_build(cell, Enums.TileType.POWER_CABLE)
		Enums.ToolMode.BUILD_ELECTRIC_LIGHT:
			world.designate_build(cell, Enums.TileType.ELECTRIC_LIGHT)
		Enums.ToolMode.CANCEL:
			world.cancel_designation(cell)

func _try_select_colonist(screen_pos: Vector2) -> void:
	var world_pos = _screen_to_world(screen_pos)
	var closest_dist = 30.0
	var closest_colonist = null
	for c in get_tree().get_nodes_in_group("colonists"):
		var dist = c.global_position.distance_to(world_pos)
		if dist < closest_dist:
			closest_dist = dist
			closest_colonist = c
	if closest_colonist:
		colonist_panel.show_colonist(closest_colonist)
	else:
		colonist_panel.visible = false

func _screen_to_world(screen_pos: Vector2) -> Vector2:
	var canvas_transform = get_viewport().get_canvas_transform()
	return canvas_transform.affine_inverse() * screen_pos

func set_tool(tool_mode: int) -> void:
	active_tool = tool_mode
	toolbar.update_selection(active_tool)
