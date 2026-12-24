extends Node2D

var _color := Color.WHITE
var _particles: Array[Dictionary] = []
var _lifetime := 0.65
var _elapsed := 0.0

func setup(color: Color, count: int, speed: float) -> void:
	_color = color
	process_mode = Node.PROCESS_MODE_ALWAYS
	for _index in count:
		var angle := randf_range(0.0, TAU)
		var velocity := Vector2.RIGHT.rotated(angle) * randf_range(speed * 0.35, speed)
		_particles.append({
			"position": Vector2.ZERO,
			"velocity": velocity,
			"size": randi_range(2, 5),
		})

func _process(delta: float) -> void:
	_elapsed += delta
	for particle in _particles:
		var velocity: Vector2 = particle["velocity"]
		var particle_position: Vector2 = particle["position"]
		velocity.y += 260.0 * delta
		particle_position += velocity * delta
		particle["velocity"] = velocity
		particle["position"] = particle_position
	queue_redraw()
	if _elapsed >= _lifetime:
		queue_free()

func _draw() -> void:
	var alpha := 1.0 - _elapsed / _lifetime
	for particle in _particles:
		var size: int = particle["size"]
		var particle_position: Vector2 = particle["position"]
		draw_rect(Rect2(particle_position, Vector2(size, size)), Color(_color, alpha))
