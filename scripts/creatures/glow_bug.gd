extends Node2D

var _drift_target: Vector2
var _speed := 15.0
var _lifetime := 0.0
var _mood_check_acc := 0.0
var world = null

func _ready():
	add_to_group("creatures_friendly")
	# Visual: small glowing dot
	var dot = ColorRect.new()
	dot.size = Vector2(4, 4)
	dot.position = Vector2(-2, -2)
	dot.color = Color(0.4, 0.9, 0.5, 0.7)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dot)
	_pick_new_target()

func _process(delta):
	_lifetime += delta
	_mood_check_acc += delta
	# Drift toward target
	var dir = (_drift_target - position).normalized()
	position += dir * _speed * delta
	if position.distance_to(_drift_target) < 10:
		_pick_new_target()
	# Glow pulse
	modulate.a = 0.5 + sin(_lifetime * 3.0) * 0.3
	# Mood boost to nearby colonists every ~3 seconds
	if _mood_check_acc >= 3.0:
		_mood_check_acc = 0.0
		for c in get_tree().get_nodes_in_group("colonists"):
			if position.distance_to(c.global_position) < 100:
				c.get_node("Needs").mood = minf(c.get_node("Needs").mood + 0.1, 100.0)

func _pick_new_target():
	_drift_target = position + Vector2(randf_range(-60, 60), randf_range(-40, 40))
