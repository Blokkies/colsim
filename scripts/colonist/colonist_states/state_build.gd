extends Node

var colonist = null
var state_machine = null
var target_cell: Vector2i
var build_timer: float = 0.0
var build_duration: float = 1.5

func enter() -> void:
	build_timer = 0.0
	colonist.velocity = Vector2.ZERO
	colonist.play_anim("dig")
	var target_world = colonist.world.cell_to_world(target_cell)
	colonist.anim_sprite.flip_h = target_world.x < colonist.global_position.x

func exit() -> void:
	pass

func update(delta: float) -> void:
	build_timer += delta
	if build_timer >= build_duration:
		var bt = Enums.TileType.BUILT_WALL
		if colonist.ai.current_task:
			bt = colonist.ai.current_task.build_type
		# Consume resources before building
		var costs = ResourceTypes.BUILD_COSTS.get(bt, {})
		if costs.size() > 0 and not GameManager.spend_resources(costs):
			EventBus.log_event("Build cancelled - not enough resources", 1)
			if colonist.ai.current_task:
				TaskManager.cancel_task(colonist.ai.current_task)
				colonist.ai.current_task = null
			colonist.world.designation_layer.set_cell(target_cell, -1)
			state_machine.transition_to("idle")
			colonist.ai.try_find_work_immediate()
			return
		colonist.world.build_tile(target_cell, bt)
		AudioManager.play_sfx("build_complete")
		EventBus.log_event(colonist.colonist_name + " finished building")
		if colonist.ai.current_task:
			TaskManager.complete_task(colonist.ai.current_task)
			colonist.ai.current_task = null
		state_machine.transition_to("idle")
		# Immediately look for next task after transitioning to idle
		colonist.ai.try_find_work_immediate()
