extends Node2D

const TILE_SIZE := 96
const TILES_PER_CHUNK := 16
const CHUNK_SIZE := TILE_SIZE * TILES_PER_CHUNK
const ROAD_SPACING := TILE_SIZE * 36
const ROAD_TILE_CLEARANCE := 103.0
const BIOME_CELL_SIZE := TILE_SIZE * 12.0
const PAVEMENT_SITE_CHANCE := 0.45
const CONCRETE_CRACK_CHANCE := 0.04
const FENCE_SPAWN_CHANCE := 0.58
const CARDBOARD_ROLL_SPAWN_CHANCE := 0.3
const WIRE_FENCE_SCRIPT = preload("res://scripts/wire_fence.gd")
const CARDBOARD_ROLL_SCRIPT = preload("res://scripts/cardboard_roll.gd")
const WATERMELON_BOX_SCRIPT = preload("res://scripts/watermelon_box.gd")

var chunk_coord := Vector2i.ZERO
var world_seed := 1

func _ready() -> void:
	_create_concrete_obstacles()

func _draw() -> void:
	var world_origin := Vector2(chunk_coord.x * CHUNK_SIZE, chunk_coord.y * CHUNK_SIZE)
	for tile_y in range(TILES_PER_CHUNK):
		for tile_x in range(TILES_PER_CHUNK):
			var tile_coord := Vector2i(chunk_coord.x * TILES_PER_CHUNK + tile_x, chunk_coord.y * TILES_PER_CHUNK + tile_y)
			var tile_position := Vector2(tile_x * TILE_SIZE, tile_y * TILE_SIZE)
			var tile_center := world_origin + tile_position + Vector2.ONE * TILE_SIZE * 0.5
			_draw_grass_tile(tile_coord, tile_position, _biome_at(tile_center))

	_draw_roads(world_origin)
	_draw_pavement_spots(world_origin)

func _draw_grass_tile(tile_coord: Vector2i, tile_position: Vector2, biome: int) -> void:
	var color := _biome_color(biome)
	var shade := (_noise(tile_coord.x, tile_coord.y, 11) - 0.5) * 0.1
	color = Color(
		clampf(color.r + shade, 0.0, 1.0),
		clampf(color.g + shade, 0.0, 1.0),
		clampf(color.b + shade, 0.0, 1.0)
	)
	draw_rect(Rect2(tile_position, Vector2(TILE_SIZE, TILE_SIZE)), color)

	for detail_index in range(3):
		var detail_roll := _noise(tile_coord.x * 3 + detail_index, tile_coord.y * 3, 29)
		if detail_roll < 0.58:
			continue
		var detail_position := tile_position + Vector2(
			12.0 + _noise(tile_coord.x, tile_coord.y + detail_index, 37) * (TILE_SIZE - 24.0),
			12.0 + _noise(tile_coord.x + detail_index, tile_coord.y, 43) * (TILE_SIZE - 24.0)
		)
		var detail_color := color.lightened(0.13) if detail_roll > 0.82 else color.darkened(0.12)
		draw_rect(Rect2(detail_position, Vector2(3.0, 8.0)), detail_color)

	if biome == 3 and _noise(tile_coord.x, tile_coord.y, 47) > 0.82:
		var flower_position := tile_position + Vector2(
			18.0 + _noise(tile_coord.x, tile_coord.y, 53) * (TILE_SIZE - 36.0),
			18.0 + _noise(tile_coord.x, tile_coord.y, 59) * (TILE_SIZE - 36.0)
		)
		draw_rect(Rect2(flower_position + Vector2(2.0, 5.0), Vector2(4.0, 12.0)), Color(0.22, 0.35, 0.16))
		draw_rect(Rect2(flower_position - Vector2(1.0, 0.0), Vector2(10.0, 8.0)), Color(0.91, 0.79, 0.47))

func _biome_at(world_position: Vector2) -> int:
	var cell_x := floori(world_position.x / BIOME_CELL_SIZE)
	var cell_y := floori(world_position.y / BIOME_CELL_SIZE)
	var closest_patch := 1.0
	var selected_biome := 0

	for patch_y in range(cell_y - 1, cell_y + 2):
		for patch_x in range(cell_x - 1, cell_x + 2):
			if _noise(patch_x, patch_y, 101) < 0.48:
				continue
			var center := Vector2(
				(patch_x + _noise(patch_x, patch_y, 103)) * BIOME_CELL_SIZE,
				(patch_y + _noise(patch_x, patch_y, 107)) * BIOME_CELL_SIZE
			)
			var radius_x := TILE_SIZE * (3.5 + _noise(patch_x, patch_y, 109) * 2.5)
			var radius_y := TILE_SIZE * (3.0 + _noise(patch_x, patch_y, 113) * 2.0)
			var distance := Vector2(
				(world_position.x - center.x) / radius_x,
				(world_position.y - center.y) / radius_y
			).length()
			if distance < closest_patch:
				closest_patch = distance
				selected_biome = 1 + floori(_noise(patch_x, patch_y, 127) * 3.0)

	return selected_biome

func _biome_color(biome: int) -> Color:
	match biome:
		1:
			return Color(0.25, 0.39, 0.23)
		2:
			return Color(0.4, 0.4, 0.23)
		3:
			return Color(0.31, 0.46, 0.25)
		_:
			return Color(0.3, 0.43, 0.24)

func _draw_roads(world_origin: Vector2) -> void:
	var first_grid_x := floori((world_origin.x - ROAD_SPACING * 1.5) / ROAD_SPACING)
	var last_grid_x := floori((world_origin.x + CHUNK_SIZE + ROAD_SPACING * 1.5) / ROAD_SPACING)
	var first_grid_y := floori((world_origin.y - ROAD_SPACING * 1.5) / ROAD_SPACING)
	var last_grid_y := floori((world_origin.y + CHUNK_SIZE + ROAD_SPACING * 1.5) / ROAD_SPACING)
	var road_paths: Array[PackedVector2Array] = []

	for grid_y in range(first_grid_y, last_grid_y + 1):
		for grid_x in range(first_grid_x, last_grid_x + 1):
			var grid_position := Vector2i(grid_x, grid_y)
			if grid_x < last_grid_x:
				road_paths.append(_road_edge_points(_road_node(grid_position), _road_node(grid_position + Vector2i.RIGHT), true))
			if grid_y < last_grid_y:
				road_paths.append(_road_edge_points(_road_node(grid_position), _road_node(grid_position + Vector2i.DOWN), false))

	_draw_road_layer(road_paths, world_origin, Color(0.26, 0.21, 0.14), 70.0)
	_draw_road_layer(road_paths, world_origin, Color(0.43, 0.33, 0.2), 58.0)
	_draw_road_layer(road_paths, world_origin, Color(0.51, 0.4, 0.25), 42.0)

func _road_edge_points(start: Vector2, finish: Vector2, horizontal: bool) -> PackedVector2Array:
	var points := PackedVector2Array([start])
	if horizontal:
		var turn_x := (start.x + finish.x) * 0.5
		points.append(Vector2(turn_x, start.y))
		points.append(Vector2(turn_x, finish.y))
	else:
		var turn_y := (start.y + finish.y) * 0.5
		points.append(Vector2(start.x, turn_y))
		points.append(Vector2(finish.x, turn_y))
	points.append(finish)
	return points

func _draw_road_layer(road_paths: Array[PackedVector2Array], world_origin: Vector2, color: Color, width: float) -> void:
	var junction_size := Vector2.ONE * width
	for path in road_paths:
		for index in range(path.size() - 1):
			draw_line(path[index] - world_origin, path[index + 1] - world_origin, color, width)
		for point in path:
			draw_rect(Rect2(point - world_origin - junction_size * 0.5, junction_size), color)

func _draw_pavement_spots(world_origin: Vector2) -> void:
	var first_grid_x := floori((world_origin.x - ROAD_SPACING) / ROAD_SPACING)
	var last_grid_x := floori((world_origin.x + CHUNK_SIZE + ROAD_SPACING) / ROAD_SPACING)
	var first_grid_y := floori((world_origin.y - ROAD_SPACING) / ROAD_SPACING)
	var last_grid_y := floori((world_origin.y + CHUNK_SIZE + ROAD_SPACING) / ROAD_SPACING)

	for grid_y in range(first_grid_y, last_grid_y + 1):
		for grid_x in range(first_grid_x, last_grid_x + 1):
			var grid_position := Vector2i(grid_x, grid_y)
			if grid_x < last_grid_x:
				_try_draw_pavement_site(grid_position, grid_position + Vector2i.RIGHT, true, 401, world_origin)
			if grid_y < last_grid_y:
				_try_draw_pavement_site(grid_position, grid_position + Vector2i.DOWN, false, 409, world_origin)

func _try_draw_pavement_site(start_grid: Vector2i, finish_grid: Vector2i, horizontal: bool, site_seed: int, world_origin: Vector2) -> void:
	var site := _pavement_site_data(start_grid, finish_grid, horizontal, site_seed)
	if site.is_empty():
		return

	var center: Vector2 = site["center"]
	var tile_width: int = site["width"]
	var tile_height: int = site["height"]
	var size := Vector2(tile_width, tile_height) * TILE_SIZE
	if center.x + size.x * 0.5 < world_origin.x or center.x - size.x * 0.5 > world_origin.x + CHUNK_SIZE:
		return
	if center.y + size.y * 0.5 < world_origin.y or center.y - size.y * 0.5 > world_origin.y + CHUNK_SIZE:
		return
	_draw_pavement(center, size, tile_width, tile_height, start_grid, site_seed, world_origin)

func _pavement_site_data(start_grid: Vector2i, finish_grid: Vector2i, horizontal: bool, site_seed: int) -> Dictionary:
	if _noise(start_grid.x, start_grid.y, site_seed) >= PAVEMENT_SITE_CHANCE:
		return {}
	var path := _road_edge_points(_road_node(start_grid), _road_node(finish_grid), horizontal)
	var fraction := 0.2 + _noise(start_grid.x, start_grid.y, site_seed + 1) * 0.6
	return {
		"center": _point_along_path(path, fraction),
		"width": 5 + floori(_noise(start_grid.x, start_grid.y, site_seed + 2) * 6.0),
		"height": 5 + floori(_noise(start_grid.x, start_grid.y, site_seed + 3) * 6.0),
	}

func _create_concrete_obstacles() -> void:
	var world_origin := Vector2(chunk_coord.x * CHUNK_SIZE, chunk_coord.y * CHUNK_SIZE)
	var first_grid_x := floori((world_origin.x - ROAD_SPACING) / ROAD_SPACING)
	var last_grid_x := floori((world_origin.x + CHUNK_SIZE + ROAD_SPACING) / ROAD_SPACING)
	var first_grid_y := floori((world_origin.y - ROAD_SPACING) / ROAD_SPACING)
	var last_grid_y := floori((world_origin.y + CHUNK_SIZE + ROAD_SPACING) / ROAD_SPACING)

	for grid_y in range(first_grid_y, last_grid_y + 1):
		for grid_x in range(first_grid_x, last_grid_x + 1):
			var grid_position := Vector2i(grid_x, grid_y)
			if grid_x < last_grid_x:
				_create_site_obstacles(grid_position, grid_position + Vector2i.RIGHT, true, 401, world_origin)
			if grid_y < last_grid_y:
				_create_site_obstacles(grid_position, grid_position + Vector2i.DOWN, false, 409, world_origin)

func _create_site_obstacles(start_grid: Vector2i, finish_grid: Vector2i, horizontal: bool, site_seed: int, world_origin: Vector2) -> void:
	var site := _pavement_site_data(start_grid, finish_grid, horizontal, site_seed)
	if site.is_empty():
		return
	var center: Vector2 = site["center"]
	var tile_width: int = site["width"]
	var tile_height: int = site["height"]
	var top_left := center - Vector2(tile_width, tile_height) * TILE_SIZE * 0.5
	for obstacle in _site_obstacles(start_grid, tile_width, tile_height, top_left, site_seed):
		var obstacle_position: Vector2 = obstacle["position"]
		if _is_road_tile(obstacle_position):
			continue
		if floori(obstacle_position.x / CHUNK_SIZE) != chunk_coord.x or floori(obstacle_position.y / CHUNK_SIZE) != chunk_coord.y:
			continue
		var obstacle_node: StaticBody2D
		if obstacle["type"] == "fence":
			obstacle_node = WIRE_FENCE_SCRIPT.new()
			obstacle_node.set("horizontal", obstacle["horizontal"])
		elif obstacle["type"] == "roll":
			obstacle_node = CARDBOARD_ROLL_SCRIPT.new()
		else:
			obstacle_node = WATERMELON_BOX_SCRIPT.new()
		obstacle_node.position = obstacle_position - world_origin
		add_child(obstacle_node)

func _site_obstacles(site_grid: Vector2i, tile_width: int, tile_height: int, top_left: Vector2, site_seed: int) -> Array[Dictionary]:
	var obstacles: Array[Dictionary] = []
	var entrance_x := floori(tile_width * 0.5)
	for tile_x in range(tile_width):
		if tile_x != entrance_x and _site_roll(site_grid, tile_x, 0, 503 + site_seed) < FENCE_SPAWN_CHANCE:
			obstacles.append({"type": "fence", "position": top_left + Vector2((tile_x + 0.5) * TILE_SIZE, 0.0), "horizontal": true})
		if tile_x != entrance_x and _site_roll(site_grid, tile_x, tile_height - 1, 503 + site_seed) < FENCE_SPAWN_CHANCE:
			obstacles.append({"type": "fence", "position": top_left + Vector2((tile_x + 0.5) * TILE_SIZE, tile_height * TILE_SIZE), "horizontal": true})

	for tile_y in range(1, tile_height - 1):
		if _site_roll(site_grid, 0, tile_y, 503 + site_seed) < FENCE_SPAWN_CHANCE:
			obstacles.append({"type": "fence", "position": top_left + Vector2(0.0, (tile_y + 0.5) * TILE_SIZE), "horizontal": false})
		if _site_roll(site_grid, tile_width - 1, tile_y, 503 + site_seed) < FENCE_SPAWN_CHANCE:
			obstacles.append({"type": "fence", "position": top_left + Vector2(tile_width * TILE_SIZE, (tile_y + 0.5) * TILE_SIZE), "horizontal": false})

	for tile_y in range(1, tile_height - 1):
		for tile_x in range(1, tile_width - 1):
			if tile_x == entrance_x and (tile_y == 1 or tile_y == tile_height - 2):
				continue
			if tile_x == floori(tile_width * 0.5) and tile_y == floori(tile_height * 0.5):
				continue
			if tile_x != 1 and tile_x != tile_width - 2 and tile_y != 1 and tile_y != tile_height - 2:
				continue
			if _site_roll(site_grid, tile_x, tile_y, 607 + site_seed) >= CARDBOARD_ROLL_SPAWN_CHANCE:
				continue
			var obstacle_type := "roll"
			if _site_roll(site_grid, tile_x, tile_y, 809 + site_seed) >= 0.5:
				obstacle_type = "watermelon_box"
			obstacles.append({
				"type": obstacle_type,
				"position": top_left + (Vector2(tile_x, tile_y) + Vector2.ONE * 0.5) * TILE_SIZE,
				"horizontal": false,
			})
	return obstacles

func _site_roll(site_grid: Vector2i, tile_x: int, tile_y: int, salt: int) -> float:
	return _noise(site_grid.x * 13 + tile_x, site_grid.y * 17 + tile_y, salt)

func _is_road_tile(world_position: Vector2) -> bool:
	var tile_center := Vector2(
		(floori(world_position.x / TILE_SIZE) + 0.5) * TILE_SIZE,
		(floori(world_position.y / TILE_SIZE) + 0.5) * TILE_SIZE
	)
	var approximate_grid := Vector2i(
		floori(tile_center.x / ROAD_SPACING),
		floori(tile_center.y / ROAD_SPACING)
	)
	for grid_y in range(approximate_grid.y - 2, approximate_grid.y + 3):
		for grid_x in range(approximate_grid.x - 2, approximate_grid.x + 3):
			var grid_position := Vector2i(grid_x, grid_y)
			var horizontal_path := _road_edge_points(
				_road_node(grid_position),
				_road_node(grid_position + Vector2i.RIGHT),
				true
			)
			if _path_is_within_road_tile(horizontal_path, tile_center):
				return true
			var vertical_path := _road_edge_points(
				_road_node(grid_position),
				_road_node(grid_position + Vector2i.DOWN),
				false
			)
			if _path_is_within_road_tile(vertical_path, tile_center):
				return true
	return false

func _path_is_within_road_tile(path: PackedVector2Array, tile_center: Vector2) -> bool:
	for index in range(path.size() - 1):
		var start := path[index]
		var segment := path[index + 1] - start
		var segment_length_squared := segment.length_squared()
		if segment_length_squared == 0.0:
			if tile_center.distance_to(start) <= ROAD_TILE_CLEARANCE:
				return true
			continue
		var projection := clampf((tile_center - start).dot(segment) / segment_length_squared, 0.0, 1.0)
		if tile_center.distance_to(start + segment * projection) <= ROAD_TILE_CLEARANCE:
			return true
	return false

func _point_along_path(path: PackedVector2Array, fraction: float) -> Vector2:
	var total_length := 0.0
	for index in range(path.size() - 1):
		total_length += path[index].distance_to(path[index + 1])

	var remaining_distance := total_length * fraction
	for index in range(path.size() - 1):
		var segment_length := path[index].distance_to(path[index + 1])
		if segment_length > 0.0 and remaining_distance <= segment_length:
			return path[index].lerp(path[index + 1], remaining_distance / segment_length)
		remaining_distance -= segment_length
	return path[path.size() - 1]

func _draw_pavement(center: Vector2, size: Vector2, tile_width: int, tile_height: int, grid: Vector2i, site_seed: int, world_origin: Vector2) -> void:
	var local_top_left := center - size * 0.5 - world_origin
	draw_rect(Rect2(local_top_left - Vector2.ONE * 5.0, size + Vector2.ONE * 10.0), Color(0.24, 0.25, 0.23))
	draw_rect(Rect2(local_top_left, size), Color(0.34, 0.35, 0.32))

	for tile_y in range(tile_height):
		for tile_x in range(tile_width):
			var slab_id := Vector2i(grid.x * 13 + tile_x, grid.y * 17 + tile_y)
			var slab_noise := _noise(slab_id.x, slab_id.y, site_seed + 11)
			var slab_position := local_top_left + Vector2(tile_x, tile_y) * TILE_SIZE
			var slab_color := Color(0.47, 0.48, 0.45).lerp(Color(0.5, 0.51, 0.48), slab_noise)
			draw_rect(Rect2(slab_position, Vector2(TILE_SIZE, TILE_SIZE)), slab_color)
			if slab_noise > 1.0 - CONCRETE_CRACK_CHANCE:
				var crack_variant := floori(_noise(slab_id.x, slab_id.y, site_seed + 13) * 5.0)
				_draw_crack(slab_position, crack_variant)

func _draw_crack(slab_position: Vector2, variant: int) -> void:
	for segment in _crack_segments(variant):
		for index in range(segment.size() - 1):
			var start := slab_position + segment[index] * TILE_SIZE
			var finish := slab_position + segment[index + 1] * TILE_SIZE
			draw_line(start + Vector2(1.0, -1.0), finish + Vector2(1.0, -1.0), Color(0.64, 0.65, 0.6), 1.5)
			draw_line(start, finish, Color(0.2, 0.21, 0.19), 2.5)

func _crack_segments(variant: int) -> Array[PackedVector2Array]:
	var segments: Array[PackedVector2Array] = []
	match variant:
		0:
			segments.append(PackedVector2Array([Vector2(0.16, 0.12), Vector2(0.34, 0.3), Vector2(0.28, 0.49), Vector2(0.52, 0.63), Vector2(0.76, 0.86)]))
			segments.append(PackedVector2Array([Vector2(0.34, 0.3), Vector2(0.53, 0.18), Vector2(0.74, 0.15)]))
			segments.append(PackedVector2Array([Vector2(0.28, 0.49), Vector2(0.12, 0.65), Vector2(0.1, 0.84)]))
			segments.append(PackedVector2Array([Vector2(0.52, 0.63), Vector2(0.68, 0.54), Vector2(0.88, 0.59)]))
		1:
			segments.append(PackedVector2Array([Vector2(0.82, 0.12), Vector2(0.61, 0.31), Vector2(0.66, 0.48), Vector2(0.43, 0.58), Vector2(0.25, 0.86)]))
			segments.append(PackedVector2Array([Vector2(0.61, 0.31), Vector2(0.43, 0.18), Vector2(0.22, 0.14)]))
			segments.append(PackedVector2Array([Vector2(0.66, 0.48), Vector2(0.82, 0.56), Vector2(0.91, 0.74)]))
			segments.append(PackedVector2Array([Vector2(0.43, 0.58), Vector2(0.24, 0.49), Vector2(0.1, 0.55)]))
		2:
			segments.append(PackedVector2Array([Vector2(0.12, 0.52), Vector2(0.32, 0.42), Vector2(0.48, 0.57), Vector2(0.68, 0.37), Vector2(0.88, 0.3)]))
			segments.append(PackedVector2Array([Vector2(0.48, 0.57), Vector2(0.52, 0.76), Vector2(0.7, 0.89)]))
			segments.append(PackedVector2Array([Vector2(0.68, 0.37), Vector2(0.62, 0.18), Vector2(0.74, 0.09)]))
			segments.append(PackedVector2Array([Vector2(0.32, 0.42), Vector2(0.28, 0.23), Vector2(0.12, 0.16)]))
		3:
			segments.append(PackedVector2Array([Vector2(0.18, 0.86), Vector2(0.33, 0.66), Vector2(0.28, 0.48), Vector2(0.5, 0.4), Vector2(0.66, 0.24), Vector2(0.86, 0.12)]))
			segments.append(PackedVector2Array([Vector2(0.33, 0.66), Vector2(0.16, 0.55), Vector2(0.08, 0.37)]))
			segments.append(PackedVector2Array([Vector2(0.5, 0.4), Vector2(0.68, 0.53), Vector2(0.88, 0.56)]))
			segments.append(PackedVector2Array([Vector2(0.66, 0.24), Vector2(0.62, 0.1), Vector2(0.47, 0.07)]))
		_:
			segments.append(PackedVector2Array([Vector2(0.1, 0.2), Vector2(0.29, 0.34), Vector2(0.47, 0.25), Vector2(0.61, 0.49), Vector2(0.82, 0.43), Vector2(0.91, 0.72)]))
			segments.append(PackedVector2Array([Vector2(0.29, 0.34), Vector2(0.22, 0.53), Vector2(0.1, 0.67)]))
			segments.append(PackedVector2Array([Vector2(0.47, 0.25), Vector2(0.55, 0.12), Vector2(0.74, 0.08)]))
			segments.append(PackedVector2Array([Vector2(0.61, 0.49), Vector2(0.52, 0.7), Vector2(0.39, 0.84)]))
	return segments

func _road_node(grid: Vector2i) -> Vector2:
	var offset_x := (floori(_noise(grid.x, grid.y, 307) * 30.0) - 15) * TILE_SIZE
	var offset_y := (floori(_noise(grid.x, grid.y, 311) * 30.0) - 15) * TILE_SIZE
	return Vector2(grid.x * ROAD_SPACING + offset_x, grid.y * ROAD_SPACING + offset_y)

func _noise(x: int, y: int, salt: int) -> float:
	var value := hash(Vector4i(x, y, salt, world_seed))
	return float(value & 0x7fffffff) / 2147483647.0
