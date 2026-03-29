class_name World
extends Node2D

const TILE_SIZE := 64
const TERRAIN_SOURCE_ID := 0
const DESIGNATION_SOURCE_ID := 0

var terrain_layer: TileMapLayer
var background_layer: TileMapLayer
var designation_layer: TileMapLayer
var pathfinder = null  # SideViewAStar, set by main.gd
var radiation_system = null  # RadiationSystem, set by main.gd
var spawn_cell: Vector2i

signal tile_changed(cell: Vector2i)

func _ready() -> void:
	terrain_layer = $TerrainLayer
	background_layer = $BackgroundLayer
	designation_layer = $DesignationLayer
	_apply_terrain_edge_shader()

func generate() -> void:
	var generator = WorldGenerator.new()
	spawn_cell = generator.generate(terrain_layer, TERRAIN_SOURCE_ID)

func get_spawn_world_pos() -> Vector2:
	return cell_to_world(spawn_cell)

# --- Tile queries ---

func get_tile_type(cell: Vector2i) -> int:
	var atlas_coord = terrain_layer.get_cell_atlas_coords(cell)
	if atlas_coord == Vector2i(-1, -1):
		return Enums.TileType.AIR
	return atlas_coord.x

func is_solid(cell: Vector2i) -> bool:
	return TileDefs.is_solid(get_tile_type(cell))

func is_climbable(cell: Vector2i) -> bool:
	return TileDefs.is_climbable(get_tile_type(cell))

func get_dig_time(cell: Vector2i) -> float:
	return TileDefs.get_dig_time(get_tile_type(cell))

func get_tile_type_name(cell: Vector2i) -> String:
	var tt = get_tile_type(cell)
	match tt:
		Enums.TileType.ROCK: return "rock"
		Enums.TileType.ORE: return "rock"
		Enums.TileType.DIRT: return "dirt"
		_: return "dirt"

func is_in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < WorldGenerator.WORLD_WIDTH and cell.y >= 0 and cell.y < WorldGenerator.WORLD_HEIGHT

# --- Tile modification ---

func dig_tile(cell: Vector2i) -> void:
	if not is_in_bounds(cell):
		return
	if not is_solid(cell):
		return
	var atlas_coord = TileDefs.ATLAS_COORDS[Enums.TileType.AIR] as Vector2i
	terrain_layer.set_cell(cell, TERRAIN_SOURCE_ID, atlas_coord)
	designation_layer.set_cell(cell, -1)
	tile_changed.emit(cell)

func build_tile(cell: Vector2i, tile_type: int = Enums.TileType.BUILT_WALL) -> void:
	if not is_in_bounds(cell):
		return
	var atlas_coord = TileDefs.ATLAS_COORDS[tile_type] as Vector2i
	terrain_layer.set_cell(cell, TERRAIN_SOURCE_ID, atlas_coord)
	# Keep background layer in sync for built structures
	if atlas_coord.x > 0:
		background_layer.set_cell(cell, TERRAIN_SOURCE_ID, atlas_coord)
	designation_layer.set_cell(cell, -1)
	tile_changed.emit(cell)

func designate_dig(cell: Vector2i) -> void:
	if not is_in_bounds(cell) or not is_solid(cell):
		return
	var atlas_coord = TileDefs.DESIGNATION_ATLAS_COORDS[Enums.ToolMode.DIG] as Vector2i
	designation_layer.set_cell(cell, DESIGNATION_SOURCE_ID, atlas_coord)
	var task = Task.new(Enums.TaskType.DIG, cell, 0)
	TaskManager.add_task(task)

func designate_build(cell: Vector2i, build_type: int = Enums.TileType.BUILT_WALL) -> void:
	if not is_in_bounds(cell):
		return
	var costs = ResourceTypes.BUILD_COSTS.get(build_type, {})
	if costs.size() > 0 and not GameManager.can_afford(costs):
		EventBus.log_event("Not enough resources!", 1)
		return
	if is_solid(cell):
		# Auto-dig first, then build after dig completes
		var atlas_coord = TileDefs.DESIGNATION_ATLAS_COORDS[Enums.ToolMode.DIG] as Vector2i
		designation_layer.set_cell(cell, DESIGNATION_SOURCE_ID, atlas_coord)
		var dig_task = Task.new(Enums.TaskType.DIG, cell, 0)
		dig_task.queued_build_type = build_type
		TaskManager.add_task(dig_task)
	else:
		var atlas_coord = TileDefs.DESIGNATION_ATLAS_COORDS[Enums.ToolMode.BUILD_WALL] as Vector2i
		designation_layer.set_cell(cell, DESIGNATION_SOURCE_ID, atlas_coord)
		var task = Task.new(Enums.TaskType.BUILD, cell, 0)
		task.build_type = build_type
		TaskManager.add_task(task)

func cancel_designation(cell: Vector2i) -> void:
	designation_layer.set_cell(cell, -1)
	TaskManager.cancel_tasks_at(cell)

# --- Coordinate conversion ---

func world_to_cell(world_pos: Vector2) -> Vector2i:
	return terrain_layer.local_to_map(terrain_layer.to_local(world_pos))

func cell_to_world(cell: Vector2i) -> Vector2:
	return terrain_layer.to_global(terrain_layer.map_to_local(cell))

func get_radiation_at(cell: Vector2i) -> float:
	if radiation_system:
		return radiation_system.get_radiation_at(cell)
	return 0.0

# --- Background layer (dark cave walls behind dug areas) ---

func populate_background() -> void:
	for x in range(WorldGenerator.WORLD_WIDTH):
		for y in range(WorldGenerator.WORLD_HEIGHT):
			var cell := Vector2i(x, y)
			var atlas = terrain_layer.get_cell_atlas_coords(cell)
			# Copy all non-air tiles to background layer
			if atlas != Vector2i(-1, -1) and atlas.x > 0:
				background_layer.set_cell(cell, TERRAIN_SOURCE_ID, atlas)

func _apply_terrain_edge_shader() -> void:
	var edge_shader = load("res://resources/shaders/terrain_edge.gdshader")
	if edge_shader:
		var mat = ShaderMaterial.new()
		mat.shader = edge_shader
		terrain_layer.material = mat
