extends Node

var _sounds: Dictionary = {}

func _ready() -> void:
	_setup_buses()
	_generate_sounds()

func _setup_buses() -> void:
	# Add SFX bus
	if AudioServer.get_bus_index("SFX") == -1:
		var sfx_idx := AudioServer.bus_count
		AudioServer.add_bus(sfx_idx)
		AudioServer.set_bus_name(sfx_idx, "SFX")
		AudioServer.set_bus_send(sfx_idx, "Master")
	# Add UI bus
	if AudioServer.get_bus_index("UI") == -1:
		var ui_idx := AudioServer.bus_count
		AudioServer.add_bus(ui_idx)
		AudioServer.set_bus_name(ui_idx, "UI")
		AudioServer.set_bus_send(ui_idx, "Master")

func _generate_sounds() -> void:
	_sounds["dig_hit"] = _generate_tone(180.0, 0.08, 0.3)
	_sounds["dig_complete"] = _generate_tone(330.0, 0.15, 0.5)
	_sounds["build_complete"] = _generate_tone(440.0, 0.2, 0.5)
	_sounds["eat"] = _generate_tone(280.0, 0.12, 0.5)
	_sounds["ui_click"] = _generate_tone(600.0, 0.04, 0.5)
	_sounds["notification"] = _generate_tone(520.0, 0.12, 0.5)
	_sounds["alert"] = _generate_tone(450.0, 0.2, 0.5)
	_sounds["wraith_touch"] = _generate_tone(120.0, 0.3, 0.5)
	_sounds["storm_warning"] = _generate_tone(80.0, 0.5, 0.5)

func _generate_tone(frequency: float, duration: float, volume: float = 0.5) -> AudioStreamWAV:
	var sample_rate := 22050
	var samples := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)  # 16-bit = 2 bytes per sample
	for i in range(samples):
		var t := float(i) / sample_rate
		var envelope := 1.0 - (float(i) / samples)  # linear fade
		var value := sin(t * frequency * TAU) * volume * envelope
		var sample := int(clampf(value, -1.0, 1.0) * 32767.0)
		data[i * 2] = sample & 0xFF
		data[i * 2 + 1] = (sample >> 8) & 0xFF
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream

func play_sfx(sound_name: String) -> void:
	if not _sounds.has(sound_name):
		return
	var player := AudioStreamPlayer.new()
	player.stream = _sounds[sound_name]
	player.bus = "SFX"
	player.volume_db = -6.0
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)

func play_ui(sound_name: String) -> void:
	if not _sounds.has(sound_name):
		return
	var player := AudioStreamPlayer.new()
	player.stream = _sounds[sound_name]
	player.bus = "UI"
	player.volume_db = -10.0
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)
