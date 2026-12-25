extends Area2D
signal hit
signal health_changed(current_health: int, maximum_health: int)

const POCKET_KNIFE_VISUAL = preload("res://scripts/pocket_knife_visual.gd")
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
@export var max_health := 5
var health := 5
var is_alive := false
var _attack_cooldown := 0.0
var _invulnerability_time := 0.0
var _equipped_weapon_ids: Array[int] = [-1, -1, -1, 0, -1, -1]
var _weapon_visuals: Array[Node2D] = []

func _ready():
	health = max_health
	_weapon_visuals.resize(6)
	for slot_index in range(6):
		if slot_index == 3:
			_weapon_visuals[slot_index] = $KnifeHeld
			continue
		var knife_visual := Node2D.new()
		knife_visual.set_script(POCKET_KNIFE_VISUAL)
		add_child(knife_visual)
		_weapon_visuals[slot_index] = knife_visual
	set_equipped_weapons(_equipped_weapon_ids)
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
	_update_weapon_visuals()
	
	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		$walk_animation.play()
	else:
		$walk_animation.stop()
		
	position += velocity * delta

	_attack_cooldown -= delta
	if _attack_cooldown <= 0.0:
		_throw_knife_at_nearest_enemy()

func _on_body_entered(_body: Node2D) -> void:
	if not is_alive or _invulnerability_time > 0.0:
		return
	health -= 1
	_invulnerability_time = 0.8
	health_changed.emit(health, max_health)
	if health <= 0:
		is_alive = false
		hide()
		$CollisionShape2D.set_deferred("disabled", true)
		get_tree().current_scene.call("drop_banknote", global_position)
		hit.emit()

func start(pos):
	position = pos
	health = max_health
	is_alive = true
	_attack_cooldown = 0.0
	_invulnerability_time = 0.0
	$walk_animation.modulate = Color.WHITE
	show()
	$CollisionShape2D.disabled = false
	health_changed.emit(health, max_health)
	_update_weapon_visuals()

func set_equipped_weapons(slot_items: Array[int]) -> void:
	if slot_items.size() != 6:
		push_error("The player must have exactly six weapon slots.")
		return
	_equipped_weapon_ids = slot_items.duplicate()
	_update_weapon_visuals()

func _update_weapon_visuals() -> void:
	if _weapon_visuals.size() != 6:
		return
	var facing_scale := -2.5 if $walk_animation.flip_h else 2.5
	for slot_index in range(6):
		var weapon_visual := _weapon_visuals[slot_index]
		if _equipped_weapon_ids[slot_index] < 0:
			weapon_visual.hide()
			continue
		weapon_visual.position = WEAPON_SLOT_POSITIONS[slot_index]
		weapon_visual.scale = Vector2(facing_scale, 2.5)
		weapon_visual.show()

func _throw_knife_at_nearest_enemy() -> void:
	var equipped_slots: Array[int] = []
	for slot_index in range(_equipped_weapon_ids.size()):
		if _equipped_weapon_ids[slot_index] >= 0:
			equipped_slots.append(slot_index)
	if equipped_slots.is_empty():
		_attack_cooldown = 0.15
		return

	var targets: Array[Node2D] = []
	for enemy in get_tree().get_nodes_in_group("mobs"):
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var target := enemy as Node2D
		if global_position.distance_to(target.global_position) <= knife_radius:
			targets.append(target)
	if targets.is_empty():
		_attack_cooldown = 0.15
		return

	var target_use_counts: Array[int] = []
	target_use_counts.resize(targets.size())
	for slot_index in equipped_slots:
		var least_used := 2147483647
		for candidate_index in range(targets.size()):
			if is_instance_valid(targets[candidate_index]):
				least_used = mini(least_used, target_use_counts[candidate_index])
		if least_used == 2147483647:
			break

		var target_index := -1
		var nearest_distance := INF
		var weapon_origin: Vector2 = global_position + WEAPON_SLOT_POSITIONS[slot_index]
		for candidate_index in range(targets.size()):
			if not is_instance_valid(targets[candidate_index]) or target_use_counts[candidate_index] != least_used:
				continue
			var distance := weapon_origin.distance_to(targets[candidate_index].global_position)
			if distance < nearest_distance:
				nearest_distance = distance
				target_index = candidate_index
		if target_index < 0:
			continue

		var knife = knife_scene.instantiate()
		get_tree().current_scene.add_child(knife)
		knife.global_position = weapon_origin
		knife.launch(targets[target_index])
		target_use_counts[target_index] += 1
	_attack_cooldown = knife_cooldown
