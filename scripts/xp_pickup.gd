extends Area2D

signal collected(amount: int)

@export var value := 25
var _starting_y := 0.0
var _time := 0.0

func _ready() -> void:
	add_to_group("xp_pickups")
	_starting_y = position.y

func _process(delta: float) -> void:
	_time += delta
	position.y = _starting_y + sin(_time * 3.0) * 5.0

func _on_area_entered(area: Area2D) -> void:
	if not area.is_in_group("player"):
		return
	collected.emit(value)
	queue_free()
