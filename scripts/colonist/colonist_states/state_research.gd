extends Node

var colonist = null
var state_machine = null
var research_timer: float = 0.0
var max_research_time: float = 10.0
var _point_timer: float = 0.0

func enter() -> void:
	research_timer = 0.0
	_point_timer = 0.0
	colonist.velocity = Vector2.ZERO
	colonist.play_anim("dig")  # Reuse dig animation for now

func exit() -> void:
	pass

func update(delta: float) -> void:
	research_timer += delta
	_point_timer += delta

	# Add research points every second
	if _point_timer >= 1.0:
		_point_timer -= 1.0
		ResearchManager.add_points(1.0)

	# Research in bursts, then go look for other work
	if research_timer >= max_research_time:
		if colonist.ai.current_task:
			TaskManager.complete_task(colonist.ai.current_task)
			colonist.ai.current_task = null
		state_machine.transition_to("idle")
		colonist.ai.try_find_work_immediate()
