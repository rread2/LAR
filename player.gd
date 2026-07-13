extends CharacterBody2D

# Level play width 8058.4686 (7007.364 × 1.15); height 1440; move twice as fast as original 45s cross
const MISSION_SPEED_MULT := 0.85  # -15% mission movement speed
const MOVE_SPEED := (5040.0 / 45.0) * 2.0 * 0.9 * MISSION_SPEED_MULT  # -10% then -15%
const SPRINT_MULTIPLIER := 1.4
const SPRINT_ENDURANCE_MAX := 100.0
const SPRINT_DRAIN_PER_SEC := 55.0
const SPRINT_RECHARGE_PER_SEC := 3.6
const SPRINT_RECHARGE_DELAY_SEC := 5.0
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
	"Olive": Color(0.34, 0.36, 0.09),
	"Light Gray": Color(0.75, 0.75, 0.78),
	"Black": Color(0.75, 0.75, 0.78),
	"White": Color(0.95, 0.95, 0.95),
	"Blue": Color(0.2, 0.45, 0.95),
	"Green": Color(0.2, 0.75, 0.3),
	"Pink": Color(1.0, 0.55, 0.75),
	"Brown": Color(0.5, 0.3, 0.18),
	"Lavender": Color(0.72, 0.58, 0.95),
	"Orange": Color(1.0, 0.5, 0.08),
	"Red": Color(0.92, 0.12, 0.12),
	"Yellow": Color(0.98, 0.9, 0.15),
}
const HIT_FLASH_MODULATE_DEFAULT := Color(2.5, 2.5, 2.5)
## Mission 4 sidescroller movement.
const SIDESCROLL_GRAVITY := 2000.0
const SIDESCROLL_JUMP_VELOCITY := -626.1  # +25% jump height (sqrt(1.25) × 560)
const MANHOLE_SIDESCROLL_JUMP_HEIGHT_MULT := 1.2
const SIDESCROLL_SPEED_MULT := 0.85
const SIDESCROLL_RUN_SPEED := 340.0 * MISSION_SPEED_MULT
const SIDESCROLL_LADDER_SPEED := 260.0 * MISSION_SPEED_MULT
const ROLE_HUMAN_MISSION := "Human - Active"
const ROLE_HUMAN_SUPPORT := "Human - Support"
const ROLE_HYBRID_MISSION := "Hybrid - Active"
const ROLE_HYBRID_SUPPORT := "Hybrid - Support"
const ACTIVE_DUTY_OUTLINE_COLOR := Color(1.0, 0.84, 0.12, 1.0)
const ACTIVE_DUTY_OUTLINE_EXPAND := 2.25

enum PlayerOriginState { HUMAN, HYBRID }
enum PlayerDutyState { MISSION, SUPPORT }

var strikes: int = 0
var immune_until_msec: int = 0
var eliminated: bool = false
# Synced from server; guard eliminates when strikes >= this (skill level base)
var elimination_strike_threshold: int = 3
var player_color: Color = PLAYER_COLOR
var _lobby_color_name: String = "Cyan"
var sprint_endurance: float = SPRINT_ENDURANCE_MAX
var sprint_endurance_ratio: float = 1.0
var sprint_exhausted: bool = false
var sprint_recharge_delay_remaining: float = 0.0
var _was_sprinting_last_frame: bool = false
# L key: permanent (match-long) triple max + recharge rate, 1 s recharge delay after first use.
var _endurance_max: float = SPRINT_ENDURANCE_MAX
var _endurance_recharge_per_sec: float = SPRINT_RECHARGE_PER_SEC
var _endurance_recharge_delay_sec: float = SPRINT_RECHARGE_DELAY_SEC
var _endurance_l_boost_applied: bool = false
var _move_speed_m_boost_applied: bool = false
var _move_speed_multiplier: float = 1.0
## Full-game Mysterious Device: session movement multiplier (synced on spawn).
var _mysterious_device_session_move_mult: float = 1.0
var origin_state: PlayerOriginState = PlayerOriginState.HUMAN
var duty_state: PlayerDutyState = PlayerDutyState.MISSION
var single_mission_role_active: bool = false
var role_state_name: String = ROLE_HUMAN_MISSION
## Full-game primary label from `apply_primary_state` (e.g. Hybrid Basic); used for four-player Suppressed rules.
var full_game_primary_state_name: String = ""

var _sync_position := Vector2.ZERO
var _was_immune_visual: bool = false
var _pos_sync_frame: int = 0
const POS_KEYFRAME_INTERVAL_FRAMES := 30
## Remote players interpolate toward _sync_position; only hard-snap when the gap is large
## (teleports, portal/realm changes). Snapping on every keyframe caused a periodic stutter.
const REMOTE_POS_SNAP_DISTANCE := 220.0
var _play_realm_sidescroll: bool = false

@onready var _hit_sound: AudioStreamPlayer2D = $HitSound
@onready var _name_label: Label = $NameLabel
var _pickup_ding: AudioStreamPlayer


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


func _create_pickup_ding_stream() -> AudioStreamWAV:
	var sample_rate := 22050
	var duration_sec := 0.35
	var sample_count: int = int(duration_sec * float(sample_rate))
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var f1 := 1318.5  # E6
	var f2 := 1975.5  # B6 — a bright perfect-fifth chime above f1
	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var env := exp(-t * 9.0)
		var note1 := sin(t * TAU * f1) * 0.6
		# Second note swells in slightly late for a two-tone "ding".
		var note2 := sin(t * TAU * f2) * 0.5 * clampf((t - 0.05) * 22.0, 0.0, 1.0)
		var s := clampf((note1 + note2) * env, -1.0, 1.0)
		var sample_i := int(s * 26000.0)
		data[i * 2] = sample_i & 0xFF
		data[i * 2 + 1] = (sample_i >> 8) & 0xFF
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream


func _is_yellow_lobby_player() -> bool:
	return _lobby_color_name == "Yellow"


func _immune_display_color(now_m: int, remaining_msec: int) -> Color:
	if _is_yellow_lobby_player():
		var red: Color = PLAYER_COLORS["Red"]
		if remaining_msec > IMMUNITY_END_FLASH_WINDOW_MSEC:
			return red
		var flash_phase: int = int(now_m / IMMUNITY_END_FLASH_PERIOD_MSEC) % 2
		return red if flash_phase == 0 else player_color
	if remaining_msec > IMMUNITY_END_FLASH_WINDOW_MSEC:
		return IMMUNE_BODY_COLOR
	var flash_phase: int = int(now_m / IMMUNITY_END_FLASH_PERIOD_MSEC) % 2
	return player_color if flash_phase == 0 else IMMUNE_BODY_COLOR


func _draw() -> void:
	var color: Color
	if eliminated:
		color = Color(0.3, 0.3, 0.3)
	elif Time.get_ticks_msec() < immune_until_msec:
		var now_m: int = Time.get_ticks_msec()
		var remaining: int = immune_until_msec - now_m
		color = _immune_display_color(now_m, remaining)
	else:
		color = player_color
	if _should_show_active_duty_outline():
		_draw_player_body(ACTIVE_DUTY_OUTLINE_COLOR, ACTIVE_DUTY_OUTLINE_EXPAND)
	_draw_player_body(color, 0.0)


func _should_show_active_duty_outline() -> bool:
	return not eliminated and duty_state == PlayerDutyState.MISSION


func _draw_player_body(color: Color, expand: float) -> void:
	# Cosmetic only (_draw); collision stays on CollisionShape2D.
	var head_r: float = 6.0 + expand
	draw_circle(Vector2(0.0, -10.0), head_r, color)
	var torso := PackedVector2Array([
		Vector2(-5.0 - expand, -4.0 - expand * 0.45),
		Vector2(5.0 + expand, -4.0 - expand * 0.45),
		Vector2(6.0 + expand, 8.0 + expand * 0.45),
		Vector2(-6.0 - expand, 8.0 + expand * 0.45),
	])
	draw_colored_polygon(torso, color)
	draw_rect(Rect2(-8.0 - expand, -2.0 - expand * 0.35, 3.5 + expand, 10.0 + expand), color)
	draw_rect(Rect2(4.5 - expand * 0.15, -2.0 - expand * 0.35, 3.5 + expand, 10.0 + expand), color)
	draw_rect(Rect2(-5.0 - expand * 0.25, 8.0, 3.0 + expand * 0.55, 10.0 + expand), color)
	draw_rect(Rect2(2.0 - expand * 0.15, 8.0, 3.0 + expand * 0.55, 10.0 + expand), color)


func _get_game() -> Node:
	return get_tree().current_scene


func _multiplayer_active() -> bool:
	var mp := get_multiplayer()
	return mp != null and mp.multiplayer_peer != null


## True when this machine should run input + physics for this avatar (name == local peer id).
func _is_local_owned_player() -> bool:
	if not _multiplayer_active() or not name.is_valid_int():
		return true
	return int(name) == multiplayer.get_unique_id()


func _ensure_local_multiplayer_authority() -> void:
	if _is_local_owned_player() and not is_multiplayer_authority():
		set_multiplayer_authority(int(name))


func _can_trigger_hunter_transformation() -> bool:
	var game := _get_game()
	if game != null and game.has_method("can_peer_activate_hunters"):
		return game.can_peer_activate_hunters(int(name))
	return origin_state == PlayerOriginState.HYBRID and duty_state == PlayerDutyState.MISSION


func _can_trigger_guard_swivel() -> bool:
	return origin_state == PlayerOriginState.HYBRID and duty_state == PlayerDutyState.MISSION


func _uses_mobile_controls() -> bool:
	return Lobby.get_control_scheme_for_peer(int(name)) == Lobby.CONTROL_SCHEME_MOBILE


func _action_pressed(action: String) -> bool:
	if _uses_mobile_controls() and _is_local_owned_player():
		var game := _get_game()
		if game != null and game.has_method("get_mobile_action_pressed"):
			return game.get_mobile_action_pressed(action)
		return false
	if action == "sprint":
		return Input.is_action_pressed(action) or Input.is_key_pressed(KEY_SHIFT)
	return Input.is_action_pressed(action)


func _action_just_pressed(action: String) -> bool:
	if _uses_mobile_controls() and _is_local_owned_player():
		var game := _get_game()
		if game != null and game.has_method("consume_mobile_action_just_pressed"):
			return game.consume_mobile_action_just_pressed(action)
		return false
	return Input.is_action_just_pressed(action)


func _movement_input_vector() -> Vector2:
	if _uses_mobile_controls() and _is_local_owned_player():
		var game := _get_game()
		if game != null and game.has_method("get_local_movement_input_vector"):
			return game.get_local_movement_input_vector()
	var input_dir := Vector2.ZERO
	if Input.is_action_pressed("move_right"):
		input_dir.x += 1.0
	if Input.is_action_pressed("move_left"):
		input_dir.x -= 1.0
	if Input.is_action_pressed("move_down"):
		input_dir.y += 1.0
	if Input.is_action_pressed("move_up"):
		input_dir.y -= 1.0
	if input_dir == Vector2.ZERO:
		return Vector2.ZERO
	return input_dir.normalized()


func _sidescroll_climbing_input() -> bool:
	if _uses_mobile_controls() and _is_local_owned_player():
		return absf(_movement_input_vector().y) > 0.55
	return Input.is_action_pressed("move_up") or Input.is_action_pressed("move_down")


func _is_suppressed_basic_hybrid_hybrid_inputs_disabled() -> bool:
	if Lobby.is_single_mission_like() or Lobby.get_session_participant_count() != 4:
		return false
	if int(Lobby.full_game_suppressed_peer_id) != int(name):
		return false
	return full_game_primary_state_name == Lobby.PRIMARY_STATE_HYBRID_BASIC


func _apply_endurance_l_boost() -> void:
	if _endurance_l_boost_applied:
		return
	_endurance_l_boost_applied = true
	_endurance_max *= 3.0
	_endurance_recharge_per_sec *= 3.0
	_endurance_recharge_delay_sec = 1.0
	sprint_endurance = minf(sprint_endurance * 3.0, _endurance_max)


func _guard_hit_screen_and_sound(play_glass_shatter: bool) -> void:
	if not play_glass_shatter:
		return
	if _multiplayer_active() and _is_local_owned_player():
		var game := _get_game()
		if game and game.has_method("flash_hit_screen"):
			game.flash_hit_screen()
	if _hit_sound and _hit_sound.stream:
		_hit_sound.play()


func _tween_white_hit_flash() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate", HIT_FLASH_MODULATE_DEFAULT, 0.1)
	tween.tween_property(self, "modulate", Color(1, 1, 1), 0.08)
	queue_redraw()


## Yellow lobby color: immunity body tint handles hit feedback (solid red, then red/yellow flash).
func _play_hit_visual_feedback() -> void:
	if _is_yellow_lobby_player():
		modulate = Color(1, 1, 1)
		queue_redraw()
		return
	_tween_white_hit_flash()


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


func _is_sidescroll_mission() -> bool:
	return Lobby.is_sidescroll_mission_id()


func _uses_sidescroll_physics() -> bool:
	if Lobby.is_sidescroll_mission_id():
		var game := _get_game()
		if game != null and game.has_method("_is_sidescroll_layout_ready"):
			return game._is_sidescroll_layout_ready()
		return true
	return _play_realm_sidescroll


func _sidescroll_ladder_world_rect(area: Area2D) -> Rect2:
	var shape_node: CollisionShape2D = area.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null or shape_node.shape == null:
		return Rect2(area.global_position, Vector2.ZERO)
	if shape_node.shape is RectangleShape2D:
		var half: Vector2 = (shape_node.shape as RectangleShape2D).size * 0.5
		var center: Vector2 = shape_node.global_position
		return Rect2(center - half, half * 2.0)
	return Rect2(area.global_position, Vector2.ZERO)


func _is_on_sidescroll_ladder() -> bool:
	var player_half := Vector2(16.0, 16.0)
	var player_rect := Rect2(global_position - player_half, player_half * 2.0)
	var grab_rect := player_rect.grow(14.0)
	var climbing_input := _sidescroll_climbing_input()
	for node in get_tree().get_nodes_in_group("sidescroll_ladder"):
		if not node is Area2D:
			continue
		var area := node as Area2D
		if area.overlaps_body(self):
			return true
		for body in area.get_overlapping_bodies():
			if body == self:
				return true
		if climbing_input and _sidescroll_ladder_world_rect(area).intersects(grab_rect):
			return true
	return false


func _is_manhole_sidescroll_mission() -> bool:
	return Lobby.uses_manhole_sidescroll() and not Lobby.is_sidescroll_mission_id()


func _sidescroll_run_speed() -> float:
	return SIDESCROLL_RUN_SPEED * SIDESCROLL_SPEED_MULT


func _sidescroll_ladder_speed() -> float:
	return SIDESCROLL_LADDER_SPEED * SIDESCROLL_SPEED_MULT


func _sidescroll_jump_velocity() -> float:
	if _is_manhole_sidescroll_mission():
		return SIDESCROLL_JUMP_VELOCITY * sqrt(MANHOLE_SIDESCROLL_JUMP_HEIGHT_MULT)
	return SIDESCROLL_JUMP_VELOCITY


func _can_use_manhole_portal() -> bool:
	return _is_manhole_sidescroll_mission()


func _try_drop_bomb_input() -> void:
	if not _multiplayer_active() or not _is_local_owned_player():
		return
	if not _action_just_pressed("drop_bomb"):
		return
	var g = _get_game()
	if g == null:
		return
	if multiplayer.is_server():
		g.apply_drop_bomb_for_peer(int(name))
	else:
		g.request_drop_bomb.rpc_id(1)


func _try_manhole_portal_input() -> void:
	if not _multiplayer_active() or not _can_use_manhole_portal() or not _is_local_owned_player():
		return
	if not _action_just_pressed("manhole_portal_use"):
		return
	var g = _get_game()
	if g == null or not g.has_method("try_manhole_portal_use"):
		return
	if multiplayer.is_server():
		g.try_manhole_portal_use(int(name))
	else:
		g.request_manhole_portal_use.rpc_id(1)


func _try_activate_hunters_input() -> void:
	if not _multiplayer_active() or not _is_local_owned_player():
		return
	if not _action_just_pressed("activate_hunters"):
		return
	var g_hunt: Node = _get_game()
	if g_hunt != null and g_hunt.is_full_game_suppressor_first_pick_hunters_blocked_this_mission(int(name)):
		return
	if _is_suppressed_basic_hybrid_hybrid_inputs_disabled():
		return
	if not _can_trigger_hunter_transformation():
		return
	_get_game().request_activate_hunters.rpc_id(1)


func _physics_process_sidescroll(delta: float) -> void:
	var on_ladder := _is_on_sidescroll_ladder()
	var move_vec: Vector2 = _movement_input_vector()
	var move_x: float = move_vec.x
	var ladder_speed := _sidescroll_ladder_speed()
	var run_speed := _sidescroll_run_speed()
	if on_ladder:
		motion_mode = MOTION_MODE_FLOATING
		velocity.x = move_x * ladder_speed
		velocity.y = move_vec.y * ladder_speed
	else:
		motion_mode = MOTION_MODE_GROUNDED
		velocity.x = move_x * run_speed
		if not is_on_floor():
			velocity.y += SIDESCROLL_GRAVITY * delta
		else:
			if velocity.y > 0.0:
				velocity.y = 0.0
			elif velocity.y < 0.0 and absf(velocity.y) < 40.0:
				velocity.y = 0.0
		if is_on_floor() and _action_just_pressed("jump"):
			velocity.y = _sidescroll_jump_velocity()
	move_and_slide()
	_try_manhole_portal_input()
	_try_activate_hunters_input()
	_try_drop_bomb_input()
	_sync_position = position
	queue_redraw()
	_pos_sync_frame += 1
	if _pos_sync_frame % 2 == 0:
		update_position.rpc(position)
	if _pos_sync_frame % POS_KEYFRAME_INTERVAL_FRAMES == 0:
		update_position_keyframe.rpc(position)


func _ready() -> void:
	apply_play_realm(_uses_sidescroll_physics())
	if _hit_sound:
		_hit_sound.stream = _create_glass_shatter_stream()
	_pickup_ding = AudioStreamPlayer.new()
	_pickup_ding.name = "PickupDing"
	_pickup_ding.stream = _create_pickup_ding_stream()
	add_child(_pickup_ding)
	if name.is_valid_int():
		set_multiplayer_authority(int(name))
	if not _is_local_owned_player():
		_sync_position = position


func _physics_process(delta: float) -> void:
	if not _multiplayer_active():
		return
	_ensure_local_multiplayer_authority()
	if eliminated:
		velocity = Vector2.ZERO
		return
	var game = _get_game()
	if game == null:
		return
	if game.get("_game_won") and game._game_won or game.get("_game_failed") and game._game_failed:
		velocity = Vector2.ZERO
		return
	if _uses_sidescroll_physics():
		if _is_local_owned_player():
			_physics_process_sidescroll(delta)
		elif multiplayer.is_server():
			position = _sync_position
		else:
			position = position.lerp(_sync_position, 15.0 * delta)
	elif _is_local_owned_player():
		var input_dir: Vector2 = _movement_input_vector()

		var effective_speed := MOVE_SPEED
		effective_speed *= _move_speed_multiplier
		effective_speed *= _mysterious_device_session_move_mult
		var level_node := get_tree().current_scene.get_node_or_null("Level")
		if level_node and level_node.has_method("is_position_in_difficult_terrain") and level_node.is_position_in_difficult_terrain(global_position):
			effective_speed *= DIFFICULT_TERRAIN_SPEED_MULT
		var is_moving: bool = input_dir.length_squared() > 0.0001
		var sprint_held := _action_pressed("sprint")
		if sprint_held:
			sprint_recharge_delay_remaining = _endurance_recharge_delay_sec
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
		elif not is_sprinting and _was_sprinting_last_frame:
			var g4 = _get_game()
			if multiplayer.is_server():
				g4.cancel_player_guard_effect_delayed("sprint_start", int(name))
			else:
				g4.request_cancel_player_guard_effect_delayed.rpc_id(1, "sprint_start")
		if is_sprinting:
			effective_speed *= SPRINT_MULTIPLIER
			sprint_endurance = maxf(0.0, sprint_endurance - SPRINT_DRAIN_PER_SEC * delta)
		else:
			if sprint_recharge_delay_remaining <= 0.0:
				sprint_endurance = minf(_endurance_max, sprint_endurance + _endurance_recharge_per_sec * delta)
		sprint_exhausted = sprint_endurance <= 0.0
		sprint_endurance_ratio = sprint_endurance / _endurance_max
		_was_sprinting_last_frame = is_sprinting
		velocity = input_dir * effective_speed
		move_and_slide()
		_resolve_obstacle_penetration()
		_sync_position = position

		_pos_sync_frame += 1
		if _pos_sync_frame % 2 == 0:
			update_position.rpc(position)
		if _pos_sync_frame % POS_KEYFRAME_INTERVAL_FRAMES == 0:
			update_position_keyframe.rpc(position)

		# Briefcase drop (F / mobile DROP). Server validates current carrier.
		if _action_just_pressed("transfer_briefcase"):
			var g3 = _get_game()
			if multiplayer.is_server():
				g3.request_drop_briefcase_for_peer(int(name))
			else:
				g3.request_transfer_briefcase.rpc_id(1)
		_try_activate_hunters_input()
		_try_drop_bomb_input()
		if _action_just_pressed("cloak_reduce_strike"):
			var gk = _get_game()
			if multiplayer.is_server():
				gk.apply_cloak_reduce_strike_for_peer(int(name))
			else:
				gk.request_cloak_reduce_strike.rpc_id(1)
		if _action_just_pressed("trigger_guard_swivel"):
			var g2 = _get_game()
			if (
				g2
				and g2.has_method("request_guard_swivel_near_players")
				and not _is_suppressed_basic_hybrid_hybrid_inputs_disabled()
				and _can_trigger_guard_swivel()
			):
				g2.request_guard_swivel_near_players()
		if Input.is_action_just_pressed("boost_endurance_l"):
			_apply_endurance_l_boost()
		_try_manhole_portal_input()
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
	if not _multiplayer_active():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		sender_id = multiplayer.get_unique_id()
	if sender_id != int(name):
		return
	_sync_position = pos


@rpc("any_peer", "reliable")
func update_position_keyframe(pos: Vector2) -> void:
	if not _multiplayer_active():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		sender_id = multiplayer.get_unique_id()
	if sender_id != int(name):
		return
	_sync_position = pos
	if _is_local_owned_player():
		return
	# Let _physics_process lerp toward the reliable target; only snap big corrections so
	# routine keyframes don't jerk the avatar forward once or twice per second.
	if not _multiplayer_active() or multiplayer.is_server():
		position = pos
	elif position.distance_to(pos) > REMOTE_POS_SNAP_DISTANCE:
		position = pos


func send_position_keyframe_now() -> void:
	if not _multiplayer_active() or not _is_local_owned_player():
		return
	_sync_position = position
	update_position_keyframe.rpc(position)


func _player_collision_half_extents() -> Vector2:
	var shape_node: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node != null and shape_node.shape is RectangleShape2D:
		return (shape_node.shape as RectangleShape2D).size * 0.5
	return Vector2(16.0, 16.0)


func _topdown_overlap_hits() -> Array:
	var space := get_world_2d().direct_space_state
	if space == null:
		return []
	var shape_node: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null or shape_node.shape == null:
		return []
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = shape_node.shape
	q.transform = shape_node.global_transform
	q.collision_mask = PhysicsLayers.TOPDOWN_WORLD
	q.exclude = [get_rid()]
	return space.intersect_shape(q, 16)


func _collision_shape_node_at_index(body: CollisionObject2D, shape_idx: int) -> CollisionShape2D:
	var idx := 0
	for child in body.get_children():
		if child is CollisionShape2D and (child as CollisionShape2D).shape != null:
			if idx == shape_idx:
				return child as CollisionShape2D
			idx += 1
	return null


func _shape_world_aabb(shape_node: CollisionShape2D) -> Dictionary:
	var sh := shape_node.shape
	var xf := shape_node.global_transform
	if sh is RectangleShape2D:
		var half: Vector2 = (sh as RectangleShape2D).size * 0.5
		var mn := Vector2(INF, INF)
		var mx := Vector2(-INF, -INF)
		for corner in [
			Vector2(-half.x, -half.y),
			Vector2(half.x, -half.y),
			Vector2(half.x, half.y),
			Vector2(-half.x, half.y),
		]:
			var wp: Vector2 = xf * corner
			mn.x = minf(mn.x, wp.x)
			mn.y = minf(mn.y, wp.y)
			mx.x = maxf(mx.x, wp.x)
			mx.y = maxf(mx.y, wp.y)
		return {"center": (mn + mx) * 0.5, "half": (mx - mn) * 0.5}
	if sh is ConvexPolygonShape2D:
		var poly: PackedVector2Array = (sh as ConvexPolygonShape2D).points
		if poly.is_empty():
			return {"center": xf.origin, "half": Vector2.ZERO}
		var mn := Vector2(INF, INF)
		var mx := Vector2(-INF, -INF)
		for p in poly:
			var wp: Vector2 = xf * p
			mn.x = minf(mn.x, wp.x)
			mn.y = minf(mn.y, wp.y)
			mx.x = maxf(mx.x, wp.x)
			mx.y = maxf(mx.y, wp.y)
		return {"center": (mn + mx) * 0.5, "half": (mx - mn) * 0.5}
	return {"center": xf.origin, "half": Vector2.ZERO}


func _aabb_minimum_separation(
	player_pos: Vector2,
	player_half: Vector2,
	rect_center: Vector2,
	rect_half: Vector2
) -> Vector2:
	var overlap_x := player_half.x + rect_half.x - absf(player_pos.x - rect_center.x)
	var overlap_y := player_half.y + rect_half.y - absf(player_pos.y - rect_center.y)
	if overlap_x <= 0.0 or overlap_y <= 0.0:
		return Vector2.ZERO
	if overlap_x < overlap_y:
		var dir_x := signf(player_pos.x - rect_center.x)
		if dir_x == 0.0:
			dir_x = signf(velocity.x) if absf(velocity.x) > 0.01 else 1.0
		return Vector2(overlap_x * dir_x, 0.0)
	var dir_y := signf(player_pos.y - rect_center.y)
	if dir_y == 0.0:
		dir_y = signf(velocity.y) if absf(velocity.y) > 0.01 else 1.0
	return Vector2(0.0, overlap_y * dir_y)


func _resolve_obstacle_penetration(max_tries: int = 4) -> void:
	if _play_realm_sidescroll or _uses_sidescroll_physics():
		return
	var player_half := _player_collision_half_extents()
	if player_half.x < 0.5 or player_half.y < 0.5:
		return
	for _try_i in max_tries:
		var hits: Array = _topdown_overlap_hits()
		var pushed := false
		for h in hits:
			var col: Object = h.get("collider", null)
			if col == null or not col.has_method("get_obstacle_size_for_network"):
				continue
			var shape_node := _collision_shape_node_at_index(col as CollisionObject2D, int(h.get("shape", 0)))
			if shape_node == null:
				continue
			var aabb: Dictionary = _shape_world_aabb(shape_node)
			var rect_half: Vector2 = aabb.get("half", Vector2.ZERO)
			if rect_half.x < 0.5 or rect_half.y < 0.5:
				continue
			var mtv := _aabb_minimum_separation(
				global_position,
				player_half,
				aabb.get("center", Vector2.ZERO),
				rect_half
			)
			if mtv.length_squared() < 0.0001:
				continue
			global_position += mtv * 1.02
			pushed = true
			break
		if not pushed:
			break


func apply_play_realm(use_sidescroll: bool) -> void:
	_play_realm_sidescroll = use_sidescroll
	collision_layer = PhysicsLayers.PLAYER
	if use_sidescroll:
		collision_mask = PhysicsLayers.SIDESCROLL_WORLD
		platform_floor_layers = PhysicsLayers.SIDESCROLL_WORLD
		platform_wall_layers = PhysicsLayers.SIDESCROLL_WORLD
		motion_mode = MOTION_MODE_GROUNDED
		safe_margin = 0.08
	else:
		collision_mask = PhysicsLayers.TOPDOWN_WORLD
		platform_floor_layers = 0
		platform_wall_layers = 0
		# Top-down: floating avoids GROUNDED wall/floor corner bugs that zero velocity against buildings.
		motion_mode = MOTION_MODE_FLOATING
		safe_margin = 2.0
	velocity = Vector2.ZERO
	_sync_position = position
	queue_redraw()


@rpc("any_peer", "call_local", "reliable")
func set_spawn_position(pos: Vector2) -> void:
	position = pos
	_sync_position = pos


@rpc("any_peer", "call_local", "reliable")
func set_player_color_by_name(color_name: String) -> void:
	_lobby_color_name = str(color_name).strip_edges()
	player_color = PLAYER_COLORS.get(_lobby_color_name, PLAYER_COLOR)
	queue_redraw()


@rpc("any_peer", "call_local", "reliable")
func set_display_name(player_name: String) -> void:
	if not is_instance_valid(_name_label):
		return
	var trimmed := str(player_name).strip_edges()
	if trimmed.is_empty():
		trimmed = "Player"
	_name_label.text = trimmed


@rpc("any_peer", "call_local", "reliable")
func apply_lobby_role(role_name: String, is_single_mission_mode: bool) -> void:
	full_game_primary_state_name = ""
	single_mission_role_active = is_single_mission_mode
	if not is_single_mission_mode:
		origin_state = PlayerOriginState.HUMAN
		duty_state = PlayerDutyState.MISSION
		role_state_name = ROLE_HUMAN_MISSION
		queue_redraw()
		return
	match role_name:
		ROLE_HYBRID_MISSION:
			origin_state = PlayerOriginState.HYBRID
			duty_state = PlayerDutyState.MISSION
			role_state_name = ROLE_HYBRID_MISSION
		ROLE_HYBRID_SUPPORT:
			origin_state = PlayerOriginState.HYBRID
			duty_state = PlayerDutyState.SUPPORT
			role_state_name = ROLE_HYBRID_SUPPORT
		ROLE_HUMAN_SUPPORT:
			origin_state = PlayerOriginState.HUMAN
			duty_state = PlayerDutyState.SUPPORT
			role_state_name = ROLE_HUMAN_SUPPORT
		_:
			origin_state = PlayerOriginState.HUMAN
			duty_state = PlayerDutyState.MISSION
			role_state_name = ROLE_HUMAN_MISSION
	queue_redraw()


@rpc("any_peer", "call_local", "reliable")
func set_mysterious_device_session_move_mult(mult: float) -> void:
	var m: float = clampf(float(mult), 0.05, 20.0)
	_mysterious_device_session_move_mult = m


@rpc("any_peer", "call_local", "reliable")
func apply_primary_state(primary_state_name: String, mission_state_name: String = "Mission") -> void:
	full_game_primary_state_name = str(primary_state_name).strip_edges()
	single_mission_role_active = false
	duty_state = PlayerDutyState.SUPPORT if str(mission_state_name) == "Support" else PlayerDutyState.MISSION
	var ps_lower: String = str(primary_state_name).to_lower().strip_edges()
	if ps_lower == "hybrid" or ps_lower.begins_with("hybrid "):
		origin_state = PlayerOriginState.HYBRID
		role_state_name = ROLE_HYBRID_SUPPORT if duty_state == PlayerDutyState.SUPPORT else ROLE_HYBRID_MISSION
	else:
		origin_state = PlayerOriginState.HUMAN
		role_state_name = ROLE_HUMAN_SUPPORT if duty_state == PlayerDutyState.SUPPORT else ROLE_HUMAN_MISSION
	queue_redraw()


@rpc("any_peer", "call_local", "reliable")
func flash(play_glass_shatter: bool = false) -> void:
	_guard_hit_screen_and_sound(play_glass_shatter)
	_play_hit_visual_feedback()


## Server-only strike path: one RPC so strikes, immunity tint, screen flash, and hit sound stay aligned on clients.
@rpc("any_peer", "call_local", "reliable")
func apply_guard_strike_feedback(s: int, until_msec: int, play_glass_shatter: bool) -> void:
	strikes = s
	immune_until_msec = until_msec
	queue_redraw()
	_guard_hit_screen_and_sound(play_glass_shatter)
	_play_hit_visual_feedback()


@rpc("any_peer", "call_local", "reliable")
func set_elimination_strike_threshold(t: int) -> void:
	elimination_strike_threshold = t


@rpc("any_peer", "call_local", "reliable")
func set_strikes_and_immunity(s: int, until_msec: int) -> void:
	strikes = s
	immune_until_msec = until_msec
	queue_redraw()


## Local-only reward chime for the player who collected the artifact.
func play_pickup_ding() -> void:
	if not _is_local_owned_player():
		return
	if _pickup_ding and _pickup_ding.stream:
		_pickup_ding.play()


@rpc("any_peer", "call_local", "reliable")
func eliminate() -> void:
	if _multiplayer_active() and _is_local_owned_player():
		var game := _get_game()
		if game and game.has_method("flash_eliminate_screen"):
			game.flash_eliminate_screen()
	_play_hit_sound_triple_burst()
	_was_immune_visual = false
	eliminated = true
	velocity = Vector2.ZERO
	modulate = Color(0.5, 0.5, 0.5)
	queue_redraw()


## Bomb kills reuse the elimination feedback, then add a bright body flash that
## settles back to the eliminated tint so it reads as a distinct, punchy hit.
@rpc("any_peer", "call_local", "reliable")
func eliminate_by_bomb() -> void:
	eliminate()
	_tween_bomb_eliminate_flash()


func _tween_bomb_eliminate_flash() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate", HIT_FLASH_MODULATE_DEFAULT, 0.06)
	tween.tween_property(self, "modulate", Color(0.5, 0.5, 0.5), 0.16)
	queue_redraw()


@rpc("any_peer", "call_local", "reliable")
func apply_move_speed_m_boost() -> void:
	if _move_speed_m_boost_applied:
		return
	_move_speed_m_boost_applied = true
	_move_speed_multiplier *= 2.0
