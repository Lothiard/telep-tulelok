extends Node2D
class_name WeaponBase

const NO_TARGET_RETRY_DELAY := 0.15

var _cooldown_remaining := 0.0
var _reserved_target: Node2D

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

func get_reserved_target() -> Node2D:
	if not is_instance_valid(_reserved_target):
		_reserved_target = null
	return _reserved_target

func clear_reserved_target() -> void:
	_reserved_target = null

func attack(target: Node2D) -> void:
	if not is_instance_valid(target):
		return
	_reserved_target = target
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

func set_facing(face_left: bool) -> void:
	scale = Vector2(-1.0 if face_left else 1.0, 1.0)

func _perform_attack(_target: Node2D) -> void:
	push_error("%s must implement _perform_attack()." % get_script().resource_path)

func _reset_attack() -> void:
	pass
