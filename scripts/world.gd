extends Node2D

const WORLD_CHUNK = preload("res://scripts/world_chunk.gd")

@onready var player: Node2D = get_node("../Player")
var _chunks: Dictionary[Vector2i, Node2D] = {}
var world_seed := 1
var _seed_rng := RandomNumberGenerator.new()
var _last_center_chunk := Vector2i(2147483647, 2147483647)
var _last_view_size := Vector2.ZERO

func _ready() -> void:
	_seed_rng.randomize()
	world_seed = _seed_rng.randi_range(1, 2147483647)

func randomize_world() -> void:
	_seed_rng.randomize()
	world_seed = _seed_rng.randi_range(1, 2147483647)
	for chunk in _chunks.values():
		if is_instance_valid(chunk):
			chunk.queue_free()
	_chunks.clear()
	_last_center_chunk = Vector2i(2147483647, 2147483647)
	_last_view_size = Vector2(-1.0, -1.0)

func _process(_delta: float) -> void:
	var view_size := get_viewport().get_visible_rect().size
	var player_position := player.global_position
	var center_chunk := Vector2i(
		floori(player_position.x / WORLD_CHUNK.CHUNK_SIZE),
		floori(player_position.y / WORLD_CHUNK.CHUNK_SIZE)
	)
	if center_chunk == _last_center_chunk and view_size == _last_view_size:
		return

	_last_center_chunk = center_chunk
	_last_view_size = view_size
	_update_loaded_chunks(player_position, view_size)

func _update_loaded_chunks(player_position: Vector2, view_size: Vector2) -> void:
	var margin := Vector2.ONE * WORLD_CHUNK.CHUNK_SIZE
	var visible_half_size := view_size * 0.5 + margin
	var min_chunk := Vector2i(
		floori((player_position.x - visible_half_size.x) / WORLD_CHUNK.CHUNK_SIZE),
		floori((player_position.y - visible_half_size.y) / WORLD_CHUNK.CHUNK_SIZE)
	)
	var max_chunk := Vector2i(
		floori((player_position.x + visible_half_size.x) / WORLD_CHUNK.CHUNK_SIZE),
		floori((player_position.y + visible_half_size.y) / WORLD_CHUNK.CHUNK_SIZE)
	)

	for chunk_y in range(min_chunk.y, max_chunk.y + 1):
		for chunk_x in range(min_chunk.x, max_chunk.x + 1):
			var coordinate := Vector2i(chunk_x, chunk_y)
			if _chunks.has(coordinate):
				continue
			var chunk := Node2D.new()
			chunk.set_script(WORLD_CHUNK)
			chunk.set("chunk_coord", coordinate)
			chunk.set("world_seed", world_seed)
			chunk.position = Vector2(coordinate.x, coordinate.y) * WORLD_CHUNK.CHUNK_SIZE
			add_child(chunk)
			_chunks[coordinate] = chunk

	for coordinate in _chunks.keys():
		if coordinate.x < min_chunk.x or coordinate.x > max_chunk.x or coordinate.y < min_chunk.y or coordinate.y > max_chunk.y:
			_chunks[coordinate].queue_free()
			_chunks.erase(coordinate)
