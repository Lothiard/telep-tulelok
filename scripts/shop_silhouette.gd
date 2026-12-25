extends Control

func _draw() -> void:
	var body_color := Color(0.09, 0.11, 0.1, 0.95)
	var center_x := size.x * 0.5
	draw_rect(Rect2(center_x - 17.0, 8.0, 34.0, 34.0), body_color)
	draw_rect(Rect2(center_x - 25.0, 46.0, 50.0, 54.0), body_color)
	draw_rect(Rect2(center_x - 39.0, 49.0, 14.0, 43.0), body_color)
	draw_rect(Rect2(center_x + 25.0, 49.0, 14.0, 43.0), body_color)
	draw_rect(Rect2(center_x - 22.0, 101.0, 19.0, 53.0), body_color)
	draw_rect(Rect2(center_x + 3.0, 101.0, 19.0, 53.0), body_color)
