extends HBoxContainer

@onready var pause_btn: Button = $PauseBtn
@onready var play_btn: Button = $PlayBtn
@onready var fast_btn: Button = $FastBtn

func _ready() -> void:
	pause_btn.pressed.connect(_on_pause)
	play_btn.pressed.connect(_on_play)
	fast_btn.pressed.connect(_on_fast)

func _on_pause() -> void:
	Engine.time_scale = 0.001  # Near-zero instead of 0 to avoid issues
	GameManager.paused = true

func _on_play() -> void:
	Engine.time_scale = 1.0
	GameManager.paused = false

func _on_fast() -> void:
	Engine.time_scale = 3.0
	GameManager.paused = false
