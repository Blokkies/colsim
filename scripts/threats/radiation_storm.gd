extends Node

var time_system = null
var radiation_system = null
var _day_timer := 0.0
var _storm_timer := 0.0
var storm_active := false
var _last_storm_day := 0
var _next_storm_day := 3

const STORM_DURATION := 30.0
const STORM_RADIATION_BONUS := 0.5
const UNSHELTERED_MOOD_PENALTY := 8.0  # per second

func setup(p_time_system, p_radiation_system) -> void:
	time_system = p_time_system
	radiation_system = p_radiation_system
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	_next_storm_day = rng.randi_range(2, 4)

func _process(delta: float) -> void:
	if time_system == null:
		return

	if storm_active:
		_storm_timer += delta
		if _storm_timer >= STORM_DURATION:
			_end_storm()
		return

	# Check if we should start a storm
	if time_system.day_count >= _next_storm_day and time_system.day_count > _last_storm_day:
		_start_storm()

func _start_storm() -> void:
	storm_active = true
	_storm_timer = 0.0
	_last_storm_day = time_system.day_count
	if radiation_system:
		radiation_system.storm_bonus = STORM_RADIATION_BONUS
	EventBus.log_event("RADIATION STORM! Seek shelter!", 1)
	AudioManager.play_sfx("alert")

func _end_storm() -> void:
	storm_active = false
	if radiation_system:
		radiation_system.storm_bonus = 0.0
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	_next_storm_day = time_system.day_count + rng.randi_range(2, 4)
	EventBus.log_event("The radiation storm has passed.")

func is_active() -> bool:
	return storm_active
