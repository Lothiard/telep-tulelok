extends "res://scripts/weapon_base.gd"
class_name MetalPipeWeapon

enum State { IDLE, APPROACH, SWING, IMPACT, RETURN }

const PIPE_LENGTH := 96.0
const PIPE_STRAIGHT_LENGTH := 82.0
const PIPE_BEND_LENGTH := 28.0
const HIT_RADIUS := 11.0
const ATTACK_RADIUS := 170.0 * 4.0 / 3.0
const ATTACK_COOLDOWN := 7.8
const SWING_HALF_ARC := 2.0
const APPROACH_DISTANCE := 40.0
const APPROACH_DURATION := 0.12
const LUNGE_SPEED := 1800.0
const TARGET_FOLLOW_SPEED := 1600.0
const SWING_DURATION := 0.18
const IMPACT_HOLD_DURATION := 0.07
const RETURN_DURATION := 0.24
const KNOCKBACK_SPEED := 2500.0

var _state := State.IDLE
var _elapsed := 0.0
var _home_position := Vector2.ZERO
var _home_rotation := 0.0
var _return_start_rotation := 0.0
var _return_start_position := Vector2.ZERO
var _approach_start_rotation := 0.0
var _aim_angle := 0.0
var _horizontal_aim_direction := 1.0
var _swing_direction := Vector2.RIGHT
var _hit_enemy_ids: Dictionary = {}
var _locked_target: Node2D

func _ready() -> void:
	z_as_relative = false
	z_index = 2
	scale = Vector2(0.75, 0.75)

func get_attack_radius() -> float:
	return ATTACK_RADIUS

func get_attack_cooldown() -> float:
	return ATTACK_COOLDOWN

func preserves_slot_position() -> bool:
	return _state != State.IDLE

func _on_aim_direction_changed() -> void:
	if _aim_direction.x < 0.0:
		_horizontal_aim_direction = -1.0
	elif _aim_direction.x > 0.0:
		_horizontal_aim_direction = 1.0
	if _state == State.IDLE:
		rotation = _local_aim_angle()

func _perform_attack(target: Node2D) -> void:
	if _state != State.IDLE or not is_instance_valid(target):
		return
	_home_position = position
	_home_rotation = _local_aim_angle()
	_locked_target = target
	var parent_node := get_parent() as Node2D
	_swing_direction = parent_node.global_position.direction_to(target.global_position)
	_aim_angle = _swing_direction.angle() - parent_node.global_rotation
	_approach_start_rotation = rotation
	_elapsed = 0.0
	_hit_enemy_ids.clear()
	_state = State.APPROACH

func _reset_attack() -> void:
	_state = State.IDLE
	_elapsed = 0.0
	_hit_enemy_ids.clear()
	_locked_target = null
	position = _home_position
	rotation = _local_aim_angle()

func _process(delta: float) -> void:
	match _state:
		State.APPROACH:
			_process_approach(delta)
		State.SWING:
			_process_swing(delta)
		State.IMPACT:
			_process_impact(delta)
		State.RETURN:
			_process_return(delta)

func _process_approach(delta: float) -> void:
	if not is_instance_valid(_locked_target):
		_begin_return()
		return
	_elapsed += delta
	_update_aim_angle()
	position = position.move_toward(_target_follow_position(), LUNGE_SPEED * delta)
	var progress := clampf(_elapsed / APPROACH_DURATION, 0.0, 1.0)
	rotation = lerp_angle(_approach_start_rotation, _aim_angle - SWING_HALF_ARC, progress)
	if progress >= 1.0:
		rotation = _aim_angle - SWING_HALF_ARC
		_state = State.SWING
		_elapsed = 0.0

func _process_swing(delta: float) -> void:
	_elapsed += delta
	if is_instance_valid(_locked_target):
		_update_aim_angle()
		position = position.move_toward(_target_follow_position(), TARGET_FOLLOW_SPEED * delta)
	var progress := clampf(_elapsed / SWING_DURATION, 0.0, 1.0)
	rotation = _aim_angle + lerpf(-SWING_HALF_ARC, SWING_HALF_ARC, progress)
	_damage_enemies_along_swing()
	if progress >= 1.0:
		_state = State.IMPACT
		_elapsed = 0.0

func _process_impact(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= IMPACT_HOLD_DURATION:
		_begin_return()

func _process_return(delta: float) -> void:
	_elapsed += delta
	var progress := clampf(_elapsed / RETURN_DURATION, 0.0, 1.0)
	position = _return_start_position.lerp(_home_position, progress)
	rotation = lerp_angle(_return_start_rotation, _home_rotation, progress)
	if progress >= 1.0:
		position = _home_position
		rotation = _home_rotation
		_hit_enemy_ids.clear()
		_locked_target = null
		_state = State.IDLE

func _target_follow_position() -> Vector2:
	var parent_node := get_parent() as Node2D
	var direction := parent_node.global_position.direction_to(_locked_target.global_position)
	var desired_world_position := _locked_target.global_position - direction * APPROACH_DISTANCE
	return parent_node.to_local(desired_world_position)

func _update_aim_angle() -> void:
	if not is_instance_valid(_locked_target):
		return
	var parent_node := get_parent() as Node2D
	_swing_direction = parent_node.global_position.direction_to(_locked_target.global_position)
	_aim_angle = _swing_direction.angle() - parent_node.global_rotation

func _begin_return() -> void:
	_state = State.RETURN
	_elapsed = 0.0
	_return_start_position = position
	_return_start_rotation = rotation

func _damage_enemies_along_swing() -> void:
	var segment_start := global_position
	var bend_start := to_global(Vector2(PIPE_STRAIGHT_LENGTH, 0.0))
	var bend_turn := to_global(Vector2(PIPE_LENGTH, -12.0))
	var bend_end := to_global(Vector2(PIPE_LENGTH, -PIPE_BEND_LENGTH))
	damage_enemies_along_segment(
		segment_start,
		bend_start,
		HIT_RADIUS,
		_hit_enemy_ids,
		1,
		_swing_direction * KNOCKBACK_SPEED
	)
	damage_enemies_along_segment(
		bend_start,
		bend_turn,
		HIT_RADIUS,
		_hit_enemy_ids,
		1,
		_swing_direction * KNOCKBACK_SPEED
	)
	damage_enemies_along_segment(
		bend_turn,
		bend_end,
		HIT_RADIUS,
		_hit_enemy_ids,
		1,
		_swing_direction * KNOCKBACK_SPEED
	)

func _local_aim_angle() -> float:
	var parent_node := get_parent() as Node2D
	return Vector2(_horizontal_aim_direction, 0.0).rotated(-parent_node.global_rotation).angle()

func _draw() -> void:
	draw_rect(Rect2(89.0, -27.0, 14.0, 29.0), Color(0.13, 0.13, 0.12))
	draw_rect(Rect2(91.0, -25.0, 10.0, 25.0), Color(0.45, 0.48, 0.48))
	draw_rect(Rect2(92.0, -23.0, 3.0, 20.0), Color(0.76, 0.79, 0.78))
	draw_rect(Rect2(87.0, -30.0, 18.0, 5.0), Color(0.22, 0.24, 0.24))
	draw_rect(Rect2(92.0, -29.0, 8.0, 2.0), Color(0.08, 0.09, 0.09))
	draw_rect(Rect2(80.0, -7.0, 18.0, 15.0), Color(0.35, 0.38, 0.38))
	draw_rect(Rect2(-4.0, -7.0, 110.0, 14.0), Color(0.13, 0.13, 0.12))
	draw_rect(Rect2(-2.0, -5.0, 106.0, 10.0), Color(0.45, 0.48, 0.48))
	draw_rect(Rect2(1.0, -4.0, 76.0, 2.0), Color(0.76, 0.79, 0.78))
	draw_rect(Rect2(1.0, 2.0, 80.0, 2.0), Color(0.29, 0.31, 0.31))
	draw_rect(Rect2(22.0, -4.0, 7.0, 2.0), Color(0.52, 0.25, 0.13))
	draw_rect(Rect2(25.0, -2.0, 4.0, 2.0), Color(0.63, 0.32, 0.16))
	draw_rect(Rect2(57.0, 2.0, 8.0, 2.0), Color(0.49, 0.23, 0.12))
	draw_rect(Rect2(61.0, 0.0, 4.0, 2.0), Color(0.62, 0.31, 0.15))
