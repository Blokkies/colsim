class_name GameCamera
extends Camera2D

const PAN_SPEED := 500.0
const ZOOM_STEP := 0.1
const ZOOM_MIN := 0.3
const ZOOM_MAX := 3.0

var _is_dragging := false
var _drag_last_pos := Vector2.ZERO

# World bounds in pixels (set by main.gd)
var world_bounds := Rect2(0, 0, 9600, 4800)

func _ready() -> void:
	make_current()

func _process(delta: float) -> void:
	var input_dir := Vector2.ZERO
	if Input.is_action_pressed("camera_left"):
		input_dir.x -= 1
	if Input.is_action_pressed("camera_right"):
		input_dir.x += 1
	if Input.is_action_pressed("camera_up"):
		input_dir.y -= 1
	if Input.is_action_pressed("camera_down"):
		input_dir.y += 1
	if input_dir != Vector2.ZERO:
		position += input_dir * PAN_SPEED * delta / zoom.x

	_clamp_to_bounds()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_MIDDLE:
				_is_dragging = event.pressed
				_drag_last_pos = event.position
			MOUSE_BUTTON_WHEEL_UP:
				if event.pressed:
					var new_zoom := clampf(zoom.x + ZOOM_STEP, ZOOM_MIN, ZOOM_MAX)
					zoom = Vector2(new_zoom, new_zoom)
			MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed:
					var new_zoom := clampf(zoom.x - ZOOM_STEP, ZOOM_MIN, ZOOM_MAX)
					zoom = Vector2(new_zoom, new_zoom)
	elif event is InputEventMouseMotion and _is_dragging:
		position -= event.relative / zoom.x
		_clamp_to_bounds()

func _clamp_to_bounds() -> void:
	var vp_size = get_viewport_rect().size / zoom
	var half_vp = vp_size * 0.5

	var min_x = world_bounds.position.x + half_vp.x
	var max_x = world_bounds.position.x + world_bounds.size.x - half_vp.x
	var min_y = world_bounds.position.y + half_vp.y
	var max_y = world_bounds.position.y + world_bounds.size.y - half_vp.y

	# If world is smaller than viewport, center it
	if min_x > max_x:
		position.x = world_bounds.position.x + world_bounds.size.x * 0.5
	else:
		position.x = clampf(position.x, min_x, max_x)

	if min_y > max_y:
		position.y = world_bounds.position.y + world_bounds.size.y * 0.5
	else:
		position.y = clampf(position.y, min_y, max_y)
