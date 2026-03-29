extends Node

var paused: bool = false
var colony_mood: float = 50.0
var max_colonists: int = 8

var _crate_count: int = 0
var _crate_count_timer: float = 0.0
var _crate_count_dirty: bool = true

var stockpile: Dictionary = {
	"scrap_metal": 0,
	"salvaged_wood": 5,
	"rations": 10,
	"crystal_shards": 0,
	"clean_water": 0,
}

var food_stockpile: int:
	get: return stockpile.get("rations", 0)

# Time system reference (set by main.gd)
var time_system = null

func update_colony_mood() -> void:
	var total := 0.0
	var count := 0
	for colonist in get_tree().get_nodes_in_group("colonists"):
		total += colonist.get_node("Needs").mood
		count += 1
	if count > 0:
		colony_mood = total / float(count)

func get_resource(key: String) -> int:
	return stockpile.get(key, 0)

func add_resource(key: String, amount: int) -> void:
	var max_cap = get_storage_capacity(key)
	stockpile[key] = mini(stockpile.get(key, 0) + amount, max_cap)

func consume_resource(key: String, amount: int = 1) -> bool:
	if stockpile.get(key, 0) >= amount:
		stockpile[key] -= amount
		return true
	return false

func can_afford(costs: Dictionary) -> bool:
	for key in costs:
		if stockpile.get(key, 0) < costs[key]:
			return false
	return true

func spend_resources(costs: Dictionary) -> bool:
	if not can_afford(costs):
		return false
	for key in costs:
		stockpile[key] -= costs[key]
	return true

func consume_food() -> bool:
	return consume_resource("rations")

func get_storage_capacity(_key: String) -> int:
	var crate_count = _count_storage_crates()
	if crate_count <= 0:
		return 20
	return crate_count * 50

func _count_storage_crates() -> int:
	if not _crate_count_dirty:
		return _crate_count
	var world = get_tree().current_scene.get_node_or_null("World")
	if world == null:
		return 0
	var count = 0
	for x in range(WorldGenerator.WORLD_WIDTH):
		for y in range(WorldGenerator.WORLD_HEIGHT):
			if world.get_tile_type(Vector2i(x, y)) == Enums.TileType.STORAGE_CRATE:
				count += 1
	_crate_count = count
	_crate_count_dirty = false
	return _crate_count

func mark_crate_count_dirty() -> void:
	_crate_count_dirty = true

func _process(delta: float) -> void:
	# Recount crates at most every 10 seconds to avoid scanning 45k tiles often
	_crate_count_timer += delta
	if _crate_count_timer >= 10.0:
		_crate_count_timer = 0.0
		_crate_count_dirty = true

func get_current_hour() -> float:
	if time_system:
		return time_system.current_hour
	return 12.0

func get_night_factor() -> float:
	if time_system:
		return time_system.get_night_factor()
	return 0.0

func get_colonist_count() -> int:
	return get_tree().get_nodes_in_group("colonists").size()

func is_night() -> bool:
	if time_system:
		return time_system.is_night()
	return false
