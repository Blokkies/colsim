extends GPUParticles2D

func _ready() -> void:
	amount = 60
	lifetime = 8.0
	explosiveness = 0.0
	randomness = 1.0
	fixed_fps = 0

	var mat = ParticleProcessMaterial.new()
	mat.direction = Vector3(0.3, 1.0, 0.0)
	mat.spread = 30.0
	mat.initial_velocity_min = 5.0
	mat.initial_velocity_max = 12.0
	mat.gravity = Vector3(0.0, 0.0, 0.0)
	mat.scale_min = 1.0
	mat.scale_max = 2.5
	mat.color = Color(0.7, 0.65, 0.6, 0.3)

	var viewport_size = get_viewport_rect().size
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mat.emission_box_extents = Vector3(viewport_size.x / 2.0, viewport_size.y / 2.0, 0.0)

	process_material = mat
	emitting = true

func _process(_delta: float) -> void:
	var mat = process_material as ParticleProcessMaterial
	if mat == null:
		return
	var viewport_size = get_viewport_rect().size
	mat.emission_box_extents = Vector3(viewport_size.x / 2.0, viewport_size.y / 2.0, 0.0)
