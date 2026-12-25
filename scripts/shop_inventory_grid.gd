extends GridContainer

signal item_dropped(source_kind: String, source_index: int, target_kind: String, target_index: int, item_id: int)

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	var payload: Dictionary = data
	return payload.get("source_kind", "") == "equipment" and int(payload.get("item_id", -1)) >= 0

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var payload: Dictionary = data
	item_dropped.emit(
		"equipment",
		int(payload.get("source_index", -1)),
		"inventory",
		-1,
		int(payload.get("item_id", -1))
	)
