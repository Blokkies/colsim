extends Node

var colonist = null
var state_machine = null
var target_cell: Vector2i
var dig_timer: float = 0.0
var dig_duration: float = 1.0
var _hit_timer: float = 0.0
var _beam: Line2D = null

func enter() -> void:
	dig_timer = 0.0
	_hit_timer = 0.0
	dig_duration = colonist.world.get_dig_time(target_cell)
	colonist.velocity = Vector2.ZERO
	colonist.play_anim("dig")
	# Face toward the dig target
	var target_world = colonist.world.cell_to_world(target_cell)
	colonist.anim_sprite.flip_h = target_world.x < colonist.global_position.x
	# Create mining beam visual
	_beam = Line2D.new()
	_beam.width = 2.0
	_beam.default_color = Color(1.0, 0.7, 0.2, 0.8)
	var target_pos = colonist.world.cell_to_world(target_cell) - colonist.global_position
	# Beam starts from hands — offset horizontally based on facing direction
	var hand_x = 12.0 if target_world.x > colonist.global_position.x else -12.0
	_beam.add_point(Vector2(hand_x, -48))  # From colonist's hands (upper body)
	_beam.add_point(target_pos)
	colonist.add_child(_beam)

func exit() -> void:
	if _beam:
		_beam.queue_free()
		_beam = null

func update(delta: float) -> void:
	# Pulse beam
	if _beam:
		_beam.modulate.a = 0.5 + sin(Time.get_ticks_msec() / 100.0) * 0.3
		var target_pos = colonist.world.cell_to_world(target_cell) - colonist.global_position
		_beam.set_point_position(1, target_pos)
		# Keep hand position correct based on facing
		var hand_x = 12.0 if not colonist.anim_sprite.flip_h else -12.0
		_beam.set_point_position(0, Vector2(hand_x, -48))
	dig_timer += delta
	_hit_timer += delta
	if _hit_timer >= 0.3:
		_hit_timer -= 0.3
		var hit_pos = colonist.world.cell_to_world(target_cell)
		DigParticles.create_hit(colonist.get_tree().current_scene, hit_pos)
		AudioManager.play_sfx("dig_hit")
	if dig_timer >= dig_duration:
		var burst_pos = colonist.world.cell_to_world(target_cell)
		var tile_type_int = colonist.world.get_tile_type(target_cell)
		var tile_type = colonist.world.get_tile_type_name(target_cell)
		DigParticles.create_burst(colonist.get_tree().current_scene, burst_pos, tile_type)
		colonist.world.dig_tile(target_cell)
		_spawn_drops(tile_type_int, burst_pos)
		AudioManager.play_sfx("dig_complete")
		EventBus.log_event(colonist.colonist_name + " finished digging")
		# Check for queued build after dig
		var queued_build = -1
		if colonist.ai.current_task:
			queued_build = colonist.ai.current_task.queued_build_type
			TaskManager.complete_task(colonist.ai.current_task)
			colonist.ai.current_task = null
		if queued_build >= 0:
			var build_task = Task.new(Enums.TaskType.BUILD, target_cell, 0)
			build_task.build_type = queued_build
			TaskManager.add_task(build_task)
			var build_atlas = TileDefs.DESIGNATION_ATLAS_COORDS[Enums.ToolMode.BUILD_WALL] as Vector2i
			colonist.world.designation_layer.set_cell(target_cell, 0, build_atlas)
		state_machine.transition_to("idle")
		# Immediately look for next task after transitioning to idle
		colonist.ai.try_find_work_immediate()

func _spawn_drops(tile_type: int, world_pos: Vector2) -> void:
	if not ResourceTypes.DIG_DROPS.has(tile_type):
		return
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	var container = colonist.world.get_node_or_null("ResourceItems")
	if container == null:
		return
	for drop in ResourceTypes.DIG_DROPS[tile_type]:
		if rng.randf() <= drop["chance"]:
			var item = ResourceItem.new()
			item.resource_type = drop["type"]
			item.amount = drop["amount"]
			item.position = world_pos + Vector2(rng.randf_range(-8, 8), 0)
			container.add_child(item)
			var resource_name = ResourceTypes.NAMES.get(drop["type"], "item")
			EventBus.log_event(str(drop["amount"]) + " " + resource_name + " dropped")
