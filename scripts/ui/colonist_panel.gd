extends PanelContainer

@onready var name_label = $VBoxContainer/NameLabel
@onready var hunger_bar = $VBoxContainer/HungerBar
@onready var thirst_bar = $VBoxContainer/ThirstBar
@onready var energy_bar = $VBoxContainer/EnergyBar
@onready var comfort_bar = $VBoxContainer/ComfortBar
@onready var mood_bar = $VBoxContainer/MoodBar
@onready var status_label = $VBoxContainer/StatusLabel

var tracked_colonist = null
var _job_buttons: Dictionary = {}
var _job_container: GridContainer = null

const JOB_KEYS = ["dig", "build", "haul", "tend", "research"]
const JOB_LABELS = ["Dig", "Build", "Haul", "Tend", "Res"]

func _ready() -> void:
	_create_job_grid()

func _create_job_grid() -> void:
	_job_container = GridContainer.new()
	_job_container.columns = 5
	_job_container.mouse_filter = Control.MOUSE_FILTER_STOP
	_job_container.add_theme_constant_override("h_separation", 2)
	_job_container.add_theme_constant_override("v_separation", 2)
	$VBoxContainer.add_child(_job_container)

	for i in range(JOB_KEYS.size()):
		var btn = Button.new()
		btn.text = JOB_LABELS[i] + "[3]"
		btn.custom_minimum_size = Vector2(52, 24)
		btn.add_theme_font_size_override("font_size", 11)
		var key = JOB_KEYS[i]
		btn.pressed.connect(_on_job_btn_pressed.bind(key, btn, i))
		_job_container.add_child(btn)
		_job_buttons[key] = btn

func _on_job_btn_pressed(key: String, btn: Button, idx: int) -> void:
	if tracked_colonist == null:
		return
	var current = tracked_colonist.jobs.priorities.get(key, 3)
	var next_val = (current + 1) % 6
	tracked_colonist.jobs.priorities[key] = next_val
	btn.text = JOB_LABELS[idx] + "[" + str(next_val) + "]"

func show_colonist(colonist) -> void:
	tracked_colonist = colonist
	visible = true
	_update_job_buttons()

func _update_job_buttons() -> void:
	if tracked_colonist == null:
		return
	for i in range(JOB_KEYS.size()):
		var key = JOB_KEYS[i]
		var val = tracked_colonist.jobs.priorities.get(key, 3)
		_job_buttons[key].text = JOB_LABELS[i] + "[" + str(val) + "]"

func _process(_delta: float) -> void:
	if not visible or tracked_colonist == null:
		return
	name_label.text = tracked_colonist.colonist_name
	hunger_bar.value = tracked_colonist.needs.hunger
	thirst_bar.value = tracked_colonist.needs.thirst
	energy_bar.value = tracked_colonist.needs.energy
	comfort_bar.value = tracked_colonist.needs.comfort
	mood_bar.value = tracked_colonist.needs.mood
	# Show task description instead of just state name
	if tracked_colonist.ai.current_task:
		var task = tracked_colonist.ai.current_task
		var task_name = ""
		match task.type:
			Enums.TaskType.DIG: task_name = "Digging"
			Enums.TaskType.BUILD: task_name = "Building"
			Enums.TaskType.EAT: task_name = "Eating"
			Enums.TaskType.HAUL: task_name = "Hauling"
			Enums.TaskType.TEND: task_name = "Tending"
		status_label.text = task_name + " at " + str(task.target_cell)
	elif tracked_colonist.state_machine.current_state:
		status_label.text = tracked_colonist.state_machine.current_state.name
	else:
		status_label.text = "..."
