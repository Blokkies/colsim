class_name ColonistAI
extends Node

var colonist = null
var current_task = null
var decision_timer: float = 0.0
var pathfinder = null

var _blacklist: Dictionary = {}
var _hunger_warned: bool = false

const DECISION_INTERVAL := 0.3
const HUNGER_CRITICAL := 70.0
const ENERGY_CRITICAL := 15.0
const THIRST_CRITICAL := 60.0
const BLACKLIST_DURATION_MS := 5000

func _ready() -> void:
	colonist = get_parent()
	TaskManager.tasks_changed.connect(_on_tasks_changed)

func _process(delta: float) -> void:
	if colonist == null or colonist.world == null or pathfinder == null:
		return

	decision_timer += delta
	if decision_timer < DECISION_INTERVAL:
		return
	decision_timer = 0.0

	_try_find_work()

func _on_tasks_changed() -> void:
	if colonist == null or colonist.world == null or pathfinder == null:
		return
	if current_task != null:
		return
	if colonist.state_machine.current_state == null:
		return
	if colonist.state_machine.current_state.name.to_lower() != "idle":
		return
	decision_timer = DECISION_INTERVAL

func try_find_work_immediate() -> void:
	if colonist == null or colonist.world == null or pathfinder == null:
		return
	if current_task != null:
		return
	_try_find_work()

func _try_find_work() -> void:
	if colonist.state_machine.current_state == null:
		return
	if colonist.state_machine.current_state.name.to_lower() != "idle":
		return
	if current_task != null:
		return

	# Sleep if exhausted
	if colonist.needs.energy < ENERGY_CRITICAL:
		_start_sleep()
		return

	# Drink if thirsty
	if colonist.needs.thirst > THIRST_CRITICAL and GameManager.get_resource("clean_water") > 0:
		_start_drink()
		return

	# Hunger warning
	if colonist.needs.hunger < 50.0:
		_hunger_warned = false
	if colonist.needs.hunger > HUNGER_CRITICAL:
		if not _hunger_warned:
			EventBus.log_event(colonist.colonist_name + " is starving!", 1)
			_hunger_warned = true
		if GameManager.food_stockpile > 0:
			_start_eat()
			return

	# Find work
	var task = _find_best_task()
	if task:
		current_task = task
		TaskManager.assign_task(task, colonist)
		_execute_task(task)
		return

	# No dig/build tasks, check for haul work
	_try_find_haul_task()



func _find_best_task() -> Variant:
	var from_cell = colonist.get_cell()
	var available = TaskManager.get_available_tasks()
	if available.size() == 0:
		return null

	# Clean expired blacklist
	var now = Time.get_ticks_msec()
	var expired = []
	for key in _blacklist:
		if _blacklist[key] <= now:
			expired.append(key)
	for key in expired:
		_blacklist.erase(key)

	# Map task types to job keys and filter by allowed jobs
	var job_map = {
		Enums.TaskType.DIG: "dig",
		Enums.TaskType.BUILD: "build",
		Enums.TaskType.HAUL: "haul",
		Enums.TaskType.TEND: "tend",
	}
	var filtered = []
	for task in available:
		var job_key = job_map.get(task.type, "")
		if job_key != "" and not colonist.jobs.is_allowed(job_key):
			continue
		filtered.append(task)
	available = filtered

	# Sort by priority-weighted distance (lower priority number = higher importance)
	available.sort_custom(func(a, b):
		var ja = job_map.get(a.type, "")
		var jb = job_map.get(b.type, "")
		var pa = colonist.jobs.get_priority(ja) if ja != "" else 5
		var pb = colonist.jobs.get_priority(jb) if jb != "" else 5
		var da = pa * 20 + absi(a.target_cell.x - from_cell.x) + absi(a.target_cell.y - from_cell.y)
		var db = pb * 20 + absi(b.target_cell.x - from_cell.x) + absi(b.target_cell.y - from_cell.y)
		return da < db
	)

	var attempts = 0
	for task in available:
		if attempts >= 8:
			break
		if task in _blacklist:
			continue
		# Skip tasks already being worked by someone else
		if task.assigned_to != null and task.assigned_to != colonist:
			continue
		if not TaskManager.has_work_positions(task.target_cell, colonist.world):
			continue

		var work_cell = TaskManager.find_reachable_work_cell(task.target_cell, from_cell, pathfinder, colonist.world)
		attempts += 1
		if work_cell != Vector2i(-1, -1):
			return task

	return null

func _execute_task(task) -> void:
	var from_cell = colonist.get_cell()
	var work_cell = TaskManager.find_reachable_work_cell(task.target_cell, from_cell, pathfinder, colonist.world)
	if work_cell == Vector2i(-1, -1):
		TaskManager.release_task(task)
		current_task = null
		return

	var path = pathfinder.find_path(from_cell, work_cell)
	if path.size() == 0:
		TaskManager.release_task(task)
		current_task = null
		return

	colonist.set_path(path)
	var move_state = colonist.state_machine.states["move"]
	move_state.on_arrived_callback = _on_arrived_at_task.bind(task)
	colonist.state_machine.transition_to("move")

func _on_arrived_at_task(task) -> void:
	if task.status == Enums.TaskStatus.COMPLETE or task.status == Enums.TaskStatus.CANCELLED:
		current_task = null
		try_find_work_immediate()
		return

	match task.type:
		Enums.TaskType.DIG:
			var dig_state = colonist.state_machine.states["dig"]
			dig_state.target_cell = task.target_cell
			colonist.state_machine.transition_to("dig")
		Enums.TaskType.BUILD:
			var build_state = colonist.state_machine.states["build"]
			build_state.target_cell = task.target_cell
			colonist.state_machine.transition_to("build")
		Enums.TaskType.EAT:
			colonist.state_machine.transition_to("eat")
		Enums.TaskType.HAUL:
			# Haul state is started directly by _try_find_haul_task
			pass
		Enums.TaskType.TEND:
			var tend_state = colonist.state_machine.states["tend"]
			tend_state.target_cell = task.target_cell
			colonist.state_machine.transition_to("tend")

func _start_sleep() -> void:
	current_task = null
	EventBus.log_event(colonist.colonist_name + " is exhausted...", 1)
	colonist.state_machine.transition_to("sleep")

func _start_eat() -> void:
	current_task = Task.new(Enums.TaskType.EAT, colonist.get_cell(), 10)
	colonist.state_machine.transition_to("eat")

func _start_drink() -> void:
	current_task = Task.new(Enums.TaskType.EAT, colonist.get_cell(), 10)
	colonist.state_machine.transition_to("drink")

func _try_find_haul_task() -> void:
	if not colonist.jobs.is_allowed("haul"):
		return
	var items = get_tree().get_nodes_in_group("resource_items")
	if items.size() == 0:
		return
	var from_cell = colonist.get_cell()
	# Find nearest unhauled item
	var best_item = null
	var best_dist = 999999
	for item in items:
		if not is_instance_valid(item) or item.being_hauled:
			continue
		var item_cell = colonist.world.world_to_cell(item.position)
		var dist = absi(item_cell.x - from_cell.x) + absi(item_cell.y - from_cell.y)
		if dist < best_dist:
			best_dist = dist
			best_item = item
	if best_item == null:
		return
	# Check we can path to the item
	var item_cell = colonist.world.world_to_cell(best_item.position)
	var path = pathfinder.find_path(from_cell, item_cell)
	if path.size() == 0:
		return
	# Create haul task and start hauling
	best_item.being_hauled = true
	var task = Task.new(Enums.TaskType.HAUL, item_cell, -1)
	TaskManager.add_task(task)
	current_task = task
	TaskManager.assign_task(task, colonist)
	var haul_state = colonist.state_machine.states["haul"]
	haul_state.target_item = best_item
	colonist.state_machine.transition_to("haul")

func on_stuck() -> void:
	if current_task != null:
		_blacklist[current_task] = Time.get_ticks_msec() + BLACKLIST_DURATION_MS
		TaskManager.release_task(current_task)
		current_task = null
