extends Node

var world = null
var time_system = null
var colonist_scene = null
var pathfinder = null

var _last_check_day := 0
var _next_event_day := 2
var pending_survivor = null  # {name, position, timer}
var used_names: Array = []
var _popup = null  # reference to UI popup

const MAX_COLONISTS := 8
const OFFER_DURATION := 30.0  # game seconds to accept

const ALL_NAMES = [
	"Ash", "Drift", "Ember", "Haze", "Lumen",
	"Moss", "Cinder", "Wisp", "Rust", "Echo",
	"Thorn", "Shade", "Flint", "Dust", "Wren",
	"Slate", "Birch", "Dusk", "Glow", "Spark"
]

func setup(p_world, p_time_system, p_colonist_scene, p_pathfinder) -> void:
	world = p_world
	time_system = p_time_system
	colonist_scene = p_colonist_scene
	pathfinder = p_pathfinder
	# Record already-used names
	for c in get_tree().get_nodes_in_group("colonists"):
		used_names.append(c.colonist_name)

func set_popup(p_popup) -> void:
	_popup = p_popup

func _process(delta: float) -> void:
	if time_system == null or world == null:
		return

	# Handle pending survivor timeout
	if pending_survivor != null:
		pending_survivor["timer"] -= delta
		if pending_survivor["timer"] <= 0:
			_dismiss_survivor()
		return

	# Check for new event
	if time_system.day_count >= _next_event_day and time_system.day_count > _last_check_day:
		_last_check_day = time_system.day_count
		if get_tree().get_nodes_in_group("colonists").size() < MAX_COLONISTS:
			_spawn_survivor_event()

func _spawn_survivor_event() -> void:
	var sname = _pick_name()
	if sname == "":
		return

	# Spawn position: surface edge of map
	var side = 0 if randf() < 0.5 else WorldGenerator.WORLD_WIDTH - 1
	var surface_y = 0
	for y in range(WorldGenerator.WORLD_HEIGHT):
		if world.is_solid(Vector2i(side, y)):
			surface_y = y - 1
			break

	var spawn_pos = world.cell_to_world(Vector2i(side, surface_y))
	pending_survivor = {"name": sname, "position": spawn_pos, "timer": OFFER_DURATION}

	EventBus.log_event("A survivor named " + sname + " has been spotted!", 1)
	if _popup:
		_popup.show_survivor(sname)

func accept_survivor() -> void:
	if pending_survivor == null:
		return
	var colonist = colonist_scene.instantiate()
	colonist.colonist_name = pending_survivor["name"]
	colonist.world = world
	colonist.position = pending_survivor["position"]
	world.get_node("Colonists").add_child(colonist)
	colonist.ai.pathfinder = pathfinder
	colonist.needs.hunger = 60.0  # Arrives hungry
	colonist.needs.energy = 40.0  # Arrives tired
	used_names.append(pending_survivor["name"])
	EventBus.log_event(pending_survivor["name"] + " has joined the colony!")
	pending_survivor = null
	if _popup:
		_popup.hide()

func dismiss_survivor() -> void:
	_dismiss_survivor()

func _dismiss_survivor() -> void:
	if pending_survivor != null:
		EventBus.log_event(pending_survivor["name"] + " wandered away...")
		pending_survivor = null
	if _popup:
		_popup.hide()

func _pick_name() -> String:
	var available = []
	for n in ALL_NAMES:
		if n not in used_names:
			available.append(n)
	if available.size() == 0:
		return ""
	available.shuffle()
	return available[0]
