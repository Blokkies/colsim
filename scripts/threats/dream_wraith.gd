extends Area2D

var target = null  # colonist node
var speed := 40.0
var lifetime := 30.0
var _damage_cooldown := 0.0
const DAMAGE_AMOUNT := 20.0
const DAMAGE_INTERVAL := 3.0

var _anim_sprite: AnimatedSprite2D = null

func _ready() -> void:
	# Visual: alien flying enemy sprite
	_anim_sprite = AnimatedSprite2D.new()
	var frames = SpriteFrames.new()
	frames.add_animation(&"fly")
	frames.set_animation_loop(&"fly", true)
	frames.set_animation_speed(&"fly", 8.0)

	var sprite_dir = "res://assets/imports/scifi/Sideview Sci-Fi - Patreon Collection/Sprites/alien-flying-enemy/sprites/"
	for i in range(1, 9):
		var tex = load(sprite_dir + "alien-enemy-flying" + str(i) + ".png")
		if tex:
			frames.add_frame(&"fly", tex)

	_anim_sprite.sprite_frames = frames
	_anim_sprite.animation = &"fly"
	_anim_sprite.play(&"fly")
	_anim_sprite.scale = Vector2(0.5, 0.5)
	_anim_sprite.modulate = Color(0.6, 0.3, 0.8, 0.7)
	add_child(_anim_sprite)

	# Collision shape
	var shape = CollisionShape2D.new()
	var rect = RectangleShape2D.new()
	rect.size = Vector2(20, 28)
	shape.shape = rect
	add_child(shape)

	# Monitor colonists (layer 2)
	collision_layer = 0
	collision_mask = 2
	monitoring = true

	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0:
		queue_free()
		return

	_damage_cooldown -= delta

	# Drift toward target
	if target and is_instance_valid(target):
		var dir = (target.global_position - global_position).normalized()
		position += dir * speed * delta
		if _anim_sprite:
			_anim_sprite.flip_h = dir.x < 0
	else:
		# Find new target
		_find_target()
		# Drift randomly if no target
		position.x += speed * 0.5 * delta

	# Visual oscillation
	modulate.a = 0.3 + sin(Time.get_ticks_msec() / 500.0) * 0.2

func _find_target() -> void:
	var colonists = get_tree().get_nodes_in_group("colonists")
	if colonists.size() == 0:
		return
	var nearest = null
	var nearest_dist = 999999.0
	for c in colonists:
		var d = global_position.distance_to(c.global_position)
		if d < nearest_dist:
			nearest_dist = d
			nearest = c
	target = nearest

func _on_body_entered(body) -> void:
	if body.is_in_group("colonists") and _damage_cooldown <= 0:
		body.get_node("Needs").mood -= DAMAGE_AMOUNT
		_damage_cooldown = DAMAGE_INTERVAL
		EventBus.log_event(body.colonist_name + " touched by a wraith!", 1)
		AudioManager.play_sfx("alert")
