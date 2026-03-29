extends VBoxContainer

const MAX_VISIBLE := 5
const MAX_STORED := 20
const FADE_DURATION := 8.0

var _messages: Array = []  # Array of { label: Label, age: float, priority: int }

func _ready() -> void:
	EventBus.event_logged.connect(_on_event_logged)

func _on_event_logged(text: String, priority: int) -> void:
	var label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.8, 1.0))

	var entry = { "label": label, "age": 0.0, "priority": priority }
	_messages.push_front(entry)
	add_child(label)
	move_child(label, 0)

	if priority > 0:
		label.modulate.a = 1.0
	else:
		label.modulate.a = 0.85

	# Enforce max stored
	while _messages.size() > MAX_STORED:
		var old = _messages.pop_back()
		if is_instance_valid(old.label):
			old.label.queue_free()

	_update_visibility()

func _process(delta: float) -> void:
	var to_remove: Array = []

	for entry in _messages:
		entry.age += delta
		if not is_instance_valid(entry.label):
			to_remove.append(entry)
			continue

		var alpha: float
		if entry.priority > 0 and entry.age < 0.3:
			alpha = 1.0
		else:
			var fade_start = 0.3 if entry.priority > 0 else 0.0
			var effective_age = entry.age - fade_start
			alpha = clampf(1.0 - effective_age / FADE_DURATION, 0.0, 1.0)

		entry.label.modulate.a = alpha

		if alpha <= 0.0:
			to_remove.append(entry)

	for entry in to_remove:
		_messages.erase(entry)
		if is_instance_valid(entry.label):
			entry.label.queue_free()

	_update_visibility()

func _update_visibility() -> void:
	for i in range(_messages.size()):
		if is_instance_valid(_messages[i].label):
			_messages[i].label.visible = i < MAX_VISIBLE
