extends CharacterBody2D

## Normal states: Path, Idling, Patrolling (40/30/30). Swivel: full 360° turn in ~0.85 s — only entered when the game server picks this guard (never from the 3–10 s state timer).

enum State { PATH, IDLING, PATROLLING, SWIVEL }

const PATROL_SPEED := 72.0  # -10%
const GUARD_SIZE := 12.0
const GUARD_COLOR := Color(0.7, 0.2, 0.2)
const GUARD_COLOR_ORANGE := Color(0.95, 0.45, 0.12)
const SIGHT_RANGE := 280.0
const ELITE_ORANGE_SIGHT_MULT := 1.65
## Tower vs orange elite: 1.95× sight range; half-angle mult 0.25 (= prior tower cone ×0.5, i.e. 50% narrower).
const TOWER_SIGHT_LENGTH_ON_ELITE_MULT := 1.95
const TOWER_CONE_HALF_ANGLE_ON_ELITE_MULT := 0.25
const CONE_COLOR_STANDARD := Color(0.9, 0.22, 0.22, 0.18)
const CONE_COLOR_ORANGE_ELITE := Color(0.95, 0.5, 0.15, 0.2)
const CONE_COLOR_FLYING := Color(1.0, 0.9, 0.2, 0.2)
const CONE_COLOR_TOWER := Color(0.62, 0.28, 0.95, 0.2)
const CONE_ANGLE_RAD := TAU / 4.0  # 90 degrees
const ELITE_CONE_HALF_ANGLE_MULT := 0.75
const FLYING_CONE_HALF_ANGLE_MULT := 0.65
const FLYING_SPEED_MULT := 1.35
const FLYING_PATH_SPEED_MULT := 1.3
const FLYING_ACTIVE_STATE_SPEED_BOOST_MULT := 1.33
const FLYING_SIGHT_RANGE_MULT := 0.8
const DEFAULT_GUARD_Z_INDEX := 25
const FLYING_GUARD_Z_INDEX := 30
const LEVEL_WIDTH := 7466.004
const LEVEL_HEIGHT := 1440.0
const SIDESCROLL_LEVEL_WIDTH := 2800.0
const SIDESCROLL_LEVEL_HEIGHT := 1600.0
const FLYING_BORDER_IDLE_DURATION_SEC := 3.0
const CONE_SEGMENTS := 12
const VIEW_CONE_UPDATE_INTERVAL_FRAMES := 2
# Chance when reaching a waypoint: continue forward, turn around, or go to random waypoint
const CHANCE_CONTINUE := 0.45
const CHANCE_TURN_AROUND := 0.35
const CHANCE_RANDOM := 0.20
# Patrolling: rotation speed (rad/s) and min/max seconds until cw/ccw direction flips
const PATROL_ROTATION_SPEED := 0.9
const FLYING_TURN_SPEED := 0.9
const PATROL_FLIP_INTERVAL_MIN := 1.5
const PATROL_FLIP_INTERVAL_MAX := 5.0
# Idling: slow rotation in place (rad/s)
const IDLE_ROTATION_SPEED := 0.6
const TOWER_ROTATION_SPEED := 0.52
# Idling: min/max seconds until rotation direction (cw/ccw) changes at random
const IDLE_FLIP_INTERVAL_MIN := 1.5
const IDLE_FLIP_INTERVAL_MAX := 5.0
# State duration: stay in a state 3-10 seconds then switch to one of the other two
const STATE_CHANGE_INTERVAL_MIN := 3.0
const STATE_CHANGE_INTERVAL_MAX := 10.0
const FLYING_PATH_STATE_CHANCE := 0.6
# Path state: move straight at this speed
const PATH_SPEED := 63.0  # -10%
# Swivel: one quick full rotation (~0.85 s); only entered via begin_swivel() from server
const SWIVEL_DURATION_SEC := 0.85
const SWIVEL_RAD_PER_SEC := TAU / SWIVEL_DURATION_SEC
const OBSTACLE_COLLISION_LAYER_VALUE := 1 << 0
const VISION_BLOCKER_COLLISION_LAYER_VALUE := 1 << 6

## Shared across all guards: one `get_nodes_in_group("npc_world")` walk per physics frame (was N× per frame).
static var _cone_npc_rid_cache_frame: int = -1
static var _cone_npc_rid_cache: Array[RID] = []

# Waypoints set by game or level (world position). If empty, guard does not move.
var waypoints: Array[Vector2] = []
var _waypoint_index := 0
var _direction := 1  # 1 = forward through list, -1 = backward
var _last_facing_rad := 0.0
var _nav_wait_frames := 8  # wait for pathfinder to sync before following path
var _state: State = State.PATROLLING
var _next_state_change_time := 0.0  # Time.get_ticks_msec() when we switch to another state
var _idle_rotation_dir := 1  # 1 = counter-clockwise, -1 = clockwise
var _next_idle_flip_time := 0.0  # Time.get_ticks_msec() when we next flip idle rotation direction
var _patrol_rotation_dir := 1  # 1 = counter-clockwise, -1 = clockwise (for patrolling)
var _next_patrol_rotation_flip_time := 0  # Time.get_ticks_msec() when we next flip patrol rotation direction
var _rng: RandomNumberGenerator
var _elite_orange: bool = false
var _flying_guard: bool = false
var _tower_guard: bool = false
var _tower_rotation_dir := 1
var _swivel_radians_remaining: float = 0.0
var _view_cone_update_phase: int = 0
var _flying_border_idle_until_msec: int = 0

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@onready var view_cone: Polygon2D = $ViewCone


func get_sight_range() -> float:
	if _tower_guard:
		return SIGHT_RANGE * ELITE_ORANGE_SIGHT_MULT * TOWER_SIGHT_LENGTH_ON_ELITE_MULT
	var sight := SIGHT_RANGE * ELITE_ORANGE_SIGHT_MULT if _elite_orange else SIGHT_RANGE
	if _flying_guard:
		sight *= FLYING_SIGHT_RANGE_MULT
	return sight


func set_elite_orange(enabled: bool) -> void:
	# Tower guards never become orange elite (enforces sprint and any other caller).
	if _tower_guard:
		return
	_elite_orange = enabled
	if is_node_ready():
		_update_view_cone_style()
		queue_redraw()


func is_elite_orange_guard() -> bool:
	return _elite_orange


func set_flying_guard(enabled: bool) -> void:
	if _tower_guard:
		return
	_flying_guard = enabled
	if not is_node_ready():
		return
	# Flying guards ignore obstacle collision and can travel directly over buildings.
	collision_mask = 0 if _flying_guard else OBSTACLE_COLLISION_LAYER_VALUE
	z_index = FLYING_GUARD_Z_INDEX if _flying_guard else DEFAULT_GUARD_Z_INDEX
	_update_view_cone_style()
	queue_redraw()


func is_flying_guard() -> bool:
	return _flying_guard


func set_tower_guard(enabled: bool) -> void:
	_tower_guard = enabled
	if enabled:
		_elite_orange = false
		_flying_guard = false
	if not is_node_ready():
		return
	collision_mask = OBSTACLE_COLLISION_LAYER_VALUE
	z_index = DEFAULT_GUARD_Z_INDEX
	_update_view_cone_style()
	queue_redraw()


func is_tower_guard() -> bool:
	return _tower_guard


func _draw() -> void:
	# Top-down drone profile. Node rotation still controls facing/sensor direction.
	var shell: Color
	var shell_dark: Color
	var rotor_col: Color
	var lens: Color
	if _tower_guard:
		shell = Color(0.58, 0.32, 0.88)
		shell_dark = Color(0.22, 0.10, 0.42)
		rotor_col = Color(0.72, 0.45, 0.98)
		lens = Color(0.88, 0.72, 1.0)
	elif _elite_orange:
		shell = Color(0.95, 0.45, 0.12)
		shell_dark = Color(0.42, 0.20, 0.08)
		rotor_col = Color(0.98, 0.62, 0.22)
		lens = Color(1.0, 0.82, 0.52)
	elif _flying_guard:
		shell = Color(0.95, 0.86, 0.2)
		shell_dark = Color(0.52, 0.44, 0.05)
		rotor_col = Color(1.0, 0.95, 0.36)
		lens = Color(1.0, 0.98, 0.58)
	else:
		shell = Color(0.62, 0.67, 0.75)
		shell_dark = Color(0.22, 0.26, 0.33)
		rotor_col = Color(0.78, 0.83, 0.9)
		lens = Color(0.72, 0.9, 1.0)

	# Rotor arms
	draw_line(Vector2(-8.0, -8.0), Vector2(8.0, 8.0), shell_dark, 2.2)
	draw_line(Vector2(-8.0, 8.0), Vector2(8.0, -8.0), shell_dark, 2.2)
	# Rotor pods
	for p in [Vector2(-9.0, -9.0), Vector2(9.0, -9.0), Vector2(-9.0, 9.0), Vector2(9.0, 9.0)]:
		draw_circle(p, 3.0, rotor_col)
		draw_arc(p, 4.3, 0.0, TAU, 16, Color(rotor_col.r, rotor_col.g, rotor_col.b, 0.45), 1.2)

	# Central body and sensor lens
	draw_circle(Vector2.ZERO, 7.0, shell_dark)
	draw_circle(Vector2.ZERO, 5.4, shell)
	draw_circle(Vector2(2.6, 0.0), 1.8, lens)
	draw_circle(Vector2(-1.6, 0.0), 1.0, Color(0.08, 0.1, 0.14))


func _ready() -> void:
	# Guard body always collides with world obstacles.
	collision_layer = 1 << 0
	collision_mask = 0 if _flying_guard else OBSTACLE_COLLISION_LAYER_VALUE
	add_to_group("npc_world")
	# Never treat moving bodies as kinematic platforms in top-down movement.
	platform_floor_layers = 0
	platform_wall_layers = 0
	_rng = RandomNumberGenerator.new()
	_rng.seed = hash(name) + Time.get_ticks_msec()
	if _tower_guard:
		_tower_rotation_dir = 1 if _rng.randf() > 0.5 else -1
	_view_cone_update_phase = int(abs(hash(name))) % VIEW_CONE_UPDATE_INTERVAL_FRAMES
	view_cone.z_index = 11
	z_index = FLYING_GUARD_Z_INDEX if _flying_guard else DEFAULT_GUARD_Z_INDEX
	_update_view_cone_style()
	nav_agent.path_desired_distance = 8.0
	nav_agent.target_desired_distance = 8.0
	nav_agent.path_max_distance = 120.0  # stay on path when routing around obstacles
	if not waypoints.is_empty():
		call_deferred("_set_initial_target")
	if _tower_guard:
		_update_view_cone(true)
		return
	# Initial state: 40% Path, 30% Idling, 30% Patrolling
	var roll: float = _rng.randf()
	if _flying_guard:
		if roll < FLYING_PATH_STATE_CHANCE:
			_state = State.PATH
		elif roll < (FLYING_PATH_STATE_CHANCE + (1.0 - FLYING_PATH_STATE_CHANCE) * 0.5):
			_state = State.IDLING
			_idle_rotation_dir = 1 if _rng.randf() > 0.5 else -1
			_next_idle_flip_time = Time.get_ticks_msec() + int(_rng.randf_range(IDLE_FLIP_INTERVAL_MIN * 1000.0, IDLE_FLIP_INTERVAL_MAX * 1000.0))
		else:
			_state = State.PATROLLING
			_patrol_rotation_dir = 1 if _rng.randf() > 0.5 else -1
			_next_patrol_rotation_flip_time = Time.get_ticks_msec() + int(_rng.randf_range(PATROL_FLIP_INTERVAL_MIN * 1000.0, PATROL_FLIP_INTERVAL_MAX * 1000.0))
	else:
		if roll < 0.4:
			_state = State.PATH
		elif roll < 0.7:
			_state = State.IDLING
			_idle_rotation_dir = 1 if _rng.randf() > 0.5 else -1
			_next_idle_flip_time = Time.get_ticks_msec() + int(_rng.randf_range(IDLE_FLIP_INTERVAL_MIN * 1000.0, IDLE_FLIP_INTERVAL_MAX * 1000.0))
		else:
			_state = State.PATROLLING
			_patrol_rotation_dir = 1 if _rng.randf() > 0.5 else -1
			_next_patrol_rotation_flip_time = Time.get_ticks_msec() + int(_rng.randf_range(PATROL_FLIP_INTERVAL_MIN * 1000.0, PATROL_FLIP_INTERVAL_MAX * 1000.0))
	_next_state_change_time = Time.get_ticks_msec() + _rng.randf_range(STATE_CHANGE_INTERVAL_MIN * 1000.0, STATE_CHANGE_INTERVAL_MAX * 1000.0)
	_update_view_cone(true)


func _set_initial_target() -> void:
	if not waypoints.is_empty():
		nav_agent.target_position = waypoints[_waypoint_index]


func _physics_process(delta: float) -> void:
	var _mp = get_multiplayer()
	if _mp == null or not _mp.is_server():
		return
	if _tower_guard:
		_process_tower_rotation(delta)
		return
	if waypoints.is_empty():
		return
	if _state == State.SWIVEL:
		_process_swivel(delta)
		return
	# After 3-10 s, switch to one of the other two states (weighted 40% Path, 30% Idling, 30% Patrolling)
	var now_msec: int = Time.get_ticks_msec()
	if _flying_guard and _flying_border_idle_until_msec > 0:
		if now_msec < _flying_border_idle_until_msec:
			if _state != State.IDLING:
				_state = State.IDLING
				_idle_rotation_dir = 1 if _rng.randf() > 0.5 else -1
				_next_idle_flip_time = now_msec + int(_rng.randf_range(IDLE_FLIP_INTERVAL_MIN * 1000.0, IDLE_FLIP_INTERVAL_MAX * 1000.0))
			_process_idling(delta)
			return
		_flying_border_idle_until_msec = 0
		_state = State.PATH if _rng.randf() < 0.5 else State.PATROLLING
		if _state == State.PATROLLING:
			_patrol_rotation_dir = 1 if _rng.randf() > 0.5 else -1
			_next_patrol_rotation_flip_time = now_msec + int(_rng.randf_range(PATROL_FLIP_INTERVAL_MIN * 1000.0, PATROL_FLIP_INTERVAL_MAX * 1000.0))
		_next_state_change_time = now_msec + int(_rng.randf_range(STATE_CHANGE_INTERVAL_MIN * 1000.0, STATE_CHANGE_INTERVAL_MAX * 1000.0))
	if now_msec >= _next_state_change_time:
		_pick_next_state(now_msec)
		_next_state_change_time = now_msec + int(_rng.randf_range(STATE_CHANGE_INTERVAL_MIN * 1000.0, STATE_CHANGE_INTERVAL_MAX * 1000.0))

	if _state == State.IDLING:
		_process_idling(delta)
		return
	if _state == State.PATH:
		_process_path(delta)
		return
	_process_patrolling(delta)
	_update_view_cone()
	queue_redraw()
	rotation = _last_facing_rad


func _pick_next_state(now_msec: int) -> void:
	# Switch to one of the other two states; weights favor 40% Path, 30% Idling, 30% Patrolling
	if _flying_guard:
		if _state == State.PATH:
			_state = State.IDLING if _rng.randf() > 0.5 else State.PATROLLING
		elif _state == State.IDLING:
			_state = State.PATH if _rng.randf() < 0.75 else State.PATROLLING
		else:  # PATROLLING
			_state = State.PATH if _rng.randf() < 0.75 else State.IDLING
	else:
		if _state == State.PATH:
			_state = State.IDLING if _rng.randf() > 0.5 else State.PATROLLING
		elif _state == State.IDLING:
			_state = State.PATH if _rng.randf() < 4.0 / 7.0 else State.PATROLLING
		else:  # PATROLLING
			_state = State.PATH if _rng.randf() < 4.0 / 7.0 else State.IDLING
	if _state == State.IDLING:
		_idle_rotation_dir = 1 if _rng.randf() > 0.5 else -1
		_next_idle_flip_time = now_msec + int(_rng.randf_range(IDLE_FLIP_INTERVAL_MIN * 1000.0, IDLE_FLIP_INTERVAL_MAX * 1000.0))
	elif _state == State.PATROLLING:
		_patrol_rotation_dir = 1 if _rng.randf() > 0.5 else -1
		_next_patrol_rotation_flip_time = now_msec + int(_rng.randf_range(PATROL_FLIP_INTERVAL_MIN * 1000.0, PATROL_FLIP_INTERVAL_MAX * 1000.0))


func _process_path(delta: float) -> void:
	# Move forward in a straight line (current facing direction)
	var speed_mult := (FLYING_SPEED_MULT * FLYING_PATH_SPEED_MULT * FLYING_ACTIVE_STATE_SPEED_BOOST_MULT) if _flying_guard else 1.0
	velocity = Vector2(cos(_last_facing_rad), sin(_last_facing_rad)) * PATH_SPEED * speed_mult
	move_and_slide()
	if _flying_guard:
		if _clamp_to_level_bounds():
			_begin_flying_border_idle()
	_enforce_obstacle_separation()
	_update_view_cone()
	queue_redraw()
	rotation = _last_facing_rad


func _process_idling(delta: float) -> void:
	velocity = Vector2.ZERO
	var now_msec: int = Time.get_ticks_msec()
	if now_msec >= _next_idle_flip_time:
		_idle_rotation_dir = -_idle_rotation_dir
		_next_idle_flip_time = now_msec + int(_rng.randf_range(IDLE_FLIP_INTERVAL_MIN * 1000.0, IDLE_FLIP_INTERVAL_MAX * 1000.0))
	_last_facing_rad += _idle_rotation_dir * IDLE_ROTATION_SPEED * delta
	move_and_slide()
	_enforce_obstacle_separation()
	_update_view_cone()
	queue_redraw()
	rotation = _last_facing_rad


func _process_patrolling(delta: float) -> void:
	if _flying_guard:
		# Flying guards ignore nav obstacle detours and steer by rotating toward target headings.
		var target_pos: Vector2 = waypoints[_waypoint_index]
		var to_target: Vector2 = target_pos - global_position
		if to_target.length() > 2.0:
			var desired := atan2(to_target.y, to_target.x)
			var delta_ang := wrapf(desired - _last_facing_rad, -PI, PI)
			var max_step := FLYING_TURN_SPEED * delta
			delta_ang = clampf(delta_ang, -max_step, max_step)
			_last_facing_rad += delta_ang
			velocity = Vector2(cos(_last_facing_rad), sin(_last_facing_rad)) * PATROL_SPEED * FLYING_SPEED_MULT * FLYING_ACTIVE_STATE_SPEED_BOOST_MULT
		else:
			velocity = Vector2.ZERO
			_pick_next_destination()
		move_and_slide()
		if _clamp_to_level_bounds():
			_begin_flying_border_idle()
		_update_view_cone()
		queue_redraw()
		rotation = _last_facing_rad
		return
	# Wait for pathfinder to sync before following path
	if _nav_wait_frames > 0:
		_nav_wait_frames -= 1
		velocity = Vector2.ZERO
		move_and_slide()
		return
	# Flip patrol rotation direction on timer
	var now_msec: int = Time.get_ticks_msec()
	if now_msec >= _next_patrol_rotation_flip_time:
		_patrol_rotation_dir = -_patrol_rotation_dir
		_next_patrol_rotation_flip_time = now_msec + int(_rng.randf_range(PATROL_FLIP_INTERVAL_MIN * 1000.0, PATROL_FLIP_INTERVAL_MAX * 1000.0))
	# Face rotates over time by patrol direction (cw/ccw)
	_last_facing_rad += _patrol_rotation_dir * PATROL_ROTATION_SPEED * delta
	if nav_agent.is_navigation_finished():
		_pick_next_destination()
	var next_pos: Vector2 = nav_agent.get_next_path_position()
	var to_next: Vector2 = next_pos - global_position
	if to_next.length() > 2.0:
		velocity = to_next.normalized() * PATROL_SPEED * (FLYING_SPEED_MULT if _flying_guard else 1.0)
	else:
		var target_pos: Vector2 = waypoints[_waypoint_index]
		var to_target: Vector2 = target_pos - global_position
		if to_target.length() > 2.0:
			velocity = to_target.normalized() * PATROL_SPEED * (FLYING_SPEED_MULT if _flying_guard else 1.0)
		else:
			velocity = Vector2.ZERO
	move_and_slide()
	_enforce_obstacle_separation()


func _pick_next_destination() -> void:
	if waypoints.size() <= 1:
		return
	var roll: float = _rng.randf()
	if roll < CHANCE_CONTINUE:
		# Continue in current direction (straight or turn corner)
		_waypoint_index += _direction
		if _waypoint_index < 0:
			_waypoint_index = 1
			_direction = 1
		elif _waypoint_index >= waypoints.size():
			_waypoint_index = waypoints.size() - 2
			_direction = -1
		nav_agent.target_position = waypoints[_waypoint_index]
	elif roll < CHANCE_CONTINUE + CHANCE_TURN_AROUND:
		# Turn around and go back
		_direction = -_direction
		_waypoint_index += _direction
		if _waypoint_index < 0:
			_waypoint_index = 1
			_direction = 1
		elif _waypoint_index >= waypoints.size():
			_waypoint_index = waypoints.size() - 2
			_direction = -1
		nav_agent.target_position = waypoints[_waypoint_index]
	else:
		# Go to a random waypoint (unpredictable)
		_waypoint_index = _rng.randi() % waypoints.size()
		nav_agent.target_position = waypoints[_waypoint_index]


func _cone_ray_exclude_rids() -> Array[RID]:
	var f := Engine.get_physics_frames()
	if f == _cone_npc_rid_cache_frame:
		return _cone_npc_rid_cache
	_cone_npc_rid_cache_frame = f
	_cone_npc_rid_cache.clear()
	var tr := get_tree()
	if tr == null:
		return _cone_npc_rid_cache
	for n in tr.get_nodes_in_group("npc_world"):
		if n is CollisionObject2D:
			_cone_npc_rid_cache.append((n as CollisionObject2D).get_rid())
	return _cone_npc_rid_cache


func _update_view_cone(force: bool = false) -> void:
	# Only the server simulates LOS; clients use polygons from sync_npc_transforms.
	var mp = get_multiplayer()
	if mp != null and mp.multiplayer_peer != null and not mp.is_server():
		return
	if not force and VIEW_CONE_UPDATE_INTERVAL_FRAMES > 1:
		var f := Engine.get_physics_frames()
		if int(f % VIEW_CONE_UPDATE_INTERVAL_FRAMES) != _view_cone_update_phase:
			return
	var inside_q := PhysicsPointQueryParameters2D.new()
	inside_q.position = global_position
	inside_q.collision_mask = OBSTACLE_COLLISION_LAYER_VALUE
	inside_q.exclude = [get_rid()]
	var inside_hits: Array[Dictionary] = get_world_2d().direct_space_state.intersect_point(inside_q, 8)
	if not _flying_guard:
		for h in inside_hits:
			var col: Object = h.get("collider", null)
			if col != null and col.has_method("get_obstacle_size_for_network"):
				# Disable cone while inside an obstacle; it re-enables automatically once clear.
				view_cone.polygon = PackedVector2Array()
				return
	# Cone in local space facing right; node rotation handles actual facing.
	# Raycast each segment so obstacles block line of sight and occlude the cone.
	var half := get_cone_half_angle()
	var cone_angle := half * 2.0
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var pts: PackedVector2Array = [Vector2.ZERO]
	var exclude_rids: Array[RID] = _cone_ray_exclude_rids()
	for i in range(CONE_SEGMENTS + 1):
		var a: float = -half + (cone_angle * float(i) / float(CONE_SEGMENTS))
		var world_angle: float = _last_facing_rad + a
		var dir: Vector2 = Vector2(cos(world_angle), sin(world_angle))
		var from_pos: Vector2 = global_position
		var sight_limit: float = get_sight_range()
		var to_pos: Vector2 = from_pos + dir * sight_limit
		var query := PhysicsRayQueryParameters2D.create(from_pos, to_pos)
		query.exclude = exclude_rids
		# Flying guards keep cone visibility through obstacles/doors; others are occluded by both.
		query.collision_mask = 0 if _flying_guard else (OBSTACLE_COLLISION_LAYER_VALUE | VISION_BLOCKER_COLLISION_LAYER_VALUE)
		var result: Dictionary = space.intersect_ray(query)
		var dist: float = sight_limit
		if not result.is_empty():
			var hit_pos: Vector2 = result.get("position", to_pos)
			dist = from_pos.distance_to(hit_pos)
			dist = maxf(dist, GUARD_SIZE * 0.5)  # avoid degenerate polygon at origin
		dist = minf(dist, sight_limit)
		pts.append(Vector2(cos(a), sin(a)) * dist)
	view_cone.polygon = pts
	view_cone.z_index = 11
	_update_view_cone_style()


func get_facing_angle() -> float:
	return _last_facing_rad


func get_cone_half_angle() -> float:
	var half := CONE_ANGLE_RAD / 2.0
	if _tower_guard:
		return half * ELITE_CONE_HALF_ANGLE_MULT * TOWER_CONE_HALF_ANGLE_ON_ELITE_MULT
	if _elite_orange:
		half *= ELITE_CONE_HALF_ANGLE_MULT
	if _flying_guard:
		half *= FLYING_CONE_HALF_ANGLE_MULT
	return half


func get_view_cone_polygon_for_network() -> PackedVector2Array:
	return view_cone.polygon.duplicate()


func apply_remote_state(
	pos: Vector2,
	rot: float,
	elite: bool,
	flying: bool,
	view_cone_local: PackedVector2Array = PackedVector2Array(),
	tower: bool = false,
	apply_view_cone: bool = true
) -> void:
	position = pos
	rotation = rot
	_last_facing_rad = rot
	set_tower_guard(tower)
	if not tower:
		set_elite_orange(elite)
		set_flying_guard(flying)
	if apply_view_cone:
		view_cone.polygon = view_cone_local.duplicate()
		view_cone.z_index = 11


func set_waypoints(points: Array) -> void:
	waypoints.clear()
	for p in points:
		waypoints.append(Vector2(p.x, p.y))


func can_begin_swivel() -> bool:
	return not _tower_guard and waypoints.size() > 0 and _state != State.SWIVEL


## Server-only: start a full 360° rotation, then return to a normal state.
func begin_swivel() -> void:
	if _tower_guard or _state == State.SWIVEL or waypoints.is_empty():
		return
	velocity = Vector2.ZERO
	_state = State.SWIVEL
	_swivel_radians_remaining = TAU


func _process_swivel(delta: float) -> void:
	velocity = Vector2.ZERO
	var step: float = SWIVEL_RAD_PER_SEC * delta
	if step >= _swivel_radians_remaining:
		_last_facing_rad += _swivel_radians_remaining
		_swivel_radians_remaining = 0.0
		_finish_swivel()
	else:
		_last_facing_rad += step
		_swivel_radians_remaining -= step
	_last_facing_rad = fmod(_last_facing_rad + TAU, TAU)
	move_and_slide()
	_update_view_cone()
	queue_redraw()
	rotation = _last_facing_rad


func _finish_swivel() -> void:
	var now_msec: int = Time.get_ticks_msec()
	var roll: float = _rng.randf()
	if _flying_guard:
		if roll < FLYING_PATH_STATE_CHANCE:
			_state = State.PATH
		elif roll < (FLYING_PATH_STATE_CHANCE + (1.0 - FLYING_PATH_STATE_CHANCE) * 0.5):
			_state = State.IDLING
			_idle_rotation_dir = 1 if _rng.randf() > 0.5 else -1
			_next_idle_flip_time = now_msec + int(_rng.randf_range(IDLE_FLIP_INTERVAL_MIN * 1000.0, IDLE_FLIP_INTERVAL_MAX * 1000.0))
		else:
			_state = State.PATROLLING
			_patrol_rotation_dir = 1 if _rng.randf() > 0.5 else -1
			_next_patrol_rotation_flip_time = now_msec + int(_rng.randf_range(PATROL_FLIP_INTERVAL_MIN * 1000.0, PATROL_FLIP_INTERVAL_MAX * 1000.0))
	else:
		if roll < 0.4:
			_state = State.PATH
		elif roll < 0.7:
			_state = State.IDLING
			_idle_rotation_dir = 1 if _rng.randf() > 0.5 else -1
			_next_idle_flip_time = now_msec + int(_rng.randf_range(IDLE_FLIP_INTERVAL_MIN * 1000.0, IDLE_FLIP_INTERVAL_MAX * 1000.0))
		else:
			_state = State.PATROLLING
			_patrol_rotation_dir = 1 if _rng.randf() > 0.5 else -1
			_next_patrol_rotation_flip_time = now_msec + int(_rng.randf_range(PATROL_FLIP_INTERVAL_MIN * 1000.0, PATROL_FLIP_INTERVAL_MAX * 1000.0))
	_next_state_change_time = now_msec + int(_rng.randf_range(STATE_CHANGE_INTERVAL_MIN * 1000.0, STATE_CHANGE_INTERVAL_MAX * 1000.0))


func _enforce_obstacle_separation() -> void:
	if _flying_guard:
		return
	var q := PhysicsPointQueryParameters2D.new()
	q.position = global_position
	q.collision_mask = OBSTACLE_COLLISION_LAYER_VALUE
	q.exclude = [get_rid()]
	var hits: Array[Dictionary] = get_world_2d().direct_space_state.intersect_point(q, 8)
	for h in hits:
		var col: Object = h.get("collider", null)
		if col == null:
			continue
		if not col.has_method("get_obstacle_size_for_network"):
			continue
		var c: Vector2 = (col as Node2D).global_position
		var push := global_position - c
		if push.length_squared() < 0.001:
			push = Vector2(cos(_last_facing_rad + PI * 0.5), sin(_last_facing_rad + PI * 0.5))
		global_position += push.normalized() * 8.0
		velocity = Vector2.ZERO
		break


func _playfield_size() -> Vector2:
	if Lobby.is_sidescroll_mission_id() or is_in_group("manhole_sidescroll_guard"):
		return Vector2(SIDESCROLL_LEVEL_WIDTH, SIDESCROLL_LEVEL_HEIGHT)
	return Vector2(LEVEL_WIDTH, LEVEL_HEIGHT)


func _clamp_to_level_bounds() -> bool:
	var size := _playfield_size()
	var clamped_x := clampf(global_position.x, 0.0, size.x)
	var clamped_y := clampf(global_position.y, 0.0, size.y)
	var touched := not is_equal_approx(clamped_x, global_position.x) or not is_equal_approx(clamped_y, global_position.y)
	global_position = Vector2(clamped_x, clamped_y)
	return touched


func _begin_flying_border_idle() -> void:
	if not _flying_guard or _state == State.SWIVEL or _flying_border_idle_until_msec > Time.get_ticks_msec():
		return
	var now_msec := Time.get_ticks_msec()
	_state = State.IDLING
	velocity = Vector2.ZERO
	_idle_rotation_dir = 1 if _rng.randf() > 0.5 else -1
	_next_idle_flip_time = now_msec + int(_rng.randf_range(IDLE_FLIP_INTERVAL_MIN * 1000.0, IDLE_FLIP_INTERVAL_MAX * 1000.0))
	_flying_border_idle_until_msec = now_msec + int(FLYING_BORDER_IDLE_DURATION_SEC * 1000.0)


func _update_view_cone_style() -> void:
	if _tower_guard:
		view_cone.color = CONE_COLOR_TOWER
	elif _elite_orange:
		view_cone.color = CONE_COLOR_ORANGE_ELITE
	elif _flying_guard:
		view_cone.color = CONE_COLOR_FLYING
	else:
		view_cone.color = CONE_COLOR_STANDARD


func _process_tower_rotation(delta: float) -> void:
	velocity = Vector2.ZERO
	_last_facing_rad += _tower_rotation_dir * TOWER_ROTATION_SPEED * delta
	_last_facing_rad = fmod(_last_facing_rad + TAU, TAU)
	move_and_slide()
	_enforce_obstacle_separation()
	_update_view_cone()
	queue_redraw()
	rotation = _last_facing_rad
