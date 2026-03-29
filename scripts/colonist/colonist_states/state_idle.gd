extends Node

var colonist = null
var state_machine = null

func enter() -> void:
	colonist.velocity.x = 0.0
	colonist.play_anim("idle")

func exit() -> void:
	pass

func update(_delta: float) -> void:
	if not colonist.is_on_floor() and not colonist._is_on_ladder():
		state_machine.transition_to("fall")
