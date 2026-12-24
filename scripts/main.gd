extends Node

const PIXEL_BURST = preload("res://scripts/pixel_burst.gd")
const MUSIC_BUS_NAME = "TelepMusic"

@export var mob_scene: PackedScene
@export var xp_pickup_scene: PackedScene
var score := 0
var xp := 0
var xp_to_level := 100
var level := 1
var level_up_pending := false
var _music_bus_index := -1
var _music_filter_index := -1
var _music_base_volume := 0.0

func _ready() -> void:
	_music_bus_index = AudioServer.get_bus_index(MUSIC_BUS_NAME)
	if _music_bus_index == -1:
		AudioServer.add_bus()
		_music_bus_index = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(_music_bus_index, MUSIC_BUS_NAME)
		AudioServer.set_bus_send(_music_bus_index, "Master")

	var low_pass := AudioEffectLowPassFilter.new()
	low_pass.cutoff_hz = 3200.0
	_music_filter_index = AudioServer.get_bus_effect_count(_music_bus_index)
	AudioServer.add_bus_effect(_music_bus_index, low_pass)
	AudioServer.set_bus_effect_enabled(_music_bus_index, _music_filter_index, false)
	$Music.bus = MUSIC_BUS_NAME
	$Music.process_mode = Node.PROCESS_MODE_ALWAYS
	_music_base_volume = $Music.volume_db

func game_over() -> void:
	_set_music_muffled(false)
	$ScoreTimer.stop()
	$MobTimer.stop()
	$StartTimer.stop()
	$HUD.show_game_over()
	$Music.stop()
	$DeathSound.play()

func new_game() -> void:
	get_tree().paused = false
	_set_music_muffled(false)
	score = 0
	xp = 0
	level = 1
	level_up_pending = false
	$Player.start($StartPosition.position)
	$StartTimer.start()
	$HUD.update_score(score)
	$HUD.update_xp(xp, xp_to_level, level)
	$HUD.update_health($Player.health, $Player.max_health)
	$HUD.show_message("Jönnek a termelők!")
	get_tree().call_group("mobs", "queue_free")
	get_tree().call_group("xp_pickups", "queue_free")
	$Music.play()

func _on_mob_timer_timeout() -> void:
	var mob = mob_scene.instantiate()
	var mob_spawn_location = $MobPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()
	mob.position = mob_spawn_location.position
	add_child(mob)

func _on_score_timer_timeout() -> void:
	score += 1
	$HUD.update_score(score)

func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()

func drop_xp(world_position: Vector2, amount: int) -> void:
	var pickup = xp_pickup_scene.instantiate()
	pickup.position = world_position
	pickup.connect("collected", collect_xp)
	add_child(pickup)

func collect_xp(amount: int) -> void:
	if $Player.is_alive:
		xp += amount
		spawn_burst($Player.global_position, Color(1.0, 0.82, 0.2), 28, 180.0)
		if xp >= xp_to_level:
			xp -= xp_to_level
			level += 1
			level_up_pending = true
			spawn_burst(Vector2(get_viewport().get_visible_rect().size.x * 0.5, 28.0), Color(0.55, 1.0, 0.35), 80, 360.0, $HUD)
			_set_music_muffled(true)
			get_tree().paused = true
			$HUD.show_level_up()
		$HUD.update_xp(xp, xp_to_level, level)

func _on_level_up_closed() -> void:
	_set_music_muffled(false)
	if level_up_pending:
		level_up_pending = false
		if xp >= xp_to_level:
			xp -= xp_to_level
			level += 1
			level_up_pending = true
			_set_music_muffled(true)
			get_tree().paused = true
			$HUD.show_level_up()
		$HUD.update_xp(xp, xp_to_level, level)

func _set_music_muffled(muffled: bool) -> void:
	AudioServer.set_bus_effect_enabled(_music_bus_index, _music_filter_index, muffled)
	$Music.volume_db = _music_base_volume - 4.0 if muffled else _music_base_volume

func spawn_burst(world_position: Vector2, color: Color, count: int, speed: float, parent: Node = null) -> void:
	var burst = PIXEL_BURST.new()
	burst.setup(color, count, speed)
	var effect_parent := self if parent == null else parent
	effect_parent.add_child(burst)
	burst.position = world_position
