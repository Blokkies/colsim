class_name WaterSystem
extends Node

var world = null
var _production_timer := 0.0
const PRODUCTION_INTERVAL := 45.0

func setup(p_world) -> void:
	world = p_world

func _process(delta: float) -> void:
	if world == null:
		return
	_production_timer += delta
	if _production_timer >= PRODUCTION_INTERVAL:
		_production_timer = 0.0
		_produce_water()

func _produce_water() -> void:
	for x in range(WorldGenerator.WORLD_WIDTH):
		for y in range(WorldGenerator.WORLD_HEIGHT):
			var cell = Vector2i(x, y)
			if world.get_tile_type(cell) == Enums.TileType.WELL:
				if _has_nearby_water_source(cell):
					GameManager.add_resource("clean_water", 1)

func _has_nearby_water_source(cell: Vector2i) -> bool:
	for dx in range(-3, 4):
		for dy in range(-3, 4):
			var check = cell + Vector2i(dx, dy)
			if world.is_in_bounds(check) and world.get_tile_type(check) == Enums.TileType.WATER_SOURCE:
				return true
	return false
