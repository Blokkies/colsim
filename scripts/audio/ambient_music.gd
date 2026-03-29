extends Node

var player: AudioStreamPlayer
var generator: AudioStreamGenerator
var playback = null  # AudioStreamGeneratorPlayback

var phase1: float = 0.0
var phase2: float = 0.0
var phase3: float = 0.0

const MIX_RATE := 22050.0
const BUFFER_SIZE := 1024

func _ready() -> void:
	generator = AudioStreamGenerator.new()
	generator.mix_rate = MIX_RATE
	generator.buffer_length = 0.5

	player = AudioStreamPlayer.new()
	player.stream = generator
	player.volume_db = -20.0
	player.bus = "Master"
	add_child(player)
	player.play()
	playback = player.get_stream_playback()

func _process(_delta: float) -> void:
	if playback == null:
		return

	var frames = playback.get_frames_available()
	if frames <= 0:
		return

	var mood = GameManager.colony_mood / 100.0
	var night = GameManager.get_night_factor()

	# Base frequency shifts with time of day
	var base_freq = 55.0 * (1.0 - night * 0.12)

	# Intervals shift with mood
	# High mood: consonant (perfect 5th = 1.5, octave = 2.0)
	# Low mood: dissonant (minor 2nd = 16/15, tritone = sqrt(2))
	var interval2 = lerp(16.0 / 15.0, 2.0, mood)
	var interval3 = lerp(1.414, 1.5, mood)

	# Volume: slightly louder at night
	var volume = lerp(0.08, 0.15, night)

	for i in range(frames):
		var sample = sin(phase1 * TAU) * volume * 0.5
		sample += _sawtooth(phase2) * volume * 0.25
		sample += sin(phase3 * TAU) * volume * 0.2

		# Soft clip
		sample = clampf(sample, -0.3, 0.3)

		playback.push_frame(Vector2(sample, sample))

		phase1 += base_freq / MIX_RATE
		phase2 += (base_freq * interval2) / MIX_RATE
		phase3 += (base_freq * interval3) / MIX_RATE

func _sawtooth(phase: float) -> float:
	return 2.0 * fmod(phase, 1.0) - 1.0
