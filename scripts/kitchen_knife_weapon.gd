extends "res://scripts/weapon_base.gd"
class_name KitchenKnifeWeapon

const PROJECTILE_SCENE := preload("res://scenes/kitchen_knife_projectile.tscn")
const KITCHEN_KNIFE_ART := preload("res://scripts/kitchen_knife_art.gd")
const ATTACK_RADIUS := 1040.0
const ATTACK_COOLDOWN := 2.25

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
	KITCHEN_KNIFE_ART.draw_knife(self, Vector2.ZERO, 1.0)
