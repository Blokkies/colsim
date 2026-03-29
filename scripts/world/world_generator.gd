class_name WorldGenerator
extends RefCounted

const WORLD_WIDTH := 300
const WORLD_HEIGHT := 150
const SURFACE_LEVEL := 40
const ROCK_LEVEL := 80
const SURFACE_VARIATION := 3.0

const CAVE_WIDTH := 12
const CAVE_HEIGHT := 8

var _rng: RandomNumberGenerator
var rng: RandomNumberGenerator:
	get: return _rng

# Store surface heights for reuse
var _surface_heights: Array = []
# Store cavern centers for connecting tunnels
var _cavern_centers: Array = []

func generate(terrain_layer: TileMapLayer, source_id: int) -> Vector2i:
	_rng = RandomNumberGenerator.new()
	_rng.seed = 12345

	var cave_center_x := WORLD_WIDTH / 2
	var cave_surface_y := _noise_height(cave_center_x)

	# Pre-compute surface heights with variety (cliffs, plateaus)
	_compute_surface_heights()

	# --- Main terrain pass with depth layers ---
	_generate_terrain_layers(terrain_layer, source_id)

	# --- Carve starting cave ---
	var cave_left := cave_center_x - CAVE_WIDTH / 2
	var cave_top := cave_surface_y
	for x in range(cave_left, cave_left + CAVE_WIDTH):
		for y in range(cave_top, cave_top + CAVE_HEIGHT):
			var cell := Vector2i(x, y)
			var atlas_coord = TileDefs.ATLAS_COORDS[Enums.TileType.AIR] as Vector2i
			terrain_layer.set_cell(cell, source_id, atlas_coord)

	# --- Underground caverns (scaled up: 20-35) ---
	_cavern_centers.clear()
	var num_caverns := _rng.randi_range(20, 35)
	var deep_cavern_count := 0
	for i in range(num_caverns):
		var cx: int
		var cy: int
		var cw: int
		var ch: int

		# Ensure at least 5 caverns in deep rock layer
		if i >= num_caverns - 7 and deep_cavern_count < 5:
			cx = _rng.randi_range(5, WORLD_WIDTH - 5)
			cy = _rng.randi_range(ROCK_LEVEL + 20, WORLD_HEIGHT - 8)
			cw = _rng.randi_range(8, 16)  # Larger deep caverns
			ch = _rng.randi_range(5, 10)
			deep_cavern_count += 1
		else:
			cx = _rng.randi_range(5, WORLD_WIDTH - 5)
			cy = _rng.randi_range(SURFACE_LEVEL + 8, WORLD_HEIGHT - 5)
			if cy > ROCK_LEVEL + 20:
				cw = _rng.randi_range(8, 16)
				ch = _rng.randi_range(5, 10)
				deep_cavern_count += 1
			else:
				cw = _rng.randi_range(5, 10)
				ch = _rng.randi_range(3, 6)

		# Skip if too close to starting cave
		if _overlaps_cave(cx, cy, cw, ch, cave_center_x, cave_surface_y):
			continue

		_carve_ellipse(terrain_layer, source_id, cx, cy, cw, ch)
		_cavern_centers.append(Vector2i(cx, cy))

		# Place water sources at the bottom of deep caverns
		if cy > SURFACE_LEVEL + 12:
			var water_y = cy + ch / 2
			for wx in range(cx - cw / 2 + 1, cx + cw / 2):
				if wx >= 0 and wx < WORLD_WIDTH and water_y >= 0 and water_y < WORLD_HEIGHT:
					var water_coord = TileDefs.ATLAS_COORDS[Enums.TileType.WATER_SOURCE] as Vector2i
					terrain_layer.set_cell(Vector2i(wx, water_y), source_id, water_coord)

	# --- Improve caverns: stalactites, connecting tunnels ---
	_improve_caverns(terrain_layer, source_id)

	# --- Ore deposits in rock layer ---
	var num_veins := _rng.randi_range(30, 50)
	for i in range(num_veins):
		var ox := _rng.randi_range(2, WORLD_WIDTH - 2)
		var oy := _rng.randi_range(ROCK_LEVEL + 2, WORLD_HEIGHT - 2)
		var vein_size := _rng.randi_range(3, 6)
		_place_ore_vein(terrain_layer, source_id, ox, oy, vein_size)

	# --- Scatter variety: air pockets, ore specks, surface features ---
	_scatter_variety(terrain_layer, source_id)

	# --- Surface features: cliffs, plateaus, pools ---
	_add_surface_features(terrain_layer, source_id, cave_center_x)

	# --- Surface debris (broken wall columns) ---
	var num_debris := _rng.randi_range(20, 30)
	for i in range(num_debris):
		var dx := _rng.randi_range(2, WORLD_WIDTH - 2)
		var ds: int = _surface_heights[dx]
		var dh := _rng.randi_range(1, 3)

		# Skip if near starting cave
		if abs(dx - cave_center_x) < CAVE_WIDTH / 2 + 3:
			continue

		for dy in range(ds - dh, ds):
			if dy >= 0 and dy < WORLD_HEIGHT:
				var cell := Vector2i(dx, dy)
				var atlas_coord = TileDefs.ATLAS_COORDS[Enums.TileType.BUILT_WALL] as Vector2i
				terrain_layer.set_cell(cell, source_id, atlas_coord)

	return Vector2i(cave_center_x, cave_top + CAVE_HEIGHT - 1)


func _compute_surface_heights() -> void:
	_surface_heights.resize(WORLD_WIDTH)
	for x in range(WORLD_WIDTH):
		_surface_heights[x] = _noise_height(x)

	# Add cliff faces: vertical drops of 3-5 tiles at random locations
	var num_cliffs := _rng.randi_range(4, 8)
	for i in range(num_cliffs):
		var cliff_x := _rng.randi_range(10, WORLD_WIDTH - 10)
		var cliff_drop := _rng.randi_range(3, 5)
		var direction := 1 if _rng.randf() > 0.5 else -1
		# Apply the cliff: shift all subsequent heights
		for x in range(cliff_x, mini(cliff_x + 3, WORLD_WIDTH)):
			_surface_heights[x] = _surface_heights[maxi(x - 1, 0)] + direction

	# Add flat plateaus: 4-8 tiles of same height
	var num_plateaus := _rng.randi_range(5, 10)
	for i in range(num_plateaus):
		var plat_x := _rng.randi_range(5, WORLD_WIDTH - 12)
		var plat_len := _rng.randi_range(4, 8)
		var plat_h: int = _surface_heights[plat_x]
		for x in range(plat_x, mini(plat_x + plat_len, WORLD_WIDTH)):
			_surface_heights[x] = plat_h


func _generate_terrain_layers(terrain_layer: TileMapLayer, source_id: int) -> void:
	var air_coord = TileDefs.ATLAS_COORDS[Enums.TileType.AIR] as Vector2i
	var dirt_coord = TileDefs.ATLAS_COORDS[Enums.TileType.DIRT] as Vector2i
	var rock_coord = TileDefs.ATLAS_COORDS[Enums.TileType.ROCK] as Vector2i
	var ore_coord = TileDefs.ATLAS_COORDS[Enums.TileType.ORE] as Vector2i

	for x in range(WORLD_WIDTH):
		var surface_y: int = _surface_heights[x]
		for y in range(WORLD_HEIGHT):
			var tile_type: int
			var cell := Vector2i(x, y)

			if y < surface_y:
				# Above surface: AIR
				tile_type = Enums.TileType.AIR
			elif y < surface_y + 3:
				# Topsoil layer (thin top layer, still dirt)
				tile_type = Enums.TileType.DIRT
			elif y < ROCK_LEVEL - 15:
				# Regular dirt
				tile_type = Enums.TileType.DIRT
			elif y < ROCK_LEVEL:
				# Transition zone: mix of dirt and rock (~30% rock)
				if _rng.randf() < 0.3:
					tile_type = Enums.TileType.ROCK
				else:
					tile_type = Enums.TileType.DIRT
			elif y < ROCK_LEVEL + 30:
				# Regular rock
				tile_type = Enums.TileType.ROCK
			else:
				# Deep rock: denser, occasional ore specks
				if _rng.randf() < 0.03:
					tile_type = Enums.TileType.ORE
				else:
					tile_type = Enums.TileType.ROCK

			var atlas_coord = TileDefs.ATLAS_COORDS[tile_type] as Vector2i
			terrain_layer.set_cell(cell, source_id, atlas_coord)


func _scatter_variety(terrain_layer: TileMapLayer, source_id: int) -> void:
	var air_coord = TileDefs.ATLAS_COORDS[Enums.TileType.AIR] as Vector2i
	var ore_coord = TileDefs.ATLAS_COORDS[Enums.TileType.ORE] as Vector2i

	for x in range(WORLD_WIDTH):
		var surface_y: int = _surface_heights[x]
		for y in range(surface_y, WORLD_HEIGHT):
			var cell := Vector2i(x, y)
			var current_atlas = terrain_layer.get_cell_atlas_coords(cell)

			# Random single-tile air pockets in dirt (~4%) — natural small caves
			if current_atlas == Vector2i(1, 0):  # DIRT
				if _rng.randf() < 0.04:
					terrain_layer.set_cell(cell, source_id, air_coord)
				# Scatter some rock into dirt for variety (~5%)
				elif _rng.randf() < 0.05:
					var rock_coord = TileDefs.ATLAS_COORDS[Enums.TileType.ROCK] as Vector2i
					terrain_layer.set_cell(cell, source_id, rock_coord)

			# Random air pockets in rock (~2%)
			if current_atlas == Vector2i(2, 0):  # ROCK
				if _rng.randf() < 0.02:
					terrain_layer.set_cell(cell, source_id, air_coord)
				# Scattered ore in deep rock (~2%)
				elif y > ROCK_LEVEL + 5 and _rng.randf() < 0.02:
					terrain_layer.set_cell(cell, source_id, ore_coord)
				# Some dirt mixed into upper rock (~3%)
				elif y < ROCK_LEVEL + 10 and _rng.randf() < 0.03:
					var dirt_mixed = TileDefs.ATLAS_COORDS[Enums.TileType.DIRT] as Vector2i
					terrain_layer.set_cell(cell, source_id, dirt_mixed)

	# Surface overhangs: random 1-2 tile protrusions at surface boundary
	var dirt_coord = TileDefs.ATLAS_COORDS[Enums.TileType.DIRT] as Vector2i
	var num_overhangs := _rng.randi_range(10, 20)
	for i in range(num_overhangs):
		var ox := _rng.randi_range(3, WORLD_WIDTH - 3)
		var oy: int = _surface_heights[ox]
		var overhang_len := _rng.randi_range(1, 2)
		var direction := 1 if _rng.randf() > 0.5 else -1
		for j in range(overhang_len):
			var cx := ox + direction * (j + 1)
			if cx >= 0 and cx < WORLD_WIDTH:
				var cell := Vector2i(cx, oy)
				# Only place if the tile above is air (creating an overhang)
				if oy - 1 >= 0:
					var above = terrain_layer.get_cell_atlas_coords(Vector2i(cx, oy - 1))
					if above == air_coord:
						terrain_layer.set_cell(cell, source_id, dirt_coord)


func _improve_caverns(terrain_layer: TileMapLayer, source_id: int) -> void:
	var air_coord = TileDefs.ATLAS_COORDS[Enums.TileType.AIR] as Vector2i
	var rock_coord = TileDefs.ATLAS_COORDS[Enums.TileType.ROCK] as Vector2i
	var dirt_coord = TileDefs.ATLAS_COORDS[Enums.TileType.DIRT] as Vector2i

	# Add stalactites and stalagmites inside caverns
	for center in _cavern_centers:
		var cx: int = center.x
		var cy: int = center.y

		# Scan for ceiling and floor of this cavern
		var num_formations := _rng.randi_range(2, 5)
		for f in range(num_formations):
			var fx := cx + _rng.randi_range(-4, 4)
			if fx < 1 or fx >= WORLD_WIDTH - 1:
				continue

			# Stalactite: find ceiling (solid above air)
			for scan_y in range(maxi(cy - 8, 0), cy):
				var cell := Vector2i(fx, scan_y)
				var below := Vector2i(fx, scan_y + 1)
				if scan_y + 1 < WORLD_HEIGHT:
					var cell_atlas = terrain_layer.get_cell_atlas_coords(cell)
					var below_atlas = terrain_layer.get_cell_atlas_coords(below)
					if cell_atlas != air_coord and below_atlas == air_coord:
						# Found ceiling edge, grow stalactite down
						var stala_len := _rng.randi_range(1, 3)
						var tile_coord = dirt_coord if cy < ROCK_LEVEL else rock_coord
						for s in range(1, stala_len + 1):
							var sy := scan_y + s
							if sy < WORLD_HEIGHT:
								var sc := Vector2i(fx, sy)
								if terrain_layer.get_cell_atlas_coords(sc) == air_coord:
									terrain_layer.set_cell(sc, source_id, tile_coord)
						break

			# Stalagmite: find floor (air above solid)
			for scan_y in range(cy, mini(cy + 8, WORLD_HEIGHT - 1)):
				var cell := Vector2i(fx, scan_y)
				var below := Vector2i(fx, scan_y + 1)
				if scan_y + 1 < WORLD_HEIGHT:
					var cell_atlas = terrain_layer.get_cell_atlas_coords(cell)
					var below_atlas = terrain_layer.get_cell_atlas_coords(below)
					if cell_atlas == air_coord and below_atlas != air_coord:
						# Found floor edge, grow stalagmite up
						var stala_len := _rng.randi_range(1, 2)
						var tile_coord = dirt_coord if cy < ROCK_LEVEL else rock_coord
						for s in range(1, stala_len + 1):
							var sy := scan_y - s
							if sy >= 0:
								var sc := Vector2i(fx, sy)
								if terrain_layer.get_cell_atlas_coords(sc) == air_coord:
									terrain_layer.set_cell(sc, source_id, tile_coord)
						break

	# Connect some nearby caverns with narrow tunnels (1-2 tiles wide)
	for i in range(_cavern_centers.size()):
		for j in range(i + 1, _cavern_centers.size()):
			var a: Vector2i = _cavern_centers[i]
			var b: Vector2i = _cavern_centers[j]
			var dist = Vector2(a).distance_to(Vector2(b))
			# Only connect reasonably close caverns (~20% chance)
			if dist < 30 and _rng.randf() < 0.2:
				_carve_tunnel(terrain_layer, source_id, a, b)


func _carve_tunnel(terrain_layer: TileMapLayer, source_id: int, from: Vector2i, to: Vector2i) -> void:
	var air_coord = TileDefs.ATLAS_COORDS[Enums.TileType.AIR] as Vector2i
	var steps := maxi(absi(to.x - from.x), absi(to.y - from.y))
	if steps == 0:
		return
	for s in range(steps + 1):
		var t := float(s) / float(steps)
		var px := int(lerpf(float(from.x), float(to.x), t))
		var py := int(lerpf(float(from.y), float(to.y), t))
		# Carve 1-2 tiles wide
		for dx in range(0, _rng.randi_range(1, 2)):
			var cell := Vector2i(px + dx, py)
			if cell.x >= 0 and cell.x < WORLD_WIDTH and cell.y >= 0 and cell.y < WORLD_HEIGHT:
				terrain_layer.set_cell(cell, source_id, air_coord)


func _add_surface_features(terrain_layer: TileMapLayer, source_id: int, cave_center_x: int) -> void:
	var water_coord = TileDefs.ATLAS_COORDS[Enums.TileType.WATER_SOURCE] as Vector2i

	# Small surface pools at low surface points (local minima)
	for x in range(2, WORLD_WIDTH - 2):
		# Skip near starting cave
		if abs(x - cave_center_x) < CAVE_WIDTH / 2 + 5:
			continue
		var h: int = _surface_heights[x]
		var left_h: int = _surface_heights[x - 1]
		var right_h: int = _surface_heights[x + 1]
		# Local minimum: lower than both neighbors
		if h >= left_h and h >= right_h:
			continue
		if h < left_h and h < right_h and _rng.randf() < 0.15:
			# Place 1-3 water tiles at the surface
			var pool_width := _rng.randi_range(1, 3)
			for pw in range(pool_width):
				var px := x - pool_width / 2 + pw
				if px >= 0 and px < WORLD_WIDTH:
					var py: int = _surface_heights[px]
					terrain_layer.set_cell(Vector2i(px, py), source_id, water_coord)


func _noise_height(x: int) -> int:
	var h = sin(x * 0.08) * 10.0   # broad hills (scaled up)
	h += sin(x * 0.25) * 5.0       # medium variation
	h += sin(x * 0.6 + 1.5) * 2.5  # fine detail
	return SURFACE_LEVEL + int(h)


func _overlaps_cave(cx: int, cy: int, cw: int, ch: int, cave_cx: int, cave_sy: int) -> bool:
	var cave_left := cave_cx - CAVE_WIDTH / 2 - 2
	var cave_right := cave_cx + CAVE_WIDTH / 2 + 2
	var cave_top := cave_sy - 2
	var cave_bottom := cave_sy + CAVE_HEIGHT + 2

	var left := cx - cw / 2
	var right := cx + cw / 2
	var top := cy - ch / 2
	var bottom := cy + ch / 2

	return left < cave_right and right > cave_left and top < cave_bottom and bottom > cave_top


func _carve_ellipse(terrain_layer: TileMapLayer, source_id: int, cx: int, cy: int, w: int, h: int) -> void:
	var rx := w / 2.0
	var ry := h / 2.0
	var air_coord = TileDefs.ATLAS_COORDS[Enums.TileType.AIR] as Vector2i
	for x in range(cx - w / 2, cx + w / 2 + 1):
		for y in range(cy - h / 2, cy + h / 2 + 1):
			if x < 0 or x >= WORLD_WIDTH or y < 0 or y >= WORLD_HEIGHT:
				continue
			var dx := (x - cx) / rx
			var dy := (y - cy) / ry
			if dx * dx + dy * dy <= 1.0:
				terrain_layer.set_cell(Vector2i(x, y), source_id, air_coord)


func _place_ore_vein(terrain_layer: TileMapLayer, source_id: int, cx: int, cy: int, count: int) -> void:
	var ore_coord = TileDefs.ATLAS_COORDS[Enums.TileType.ORE] as Vector2i
	var placed := 0
	var ox := cx
	var oy := cy
	while placed < count:
		if ox >= 0 and ox < WORLD_WIDTH and oy >= 0 and oy < WORLD_HEIGHT:
			terrain_layer.set_cell(Vector2i(ox, oy), source_id, ore_coord)
			placed += 1
		# Random walk for blob shape
		ox += _rng.randi_range(-1, 1)
		oy += _rng.randi_range(-1, 1)
		ox = clampi(ox, 0, WORLD_WIDTH - 1)
		oy = clampi(oy, 0, WORLD_HEIGHT - 1)
