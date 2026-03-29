extends Node
class_name DigParticles

static func create_burst(parent_node, world_pos, tile_type) -> void:
	var particles = GPUParticles2D.new()
	particles.amount = 15
	particles.lifetime = 0.6
	particles.one_shot = true
	particles.explosiveness = 0.9
	particles.randomness = 0.5
	particles.emitting = false

	var mat = ParticleProcessMaterial.new()
	mat.direction = Vector3(0.0, -1.0, 0.0)
	mat.spread = 180.0
	mat.initial_velocity_min = 60.0
	mat.initial_velocity_max = 120.0
	mat.gravity = Vector3(0.0, 300.0, 0.0)
	mat.scale_min = 3.0
	mat.scale_max = 6.0

	if tile_type == "rock":
		mat.color = Color(0.55, 0.55, 0.55, 0.9)
	else:
		mat.color = Color(0.55, 0.35, 0.2, 0.9)

	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.emission_sphere_radius = 8.0

	particles.process_material = mat
	particles.global_position = world_pos

	parent_node.add_child(particles)
	particles.emitting = true

	var timer = Timer.new()
	timer.wait_time = particles.lifetime + 0.1
	timer.one_shot = true
	timer.autostart = true
	timer.timeout.connect(particles.queue_free)
	particles.add_child(timer)

static func create_hit(parent_node, world_pos) -> void:
	var particles = GPUParticles2D.new()
	particles.amount = 5
	particles.lifetime = 0.4
	particles.one_shot = true
	particles.explosiveness = 0.8
	particles.randomness = 0.5
	particles.emitting = false

	var mat = ParticleProcessMaterial.new()
	mat.direction = Vector3(0.0, -1.0, 0.0)
	mat.spread = 120.0
	mat.initial_velocity_min = 30.0
	mat.initial_velocity_max = 60.0
	mat.gravity = Vector3(0.0, 250.0, 0.0)
	mat.scale_min = 2.0
	mat.scale_max = 4.0
	mat.color = Color(0.6, 0.45, 0.3, 0.7)

	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.emission_sphere_radius = 4.0

	particles.process_material = mat
	particles.global_position = world_pos

	parent_node.add_child(particles)
	particles.emitting = true

	var timer = Timer.new()
	timer.wait_time = particles.lifetime + 0.1
	timer.one_shot = true
	timer.autostart = true
	timer.timeout.connect(particles.queue_free)
	particles.add_child(timer)
