class_name FarmSystem
extends Node

var world = null
var tracked_tiles: Dictionary = {}  # Vector2i -> {type, timer, harvestable}
const MUSHROOM_GROW_TIME := 60.0
const SCAVENGER_CYCLE_TIME := 90.0

func setup(p_world) -> void:
	world = p_world
	world.tile_changed.connect(_on_tile_changed)

func _process(delta: float) -> void:
	for cell in tracked_tiles:
		var data = tracked_tiles[cell]
		if data["harvestable"]:
			continue
		data["timer"] += delta
		var grow_time = MUSHROOM_GROW_TIME if data["type"] == Enums.TileType.MUSHROOM_FARM else SCAVENGER_CYCLE_TIME
		if data["timer"] >= grow_time:
			data["harvestable"] = true
			# Create TEND task
			var task = Task.new(Enums.TaskType.TEND, cell, 1)
			TaskManager.add_task(task)
			EventBus.log_event("Harvest ready at " + str(cell))

func reset_timer(cell: Vector2i) -> void:
	if tracked_tiles.has(cell):
		tracked_tiles[cell]["timer"] = 0.0
		tracked_tiles[cell]["harvestable"] = false

func _on_tile_changed(cell: Vector2i) -> void:
	var tile_type = world.get_tile_type(cell)
	if tile_type == Enums.TileType.MUSHROOM_FARM or tile_type == Enums.TileType.SCAVENGER_POST:
		tracked_tiles[cell] = {"type": tile_type, "timer": 0.0, "harvestable": false}
	elif tracked_tiles.has(cell):
		tracked_tiles.erase(cell)
