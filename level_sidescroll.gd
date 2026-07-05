extends Node2D
## Sidescroller (Mission 4 + manhole tunnel): procedural platforms, ladders, spawn, and finish zones.

const LEVEL_LENGTH_MULT := 1.15
const WORLD_WIDTH := 2800.0 * LEVEL_LENGTH_MULT
const WORLD_HEIGHT := 1600.0
const TERRAIN_Z_INDEX := 20
const LADDER_Z_INDEX := 21

const PLATFORM_HEIGHT := 26.0
const GROUND_HEIGHT := 64.0
## Minimum open air between vertically stacked platforms (~ sidescroll player body height).
const MIN_PLATFORM_VERTICAL_GAP := 36.0
const LADDER_WIDTH := 68.0
const MIN_LADDER_X_SEPARATION := LADDER_WIDTH + 18.0

## Grid covers most of the playfield (~50% fewer tiers/columns than the original 18×20).
const GRID_COLS := 13
const GRID_ROWS := 14
const MID_COL := 6  # GRID_COLS / 2
const MARGIN_X := 48.0
const MARGIN_TOP_Y := 96.0
## Floor deck sits flush on the world bottom (no void below).
const MARGIN_BOTTOM_Y := 0.0

const BRICK_COLOR := Color(0.58, 0.44, 0.30, 1.0)
const LADDER_COLOR := Color(0.78, 0.62, 0.36, 0.9)
const LADDER_SCRIPT := preload("res://ladder.gd")

@onready var platforms_root: Node2D = $Platforms
@onready var ladders_root: Node2D = $Ladders
@onready var start_zone: Area2D = $StartZone
@onready var finish_zone: Area2D = $FinishZone

var _platform_specs: Array = []
var _ladder_specs: Array = []
var _spawn_position := Vector2(160.0, 1320.0)
var _finish_position := Vector2(2620.0 * LEVEL_LENGTH_MULT, 140.0)
var _layout_ready := false
var _geometry_rebuild_in_progress := false
var _envelope_positions: Array[Vector2] = []

var _cell_w := 140.0
var _row_h := 72.0
var _floor_y: Array[float] = []
var _row_has_platform: Array[bool] = []  # grid row index -> brick tier exists
var _ground_cy := 0.0
var _ladder_base_min_y := 0.0  # highest allowed ladder foot (2/3 up the level)
var _ladder_base_max_y := 0.0  # lowest allowed ladder foot (ground deck)
var _stack_top_y := 0.0
var _stack_bottom_y := 0.0
const MAX_LADDER_HEIGHT := 690.0
const LADDER_Y_BAND_MIN := 88.0
const LADDER_Y_BAND_MAX := 113.0
const LADDERS_PER_Y_BAND := 2
const MANHOLE_LADDERS_PER_Y_BAND := 3
const LADDER_EXTRA_UPPER_COUNT := 54
const LADDER_EXTRA_LOWER_COUNT := 20
const LADDER_UPPER_HALF_TARGET := 32
const LADDER_MANDATORY_SKIP_CHANCE := 0.1
const SIDESCROLL_ENVELOPE_COUNT := 6
const ARTIFACT_BODY_HALF := Vector2(9.0, 10.0)
const ARTIFACT_CLEARANCE_PAD := 14.0
const ARTIFACT_MIN_SEPARATION := 52.0
const PLATFORM_SEPARATION_GAP := 8.0
const SCATTERED_PLATFORM_COUNT_MIN := 55
const SCATTERED_PLATFORM_COUNT_MAX := 74
const SCATTERED_PLATFORM_WIDTH_MIN := 120.0
const SCATTERED_PLATFORM_TRY_MULT := 12
const MANHOLE_SCATTERED_PLATFORM_TRY_MULT := 10
const MANHOLE_SIDE_GUARD_PLATFORM_WIDTH_MULT_MIN := 1.05
const MANHOLE_SIDE_GUARD_PLATFORM_WIDTH_MULT_MAX := 1.30
const SIDE_GUARD_PLATFORM_MIN_PATROL_WIDTH := 140.0
const SIDESCROLL_ENVELOPE_PLACEMENT_TRIES := 72
const LADDER_RAIL_WIDTH := 5.0
const PLATFORM_LADDER_Y_TOL := 16.0
const PLATFORM_LADDER_X_PAD := 10.0
const MIN_PLATFORM_LADDER_HEIGHT := 18.0
const MIN_LADDER_CONNECTED_PLATFORM_WIDTH := 40.0
const LADDER_PLATFORM_GAP_PAD := 10.0
## Finish must not sit above spawn or within this horizontal distance of spawn X.
const FINISH_MIN_HORIZONTAL_FROM_SPAWN := 560.0
const FINISH_X_EDGE_PAD := 88.0
const FINISH_PLATFORM_SEARCH_HALF_WIDTH := 160.0
const GEOMETRY_REBUILD_BUDGET_USEC := 5000


func _ready() -> void:
	var walls := get_node_or_null("Walls") as StaticBody2D
	if walls != null:
		walls.collision_layer = PhysicsLayers.SIDESCROLL_WORLD
		walls.collision_mask = 0
	if start_zone:
		start_zone.collision_layer = PhysicsLayers.SIDESCROLL_ZONE
		start_zone.collision_mask = PhysicsLayers.PLAYER
	if finish_zone:
		finish_zone.collision_layer = PhysicsLayers.SIDESCROLL_ZONE
		finish_zone.collision_mask = PhysicsLayers.PLAYER
	if platforms_root:
		platforms_root.z_index = TERRAIN_Z_INDEX
		platforms_root.z_as_relative = false
	if ladders_root:
		ladders_root.z_index = LADDER_Z_INDEX
		ladders_root.z_as_relative = false
	var bg: CanvasItem = get_node_or_null("Background") as CanvasItem
	if bg:
		bg.z_index = 0
		bg.z_as_relative = false
	if not _should_generate_layout():
		return
	if _defer_layout_until_manhole_entry():
		return
	if multiplayer.multiplayer_peer == null or multiplayer.is_server():
		_generate_layout()
		_run_initial_geometry_rebuild()


func _run_initial_geometry_rebuild() -> void:
	_geometry_rebuild_in_progress = true
	await _rebuild_geometry_spread()
	_geometry_rebuild_in_progress = false
	if multiplayer.multiplayer_peer != null and multiplayer.is_server():
		sync_sidescroll_layout.rpc(_pack_layout())
	else:
		var game_parent := get_parent()
		if game_parent != null and game_parent.has_method("_on_sidescroll_layout_ready"):
			game_parent._on_sidescroll_layout_ready()


func get_spawn_position() -> Vector2:
	return _spawn_position


func get_finish_position() -> Vector2:
	return _finish_position


func get_envelope_positions() -> Array:
	return _envelope_positions.duplicate()


func get_world_size() -> Vector2:
	return Vector2(WORLD_WIDTH, WORLD_HEIGHT)


## Patrol spans for green side guards (non-ground platforms only).
func collect_side_guard_patrol_slots(min_width: float = 140.0, edge_pad: float = 28.0) -> Array:
	if not _layout_ready:
		return []
	var slots: Array = []
	for spec in _brick_platform_specs():
		var xr := _platform_x_range(spec)
		var left_x := xr.x + edge_pad
		var right_x := xr.y - edge_pad
		if right_x - left_x < min_width:
			continue
		slots.append({
			"left_x": left_x,
			"right_x": right_x,
			"deck_y": _platform_deck_y(spec),
		})
	return slots


func is_layout_ready() -> bool:
	return _layout_ready


func _should_generate_layout() -> bool:
	return Lobby.is_sidescroll_mission_id() or Lobby.uses_manhole_sidescroll()


func _defer_layout_until_manhole_entry() -> bool:
	# Manhole missions: game.start_game() calls ensure_layout_ready() on the server (and RPC-syncs clients).
	return Lobby.uses_manhole_sidescroll() and not Lobby.is_sidescroll_mission_id()


func ensure_layout_ready() -> void:
	if _layout_ready:
		return
	if not _should_generate_layout():
		return
	if multiplayer.multiplayer_peer != null and not multiplayer.is_server():
		return
	while _geometry_rebuild_in_progress:
		await get_tree().process_frame
	if _layout_ready:
		return
	if _platform_specs.is_empty():
		_generate_layout()
	_geometry_rebuild_in_progress = true
	await _rebuild_geometry_spread()
	_geometry_rebuild_in_progress = false
	if multiplayer.multiplayer_peer != null and multiplayer.is_server():
		sync_sidescroll_layout.rpc(_pack_layout())
	else:
		var game_parent := get_parent()
		if game_parent != null and game_parent.has_method("_on_sidescroll_layout_ready"):
			game_parent._on_sidescroll_layout_ready()


@rpc("authority", "reliable")
func sync_sidescroll_layout(data: Dictionary) -> void:
	_unpack_layout(data)
	call_deferred("_run_sync_client_geometry_rebuild")


func _run_sync_client_geometry_rebuild() -> void:
	_geometry_rebuild_in_progress = true
	await _rebuild_geometry_spread()
	_geometry_rebuild_in_progress = false
	_notify_game_sidescroll_envelopes()


func _notify_game_sidescroll_envelopes() -> void:
	var game := get_parent()
	if game != null and game.has_method("apply_sidescroll_envelope_positions"):
		game.apply_sidescroll_envelope_positions(get_envelope_positions())
	if game != null and game.has_method("_on_sidescroll_layout_ready"):
		game._on_sidescroll_layout_ready()


func _pack_layout() -> Dictionary:
	var platforms: Array = []
	for spec in _platform_specs:
		var p: Vector2 = spec["pos"]
		var s: Vector2 = spec["size"]
		platforms.append({"px": p.x, "py": p.y, "sx": s.x, "sy": s.y})
	var ladders: Array = []
	for spec in _ladder_specs:
		var p: Vector2 = spec["pos"]
		var s: Vector2 = spec["size"]
		ladders.append({"px": p.x, "py": p.y, "sx": s.x, "sy": s.y})
	return {
		"spawn_x": _spawn_position.x,
		"spawn_y": _spawn_position.y,
		"finish_x": _finish_position.x,
		"finish_y": _finish_position.y,
		"platforms": platforms,
		"ladders": ladders,
		"envelopes": _pack_envelope_positions(),
	}


func _unpack_layout(data: Dictionary) -> void:
	_spawn_position = Vector2(float(data.get("spawn_x", 160.0)), float(data.get("spawn_y", 1320.0)))
	_finish_position = Vector2(float(data.get("finish_x", 2620.0 * LEVEL_LENGTH_MULT)), float(data.get("finish_y", 140.0)))
	_platform_specs.clear()
	_ladder_specs.clear()
	for item in data.get("platforms", []):
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = item
		_platform_specs.append({
			"pos": Vector2(float(d.get("px", 0.0)), float(d.get("py", 0.0))),
			"size": Vector2(float(d.get("sx", 0.0)), float(d.get("sy", 0.0))),
		})
	for item in data.get("ladders", []):
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = item
		_ladder_specs.append({
			"pos": Vector2(float(d.get("px", 0.0)), float(d.get("py", 0.0))),
			"size": Vector2(float(d.get("sx", 0.0)), float(d.get("sy", 0.0))),
		})
	_envelope_positions = _unpack_envelope_positions(data.get("envelopes", []))


func _pack_envelope_positions() -> Array:
	var out: Array = []
	for p in _envelope_positions:
		out.append({"x": p.x, "y": p.y})
	return out


func _unpack_envelope_positions(items: Array) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for item in items:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = item
		out.append(Vector2(float(d.get("x", 0.0)), float(d.get("y", 0.0))))
	return out


func _generate_layout() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	_platform_specs.clear()
	_ladder_specs.clear()
	_envelope_positions.clear()
	_floor_y.clear()

	var usable_w := WORLD_WIDTH - MARGIN_X * 2.0
	_cell_w = usable_w / float(GRID_COLS)
	_ground_cy = WORLD_HEIGHT - MARGIN_BOTTOM_Y - GROUND_HEIGHT * 0.5
	var stack_top := MARGIN_TOP_Y + PLATFORM_HEIGHT * 0.5
	var stack_bottom := _ground_cy - GROUND_HEIGHT * 0.5
	_row_h = (stack_bottom - stack_top) / float(GRID_ROWS)
	_stack_top_y = stack_top
	_stack_bottom_y = stack_bottom
	_ladder_base_max_y = stack_bottom
	_ladder_base_min_y = stack_bottom - (stack_bottom - stack_top) * (2.0 / 3.0)

	_platform_specs.append({
		"pos": Vector2(WORLD_WIDTH * 0.5, _ground_cy),
		"size": Vector2(WORLD_WIDTH, GROUND_HEIGHT),
	})

	_row_has_platform.clear()
	var first_floor_y := stack_bottom - _row_h * 0.6
	for r in range(GRID_ROWS):
		_floor_y.append(first_floor_y - float(r) * _row_h)
		_row_has_platform.append(false)

	_build_scattered_platforms(rng)
	if _is_manhole_sidescroll_layout():
		_widen_manhole_side_guard_eligible_platforms(rng)
	_place_spawn_and_goal(rng)
	_build_random_ladders(rng)
	_build_envelope_positions(rng)


func _envelope_position_blocked(pos: Vector2) -> bool:
	var env_rect := Rect2(
		pos - ARTIFACT_BODY_HALF - Vector2(ARTIFACT_CLEARANCE_PAD, ARTIFACT_CLEARANCE_PAD),
		(ARTIFACT_BODY_HALF + Vector2(ARTIFACT_CLEARANCE_PAD, ARTIFACT_CLEARANCE_PAD)) * 2.0
	)
	for spec in _platform_specs:
		if _platform_rect(spec).intersects(env_rect, true):
			return true
	for other in _envelope_positions:
		if other.distance_squared_to(pos) < ARTIFACT_MIN_SEPARATION * ARTIFACT_MIN_SEPARATION:
			return true
	return false


func _build_envelope_positions(rng: RandomNumberGenerator) -> void:
	_envelope_positions.clear()
	var x_min := MARGIN_X + 36.0
	var x_max := WORLD_WIDTH - MARGIN_X - 36.0
	var y_min := MARGIN_TOP_Y + 36.0
	var y_max := _ground_cy - GROUND_HEIGHT * 0.5 - 28.0
	if y_max <= y_min:
		return
	for _try in range(SIDESCROLL_ENVELOPE_COUNT * SIDESCROLL_ENVELOPE_PLACEMENT_TRIES):
		if _envelope_positions.size() >= SIDESCROLL_ENVELOPE_COUNT:
			break
		var candidate := Vector2(
			rng.randf_range(x_min, x_max),
			rng.randf_range(y_min, y_max)
		)
		if _envelope_position_blocked(candidate):
			continue
		_envelope_positions.append(candidate)


func _is_manhole_sidescroll_layout() -> bool:
	return Lobby.uses_manhole_sidescroll() and not Lobby.is_sidescroll_mission_id()


func _ladders_per_y_band_target() -> int:
	if _is_manhole_sidescroll_layout():
		return MANHOLE_LADDERS_PER_Y_BAND
	return LADDERS_PER_Y_BAND


func _col_center_x(col: int) -> float:
	return MARGIN_X + (float(col) + 0.5) * _cell_w


func _spawn_column_x() -> float:
	if _is_manhole_sidescroll_layout():
		return WORLD_WIDTH * 0.5
	return _col_center_x(1)


func _register_platform_row_y(floor_y: float) -> void:
	var nearest := 0
	var best := 1e9
	for i in range(_floor_y.size()):
		var d := absf(_floor_y[i] - floor_y)
		if d < best:
			best = d
			nearest = i
	if nearest < _row_has_platform.size():
		_row_has_platform[nearest] = true


func _is_ground_platform(spec: Dictionary) -> bool:
	var sz: Vector2 = spec["size"]
	return sz.y >= GROUND_HEIGHT - 1.0 or sz.x > WORLD_WIDTH * 0.85


func _platform_rect(spec: Dictionary) -> Rect2:
	var pos: Vector2 = spec["pos"]
	var sz: Vector2 = spec["size"]
	return Rect2(pos - sz * 0.5, sz)


func _platform_bottom_y(spec: Dictionary) -> float:
	var pos: Vector2 = spec["pos"]
	var sz: Vector2 = spec["size"]
	return pos.y + sz.y * 0.5


func _make_platform_spec(center_x: float, center_y: float, width: float) -> Dictionary:
	return {
		"pos": Vector2(center_x, center_y),
		"size": Vector2(width, PLATFORM_HEIGHT),
	}


func _platforms_overlap_horizontally(spec_a: Dictionary, spec_b: Dictionary) -> bool:
	var a := _platform_x_range(spec_a)
	var b := _platform_x_range(spec_b)
	return a.y > b.x and b.y > a.x


func _vertical_gap_between_specs(spec_a: Dictionary, spec_b: Dictionary) -> float:
	var a_y: float = (spec_a["pos"] as Vector2).y
	var b_y: float = (spec_b["pos"] as Vector2).y
	var lower_spec := spec_a if a_y >= b_y else spec_b
	var upper_spec := spec_b if lower_spec == spec_a else spec_a
	var lower_deck := _platform_deck_y(lower_spec)
	var upper_bottom := _platform_bottom_y(upper_spec)
	return lower_deck - upper_bottom


func _platforms_have_min_vertical_gap(
	spec_a: Dictionary, spec_b: Dictionary, min_gap: float = MIN_PLATFORM_VERTICAL_GAP
) -> bool:
	if not _platforms_overlap_horizontally(spec_a, spec_b):
		return true
	return _vertical_gap_between_specs(spec_a, spec_b) >= min_gap - 0.5


func _clamp_upper_center_y_below_lower_spec(
	lower_spec: Dictionary, proposed_upper_y: float
) -> float:
	if lower_spec.is_empty():
		return proposed_upper_y
	var lower_deck := _platform_deck_y(lower_spec)
	var max_upper_y := lower_deck - MIN_PLATFORM_VERTICAL_GAP - PLATFORM_HEIGHT * 0.5
	return minf(proposed_upper_y, max_upper_y)


func _platforms_overlap(spec_a: Dictionary, spec_b: Dictionary) -> bool:
	var gap := PLATFORM_SEPARATION_GAP
	return (
		_platform_rect(spec_a).grow(gap).intersects(_platform_rect(spec_b).grow(gap), true)
	)


func _platform_placement_allowed(center_x: float, center_y: float, width: float) -> bool:
	var candidate := _make_platform_spec(center_x, center_y, width)
	for spec in _platform_specs:
		if _is_ground_platform(spec):
			continue
		if not _platforms_have_min_vertical_gap(candidate, spec):
			return false
		if _platforms_overlap(candidate, spec):
			return false
	return true


func _try_append_platform_at(center_x: float, center_y: float, width: float) -> bool:
	if not _platform_placement_allowed(center_x, center_y, width):
		return false
	_append_platform_at(center_x, center_y, width)
	return true


func _find_highest_platform_near_x(center_x: float, half_width: float) -> Dictionary:
	var best: Dictionary = {}
	var best_deck := 1e9
	for spec in _brick_platform_specs():
		var pos: Vector2 = spec["pos"]
		if absf(pos.x - center_x) > half_width:
			continue
		var deck := _platform_deck_y(spec)
		if deck < best_deck:
			best_deck = deck
			best = spec
	return best


func _pick_finish_x(rng: RandomNumberGenerator, spawn_x: float) -> float:
	var left := MARGIN_X + FINISH_X_EDGE_PAD
	var right := WORLD_WIDTH - MARGIN_X - FINISH_X_EDGE_PAD
	var excl_l := spawn_x - FINISH_MIN_HORIZONTAL_FROM_SPAWN
	var excl_r := spawn_x + FINISH_MIN_HORIZONTAL_FROM_SPAWN
	var segments: Array[Vector2] = []
	if left < excl_l:
		segments.append(Vector2(left, excl_l))
	if excl_r < right:
		segments.append(Vector2(excl_r, right))
	if segments.is_empty():
		if spawn_x < WORLD_WIDTH * 0.5:
			return rng.randf_range(excl_r, right)
		return rng.randf_range(left, excl_l)
	var seg: Vector2 = segments[rng.randi_range(0, segments.size() - 1)]
	return rng.randf_range(seg.x, seg.y)


func _finish_zone_y_for_platform(platform_spec: Dictionary) -> float:
	if platform_spec.is_empty():
		return _stack_top_y + PLATFORM_HEIGHT * 0.5 - 52.0
	return _platform_deck_y(platform_spec) - 52.0


func _try_append_clamped_platform(
	center_x: float, center_y: float, width: float, lower_spec: Dictionary
) -> Dictionary:
	center_y = _clamp_upper_center_y_below_lower_spec(lower_spec, center_y)
	var attempt_limit := 6 if _is_manhole_sidescroll_layout() else 8
	for attempt in range(attempt_limit):
		var x: float = center_x + float((attempt % 3) - 1) * 28.0 * floor(float(attempt) / 3.0)
		var y: float = center_y - float(attempt) * 5.0
		y = _clamp_upper_center_y_below_lower_spec(lower_spec, y)
		if _try_append_platform_at(x, y, width):
			return _platform_specs[_platform_specs.size() - 1]
	return {}


func _append_platform_at(center_x: float, center_y: float, width: float) -> void:
	_platform_specs.append({
		"pos": Vector2(center_x, center_y),
		"size": Vector2(width, PLATFORM_HEIGHT),
	})
	_register_platform_row_y(center_y)


func _max_scattered_platform_width_at(pos: Vector2) -> float:
	var half_max := minf(pos.x - MARGIN_X, WORLD_WIDTH - MARGIN_X - pos.x)
	return maxf(SCATTERED_PLATFORM_WIDTH_MIN, half_max * 2.0 - 8.0)


func _can_widen_platform_spec(spec: Dictionary, new_width: float) -> bool:
	var pos: Vector2 = spec["pos"]
	var candidate := _make_platform_spec(pos.x, pos.y, new_width)
	for other in _platform_specs:
		if other == spec:
			continue
		if _is_ground_platform(other):
			continue
		if not _platforms_have_min_vertical_gap(candidate, other):
			return false
		if _platforms_overlap(candidate, other):
			return false
	return true


func _widen_manhole_side_guard_eligible_platforms(rng: RandomNumberGenerator) -> void:
	const edge_pad := 28.0
	for spec in _brick_platform_specs():
		var xr := _platform_x_range(spec)
		if xr.y - xr.x - edge_pad * 2.0 < SIDE_GUARD_PLATFORM_MIN_PATROL_WIDTH:
			continue
		var pos: Vector2 = spec["pos"]
		var sz: Vector2 = spec["size"]
		var target_w := minf(
			sz.x * rng.randf_range(
				MANHOLE_SIDE_GUARD_PLATFORM_WIDTH_MULT_MIN,
				MANHOLE_SIDE_GUARD_PLATFORM_WIDTH_MULT_MAX
			),
			_max_scattered_platform_width_at(pos)
		)
		if target_w <= sz.x + 0.5:
			continue
		if _can_widen_platform_spec(spec, target_w):
			spec["size"] = Vector2(target_w, sz.y)
			continue
		for _shrink_try in 6:
			var eased_w := lerpf(sz.x, target_w, rng.randf_range(0.45, 0.85))
			eased_w = minf(eased_w, _max_scattered_platform_width_at(pos))
			if eased_w <= sz.x + 0.5:
				break
			if _can_widen_platform_spec(spec, eased_w):
				spec["size"] = Vector2(eased_w, sz.y)
				break


func _build_scattered_platforms(rng: RandomNumberGenerator) -> void:
	var stack_bottom: float = _ground_cy - 80.0
	if not _floor_y.is_empty():
		stack_bottom = _floor_y[0]
	var target_count := rng.randi_range(SCATTERED_PLATFORM_COUNT_MIN, SCATTERED_PLATFORM_COUNT_MAX)
	var try_mult := (
		MANHOLE_SCATTERED_PLATFORM_TRY_MULT
		if _is_manhole_sidescroll_layout()
		else SCATTERED_PLATFORM_TRY_MULT
	)
	var placed := 0
	for _try in range(target_count * try_mult):
		if placed >= target_count:
			break
		var width := rng.randf_range(120.0, 260.0)
		var row := rng.randi_range(0, GRID_ROWS - 1)
		var y := _floor_y[row] + rng.randf_range(-28.0, 28.0)
		y = clampf(y, MARGIN_TOP_Y + 36.0, stack_bottom - 32.0)
		var x := rng.randf_range(MARGIN_X + width * 0.5, WORLD_WIDTH - MARGIN_X - width * 0.5)
		if not _try_append_platform_at(x, y, width):
			continue
		placed += 1


func _brick_platform_specs() -> Array:
	var out: Array = []
	for spec in _platform_specs:
		if not _is_ground_platform(spec):
			out.append(spec)
	return out


func _ground_platform_spec() -> Dictionary:
	for spec in _platform_specs:
		if _is_ground_platform(spec):
			return spec
	return {}


func _platform_deck_y(spec: Dictionary) -> float:
	var pos: Vector2 = spec["pos"]
	var sz: Vector2 = spec["size"]
	return pos.y - sz.y * 0.5


func _platform_x_range(spec: Dictionary) -> Vector2:
	var pos: Vector2 = spec["pos"]
	var sz: Vector2 = spec["size"]
	return Vector2(pos.x - sz.x * 0.5, pos.x + sz.x * 0.5)


func _ladder_x_on_platform(x: float, spec: Dictionary) -> bool:
	var xr := _platform_x_range(spec)
	return x >= xr.x + PLATFORM_LADDER_X_PAD and x <= xr.y - PLATFORM_LADDER_X_PAD


func _platforms_x_overlap_for_ladder(lower_spec: Dictionary, upper_spec: Dictionary) -> bool:
	var lo := _platform_x_range(lower_spec)
	var hi := _platform_x_range(upper_spec)
	var left := maxf(lo.x, hi.x)
	var right := minf(lo.y, hi.y)
	return right - left > LADDER_WIDTH + PLATFORM_LADDER_X_PAD * 2.0


func _ladder_overlap_x_bounds(lower_spec: Dictionary, upper_spec: Dictionary) -> Vector2:
	var lo := _platform_x_range(lower_spec)
	var hi := _platform_x_range(upper_spec)
	var left := maxf(lo.x, hi.x) + PLATFORM_LADDER_X_PAD
	var right := minf(lo.y, hi.y) - PLATFORM_LADDER_X_PAD
	return Vector2(left, right)


func _pick_ladder_x_in_overlap(
	lower_spec: Dictionary, upper_spec: Dictionary, rng: RandomNumberGenerator, base_x: float = 0.0
) -> float:
	var bounds := _ladder_overlap_x_bounds(lower_spec, upper_spec)
	if bounds.y <= bounds.x:
		return NAN
	if base_x > 0.0:
		return clampf(base_x, bounds.x, bounds.y)
	return rng.randf_range(bounds.x, bounds.y)


func _platform_ladder_split_widths(spec: Dictionary, ladder_x: float) -> Vector2:
	var xr := _platform_x_range(spec)
	var half_gap := LADDER_WIDTH * 0.5 + LADDER_PLATFORM_GAP_PAD
	var gap_left := maxf(xr.x, ladder_x - half_gap)
	var gap_right := minf(xr.y, ladder_x + half_gap)
	return Vector2(gap_left - xr.x, xr.y - gap_right)


func _platform_meets_min_ladder_segment_width(spec: Dictionary, ladder_x: float) -> bool:
	if not _ladder_x_on_platform(ladder_x, spec):
		return true
	var widths: Vector2 = _platform_ladder_split_widths(spec, ladder_x)
	const MIN_REMAINDER := 4.0
	if widths.x > MIN_REMAINDER and widths.x < MIN_LADDER_CONNECTED_PLATFORM_WIDTH:
		return false
	if widths.y > MIN_REMAINDER and widths.y < MIN_LADDER_CONNECTED_PLATFORM_WIDTH:
		return false
	return true


func _validate_ladder_platform_pair(
	lower_spec: Dictionary,
	upper_spec: Dictionary,
	x: float,
	top_y: float,
	bottom_y: float
) -> bool:
	if lower_spec.is_empty() or upper_spec.is_empty() or lower_spec == upper_spec:
		return false
	if not _platforms_x_overlap_for_ladder(lower_spec, upper_spec):
		return false
	if not _ladder_x_in_overlap_bounds(lower_spec, upper_spec, x):
		return false
	if absf(_platform_deck_y(lower_spec) - bottom_y) > PLATFORM_LADDER_Y_TOL:
		return false
	if absf(_platform_deck_y(upper_spec) - top_y) > PLATFORM_LADDER_Y_TOL:
		return false
	if not _platform_meets_min_ladder_segment_width(lower_spec, x):
		return false
	if not _platform_meets_min_ladder_segment_width(upper_spec, x):
		return false
	return _platform_deck_y(lower_spec) > _platform_deck_y(upper_spec)


func _ladder_x_in_overlap_bounds(
	lower_spec: Dictionary, upper_spec: Dictionary, x: float
) -> bool:
	var bounds := _ladder_overlap_x_bounds(lower_spec, upper_spec)
	return x >= bounds.x and x <= bounds.y


func _ladder_span_connects_platform_pair(x: float, top_y: float, bottom_y: float) -> bool:
	var lower_spec: Dictionary = {}
	var upper_spec: Dictionary = {}
	for spec in _platform_specs:
		if not _ladder_x_on_platform(x, spec):
			continue
		var deck := _platform_deck_y(spec)
		if absf(deck - bottom_y) <= PLATFORM_LADDER_Y_TOL:
			if lower_spec.is_empty() or deck > _platform_deck_y(lower_spec):
				lower_spec = spec
		if absf(deck - top_y) <= PLATFORM_LADDER_Y_TOL:
			if upper_spec.is_empty() or deck < _platform_deck_y(upper_spec):
				upper_spec = spec
	return _validate_ladder_platform_pair(lower_spec, upper_spec, x, top_y, bottom_y)


func _level_vertical_mid_y() -> float:
	return (_stack_top_y + _stack_bottom_y) * 0.5


func _is_upper_half_deck_y(deck_y: float) -> bool:
	return deck_y <= _level_vertical_mid_y()


func _is_upper_half_platform(spec: Dictionary) -> bool:
	return _is_upper_half_deck_y(_platform_deck_y(spec))


func _find_all_lower_platforms_for(upper_spec: Dictionary, max_count: int = 4) -> Array:
	var upper_deck := _platform_deck_y(upper_spec)
	var candidates: Array = []
	for spec in _platform_specs:
		var lower_deck := _platform_deck_y(spec)
		if lower_deck <= upper_deck + 8.0:
			continue
		if not _platforms_x_overlap_for_ladder(spec, upper_spec):
			continue
		var gap := lower_deck - upper_deck
		if gap > MAX_LADDER_HEIGHT or gap < MIN_PLATFORM_LADDER_HEIGHT:
			continue
		candidates.append({"lower": spec, "gap": gap})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["gap"]) < float(b["gap"])
	)
	var lowers: Array = []
	for item in candidates:
		if lowers.size() >= max_count:
			break
		lowers.append(item["lower"])
	return lowers


func _find_best_lower_platform_for(upper_spec: Dictionary) -> Dictionary:
	var upper_deck := _platform_deck_y(upper_spec)
	var best: Dictionary = {}
	var best_gap := 1e9
	for spec in _platform_specs:
		var lower_deck := _platform_deck_y(spec)
		if lower_deck <= upper_deck + 8.0:
			continue
		if not _platforms_x_overlap_for_ladder(spec, upper_spec):
			continue
		var gap := lower_deck - upper_deck
		if gap > MAX_LADDER_HEIGHT or gap < MIN_PLATFORM_LADDER_HEIGHT:
			continue
		if gap < best_gap:
			best_gap = gap
			best = spec
	return best


func _find_lower_platform_for(upper_spec: Dictionary) -> Dictionary:
	var best := _find_best_lower_platform_for(upper_spec)
	if not best.is_empty():
		return best
	var ground := _ground_platform_spec()
	if ground.is_empty():
		return {}
	if not _platforms_x_overlap_for_ladder(ground, upper_spec):
		return {}
	var gap := _platform_deck_y(ground) - _platform_deck_y(upper_spec)
	if gap < MIN_PLATFORM_LADDER_HEIGHT or gap > MAX_LADDER_HEIGHT:
		return {}
	return ground


func _try_place_ladder_between_specs(
	lower_spec: Dictionary,
	upper_spec: Dictionary,
	preferred_x: float,
	rng: RandomNumberGenerator
) -> bool:
	if lower_spec.is_empty() or upper_spec.is_empty():
		return false
	var head_y := _platform_deck_y(upper_spec)
	var foot_y := _platform_deck_y(lower_spec)
	if foot_y - head_y < MIN_PLATFORM_LADDER_HEIGHT or foot_y - head_y > MAX_LADDER_HEIGHT:
		return false
	var x_candidates: Array = []
	var preferred := _pick_ladder_x_in_overlap(lower_spec, upper_spec, rng, preferred_x)
	if not is_nan(preferred):
		x_candidates.append(preferred)
	var bounds := _ladder_overlap_x_bounds(lower_spec, upper_spec)
	if bounds.y > bounds.x:
		x_candidates.append(rng.randf_range(bounds.x, bounds.y))
		x_candidates.append((bounds.x + bounds.y) * 0.5)
		for offset in [MIN_LADDER_X_SEPARATION, -MIN_LADDER_X_SEPARATION]:
			x_candidates.append(clampf(preferred_x + offset, bounds.x, bounds.y))
	for x in x_candidates:
		if is_nan(x):
			continue
		if not _validate_ladder_platform_pair(lower_spec, upper_spec, x, head_y, foot_y):
			continue
		if _ladder_conflicts_with_placed(x, head_y, foot_y):
			continue
		_add_ladder_span(x, head_y, foot_y, lower_spec, upper_spec)
		return true
	return false


func _collect_random_platform_ladder_pairs(rng: RandomNumberGenerator) -> Array:
	var upper_pairs: Array = []
	var lower_pairs: Array = []
	var brick := _brick_platform_specs()
	for upper_spec in brick:
		var lowers := _find_all_lower_platforms_for(
			upper_spec, 6 if _is_upper_half_platform(upper_spec) else 3
		)
		if lowers.is_empty():
			continue
		var target: Array = upper_pairs if _is_upper_half_platform(upper_spec) else lower_pairs
		for lower_spec in lowers:
			target.append({"lower": lower_spec, "upper": upper_spec})
	upper_pairs.shuffle()
	lower_pairs.shuffle()
	var pairs: Array = []
	pairs.append_array(upper_pairs)
	pairs.append_array(lower_pairs)
	return pairs


func _y_band_ladder_count(band_top_y: float, band_bottom_y: float) -> int:
	var count := 0
	for spec in _ladder_specs:
		var lp: Vector2 = spec["pos"]
		var ls: Vector2 = spec["size"]
		var lad_top := lp.y - ls.y * 0.5
		var lad_bottom := lp.y + ls.y * 0.5
		if lad_bottom > band_top_y and lad_top < band_bottom_y:
			count += 1
	return count


func _y_band_has_ladder(band_top_y: float, band_bottom_y: float) -> bool:
	return _y_band_ladder_count(band_top_y, band_bottom_y) > 0


func _ladder_span_intersects_y_band(
	ladder_top_y: float, ladder_bottom_y: float, band_top_y: float, band_bottom_y: float
) -> bool:
	return ladder_bottom_y > band_top_y and ladder_top_y < band_bottom_y


func _collect_ladder_pairs_for_y_band(band_top_y: float, band_bottom_y: float) -> Array:
	var pairs: Array = []
	var band_center := (band_top_y + band_bottom_y) * 0.5
	for upper_spec in _brick_platform_specs():
		var upper_deck := _platform_deck_y(upper_spec)
		var try_lowers := _find_all_lower_platforms_for(upper_spec, 12)
		var ground := _ground_platform_spec()
		if not ground.is_empty() and _platforms_x_overlap_for_ladder(ground, upper_spec):
			try_lowers.append(ground)
		for lower_spec in try_lowers:
			if lower_spec.is_empty():
				continue
			var lower_deck := _platform_deck_y(lower_spec)
			if not _ladder_span_intersects_y_band(upper_deck, lower_deck, band_top_y, band_bottom_y):
				continue
			var span_center := (upper_deck + lower_deck) * 0.5
			pairs.append({
				"lower": lower_spec,
				"upper": upper_spec,
				"score": absf(span_center - band_center),
			})
	pairs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["score"]) < float(b["score"])
	)
	return pairs


func _preferred_x_for_y_band(
	band_index: int,
	slot_index: int,
	rng: RandomNumberGenerator,
	lower_spec: Dictionary,
	upper_spec: Dictionary
) -> float:
	var bounds := _ladder_overlap_x_bounds(lower_spec, upper_spec)
	if bounds.y <= bounds.x:
		return NAN
	if slot_index > 0:
		return _pick_ladder_x_in_overlap(lower_spec, upper_spec, rng)
	var pos: Vector2 = upper_spec["pos"]
	return _pick_ladder_x_in_overlap(lower_spec, upper_spec, rng, pos.x)


func _place_y_band_ladder(
	rng: RandomNumberGenerator,
	band_top_y: float,
	band_bottom_y: float,
	band_index: int,
	slot_index: int = 0
) -> bool:
	var pairs := _collect_ladder_pairs_for_y_band(band_top_y, band_bottom_y)
	if pairs.is_empty():
		return false
	if slot_index > 0:
		pairs.shuffle()
	for pair_idx in range(pairs.size()):
		var pair: Dictionary = pairs[(pair_idx + slot_index * 5) % pairs.size()]
		var lower_spec: Dictionary = pair["lower"]
		var upper_spec: Dictionary = pair["upper"]
		var x := _preferred_x_for_y_band(band_index, slot_index, rng, lower_spec, upper_spec)
		if _try_place_ladder_between_specs(lower_spec, upper_spec, x, rng):
			return true
		if slot_index > 0:
			var overlap_bounds := _ladder_overlap_x_bounds(lower_spec, upper_spec)
			if overlap_bounds.y > overlap_bounds.x:
				x = rng.randf_range(overlap_bounds.x, overlap_bounds.y)
				if _try_place_ladder_between_specs(lower_spec, upper_spec, x, rng):
					return true
	return false


func _force_place_ladder_in_y_band(
	rng: RandomNumberGenerator,
	band_top_y: float,
	band_bottom_y: float,
	band_index: int
) -> bool:
	var pairs := _collect_ladder_pairs_for_y_band(band_top_y, band_bottom_y)
	if pairs.is_empty():
		return false
	pairs.shuffle()
	for pair in pairs:
		var lower_spec: Dictionary = pair["lower"]
		var upper_spec: Dictionary = pair["upper"]
		var bounds := _ladder_overlap_x_bounds(lower_spec, upper_spec)
		if bounds.y <= bounds.x:
			continue
		for _try in range(10):
			var x := rng.randf_range(bounds.x, bounds.y)
			if _try_place_ladder_between_specs(lower_spec, upper_spec, x, rng):
				return true
	return _place_y_band_ladder(rng, band_top_y, band_bottom_y, band_index, rng.randi_range(0, 3))


func _ensure_vertical_ladder_y_coverage(rng: RandomNumberGenerator) -> void:
	var target := _ladders_per_y_band_target()
	var pass_count := 5 if _is_manhole_sidescroll_layout() else 3
	for _pass in range(pass_count):
		var y_cursor := _stack_bottom_y
		var band_index := 0
		while y_cursor > _stack_top_y + 8.0:
			var interval := rng.randf_range(LADDER_Y_BAND_MIN, LADDER_Y_BAND_MAX)
			var band_bottom := y_cursor
			var band_top := maxf(band_bottom - interval, _stack_top_y)
			for slot in range(target):
				if _y_band_ladder_count(band_top, band_bottom) >= target:
					break
				if _place_y_band_ladder(rng, band_top, band_bottom, band_index, slot):
					continue
				if _is_manhole_sidescroll_layout():
					_force_place_ladder_in_y_band(rng, band_top, band_bottom, band_index)
			band_index += 1
			y_cursor = band_top
			if band_top <= _stack_top_y + 1.0:
				break


func _ensure_manhole_y_band_ladder_minimum(rng: RandomNumberGenerator) -> void:
	if not _is_manhole_sidescroll_layout():
		return
	var target := MANHOLE_LADDERS_PER_Y_BAND
	var band_h := (LADDER_Y_BAND_MIN + LADDER_Y_BAND_MAX) * 0.5
	var y_cursor := _stack_bottom_y
	var band_index := 0
	while y_cursor > _stack_top_y + 8.0:
		var band_top := maxf(y_cursor - band_h, _stack_top_y)
		var fail_streak := 0
		while _y_band_ladder_count(band_top, y_cursor) < target and fail_streak < 32:
			var before := _y_band_ladder_count(band_top, y_cursor)
			var slot := before
			if not _place_y_band_ladder(rng, band_top, y_cursor, band_index, slot):
				_force_place_ladder_in_y_band(rng, band_top, y_cursor, band_index)
			var after := _y_band_ladder_count(band_top, y_cursor)
			if after > before:
				fail_streak = 0
			else:
				fail_streak += 1
		band_index += 1
		y_cursor = band_top
		if band_top <= _stack_top_y + 1.0:
			break


func _ensure_upper_half_ladders(rng: RandomNumberGenerator) -> void:
	const TARGET := LADDER_UPPER_HALF_TARGET
	var placed := 0
	var upper_platforms: Array = []
	for spec in _brick_platform_specs():
		if _is_upper_half_platform(spec):
			upper_platforms.append(spec)
	upper_platforms.shuffle()
	for upper_spec in upper_platforms:
		if placed >= TARGET:
			break
		if not _platform_ladder_connected(upper_spec):
			for lower_spec in _find_all_lower_platforms_for(upper_spec, 6):
				var pos: Vector2 = upper_spec["pos"]
				var x := _pick_ladder_x_in_overlap(lower_spec, upper_spec, rng, pos.x)
				if _try_place_ladder_between_specs(lower_spec, upper_spec, x, rng):
					placed += 1
					break
		for lower_spec in _find_all_lower_platforms_for(upper_spec, 4):
			if placed >= TARGET:
				break
			var pos: Vector2 = upper_spec["pos"]
			var x := _pick_ladder_x_in_overlap(lower_spec, upper_spec, rng, pos.x)
			if _try_place_ladder_between_specs(lower_spec, upper_spec, x, rng):
				placed += 1


func _prune_invalid_ladder_specs() -> void:
	var kept: Array = []
	for spec in _ladder_specs:
		var lp: Vector2 = spec["pos"]
		var ls: Vector2 = spec["size"]
		var top_y := lp.y - ls.y * 0.5
		var bottom_y := lp.y + ls.y * 0.5
		if _ladder_span_connects_platform_pair(lp.x, top_y, bottom_y):
			kept.append(spec)
	_ladder_specs = kept


func _is_valid_ladder_base_y(foot_y: float) -> bool:
	return foot_y >= _ladder_base_min_y - 2.0 and foot_y <= _ladder_base_max_y + 4.0


func _ladder_conflicts_with_placed(x: float, top_y: float, bottom_y: float) -> bool:
	for spec in _ladder_specs:
		var placed_pos: Vector2 = spec["pos"]
		var placed_size: Vector2 = spec["size"]
		if absf(x - placed_pos.x) < MIN_LADDER_X_SEPARATION:
			return true
		var other_top := placed_pos.y - placed_size.y * 0.5
		var other_bottom := placed_pos.y + placed_size.y * 0.5
		var x_overlap := absf(x - placed_pos.x) < (LADDER_WIDTH + placed_size.x) * 0.45
		if x_overlap and not (bottom_y < other_top or top_y > other_bottom):
			return true
	return false


func _ensure_spawn_ladders(rng: RandomNumberGenerator) -> void:
	var spawn_x: float = _spawn_column_x()
	var ground := _ground_platform_spec()
	if ground.is_empty():
		return
	var best_upper: Dictionary = {}
	var best_deck := -1e9
	for spec in _brick_platform_specs():
		var pos: Vector2 = spec["pos"]
		if absf(pos.x - spawn_x) > 520.0:
			continue
		var deck := _platform_deck_y(spec)
		if deck < best_deck:
			continue
		if not _platforms_x_overlap_for_ladder(ground, spec):
			continue
		var gap := _platform_deck_y(ground) - deck
		if gap < MIN_PLATFORM_LADDER_HEIGHT or gap > MAX_LADDER_HEIGHT:
			continue
		best_deck = deck
		best_upper = spec
	if not best_upper.is_empty():
		_try_place_ladder_between_specs(ground, best_upper, spawn_x, rng)


func _build_random_ladders(rng: RandomNumberGenerator) -> void:
	_ensure_ladder_for_every_platform(rng)
	_ensure_spawn_ladders(rng)
	var pairs := _collect_random_platform_ladder_pairs(rng)
	var placed_upper := 0
	var placed_lower := 0
	for pair in pairs:
		var upper_spec: Dictionary = pair["upper"]
		var is_upper := _is_upper_half_platform(upper_spec)
		if is_upper and placed_upper >= LADDER_EXTRA_UPPER_COUNT:
			continue
		if not is_upper and placed_lower >= LADDER_EXTRA_LOWER_COUNT:
			continue
		var lower_spec: Dictionary = pair["lower"]
		var pos: Vector2 = upper_spec["pos"]
		var x := _pick_ladder_x_in_overlap(lower_spec, upper_spec, rng, pos.x)
		if _try_place_ladder_between_specs(lower_spec, upper_spec, x, rng):
			if is_upper:
				placed_upper += 1
			else:
				placed_lower += 1
	_ensure_upper_half_ladders(rng)
	_ensure_vertical_ladder_y_coverage(rng)
	_ensure_manhole_y_band_ladder_minimum(rng)
	_prune_invalid_ladder_specs()


func _platform_ladder_connected(spec: Dictionary) -> bool:
	var deck_y := _platform_deck_y(spec)
	const Y_TOL := PLATFORM_LADDER_Y_TOL
	const X_PAD := 26.0
	var pos: Vector2 = spec["pos"]
	var sz: Vector2 = spec["size"]
	for lad in _ladder_specs:
		var lp: Vector2 = lad["pos"]
		var ls: Vector2 = lad["size"]
		if absf(lp.x - pos.x) > sz.x * 0.5 + LADDER_WIDTH * 0.5 + X_PAD:
			continue
		var lad_top := lp.y - ls.y * 0.5
		var lad_bottom := lp.y + ls.y * 0.5
		if absf(lad_top - deck_y) < Y_TOL or absf(lad_bottom - deck_y) < Y_TOL:
			return true
	return false


func _try_place_mandatory_ladder_for_platform(spec: Dictionary, rng: RandomNumberGenerator) -> bool:
	var max_lowers := 7 if _is_upper_half_platform(spec) else 3
	var lowers := _find_all_lower_platforms_for(spec, max_lowers)
	if lowers.is_empty():
		var one := _find_lower_platform_for(spec)
		if not one.is_empty():
			lowers = [one]
	var pos: Vector2 = spec["pos"]
	for lower_spec in lowers:
		if lower_spec.is_empty():
			continue
		for _attempt in range(10 if _is_upper_half_platform(spec) else 6):
			var x := _pick_ladder_x_in_overlap(lower_spec, spec, rng, pos.x)
			if _try_place_ladder_between_specs(lower_spec, spec, x, rng):
				return true
	return false


func _ensure_ladder_for_every_platform(rng: RandomNumberGenerator) -> void:
	var specs := _brick_platform_specs()
	specs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return _platform_deck_y(a) < _platform_deck_y(b)
	)
	for spec in specs:
		if _platform_ladder_connected(spec):
			continue
		var skip_chance := 0.0 if _is_manhole_sidescroll_layout() else LADDER_MANDATORY_SKIP_CHANCE
		if rng.randf() < skip_chance:
			continue
		_try_place_mandatory_ladder_for_platform(spec, rng)


func _add_ladder_span(
	x: float,
	top_y: float,
	bottom_y: float,
	lower_spec: Dictionary = {},
	upper_spec: Dictionary = {}
) -> void:
	if not lower_spec.is_empty() and not upper_spec.is_empty():
		top_y = _platform_deck_y(upper_spec)
		bottom_y = _platform_deck_y(lower_spec)
		if not _validate_ladder_platform_pair(lower_spec, upper_spec, x, top_y, bottom_y):
			return
	else:
		if not _ladder_span_connects_platform_pair(x, top_y, bottom_y):
			return
	var height := bottom_y - top_y
	if height < MIN_PLATFORM_LADDER_HEIGHT or height > MAX_LADDER_HEIGHT:
		return
	_ladder_specs.append({
		"pos": Vector2(x, (top_y + bottom_y) * 0.5),
		"size": Vector2(LADDER_WIDTH, height),
	})


func _place_spawn_and_goal(rng: RandomNumberGenerator) -> void:
	var spawn_x: float = _spawn_column_x()
	_spawn_position = Vector2(spawn_x, _ground_cy - GROUND_HEIGHT * 0.5 - 18.0)

	var finish_x := _pick_finish_x(rng, spawn_x)
	var top_row := GRID_ROWS - 1
	var goal_w := rng.randf_range(240.0, 380.0)
	var goal_y := _floor_y[top_row] + rng.randf_range(-16.0, 8.0)
	var ground := _ground_platform_spec()
	var column_top := _find_highest_platform_near_x(finish_x, FINISH_PLATFORM_SEARCH_HALF_WIDTH)
	var lower_spec := column_top if not column_top.is_empty() else ground
	var goal_spec := _try_append_clamped_platform(finish_x, goal_y, goal_w, lower_spec)
	if not goal_spec.is_empty():
		_try_place_ladder_between_specs(lower_spec, goal_spec, finish_x, rng)
		_finish_position = Vector2(finish_x, _finish_zone_y_for_platform(goal_spec))
	else:
		_finish_position = Vector2(finish_x, _finish_zone_y_for_platform(column_top))


func _rebuild_geometry() -> void:
	_build_ladders()
	_build_platforms()
	_finalize_geometry_rebuild()


func _rebuild_geometry_spread() -> void:
	_layout_ready = false
	await _build_ladders_spread()
	await _build_platforms_spread()
	_finalize_geometry_rebuild()


func _finalize_geometry_rebuild() -> void:
	if start_zone:
		start_zone.position = _spawn_position
		start_zone.z_index = LADDER_Z_INDEX + 1
	if finish_zone:
		finish_zone.position = _finish_position
		finish_zone.z_index = LADDER_Z_INDEX + 1
	_layout_ready = true


func _build_ladders_spread() -> void:
	if ladders_root == null:
		return
	for child in ladders_root.get_children():
		child.queue_free()
	var budget_start := Time.get_ticks_usec()
	for spec in _ladder_specs:
		_add_ladder_from_spec(spec)
		if Time.get_ticks_usec() - budget_start > GEOMETRY_REBUILD_BUDGET_USEC:
			await get_tree().process_frame
			budget_start = Time.get_ticks_usec()


func _add_ladder_from_spec(spec: Dictionary) -> void:
	var pos: Vector2 = spec["pos"]
	var size: Vector2 = spec["size"]
	var area := Area2D.new()
	area.position = pos
	area.collision_layer = PhysicsLayers.SIDESCROLL_ZONE
	area.collision_mask = PhysicsLayers.PLAYER
	area.monitoring = true
	area.monitorable = false
	area.z_index = LADDER_Z_INDEX
	area.z_as_relative = false
	if LADDER_SCRIPT:
		area.set_script(LADDER_SCRIPT)
	area.add_to_group("sidescroll_ladder")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	area.add_child(shape)
	var vis := _make_rect_polygon(size, LADDER_COLOR)
	vis.z_index = LADDER_Z_INDEX
	vis.z_as_relative = false
	area.add_child(vis)
	_add_ladder_side_rails(area, size)
	_add_ladder_rungs(area, size.y)
	ladders_root.add_child(area)


func _collect_platform_segment_rects() -> Array:
	var segments: Array = []
	if platforms_root == null:
		return segments
	var ladder_rects := _collect_ladder_world_rects()
	for spec in _platform_specs:
		var plat_rect := _rect_from_center_size(spec["pos"], spec["size"])
		var plat_segments: Array
		if _is_ground_platform(spec):
			plat_segments = [plat_rect]
		else:
			var gaps := _ladder_gap_intervals_on_platform(plat_rect, ladder_rects)
			plat_segments = _split_platform_with_gaps(plat_rect, gaps)
			if plat_segments.is_empty() and gaps.is_empty():
				plat_segments = [plat_rect]
		for seg in plat_segments:
			segments.append(seg)
	return segments


func _build_platforms_spread() -> void:
	if platforms_root == null:
		return
	for child in platforms_root.get_children():
		child.queue_free()
	var segments := _collect_platform_segment_rects()
	var budget_start := Time.get_ticks_usec()
	for seg in segments:
		_add_platform_body(seg)
		if Time.get_ticks_usec() - budget_start > GEOMETRY_REBUILD_BUDGET_USEC:
			await get_tree().process_frame
			budget_start = Time.get_ticks_usec()


func _build_ladders() -> void:
	if ladders_root == null:
		return
	for child in ladders_root.get_children():
		child.queue_free()
	for spec in _ladder_specs:
		_add_ladder_from_spec(spec)


func _build_platforms() -> void:
	if platforms_root == null:
		return
	for child in platforms_root.get_children():
		child.queue_free()
	for seg in _collect_platform_segment_rects():
		_add_platform_body(seg)


func _rect_from_center_size(center: Vector2, size: Vector2) -> Rect2:
	return Rect2(center - size * 0.5, size)


func _collect_ladder_world_rects() -> Array:
	var rects: Array = []
	for spec in _ladder_specs:
		rects.append(_rect_from_center_size(spec["pos"], spec["size"]))
	return rects


func _rects_overlap_on_axis(a0: float, a1: float, b0: float, b1: float) -> bool:
	return a1 > b0 and b1 > a0


func _ladder_gap_intervals_on_platform(plat: Rect2, ladder_rects: Array) -> Array:
	var gaps: Array = []
	var plat_left := plat.position.x
	var plat_right := plat.position.x + plat.size.x
	var plat_top := plat.position.y
	var plat_bottom := plat.position.y + plat.size.y
	const GAP_PAD := LADDER_PLATFORM_GAP_PAD
	for lad in ladder_rects:
		if not lad is Rect2:
			continue
		var lad_rect: Rect2 = lad
		var lad_left := lad_rect.position.x
		var lad_right := lad_rect.position.x + lad_rect.size.x
		var lad_top := lad_rect.position.y
		var lad_bottom := lad_rect.position.y + lad_rect.size.y
		if not _rects_overlap_on_axis(plat_top, plat_bottom, lad_top, lad_bottom):
			continue
		if not _rects_overlap_on_axis(plat_left, plat_right, lad_left, lad_right):
			continue
		var gap_left := maxf(plat_left, lad_left - GAP_PAD)
		var gap_right := minf(plat_right, lad_right + GAP_PAD)
		if gap_right - gap_left > 8.0:
			gaps.append(Vector2(gap_left, gap_right))
	return _merge_gap_intervals(gaps)


func _merge_gap_intervals(gaps: Array) -> Array:
	if gaps.is_empty():
		return []
	gaps.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var merged: Array = [gaps[0]]
	for i in range(1, gaps.size()):
		var g: Vector2 = gaps[i]
		var last: Vector2 = merged[-1]
		if g.x <= last.y:
			merged[-1] = Vector2(last.x, maxf(last.y, g.y))
		else:
			merged.append(g)
	return merged


func _split_platform_with_gaps(plat: Rect2, gaps: Array) -> Array:
	if gaps.is_empty():
		return [plat]
	var segments: Array = []
	var plat_left := plat.position.x
	var plat_right := plat.position.x + plat.size.x
	var cursor := plat_left
	var min_seg := MIN_LADDER_CONNECTED_PLATFORM_WIDTH
	for gap in gaps:
		var gap_left: float = gap.x
		var gap_right: float = gap.y
		if gap_left > cursor + min_seg - 0.5:
			segments.append(
				Rect2(Vector2(cursor, plat.position.y), Vector2(gap_left - cursor, plat.size.y))
			)
		cursor = maxf(cursor, gap_right)
	if plat_right > cursor + min_seg - 0.5:
		segments.append(
			Rect2(Vector2(cursor, plat.position.y), Vector2(plat_right - cursor, plat.size.y))
		)
	return segments


func _add_platform_body(world_rect: Rect2) -> void:
	var center := world_rect.get_center()
	var size := world_rect.size
	var body := StaticBody2D.new()
	body.position = center
	body.collision_layer = PhysicsLayers.SIDESCROLL_WORLD
	body.collision_mask = 0
	body.z_index = TERRAIN_Z_INDEX
	body.z_as_relative = false
	var shape := CollisionShape2D.new()
	var rect_shape := RectangleShape2D.new()
	rect_shape.size = size
	shape.shape = rect_shape
	body.add_child(shape)
	var vis := _make_rect_polygon(size, BRICK_COLOR)
	vis.z_index = TERRAIN_Z_INDEX
	vis.z_as_relative = false
	body.add_child(vis)
	platforms_root.add_child(body)


func _add_ladder_side_rails(parent: Node2D, size: Vector2) -> void:
	var half_h := size.y * 0.5
	var half_w := size.x * 0.5
	var rail_color := LADDER_COLOR.darkened(0.28)
	for side_idx in 2:
		var side: float = -1.0 if side_idx == 0 else 1.0
		var rail := Polygon2D.new()
		var x0: float = side * (half_w - LADDER_RAIL_WIDTH * 0.5)
		var x1: float = side * half_w
		rail.polygon = PackedVector2Array([
			Vector2(x0, -half_h),
			Vector2(x1, -half_h),
			Vector2(x1, half_h),
			Vector2(x0, half_h),
		])
		rail.color = rail_color
		rail.z_index = LADDER_Z_INDEX
		rail.z_as_relative = false
		parent.add_child(rail)


func _add_ladder_rungs(parent: Node2D, height: float) -> void:
	const RUNG_SPACING := 34.0
	var half_h := height * 0.5
	var y := -half_h + RUNG_SPACING * 0.5
	var rung_color := LADDER_COLOR.darkened(0.22)
	while y < half_h - 4.0:
		var rung := Line2D.new()
		rung.width = 3.0
		rung.default_color = rung_color
		rung.points = PackedVector2Array([
			Vector2(-LADDER_WIDTH * 0.38, y),
			Vector2(LADDER_WIDTH * 0.38, y),
		])
		rung.z_index = LADDER_Z_INDEX
		rung.z_as_relative = false
		parent.add_child(rung)
		y += RUNG_SPACING


func _make_rect_polygon(size: Vector2, color: Color) -> Polygon2D:
	var half := size * 0.5
	var poly := Polygon2D.new()
	poly.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y),
		Vector2(half.x, -half.y),
		Vector2(half.x, half.y),
		Vector2(-half.x, half.y),
	])
	poly.color = color
	return poly
