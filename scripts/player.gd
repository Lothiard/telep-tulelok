extends Area2D
signal hit
signal health_changed(current_health: int, maximum_health: int)

const POCKET_KNIFE_WEAPON = preload("res://scripts/pocket_knife_weapon.gd")
const KITCHEN_KNIFE_WEAPON = preload("res://scripts/kitchen_knife_weapon.gd")
const CARDBOARD_SWORD_WEAPON = preload("res://scripts/cardboard_sword_weapon.gd")
const METAL_PIPE_WEAPON = preload("res://scripts/metal_pipe_weapon.gd")
const WEAPON_KNIFE := "knife"
const WEAPON_KITCHEN_KNIFE := "kitchen_knife"
const WEAPON_CARDBOARD_SWORD := "cardboard_sword"
const WEAPON_METAL_PIPE := "metal_pipe"
const WEAPON_SLOT_POSITIONS := [
	Vector2(-26.0, -14.0),
	Vector2(-50.0, 0.0),
	Vector2(-26.0, 30.0),
	Vector2(26.0, -14.0),
	Vector2(50.0, 0.0),
	Vector2(26.0, 30.0),
]

@export var speed = 400
@export var max_health := 5
var health := 5
var is_alive := false
var _invulnerability_time := 0.0
var _movement_velocity := Vector2.ZERO
var _facing_direction := Vector2.RIGHT
var _equipped_weapon_types: Array[String] = ["", "", "", WEAPON_KNIFE, "", ""]
var _weapons: Array[WeaponBase] = []
var _weapon_types_by_slot: Array[String] = []

func _ready():
	health = max_health
	_weapons.resize(6)
	_weapon_types_by_slot.resize(6)
	_weapons[3] = $KnifeHeld as WeaponBase
	_weapon_types_by_slot[3] = WEAPON_KNIFE
	set_equipped_weapons(_equipped_weapon_types)
	add_to_group("player")
	hide()

func _process(delta):
	if not is_alive:
		return

	if _invulnerability_time > 0.0:
		_invulnerability_time = maxf(_invulnerability_time - delta, 0.0)
		$walk_animation.modulate.a = 0.35 if fmod(_invulnerability_time, 0.2) > 0.1 else 1.0
	else:
		$walk_animation.modulate.a = 1.0

	## movement
	var velocity = Vector2.ZERO
	if Input.is_action_pressed("move_right"):
		velocity.x += 1
		$walk_animation.flip_h = false
	if Input.is_action_pressed("move_down"):
		velocity.y += 1
	if Input.is_action_pressed("move_left"):
		velocity.x -= 1
		$walk_animation.flip_h = true
	if Input.is_action_pressed("move_up"):
		velocity.y -= 1
	
	if velocity.length_squared() > 0.0:
		_facing_direction = velocity.normalized()
		velocity = _facing_direction * speed
		$walk_animation.play()
	else:
		$walk_animation.stop()
	_movement_velocity = velocity
	_update_weapon_poses()

	var targets: Array[Node2D] = []
	var targeting_radius := 0.0
	for weapon in _weapons:
		if not is_instance_valid(weapon):
			continue
		weapon.update_cooldown(delta)
		targeting_radius = maxf(targeting_radius, weapon.get_attack_radius())
	for enemy in get_tree().get_nodes_in_group("mobs"):
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var target := enemy as Node2D
		if global_position.distance_to(target.global_position) <= targeting_radius:
			targets.append(target)
	var target_use_counts: Array[int] = []
	target_use_counts.resize(targets.size())
	for weapon in _weapons:
		if not is_instance_valid(weapon):
			continue
		var reserved_target := weapon.get_reserved_target()
		if not is_instance_valid(reserved_target):
			continue
		var reserved_index := targets.find(reserved_target)
		if reserved_index >= 0 and global_position.distance_to(reserved_target.global_position) <= weapon.get_attack_radius():
			target_use_counts[reserved_index] += 1
	for weapon in _weapons:
		if not is_instance_valid(weapon) or not weapon.is_attack_ready():
			continue
		if not weapon.requires_target():
			weapon.attack()
			continue
		var radius := weapon.get_attack_radius()
		var reserved_target := weapon.get_reserved_target()
		if not is_instance_valid(reserved_target):
			reserved_target = null
		var previous_target_index := targets.find(reserved_target)
		if previous_target_index >= 0 and global_position.distance_to(reserved_target.global_position) <= radius:
			target_use_counts[previous_target_index] = maxi(target_use_counts[previous_target_index] - 1, 0)
		weapon.clear_reserved_target()

		var target := _find_target_for_weapon(weapon, targets, target_use_counts)
		if not is_instance_valid(target):
			weapon.retry_without_target()
			continue
		weapon.attack(target)
		var target_index := targets.find(target)
		target_use_counts[target_index] += 1

func _physics_process(delta: float) -> void:
	if not is_alive or _movement_velocity.is_zero_approx():
		return
	var motion := _movement_velocity * delta
	var horizontal_destination := global_position + Vector2(motion.x, 0.0)
	if _can_move_to(horizontal_destination):
		global_position = horizontal_destination
	var vertical_destination := global_position + Vector2(0.0, motion.y)
	if _can_move_to(vertical_destination):
		global_position = vertical_destination

func _can_move_to(destination: Vector2) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = $CollisionShape2D.shape
	var shape_transform: Transform2D = $CollisionShape2D.global_transform
	shape_transform.origin += destination - global_position
	query.transform = shape_transform
	query.collision_mask = 2
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.exclude = [get_rid()]
	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()

func _find_target_for_weapon(weapon: WeaponBase, targets: Array[Node2D], target_use_counts: Array[int]) -> Node2D:
	var radius := weapon.get_attack_radius()
	var least_used := 2147483647
	for target_index in range(targets.size()):
		if not is_instance_valid(targets[target_index]):
			continue
		if global_position.distance_to(targets[target_index].global_position) > radius:
			continue
		least_used = mini(least_used, target_use_counts[target_index])
	if least_used == 2147483647:
		return null

	var closest_target: Node2D
	var closest_distance := INF
	for target_index in range(targets.size()):
		var target := targets[target_index]
		if not is_instance_valid(target) or target_use_counts[target_index] != least_used:
			continue
		var distance := global_position.distance_to(target.global_position)
		if distance <= radius and distance < closest_distance:
			closest_target = target
			closest_distance = distance
	return closest_target

func _on_body_entered(_body: Node2D) -> void:
	if not is_alive or _invulnerability_time > 0.0:
		return
	health -= 1
	_invulnerability_time = 0.8
	health_changed.emit(health, max_health)
	if health <= 0:
		is_alive = false
		_cancel_weapon_attacks()
		hide()
		$CollisionShape2D.set_deferred("disabled", true)
		get_tree().current_scene.call("drop_banknote", global_position)
		hit.emit()

func start(pos):
	position = pos
	health = max_health
	is_alive = true
	_movement_velocity = Vector2.ZERO
	for weapon in _weapons:
		if is_instance_valid(weapon):
			weapon.reset_weapon()
	_invulnerability_time = 0.0
	$walk_animation.modulate = Color.WHITE
	show()
	$CollisionShape2D.disabled = false
	health_changed.emit(health, max_health)
	_update_weapon_visuals()

func set_equipped_weapons(slot_weapon_types: Array[String]) -> void:
	if slot_weapon_types.size() != 6:
		push_error("The player must have exactly six weapon slots.")
		return
	for weapon_type in slot_weapon_types:
		if not weapon_type.is_empty() and _get_weapon_script(weapon_type) == null:
			push_error("The player received an unsupported weapon type: %s" % weapon_type)
			return
	_equipped_weapon_types = slot_weapon_types.duplicate()
	_update_weapon_visuals()

func _get_weapon_script(weapon_type: String) -> Script:
	match weapon_type:
		WEAPON_KNIFE:
			return POCKET_KNIFE_WEAPON
		WEAPON_KITCHEN_KNIFE:
			return KITCHEN_KNIFE_WEAPON
		WEAPON_CARDBOARD_SWORD:
			return CARDBOARD_SWORD_WEAPON
		WEAPON_METAL_PIPE:
			return METAL_PIPE_WEAPON
	return null

func _update_weapon_visuals() -> void:
	if _weapons.size() != 6:
		return
	for slot_index in range(6):
		var weapon_type := _equipped_weapon_types[slot_index]
		if weapon_type.is_empty():
			if is_instance_valid(_weapons[slot_index]):
				_weapons[slot_index].reset_weapon()
				_weapons[slot_index].hide()
				_weapons[slot_index].queue_free()
				_weapons[slot_index] = null
			_weapon_types_by_slot[slot_index] = ""
			continue
		if _weapon_types_by_slot[slot_index] != weapon_type or not is_instance_valid(_weapons[slot_index]):
			if is_instance_valid(_weapons[slot_index]):
				_weapons[slot_index].reset_weapon()
				_weapons[slot_index].hide()
				_weapons[slot_index].queue_free()
			var weapon_node := Node2D.new()
			weapon_node.set_script(_get_weapon_script(weapon_type))
			add_child(weapon_node)
			_weapons[slot_index] = weapon_node as WeaponBase
			_weapon_types_by_slot[slot_index] = weapon_type
		var weapon := _weapons[slot_index]
		weapon.show()
	_update_weapon_poses()

func _update_weapon_poses() -> void:
	for slot_index in range(_weapons.size()):
		var weapon := _weapons[slot_index]
		if is_instance_valid(weapon):
			if not weapon.preserves_slot_position():
				var slot_position: Vector2 = WEAPON_SLOT_POSITIONS[slot_index]
				if $walk_animation.flip_h:
					slot_position.x = -slot_position.x
				weapon.position = slot_position
			weapon.set_facing($walk_animation.flip_h)
			weapon.set_aim_direction(_facing_direction)

func _cancel_weapon_attacks() -> void:
	for weapon in _weapons:
		if is_instance_valid(weapon):
			weapon.cancel_active_attack()
