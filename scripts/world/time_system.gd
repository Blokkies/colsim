class_name TimeSystem
extends Node

var current_hour: float = 8.0  # Start at 8 AM
var day_count: int = 1
var _last_period: String = ""

const MINUTES_PER_SECOND := 2.0  # 1 real second = 2 game minutes -> 12 min real = 1 day

signal hour_changed(hour: int)
signal period_changed(period: String)

func _process(delta: float) -> void:
	var advance = (MINUTES_PER_SECOND * delta) / 60.0
	current_hour += advance
	if current_hour >= 24.0:
		current_hour -= 24.0
		day_count += 1

	# Check period changes
	var period = get_period()
	if period != _last_period:
		_last_period = period
		period_changed.emit(period)

func get_period() -> String:
	if current_hour < 6.0:
		return "night"
	elif current_hour < 8.0:
		return "dawn"
	elif current_hour < 18.0:
		return "day"
	elif current_hour < 20.0:
		return "dusk"
	else:
		return "night"

func is_night() -> bool:
	return current_hour < 6.0 or current_hour >= 20.0

func get_brightness() -> float:
	# Sine curve: 0 at midnight, 1 at noon
	# Hours 6-18 are bright, 0-6 and 18-24 are dark
	var normalized = current_hour / 24.0  # 0.0 to 1.0
	var brightness = sin(normalized * PI)
	return clampf(brightness, 0.15, 1.0)  # Floor at 0.15 so night isn't pitch black

func get_time_blend() -> float:
	# 0.0 at midnight, 0.5 at noon, 1.0 at midnight
	return current_hour / 24.0

func get_night_factor() -> float:
	# 0.0 during day, 1.0 at deep night
	if current_hour >= 8.0 and current_hour <= 18.0:
		return 0.0
	elif current_hour < 6.0:
		return 1.0 - (current_hour / 6.0) * 0.5
	elif current_hour > 20.0:
		return (current_hour - 20.0) / 4.0
	elif current_hour < 8.0:
		return (8.0 - current_hour) / 2.0 * 0.5
	else:
		return (current_hour - 18.0) / 2.0 * 0.5

func get_time_string() -> String:
	var h = int(current_hour) % 24
	var m = int((current_hour - float(int(current_hour))) * 60.0)
	return "%02d:%02d" % [h, m]

func get_color_temperature() -> Color:
	var period = get_period()
	match period:
		"night":
			return Color(0.6, 0.6, 0.85)  # Cool blue
		"dawn":
			return Color(1.0, 0.85, 0.75)  # Warm orange
		"day":
			return Color(1.0, 1.0, 1.0)    # Neutral
		"dusk":
			return Color(1.0, 0.8, 0.7)    # Warm red-orange
		_:
			return Color(1.0, 1.0, 1.0)
