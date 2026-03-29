class_name SideViewAStar
extends RefCounted

var astar := AStar2D.new()
var world = null
var width: int
var height: int

func setup(p_world, p_width: int, p_height: int) -> void:
	world = p_world
	width = p_width
	height = p_height
	build_graph()

func build_graph() -> void:
	astar.clear()
	astar.reserve_space(width * height)
	for x in range(width):
		for y in range(height):
			var cell := Vector2i(x, y)
			if not world.is_solid(cell):
				var id := _cell_to_id(cell)
				astar.add_point(id, Vector2(x, y))

	for x in range(width):
		for y in range(height):
			var cell := Vector2i(x, y)
			var id := _cell_to_id(cell)
			if not astar.has_point(id):
				continue
			_connect_neighbors(cell)

func _is_floor_tile(cell: Vector2i) -> bool:
	return world.get_tile_type(cell) == 8  # FLOOR

func _connect_neighbors(cell: Vector2i) -> void:
	var id := _cell_to_id(cell)
	var below := cell + Vector2i(0, 1)
	var has_floor: bool = (below.y >= height) or world.is_solid(below) or _is_floor_tile(below)
	var on_ladder: bool = world.is_climbable(cell)

	if has_floor or on_ladder:
		for dx in [-1, 1]:
			# Flat walk: same level
			var neighbor := cell + Vector2i(dx, 0)
			if _is_valid(neighbor):
				var nid := _cell_to_id(neighbor)
				if astar.has_point(nid):
					var n_below := neighbor + Vector2i(0, 1)
					var n_supported: bool = (n_below.y >= height) or world.is_solid(n_below) or world.is_climbable(neighbor) or _is_floor_tile(n_below)
					if n_supported:
						if not astar.are_points_connected(id, nid):
							astar.connect_points(id, nid, true)
					else:
						# Can walk off a ledge (one-way)
						if not astar.are_points_connected(id, nid):
							astar.connect_points(id, nid, false)

			# Step up: if neighbor at same level is solid, check one tile up + over
			var same_level := cell + Vector2i(dx, 0)
			if _is_valid(same_level) and world.is_solid(same_level):
				var step_up := cell + Vector2i(dx, -1)
				if _is_valid(step_up):
					var step_id := _cell_to_id(step_up)
					if astar.has_point(step_id):
						# The step-up cell is air, and it has floor support
						# (the solid block we're stepping onto IS the floor)
						if not astar.are_points_connected(id, step_id):
							astar.connect_points(id, step_id, true)

	if on_ladder:
		for dy in [-1, 1]:
			var neighbor := cell + Vector2i(0, dy)
			if not _is_valid(neighbor):
				continue
			var nid := _cell_to_id(neighbor)
			if not astar.has_point(nid):
				continue
			if world.is_climbable(neighbor) or dy == -1:
				if not astar.are_points_connected(id, nid):
					astar.connect_points(id, nid, true)

	if not has_floor and not on_ladder:
		var fall_target := below
		var fid := _cell_to_id(fall_target)
		if _is_valid(fall_target) and astar.has_point(fid):
			if not astar.are_points_connected(id, fid):
				astar.connect_points(id, fid, false)

func find_path(from_cell: Vector2i, to_cell: Vector2i) -> Array:
	var from_id := _cell_to_id(from_cell)
	var to_id := _cell_to_id(to_cell)
	if not astar.has_point(from_id) or not astar.has_point(to_id):
		return []
	var point_path = astar.get_point_path(from_id, to_id)
	var world_path: Array = []
	for p in point_path:
		var world_pos = world.cell_to_world(Vector2i(int(p.x), int(p.y)))
		# Offset to slightly above tile bottom (clearance from collision boundary)
		# Tile center + 12 instead of +16 gives 4px above the floor surface
		world_pos.y += 24.0
		world_path.append(world_pos)
	return world_path

func update_tile(cell: Vector2i) -> void:
	var cells_to_update: Array[Vector2i] = [cell]
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var neighbor := cell + Vector2i(dx, dy)
			if _is_valid(neighbor):
				cells_to_update.append(neighbor)

	for c in cells_to_update:
		var id := _cell_to_id(c)
		var is_air: bool = not world.is_solid(c)
		var has_point: bool = astar.has_point(id)
		if is_air and not has_point:
			astar.add_point(id, Vector2(c.x, c.y))
		elif not is_air and has_point:
			astar.remove_point(id)

	for c in cells_to_update:
		var id := _cell_to_id(c)
		if not astar.has_point(id):
			continue
		for connected_id in astar.get_point_connections(id):
			astar.disconnect_points(id, connected_id)
			if astar.are_points_connected(connected_id, id):
				astar.disconnect_points(connected_id, id)

	for c in cells_to_update:
		var id := _cell_to_id(c)
		if not astar.has_point(id):
			continue
		_connect_neighbors(c)

func _cell_to_id(cell: Vector2i) -> int:
	return cell.y * width + cell.x

func _is_valid(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < width and cell.y >= 0 and cell.y < height
