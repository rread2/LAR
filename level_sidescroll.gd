extends Node2D
## Mission 4: Lode Runner sidescroller — 3 route highways + scattered platforms and long ladders.

const WORLD_WIDTH := 2800.0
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
const MARGIN_BOTTOM_Y := 48.0

const BRICK_COLOR := Color(0.58, 0.44, 0.30, 1.0)
const LADDER_COLOR := Color(0.78, 0.62, 0.36, 0.9)

@onready var platforms_root: Node2D = $Platforms
@onready var ladders_root: Node2D = $Ladders
@onready var start_zone: Area2D = $StartZone
@onready var finish_zone: Area2D = $FinishZone

var _platform_specs: Array = []
var _ladder_specs: Array = []
var _spawn_position := Vector2(160.0, 1320.0)
var _finish_position := Vector2(2620.0, 140.0)
var _layout_ready := false

var _cell_w := 140.0
var _row_h := 72.0
var _floor_y: Array[float] = []
var _row_has_platform: Array[bool] = []  # grid row index -> brick tier exists
var _ground_cy := 0.0
var _route_lane_centers: Array[float] = []
var _ladder_base_min_y := 0.0  # highest allowed ladder foot (2/3 up the level)
var _ladder_base_max_y := 0.0  # lowest allowed ladder foot (ground deck)
var _stack_top_y := 0.0
var _stack_bottom_y := 0.0
const MAX_LADDER_HEIGHT := 690.0
const LADDER_Y_BAND_MIN := 105.0
const LADDER_Y_BAND_MAX := 135.0
const LADDERS_PER_Y_BAND := 2
const LADDER_EXTRA_UPPER_COUNT := 62
const LADDER_EXTRA_LOWER_COUNT := 24
const LADDER_UPPER_HALF_TARGET := 38
const ROUTE_PATH_COUNT := 3
const LADDER_RAIL_WIDTH := 5.0
const PLATFORM_LADDER_Y_TOL := 16.0
const PLATFORM_LADDER_X_PAD := 10.0
const MIN_PLATFORM_LADDER_HEIGHT := 18.0


func _ready() -> void:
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
		_rebuild_geometry()
		if multiplayer.multiplayer_peer != null and multiplayer.is_server():
			sync_sidescroll_layout.rpc(_pack_layout())


func get_spawn_position() -> Vector2:
	return _spawn_position


func get_finish_position() -> Vector2:
	return _finish_position


func get_world_size() -> Vector2:
	return Vector2(WORLD_WIDTH, WORLD_HEIGHT)


func is_layout_ready() -> bool:
	return _layout_ready


func _should_generate_layout() -> bool:
	return Lobby.is_sidescroll_mission_id() or Lobby.uses_manhole_sidescroll()


func _defer_layout_until_manhole_entry() -> bool:
	return Lobby.uses_manhole_sidescroll() and not Lobby.is_sidescroll_mission_id()


func ensure_layout_ready() -> void:
	if _layout_ready:
		return
	if not _should_generate_layout():
		return
	if multiplayer.multiplayer_peer != null and not multiplayer.is_server():
		return
	_generate_layout()
	_rebuild_geometry()
	if multiplayer.multiplayer_peer != null and multiplayer.is_server():
		sync_sidescroll_layout.rpc(_pack_layout())


@rpc("authority", "reliable")
func sync_sidescroll_layout(data: Dictionary) -> void:
	_unpack_layout(data)
	_rebuild_geometry()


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
	}


func _unpack_layout(data: Dictionary) -> void:
	_spawn_position = Vector2(float(data.get("spawn_x", 160.0)), float(data.get("spawn_y", 1320.0)))
	_finish_position = Vector2(float(data.get("finish_x", 2620.0)), float(data.get("finish_y", 140.0)))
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


func _generate_layout() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	_platform_specs.clear()
	_ladder_specs.clear()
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

	_route_lane_centers.clear()
	_build_three_route_paths(rng)
	_build_scattered_platforms(rng)
	_place_spawn_and_goal(rng)
	_build_random_ladders(rng)


func _col_center_x(col: int) -> float:
	return MARGIN_X + (float(col) + 0.5) * _cell_w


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


func _platform_in_route_lane(center_x: float) -> bool:
	const LANE_HALF_WIDTH := 130.0
	for lane_x in _route_lane_centers:
		if absf(center_x - lane_x) < LANE_HALF_WIDTH:
			return true
	return false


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


func _platform_placement_allowed(
	center_x: float, center_y: float, width: float, check_route_lane: bool = true
) -> bool:
	if check_route_lane and _platform_in_route_lane(center_x):
		return false
	var candidate := _make_platform_spec(center_x, center_y, width)
	var half := Vector2(width * 0.5, PLATFORM_HEIGHT * 0.5)
	var pad := Vector2(28.0, 22.0)
	var rect := Rect2(Vector2(center_x, center_y) - half - pad, (half + pad) * 2.0)
	for spec in _platform_specs:
		if not _platforms_have_min_vertical_gap(candidate, spec):
			return false
		if _is_ground_platform(spec):
			continue
		if rect.intersects(_platform_rect(spec), true):
			return false
	return true


func _try_append_platform_at(
	center_x: float, center_y: float, width: float, check_route_lane: bool = true
) -> bool:
	if not _platform_placement_allowed(center_x, center_y, width, check_route_lane):
		return false
	_append_platform_at(center_x, center_y, width)
	return true


func _route_lane_x(lane: int, rng: RandomNumberGenerator) -> float:
	var usable_left := MARGIN_X + 100.0
	var usable_right := WORLD_WIDTH - MARGIN_X - 100.0
	var frac := 0.2
	if lane == 1:
		frac = 0.5
	elif lane == 2:
		frac = 0.8
	return clampf(
		lerpf(usable_left, usable_right, frac) + rng.randf_range(-36.0, 36.0),
		usable_left,
		usable_right
	)


func _build_three_route_paths(rng: RandomNumberGenerator) -> void:
	var path_steps: Array[int] = []
	var r := 0
	while r < GRID_ROWS:
		path_steps.append(r)
		r += 2
	if path_steps.is_empty():
		path_steps.append(0)
	var last_step: int = path_steps[path_steps.size() - 1]
	if last_step != GRID_ROWS - 1:
		path_steps.append(GRID_ROWS - 1)

	for lane in range(ROUTE_PATH_COUNT):
		var lane_x := _route_lane_x(lane, rng)
		_route_lane_centers.append(lane_x)
		var lane_width := rng.randf_range(220.0, 340.0)

		var first_row: int = path_steps[0]
		var first_y: float = _floor_y[first_row] + rng.randf_range(-14.0, 14.0)
		first_y = _clamp_upper_center_y_below_lower_spec(_ground_platform_spec(), first_y)
		if not _try_append_platform_at(lane_x, first_y, lane_width, false):
			continue
		var first_spec: Dictionary = _platform_specs[_platform_specs.size() - 1]
		_try_place_ladder_between_specs(_ground_platform_spec(), first_spec, lane_x, rng)

		var prev_spec: Dictionary = first_spec
		for step_i in range(1, path_steps.size()):
			var row: int = path_steps[step_i]
			var step_y: float = _floor_y[row] + rng.randf_range(-14.0, 14.0)
			step_y = _clamp_upper_center_y_below_lower_spec(prev_spec, step_y)
			if not _try_append_platform_at(lane_x, step_y, lane_width, false):
				continue
			var upper_spec: Dictionary = _platform_specs[_platform_specs.size() - 1]
			_try_place_ladder_between_specs(prev_spec, upper_spec, lane_x, rng)
			prev_spec = upper_spec


func _append_platform_at(center_x: float, center_y: float, width: float) -> void:
	_platform_specs.append({
		"pos": Vector2(center_x, center_y),
		"size": Vector2(width, PLATFORM_HEIGHT),
	})
	_register_platform_row_y(center_y)


func _build_scattered_platforms(rng: RandomNumberGenerator) -> void:
	var stack_bottom: float = _ground_cy - 80.0
	if not _floor_y.is_empty():
		stack_bottom = _floor_y[0]
	var target_count := rng.randi_range(58, 78)
	var placed := 0
	for _try in range(target_count * 16):
		if placed >= target_count:
			break
		var width := rng.randf_range(130.0, 440.0)
		var row := rng.randi_range(0, GRID_ROWS - 1)
		var y := _floor_y[row] + rng.randf_range(-28.0, 28.0)
		y = clampf(y, MARGIN_TOP_Y + 36.0, stack_bottom - 32.0)
		var x := rng.randf_range(MARGIN_X + width * 0.5, WORLD_WIDTH - MARGIN_X - width * 0.5)
		if not _try_append_platform_at(x, y, width):
			continue
		placed += 1
	# Guarantee a few low platforms near spawn.
	for row in range(mini(4, GRID_ROWS)):
		if bool(_row_has_platform[row]):
			continue
		var y := _floor_y[row] + rng.randf_range(-16.0, 16.0)
		var width := rng.randf_range(180.0, 360.0)
		var x := rng.randf_range(MARGIN_X + 120.0, MARGIN_X + 620.0)
		_try_append_platform_at(x, y, width)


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
	if not _route_lane_centers.is_empty():
		var lane_x: float = _route_lane_centers[(band_index + slot_index) % _route_lane_centers.size()]
		return clampf(lane_x, bounds.x, bounds.y)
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


func _ensure_vertical_ladder_y_coverage(rng: RandomNumberGenerator) -> void:
	for _pass in range(3):
		var y_cursor := _stack_bottom_y
		var band_index := 0
		while y_cursor > _stack_top_y + 8.0:
			var interval := rng.randf_range(LADDER_Y_BAND_MIN, LADDER_Y_BAND_MAX)
			var band_bottom := y_cursor
			var band_top := maxf(band_bottom - interval, _stack_top_y)
			for slot in range(LADDERS_PER_Y_BAND):
				if _y_band_ladder_count(band_top, band_bottom) >= LADDERS_PER_Y_BAND:
					break
				if not _place_y_band_ladder(rng, band_top, band_bottom, band_index, slot):
					continue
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
	var spawn_x: float = _route_lane_centers[0] if not _route_lane_centers.is_empty() else _col_center_x(1)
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
	var spawn_x: float = _col_center_x(1)
	if not _route_lane_centers.is_empty():
		spawn_x = _route_lane_centers[0]
	_spawn_position = Vector2(spawn_x, _ground_cy - GROUND_HEIGHT * 0.5 - 18.0)
	var top_row := GRID_ROWS - 1
	var goal_w := rng.randf_range(260.0, 400.0)
	var finish_lane := mini(ROUTE_PATH_COUNT - 1, maxi(0, _route_lane_centers.size() - 1))
	for lane in range(mini(ROUTE_PATH_COUNT, _route_lane_centers.size())):
		var lane_x := _route_lane_centers[lane]
		var goal_y := _floor_y[top_row] + rng.randf_range(-20.0, 10.0)
		_try_append_platform_at(lane_x, goal_y, goal_w, false)
		if lane == finish_lane:
			_finish_position = Vector2(lane_x, goal_y - 52.0)


func _rebuild_geometry() -> void:
	_build_ladders()
	_build_platforms()
	if start_zone:
		start_zone.position = _spawn_position
		start_zone.z_index = LADDER_Z_INDEX + 1
	if finish_zone:
		finish_zone.position = _finish_position
		finish_zone.z_index = LADDER_Z_INDEX + 1
	_layout_ready = true


func _build_platforms() -> void:
	if platforms_root == null:
		return
	for child in platforms_root.get_children():
		child.queue_free()
	var ladder_rects := _collect_ladder_world_rects()
	for spec in _platform_specs:
		var plat_rect := _rect_from_center_size(spec["pos"], spec["size"])
		var segments: Array
		if _is_ground_platform(spec):
			segments = [plat_rect]
		else:
			var gaps := _ladder_gap_intervals_on_platform(plat_rect, ladder_rects)
			segments = _split_platform_with_gaps(plat_rect, gaps)
			if segments.is_empty():
				segments = [plat_rect]
		for seg in segments:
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
	const GAP_PAD := 10.0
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
	for gap in gaps:
		var gap_left: float = gap.x
		var gap_right: float = gap.y
		if gap_left > cursor + 4.0:
			segments.append(
				Rect2(Vector2(cursor, plat.position.y), Vector2(gap_left - cursor, plat.size.y))
			)
		cursor = maxf(cursor, gap_right)
	if plat_right > cursor + 4.0:
		segments.append(
			Rect2(Vector2(cursor, plat.position.y), Vector2(plat_right - cursor, plat.size.y))
		)
	return segments


func _add_platform_body(world_rect: Rect2) -> void:
	var center := world_rect.get_center()
	var size := world_rect.size
	var body := StaticBody2D.new()
	body.position = center
	body.collision_layer = 1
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


func _build_ladders() -> void:
	if ladders_root == null:
		return
	for child in ladders_root.get_children():
		child.queue_free()
	var ladder_script: Script = load("res://ladder.gd") as Script
	for spec in _ladder_specs:
		var pos: Vector2 = spec["pos"]
		var size: Vector2 = spec["size"]
		var area := Area2D.new()
		area.position = pos
		area.collision_layer = 0
		area.collision_mask = 2
		area.monitoring = true
		area.monitorable = false
		area.z_index = LADDER_Z_INDEX
		area.z_as_relative = false
		if ladder_script:
			area.set_script(ladder_script)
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
