extends PanelContainer

var world = null
@onready var label = $Label

func _process(_delta: float) -> void:
	if world == null:
		visible = false
		return

	var mouse_pos = get_viewport().get_mouse_position()
	var canvas_transform = get_viewport().get_canvas_transform()
	var world_pos = canvas_transform.affine_inverse() * mouse_pos
	var cell = world.world_to_cell(world_pos)

	if not world.is_in_bounds(cell):
		visible = false
		return

	var tile_type = world.get_tile_type(cell)
	var tile_name = _get_tile_name(tile_type)
	var info = tile_name

	if TileDefs.is_solid(tile_type):
		info += "\nDig: %.1fs" % TileDefs.get_dig_time(tile_type)

	var rad = world.get_radiation_at(cell)
	if rad > 0.01:
		info += "\nRadiation: %d%%" % int(rad * 100)

	label.text = info
	visible = true
	global_position = mouse_pos + Vector2(20, 20)
	# Keep on screen
	if global_position.x + size.x > get_viewport_rect().size.x:
		global_position.x = mouse_pos.x - size.x - 10
	if global_position.y + size.y > get_viewport_rect().size.y:
		global_position.y = mouse_pos.y - size.y - 10

func _get_tile_name(tile_type: int) -> String:
	match tile_type:
		Enums.TileType.AIR: return "Air"
		Enums.TileType.DIRT: return "Scorched Earth"
		Enums.TileType.ROCK: return "Irradiated Rock"
		Enums.TileType.LADDER: return "Ladder"
		Enums.TileType.BUILT_WALL: return "Shelter Wall"
		Enums.TileType.ORE: return "Mineral Deposit"
		_: return "Unknown"
