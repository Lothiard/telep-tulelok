extends CanvasLayer

signal start_game
signal level_up_closed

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

func show_level_up() -> void:
	$LevelUpOverlay.show()
	$LevelUpOverlay/CenterContainer/Panel/Contents/LevelUpButton.grab_focus()

func _on_start_button_pressed() -> void:
	$StartButton.hide()
	start_game.emit()

func _on_message_timer_timeout() -> void:
	$Message.hide()

func _on_level_up_button_pressed() -> void:
	$LevelUpOverlay.hide()
	get_tree().paused = false
	level_up_closed.emit()
