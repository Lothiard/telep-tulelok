extends Node2D

@export var speed := 850.0
var target: Node2D

func launch(enemy: Node2D) -> void:
	target = enemy

func _process(delta: float) -> void:
	if not is_instance_valid(target):
		queue_free()
		return
	var distance := global_position.distance_to(target.global_position)
	if distance <= speed * delta + 24.0:
		if target.has_method("take_damage"):
			target.take_damage(1)
		queue_free()
		return
	var direction := global_position.direction_to(target.global_position)
	rotation = direction.angle()
	global_position += direction * speed * delta

func _draw() -> void:
	draw_rect(Rect2(-8.0, -2.0, 12.0, 5.0), Color(0.24, 0.15, 0.08))
	draw_rect(Rect2(3.0, -1.0, 11.0, 3.0), Color(0.78, 0.84, 0.84))
	draw_rect(Rect2(14.0, -1.0, 5.0, 1.0), Color(0.96, 0.98, 1.0))
	draw_rect(Rect2(2.0, -3.0, 2.0, 7.0), Color(0.14, 0.1, 0.06))
