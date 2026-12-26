extends Control

signal offer_selected(weapon_type: String)
signal item_dropped(source_kind: String, source_index: int, target_kind: String, target_index: int, item_id: int)
signal continue_pressed

const SHOP_SLOT = preload("res://scripts/shop_slot.gd")
const KNIFE_ICON = preload("res://scripts/knife_icon.gd")
const KITCHEN_KNIFE_ICON = preload("res://scripts/kitchen_knife_icon.gd")
const CARDBOARD_SWORD_ICON = preload("res://scripts/cardboard_sword_icon.gd")
const METAL_PIPE_ICON = preload("res://scripts/metal_pipe_icon.gd")
const SILHOUETTE = preload("res://scripts/shop_silhouette.gd")
const INVENTORY_GRID = preload("res://scripts/shop_inventory_grid.gd")
const SHOP_FONT = preload("res://assets/fonts/Xolonium-Regular.ttf")
const OFFER_CARD_COUNT := 3
const OFFER_WEAPON_TYPES := ["knife", "kitchen_knife", "cardboard_sword", "metal_pipe"]

var _level_label: Label
var _offer_instruction: Label
var _offer_buttons: Array[Button] = []
var _offer_names: Array[Label] = []
var _offer_icons: Array[Control] = []
var _offer_weapon_types: Array[String] = []
var _offers_level := -1
var _inventory_row
var _left_slots: VBoxContainer
var _right_slots: VBoxContainer
var _continue_button: Button
var _level := 1
var _inventory_items: Array[int] = []
var _equipped_slots: Array[int] = []
var _weapon_types_by_id: Dictionary = {}
var _offer_available := true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	resized.connect(_update_inventory_columns)
	_update_inventory_columns()

func open_shop(level: int, inventory_items: Array[int], equipped_slots: Array[int], weapon_types_by_id: Dictionary, offer_available: bool) -> void:
	_level = level
	_inventory_items = inventory_items.duplicate()
	_equipped_slots = equipped_slots.duplicate()
	_weapon_types_by_id = weapon_types_by_id.duplicate()
	_offer_available = offer_available
	if _offers_level != level:
		_offers_level = level
		_offer_weapon_types = _randomize_offer_types()
		_refresh_offer_cards()
	_refresh_shop()
	show()

func _build_ui() -> void:
	var dimmer := ColorRect.new()
	dimmer.color = Color(0.035, 0.045, 0.04, 0.94)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	_set_full_rect(dimmer)
	add_child(dimmer)

	var title := _make_label("BOLT", 38)
	title.add_theme_color_override("font_color", Color(0.95, 0.79, 0.42))
	_set_anchors(title, 0.025, 0.012, 0.55, 0.075)
	add_child(title)

	_build_offers_panel()
	_build_stats_panel()
	_build_inventory_panel()
	_build_equipment_panel()

func _build_offers_panel() -> void:
	var panel := _make_panel()
	_set_anchors(panel, 0.02, 0.08, 0.74, 0.70)
	add_child(panel)

	var contents := VBoxContainer.new()
	contents.add_theme_constant_override("separation", 10)
	panel.add_child(contents)

	_offer_instruction = _make_label("Válassz egy fegyvert!", 23)
	contents.add_child(_offer_instruction)

	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 12)
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	contents.add_child(cards)

	for index in range(OFFER_CARD_COUNT):
		var card := _make_panel(true)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cards.add_child(card)

		var card_contents := VBoxContainer.new()
		card_contents.alignment = BoxContainer.ALIGNMENT_CENTER
		card_contents.add_theme_constant_override("separation", 12)
		card.add_child(card_contents)

		var weapon_name := _make_label("", 27)
		weapon_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card_contents.add_child(weapon_name)
		_offer_names.append(weapon_name)

		var icon := Control.new()
		icon.custom_minimum_size = Vector2(130.0, 170.0)
		icon.size_flags_vertical = Control.SIZE_EXPAND_FILL
		icon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_contents.add_child(icon)
		_offer_icons.append(icon)

		var button := Button.new()
		button.text = "Választ"
		button.custom_minimum_size = Vector2(0.0, 58.0)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_override("font", SHOP_FONT)
		button.add_theme_font_size_override("font_size", 21)
		_style_button(button)
		button.pressed.connect(_on_offer_pressed.bind(index))
		card_contents.add_child(button)
		_offer_buttons.append(button)

func _build_stats_panel() -> void:
	var panel := _make_panel()
	_set_anchors(panel, 0.76, 0.08, 0.98, 0.70)
	add_child(panel)

	var contents := VBoxContainer.new()
	contents.add_theme_constant_override("separation", 18)
	panel.add_child(contents)

	var heading := _make_label("ÁLLAPOT", 23)
	contents.add_child(heading)

	_level_label = _make_label("", 20)
	contents.add_child(_level_label)

func _build_inventory_panel() -> void:
	var panel := _make_panel()
	_set_anchors(panel, 0.02, 0.72, 0.54, 0.98)
	add_child(panel)

	var contents := VBoxContainer.new()
	contents.add_theme_constant_override("separation", 6)
	panel.add_child(contents)

	var heading_row := HBoxContainer.new()
	contents.add_child(heading_row)

	var heading := _make_label("TÁRGYAK", 21)
	heading_row.add_child(heading)

	var drag_hint := _make_label("Húzd a fegyvereket a felszerelésbe.", 14)
	drag_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	drag_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading_row.add_child(drag_hint)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	contents.add_child(scroll)

	_inventory_row = INVENTORY_GRID.new()
	_inventory_row.columns = 10
	_inventory_row.add_theme_constant_override("h_separation", 6)
	_inventory_row.add_theme_constant_override("v_separation", 6)
	_inventory_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inventory_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_inventory_row.connect("item_dropped", _on_slot_item_dropped)
	scroll.add_child(_inventory_row)

func _build_equipment_panel() -> void:
	var panel := _make_panel()
	_set_anchors(panel, 0.56, 0.72, 0.98, 0.98)
	add_child(panel)

	var contents := VBoxContainer.new()
	contents.add_theme_constant_override("separation", 4)
	panel.add_child(contents)

	var heading := _make_label("FELSZERELÉS", 21)
	contents.add_child(heading)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	contents.add_child(row)

	_left_slots = VBoxContainer.new()
	_left_slots.add_theme_constant_override("separation", 3)
	_left_slots.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_left_slots)

	var silhouette := Control.new()
	silhouette.set_script(SILHOUETTE)
	silhouette.custom_minimum_size = Vector2(74.0, 160.0)
	silhouette.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	silhouette.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	silhouette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(silhouette)

	_right_slots = VBoxContainer.new()
	_right_slots.add_theme_constant_override("separation", 3)
	_right_slots.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_right_slots)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)

	var button_column := VBoxContainer.new()
	button_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(button_column)

	var button_spacer := Control.new()
	button_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button_column.add_child(button_spacer)

	_continue_button = Button.new()
	_continue_button.custom_minimum_size = Vector2(142.0, 56.0)
	_continue_button.add_theme_font_override("font", SHOP_FONT)
	_continue_button.add_theme_font_size_override("font_size", 20)
	_style_button(_continue_button)
	_continue_button.pressed.connect(_on_continue_pressed)
	button_column.add_child(_continue_button)

func _refresh_shop() -> void:
	_level_label.text = "Szint: %d" % _level
	_offer_instruction.text = "Válassz egy fegyvert!" if _offer_available else "Ebben a boltban már választottál."
	_continue_button.text = "Bolt kihagyása" if _offer_available else "Tovább"
	for button in _offer_buttons:
		button.disabled = not _offer_available
	_refresh_inventory()
	_refresh_equipment()

func _refresh_offer_cards() -> void:
	if _offer_weapon_types.size() != OFFER_CARD_COUNT:
		push_error("The shop must generate exactly three weapon offers.")
		return
	for index in range(OFFER_CARD_COUNT):
		var weapon_type := _offer_weapon_types[index]
		_offer_names[index].text = _weapon_name(weapon_type)
		_offer_icons[index].set_script(_weapon_icon_script(weapon_type))
		_offer_icons[index].queue_redraw()

func _randomize_offer_types() -> Array[String]:
	var available_types: Array[String] = []
	for weapon_type in OFFER_WEAPON_TYPES:
		available_types.append(weapon_type)
	available_types.shuffle()
	var randomized_types: Array[String] = []
	for index in range(mini(OFFER_CARD_COUNT, available_types.size())):
		randomized_types.append(available_types[index])
	return randomized_types

func _update_inventory_columns() -> void:
	if _inventory_row == null:
		return
	var available_width := get_viewport().get_visible_rect().size.x * 0.52 - 40.0
	_inventory_row.columns = maxi(1, int(floor((available_width + 6.0) / 88.0)))

func _refresh_inventory() -> void:
	_clear_children(_inventory_row)
	if _inventory_items.is_empty():
		var empty_label := _make_label("A táska üres.", 17)
		empty_label.custom_minimum_size = Vector2(210.0, 40.0)
		empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_inventory_row.add_child(empty_label)

	for index in range(_inventory_items.size()):
		var item_id: int = _inventory_items[index]
		var weapon_type := _weapon_type_for_id(item_id)
		if weapon_type.is_empty():
			continue
		var slot = SHOP_SLOT.new()
		slot.configure("inventory", index, item_id, weapon_type)
		slot.item_dropped.connect(_on_slot_item_dropped)
		_inventory_row.add_child(slot)

func _refresh_equipment() -> void:
	_clear_children(_left_slots)
	_clear_children(_right_slots)
	for slot_index in range(6):
		var slot = SHOP_SLOT.new()
		var item_id: int = _equipped_slots[slot_index] if slot_index < _equipped_slots.size() else -1
		var weapon_type := "" if item_id < 0 else _weapon_type_for_id(item_id)
		slot.configure("equipment", slot_index, item_id, weapon_type)
		slot.item_dropped.connect(_on_slot_item_dropped)
		if slot_index < 3:
			_left_slots.add_child(slot)
		else:
			_right_slots.add_child(slot)

func _on_offer_pressed(card_index: int) -> void:
	if _offer_available and card_index >= 0 and card_index < _offer_weapon_types.size():
		offer_selected.emit(_offer_weapon_types[card_index])

func _on_slot_item_dropped(source_kind: String, source_index: int, target_kind: String, target_index: int, item_id: int) -> void:
	item_dropped.emit(source_kind, source_index, target_kind, target_index, item_id)

func _on_continue_pressed() -> void:
	continue_pressed.emit()

func _weapon_type_for_id(item_id: int) -> String:
	var weapon_type := str(_weapon_types_by_id.get(item_id, ""))
	if weapon_type != "knife" and weapon_type != "kitchen_knife" and weapon_type != "cardboard_sword" and weapon_type != "metal_pipe":
		push_error("No supported weapon type is registered for weapon ID %d." % item_id)
		return ""
	return weapon_type

func _weapon_name(weapon_type: String) -> String:
	if weapon_type == "knife":
		return "Bicska"
	if weapon_type == "kitchen_knife":
		return "Konyhakés"
	if weapon_type == "cardboard_sword":
		return "láb"
	if weapon_type == "metal_pipe":
		return "Fémcső"
	push_error("The shop cannot display unsupported weapon type: %s" % weapon_type)
	return ""

func _weapon_icon_script(weapon_type: String) -> Script:
	if weapon_type == "knife":
		return KNIFE_ICON
	if weapon_type == "kitchen_knife":
		return KITCHEN_KNIFE_ICON
	if weapon_type == "cardboard_sword":
		return CARDBOARD_SWORD_ICON
	if weapon_type == "metal_pipe":
		return METAL_PIPE_ICON
	push_error("The shop has no icon for weapon type: %s" % weapon_type)
	return null

func _clear_children(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func _make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", SHOP_FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.9, 0.91, 0.83))
	return label

func _make_panel(card: bool = false) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.105, 0.13, 0.115, 0.98) if not card else Color(0.14, 0.17, 0.145, 1.0)
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	style.border_color = Color(0.47, 0.43, 0.29) if not card else Color(0.67, 0.57, 0.34)
	style.corner_radius_top_left = 5
	style.corner_radius_top_right = 5
	style.corner_radius_bottom_right = 5
	style.corner_radius_bottom_left = 5
	style.content_margin_left = 12.0
	style.content_margin_top = 10.0
	style.content_margin_right = 12.0
	style.content_margin_bottom = 10.0
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _style_button(button: Button) -> void:
	for style_name in ["normal", "hover", "pressed", "disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.32, 0.36, 0.24) if style_name != "disabled" else Color(0.18, 0.2, 0.18)
		style.border_width_left = 2
		style.border_width_top = 2
		style.border_width_right = 2
		style.border_width_bottom = 2
		style.border_color = Color(0.78, 0.68, 0.42)
		style.content_margin_left = 10.0
		style.content_margin_top = 6.0
		style.content_margin_right = 10.0
		style.content_margin_bottom = 6.0
		button.add_theme_stylebox_override(style_name, style)

func _set_full_rect(control: Control) -> void:
	_set_anchors(control, 0.0, 0.0, 1.0, 1.0)

func _set_anchors(control: Control, left: float, top: float, right: float, bottom: float) -> void:
	control.anchor_left = left
	control.anchor_top = top
	control.anchor_right = right
	control.anchor_bottom = bottom
	control.offset_left = 0.0
	control.offset_top = 0.0
	control.offset_right = 0.0
	control.offset_bottom = 0.0
