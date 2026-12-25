extends PanelContainer

signal item_dropped(source_kind: String, source_index: int, target_kind: String, target_index: int, item_id: int)

const KNIFE_ICON = preload("res://scripts/knife_icon.gd")
const CARDBOARD_SWORD_ICON = preload("res://scripts/cardboard_sword_icon.gd")
const SHOP_FONT = preload("res://assets/fonts/Xolonium-Regular.ttf")

var slot_kind := ""
var slot_index := -1
var item_id := -1
var weapon_type := ""

func configure(kind: String, index: int, current_item_id: int, current_weapon_type: String) -> void:
	slot_kind = kind
	slot_index = index
	item_id = current_item_id
	weapon_type = current_weapon_type
	custom_minimum_size = Vector2(82.0, 62.0)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.17, 0.2, 0.17, 1.0) if item_id >= 0 else Color(0.1, 0.12, 0.11, 1.0)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.65, 0.58, 0.36) if item_id >= 0 else Color(0.31, 0.34, 0.3)
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_right = 4
	style.corner_radius_bottom_left = 4
	style.content_margin_left = 3.0
	style.content_margin_top = 2.0
	style.content_margin_right = 3.0
	style.content_margin_bottom = 2.0
	add_theme_stylebox_override("panel", style)

	var contents := VBoxContainer.new()
	contents.add_theme_constant_override("separation", 0)
	add_child(contents)

	var icon := Control.new()
	icon.custom_minimum_size = Vector2(62.0, 34.0)
	icon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.visible = item_id >= 0
	if weapon_type == "knife":
		icon.set_script(KNIFE_ICON)
	elif weapon_type == "cardboard_sword":
		icon.set_script(CARDBOARD_SWORD_ICON)
	elif item_id >= 0:
		push_error("A shop slot received an unsupported weapon type: %s" % weapon_type)
	contents.add_child(icon)

	var label := Label.new()
	if weapon_type == "knife":
		label.text = "Bicska"
	elif weapon_type == "cardboard_sword":
		label.text = "láb"
	else:
		label.text = "Üres" if item_id < 0 else ""
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", SHOP_FONT)
	label.add_theme_font_size_override("font_size", 15)
	contents.add_child(label)

func _get_drag_data(_at_position: Vector2) -> Variant:
	if item_id < 0:
		return null
	var preview := Control.new()
	preview.set_script(KNIFE_ICON if weapon_type == "knife" else CARDBOARD_SWORD_ICON)
	preview.custom_minimum_size = custom_minimum_size
	set_drag_preview(preview)
	return {
		"source_kind": slot_kind,
		"source_index": slot_index,
		"item_id": item_id,
	}

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	var payload: Dictionary = data
	var source_kind := str(payload.get("source_kind", ""))
	if slot_kind == "equipment":
		return source_kind == "inventory" or source_kind == "equipment"
	return slot_kind == "inventory" and source_kind == "equipment"

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var payload: Dictionary = data
	item_dropped.emit(
		str(payload.get("source_kind", "")),
		int(payload.get("source_index", -1)),
		slot_kind,
		slot_index,
		int(payload.get("item_id", -1))
	)
