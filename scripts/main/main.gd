extends Node2D

const COLONIST_NAMES := [
	"Ash", "Drift", "Ember", "Haze", "Lumen",
	"Moss", "Cinder", "Wisp", "Rust", "Echo",
	"Thorn", "Shade", "Flint", "Dust", "Wren"
]

var colonist_scene = preload("res://scenes/colonist/colonist.tscn")
var pathfinder = null
var time_system = null

@onready var world = $World
@onready var camera = $GameCamera
@onready var hud = $HUD

func _ready() -> void:
	# Time system
	time_system = TimeSystem.new()
	time_system.name = "TimeSystem"
	add_child(time_system)
	GameManager.time_system = time_system

	# Connect time events to log
	time_system.period_changed.connect(_on_period_changed)

	# Generate world
	world.generate()
	world.populate_background()

	# Farm system
	var farm_sys = FarmSystem.new()
	farm_sys.name = "FarmSystem"
	farm_sys.setup(world)
	world.add_child(farm_sys)

	# Radiation system
	var rad_sys = RadiationSystem.new()
	rad_sys.name = "RadiationSystem"
	rad_sys.setup(world)
	var rad_rng = RandomNumberGenerator.new()
	rad_rng.seed = 54321
	rad_sys.generate_radiation(rad_rng)
	world.radiation_system = rad_sys
	world.add_child(rad_sys)

	# Setup canvas modulate for day/night
	var canvas_mod = CanvasModulate.new()
	canvas_mod.name = "DayNightModulate"
	world.add_child(canvas_mod)

	# Setup background
	_setup_background()

	# Vault system (hidden underground vaults with rewards)
	var vault_sys = VaultSystem.new()
	vault_sys.name = "VaultSystem"
	vault_sys.setup(world)
	var vault_rng = RandomNumberGenerator.new()
	vault_rng.seed = 67890
	vault_sys.generate_vaults(world.terrain_layer, 0, vault_rng)
	world.add_child(vault_sys)

	# Power system
	var power_sys = PowerSystem.new()
	power_sys.name = "PowerSystem"
	power_sys.setup(world)
	world.add_child(power_sys)

	# Build pathfinding
	pathfinder = SideViewAStar.new()
	pathfinder.setup(world, WorldGenerator.WORLD_WIDTH, WorldGenerator.WORLD_HEIGHT)
	world.pathfinder = pathfinder

	world.tile_changed.connect(_on_tile_changed)

	# Creature spawner (glow bugs, cave crawlers)
	var creature_script = preload("res://scripts/creatures/creature_spawner.gd")
	var creature_spawner = Node.new()
	creature_spawner.name = "CreatureSpawner"
	creature_spawner.set_script(creature_script)
	creature_spawner.setup(world)
	world.add_child(creature_spawner)
	creature_spawner.spawn_creatures()

	# Spawn colonists
	var spawn_pos = world.get_spawn_world_pos()
	var available_names = COLONIST_NAMES.duplicate()
	available_names.shuffle()

	for i in range(3):
		var colonist = colonist_scene.instantiate()
		colonist.colonist_name = available_names[i]
		colonist.world = world
		colonist.position = spawn_pos + Vector2((i - 1) * 80.0, -32.0)
		$World/Colonists.add_child(colonist)
		colonist.ai.pathfinder = pathfinder

	camera.position = spawn_pos
	camera.world_bounds = Rect2(
		0, 0,
		WorldGenerator.WORLD_WIDTH * 64,
		WorldGenerator.WORLD_HEIGHT * 64
	)
	hud.world = world
	hud.time_system = time_system

	# Wraith spawner
	var spawner_script = preload("res://scripts/threats/wraith_spawner.gd")
	var wraith_spawner = Node.new()
	wraith_spawner.name = "WraithSpawner"
	wraith_spawner.script = spawner_script
	add_child(wraith_spawner)
	wraith_spawner.setup(time_system, camera, world)

	# Radiation storm
	var storm_script = preload("res://scripts/threats/radiation_storm.gd")
	var rad_storm = Node.new()
	rad_storm.name = "RadiationStorm"
	rad_storm.script = storm_script
	world.add_child(rad_storm)  # Add to world so colonist_needs can find it
	rad_storm.setup(time_system, world.radiation_system)

	# Recruitment system
	var recruit_script = preload("res://scripts/events/recruitment_system.gd")
	var recruit_sys = Node.new()
	recruit_sys.name = "RecruitmentSystem"
	recruit_sys.script = recruit_script
	add_child(recruit_sys)
	recruit_sys.setup(world, time_system, colonist_scene, pathfinder)

	# Recruitment popup (add to HUD)
	var popup_script = preload("res://scripts/ui/recruitment_popup.gd")
	var popup = PanelContainer.new()
	popup.name = "RecruitmentPopup"
	popup.script = popup_script
	popup.anchors_preset = Control.PRESET_CENTER_TOP
	popup.offset_top = 60
	popup.offset_left = -100
	popup.offset_right = 100
	popup.offset_bottom = 140
	hud.add_child(popup)
	popup.recruitment_system = recruit_sys
	recruit_sys.set_popup(popup)

	# Water system
	var water_sys = WaterSystem.new()
	water_sys.name = "WaterSystem"
	water_sys.setup(world)
	world.add_child(water_sys)

	# Ambient music
	var music_script = preload("res://scripts/audio/ambient_music.gd")
	var music = Node.new()
	music.name = "AmbientMusic"
	music.script = music_script
	add_child(music)

	# Dream effects
	_setup_dream_effects()


func _process(_delta: float) -> void:
	# Update day/night canvas modulate
	if time_system:
		var mod = $World/DayNightModulate as CanvasModulate
		if mod:
			var brightness = time_system.get_brightness()
			var temp = time_system.get_color_temperature()
			mod.color = Color(
				temp.r * brightness,
				temp.g * brightness,
				temp.b * brightness,
				1.0
			)

func _on_tile_changed(cell: Vector2i) -> void:
	pathfinder.update_tile(cell)
	GameManager.mark_crate_count_dirty()

func _setup_background() -> void:
	var bg_script = preload("res://scripts/world/background.gd")
	var bg = CanvasLayer.new()
	bg.name = "Background"
	bg.script = bg_script
	add_child(bg)

func _setup_dream_effects() -> void:
	var entities_script = preload("res://scripts/dream/dream_entities.gd")
	var flowers_script = preload("res://scripts/dream/mood_flowers.gd")

	var entities = Node2D.new()
	entities.name = "DreamEntities"
	entities.script = entities_script
	entities.z_index = 4
	world.add_child(entities)
	entities.setup(camera)

	var flowers = Node2D.new()
	flowers.name = "MoodFlowers"
	flowers.script = flowers_script
	flowers.z_index = 3
	world.add_child(flowers)
	flowers.setup(camera)

func _on_period_changed(period: String) -> void:
	match period:
		"night":
			EventBus.log_event("Darkness falls...", 1)
		"dawn":
			EventBus.log_event("Dawn breaks over the wastes")
		"day":
			EventBus.log_event("The sun rises")
		"dusk":
			EventBus.log_event("Dusk settles in")
