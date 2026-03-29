class_name RadiationSystem
extends Node

var radiation_map: Dictionary = {}  # Vector2i -> float (0.0-1.0 intensity)
var world = null
var storm_bonus: float = 0.0

func setup(p_world) -> void:
	world = p_world

func generate_radiation(rng: RandomNumberGenerator) -> void:
	# Place radiation pockets in rock layer (scaled with world size)
	var num_pockets = rng.randi_range(8, 14)
	for i in range(num_pockets):
		var cx = rng.randi_range(5, WorldGenerator.WORLD_WIDTH - 5)
		var cy = rng.randi_range(WorldGenerator.ROCK_LEVEL + 2, WorldGenerator.WORLD_HEIGHT - 4)
		var radius = rng.randi_range(3, 6)
		for dx in range(-radius, radius + 1):
			for dy in range(-radius, radius + 1):
				var cell = Vector2i(cx + dx, cy + dy)
				var dist = sqrt(dx * dx + dy * dy)
				if dist <= radius:
					var intensity = 1.0 - (dist / float(radius))
					radiation_map[cell] = maxf(radiation_map.get(cell, 0.0), intensity)

func get_radiation_at(cell: Vector2i) -> float:
	return radiation_map.get(cell, 0.0) + storm_bonus
