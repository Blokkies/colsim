class_name Task
extends RefCounted

var type: int  # Enums.TaskType
var target_cell: Vector2i
var status: int = 0  # Enums.TaskStatus.PENDING
var assigned_to = null
var priority: int = 0
var build_type: int = 4  # Default Enums.TileType.BUILT_WALL
var queued_build_type: int = -1  # If >= 0, create a BUILD task after DIG completes

func _init(p_type: int, p_cell: Vector2i, p_priority: int = 0) -> void:
	type = p_type
	target_cell = p_cell
	priority = p_priority
