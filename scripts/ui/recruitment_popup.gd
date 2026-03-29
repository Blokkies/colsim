extends PanelContainer

var recruitment_system = null
var name_label = null
var accept_btn = null
var ignore_btn = null

func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP  # This one SHOULD block clicks
	# Create UI programmatically
	var vbox = VBoxContainer.new()
	vbox.name = "VBox"
	add_child(vbox)

	var title = Label.new()
	title.text = "Survivor Spotted!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1, 0.9, 0.6))
	vbox.add_child(title)

	name_label = Label.new()
	name_label.name = "NameLabel"
	name_label.text = ""
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(name_label)

	var buttons = HBoxContainer.new()
	buttons.name = "Buttons"
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(buttons)

	accept_btn = Button.new()
	accept_btn.text = "Accept"
	accept_btn.pressed.connect(_on_accept)
	buttons.add_child(accept_btn)

	ignore_btn = Button.new()
	ignore_btn.text = "Ignore"
	ignore_btn.pressed.connect(_on_ignore)
	buttons.add_child(ignore_btn)

func show_survivor(survivor_name: String) -> void:
	name_label.text = survivor_name
	visible = true

func _on_accept() -> void:
	if recruitment_system:
		recruitment_system.accept_survivor()
	AudioManager.play_ui("ui_click")

func _on_ignore() -> void:
	if recruitment_system:
		recruitment_system.dismiss_survivor()
	AudioManager.play_ui("ui_click")
