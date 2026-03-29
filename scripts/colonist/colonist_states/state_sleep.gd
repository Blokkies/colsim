extends Node

var colonist = null
var state_machine = null
var sleep_timer: float = 0.0
var saved_name: String = ""

const ENERGY_RECOVERY_RATE := 15.0
const BED_RECOVERY_RATE := 30.0
const WAKE_ENERGY := 80.0
const MAX_SLEEP_TIME := 10.0
const BED_CHECK_RADIUS := 2

func enter() -> void:
	sleep_timer = 0.0
	colonist.velocity = Vector2.ZERO
	colonist.play_anim("idle")
	saved_name = colonist.name_label.text
	colonist.name_label.text = "Zzz"

func exit() -> void:
	colonist.name_label.text = saved_name

func _is_near_bed() -> bool:
	if colonist.world == null:
		return false
	var center = colonist.get_cell()
	for dx in range(-BED_CHECK_RADIUS, BED_CHECK_RADIUS + 1):
		for dy in range(-BED_CHECK_RADIUS, BED_CHECK_RADIUS + 1):
			var check_cell = center + Vector2i(dx, dy)
			if colonist.world.is_in_bounds(check_cell):
				if colonist.world.get_tile_type(check_cell) == Enums.TileType.BED:
					return true
	return false

func update(delta: float) -> void:
	sleep_timer += delta
	colonist.velocity.x = 0.0

	var recovery_rate = BED_RECOVERY_RATE if _is_near_bed() else ENERGY_RECOVERY_RATE
	colonist.needs.energy = minf(colonist.needs.energy + recovery_rate * delta, 100.0)

	if colonist.needs.energy >= WAKE_ENERGY or sleep_timer >= MAX_SLEEP_TIME:
		EventBus.log_event(colonist.colonist_name + " woke up (energy: %d)" % int(colonist.needs.energy))
		if colonist.ai.current_task:
			TaskManager.release_task(colonist.ai.current_task)
			colonist.ai.current_task = null
		state_machine.transition_to("idle")
