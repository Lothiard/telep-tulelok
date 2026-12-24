extends Control

const HEART_PIXELS := [
	"01100110",
	"11111111",
	"11111111",
	"11111111",
	"01111110",
	"00111100",
	"00011000",
]

var _health := 5
var _maximum_health := 5
const CELL_SIZE := 3.0
const HEART_GAP := 6.0

func set_health(current_health: int, maximum_health: int) -> void:
	_health = clampi(current_health, 0, maximum_health)
	_maximum_health = maximum_health
	queue_redraw()

func _draw() -> void:
	if _maximum_health <= 0:
		return
	var heart_width := HEART_PIXELS[0].length() * CELL_SIZE
	var total_width := _maximum_health * heart_width + (_maximum_health - 1) * HEART_GAP
	var start_x := (size.x - total_width) * 0.5
	var start_y := (size.y - HEART_PIXELS.size() * CELL_SIZE) * 0.5

	for heart_index in _maximum_health:
		var is_full := heart_index < _health
		for row_index in HEART_PIXELS.size():
			var row: String = HEART_PIXELS[row_index]
			for column_index in row.length():
				if row.substr(column_index, 1) != "1":
					continue
				var color := Color(0.9, 0.12, 0.16) if is_full else Color(0.2, 0.2, 0.23)
				if is_full and row_index == 1 and column_index in [1, 2, 5, 6]:
					color = Color(1.0, 0.45, 0.42)
				elif is_full and row_index >= 4:
					color = Color(0.62, 0.06, 0.11)
				draw_rect(
					Rect2(
						start_x + heart_index * (heart_width + HEART_GAP) + column_index * CELL_SIZE,
						start_y + row_index * CELL_SIZE,
						CELL_SIZE,
						CELL_SIZE
					),
					color
				)
