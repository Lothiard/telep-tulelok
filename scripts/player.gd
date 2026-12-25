extends Area2D
signal hit
signal health_changed(current_health: int, maximum_health: int)

const POCKET_KNIFE_VISUAL = preload("res://scripts/pocket_knife_visual.gd")
const CARDBOARD_SWORD_VISUAL = preload("res://scripts/cardboard_sword_visual.gd")
const WEAPON_KNIFE := "knife"
const WEAPON_CARDBOARD_SWORD := "cardboard_sword"
const WEAPON_SLOT_POSITIONS := [
	Vector2(-26.0, -14.0),
	Vector2(-50.0, 0.0),
	Vector2(-26.0, 30.0),
	Vector2(26.0, -14.0),
	Vector2(50.0, 0.0),
	Vector2(26.0, 30.0),
]

@export var speed = 400
@export var knife_scene: PackedScene
@export var knife_radius := 520.0
@export var knife_cooldown := 0.75
@export var cardboard_sword_radius := 170.0
@export var cardboard_sword_cooldown := 1.5
@export var max_health := 5
var health := 5
var is_alive := false
var _invulnerability_time := 0.0
var _equipped_weapon_types: Array[String] = ["", "", "", WEAPON_KNIFE, "", ""]
var _weapon_visuals: Array[Node2D] = []
var _weapon_visual_types: Array[String] = []
var _weapon_cooldowns: Array[float] = []
var _last_cardboard_targets: Array[Node2D] = []
var _last_knife_targets: Array[Node2D] = []

func _ready():
	health = max_health
	_weapon_visuals.resize(6)
	_weapon_visual_types.resize(6)
	_weapon_cooldowns.resize(6)
	_last_cardboard_targets.resize(6)
	_last_knife_targets.resize(6)
	_weapon_visuals[3] = $KnifeHeld
	_weapon_visual_types[3] = WEAPON_KNIFE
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
	_update_weapon_facing()
	
	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		$walk_animation.play()
	else:
		$walk_animation.stop()
		
	position += velocity * delta

	var ready_cardboard_swords: Array[int] = []
	var ready_knives: Array[int] = []
	for slot_index in range(_equipped_weapon_types.size()):
		var weapon_type := _equipped_weapon_types[slot_index]
		if weapon_type.is_empty():
			continue
		_weapon_cooldowns[slot_index] = maxf(_weapon_cooldowns[slot_index] - delta, 0.0)
		if _weapon_cooldowns[slot_index] > 0.0:
			continue
		if weapon_type == WEAPON_CARDBOARD_SWORD:
			ready_cardboard_swords.append(slot_index)
		elif weapon_type == WEAPON_KNIFE:
			ready_knives.append(slot_index)

	var targets: Array[Node2D] = []
	var targeting_radius := maxf(knife_radius, cardboard_sword_radius + 50.0)
	for enemy in get_tree().get_nodes_in_group("mobs"):
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var target := enemy as Node2D
		if global_position.distance_to(target.global_position) <= targeting_radius:
			targets.append(target)
	var target_use_counts: Array[int] = []
	target_use_counts.resize(targets.size())
	for slot_index in range(_equipped_weapon_types.size()):
		var weapon_type := _equipped_weapon_types[slot_index]
		if weapon_type != WEAPON_CARDBOARD_SWORD and weapon_type != WEAPON_KNIFE:
			continue
		var reserved_target := _last_cardboard_targets[slot_index] if weapon_type == WEAPON_CARDBOARD_SWORD else _last_knife_targets[slot_index]
		if not is_instance_valid(reserved_target):
			if weapon_type == WEAPON_CARDBOARD_SWORD:
				_last_cardboard_targets[slot_index] = null
			else:
				_last_knife_targets[slot_index] = null
			continue
		var reserved_index := targets.find(reserved_target)
		var reservation_radius := cardboard_sword_radius if weapon_type == WEAPON_CARDBOARD_SWORD else knife_radius
		if reserved_index >= 0 and global_position.distance_to(reserved_target.global_position) <= reservation_radius:
			target_use_counts[reserved_index] += 1
	_attack_weapon_slots(WEAPON_CARDBOARD_SWORD, ready_cardboard_swords, targets, target_use_counts)
	_attack_weapon_slots(WEAPON_KNIFE, ready_knives, targets, target_use_counts)

func _on_body_entered(_body: Node2D) -> void:
	if not is_alive or _invulnerability_time > 0.0:
		return
	health -= 1
	_invulnerability_time = 0.8
	health_changed.emit(health, max_health)
	if health <= 0:
		is_alive = false
		_cancel_weapon_swings()
		hide()
		$CollisionShape2D.set_deferred("disabled", true)
		get_tree().current_scene.call("drop_banknote", global_position)
		hit.emit()

func start(pos):
	position = pos
	health = max_health
	is_alive = true
	_cancel_weapon_swings()
	for slot_index in range(_weapon_cooldowns.size()):
		_weapon_cooldowns[slot_index] = 0.0
		_last_cardboard_targets[slot_index] = null
		_last_knife_targets[slot_index] = null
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
		if weapon_type != "" and weapon_type != WEAPON_KNIFE and weapon_type != WEAPON_CARDBOARD_SWORD:
			push_error("The player received an unsupported weapon type: %s" % weapon_type)
			return
	for slot_index in range(6):
		if _equipped_weapon_types[slot_index] != slot_weapon_types[slot_index]:
			_weapon_cooldowns[slot_index] = 0.0
			_last_cardboard_targets[slot_index] = null
			_last_knife_targets[slot_index] = null
	_equipped_weapon_types = slot_weapon_types.duplicate()
	_update_weapon_visuals()

func _update_weapon_visuals() -> void:
	if _weapon_visuals.size() != 6:
		return
	for slot_index in range(6):
		var weapon_type := _equipped_weapon_types[slot_index]
		if weapon_type.is_empty():
			if is_instance_valid(_weapon_visuals[slot_index]):
				if _weapon_visual_types[slot_index] == WEAPON_CARDBOARD_SWORD:
					_weapon_visuals[slot_index].call("cancel_swing")
				_weapon_visuals[slot_index].hide()
			continue
		var weapon_visual := _weapon_visuals[slot_index]
		if _weapon_visual_types[slot_index] != weapon_type or not is_instance_valid(weapon_visual):
			if is_instance_valid(weapon_visual):
				if _weapon_visual_types[slot_index] == WEAPON_CARDBOARD_SWORD:
					weapon_visual.call("cancel_swing")
				weapon_visual.hide()
				weapon_visual.queue_free()
			weapon_visual = Node2D.new()
			if weapon_type == WEAPON_KNIFE:
				weapon_visual.set_script(POCKET_KNIFE_VISUAL)
			else:
				weapon_visual.set_script(CARDBOARD_SWORD_VISUAL)
			add_child(weapon_visual)
			_weapon_visuals[slot_index] = weapon_visual
			_weapon_visual_types[slot_index] = weapon_type
		if weapon_type == WEAPON_CARDBOARD_SWORD:
			weapon_visual.z_as_relative = false
			weapon_visual.z_index = 2
		var preserve_animation_position := false
		if weapon_type == WEAPON_CARDBOARD_SWORD:
			preserve_animation_position = weapon_visual.call("is_swinging")
		if not preserve_animation_position:
			weapon_visual.position = WEAPON_SLOT_POSITIONS[slot_index]
		weapon_visual.show()
	_update_weapon_facing()

func _update_weapon_facing() -> void:
	for slot_index in range(_weapon_visuals.size()):
			if not is_instance_valid(_weapon_visuals[slot_index]):
				continue
			if _equipped_weapon_types[slot_index] == WEAPON_KNIFE:
				var facing_scale := -2.5 if $walk_animation.flip_h else 2.5
				_weapon_visuals[slot_index].scale = Vector2(facing_scale, 2.5)
			else:
				var is_swinging: bool = _weapon_visuals[slot_index].call("is_swinging")
				var facing_scale_x := -1.0 if $walk_animation.flip_h and not is_swinging else 1.0
				_weapon_visuals[slot_index].scale = Vector2(facing_scale_x, 1.0)

func _cancel_weapon_swings() -> void:
	for slot_index in range(_weapon_visuals.size()):
		if _weapon_visual_types[slot_index] == WEAPON_CARDBOARD_SWORD and is_instance_valid(_weapon_visuals[slot_index]):
			_weapon_visuals[slot_index].call("cancel_swing")

func _attack_weapon_slots(weapon_type: String, slot_indices: Array[int], targets: Array[Node2D], target_use_counts: Array[int]) -> void:
	var radius := cardboard_sword_radius if weapon_type == WEAPON_CARDBOARD_SWORD else knife_radius
	for slot_index in slot_indices:
		var previous_target := _last_cardboard_targets[slot_index] if weapon_type == WEAPON_CARDBOARD_SWORD else _last_knife_targets[slot_index]
		if is_instance_valid(previous_target):
			var previous_target_index := targets.find(previous_target)
			if previous_target_index >= 0 and global_position.distance_to(previous_target.global_position) <= radius:
				target_use_counts[previous_target_index] = maxi(target_use_counts[previous_target_index] - 1, 0)
		if weapon_type == WEAPON_CARDBOARD_SWORD:
			_last_cardboard_targets[slot_index] = null
		else:
			_last_knife_targets[slot_index] = null
		var weapon_origin: Vector2 = global_position + WEAPON_SLOT_POSITIONS[slot_index]
		var least_used := 2147483647
		for candidate_index in range(targets.size()):
			if is_instance_valid(targets[candidate_index]) and global_position.distance_to(targets[candidate_index].global_position) <= radius:
				least_used = mini(least_used, target_use_counts[candidate_index])
		if least_used == 2147483647:
			_weapon_cooldowns[slot_index] = 0.15
			continue

		var target_index := -1
		var nearest_distance := INF
		for candidate_index in range(targets.size()):
			if not is_instance_valid(targets[candidate_index]) or target_use_counts[candidate_index] != least_used:
				continue
			if global_position.distance_to(targets[candidate_index].global_position) > radius:
				continue
			var distance := global_position.distance_to(targets[candidate_index].global_position)
			if distance < nearest_distance:
				nearest_distance = distance
				target_index = candidate_index
		if target_index < 0:
			continue

		if weapon_type == WEAPON_KNIFE:
			var knife = knife_scene.instantiate()
			get_tree().current_scene.add_child(knife)
			knife.global_position = weapon_origin
			knife.launch(targets[target_index])
			_weapon_cooldowns[slot_index] = knife_cooldown
			_last_knife_targets[slot_index] = targets[target_index]
		else:
			_weapon_visuals[slot_index].call("swing", targets[target_index])
			_weapon_cooldowns[slot_index] = cardboard_sword_cooldown
			_last_cardboard_targets[slot_index] = targets[target_index]
		target_use_counts[target_index] += 1
