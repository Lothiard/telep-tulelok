extends RefCounted

static func draw_knife(canvas_item: CanvasItem, center: Vector2, pixel_scale: float) -> void:
	canvas_item.draw_rect(
		Rect2(center + Vector2(-24.0, -2.0) * pixel_scale, Vector2(14.0, 5.0) * pixel_scale),
		Color(0.16, 0.1, 0.06)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(-25.0, -1.0) * pixel_scale, Vector2(2.0, 3.0) * pixel_scale),
		Color(0.16, 0.1, 0.06)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(-23.0, -1.0) * pixel_scale, Vector2(12.0, 3.0) * pixel_scale),
		Color(0.43, 0.25, 0.12)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(-22.0, 0.0) * pixel_scale, Vector2(4.0, 1.0) * pixel_scale),
		Color(0.58, 0.36, 0.18)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(-21.0, -1.0) * pixel_scale, Vector2(1.0, 3.0) * pixel_scale),
		Color(0.24, 0.14, 0.08)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(-17.0, -1.0) * pixel_scale, Vector2(1.0, 3.0) * pixel_scale),
		Color(0.24, 0.14, 0.08)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(-13.0, -1.0) * pixel_scale, Vector2(1.0, 3.0) * pixel_scale),
		Color(0.24, 0.14, 0.08)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(-10.0, -4.0) * pixel_scale, Vector2(3.0, 8.0) * pixel_scale),
		Color(0.17, 0.19, 0.18)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(-9.0, -3.0) * pixel_scale, Vector2(1.0, 6.0) * pixel_scale),
		Color(0.42, 0.47, 0.46)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(-7.0, -4.0) * pixel_scale, Vector2(25.0, 8.0) * pixel_scale),
		Color(0.16, 0.18, 0.17)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(18.0, -3.0) * pixel_scale, Vector2(3.0, 6.0) * pixel_scale),
		Color(0.16, 0.18, 0.17)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(21.0, -2.0) * pixel_scale, Vector2(2.0, 4.0) * pixel_scale),
		Color(0.16, 0.18, 0.17)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(23.0, -1.0) * pixel_scale, Vector2(2.0, 2.0) * pixel_scale),
		Color(0.16, 0.18, 0.17)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(-5.0, -2.0) * pixel_scale, Vector2(24.0, 4.0) * pixel_scale),
		Color(0.72, 0.77, 0.75)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(19.0, -1.0) * pixel_scale, Vector2(3.0, 2.0) * pixel_scale),
		Color(0.72, 0.77, 0.75)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(22.0, 0.0) * pixel_scale, Vector2(1.0, 1.0) * pixel_scale),
		Color(0.72, 0.77, 0.75)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(-4.0, -2.0) * pixel_scale, Vector2(18.0, 1.0) * pixel_scale),
		Color(0.94, 0.96, 0.91)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(14.0, -2.0) * pixel_scale, Vector2(5.0, 1.0) * pixel_scale),
		Color(0.94, 0.96, 0.91)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(-4.0, 1.0) * pixel_scale, Vector2(17.0, 1.0) * pixel_scale),
		Color(0.48, 0.54, 0.53)
	)
	canvas_item.draw_rect(
		Rect2(center + Vector2(13.0, 1.0) * pixel_scale, Vector2(5.0, 1.0) * pixel_scale),
		Color(0.48, 0.54, 0.53)
	)
