extends StaticBody2D
class_name CardboardRoll

func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	z_as_relative = false
	z_index = 4096

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(75.0, 94.0)
	collision.shape = shape
	collision.position = Vector2(0.0, 18.5)
	add_child(collision)

func _draw() -> void:
	draw_set_transform(Vector2(0.0, 62.0), 0.0, Vector2(1.0, 0.48))
	draw_circle(Vector2.ZERO, 38.0, Color(0.12, 0.13, 0.11, 0.45))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	draw_colored_polygon(
		PackedVector2Array([Vector2(-37.5, -9.0), Vector2(37.5, -9.0), Vector2(37.5, 65.0), Vector2(-37.5, 65.0)]),
		Color(0.22, 0.14, 0.09)
	)
	draw_colored_polygon(
		PackedVector2Array([Vector2(-32.5, -7.0), Vector2(32.5, -7.0), Vector2(32.5, 61.0), Vector2(-32.5, 61.0)]),
		Color(0.62, 0.4, 0.23)
	)
	draw_rect(Rect2(-28.0, 2.0, 6.0, 54.0), Color(0.76, 0.53, 0.32))
	draw_rect(Rect2(-20.0, 25.0, 43.0, 4.0), Color(0.49, 0.3, 0.18))
	draw_rect(Rect2(-26.0, 47.0, 52.0, 3.0), Color(0.72, 0.48, 0.28))
	draw_rect(Rect2(23.0, 0.0, 6.0, 58.0), Color(0.43, 0.27, 0.16))

	draw_set_transform(Vector2(0.0, -9.0), 0.0, Vector2(1.0, 0.62))
	draw_circle(Vector2.ZERO, 37.5, Color(0.21, 0.13, 0.08))
	draw_circle(Vector2.ZERO, 33.0, Color(0.75, 0.52, 0.31))
	draw_circle(Vector2.ZERO, 27.0, Color(0.57, 0.35, 0.2))
	draw_circle(Vector2.ZERO, 19.0, Color(0.24, 0.16, 0.11))
	draw_circle(Vector2.ZERO, 13.0, Color(0.09, 0.08, 0.07))
	draw_arc(Vector2.ZERO, 33.0, 0.0, PI, 16, Color(0.88, 0.67, 0.42), 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
