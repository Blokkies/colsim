extends Node2D

# Shadow entities that drift across the screen when mood is low
# Creates an unsettling post-apocalyptic dreamstate atmosphere

var entities: Array = []
var spawn_timer: float = 0.0
var camera = null

const MAX_ENTITIES := 4
const SPAWN_INTERVAL := 6.0
const DRIFT_SPEED := 30.0
const MOOD_THRESHOLD := 35.0

func setup(p_camera) -> void:
	camera = p_camera

func _process(delta: float) -> void:
	if camera == null:
		return

	var mood = GameManager.colony_mood
	var night = GameManager.get_night_factor()

	# Only spawn at low mood
	if mood > MOOD_THRESHOLD and entities.size() == 0:
		return

	# Spawn rate increases with lower mood and at night
	var effective_threshold = MOOD_THRESHOLD + night * 15.0
	if mood > effective_threshold:
		return

	spawn_timer += delta
	var spawn_rate = SPAWN_INTERVAL * (mood / effective_threshold)
	spawn_rate = maxf(spawn_rate, 2.0)

	if spawn_timer > spawn_rate and entities.size() < MAX_ENTITIES:
		spawn_timer = 0.0
		_spawn_shadow()

	# Update existing entities
	var to_remove = []
	for entity in entities:
		if not is_instance_valid(entity):
			to_remove.append(entity)
			continue
		entity.position.x += entity.get_meta("drift_x") * delta
		entity.position.y += sin(Time.get_ticks_msec() / 1000.0 * entity.get_meta("wave_freq")) * 0.5
		entity.modulate.a = entity.get_meta("base_alpha") * (1.0 - mood / effective_threshold)

		# Remove if off screen
		var screen_pos = entity.position - camera.position
		if abs(screen_pos.x) > 900 or abs(screen_pos.y) > 500:
			entity.queue_free()
			to_remove.append(entity)

	for e in to_remove:
		entities.erase(e)

func _spawn_shadow() -> void:
	var shadow = ColorRect.new()
	shadow.size = Vector2(randf_range(80, 240), randf_range(40, 120))
	shadow.color = Color(0.05, 0.03, 0.08, 0.0)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Spawn off-screen left or right
	var from_left = randf() < 0.5
	var cam_pos = camera.position
	var screen_x = cam_pos.x + ((-800) if from_left else 800)
	var screen_y = cam_pos.y + randf_range(-300, 200)
	shadow.position = Vector2(screen_x, screen_y)

	var drift_dir = 1.0 if from_left else -1.0
	shadow.set_meta("drift_x", drift_dir * randf_range(DRIFT_SPEED * 0.5, DRIFT_SPEED * 1.5))
	shadow.set_meta("wave_freq", randf_range(0.5, 2.0))
	shadow.set_meta("base_alpha", randf_range(0.15, 0.35))

	add_child(shadow)
	entities.append(shadow)
