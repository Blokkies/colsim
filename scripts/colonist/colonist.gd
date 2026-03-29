class_name Colonist
extends CharacterBody2D

const SPEED := 120.0
const GRAVITY := 900.0
const CLIMB_SPEED := 100.0
const ARRIVAL_THRESHOLD := 24.0

@onready var state_machine = $StateMachine
@onready var needs = $Needs
@onready var ai = $AI
@onready var jobs = $Jobs
@onready var name_label = $NameLabel
@onready var anim_sprite = $AnimatedSprite2D

var colonist_name: String = "Colonist"
var current_path: Array = []
var path_index: int = 0
var world = null

func _ready() -> void:
	add_to_group("colonists")
	name_label.text = colonist_name

func _physics_process(delta: float) -> void:
	if not is_on_floor() and not _is_on_ladder():
		velocity.y += GRAVITY * delta
		velocity.y = minf(velocity.y, 600.0)
	elif is_on_floor():
		velocity.y = 0.0

	move_and_slide()

func _is_on_ladder() -> bool:
	if world == null:
		return false
	var cell = world.world_to_cell(global_position)
	return world.is_climbable(cell)

func _is_near_wall() -> bool:
	if world == null:
		return false
	var cell = world.world_to_cell(global_position)
	return world.is_solid(cell + Vector2i(-1, 0)) or world.is_solid(cell + Vector2i(1, 0))

func follow_path(_delta: float) -> bool:
	if path_index >= current_path.size():
		velocity.x = 0.0
		return true

	# Skip intermediate waypoints that are in the same horizontal direction
	_skip_aligned_waypoints()

	var target: Vector2 = current_path[path_index]
	var diff = target - global_position
	var on_ladder = _is_on_ladder()

	# Step-up detection: target is noticeably above and close horizontally
	var is_step_up = diff.y < -32.0 and abs(diff.x) < 56.0 and is_on_floor()

	# Vertical movement on ladders
	if on_ladder and abs(diff.y) > ARRIVAL_THRESHOLD:
		velocity.y = -CLIMB_SPEED if diff.y < 0 else CLIMB_SPEED
	elif is_step_up:
		velocity.y = -500.0
		velocity.x = SPEED * 1.2 if diff.x > 0 else -SPEED * 1.2
		anim_sprite.flip_h = diff.x < 0

	# Horizontal movement (not during step-up or vertical climb)
	if not is_step_up:
		if abs(diff.x) > 4.0:
			velocity.x = SPEED if diff.x > 0 else -SPEED
			anim_sprite.flip_h = diff.x < 0
		else:
			velocity.x = 0.0

	# Arrival check
	var arrived_at_waypoint = false
	if on_ladder:
		arrived_at_waypoint = diff.length() < ARRIVAL_THRESHOLD
	elif is_step_up:
		arrived_at_waypoint = diff.length() < ARRIVAL_THRESHOLD * 1.5
	else:
		arrived_at_waypoint = abs(diff.x) < ARRIVAL_THRESHOLD

	if arrived_at_waypoint:
		path_index += 1
		if path_index >= current_path.size():
			velocity = Vector2.ZERO
			return true

	return false

func _skip_aligned_waypoints() -> void:
	# If current and next waypoint are at the same Y (horizontal walk),
	# and we're past the current one, skip to the next
	while path_index < current_path.size() - 1:
		var current_target: Vector2 = current_path[path_index]
		var next_target: Vector2 = current_path[path_index + 1]
		# Both at same Y level (horizontal movement)
		if abs(current_target.y - next_target.y) < 4.0:
			var to_current = current_target.x - global_position.x
			var to_next = next_target.x - current_target.x
			# If current and next are in the same direction, and we're close to current, skip it
			if sign(to_current) == sign(to_next) and abs(to_current) < ARRIVAL_THRESHOLD:
				path_index += 1
				continue
		break

func set_path(path: Array) -> void:
	current_path = path
	path_index = 0

func get_cell() -> Vector2i:
	if world:
		return world.world_to_cell(global_position)
	return Vector2i.ZERO

func play_anim(anim_name: String) -> void:
	if anim_sprite.animation != anim_name:
		anim_sprite.play(anim_name)
