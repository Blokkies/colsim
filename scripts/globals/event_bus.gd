extends Node

signal event_logged(text: String, priority: int)

func log_event(text: String, priority: int = 0) -> void:
	event_logged.emit(text, priority)
