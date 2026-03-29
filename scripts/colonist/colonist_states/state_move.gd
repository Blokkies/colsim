extends Node

var colonist = null
var state_machine = null
var on_arrived_state: String = "idle"
var on_arrived_callback: Callable
var stuck_timer: float = 0.0
var last_pos: Vector2 = Vector2.ZERO
var move_timer: float = 0.0

const STUCK_TIMEOUT := 0.5
const STUCK_DISTANCE := 3.0
const MAX_MOVE_TIME := 15.0  # Abort if taking too long

func enter() -> void:
	stuck_timer = 0.0
	move_timer = 0.0
	last_pos = colonist.global_position
	colonist.play_anim("walk")

func exit() -> void:
	on_arrived_state = "idle"
	on_arrived_callback = Callable()
	stuck_timer = 0.0
	move_timer = 0.0

func update(delta: float) -> void:
	move_timer += delta

	var arrived = colonist.follow_path(delta)
	if arrived:
		if on_arrived_callback.is_valid():
			on_arrived_callback.call()
		else:
			state_machine.transition_to(on_arrived_state)
		return

	# Timeout: if path is taking way too long, abort
	if move_timer > MAX_MOVE_TIME:
		_abort()
		return

	# Stuck detection
	if colonist.global_position.distance_to(last_pos) < STUCK_DISTANCE:
		stuck_timer += delta
		if stuck_timer > STUCK_TIMEOUT:
			_abort()
			return
	else:
		stuck_timer = 0.0
		last_pos = colonist.global_position

func _abort() -> void:
	colonist.ai.on_stuck()
	colonist.current_path = []
	colonist.velocity = Vector2.ZERO
	state_machine.transition_to("idle")
