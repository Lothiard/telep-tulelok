extends Node

const PIXEL_BURST = preload("res://scripts/pixel_burst.gd")
const MUSIC_BUS_NAME = "TelepMusic"
const MUSIC_CLEAR_CUTOFF := 20500.0
const MUSIC_MUFFLED_CUTOFF := 3200.0
const MUSIC_TRANSITION_DURATION := 0.8
const BASE_XP_TO_LEVEL := 100
const WEAPON_KNIFE := "knife"
const WEAPON_KITCHEN_KNIFE := "kitchen_knife"
const WEAPON_CARDBOARD_SWORD := "cardboard_sword"
const WEAPON_METAL_PIPE := "metal_pipe"
const BANKNOTE_TEXTURES := [
	preload("res://assets/sprites/forint_1k.png"),
	preload("res://assets/sprites/forint_2k.png"),
	preload("res://assets/sprites/forint_5k.png"),
	preload("res://assets/sprites/forint_10k.png"),
	preload("res://assets/sprites/forint_20k.png"),
]
const BANKNOTE_XP_VALUES := [10, 20, 50, 100, 200]
const DEFAULT_BANKNOTE_WEIGHTS := [60, 25, 10, 4, 1]

@export var mob_scene: PackedScene
@export var xp_pickup_scene: PackedScene
var score := 0
var xp := 0
var xp_to_level := 100
var level := 1
var level_up_pending := false
var inventory_weapon_ids: Array[int] = []
var equipped_weapon_ids: Array[int] = [-1, -1, -1, 0, -1, -1]
var _weapon_types_by_id: Dictionary = {0: WEAPON_KNIFE}
var _next_weapon_id := 1
var _shop_offer_used := false
var _music_bus_index := -1
var _music_low_pass: AudioEffectLowPassFilter
var _music_base_volume := 0.0
var _music_transition: Tween

func _ready() -> void:
	_music_bus_index = AudioServer.get_bus_index(MUSIC_BUS_NAME)
	if _music_bus_index == -1:
		AudioServer.add_bus()
		_music_bus_index = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(_music_bus_index, MUSIC_BUS_NAME)
		AudioServer.set_bus_send(_music_bus_index, "Master")

	var low_pass := AudioEffectLowPassFilter.new()
	low_pass.cutoff_hz = MUSIC_CLEAR_CUTOFF
	_music_low_pass = low_pass
	var effect_index := AudioServer.get_bus_effect_count(_music_bus_index)
	AudioServer.add_bus_effect(_music_bus_index, low_pass)
	AudioServer.set_bus_effect_enabled(_music_bus_index, effect_index, true)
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
	xp_to_level = _xp_required_for_level(level)
	level_up_pending = false
	inventory_weapon_ids.clear()
	equipped_weapon_ids.assign([-1, -1, -1, 0, -1, -1])
	_weapon_types_by_id.clear()
	_weapon_types_by_id[0] = WEAPON_KNIFE
	_next_weapon_id = 1
	_shop_offer_used = false
	$Player.set_equipped_weapons(_weapon_types_for_slots(equipped_weapon_ids))
	$Player.start($StartPosition.position)
	$World.randomize_world()
	$StartTimer.start()
	$HUD.update_score(score)
	$HUD.update_xp(xp, xp_to_level, level)
	$HUD.update_health($Player.health, $Player.max_health)
	$HUD.show_message("Jönnek a termelők!")
	get_tree().call_group("mobs", "queue_free")
	get_tree().call_group("xp_pickups", "queue_free")
	$Music.play(2.0)

func _on_mob_timer_timeout() -> void:
	var mob = mob_scene.instantiate()
	add_child(mob)
	var half_view_size := get_viewport().get_visible_rect().size * 0.5
	var spawn_offset: Vector2
	match randi_range(0, 3):
		0:
			spawn_offset = Vector2(randf_range(-half_view_size.x, half_view_size.x), -half_view_size.y - 80.0)
		1:
			spawn_offset = Vector2(half_view_size.x + 80.0, randf_range(-half_view_size.y, half_view_size.y))
		2:
			spawn_offset = Vector2(randf_range(-half_view_size.x, half_view_size.x), half_view_size.y + 80.0)
		_:
			spawn_offset = Vector2(-half_view_size.x - 80.0, randf_range(-half_view_size.y, half_view_size.y))
	mob.global_position = $Player.global_position + spawn_offset

func _on_score_timer_timeout() -> void:
	score += 1
	$HUD.update_score(score)

func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()

func drop_banknote(world_position: Vector2, weights: Array[int] = []) -> void:
	var drop_weights: Array = DEFAULT_BANKNOTE_WEIGHTS if weights.is_empty() else weights
	if drop_weights.size() != BANKNOTE_XP_VALUES.size():
		push_error("Banknote drop weights must have one entry per denomination.")
		return

	var total_weight := 0
	for weight in drop_weights:
		if weight < 0:
			push_error("Banknote drop weights cannot be negative.")
			return
		total_weight += weight
	if total_weight == 0:
		push_error("At least one banknote drop weight must be greater than zero.")
		return

	var roll := randi_range(1, total_weight)
	var banknote_index := 0
	for index in range(drop_weights.size()):
		roll -= drop_weights[index]
		if roll <= 0:
			banknote_index = index
			break

	var pickup = xp_pickup_scene.instantiate()
	pickup.position = world_position
	pickup.call("configure", BANKNOTE_XP_VALUES[banknote_index], BANKNOTE_TEXTURES[banknote_index])
	pickup.connect("collected", collect_xp)
	add_child(pickup)

func collect_xp(amount: int) -> void:
	if $Player.is_alive:
		xp += amount
		spawn_burst($Player.global_position, Color(1.0, 0.82, 0.2), 28, 180.0)
		if xp >= xp_to_level:
			_begin_level_up_shop()
		$HUD.update_xp(xp, xp_to_level, level)

func _begin_level_up_shop() -> void:
	xp -= xp_to_level
	level += 1
	xp_to_level = _xp_required_for_level(level)
	level_up_pending = true
	_shop_offer_used = false
	spawn_burst(Vector2(get_viewport().get_visible_rect().size.x * 0.5, 28.0), Color(0.55, 1.0, 0.35), 80, 360.0, $HUD)
	_set_music_muffled(true)
	get_tree().paused = true
	_show_shop(true)

func _on_shop_offer_selected(weapon_type: String) -> void:
	if not level_up_pending or _shop_offer_used:
		return
	if weapon_type != WEAPON_KNIFE and weapon_type != WEAPON_KITCHEN_KNIFE and weapon_type != WEAPON_CARDBOARD_SWORD and weapon_type != WEAPON_METAL_PIPE:
		push_error("The shop selected an unsupported weapon type: %s" % weapon_type)
		return
	_weapon_types_by_id[_next_weapon_id] = weapon_type
	inventory_weapon_ids.append(_next_weapon_id)
	_next_weapon_id += 1
	_shop_offer_used = true
	_show_shop(false)

func _on_shop_item_dropped(source_kind: String, source_index: int, target_kind: String, target_index: int, item_id: int) -> void:
	var displaced_item := -1
	if source_kind == "inventory" and target_kind == "equipment":
		if source_index < 0 or source_index >= inventory_weapon_ids.size():
			return
		if target_index < 0 or target_index >= equipped_weapon_ids.size() or inventory_weapon_ids[source_index] != item_id:
			return
		inventory_weapon_ids.remove_at(source_index)
		displaced_item = equipped_weapon_ids[target_index]
		if displaced_item >= 0:
			inventory_weapon_ids.append(displaced_item)
		equipped_weapon_ids[target_index] = item_id
	elif source_kind == "equipment" and target_kind == "equipment":
		if source_index < 0 or source_index >= equipped_weapon_ids.size() or target_index < 0 or target_index >= equipped_weapon_ids.size():
			return
		if equipped_weapon_ids[source_index] != item_id:
			return
		if source_index == target_index:
			return
		displaced_item = equipped_weapon_ids[target_index]
		equipped_weapon_ids[target_index] = item_id
		equipped_weapon_ids[source_index] = displaced_item
	elif source_kind == "equipment" and target_kind == "inventory":
		if source_index < 0 or source_index >= equipped_weapon_ids.size() or equipped_weapon_ids[source_index] != item_id:
			return
		equipped_weapon_ids[source_index] = -1
		inventory_weapon_ids.append(item_id)
	else:
		return

	$Player.set_equipped_weapons(_weapon_types_for_slots(equipped_weapon_ids))
	_show_shop(not _shop_offer_used)

func _show_shop(offer_available: bool) -> void:
	$HUD.show_shop(level, inventory_weapon_ids, equipped_weapon_ids, _weapon_types_by_id, offer_available)

func _weapon_types_for_slots(item_ids: Array[int]) -> Array[String]:
	var weapon_types: Array[String] = []
	for item_id in item_ids:
		if item_id < 0:
			weapon_types.append("")
			continue
		if not _weapon_types_by_id.has(item_id):
			push_error("No weapon type is registered for weapon ID %d." % item_id)
			return []
		weapon_types.append(str(_weapon_types_by_id[item_id]))
	return weapon_types

func _on_shop_closed() -> void:
	_set_music_muffled(false)
	get_tree().paused = false
	if level_up_pending:
		level_up_pending = false
		if xp >= xp_to_level:
			_begin_level_up_shop()
	$HUD.update_xp(xp, xp_to_level, level)

func _set_music_muffled(muffled: bool) -> void:
	if _music_transition and _music_transition.is_running():
		_music_transition.kill()

	var target_cutoff := MUSIC_MUFFLED_CUTOFF if muffled else MUSIC_CLEAR_CUTOFF
	var target_volume := _music_base_volume - 4.0 if muffled else _music_base_volume
	_music_transition = create_tween()
	_music_transition.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_music_transition.set_trans(Tween.TRANS_LINEAR)
	_music_transition.tween_property(_music_low_pass, "cutoff_hz", target_cutoff, MUSIC_TRANSITION_DURATION)
	_music_transition.parallel().tween_property($Music, "volume_db", target_volume, MUSIC_TRANSITION_DURATION)

func _xp_required_for_level(current_level: int) -> int:
	return BASE_XP_TO_LEVEL * current_level

func spawn_burst(world_position: Vector2, color: Color, count: int, speed: float, parent: Node = null) -> void:
	var burst = PIXEL_BURST.new()
	burst.setup(color, count, speed)
	var effect_parent := self if parent == null else parent
	effect_parent.add_child(burst)
	burst.position = world_position
