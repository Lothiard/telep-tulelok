extends RigidBody2D

@export var max_health := 3
@export var banknote_drop_weights: Array[int] = []
var health := 3
var player: Node2D
var _flash_tween: Tween

func _physics_process(_delta):
	if not is_instance_valid(player):
		return
	var direction = global_position.direction_to(player.global_position)
	linear_velocity = direction * 100;

func _ready():
	add_to_group("mobs")
	player = get_node_or_null("/root/Main/Player")
	health = max_health
	var mob_types = Array($AnimatedSprite2D.sprite_frames.get_animation_names())
	$AnimatedSprite2D.animation = mob_types.pick_random()
	$AnimatedSprite2D.play()

func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()

func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health -= amount
	var game = get_tree().current_scene
	game.call("spawn_burst", global_position, Color(1.0, 0.18, 0.12), 26, 190.0)
	if _flash_tween and _flash_tween.is_running():
		_flash_tween.kill()
	$AnimatedSprite2D.modulate = Color(1.0, 0.12, 0.08)
	_flash_tween = create_tween()
	_flash_tween.tween_property($AnimatedSprite2D, "modulate", Color.WHITE, 0.22)
	if health <= 0:
		game.call("drop_banknote", global_position, banknote_drop_weights)
		queue_free()
