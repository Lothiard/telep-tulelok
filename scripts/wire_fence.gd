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
	draw_rect(Rect2(-43.0, -19.0, 6.0, 38.0), Color(0.19, 0.2, 0.18))
	draw_rect(Rect2(-41.0, -17.0, 2.0, 34.0), Color(0.42, 0.43, 0.37))
	draw_rect(Rect2(-3.0, -19.0, 6.0, 38.0), Color(0.19, 0.2, 0.18))
	draw_rect(Rect2(-1.0, -17.0, 2.0, 34.0), Color(0.42, 0.43, 0.37))
	draw_rect(Rect2(37.0, -19.0, 6.0, 38.0), Color(0.19, 0.2, 0.18))
	draw_rect(Rect2(39.0, -17.0, 2.0, 34.0), Color(0.42, 0.43, 0.37))
	for wire_y in [-11.0, 0.0, 11.0]:
		draw_rect(Rect2(-39.0, wire_y, 78.0, 2.0), Color(0.27, 0.29, 0.25))
	draw_rect(Rect2(-20.0, -11.0, 2.0, 24.0), Color(0.3, 0.31, 0.27))
	draw_rect(Rect2(18.0, -11.0, 2.0, 24.0), Color(0.3, 0.31, 0.27))
