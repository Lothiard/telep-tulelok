extends Area2D
signal hit
signal health_changed(current_health: int, maximum_health: int)

@export var speed = 400
@export var knife_scene: PackedScene
@export var knife_radius := 520.0
@export var knife_cooldown := 0.75
@export var max_health := 5
var screen_size
var health := 5
var is_alive := false
var _attack_cooldown := 0.0
var _invulnerability_time := 0.0

func _ready():
	screen_size = get_viewport_rect().size
	health = max_health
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
	$KnifeHeld.scale.x = -absf($KnifeHeld.scale.x) if $walk_animation.flip_h else absf($KnifeHeld.scale.x)
	
	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		$walk_animation.play()
	else:
		$walk_animation.stop()
		
	position += velocity * delta
	position = position.clamp(Vector2.ZERO, screen_size)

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
		get_tree().current_scene.call("drop_xp", global_position, 50)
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

func _throw_knife_at_nearest_enemy() -> void:
	var nearest_enemy: Node2D
	var nearest_distance := knife_radius
	for enemy in get_tree().get_nodes_in_group("mobs"):
		if not is_instance_valid(enemy):
			continue
		var distance := global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_enemy = enemy
	if nearest_enemy == null:
		_attack_cooldown = 0.15
		return

	var knife = knife_scene.instantiate()
	get_tree().current_scene.add_child(knife)
	knife.global_position = global_position
	knife.launch(nearest_enemy)
	_attack_cooldown = knife_cooldown
