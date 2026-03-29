extends Node

var colonist = null
var state_machine = null
var phase: String = "pickup"  # "pickup" or "deliver"
var target_item = null  # ResourceItem node
var target_crate_cell: Vector2i = Vector2i(-1, -1)

func enter() -> void:
	phase = "pickup"
	colonist.velocity = Vector2.ZERO
	colonist.play_anim("walk")
	if target_item == null or not is_instance_valid(target_item):
		_cancel_haul()
		return
	# Path to the item
	var item_cell = colonist.world.world_to_cell(target_item.position)
	var from_cell = colonist.get_cell()
	var path = colonist.ai.pathfinder.find_path(from_cell, item_cell)
	if path.size() == 0:
		_cancel_haul()
		return
	colonist.set_path(path)

func exit() -> void:
	target_item = null
	target_crate_cell = Vector2i(-1, -1)

func update(delta: float) -> void:
	if phase == "pickup":
		_update_pickup(delta)
	elif phase == "deliver":
		_update_deliver(delta)

func _update_pickup(delta: float) -> void:
	if target_item == null or not is_instance_valid(target_item):
		_cancel_haul()
		return
	var arrived = colonist.follow_path(delta)
	if arrived:
		# Pick up the item
		target_item.visible = false
		target_item.being_hauled = true
		var resource_name = ResourceTypes.NAMES.get(target_item.resource_type, "item")
		EventBus.log_event(colonist.colonist_name + " picked up " + str(target_item.amount) + " " + resource_name)
		# Find nearest storage crate
		target_crate_cell = _find_nearest_crate()
		if target_crate_cell == Vector2i(-1, -1):
			# No crate, deposit at feet into stockpile directly (limited capacity)
			_deposit_resources()
			return
		# Path to crate
		var from_cell = colonist.get_cell()
		# Find a walkable cell adjacent to the crate
		var work_cell = TaskManager.find_reachable_work_cell(target_crate_cell, from_cell, colonist.ai.pathfinder, colonist.world)
		if work_cell == Vector2i(-1, -1):
			# Can't reach crate, deposit at feet
			_deposit_resources()
			return
		var path = colonist.ai.pathfinder.find_path(from_cell, work_cell)
		if path.size() == 0:
			_deposit_resources()
			return
		colonist.set_path(path)
		colonist.play_anim("walk")
		phase = "deliver"

func _update_deliver(delta: float) -> void:
	if target_item == null or not is_instance_valid(target_item):
		_cancel_haul()
		return
	var arrived = colonist.follow_path(delta)
	if arrived:
		_deposit_resources()

func _deposit_resources() -> void:
	if target_item != null and is_instance_valid(target_item):
		var key = ResourceTypes.KEYS.get(target_item.resource_type, "")
		if key != "":
			GameManager.add_resource(key, target_item.amount)
			var resource_name = ResourceTypes.NAMES.get(target_item.resource_type, "item")
			EventBus.log_event(colonist.colonist_name + " stored " + str(target_item.amount) + " " + resource_name)
		target_item.queue_free()
	if colonist.ai.current_task:
		TaskManager.complete_task(colonist.ai.current_task)
		colonist.ai.current_task = null
	state_machine.transition_to("idle")
	colonist.ai.try_find_work_immediate()

func _find_nearest_crate() -> Vector2i:
	var from_cell = colonist.get_cell()
	var best_cell = Vector2i(-1, -1)
	var best_dist = 999999
	# Scan the world for STORAGE_CRATE tiles
	for x in range(WorldGenerator.WORLD_WIDTH):
		for y in range(WorldGenerator.WORLD_HEIGHT):
			var cell = Vector2i(x, y)
			if colonist.world.get_tile_type(cell) == Enums.TileType.STORAGE_CRATE:
				var dist = absi(cell.x - from_cell.x) + absi(cell.y - from_cell.y)
				if dist < best_dist:
					best_dist = dist
					best_cell = cell
	return best_cell

func _cancel_haul() -> void:
	if target_item != null and is_instance_valid(target_item):
		target_item.being_hauled = false
		target_item.visible = true
	if colonist.ai.current_task:
		TaskManager.release_task(colonist.ai.current_task)
		colonist.ai.current_task = null
	state_machine.transition_to("idle")
