class_name TileDefs
extends RefCounted

# Atlas coordinates for each tile type in the terrain atlas (64x64 tiles, single row)
const ATLAS_COORDS = {
	0: Vector2i(0, 0),  # AIR
	1: Vector2i(1, 0),  # DIRT
	2: Vector2i(2, 0),  # ROCK
	3: Vector2i(3, 0),  # LADDER
	4: Vector2i(4, 0),  # BUILT_WALL
	5: Vector2i(5, 0),  # ORE
	6: Vector2i(6, 0),  # STORAGE_CRATE
	7: Vector2i(7, 0),  # BED
	8: Vector2i(8, 0),  # FLOOR
	9: Vector2i(9, 0),  # DOOR
	10: Vector2i(10, 0), # TORCH
	11: Vector2i(11, 0), # PILLAR
	12: Vector2i(12, 0), # MUSHROOM_FARM
	13: Vector2i(13, 0), # SCAVENGER_POST
	14: Vector2i(14, 0), # WATER_SOURCE
	15: Vector2i(15, 0), # WELL
	16: Vector2i(16, 0), # RESEARCH_STATION
	17: Vector2i(17, 0), # GENERATOR
	18: Vector2i(18, 0), # POWER_CABLE
	19: Vector2i(19, 0), # ELECTRIC_LIGHT
}

const DESIGNATION_ATLAS_COORDS = {
	1: Vector2i(0, 0),  # DIG
	2: Vector2i(1, 0),  # BUILD_WALL
	3: Vector2i(1, 0),  # BUILD_LADDER
	4: Vector2i(1, 0),  # BUILD_CRATE
	5: Vector2i(1, 0),  # BUILD_BED
	7: Vector2i(1, 0),  # BUILD_FLOOR
	8: Vector2i(1, 0),  # BUILD_DOOR
	9: Vector2i(1, 0),  # BUILD_TORCH
	10: Vector2i(1, 0), # BUILD_PILLAR
	11: Vector2i(1, 0), # BUILD_MUSHROOM_FARM
	12: Vector2i(1, 0), # BUILD_SCAVENGER_POST
	13: Vector2i(1, 0), # BUILD_WELL
	14: Vector2i(1, 0), # BUILD_RESEARCH_STATION
	15: Vector2i(1, 0), # BUILD_GENERATOR
	16: Vector2i(1, 0), # BUILD_POWER_CABLE
	17: Vector2i(1, 0), # BUILD_ELECTRIC_LIGHT
}

# Tile properties
const TILE_PROPS = {
	0: { "is_solid": false, "dig_time": 0.0, "is_climbable": false },  # AIR
	1: { "is_solid": true, "dig_time": 1.0, "is_climbable": false },   # DIRT
	2: { "is_solid": true, "dig_time": 3.0, "is_climbable": false },   # ROCK
	3: { "is_solid": false, "dig_time": 0.0, "is_climbable": true },   # LADDER
	4: { "is_solid": true, "dig_time": 0.5, "is_climbable": false },   # BUILT_WALL
	5: { "is_solid": true, "dig_time": 4.0, "is_climbable": false },   # ORE
	6: { "is_solid": true, "dig_time": 0.5, "is_climbable": false },   # STORAGE_CRATE
	7: { "is_solid": false, "dig_time": 0.3, "is_climbable": false },  # BED
	8: { "is_solid": false, "dig_time": 0.3, "is_climbable": false },  # FLOOR
	9: { "is_solid": false, "dig_time": 0.3, "is_climbable": false },  # DOOR
	10: { "is_solid": false, "dig_time": 0.1, "is_climbable": false }, # TORCH
	11: { "is_solid": true, "dig_time": 0.5, "is_climbable": false },  # PILLAR
	12: { "is_solid": false, "dig_time": 0.3, "is_climbable": false }, # MUSHROOM_FARM
	13: { "is_solid": false, "dig_time": 0.3, "is_climbable": false }, # SCAVENGER_POST
	14: { "is_solid": false, "dig_time": 0.0, "is_climbable": false }, # WATER_SOURCE
	15: { "is_solid": true, "dig_time": 0.5, "is_climbable": false },  # WELL
	16: { "is_solid": true, "dig_time": 0.5, "is_climbable": false },  # RESEARCH_STATION
	17: { "is_solid": true, "dig_time": 1.0, "is_climbable": false },  # GENERATOR
	18: { "is_solid": false, "dig_time": 0.1, "is_climbable": false }, # POWER_CABLE
	19: { "is_solid": false, "dig_time": 0.1, "is_climbable": false }, # ELECTRIC_LIGHT
}

static func is_solid(tile_type: int) -> bool:
	if TILE_PROPS.has(tile_type):
		return TILE_PROPS[tile_type]["is_solid"]
	return false

static func get_dig_time(tile_type: int) -> float:
	if TILE_PROPS.has(tile_type):
		return TILE_PROPS[tile_type]["dig_time"]
	return 0.0

static func is_climbable(tile_type: int) -> bool:
	if TILE_PROPS.has(tile_type):
		return TILE_PROPS[tile_type]["is_climbable"]
	return false

static func is_floor_support(tile_type: int) -> bool:
	return tile_type == 8  # FLOOR
