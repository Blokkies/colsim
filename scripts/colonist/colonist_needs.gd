class_name ColonistNeeds
extends Node

var hunger: float = 0.0
var energy: float = 100.0
var comfort: float = 0.0
var mood: float = 50.0
var thirst: float = 0.0

const HUNGER_RATE := 1.5
const ENERGY_DRAIN_RATE := 0.4  # Slow drain — ~4 min to exhaust
const THIRST_RATE := 0.8  # Slower than hunger
const COMFORT_UPDATE_INTERVAL := 3.0
const COMFORT_RADIUS := 3
const MOOD_SPEED := 3.0

var _comfort_timer: float = 0.0

func _process(delta: float) -> void:
	hunger = clampf(hunger + HUNGER_RATE * delta, 0.0, 100.0)
	energy = clampf(energy - ENERGY_DRAIN_RATE * delta, 0.0, 100.0)
	thirst = clampf(thirst + THIRST_RATE * delta, 0.0, 100.0)

	# Radiation penalty
	var colonist = get_parent()
	if colonist.world:
		var rad = colonist.world.get_radiation_at(colonist.get_cell())
		if rad > 0.0:
			mood -= rad * 10.0 * delta

	# Radiation storm penalty for unsheltered colonists
	var storm_node = colonist.world.get_node_or_null("RadiationStorm")
	if storm_node and storm_node.is_active() and comfort < 30.0:
		mood -= 8.0 * delta  # Unsheltered penalty during storm

	_comfort_timer += delta
	if _comfort_timer >= COMFORT_UPDATE_INTERVAL:
		_comfort_timer = 0.0
		_update_comfort()

	# Mood: weighted from needs
	var hunger_penalty = remap(hunger, 0.0, 100.0, 0.0, -30.0)
	var energy_penalty = remap(energy, 0.0, 100.0, -15.0, 0.0)
	var comfort_bonus = remap(comfort, 0.0, 100.0, -3.0, 12.0)
	var thirst_penalty = remap(thirst, 0.0, 100.0, 0.0, -20.0)
	var target_mood = clampf(50.0 + hunger_penalty + energy_penalty + comfort_bonus + thirst_penalty, 0.0, 100.0)
	mood = move_toward(mood, target_mood, MOOD_SPEED * delta)
	mood = clampf(mood, 0.0, 100.0)

	GameManager.update_colony_mood()

func _update_comfort() -> void:
	var colonist = get_parent()
	if colonist == null or colonist.world == null:
		return
	var center = colonist.get_cell()
	var wall_count := 0
	var power_system = colonist.world.get_node_or_null("PowerSystem")
	for dx in range(-COMFORT_RADIUS, COMFORT_RADIUS + 1):
		for dy in range(-COMFORT_RADIUS, COMFORT_RADIUS + 1):
			var check_cell = center + Vector2i(dx, dy)
			if colonist.world.is_in_bounds(check_cell):
				var tt = colonist.world.get_tile_type(check_cell)
				if tt == Enums.TileType.BUILT_WALL or tt == Enums.TileType.DOOR:
					wall_count += 1
				if tt == Enums.TileType.ELECTRIC_LIGHT and power_system and power_system.is_powered(check_cell):
					wall_count += 2  # Powered light doubles comfort contribution
	comfort = clampf(wall_count * 5.0, 0.0, 100.0)
