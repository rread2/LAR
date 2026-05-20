extends CharacterBody2D

## Pedestrians wander; can be converted to hunters by T key. Seeing a player has no effect.

const WANDER_SPEED := 45.0  # -10%
const PEDESTRIAN_SIZE := 10.0
const PEDESTRIAN_COLOR := Color(0.5, 0.5, 0.6)
const HUNTER_COLOR := Color(0.55, 0.25, 0.65)  # purple monster

# Match level.gd playfield
const LEVEL_HEIGHT := 1440.0
const LEVEL_WIDTH := 7466.004
const BARRIER_HITBOX := 40.0
const BARRIER_COOLDOWN_MSEC := 3000
const _OBSTACLE_SKIP_DIST_SQ := 420.0 * 420.0
const BARRIER_CHECK_INTERVAL_FRAMES := 3

var _target: Vector2 = Vector2.ZERO
var _barrier_check_phase: int = 0
var is_hunter: bool = false
var _hunter_speed := 158.337  # +4% vs 152.247
var _chase_target: Node2D = null  # Set by game when hunter

var _last_rotation := 0.0  # For sync: facing direction
# After a barrier reaction, ignore barrier checks until this time (server ticks)
var _barrier_response_disabled_until_msec: int = 0


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1, -1))
	if is_hunter:
		_draw_hunter()
	else:
		_draw_pedestrian()


func _draw_pedestrian() -> void:
	var color := PEDESTRIAN_COLOR
	draw_circle(Vector2(0.0, -6.5), 4.0, color)
	var torso := PackedVector2Array([
		Vector2(-3.5, -2.5), Vector2(3.5, -2.5), Vector2(4.0, 5.5), Vector2(-4.0, 5.5)
	])
	draw_colored_polygon(torso, color)
	draw_rect(Rect2(-6.0, -1.5, 3.0, 8.0), color)
	draw_rect(Rect2(3.0, -1.5, 3.0, 8.0), color)
	draw_rect(Rect2(-3.5, 5.5, 2.0, 6.0), color)
	draw_rect(Rect2(1.5, 5.5, 2.0, 6.0), color)


func _draw_hunter() -> void:
	var color := HUNTER_COLOR
	# Monster head (bulbous, with horns)
	draw_circle(Vector2(0.0, -7.0), 4.5, color)
	var horns := PackedVector2Array([
		Vector2(-3.0, -11.0), Vector2(-4.5, -9.0), Vector2(-2.5, -8.5)
	])
	draw_colored_polygon(horns, color)
	horns = PackedVector2Array([Vector2(3.0, -11.0), Vector2(4.5, -9.0), Vector2(2.5, -8.5)])
	draw_colored_polygon(horns, color)
	# Fangs (triangle teeth)
	draw_colored_polygon(PackedVector2Array([Vector2(-1.5, -4.0), Vector2(0.0, -2.0), Vector2(1.5, -4.0)]), Color(0.4, 0.15, 0.5))
	# Hunched monster torso (wider, bulkier)
	var torso := PackedVector2Array([
		Vector2(-4.5, -2.0), Vector2(4.5, -2.0), Vector2(5.5, 6.0), Vector2(-5.5, 6.0)
	])
	draw_colored_polygon(torso, color)
	draw_rect(Rect2(-7.5, -2.0, 3.5, 9.0), color)
	draw_rect(Rect2(4.0, -2.0, 3.5, 9.0), color)
	# Thick legs / feet
	draw_rect(Rect2(-4.0, 6.0, 2.5, 7.0), color)
	draw_rect(Rect2(1.5, 6.0, 2.5, 7.0), color)


func _ready() -> void:
	# Pedestrians/hunters always collide against world obstacles.
	collision_layer = 1 << 0
	collision_mask = 1 << 0
	add_to_group("npc_world")
	# Keep movement independent from any dynamic body/platform velocity.
	platform_floor_layers = 0
	platform_wall_layers = 0
	_pick_new_target()


func _physics_process(_delta: float) -> void:
	# Only server runs movement; clients receive position/rotation via game sync RPC
	if not multiplayer.is_server():
		return
	_barrier_check_phase = (_barrier_check_phase + 1) % BARRIER_CHECK_INTERVAL_FRAMES
	if is_hunter:
		_process_hunter()
	else:
		_process_wander()


func _get_obstacles_root() -> Node2D:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	return scene.get_node_or_null("Level/Obstacles") as Node2D


func _closest_point_on_obstacle_aabb(obs: Node2D, pos: Vector2) -> Vector2:
	if obs.has_method("get_obstacle_size_for_network"):
		var sz: Vector2 = obs.get_obstacle_size_for_network()
		if sz != Vector2.ZERO:
			var half := sz * 0.5
			var c := obs.global_position
			return Vector2(
				clampf(pos.x, c.x - half.x, c.x + half.x),
				clampf(pos.y, c.y - half.y, c.y + half.y)
			)
	var shape_node: CollisionShape2D = obs.get_node_or_null("Shape") as CollisionShape2D
	if shape_node == null or shape_node.shape == null:
		return obs.global_position
	var sh = shape_node.shape
	if sh is RectangleShape2D:
		var rect: RectangleShape2D = sh
		var half := rect.size / 2.0
		var c := obs.global_position
		return Vector2(
			clampf(pos.x, c.x - half.x, c.x + half.x),
			clampf(pos.y, c.y - half.y, c.y + half.y)
		)
	if sh is ConvexPolygonShape2D:
		var poly: PackedVector2Array = (sh as ConvexPolygonShape2D).points
		var xf: Transform2D = obs.global_transform * shape_node.transform
		var best := obs.global_position
		var best_d2 := INF
		var n := poly.size()
		for i in n:
			var a: Vector2 = xf * poly[i]
			var b: Vector2 = xf * poly[(i + 1) % n]
			var ab := b - a
			var t := 0.0
			var denom := ab.length_squared()
			if denom > 1e-6:
				t = clampf((pos - a).dot(ab) / denom, 0.0, 1.0)
			var q := a + ab * t
			var d2 := pos.distance_squared_to(q)
			if d2 < best_d2:
				best_d2 = d2
				best = q
		return best
	return obs.global_position


func _is_near_barrier(pos: Vector2) -> bool:
	if pos.x < BARRIER_HITBOX or pos.x > LEVEL_WIDTH - BARRIER_HITBOX:
		return true
	if pos.y < BARRIER_HITBOX or pos.y > LEVEL_HEIGHT - BARRIER_HITBOX:
		return true
	var root := _get_obstacles_root()
	if root == null:
		return false
	for obs in root.get_children():
		if not is_instance_valid(obs):
			continue
		var og: Vector2 = obs.global_position
		if pos.distance_squared_to(og) > _OBSTACLE_SKIP_DIST_SQ:
			continue
		var closest := _closest_point_on_obstacle_aabb(obs, pos)
		if pos.distance_to(closest) < BARRIER_HITBOX:
			return true
	return false


func _barrier_escape_vector(pos: Vector2) -> Vector2:
	var acc := Vector2.ZERO
	if pos.x < BARRIER_HITBOX:
		acc.x += 1.0
	if pos.x > LEVEL_WIDTH - BARRIER_HITBOX:
		acc.x -= 1.0
	if pos.y < BARRIER_HITBOX:
		acc.y += 1.0
	if pos.y > LEVEL_HEIGHT - BARRIER_HITBOX:
		acc.y -= 1.0
	var root := _get_obstacles_root()
	if root != null:
		for obs in root.get_children():
			if not is_instance_valid(obs):
				continue
			var og: Vector2 = obs.global_position
			if pos.distance_squared_to(og) > _OBSTACLE_SKIP_DIST_SQ:
				continue
			var closest := _closest_point_on_obstacle_aabb(obs, pos)
			var d := pos.distance_to(closest)
			if d < BARRIER_HITBOX:
				var push: Vector2 = pos - closest
				if push.length_squared() < 0.0001:
					push = pos - og
				if push.length_squared() > 0.0001:
					acc += push.normalized()
	if acc.length_squared() < 0.0001:
		return Vector2.ZERO
	return acc.normalized()


func _barrier_response_ready() -> bool:
	return Time.get_ticks_msec() >= _barrier_response_disabled_until_msec


func _trigger_barrier_response() -> void:
	_barrier_response_disabled_until_msec = Time.get_ticks_msec() + BARRIER_COOLDOWN_MSEC


func _pick_new_target() -> void:
	var mn := BARRIER_HITBOX
	var mx := LEVEL_WIDTH - BARRIER_HITBOX
	var my := LEVEL_HEIGHT - BARRIER_HITBOX
	for _attempt in 8:
		var t := Vector2(randf_range(mn, mx), randf_range(mn, my))
		if not _is_near_barrier(t):
			_target = t
			return
	_target = Vector2(LEVEL_WIDTH * 0.5, LEVEL_HEIGHT * 0.5)


func _should_run_barrier_check() -> bool:
	return _barrier_check_phase == 0


func _process_wander() -> void:
	if _should_run_barrier_check() and _is_near_barrier(global_position) and _barrier_response_ready():
		_pick_new_target()
		_trigger_barrier_response()
	var dist := position.distance_to(_target)
	if dist < 15.0:
		_pick_new_target()
		dist = position.distance_to(_target)
	if dist > 1.0:
		velocity = position.direction_to(_target) * WANDER_SPEED
		_last_rotation = velocity.angle()
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	_enforce_obstacle_separation()
	rotation = _last_rotation


func _process_hunter() -> void:
	if not _chase_target or not is_instance_valid(_chase_target):
		velocity = Vector2.ZERO
		move_and_slide()
		rotation = _last_rotation
		return
	var p: CharacterBody2D = _chase_target as CharacterBody2D
	if p and p.get("eliminated") and p.eliminated:
		_chase_target = null
		velocity = Vector2.ZERO
		move_and_slide()
		rotation = _last_rotation
		return
	var to_target := position.direction_to(_chase_target.global_position)
	velocity = to_target * _hunter_speed
	if _should_run_barrier_check() and _is_near_barrier(global_position) and _barrier_response_ready():
		var esc := _barrier_escape_vector(global_position)
		if esc.length_squared() > 0.0001:
			velocity = (to_target * 0.4 + esc * 0.6).normalized() * _hunter_speed
		_trigger_barrier_response()
	_last_rotation = velocity.angle()
	move_and_slide()
	_enforce_obstacle_separation()
	rotation = _last_rotation


func set_chase_target(node: Node2D) -> void:
	_chase_target = node
	queue_redraw()


func become_hunter() -> void:
	is_hunter = true
	queue_redraw()


func _enforce_obstacle_separation() -> void:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = global_position
	q.collision_mask = 1 << 0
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
			push = Vector2(cos(_last_rotation + PI * 0.5), sin(_last_rotation + PI * 0.5))
		global_position += push.normalized() * 7.0
		velocity = Vector2.ZERO
		break
