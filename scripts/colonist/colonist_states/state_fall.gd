extends Node

var colonist = null
var state_machine = null

func enter() -> void:
	colonist.velocity.x = 0.0
	colonist.play_anim("fall")

func exit() -> void:
	pass

func update(_delta: float) -> void:
	if colonist.is_on_floor() or colonist._is_on_ladder():
		state_machine.transition_to("idle")
