extends Control

func _draw() -> void:
	var icon_scale := minf(size.x / 34.0, size.y / 14.0)
	if icon_scale <= 0.0:
		return
	var origin := size * 0.5 - Vector2(5.5, 0.5) * icon_scale
	draw_rect(Rect2(origin + Vector2(-8.0, -2.0) * icon_scale, Vector2(12.0, 5.0) * icon_scale), Color(0.24, 0.15, 0.08))
	draw_rect(Rect2(origin + Vector2(3.0, -1.0) * icon_scale, Vector2(11.0, 3.0) * icon_scale), Color(0.78, 0.84, 0.84))
	draw_rect(Rect2(origin + Vector2(14.0, -1.0) * icon_scale, Vector2(5.0, 1.0) * icon_scale), Color(0.96, 0.98, 1.0))
	draw_rect(Rect2(origin + Vector2(2.0, -3.0) * icon_scale, Vector2(2.0, 7.0) * icon_scale), Color(0.14, 0.1, 0.06))
