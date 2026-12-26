extends Control

const KITCHEN_KNIFE_ART := preload("res://scripts/kitchen_knife_art.gd")

func _draw() -> void:
	var icon_scale := minf(size.x / 58.0, size.y / 22.0)
	if icon_scale <= 0.0:
		return
	KITCHEN_KNIFE_ART.draw_knife(self, size * 0.5, icon_scale)
