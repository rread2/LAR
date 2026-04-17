extends CharacterBody2D

# Level widthD 6552 (7× height 720, +30% X); move twice as fast as original 45s cross
const MOVE_SPEED := (5040.0 / 45.0) * 2.0 * 0.9  # -10%
const SPRINT_MULTIPLIER := 1.7
const SPRINT_ENDURANCE_MAX := 100.0
const SPRINT_DRAIN_PER_SEC := 55.0
const SPRINT_RECHARGE_PER_SEC := 3.6
const SPRINT_RECHARGE_DELAY_SEC := 10.0
const DIFFICULT_TERRAIN_SPEED_MULT := 0.6
const PLAYER_COLOR := Color(0.2, 0.6, 0.9)
# Solid yellow while immune (drawn directly, not modulate tint)
const IMMUNE_BODY_COLOR := Color(1.0, 0.9, 0.05)
# Last two seconds of immunity: alternate normal vs yellow each period (ms) for a visible flash
const IMMUNITY_END_FLASH_WINDOW_MSEC := 2000
const IMMUNITY_END_FLASH_PERIOD_MSEC := 120
const PLAYER_SIZE := 16.0
const PLAYER_COLORS := {
	"Cyan": Color(0.2, 0.85, 0.9),
	"Magenta": Color(0.9, 0.2, 0.85),
	"Olive": Color(0.5, 0.5, 0.15),
	"Black": Color(0.05, 0.05, 0.05),
	"White": Color(0.95, 0.95, 0.95),
	"Blue": Color(0.2, 0.45, 0.95),
	"Green": Color(0.2, 0.75, 0.3),
	"Pink": Color(1.0, 0.55, 0.75),
	"Brown": Color(0.5, 0.3, 0.18),
	"Lavender": Color(0.72, 0.58, 0.95)
}

var strikes: int = 0
var immune_until_msec: int = 0
var eliminated: bool = false
# Synced from server; guard eliminates when strikes >= this (base 3, +5 per P press)
var elimination_strike_threshold: int = 3
var player_color: Color = PLAYER_COLOR
var sprint_endurance: float = SPRINT_ENDURANCE_MAX
var sprint_endurance_ratio: float = 1.0
var sprint_exhausted: bool = false
var sprint_recharge_delay_remaining: float = 0.0
var _was_sprinting_last_frame: bool = false
var _was_touching_obstacle_last_frame: bool = false

var _sync_position := Vector2.ZERO
var _was_immune_visual: bool = false

@onready var _hit_sound: AudioStreamPlayer2D = $HitSound


func _create_glass_shatter_stream() -> AudioStreamWAV:
	var duration_sec := 0.3
	var sample_rate := 22050
	var sample_count: int = int(duration_sec * float(sample_rate))
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 911
	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var env := exp(-t * 11.0)
		var crackle := (rng.randf() * 2.0 - 1.0) * env * 0.5
		var tink1 := sin(t * TAU * 4800.0) * exp(-t * 22.0) * 0.22
		var tink2 := sin(t * TAU * 7200.0) * exp(-t * 32.0) * 0.18
		var tink3 := sin(t * TAU * 3100.0 * (1.0 + 0.4 * sin(t * TAU * 80.0))) * exp(-t * 18.0) * 0.12
		var s := clampf(crackle + tink1 + tink2 + tink3, -1.0, 1.0)
		var sample_i := int(s * 28000.0)
		data[i * 2] = sample_i & 0xFF
		data[i * 2 + 1] = (sample_i >> 8) & 0xFF
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream


func _draw() -> void:
	var color: Color
	if eliminated:
		color = Color(0.3, 0.3, 0.3)
	elif Time.get_ticks_msec() < immune_until_msec:
		var now_m: int = Time.get_ticks_msec()
		var remaining: int = immune_until_msec - now_m
		if remaining <= IMMUNITY_END_FLASH_WINDOW_MSEC:
			var flash_phase: int = int(now_m / IMMUNITY_END_FLASH_PERIOD_MSEC) % 2
			color = player_color if flash_phase == 0 else IMMUNE_BODY_COLOR
		else:
			color = IMMUNE_BODY_COLOR
	else:
		color = player_color
	# Side-view person: head, torso, arms, legs
	# Head
	draw_circle(Vector2(0.0, -10.0), 6.0, color)
	# Torso (shoulders to hips)
	var torso := PackedVector2Array([
		Vector2(-5.0, -4.0),
		Vector2(5.0, -4.0),
		Vector2(6.0, 8.0),
		Vector2(-6.0, 8.0)
	])
	draw_colored_polygon(torso, color)
	# Arms hanging straight down at the sides
	draw_rect(Rect2(-8.0, -2.0, 3.5, 10.0), color)
	draw_rect(Rect2(4.5, -2.0, 3.5, 10.0), color)
	# Legs (side view: two vertical strips)
	draw_rect(Rect2(-5.0, 8.0, 3.0, 10.0), color)
	draw_rect(Rect2(2.0, 8.0, 3.0, 10.0), color)


func _get_game() -> Node:
	return get_tree().current_scene


func _is_obstacle_collider(collider: Object) -> bool:
	if collider == null:
		return false
	if collider.has_method("get_obstacle_size_for_network"):
		return true
	return false


func _is_outer_obstacle_collision(col: KinematicCollision2D) -> bool:
	if col == null:
		return false
	var collider: Object = col.get_collider()
	if not _is_obstacle_collider(collider):
		return false
	var shape_index := -1
	if col.has_method("get_collider_shape_index"):
		shape_index = col.get_collider_shape_index()
	if shape_index < 0:
		return true
	if not collider.has_method("shape_find_owner") or not collider.has_method("shape_owner_get_owner"):
		return true
	var owner_id: int = collider.shape_find_owner(shape_index)
	if owner_id < 0:
		return true
	var owner_node: Node = collider.shape_owner_get_owner(owner_id)
	if owner_node == null:
		return true
	var shape_name := String(owner_node.name)
	return shape_name == "Shape" or shape_name.begins_with("RingWall") or shape_name.begins_with("ObstacleCol")


func _is_touching_obstacle_this_frame() -> bool:
	var hits := get_slide_collision_count()
	for i in range(hits):
		var col := get_slide_collision(i)
		if _is_outer_obstacle_collision(col):
			return true
	return false


func _guard_hit_screen_and_sound(play_glass_shatter: bool) -> void:
	if not play_glass_shatter:
		return
	if is_multiplayer_authority():
		var game := _get_game()
		if game and game.has_method("flash_hit_screen"):
			game.flash_hit_screen()
	if _hit_sound and _hit_sound.stream:
		_hit_sound.play()


func _tween_white_hit_flash() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color(2.5, 2.5, 2.5), 0.1)
	tween.tween_property(self, "modulate", Color(1, 1, 1), 0.08)
	queue_redraw()


func _play_hit_sound_triple_burst() -> void:
	if not _hit_sound or not _hit_sound.stream:
		return
	const gap_sec := 0.055
	_hit_sound.play()
	var tw := create_tween()
	tw.tween_interval(gap_sec)
	tw.tween_callback(_hit_sound.play)
	tw.tween_interval(gap_sec)
	tw.tween_callback(_hit_sound.play)


func _ready() -> void:
	# Never treat moving bodies as platforms; prevents inheriting peer movement.
	platform_floor_layers = 0
	platform_wall_layers = 0
	if _hit_sound:
		_hit_sound.stream = _create_glass_shatter_stream()
	if name.is_valid_int():
		set_multiplayer_authority(int(name))
	if not is_multiplayer_authority():
		_sync_position = position


func _physics_process(delta: float) -> void:
	if eliminated:
		velocity = Vector2.ZERO
		return
	var game = _get_game()
	if game.get("_game_won") and game._game_won or game.get("_game_failed") and game._game_failed:
		velocity = Vector2.ZERO
		return
	if is_multiplayer_authority():
		var input_dir := Vector2.ZERO
		if Input.is_action_pressed("move_right"):
			input_dir.x += 1.0
		if Input.is_action_pressed("move_left"):
			input_dir.x -= 1.0
		if Input.is_action_pressed("move_down"):
			input_dir.y += 1.0
		if Input.is_action_pressed("move_up"):
			input_dir.y -= 1.0

		var effective_speed := MOVE_SPEED
		var level_node := get_tree().current_scene.get_node_or_null("Level")
		if level_node and level_node.has_method("is_position_in_difficult_terrain") and level_node.is_position_in_difficult_terrain(global_position):
			effective_speed *= DIFFICULT_TERRAIN_SPEED_MULT
		var is_moving := input_dir != Vector2.ZERO
		var sprint_held := Input.is_action_pressed("sprint") or Input.is_key_pressed(KEY_SHIFT)
		if sprint_held:
			sprint_recharge_delay_remaining = SPRINT_RECHARGE_DELAY_SEC
		elif sprint_recharge_delay_remaining > 0.0:
			sprint_recharge_delay_remaining = maxf(0.0, sprint_recharge_delay_remaining - delta)
		var can_sprint := sprint_endurance > 0.0
		var is_sprinting := is_moving and sprint_held and can_sprint
		if is_sprinting and not _was_sprinting_last_frame:
			var g3 = _get_game()
			if multiplayer.is_server():
				g3.schedule_player_guard_effect_delayed("sprint_start", int(name))
			else:
				g3.request_schedule_player_guard_effect_delayed.rpc_id(1, "sprint_start")
		if is_sprinting:
			effective_speed *= SPRINT_MULTIPLIER
			sprint_endurance = maxf(0.0, sprint_endurance - SPRINT_DRAIN_PER_SEC * delta)
		else:
			if sprint_recharge_delay_remaining <= 0.0:
				sprint_endurance = minf(SPRINT_ENDURANCE_MAX, sprint_endurance + SPRINT_RECHARGE_PER_SEC * delta)
		sprint_exhausted = sprint_endurance <= 0.0
		sprint_endurance_ratio = sprint_endurance / SPRINT_ENDURANCE_MAX
		_was_sprinting_last_frame = is_sprinting
		velocity = input_dir.normalized() * effective_speed
		move_and_slide()
		var touching_obstacle := _is_touching_obstacle_this_frame()
		if touching_obstacle and not _was_touching_obstacle_last_frame:
			var g4 = _get_game()
			if multiplayer.is_server():
				g4.schedule_player_guard_effect_delayed("obstacle_touch", int(name))
			else:
				g4.request_schedule_player_guard_effect_delayed.rpc_id(1, "obstacle_touch")
		_was_touching_obstacle_last_frame = touching_obstacle

		update_position.rpc(position)

		# Mission 2: transfer briefcase when adjacent to another player
		if Lobby.selected_mission == 2 and int(name) == _get_game()._briefcase_carrier_peer_id:
			if Input.is_action_just_pressed("transfer_briefcase"):
				_get_game().request_transfer_briefcase.rpc_id(1)
		# Activate 2 closest pedestrians per player as hunters (T key)
		if Input.is_action_just_pressed("activate_hunters"):
			_get_game().request_activate_hunters.rpc_id(1)
		# P: +5 guard hits before elimination (server-authoritative)
		if Input.is_action_just_pressed("extra_hits"):
			var g = _get_game()
			if multiplayer.is_server():
				g.apply_extra_hits_for_peer(int(name))
			else:
				g.request_extra_hits.rpc_id(1)
		if Input.is_action_just_pressed("trigger_guard_swivel"):
			var g2 = _get_game()
			if g2 and g2.has_method("request_guard_swivel_near_players"):
				g2.request_guard_swivel_near_players()
	else:
		# Server must use the latest synced position for guard sight / raycasts. Lerp looks smooth on
		# clients watching remote players but lags server truth vs the owning client's real position,
		# so non-host players saw cones "wrong" relative to when strikes registered.
		if multiplayer.is_server():
			position = _sync_position
		else:
			position = position.lerp(_sync_position, 15.0 * delta)
	if not eliminated:
		var now_m := Time.get_ticks_msec()
		var immune := now_m < immune_until_msec
		if immune:
			queue_redraw()
			_was_immune_visual = true
		elif _was_immune_visual:
			_was_immune_visual = false
			queue_redraw()


@rpc("any_peer", "unreliable_ordered")
func update_position(pos: Vector2) -> void:
	_sync_position = pos


@rpc("any_peer", "call_local", "reliable")
func set_spawn_position(pos: Vector2) -> void:
	position = pos
	_sync_position = pos


@rpc("any_peer", "call_local", "reliable")
func set_player_color_by_name(color_name: String) -> void:
	player_color = PLAYER_COLORS.get(color_name, PLAYER_COLOR)
	queue_redraw()


@rpc("any_peer", "call_local", "reliable")
func flash(play_glass_shatter: bool = false) -> void:
	_guard_hit_screen_and_sound(play_glass_shatter)
	# Brief white hit; modulate returns to neutral so immune color is pure yellow from _draw
	_tween_white_hit_flash()


## Server-only strike path: one RPC so strikes, immunity tint, screen flash, and hit sound stay aligned on clients.
@rpc("any_peer", "call_local", "reliable")
func apply_guard_strike_feedback(s: int, until_msec: int, play_glass_shatter: bool) -> void:
	strikes = s
	immune_until_msec = until_msec
	queue_redraw()
	_guard_hit_screen_and_sound(play_glass_shatter)
	_tween_white_hit_flash()


@rpc("any_peer", "call_local", "reliable")
func set_elimination_strike_threshold(t: int) -> void:
	elimination_strike_threshold = t


@rpc("any_peer", "call_local", "reliable")
func set_strikes_and_immunity(s: int, until_msec: int) -> void:
	strikes = s
	immune_until_msec = until_msec
	queue_redraw()


@rpc("any_peer", "call_local", "reliable")
func eliminate() -> void:
	if is_multiplayer_authority():
		var game := _get_game()
		if game and game.has_method("flash_eliminate_screen"):
			game.flash_eliminate_screen()
	_play_hit_sound_triple_burst()
	_was_immune_visual = false
	eliminated = true
	velocity = Vector2.ZERO
	modulate = Color(0.5, 0.5, 0.5)
	queue_redraw()
