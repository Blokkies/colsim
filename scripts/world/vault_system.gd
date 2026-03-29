class_name VaultSystem
extends Node

var world = null
var vault_locations: Array = []  # Array of {center: Vector2i, size: Vector2i, breached: bool}

func setup(p_world) -> void:
	world = p_world
	world.tile_changed.connect(_on_tile_changed)

func generate_vaults(terrain_layer, source_id: int, rng: RandomNumberGenerator) -> void:
	var num_vaults = rng.randi_range(4, 8)
	for i in range(num_vaults):
		var cx = rng.randi_range(15, WorldGenerator.WORLD_WIDTH - 15)
		var cy = rng.randi_range(WorldGenerator.ROCK_LEVEL + 10, WorldGenerator.WORLD_HEIGHT - 10)
		var vw = rng.randi_range(6, 10)
		var vh = rng.randi_range(4, 6)

		# Ensure the vault is completely sealed by solid rock.
		# First verify surrounding area is all solid (rock layer), skip if not.
		var valid = true
		for sx in range(cx - vw / 2 - 1, cx + vw / 2 + 2):
			for sy in range(cy - vh / 2 - 1, cy + vh / 2 + 2):
				if sx < 0 or sx >= WorldGenerator.WORLD_WIDTH or sy < 0 or sy >= WorldGenerator.WORLD_HEIGHT:
					valid = false
					break
			if not valid:
				break
		if not valid:
			continue

		# Ensure 1-tile thick wall around the vault is solid rock
		var rock_coord = TileDefs.ATLAS_COORDS[Enums.TileType.ROCK] as Vector2i
		for sx in range(cx - vw / 2 - 1, cx + vw / 2 + 2):
			for sy in range(cy - vh / 2 - 1, cy + vh / 2 + 2):
				var is_interior = (sx >= cx - vw / 2 and sx < cx + vw / 2 and sy >= cy - vh / 2 and sy < cy + vh / 2)
				if not is_interior:
					# Force wall tiles to be solid rock
					terrain_layer.set_cell(Vector2i(sx, sy), source_id, rock_coord)

		# Carve the vault interior
		var air_coord = TileDefs.ATLAS_COORDS[Enums.TileType.AIR] as Vector2i
		for x in range(cx - vw / 2, cx + vw / 2):
			for y in range(cy - vh / 2, cy + vh / 2):
				if x >= 0 and x < WorldGenerator.WORLD_WIDTH and y >= 0 and y < WorldGenerator.WORLD_HEIGHT:
					terrain_layer.set_cell(Vector2i(x, y), source_id, air_coord)

		# Place rewards inside
		var reward_type = rng.randi_range(0, 2)
		if reward_type == 0:
			# Crystal cluster: 3-5 ORE tiles grouped together
			for j in range(rng.randi_range(3, 5)):
				var rx = cx + rng.randi_range(-vw / 4, vw / 4)
				var ry = cy + vh / 2 - 1  # On the floor
				if rx >= 0 and rx < WorldGenerator.WORLD_WIDTH and ry >= 0 and ry < WorldGenerator.WORLD_HEIGHT:
					var ore_coord = TileDefs.ATLAS_COORDS[Enums.TileType.ORE] as Vector2i
					terrain_layer.set_cell(Vector2i(rx, ry), source_id, ore_coord)
		elif reward_type == 1:
			# Supply cache - place a storage crate
			var crate_coord = TileDefs.ATLAS_COORDS[Enums.TileType.STORAGE_CRATE] as Vector2i
			terrain_layer.set_cell(Vector2i(cx, cy + vh / 2 - 1), source_id, crate_coord)
		else:
			# Ancient tech - research station
			var rs_coord = TileDefs.ATLAS_COORDS[Enums.TileType.RESEARCH_STATION] as Vector2i
			terrain_layer.set_cell(Vector2i(cx, cy + vh / 2 - 1), source_id, rs_coord)

		vault_locations.append({"center": Vector2i(cx, cy), "size": Vector2i(vw, vh), "breached": false})

func _on_tile_changed(cell: Vector2i) -> void:
	for vault in vault_locations:
		if vault["breached"]:
			continue
		var vc = vault["center"] as Vector2i
		var vs = vault["size"] as Vector2i
		# Check if the dug tile is on the wall surrounding the vault
		if abs(cell.x - vc.x) <= vs.x / 2 + 1 and abs(cell.y - vc.y) <= vs.y / 2 + 1:
			if abs(cell.x - vc.x) > vs.x / 2 - 1 or abs(cell.y - vc.y) > vs.y / 2 - 1:
				vault["breached"] = true
				EventBus.log_event("Ancient vault discovered!", 1)
				AudioManager.play_sfx("dig_complete")
				_spawn_vault_rewards(vc)

func _spawn_vault_rewards(center: Vector2i) -> void:
	var items_container = world.get_node_or_null("ResourceItems")
	if items_container == null:
		return
	var world_pos = world.cell_to_world(center)
	# Spawn crystal shards
	for i in range(3):
		var item = ResourceItem.new()
		item.resource_type = ResourceTypes.Type.CRYSTAL_SHARDS
		item.amount = 2
		item.position = world_pos + Vector2(randf_range(-20, 20), randf_range(-10, 10))
		items_container.add_child(item)
	# Also add some metal
	var metal_item = ResourceItem.new()
	metal_item.resource_type = ResourceTypes.Type.SCRAP_METAL
	metal_item.amount = 5
	metal_item.position = world_pos + Vector2(randf_range(-15, 15), 0)
	items_container.add_child(metal_item)
