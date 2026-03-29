extends Node

var all_tasks: Array = []

signal task_added(task)
signal task_completed(task)
signal tasks_changed()

func add_task(task) -> void:
	for existing in all_tasks:
		if existing.target_cell == task.target_cell and existing.type == task.type and existing.status != Enums.TaskStatus.CANCELLED:
			return
	all_tasks.append(task)
	task_added.emit(task)
	tasks_changed.emit()

func complete_task(task) -> void:
	task.status = Enums.TaskStatus.COMPLETE
	task.assigned_to = null
	task_completed.emit(task)
	tasks_changed.emit()

func cancel_task(task) -> void:
	task.status = Enums.TaskStatus.CANCELLED
	task.assigned_to = null

func cancel_tasks_at(cell: Vector2i) -> void:
	for task in all_tasks:
		if task.target_cell == cell and task.status != Enums.TaskStatus.COMPLETE:
			cancel_task(task)

func release_task(task) -> void:
	if task.status == Enums.TaskStatus.COMPLETE or task.status == Enums.TaskStatus.CANCELLED:
		return
	task.status = Enums.TaskStatus.PENDING
	task.assigned_to = null
	tasks_changed.emit()

func get_available_tasks() -> Array:
	var result = []
	for task in all_tasks:
		if task.status == Enums.TaskStatus.PENDING:
			result.append(task)
		elif task.status == Enums.TaskStatus.ASSIGNED:
			# If assigned colonist is gone or no longer working on it, make available
			if task.assigned_to == null or not is_instance_valid(task.assigned_to):
				task.status = Enums.TaskStatus.PENDING
				task.assigned_to = null
				result.append(task)
			elif task.assigned_to.ai.current_task != task:
				task.status = Enums.TaskStatus.PENDING
				task.assigned_to = null
				result.append(task)
	return result

func assign_task(task, colonist) -> void:
	task.status = Enums.TaskStatus.ASSIGNED
	task.assigned_to = colonist

func has_work_positions(target: Vector2i, world) -> bool:
	for dx in range(-2, 3):
		for dy in range(-2, 3):
			if dx == 0 and dy == 0:
				continue
			var cell = target + Vector2i(dx, dy)
			if not world.is_in_bounds(cell) or world.is_solid(cell):
				continue
			if absi(cell.x - target.x) + absi(cell.y - target.y) > 2:
				continue
			return true
	return false

func find_reachable_work_cell(target: Vector2i, from: Vector2i, pathfinder, world) -> Vector2i:
	if world == null:
		return Vector2i(-1, -1)
	var candidates = []
	for dx in range(-2, 3):
		for dy in range(-2, 3):
			if dx == 0 and dy == 0:
				continue
			var cell = target + Vector2i(dx, dy)
			if not world.is_in_bounds(cell) or world.is_solid(cell):
				continue
			if absi(cell.x - target.x) + absi(cell.y - target.y) > 2:
				continue
			candidates.append(cell)

	candidates.sort_custom(func(a, b):
		var da = absi(a.x - from.x) + absi(a.y - from.y)
		var db = absi(b.x - from.x) + absi(b.y - from.y)
		return da < db
	)

	var max_attempts = mini(candidates.size(), 4)
	for i in range(max_attempts):
		var path = pathfinder.find_path(from, candidates[i])
		if path.size() > 0:
			return candidates[i]
	return Vector2i(-1, -1)

func _process(_delta: float) -> void:
	# Cleanup completed/cancelled tasks periodically
	var i = all_tasks.size() - 1
	while i >= 0:
		if all_tasks[i].status == Enums.TaskStatus.COMPLETE or all_tasks[i].status == Enums.TaskStatus.CANCELLED:
			all_tasks.remove_at(i)
		i -= 1
