extends CanvasLayer

signal start_game
signal shop_offer_selected(weapon_type: String)
signal shop_item_dropped(source_kind: String, source_index: int, target_kind: String, target_index: int, item_id: int)
signal shop_closed

func _ready() -> void:
	$ShopUI.offer_selected.connect(_on_shop_offer_selected)
	$ShopUI.item_dropped.connect(_on_shop_item_dropped)
	$ShopUI.continue_pressed.connect(_on_shop_continue_pressed)

func show_message(text):
	$Message.text = text
	$Message.show()
	$MessageTimer.start()

func show_game_over():
	show_message("Vesztettél")
	await $MessageTimer.timeout

	$Message.text = "Telep Túlélők"
	$Message.show()

	await get_tree().create_timer(1.0).timeout
	$StartButton.show()

func update_score(score):
	$ScoreLabel.text = str(score)

func update_xp(current_xp: int, xp_goal: int, current_level: int) -> void:
	$XPBar.max_value = xp_goal
	$XPBar.value = current_xp
	$XPLabel.text = "%d. szint" % current_level

func update_health(current_health: int, maximum_health: int) -> void:
	$HealthHearts.set_health(current_health, maximum_health)

func show_shop(level: int, inventory_items: Array[int], equipped_slots: Array[int], weapon_types_by_id: Dictionary, offer_available: bool) -> void:
	$ShopUI.open_shop(level, inventory_items, equipped_slots, weapon_types_by_id, offer_available)

func _on_start_button_pressed() -> void:
	$StartButton.hide()
	start_game.emit()

func _on_message_timer_timeout() -> void:
	$Message.hide()

func _on_shop_offer_selected(weapon_type: String) -> void:
	shop_offer_selected.emit(weapon_type)

func _on_shop_item_dropped(source_kind: String, source_index: int, target_kind: String, target_index: int, item_id: int) -> void:
	shop_item_dropped.emit(source_kind, source_index, target_kind, target_index, item_id)

func _on_shop_continue_pressed() -> void:
	$ShopUI.hide()
	shop_closed.emit()
