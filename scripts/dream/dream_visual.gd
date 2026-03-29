class_name DreamVisual
extends ColorRect

func _process(_delta: float) -> void:
	if material is ShaderMaterial:
		var mat = material as ShaderMaterial
		mat.set_shader_parameter("mood", GameManager.colony_mood)
		mat.set_shader_parameter("time_val", Time.get_ticks_msec() / 1000.0)
		mat.set_shader_parameter("night_factor", GameManager.get_night_factor())
