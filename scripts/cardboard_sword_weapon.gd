extends "res://scripts/weapon_base.gd"
class_name CardboardSwordWeapon

enum State { IDLE, APPROACH, SWING, IMPACT, FOLLOW_THROUGH, RETURN }

const TUBE_LENGTH := 72.0
const HIT_RADIUS := 16.0
const SWING_HALF_ARC := 1.2
const STRIKE_END_OFFSET := -0.5
const FOLLOW_THROUGH_END_OFFSET := -1.2
const APPROACH_DISTANCE := 40.0
const APPROACH_DURATION := 0.12
const RETURN_DURATION := 0.14
const LUNGE_SPEED := 1800.0
const TARGET_FOLLOW_SPEED := 1600.0
const STRIKE_DURATION := 0.14
const IMPACT_HOLD_DURATION := 0.07
const FOLLOW_THROUGH_DURATION := 0.14
const ATTACK_RADIUS := 170.0
const ATTACK_COOLDOWN := 1.5

var _state := State.IDLE
var _locked_target: Node2D
var _hit_enemy_ids: Dictionary = {}
var _home_position := Vector2.ZERO
var _return_start_position := Vector2.ZERO
var _return_start_rotation := 0.0
var _approach_start_rotation := 0.0
var _aim_angle := 0.0
var _elapsed := 0.0
var _locked_target_was_hit := false

func _ready() -> void:
	z_as_relative = false
	z_index = 2

func get_attack_radius() -> float:
	return ATTACK_RADIUS

func get_attack_cooldown() -> float:
	return ATTACK_COOLDOWN

func preserves_slot_position() -> bool:
	return is_swinging()

func set_facing(face_left: bool) -> void:
	var facing_scale_x := -1.0 if face_left and not is_swinging() else 1.0
	scale = Vector2(facing_scale_x, 1.0)

func _perform_attack(target: Node2D) -> void:
	swing(target)

func _reset_attack() -> void:
	cancel_swing()

func swing(target: Node2D) -> void:
	if _state != State.IDLE or not is_instance_valid(target):
		return
	_home_position = position
	_locked_target = target
	_hit_enemy_ids.clear()
	_locked_target_was_hit = false
	_elapsed = 0.0
	_approach_start_rotation = rotation
	_state = State.APPROACH
	_update_aim_angle()

func cancel_swing() -> void:
	_state = State.IDLE
	_locked_target = null
	_hit_enemy_ids.clear()
	_locked_target_was_hit = false
	_elapsed = 0.0
	position = _home_position
	rotation = 0.0

func is_swinging() -> bool:
	return _state != State.IDLE

func _process(delta: float) -> void:
	match _state:
		State.APPROACH:
			_process_approach(delta)
		State.SWING:
			_process_swing(delta)
		State.IMPACT:
			_process_impact(delta)
		State.FOLLOW_THROUGH:
			_process_follow_through(delta)
		State.RETURN:
			_process_return(delta)

func _process_approach(delta: float) -> void:
	if not is_instance_valid(_locked_target):
		_begin_return()
		return
	_elapsed += delta
	_update_aim_angle()
	var target_position := _target_follow_position()
	position = position.move_toward(target_position, LUNGE_SPEED * delta)
	var progress := clampf(_elapsed / APPROACH_DURATION, 0.0, 1.0)
	rotation = lerp_angle(_approach_start_rotation, _aim_angle + SWING_HALF_ARC, progress)
	if progress >= 1.0:
		_state = State.SWING
		_elapsed = 0.0

func _process_swing(delta: float) -> void:
	_elapsed += delta
	if is_instance_valid(_locked_target):
		_update_aim_angle()
		position = position.move_toward(_target_follow_position(), TARGET_FOLLOW_SPEED * delta)
	var progress := clampf(_elapsed / STRIKE_DURATION, 0.0, 1.0)
	rotation = _aim_angle + lerpf(SWING_HALF_ARC, STRIKE_END_OFFSET, progress)
	_damage_enemies_along_swing()
	if progress >= 1.0:
		_damage_locked_target()
		_state = State.IMPACT
		_elapsed = 0.0

func _process_impact(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= IMPACT_HOLD_DURATION:
		_state = State.FOLLOW_THROUGH
		_elapsed = 0.0

func _process_follow_through(delta: float) -> void:
	_elapsed += delta
	if is_instance_valid(_locked_target):
		_update_aim_angle()
		position = position.move_toward(_target_follow_position(), TARGET_FOLLOW_SPEED * delta)
	var progress := clampf(_elapsed / FOLLOW_THROUGH_DURATION, 0.0, 1.0)
	rotation = _aim_angle + lerpf(STRIKE_END_OFFSET, FOLLOW_THROUGH_END_OFFSET, progress)
	_damage_enemies_along_swing()
	if progress >= 1.0:
		_begin_return()

func _process_return(delta: float) -> void:
	_elapsed += delta
	var progress := clampf(_elapsed / RETURN_DURATION, 0.0, 1.0)
	position = _return_start_position.lerp(_home_position, progress)
	rotation = lerp_angle(_return_start_rotation, 0.0, progress)
	if progress >= 1.0:
		position = _home_position
		rotation = 0.0
		_locked_target = null
		_hit_enemy_ids.clear()
		_locked_target_was_hit = false
		_state = State.IDLE

func _update_aim_angle() -> void:
	if not is_instance_valid(_locked_target):
		return
	var parent_node := get_parent() as Node2D
	var direction := parent_node.global_position.direction_to(_locked_target.global_position)
	_aim_angle = direction.angle() - parent_node.global_rotation

func _target_follow_position() -> Vector2:
	var parent_node := get_parent() as Node2D
	var direction := parent_node.global_position.direction_to(_locked_target.global_position)
	var desired_world_position := _locked_target.global_position - direction * APPROACH_DISTANCE
	return parent_node.to_local(desired_world_position)

func _damage_enemies_along_swing() -> void:
	var segment_start := global_position
	var segment_end := to_global(Vector2(TUBE_LENGTH, 0.0))
	for enemy in get_tree().get_nodes_in_group("mobs"):
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var target := enemy as Node2D
		var target_id := target.get_instance_id()
		if _hit_enemy_ids.has(target_id):
			continue
		if _distance_to_segment(target.global_position, segment_start, segment_end) > HIT_RADIUS:
			continue
		_hit_enemy_ids[target_id] = true
		if target.has_method("take_damage"):
			target.call("take_damage", 1)

func _damage_locked_target() -> void:
	if _locked_target_was_hit:
		return
	_locked_target_was_hit = true
	if not is_instance_valid(_locked_target):
		return
	var target_id := _locked_target.get_instance_id()
	if _hit_enemy_ids.has(target_id):
		return
	_hit_enemy_ids[target_id] = true
	if _locked_target.has_method("take_damage"):
		_locked_target.call("take_damage", 1)

func _begin_return() -> void:
	_state = State.RETURN
	_elapsed = 0.0
	_return_start_position = position
	_return_start_rotation = rotation

func _distance_to_segment(point: Vector2, segment_start: Vector2, segment_end: Vector2) -> float:
	var segment := segment_end - segment_start
	var segment_length_squared := segment.length_squared()
	if segment_length_squared == 0.0:
		return point.distance_to(segment_start)
	var projection := clampf((point - segment_start).dot(segment) / segment_length_squared, 0.0, 1.0)
	return point.distance_to(segment_start + segment * projection)

func _draw() -> void:
	draw_rect(Rect2(-2.0, -10.0, 77.0, 20.0), Color(0.18, 0.13, 0.08))
	draw_rect(Rect2(1.0, -8.0, 70.0, 16.0), Color(0.69, 0.43, 0.2))
	draw_rect(Rect2(3.0, -6.0, 64.0, 5.0), Color(0.86, 0.62, 0.34))
	draw_rect(Rect2(3.0, 3.0, 64.0, 4.0), Color(0.48, 0.29, 0.14))
	draw_rect(Rect2(16.0, -8.0, 4.0, 16.0), Color(0.48, 0.29, 0.14))
	draw_rect(Rect2(49.0, -8.0, 4.0, 16.0), Color(0.48, 0.29, 0.14))
	draw_rect(Rect2(68.0, -6.0, 5.0, 12.0), Color(0.35, 0.23, 0.13))
