class_name PowerSystem
extends Node

var world = null
var generators: Array = []  # Vector2i positions
var cables: Array = []
var powered_tiles: Dictionary = {}  # Vector2i -> bool
var _update_timer := 0.0
var _fuel_timer := 0.0

const UPDATE_INTERVAL := 2.0
const FUEL_INTERVAL := 30.0  # Consume 1 ration per generator per 30s

func setup(p_world):
	world = p_world
	world.tile_changed.connect(_on_tile_changed)

func _process(delta):
	_update_timer += delta
	if _update_timer >= UPDATE_INTERVAL:
		_update_timer = 0.0
		_rebuild_power_grid()

	_fuel_timer += delta
	if _fuel_timer >= FUEL_INTERVAL:
		_fuel_timer = 0.0
		_consume_fuel()

func _rebuild_power_grid():
	generators.clear()
	cables.clear()
	powered_tiles.clear()

	# Scan for generators and cables
	for x in range(WorldGenerator.WORLD_WIDTH):
		for y in range(WorldGenerator.WORLD_HEIGHT):
			var cell = Vector2i(x, y)
			var tt = world.get_tile_type(cell)
			if tt == Enums.TileType.GENERATOR:
				generators.append(cell)
			elif tt == Enums.TileType.POWER_CABLE:
				cables.append(cell)

	# Flood fill from each generator through cables
	for gen in generators:
		if not GameManager.consume_resource("rations", 0):  # Check if has fuel (don't consume)
			continue  # Unpowered generator
		_flood_power(gen)

func _flood_power(start: Vector2i):
	var queue = [start]
	var visited = {start: true}
	while queue.size() > 0:
		var cell = queue.pop_front()
		powered_tiles[cell] = true
		# Check 4 neighbors
		for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var neighbor = cell + offset
			if visited.has(neighbor):
				continue
			visited[neighbor] = true
			var tt = world.get_tile_type(neighbor)
			if tt == Enums.TileType.POWER_CABLE or tt == Enums.TileType.ELECTRIC_LIGHT or tt == Enums.TileType.GENERATOR:
				queue.append(neighbor)
			# Also power adjacent non-cable tiles (buildings within 1 tile of cable)
			powered_tiles[neighbor] = true

func _consume_fuel():
	for gen in generators:
		GameManager.consume_resource("rations", 1)

func is_powered(cell: Vector2i) -> bool:
	return powered_tiles.get(cell, false)

func _on_tile_changed(_cell):
	_rebuild_power_grid()
