class_name ColonistJobs
extends Node

var priorities: Dictionary = {
	"dig": 3, "build": 3, "haul": 3, "tend": 3, "research": 3
}

func is_allowed(job_key: String) -> bool:
	return priorities.get(job_key, 0) > 0

func get_priority(job_key: String) -> int:
	return priorities.get(job_key, 5)
