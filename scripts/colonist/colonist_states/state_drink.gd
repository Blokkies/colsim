extends Node

var colonist = null
var state_machine = null
var drink_timer: float = 0.0
var drink_duration: float = 2.0

func enter() -> void:
	drink_timer = 0.0
	colonist.velocity = Vector2.ZERO
	colonist.play_anim("eat")  # Reuse eat animation

func exit() -> void:
	pass

func update(delta: float) -> void:
	drink_timer += delta
	if drink_timer >= drink_duration:
		if GameManager.consume_resource("clean_water"):
			colonist.needs.thirst = maxf(colonist.needs.thirst - 40.0, 0.0)
			EventBus.log_event(colonist.colonist_name + " drank some water")
		AudioManager.play_sfx("eat")
		if colonist.ai.current_task:
			TaskManager.complete_task(colonist.ai.current_task)
			colonist.ai.current_task = null
		state_machine.transition_to("idle")
		colonist.ai.try_find_work_immediate()
