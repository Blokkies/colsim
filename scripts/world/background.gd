extends CanvasLayer

# Simple solid background behind the world
# Uses a ColorRect that fills the viewport with a dark gradient

var color_rect = null

func _ready() -> void:
	layer = -10
	follow_viewport_enabled = false

	color_rect = ColorRect.new()
	color_rect.anchors_preset = Control.PRESET_FULL_RECT
	color_rect.color = Color(0.08, 0.07, 0.1)
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(color_rect)
