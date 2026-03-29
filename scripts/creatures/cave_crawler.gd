extends Area2D

var _target_pos: Vector2
var _speed := 20.0
var _wander_timer := 0.0
var _damage_cooldown := 0.0
var world = null

const DAMAGE := 10.0
const DAMAGE_INTERVAL := 4.0
const WANDER_INTERVAL := 3.0
const DETECTION_RANGE := 120.0

func _ready():
	add_to_group("creatures_hostile")
	collision_layer = 0
	collision_mask = 2  # Detect colonists
	monitoring = true

	# Visual: dark red-brown bug shape
	var body = ColorRect.new()
	body.size = Vector2(16, 10)
	body.position = Vector2(-8, -5)
	body.color = Color(0.4, 0.15, 0.1, 0.9)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(body)

	# Collision shape
	var shape = CollisionShape2D.new()
	var rect = RectangleShape2D.new()
	rect.size = Vector2(14, 8)
	shape.shape = rect
	add_child(shape)

	_pick_wander_target()

func _process(delta):
	_damage_cooldown -= delta
	_wander_timer += delta

	# Check for nearby colonists to chase
	var nearest_colonist = null
	var nearest_dist = DETECTION_RANGE
	for c in get_tree().get_nodes_in_group("colonists"):
		var d = position.distance_to(c.global_position)
		if d < nearest_dist:
			nearest_dist = d
			nearest_colonist = c

	if nearest_colonist:
		# Chase
		var dir = (nearest_colonist.global_position - position).normalized()
		position += dir * _speed * 1.5 * delta
		# Damage on close contact
		if nearest_dist < 20.0 and _damage_cooldown <= 0:
			nearest_colonist.get_node("Needs").mood -= DAMAGE
			_damage_cooldown = DAMAGE_INTERVAL
			EventBus.log_event(nearest_colonist.colonist_name + " was bitten by a crawler!", 1)
			AudioManager.play_sfx("alert")
	else:
		# Wander
		if _wander_timer > WANDER_INTERVAL:
			_wander_timer = 0.0
			_pick_wander_target()
		var dir = (_target_pos - position).normalized()
		position += dir * _speed * delta

func _pick_wander_target():
	_target_pos = position + Vector2(randf_range(-80, 80), randf_range(-30, 30))
