extends Node2D
class_name WeaponBase

const NO_TARGET_RETRY_DELAY := 0.15

var _cooldown_remaining := 0.0
var _reserved_target: Node2D
var _aim_direction := Vector2.RIGHT

func get_attack_radius() -> float:
	push_error("%s must implement get_attack_radius()." % get_script().resource_path)
	return 0.0

func get_attack_cooldown() -> float:
	push_error("%s must implement get_attack_cooldown()." % get_script().resource_path)
	return 0.0

func update_cooldown(delta: float) -> void:
	_cooldown_remaining = maxf(_cooldown_remaining - delta, 0.0)

func is_attack_ready() -> bool:
	return _cooldown_remaining <= 0.0

func requires_target() -> bool:
	return true

func get_reserved_target() -> Node2D:
	if not is_instance_valid(_reserved_target):
		_reserved_target = null
	return _reserved_target

func clear_reserved_target() -> void:
	_reserved_target = null

func attack(target: Node2D = null) -> void:
	if requires_target() and not is_instance_valid(target):
		return
	_reserved_target = target if is_instance_valid(target) else null
	_cooldown_remaining = get_attack_cooldown()
	_perform_attack(target)

func retry_without_target() -> void:
	_cooldown_remaining = NO_TARGET_RETRY_DELAY

func reset_weapon() -> void:
	_cooldown_remaining = 0.0
	_reserved_target = null
	cancel_active_attack()

func cancel_active_attack() -> void:
	_reset_attack()

func preserves_slot_position() -> bool:
	return false

func set_facing(_face_left: bool) -> void:
	pass

func set_aim_direction(direction: Vector2) -> void:
	if direction.length_squared() <= 0.0:
		return
	_aim_direction = direction.normalized()
	_on_aim_direction_changed()

func damage_enemies_along_segment(
	segment_start: Vector2,
	segment_end: Vector2,
	hit_radius: float,
	hit_enemy_ids: Dictionary,
	damage_amount: float = 1.0,
	knockback: Vector2 = Vector2.ZERO
) -> void:
	for enemy in get_tree().get_nodes_in_group("mobs"):
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var target := enemy as Node2D
		var target_id := target.get_instance_id()
		if hit_enemy_ids.has(target_id):
			continue
		if _distance_to_segment(target.global_position, segment_start, segment_end) > hit_radius:
			continue
		hit_enemy_ids[target_id] = true
		if not target.has_method("take_damage"):
			continue
		if knockback.length_squared() > 0.0:
			target.call("take_damage", damage_amount, knockback)
		else:
			target.call("take_damage", damage_amount)

func _on_aim_direction_changed() -> void:
	pass

func _distance_to_segment(point: Vector2, segment_start: Vector2, segment_end: Vector2) -> float:
	var segment := segment_end - segment_start
	var segment_length_squared := segment.length_squared()
	if segment_length_squared == 0.0:
		return point.distance_to(segment_start)
	var projection := clampf((point - segment_start).dot(segment) / segment_length_squared, 0.0, 1.0)
	return point.distance_to(segment_start + segment * projection)

func _perform_attack(_target: Node2D) -> void:
	push_error("%s must implement _perform_attack()." % get_script().resource_path)

func _reset_attack() -> void:
	pass
