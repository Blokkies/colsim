extends Node2D

# Golden light motes that rise from surfaces when mood is high
# Represents hope/euphoria in the dreamstate

var particles_node = null
var camera = null
var _update_timer: float = 0.0

const MOOD_THRESHOLD := 65.0
const UPDATE_INTERVAL := 1.0

func setup(p_camera) -> void:
	camera = p_camera
	_create_particles()

func _create_particles() -> void:
	particles_node = GPUParticles2D.new()
	particles_node.name = "MoodMotes"
	particles_node.amount = 20
	particles_node.lifetime = 4.0
	particles_node.emitting = false
	particles_node.z_index = 3

	var mat = ParticleProcessMaterial.new()
	mat.direction = Vector3(0, -1, 0)
	mat.spread = 20.0
	mat.initial_velocity_min = 8.0
	mat.initial_velocity_max = 20.0
	mat.gravity = Vector3(0, -5.0, 0)  # Float upward
	mat.scale_min = 0.5
	mat.scale_max = 1.5
	mat.color = Color(1.0, 0.9, 0.5, 0.4)

	var color_ramp = Gradient.new()
	color_ramp.add_point(0.0, Color(1.0, 0.85, 0.4, 0.0))
	color_ramp.add_point(0.2, Color(1.0, 0.9, 0.5, 0.5))
	color_ramp.add_point(0.8, Color(1.0, 0.95, 0.7, 0.3))
	color_ramp.add_point(1.0, Color(1.0, 1.0, 0.8, 0.0))
	var color_texture = GradientTexture1D.new()
	color_texture.gradient = color_ramp
	mat.color_ramp = color_texture

	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mat.emission_box_extents = Vector3(400, 5, 1)

	particles_node.process_material = mat
	add_child(particles_node)

func _process(delta: float) -> void:
	if camera == null or particles_node == null:
		return

	var mood = GameManager.colony_mood
	var should_emit = mood > MOOD_THRESHOLD

	if should_emit != particles_node.emitting:
		particles_node.emitting = should_emit

	if should_emit:
		# Position particles at the camera's view, near the ground
		particles_node.global_position = camera.global_position + Vector2(0, 200)
		# Intensity scales with mood
		var intensity = (mood - MOOD_THRESHOLD) / (100.0 - MOOD_THRESHOLD)
		particles_node.amount = int(10 + intensity * 30)
