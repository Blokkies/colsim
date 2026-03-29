class_name ColonistStateMachine
extends Node

var current_state: Node = null
var states: Dictionary = {}
var colonist = null

func _ready() -> void:
	colonist = get_parent()
	for child in get_children():
		states[child.name.to_lower()] = child
		child.colonist = colonist
		child.state_machine = self
	call_deferred("transition_to", "idle")

func transition_to(state_name: String) -> void:
	if not states.has(state_name):
		push_warning("State not found: " + state_name)
		return
	if current_state:
		current_state.exit()
	current_state = states[state_name]
	current_state.enter()

func _physics_process(delta: float) -> void:
	if current_state and current_state.has_method("update"):
		current_state.update(delta)
