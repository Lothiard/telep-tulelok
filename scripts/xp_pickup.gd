extends Area2D

signal collected(amount: int)

@export var value := 200
var _starting_y := 0.0
var _time := 0.0

func configure(note_value: int, note_texture: Texture2D) -> void:
	value = note_value
	$Banknote.texture = note_texture
	$Banknote.scale = Vector2.ONE * (65.1 / note_texture.get_width())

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
