extends CharacterBody2D

## Orbs wander; can be converted to hunters by T key. Seeing a player has no effect.
## Top-down appearance: soft glowing orbs (not human figures).
## All orbs fly over world geometry (collision_mask 0), same as flying guards.

const WANDER_SPEED := 45.0  # -10%
const PlayerMovement := preload("res://player.gd")
const ORB_CENTER := Vector2(0.0, -7.0)
const ORB_GLOW_OUTER := Color(0.28, 0.72, 1.0, 0.09)
const ORB_GLOW_MID := Color(0.38, 0.84, 1.0, 0.22)
const ORB_CORE := Color(0.72, 0.96, 1.0, 0.88)
const ORB_HIGHLIGHT := Color(1.0, 1.0, 1.0, 0.5)
const HUNTER_ORB_GLOW_OUTER := Color(0.48, 0.18, 0.78, 0.10)
const HUNTER_ORB_GLOW_MID := Color(0.70, 0.32, 0.95, 0.24)
const HUNTER_ORB_CORE := Color(0.94, 0.82, 1.0, 0.92)
const HUNTER_ORB_HIGHLIGHT := Color(1.0, 1.0, 1.0, 0.55)

# Match level.gd playfield
const LEVEL_LENGTH_MULT := 1.15
const LEVEL_HEIGHT := 1440.0
const LEVEL_WIDTH := 7466.004 * LEVEL_LENGTH_MULT
const MAP_EDGE_MARGIN := 40.0
const ORB_FLY_Z_INDEX := 30
const SIDESCROLL_WORLD_WIDTH := 2800.0 * LEVEL_LENGTH_MULT
const SIDESCROLL_WORLD_HEIGHT := 1600.0
const SIDESCROLL_HUNTER_GROUP := "sidescroll_hunter"
const HUNTER_BASE_SPEED_MULT := 0.93

var _target: Vector2 = Vector2.ZERO
var is_hunter: bool = false
var _chase_target: Node2D = null  # Set by game when hunter
var _sidescroll_realm: bool = false

var _last_rotation := 0.0  # For sync: facing direction
var _remote_last_sync_msec: int = 0
const REMOTE_STALE_HIDE_MSEC := 1200
## Client-only: smooth host orb/hunter snapshots instead of hard-snapping every unreliable packet.
const REMOTE_INTERP_SPEED := 16.0
const REMOTE_SNAP_DISTANCE := 260.0
var _remote_interp_active := false
var _remote_target_pos := Vector2.ZERO
var _remote_target_rot := 0.0


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1, -1))
	if is_hunter:
		_draw_hunter()
	else:
		_draw_orb()


func _draw_orb() -> void:
	# Layered circles read as a soft glow (draw largest → smallest).
	var center := ORB_CENTER
	for i in 6:
		var t := float(i) / 5.0
		var r := 16.0 - t * 9.5
		var a := 0.04 + t * 0.05
		draw_circle(center, r, Color(ORB_GLOW_OUTER.r, ORB_GLOW_OUTER.g, ORB_GLOW_OUTER.b, a))
	draw_circle(center, 8.5, ORB_GLOW_MID)
	draw_circle(center, 5.2, ORB_CORE)
	draw_circle(center + Vector2(-1.6, -1.5), 1.35, ORB_HIGHLIGHT)


func _draw_hunter() -> void:
	# Hunters: same orb silhouette, but purple.
	var center := ORB_CENTER
	for i in 6:
		var t := float(i) / 5.0
		var r := 16.0 - t * 9.5
		var a := 0.04 + t * 0.06
		draw_circle(center, r, Color(HUNTER_ORB_GLOW_OUTER.r, HUNTER_ORB_GLOW_OUTER.g, HUNTER_ORB_GLOW_OUTER.b, a))
	draw_circle(center, 8.5, HUNTER_ORB_GLOW_MID)
	draw_circle(center, 5.4, HUNTER_ORB_CORE)
	draw_circle(center + Vector2(-1.4, -1.6), 1.4, HUNTER_ORB_HIGHLIGHT)


func _ready() -> void:
	collision_layer = PhysicsLayers.TOPDOWN_NPC
	add_to_group("npc_world")
	# Keep movement independent from any dynamic body/platform velocity.
	platform_floor_layers = 0
	platform_wall_layers = 0
	apply_flight_state()
	_pick_new_target()
	var mp := get_multiplayer()
	if mp != null and mp.multiplayer_peer != null and not mp.is_server():
		visible = false


func _is_network_client() -> bool:
	var mp := get_multiplayer()
	return mp != null and mp.multiplayer_peer != null and not mp.is_server()


func is_remote_sync_stale() -> bool:
	if not _is_network_client():
		return false
	if _remote_last_sync_msec <= 0:
		return true
	return Time.get_ticks_msec() - _remote_last_sync_msec > REMOTE_STALE_HIDE_MSEC


func note_remote_sync() -> void:
	_remote_last_sync_msec = Time.get_ticks_msec()
	visible = true


## Client-only: record the latest host snapshot and interpolate toward it in _process so
## fast-moving hunters glide instead of teleporting between unreliable packets.
func apply_remote_state(pos: Vector2, rot: float, hunter: bool, snap: bool = false) -> void:
	if is_hunter != hunter:
		is_hunter = hunter
		apply_flight_state()
		queue_redraw()
	note_remote_sync()
	if snap or not _is_network_client():
		_remote_interp_active = false
		position = pos
		rotation = rot
		_last_rotation = rot
		return
	if not _remote_interp_active:
		position = pos
		rotation = rot
		_last_rotation = rot
	_remote_target_pos = pos
	_remote_target_rot = rot
	_remote_interp_active = true


func _process(delta: float) -> void:
	if _is_network_client() and is_remote_sync_stale():
		if visible:
			visible = false
		_remote_interp_active = false
		return
	if not _remote_interp_active or not _is_network_client():
		return
	var dist := position.distance_to(_remote_target_pos)
	if dist > REMOTE_SNAP_DISTANCE:
		position = _remote_target_pos
		rotation = _remote_target_rot
	elif dist > 0.5:
		position = position.lerp(_remote_target_pos, REMOTE_INTERP_SPEED * delta)
		rotation = lerp_angle(rotation, _remote_target_rot, REMOTE_INTERP_SPEED * delta)
	else:
		position = _remote_target_pos
		rotation = _remote_target_rot
	_last_rotation = rotation


func _physics_process(delta: float) -> void:
	# Only server runs movement; clients receive position/rotation via game sync RPC
	var mp := get_multiplayer()
	if mp == null or mp.multiplayer_peer == null or not mp.is_server():
		return
	if is_hunter:
		_process_hunter(delta)
	else:
		_process_wander(delta)


func _pick_new_target() -> void:
	var mn := MAP_EDGE_MARGIN
	if _sidescroll_realm:
		_target = Vector2(
			randf_range(mn, SIDESCROLL_WORLD_WIDTH - mn),
			randf_range(mn, SIDESCROLL_WORLD_HEIGHT - mn)
		)
		return
	_target = Vector2(
		randf_range(mn, LEVEL_WIDTH - mn),
		randf_range(mn, LEVEL_HEIGHT - mn)
	)


func _process_wander(delta: float) -> void:
	var dist := global_position.distance_to(_target)
	if dist < 15.0:
		_pick_new_target()
		dist = global_position.distance_to(_target)
	if dist > 1.0:
		var dir := global_position.direction_to(_target)
		global_position += dir * WANDER_SPEED * delta
		_last_rotation = dir.angle()
	rotation = _last_rotation


func _process_hunter(delta: float) -> void:
	_refresh_hunter_chase_target()
	if not _chase_target or not is_instance_valid(_chase_target):
		rotation = _last_rotation
		return
	var p: CharacterBody2D = _chase_target as CharacterBody2D
	if p and p.get("eliminated") and p.eliminated:
		rotation = _last_rotation
		return
	var offset: Vector2 = _chase_target.global_position - global_position
	if offset.length_squared() < 4.0:
		offset = Vector2.from_angle(_last_rotation)
	global_position += offset.normalized() * _hunter_chase_speed() * delta
	_last_rotation = offset.angle()
	rotation = _last_rotation


func _hunter_chase_speed() -> float:
	if _sidescroll_realm:
		return (
			PlayerMovement.SIDESCROLL_RUN_SPEED
			* PlayerMovement.SIDESCROLL_SPEED_MULT
			* HUNTER_BASE_SPEED_MULT
		)
	return PlayerMovement.MOVE_SPEED * HUNTER_BASE_SPEED_MULT


func set_chase_target(node: Node2D) -> void:
	_chase_target = node
	queue_redraw()


func become_hunter() -> void:
	is_hunter = true
	apply_flight_state()
	queue_redraw()
	if _is_network_client():
		note_remote_sync()


func apply_sidescroll_realm(enabled: bool) -> void:
	_sidescroll_realm = enabled
	if not is_node_ready():
		return
	collision_layer = (
		PhysicsLayers.SIDESCROLL_NPC if enabled else PhysicsLayers.TOPDOWN_NPC
	)
	apply_flight_state()
	if not is_hunter:
		_pick_new_target()


func _refresh_hunter_chase_target() -> void:
	var game := get_tree().current_scene
	if game == null or not game.has_method("_get_nearest_chase_target_for_hunter"):
		return
	set_chase_target(game._get_nearest_chase_target_for_hunter(self))


func apply_flight_state() -> void:
	motion_mode = MOTION_MODE_FLOATING
	collision_mask = 0
	z_index = ORB_FLY_Z_INDEX


func apply_hunter_state() -> void:
	apply_flight_state()
