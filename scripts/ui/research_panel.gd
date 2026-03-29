extends PanelContainer

var _tech_buttons: Dictionary = {}

func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP

	var vbox = VBoxContainer.new()
	vbox.name = "Content"
	add_child(vbox)

	var title = Label.new()
	title.text = "RESEARCH"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.5, 0.7, 0.9))
	vbox.add_child(title)

	# Current research + progress
	var progress_label = Label.new()
	progress_label.name = "ProgressLabel"
	progress_label.text = "No active research"
	progress_label.add_theme_font_size_override("font_size", 11)
	vbox.add_child(progress_label)

	var progress_bar = ProgressBar.new()
	progress_bar.name = "ProgressBar"
	progress_bar.max_value = 1.0
	progress_bar.value = 0.0
	progress_bar.show_percentage = false
	progress_bar.custom_minimum_size.y = 12
	vbox.add_child(progress_bar)

	var sep = HSeparator.new()
	vbox.add_child(sep)

	# Tech list
	for tech_id in TechTree.TECHS:
		var tech = TechTree.TECHS[tech_id]
		var btn = Button.new()
		btn.name = tech_id
		btn.text = tech["name"] + " (" + str(tech["cost"]) + " pts)"
		btn.tooltip_text = tech["desc"]
		btn.pressed.connect(_on_tech_selected.bind(tech_id))
		btn.custom_minimum_size.x = 200
		vbox.add_child(btn)
		_tech_buttons[tech_id] = btn

	var close_btn = Button.new()
	close_btn.text = "Close"
	close_btn.pressed.connect(func(): visible = false)
	vbox.add_child(close_btn)

func _process(_delta: float) -> void:
	if not visible:
		return

	# Update progress
	var progress_label = $Content/ProgressLabel
	var progress_bar = $Content/ProgressBar
	if ResearchManager.current_tech != "":
		var tech = TechTree.TECHS[ResearchManager.current_tech]
		progress_label.text = "Researching: " + tech["name"]
		progress_bar.value = ResearchManager.get_progress()
	else:
		progress_label.text = "No active research"
		progress_bar.value = 0.0

	# Update button states
	var available = ResearchManager.get_available_techs()
	for tech_id in _tech_buttons:
		var btn = _tech_buttons[tech_id]
		if ResearchManager.is_researched(tech_id):
			btn.text = TechTree.TECHS[tech_id]["name"] + " [DONE]"
			btn.disabled = true
		elif tech_id == ResearchManager.current_tech:
			btn.text = TechTree.TECHS[tech_id]["name"] + " [ACTIVE]"
			btn.disabled = true
		elif tech_id in available:
			btn.text = TechTree.TECHS[tech_id]["name"] + " (" + str(TechTree.TECHS[tech_id]["cost"]) + " pts)"
			btn.disabled = false
		else:
			btn.text = TechTree.TECHS[tech_id]["name"] + " [LOCKED]"
			btn.disabled = true

func _on_tech_selected(tech_id: String) -> void:
	ResearchManager.set_current_tech(tech_id)
	AudioManager.play_ui("ui_click")
