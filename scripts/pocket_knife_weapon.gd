extends "res://scripts/weapon_base.gd"
class_name PocketKnifeWeapon

const PROJECTILE_SCENE := preload("res://scenes/knife.tscn")
const ATTACK_RADIUS := 520.0
const ATTACK_COOLDOWN := 0.75

func get_attack_radius() -> float:
	return ATTACK_RADIUS

func get_attack_cooldown() -> float:
	return ATTACK_COOLDOWN

func set_facing(face_left: bool) -> void:
	var facing_scale := -2.5 if face_left else 2.5
	scale = Vector2(facing_scale, 2.5)

func _perform_attack(target: Node2D) -> void:
	var projectile := PROJECTILE_SCENE.instantiate()
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = global_position
	projectile.launch(target)

func _draw() -> void:
	draw_rect(Rect2(-8.0, -2.0, 12.0, 5.0), Color(0.24, 0.15, 0.08))
	draw_rect(Rect2(3.0, -1.0, 11.0, 3.0), Color(0.78, 0.84, 0.84))
	draw_rect(Rect2(14.0, -1.0, 5.0, 1.0), Color(0.96, 0.98, 1.0))
	draw_rect(Rect2(2.0, -3.0, 2.0, 7.0), Color(0.14, 0.1, 0.06))
