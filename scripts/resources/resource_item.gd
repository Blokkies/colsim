class_name ResourceItem
extends Node2D

var resource_type: int = 0
var amount: int = 1
var being_hauled: bool = false

var _falling: bool = true
var _fall_speed: float = 0.0
var _world = null
var _bob_tween = null

const GRAVITY := 600.0
const MAX_FALL := 400.0

func _ready() -> void:
	add_to_group("resource_items")
	var rect = ColorRect.new()
	rect.size = Vector2(12, 12)
	rect.position = Vector2(-6, -6)
	rect.color = ResourceTypes.COLORS.get(resource_type, Color.WHITE)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)

func _process(delta: float) -> void:
	if being_hauled or not _falling:
		return

	# Find world if we don't have it
	if _world == null:
		var node = get_tree().current_scene.get_node_or_null("World")
		if node and node.has_method("is_solid"):
			_world = node
		else:
			return

	_fall_speed += GRAVITY * delta
	_fall_speed = minf(_fall_speed, MAX_FALL)
	position.y += _fall_speed * delta

	# Check if hit solid ground
	var cell = _world.world_to_cell(global_position)
	var below = cell + Vector2i(0, 1)

	if _world.is_in_bounds(below) and _world.is_solid(below):
		# Snap to top of the solid tile below
		var floor_world = _world.cell_to_world(cell)
		# Bottom of current cell = top of solid tile
		position.y = floor_world.y + 24.0  # Sit near bottom of the air tile
		_land()
	elif cell.y >= WorldGenerator.WORLD_HEIGHT - 1:
		_land()

func _land() -> void:
	_falling = false
	_fall_speed = 0.0
	var base_y = position.y
	_bob_tween = create_tween().set_loops()
	_bob_tween.tween_property(self, "position:y", base_y - 3, 0.8).set_trans(Tween.TRANS_SINE)
	_bob_tween.tween_property(self, "position:y", base_y, 0.8).set_trans(Tween.TRANS_SINE)
