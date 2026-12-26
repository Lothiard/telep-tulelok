extends Node2D

const KITCHEN_KNIFE_ART := preload("res://scripts/kitchen_knife_art.gd")
const PROJECTILE_SPEED := 850.0
const HIT_RADIUS := 18.0
const DAMAGE := 1
const MAX_ENEMIES_HIT := 2

var _target: Node2D
var _direction := Vector2.RIGHT
var _hit_enemy_ids: Dictionary = {}
var _hit_count := 0

func launch(target: Node2D) -> void:
	_target = target
	if is_instance_valid(_target):
		var target_direction := global_position.direction_to(_target.global_position)
		if not target_direction.is_zero_approx():
			_direction = target_direction

func _process(delta: float) -> void:
	if _hit_count == 0:
		if not is_instance_valid(_target):
			queue_free()
			return
		var target_direction := global_position.direction_to(_target.global_position)
		if not target_direction.is_zero_approx():
			_direction = target_direction
	rotation = _direction.angle()
	var segment_start := global_position
	var segment_end := segment_start + _direction * PROJECTILE_SPEED * delta
	if _hit_enemies_along_segment(segment_start, segment_end):
		return
	global_position = segment_end
	var screen_position := get_global_transform_with_canvas() * Vector2.ZERO
	if not get_viewport_rect().has_point(screen_position):
		queue_free()

func _hit_enemies_along_segment(segment_start: Vector2, segment_end: Vector2) -> bool:
	var segment := segment_end - segment_start
	var segment_length_squared := segment.length_squared()
	if segment_length_squared <= 0.0:
		return false
	while _hit_count < MAX_ENEMIES_HIT:
		var closest_enemy: Node2D
		var closest_progress := INF
		for candidate in get_tree().get_nodes_in_group("mobs"):
			if not is_instance_valid(candidate) or not candidate is Node2D:
				continue
			var enemy := candidate as Node2D
			var enemy_id := enemy.get_instance_id()
			if _hit_enemy_ids.has(enemy_id) or not enemy.has_method("take_damage"):
				continue
			var progress := clampf((enemy.global_position - segment_start).dot(segment) / segment_length_squared, 0.0, 1.0)
			var nearest_point := segment_start + segment * progress
			if enemy.global_position.distance_to(nearest_point) > HIT_RADIUS or progress >= closest_progress:
				continue
			closest_enemy = enemy
			closest_progress = progress
		if not is_instance_valid(closest_enemy):
			return false
		_hit_enemy_ids[closest_enemy.get_instance_id()] = true
		closest_enemy.call("take_damage", DAMAGE)
		_hit_count += 1
		if _hit_count >= MAX_ENEMIES_HIT:
			global_position = segment_start + segment * closest_progress
			queue_free()
			return true
	return false

func _draw() -> void:
	KITCHEN_KNIFE_ART.draw_knife(self, Vector2.ZERO, 1.0)
