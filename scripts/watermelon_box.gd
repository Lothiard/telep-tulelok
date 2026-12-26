extends StaticBody2D
class_name WatermelonBox

const WATERMELON_SLICE_TEXTURE := preload("res://assets/sprites/watermelon_slice.png")

func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	z_as_relative = false
	z_index = 4096
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(75.0, 94.0)
	collision.shape = shape
	collision.position = Vector2(0.0, 18.5)
	add_child(collision)

func _draw() -> void:
	draw_set_transform(Vector2(0.0, 62.0), 0.0, Vector2(1.0, 0.48))
	draw_rect(Rect2(-38.0, -37.0, 76.0, 76.0), Color(0.12, 0.13, 0.11, 0.45))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	draw_colored_polygon(
		PackedVector2Array([Vector2(-37.5, -7.0), Vector2(37.5, -7.0), Vector2(37.5, 65.0), Vector2(-37.5, 65.0)]),
		Color(0.25, 0.17, 0.1)
	)
	draw_colored_polygon(
		PackedVector2Array([Vector2(-32.5, -3.0), Vector2(32.5, -3.0), Vector2(32.5, 61.0), Vector2(-32.5, 61.0)]),
		Color(0.66, 0.45, 0.27)
	)
	draw_rect(Rect2(-29.0, 2.0, 5.0, 54.0), Color(0.75, 0.55, 0.35))
	draw_rect(Rect2(24.0, 1.0, 5.0, 57.0), Color(0.49, 0.31, 0.19))
	draw_rect(Rect2(-31.0, 55.0, 62.0, 5.0), Color(0.53, 0.34, 0.21))

	draw_colored_polygon(
		PackedVector2Array([Vector2(-37.5, -25.0), Vector2(37.5, -25.0), Vector2(37.5, 1.0), Vector2(-37.5, 1.0)]),
		Color(0.76, 0.56, 0.36)
	)
	draw_colored_polygon(
		PackedVector2Array([Vector2(-31.0, -20.0), Vector2(31.0, -20.0), Vector2(31.0, -2.0), Vector2(-31.0, -2.0)]),
		Color(0.83, 0.65, 0.44)
	)
	draw_rect(Rect2(-35.0, -8.0, 70.0, 3.0), Color(0.48, 0.3, 0.18))
	draw_texture_rect(WATERMELON_SLICE_TEXTURE, Rect2(-20.0, 12.0, 40.0, 36.0), false)
