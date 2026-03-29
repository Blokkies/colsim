extends Node

var completed_techs: Array = []
var current_tech: String = ""
var research_points: float = 0.0

signal tech_completed(tech_id)

func is_researched(tech_id: String) -> bool:
	return tech_id in completed_techs

func has_active_research() -> bool:
	return current_tech != ""

func set_current_tech(tech_id: String) -> void:
	if tech_id in completed_techs:
		return
	if not TechTree.TECHS.has(tech_id):
		return
	# Check prereqs
	var tech = TechTree.TECHS[tech_id]
	for prereq in tech["prereqs"]:
		if prereq not in completed_techs:
			EventBus.log_event("Need " + TechTree.TECHS[prereq]["name"] + " first!", 1)
			return
	current_tech = tech_id
	research_points = 0.0
	EventBus.log_event("Researching: " + tech["name"])

func add_points(amount: float) -> void:
	if current_tech == "":
		return
	research_points += amount
	var tech = TechTree.TECHS[current_tech]
	if research_points >= tech["cost"]:
		_complete_current()

func get_progress() -> float:
	if current_tech == "" or not TechTree.TECHS.has(current_tech):
		return 0.0
	return research_points / float(TechTree.TECHS[current_tech]["cost"])

func get_available_techs() -> Array:
	var result = []
	for tech_id in TechTree.TECHS:
		if tech_id in completed_techs:
			continue
		var tech = TechTree.TECHS[tech_id]
		var prereqs_met = true
		for prereq in tech["prereqs"]:
			if prereq not in completed_techs:
				prereqs_met = false
				break
		if prereqs_met:
			result.append(tech_id)
	return result

func _complete_current() -> void:
	completed_techs.append(current_tech)
	EventBus.log_event("Research complete: " + TechTree.TECHS[current_tech]["name"] + "!", 1)
	AudioManager.play_sfx("dig_complete")
	tech_completed.emit(current_tech)
	current_tech = ""
	research_points = 0.0

func get_save_data() -> Dictionary:
	return {
		"completed": completed_techs.duplicate(),
		"current": current_tech,
		"points": research_points,
	}

func load_save_data(data: Dictionary) -> void:
	completed_techs = data.get("completed", [])
	current_tech = data.get("current", "")
	research_points = data.get("points", 0.0)
