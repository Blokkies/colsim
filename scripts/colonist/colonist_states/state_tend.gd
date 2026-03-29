extends Node

var colonist = null
var state_machine = null
var target_cell: Vector2i
var tend_timer: float = 0.0
var tend_duration: float = 2.0

func enter() -> void:
	tend_timer = 0.0
	colonist.velocity = Vector2.ZERO
	colonist.play_anim("dig")  # Reuse dig animation

func exit() -> void:
	pass

func update(delta: float) -> void:
	tend_timer += delta
	if tend_timer >= tend_duration:
		_harvest()
		if colonist.ai.current_task:
			TaskManager.complete_task(colonist.ai.current_task)
			colonist.ai.current_task = null
		state_machine.transition_to("idle")
		colonist.ai.try_find_work_immediate()

func _harvest() -> void:
	var tile_type = colonist.world.get_tile_type(target_cell)
	var farm_sys = colonist.world.get_node_or_null("FarmSystem")
	if farm_sys:
		farm_sys.reset_timer(target_cell)

	if tile_type == Enums.TileType.MUSHROOM_FARM:
		GameManager.add_resource("rations", 1)
		EventBus.log_event(colonist.colonist_name + " harvested mushrooms")
		AudioManager.play_sfx("eat")
	elif tile_type == Enums.TileType.SCAVENGER_POST:
		GameManager.add_resource("rations", 1)
		# Random bonus resource
		var rng = RandomNumberGenerator.new()
		rng.randomize()
		var roll = rng.randf()
		if roll < 0.3:
			GameManager.add_resource("scrap_metal", 1)
		elif roll < 0.5:
			GameManager.add_resource("salvaged_wood", 1)
		EventBus.log_event(colonist.colonist_name + " scavenged supplies")
		AudioManager.play_sfx("dig_complete")
