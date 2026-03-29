extends Node

const SAVE_PATH := "user://savegame.json"
const AUTO_SAVE_INTERVAL := 300.0  # 5 minutes

var _auto_save_timer := 0.0

func _process(delta: float) -> void:
	_auto_save_timer += delta
	if _auto_save_timer >= AUTO_SAVE_INTERVAL:
		_auto_save_timer = 0.0
		save_game()
		EventBus.log_event("Game auto-saved")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_F5:
			save_game()
			EventBus.log_event("Game saved!", 1)
		elif event.keycode == KEY_F9:
			load_game()
			EventBus.log_event("Game loaded!", 1)

func save_game() -> void:
	var world = get_tree().current_scene.get_node_or_null("World")
	if world == null:
		return

	var data = {}

	# Time
	if GameManager.time_system:
		data["time"] = {
			"current_hour": GameManager.time_system.current_hour,
			"day_count": GameManager.time_system.day_count,
		}

	# Stockpile
	data["stockpile"] = GameManager.stockpile.duplicate()

	# Tiles
	var tiles = []
	for y in range(WorldGenerator.WORLD_HEIGHT):
		var row = []
		for x in range(WorldGenerator.WORLD_WIDTH):
			row.append(world.get_tile_type(Vector2i(x, y)))
		tiles.append(row)
	data["tiles"] = tiles

	# Colonists
	var colonists_data = []
	for c in get_tree().get_nodes_in_group("colonists"):
		var cd = {
			"name": c.colonist_name,
			"x": c.global_position.x,
			"y": c.global_position.y,
			"hunger": c.needs.hunger,
			"energy": c.needs.energy,
			"mood": c.needs.mood,
		}
		if c.has_node("Jobs"):
			cd["priorities"] = c.jobs.priorities.duplicate()
		if c.needs.get("thirst") != null:
			cd["thirst"] = c.needs.thirst
		colonists_data.append(cd)
	data["colonists"] = colonists_data

	# Research
	if has_node("/root/ResearchManager"):
		data["research"] = ResearchManager.get_save_data()

	# Farm timers
	var farm_sys = world.get_node_or_null("FarmSystem")
	if farm_sys:
		var farm_data = {}
		for cell in farm_sys.tracked_tiles:
			var key = str(cell.x) + "," + str(cell.y)
			var td = farm_sys.tracked_tiles[cell]
			farm_data[key] = {"type": td["type"], "timer": td["timer"], "harvestable": td["harvestable"]}
		data["farms"] = farm_data

	# Write file
	var json_str = JSON.stringify(data, "  ")
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(json_str)
		file.close()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return

	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var json_str = file.get_as_text()
	file.close()

	var json = JSON.new()
	var err = json.parse(json_str)
	if err != OK:
		push_warning("Failed to parse save file")
		return

	var data = json.data
	if not data is Dictionary:
		return

	var world = get_tree().current_scene.get_node_or_null("World")
	if world == null:
		return

	# Restore tiles
	if data.has("tiles"):
		var tiles = data["tiles"]
		for y in range(mini(tiles.size(), WorldGenerator.WORLD_HEIGHT)):
			var row = tiles[y]
			for x in range(mini(row.size(), WorldGenerator.WORLD_WIDTH)):
				var tile_type = int(row[x])
				var cell = Vector2i(x, y)
				if TileDefs.ATLAS_COORDS.has(tile_type):
					var atlas_coord = TileDefs.ATLAS_COORDS[tile_type] as Vector2i
					world.terrain_layer.set_cell(cell, 0, atlas_coord)

	# Rebuild pathfinding
	var main = get_tree().current_scene
	if main.pathfinder:
		main.pathfinder.build_graph()

	# Restore stockpile
	if data.has("stockpile"):
		for key in data["stockpile"]:
			GameManager.stockpile[key] = int(data["stockpile"][key])

	# Restore time
	if data.has("time") and GameManager.time_system:
		GameManager.time_system.current_hour = data["time"]["current_hour"]
		GameManager.time_system.day_count = int(data["time"]["day_count"])

	# Restore colonists
	if data.has("colonists"):
		# Remove existing colonists
		for c in get_tree().get_nodes_in_group("colonists"):
			c.queue_free()

		# Wait a frame for cleanup
		await get_tree().process_frame

		var colonist_scene = preload("res://scenes/colonist/colonist.tscn")
		for cd in data["colonists"]:
			var colonist = colonist_scene.instantiate()
			colonist.colonist_name = cd.get("name", "Survivor")
			colonist.world = world
			colonist.position = Vector2(cd.get("x", 0), cd.get("y", 0))
			world.get_node("Colonists").add_child(colonist)
			colonist.ai.pathfinder = main.pathfinder
			colonist.needs.hunger = cd.get("hunger", 0.0)
			colonist.needs.energy = cd.get("energy", 100.0)
			colonist.needs.mood = cd.get("mood", 50.0)
			if cd.has("thirst") and "thirst" in colonist.needs:
				colonist.needs.thirst = cd.get("thirst", 0.0)
			if cd.has("priorities") and colonist.has_node("Jobs"):
				for key in cd["priorities"]:
					colonist.jobs.priorities[key] = int(cd["priorities"][key])

	# Restore research
	if data.has("research") and has_node("/root/ResearchManager"):
		ResearchManager.load_save_data(data["research"])

	# Restore farms
	var farm_sys = world.get_node_or_null("FarmSystem")
	if farm_sys and data.has("farms"):
		farm_sys.tracked_tiles.clear()
		for key in data["farms"]:
			var parts = key.split(",")
			if parts.size() == 2:
				var cell = Vector2i(int(parts[0]), int(parts[1]))
				var fd = data["farms"][key]
				farm_sys.tracked_tiles[cell] = {
					"type": int(fd["type"]),
					"timer": fd["timer"],
					"harvestable": fd["harvestable"],
				}

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)
