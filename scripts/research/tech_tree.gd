class_name TechTree
extends RefCounted

const TECHS = {
	"better_tools": {
		"name": "Better Tools",
		"cost": 100,
		"desc": "Dig speed +50%",
		"prereqs": []
	},
	"reinforced_walls": {
		"name": "Reinforced Walls",
		"cost": 80,
		"desc": "Comfort from walls +50%",
		"prereqs": []
	},
	"advanced_farming": {
		"name": "Advanced Farming",
		"cost": 120,
		"desc": "Farm output doubled",
		"prereqs": []
	},
	"dream_wards": {
		"name": "Dream Wards",
		"cost": 150,
		"desc": "Fewer wraith spawns",
		"prereqs": []
	},
	"water_purification": {
		"name": "Water Purification",
		"cost": 100,
		"desc": "Wells produce faster",
		"prereqs": []
	},
	"crystal_resonance": {
		"name": "Crystal Resonance",
		"cost": 200,
		"desc": "Crystal shards boost mood",
		"prereqs": ["reinforced_walls"]
	},
}
