extends StaticBody2D
class_name WireFence

var horizontal := true

func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	z_as_relative = false
	z_index = 4096
	rotation = 0.0 if horizontal else PI * 0.5

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(84.0, 8.0)
	collision.shape = shape
	add_child(collision)

func _draw() -> void:
	draw_set_transform(Vector2(0.0, 8.0), 0.0, Vector2(1.0, 0.62))
	draw_rect(Rect2(-43.0, 8.0, 86.0, 8.0), Color(0.12, 0.13, 0.11, 0.45))
	draw_colored_polygon(
		PackedVector2Array([Vector2(-39.0, -20.0), Vector2(39.0, -20.0), Vector2(34.0, 8.0), Vector2(-34.0, 8.0)]),
		Color(0.24, 0.27, 0.23, 0.55)
	)
	for wire_y in [-17.0, -10.0, -3.0, 4.0]:
		draw_rect(Rect2(-37.0, wire_y, 74.0, 1.5), Color(0.37, 0.4, 0.34))
	for wire_x in [-30.0, -20.0, -10.0, 0.0, 10.0, 20.0, 30.0]:
		draw_rect(Rect2(wire_x, -17.0, 1.5, 23.0), Color(0.3, 0.33, 0.28))
	draw_rect(Rect2(-40.0, -23.0, 80.0, 4.0), Color(0.17, 0.19, 0.17))
	draw_rect(Rect2(-39.0, -22.0, 78.0, 1.5), Color(0.53, 0.55, 0.47))
	draw_rect(Rect2(-40.0, 6.0, 80.0, 4.0), Color(0.18, 0.2, 0.17))
	for post_x in [-40.0, 0.0, 40.0]:
		draw_rect(Rect2(post_x - 3.0, -28.0, 6.0, 39.0), Color(0.16, 0.18, 0.16))
		draw_rect(Rect2(post_x - 1.0, -26.0, 2.0, 35.0), Color(0.49, 0.51, 0.44))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
