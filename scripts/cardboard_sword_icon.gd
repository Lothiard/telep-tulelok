extends Control

func _draw() -> void:
	var icon_scale := minf(size.x / 80.0, size.y / 24.0)
	if icon_scale <= 0.0:
		return
	var origin := size * 0.5 - Vector2(36.5, 0.0) * icon_scale
	draw_rect(Rect2(origin + Vector2(-2.0, -10.0) * icon_scale, Vector2(77.0, 20.0) * icon_scale), Color(0.18, 0.13, 0.08))
	draw_rect(Rect2(origin + Vector2(1.0, -8.0) * icon_scale, Vector2(70.0, 16.0) * icon_scale), Color(0.69, 0.43, 0.2))
	draw_rect(Rect2(origin + Vector2(3.0, -6.0) * icon_scale, Vector2(64.0, 5.0) * icon_scale), Color(0.86, 0.62, 0.34))
	draw_rect(Rect2(origin + Vector2(3.0, 3.0) * icon_scale, Vector2(64.0, 4.0) * icon_scale), Color(0.48, 0.29, 0.14))
	draw_rect(Rect2(origin + Vector2(16.0, -8.0) * icon_scale, Vector2(4.0, 16.0) * icon_scale), Color(0.48, 0.29, 0.14))
	draw_rect(Rect2(origin + Vector2(49.0, -8.0) * icon_scale, Vector2(4.0, 16.0) * icon_scale), Color(0.48, 0.29, 0.14))
	draw_rect(Rect2(origin + Vector2(68.0, -6.0) * icon_scale, Vector2(5.0, 12.0) * icon_scale), Color(0.35, 0.23, 0.13))
