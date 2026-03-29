extends Node

var colonist = null
var state_machine = null
var eat_timer: float = 0.0
var eat_duration: float = 2.0

func enter() -> void:
	eat_timer = 0.0
	colonist.velocity = Vector2.ZERO
	colonist.play_anim("eat")

func exit() -> void:
	pass

func update(delta: float) -> void:
	eat_timer += delta
	if eat_timer >= eat_duration:
		if GameManager.consume_food():
			colonist.needs.hunger = maxf(colonist.needs.hunger - 40.0, 0.0)
			EventBus.log_event(colonist.colonist_name + " ate some food")
		AudioManager.play_sfx("eat")
		if colonist.ai.current_task:
			TaskManager.complete_task(colonist.ai.current_task)
			colonist.ai.current_task = null
		state_machine.transition_to("idle")
