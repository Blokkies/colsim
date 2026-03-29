extends Node

var world = null

func setup(p_world):
	world = p_world

func spawn_creatures():
	# Find all cavern air spaces (air tiles deep underground)
	var deep_air_tiles = []
	for x in range(WorldGenerator.WORLD_WIDTH):
		for y in range(WorldGenerator.SURFACE_LEVEL + 10, WorldGenerator.WORLD_HEIGHT):
			var cell = Vector2i(x, y)
			if not world.is_solid(cell):
				# Check it's actually in a cavern (has solid neighbors)
				var has_walls = false
				for offset in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
					if world.is_solid(cell + offset):
						has_walls = true
						break
				if has_walls:
					deep_air_tiles.append(cell)

	if deep_air_tiles.size() == 0:
		return

	var rng = RandomNumberGenerator.new()
	rng.randomize()

	# Spawn 15-30 glow bugs in caverns
	var num_bugs = rng.randi_range(15, 30)
	var bug_script = preload("res://scripts/creatures/glow_bug.gd")
	for i in range(mini(num_bugs, deep_air_tiles.size())):
		var cell = deep_air_tiles[rng.randi_range(0, deep_air_tiles.size() - 1)]
		var bug = Node2D.new()
		bug.set_script(bug_script)
		bug.position = world.cell_to_world(cell)
		bug.world = world
		world.add_child(bug)

	# Spawn 5-12 cave crawlers in deep areas (below rock level)
	var deep_tiles = deep_air_tiles.filter(func(c): return c.y > WorldGenerator.ROCK_LEVEL)
	var num_crawlers = rng.randi_range(5, 12)
	var crawler_script = preload("res://scripts/creatures/cave_crawler.gd")
	for i in range(mini(num_crawlers, deep_tiles.size())):
		var cell = deep_tiles[rng.randi_range(0, deep_tiles.size() - 1)]
		var crawler = Area2D.new()
		crawler.set_script(crawler_script)
		crawler.position = world.cell_to_world(cell)
		crawler.world = world
		world.add_child(crawler)

	EventBus.log_event("Strange creatures stir in the deep...")
