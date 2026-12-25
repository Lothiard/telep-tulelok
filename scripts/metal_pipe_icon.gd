extends Control

func _draw() -> void:
	var icon_scale := minf(size.x / 112.0, size.y / 40.0)
	if icon_scale <= 0.0:
		return
	var origin := size * 0.5 - Vector2(50.5, -11.5) * icon_scale
	draw_rect(Rect2(origin + Vector2(89.0, -27.0) * icon_scale, Vector2(14.0, 29.0) * icon_scale), Color(0.13, 0.13, 0.12))
	draw_rect(Rect2(origin + Vector2(91.0, -25.0) * icon_scale, Vector2(10.0, 25.0) * icon_scale), Color(0.45, 0.48, 0.48))
	draw_rect(Rect2(origin + Vector2(92.0, -23.0) * icon_scale, Vector2(3.0, 20.0) * icon_scale), Color(0.76, 0.79, 0.78))
	draw_rect(Rect2(origin + Vector2(87.0, -30.0) * icon_scale, Vector2(18.0, 5.0) * icon_scale), Color(0.22, 0.24, 0.24))
	draw_rect(Rect2(origin + Vector2(92.0, -29.0) * icon_scale, Vector2(8.0, 2.0) * icon_scale), Color(0.08, 0.09, 0.09))
	draw_rect(Rect2(origin + Vector2(80.0, -7.0) * icon_scale, Vector2(18.0, 15.0) * icon_scale), Color(0.35, 0.38, 0.38))
	draw_rect(Rect2(origin + Vector2(-4.0, -7.0) * icon_scale, Vector2(110.0, 14.0) * icon_scale), Color(0.13, 0.13, 0.12))
	draw_rect(Rect2(origin + Vector2(-2.0, -5.0) * icon_scale, Vector2(106.0, 10.0) * icon_scale), Color(0.45, 0.48, 0.48))
	draw_rect(Rect2(origin + Vector2(1.0, -4.0) * icon_scale, Vector2(76.0, 2.0) * icon_scale), Color(0.76, 0.79, 0.78))
	draw_rect(Rect2(origin + Vector2(1.0, 2.0) * icon_scale, Vector2(80.0, 2.0) * icon_scale), Color(0.29, 0.31, 0.31))
	draw_rect(Rect2(origin + Vector2(22.0, -4.0) * icon_scale, Vector2(7.0, 2.0) * icon_scale), Color(0.52, 0.25, 0.13))
	draw_rect(Rect2(origin + Vector2(25.0, -2.0) * icon_scale, Vector2(4.0, 2.0) * icon_scale), Color(0.63, 0.32, 0.16))
	draw_rect(Rect2(origin + Vector2(57.0, 2.0) * icon_scale, Vector2(8.0, 2.0) * icon_scale), Color(0.49, 0.23, 0.12))
	draw_rect(Rect2(origin + Vector2(61.0, 0.0) * icon_scale, Vector2(4.0, 2.0) * icon_scale), Color(0.62, 0.31, 0.15))
