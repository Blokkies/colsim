extends Node

var time_system = null
var camera = null
var world = null
var active_wraiths: Array = []
const MAX_WRAITHS := 4
const MOOD_THRESHOLD := 40.0
var _spawn_timer := 0.0
const SPAWN_INTERVAL := 8.0

func setup(p_time_system, p_camera, p_world) -> void:
	time_system = p_time_system
	camera = p_camera
	world = p_world

func _process(delta: float) -> void:
	if time_system == null or camera == null:
		return

	# Clean dead wraiths
	active_wraiths = active_wraiths.filter(func(w): return is_instance_valid(w))

	# Despawn at dawn
	if not time_system.is_night():
		for w in active_wraiths:
			if is_instance_valid(w):
				w.queue_free()
		active_wraiths.clear()
		_spawn_timer = 0.0
		return

	# Only spawn at night with low mood
	if GameManager.colony_mood > MOOD_THRESHOLD:
		return
	if active_wraiths.size() >= MAX_WRAITHS:
		return

	_spawn_timer += delta
	# Spawn faster at lower mood
	var effective_interval = SPAWN_INTERVAL * (GameManager.colony_mood / MOOD_THRESHOLD)
	effective_interval = maxf(effective_interval, 3.0)

	if _spawn_timer >= effective_interval:
		_spawn_timer = 0.0
		_spawn_wraith()

func _spawn_wraith() -> void:
	var wraith_script = preload("res://scripts/threats/dream_wraith.gd")
	var wraith = Area2D.new()
	wraith.script = wraith_script

	# Spawn from screen edge
	var side = 1 if randf() < 0.5 else -1
	var spawn_pos = camera.global_position + Vector2(side * 700, randf_range(-200, 200))
	wraith.position = spawn_pos

	world.add_child(wraith)
	active_wraiths.append(wraith)
	EventBus.log_event("A dream wraith emerges from the darkness...", 1)
