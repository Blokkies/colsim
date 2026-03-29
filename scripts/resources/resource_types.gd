class_name ResourceTypes
extends RefCounted

enum Type { SCRAP_METAL, SALVAGED_WOOD, RATIONS, CRYSTAL_SHARDS, CLEAN_WATER }

const NAMES = {
	Type.SCRAP_METAL: "Scrap Metal",
	Type.SALVAGED_WOOD: "Salvaged Wood",
	Type.RATIONS: "Rations",
	Type.CRYSTAL_SHARDS: "Crystal Shards",
	Type.CLEAN_WATER: "Clean Water",
}

const KEYS = {
	Type.SCRAP_METAL: "scrap_metal",
	Type.SALVAGED_WOOD: "salvaged_wood",
	Type.RATIONS: "rations",
	Type.CRYSTAL_SHARDS: "crystal_shards",
	Type.CLEAN_WATER: "clean_water",
}

# What drops from each tile type (tile_type -> array of {type, amount, chance})
const DIG_DROPS = {
	1: [{"type": Type.SALVAGED_WOOD, "amount": 1, "chance": 0.15},
		{"type": Type.RATIONS, "amount": 1, "chance": 0.1}],
	2: [{"type": Type.SCRAP_METAL, "amount": 2, "chance": 0.8}],
	4: [{"type": Type.SALVAGED_WOOD, "amount": 2, "chance": 0.7},
		{"type": Type.SCRAP_METAL, "amount": 1, "chance": 0.5}],
	5: [{"type": Type.SCRAP_METAL, "amount": 3, "chance": 0.9},
		{"type": Type.CRYSTAL_SHARDS, "amount": 1, "chance": 0.4}],
	11: [{"type": Type.SCRAP_METAL, "amount": 2, "chance": 0.9}],
}

# Build costs: build_tile_type -> {resource_key: amount}
const BUILD_COSTS = {
	3: {"salvaged_wood": 2},
	4: {"scrap_metal": 3},
	6: {"salvaged_wood": 4, "scrap_metal": 2},
	7: {"salvaged_wood": 3},
	8: {"salvaged_wood": 2},
	9: {"scrap_metal": 2, "salvaged_wood": 1},
	10: {"salvaged_wood": 1},
	11: {"scrap_metal": 4},
	12: {"salvaged_wood": 3, "rations": 2},
	13: {"scrap_metal": 3, "salvaged_wood": 2},
	15: {"scrap_metal": 4, "salvaged_wood": 3},
	16: {"crystal_shards": 3, "scrap_metal": 4},
	17: {"scrap_metal": 6, "crystal_shards": 2},
	18: {"scrap_metal": 1},
	19: {"scrap_metal": 2, "salvaged_wood": 1},
}

const COLORS = {
	Type.SCRAP_METAL: Color(0.6, 0.55, 0.5),
	Type.SALVAGED_WOOD: Color(0.55, 0.4, 0.25),
	Type.RATIONS: Color(0.7, 0.6, 0.3),
	Type.CRYSTAL_SHARDS: Color(0.5, 0.7, 0.9),
	Type.CLEAN_WATER: Color(0.3, 0.5, 0.9),
}
