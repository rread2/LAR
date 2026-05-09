extends Node2D

## Spawns obstacles at random positions; rectangles, some convex polygons (5–11 sides), and some L/T orthogonal buildings. No overlap.

const OBSTACLE_SCENE := preload("res://obstacle.tscn")

# Level size (height doubled)
const LEVEL_HEIGHT := 1440.0
const LEVEL_WIDTH := 7007.364

# Play area (avoid start left and finish right) — used for random obstacle positions
const SPAWN_X_MIN := 520.0  # 400 * 1.3
const SPAWN_X_MAX := LEVEL_WIDTH - 50.0
const SPAWN_Y_MIN := 50.0
const SPAWN_Y_MAX := LEVEL_HEIGHT - 50.0

# Obstacle perimeter: normal distribution (clamped)
const PERIMETER_MEAN := 320.0
const PERIMETER_STD_DEV := 50.0
const PERIMETER_MIN := 200.0
const PERIMETER_MAX := 3000.0
const BOUNDARY_OBSTACLE_PERIMETER_MIN := 1000.0

# Fewer obstacles, spread out, so multiple paths to finish are possible
const OBSTACLE_COUNT := 306
const BOUNDARY_OBSTACLES_PER_EDGE := 3
const PLACEMENT_ATTEMPTS := 5
const SPECIAL_OBSTACLE_WIDTH_MIN := 150.0
const SPECIAL_OBSTACLE_WIDTH_MAX := 300.0
const SPECIAL_OBSTACLE_HEIGHT_MIN := 500.0
const SPECIAL_OBSTACLE_HEIGHT_MAX := 700.0
const SPECIAL_OBSTACLE_MIN_PER_EDGE := 2
const SPECIAL_OBSTACLE_MAX_PER_EDGE := 5
const SPECIAL_OBSTACLE_INWARD_SPAWN_CHANCE := 0.15
const SPECIAL_OBSTACLE_INWARD_OFFSET := 20.0
const SPECIAL_OBSTACLE_SPAWN_X_TOP := [
	1035.0, 1725.0, 2415.0, 3105.0, 3795.0, 4485.0, 5175.0, 5865.0, 6555.0, 7245.0
]
const SPECIAL_OBSTACLE_SPAWN_X_BOTTOM := [
	1380.0, 2070.0, 2760.0, 3450.0, 4140.0, 4830.0, 5520.0, 6210.0, 6900.0, 7452.0
]
# Minimum gap between obstacle edges (increases effective spacing)
const MIN_GAP_BETWEEN_OBSTACLES := 60.0
const DIFFICULT_TERRAIN_GROUP_COUNT := 6
const DIFFICULT_TERRAIN_COVERAGE_RATIO := 0.15
const DIFFICULT_TERRAIN_STRIPE_SPACING := 18.0
const DIFFICULT_TERRAIN_Z_INDEX := 9
const POLY_MIN_SIDES := 5
const POLY_MAX_SIDES := 11
## Cumulative obstacle shape roll: [0, this) try convex polygon; [this, this+BUILDING_LT_FRACTION) try L/T; else rectangle.
const OBSTACLE_POLYGON_FRACTION := 0.34
const TERRAIN_POLYGON_FRACTION := 0.42
## Width of the second band on the same 0–1 roll (L/T), after the polygon band.
const BUILDING_LT_FRACTION := 0.28
## Minimum bbox short side (px) for L/T (smaller boxes stay rectangles so arms stay readable).
const MIN_LT_BUILDING_BOX := 44.0
## Cap axis-aligned bounding height (Y extent) for spawned / rebuilt obstacles.
const MAX_OBSTACLE_HEIGHT := 1300.0

var _difficult_terrain_entries: Array = []


func _clamp_obstacle_height(size: Vector2) -> Vector2:
	var out := size
	out.y = minf(out.y, MAX_OBSTACLE_HEIGHT)
	return out


func _vec2_array_to_dict_list(pts: PackedVector2Array) -> Array:
	var out: Array = []
	for p in pts:
		out.append({"x": p.x, "y": p.y})
	return out


func _dict_list_to_vec2_array(raw: Variant) -> PackedVector2Array:
	var out := PackedVector2Array()
	if typeof(raw) != TYPE_ARRAY:
		return out
	for item in raw as Array:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = item
		out.append(Vector2(float(d.get("x", 0.0)), float(d.get("y", 0.0))))
	return out


func _rect2_to_dict(r: Rect2) -> Dictionary:
	return {"x": r.position.x, "y": r.position.y, "w": r.size.x, "h": r.size.y}


func _dict_to_rect2(d: Dictionary) -> Rect2:
	return Rect2(
		Vector2(float(d.get("x", 0.0)), float(d.get("y", 0.0))),
		Vector2(float(d.get("w", 0.0)), float(d.get("h", 0.0)))
	)


func _rect_array_to_dict_list(rects: Array) -> Array:
	var out: Array = []
	for r0 in rects:
		if typeof(r0) != TYPE_RECT2:
			continue
		var r: Rect2 = r0
		out.append(_rect2_to_dict(r))
	return out


func _dict_list_to_rect_array(raw: Variant) -> Array:
	var out: Array = []
	if typeof(raw) != TYPE_ARRAY:
		return out
	for item in raw as Array:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		out.append(_dict_to_rect2(item as Dictionary))
	return out


func _make_l_ortho(W: float, H: float, rng: RandomNumberGenerator) -> Dictionary:
	var hx := W * 0.5
	var hy := H * 0.5
	var t := rng.randf_range(maxf(18.0, 0.22 * W), minf(0.52 * W, W - 18.0))
	var t2 := rng.randf_range(maxf(18.0, 0.22 * H), minf(0.52 * H, H - 18.0))
	var rects: Array = []
	rects.append(Rect2(Vector2(-hx, -hy), Vector2(t, H)))
	rects.append(Rect2(Vector2(-hx, hy - t2), Vector2(W, t2)))
	var outline := PackedVector2Array([
		Vector2(-hx, hy),
		Vector2(hx, hy),
		Vector2(hx, hy - t2),
		Vector2(-hx + t, hy - t2),
		Vector2(-hx + t, -hy),
		Vector2(-hx, -hy),
	])
	return {"outline": outline, "rects": rects}


func _make_t_ortho(W: float, H: float, rng: RandomNumberGenerator) -> Dictionary:
	var hx := W * 0.5
	var hy := H * 0.5
	var tb := rng.randf_range(maxf(12.0, 0.12 * H), minf(0.38 * H, H * 0.5 - 20.0))
	var sw := rng.randf_range(maxf(22.0, 0.26 * W), minf(0.58 * W, W - 24.0))
	var rects: Array = []
	rects.append(Rect2(Vector2(-hx, -hy), Vector2(W, tb)))
	rects.append(Rect2(Vector2(-sw * 0.5, -hy + tb), Vector2(sw, H - tb)))
	var outline := PackedVector2Array([
		Vector2(-sw * 0.5, hy),
		Vector2(sw * 0.5, hy),
		Vector2(sw * 0.5, -hy + tb),
		Vector2(hx, -hy + tb),
		Vector2(hx, -hy),
		Vector2(-hx, -hy),
		Vector2(-hx, -hy + tb),
		Vector2(-sw * 0.5, -hy + tb),
	])
	return {"outline": outline, "rects": rects}


## Axis-aligned size in parent space after applying the same rotation as obstacle.rotation (must match obstacle.gd basis).
func _ortho_aabb_size_for_spawn(outline: PackedVector2Array, rot: float) -> Vector2:
	if outline.is_empty():
		return Vector2.ZERO
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	var xf := Transform2D(Vector2(cos(rot), sin(rot)), Vector2(-sin(rot), cos(rot)), Vector2.ZERO)
	for p in outline:
		var q: Vector2 = xf * p
		mn.x = minf(mn.x, q.x)
		mn.y = minf(mn.y, q.y)
		mx.x = maxf(mx.x, q.x)
		mx.y = maxf(mx.y, q.y)
	return mx - mn


func _polygon_centroid(poly: PackedVector2Array) -> Vector2:
	var c := Vector2.ZERO
	for p in poly:
		c += p
	if poly.is_empty():
		return c
	return c / float(poly.size())


func _convex_polygon_half_extents(poly: PackedVector2Array) -> Vector2:
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	for p in poly:
		mn.x = minf(mn.x, p.x)
		mn.y = minf(mn.y, p.y)
		mx.x = maxf(mx.x, p.x)
		mx.y = maxf(mx.y, p.y)
	return (mx - mn) * 0.5


func _polygon_is_strictly_convex_ccw(poly: PackedVector2Array) -> bool:
	var n := poly.size()
	if n < 3:
		return false
	var sign := 0
	for i in n:
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % n]
		var c: Vector2 = poly[(i + 2) % n]
		var cr := (b - a).cross(c - b)
		if absf(cr) < 1e-4:
			return false
		var s := 1 if cr > 0.0 else -1
		if sign == 0:
			sign = s
		elif s != sign:
			return false
	return sign > 0


func _random_convex_polygon_local(rng: RandomNumberGenerator, target_half: Vector2, sides: int) -> PackedVector2Array:
	if sides < 3:
		return PackedVector2Array()
	for _gen in 48:
		var n := sides
		var base_step := TAU / float(n)
		var max_jitter := base_step * 0.22
		var pts := PackedVector2Array()
		var start := rng.randf() * TAU
		for i in n:
			var ang := start + float(i) * base_step + rng.randf_range(-max_jitter, max_jitter)
			var rad := rng.randf_range(0.62, 1.0)
			pts.append(Vector2(cos(ang), sin(ang)) * rad)
		if not _polygon_is_strictly_convex_ccw(pts):
			pts.reverse()
			if not _polygon_is_strictly_convex_ccw(pts):
				continue
		var mn := Vector2(INF, INF)
		var mx := Vector2(-INF, -INF)
		for p in pts:
			mn.x = minf(mn.x, p.x)
			mn.y = minf(mn.y, p.y)
			mx.x = maxf(mx.x, p.x)
			mx.y = maxf(mx.y, p.y)
		var span := mx - mn
		if span.x < 1e-3 or span.y < 1e-3:
			continue
		var sx := target_half.x / (span.x * 0.5)
		var sy := target_half.y / (span.y * 0.5)
		for j in pts.size():
			pts[j] = Vector2((pts[j].x - (mn.x + mx.x) * 0.5) * sx, (pts[j].y - (mn.y + mx.y) * 0.5) * sy)
		return pts
	return PackedVector2Array()


func _segment_intersection_dict(a1: Vector2, a2: Vector2, b1: Vector2, b2: Vector2) -> Dictionary:
	var r := a2 - a1
	var s := b2 - b1
	var denom := r.cross(s)
	var eps := 1e-5
	if absf(denom) < eps:
		return {"ok": false}
	var qp := b1 - a1
	var t := qp.cross(s) / denom
	var u := qp.cross(r) / denom
	if t >= -eps and t <= 1.0 + eps and u >= -eps and u <= 1.0 + eps:
		return {"ok": true, "point": a1 + r * clampf(t, 0.0, 1.0)}
	return {"ok": false}


func _ready() -> void:
	# Multiplayer clients must use the host's layout only; local RNG would diverge and desync
	# guard cones (raycasts), collisions, and strike feedback vs what the server simulates.
	if multiplayer.multiplayer_peer != null and not multiplayer.is_server():
		return
	_spawn_obstacles()
	_generate_difficult_terrain()
	_setup_navigation_region()
	if multiplayer.multiplayer_peer != null and multiplayer.is_server():
		sync_obstacle_layout.rpc(_serialize_obstacles_for_network())
		sync_difficult_terrain_layout.rpc(_serialize_difficult_terrain_for_network())


func _serialize_obstacles_for_network() -> Array:
	var out: Array = []
	var obstacles_node: Node2D = $Obstacles
	for i in obstacles_node.get_child_count():
		var obs: Node2D = obstacles_node.get_child(i) as Node2D
		if not is_instance_valid(obs):
			continue
		var sz: Vector2 = Vector2.ZERO
		var points: PackedVector2Array = PackedVector2Array()
		if obs.has_method("get_obstacle_size_for_network"):
			sz = obs.get_obstacle_size_for_network()
		if obs.has_method("get_obstacle_polygon_local_for_network"):
			points = obs.get_obstacle_polygon_local_for_network()
		if sz == Vector2.ZERO:
			var shape_node: CollisionShape2D = obs.get_node_or_null("Shape") as CollisionShape2D
			if shape_node != null and shape_node.shape != null:
				if shape_node.shape is RectangleShape2D:
					sz = (shape_node.shape as RectangleShape2D).size
				elif shape_node.shape is ConvexPolygonShape2D:
					points = (shape_node.shape as ConvexPolygonShape2D).points
					sz = _convex_polygon_half_extents(points) * 2.0
		if sz == Vector2.ZERO:
			continue
		var entry := {"position": obs.position, "size": sz}
		# Do not nest polygon under `if has_method(ortho)`: that outer branch is always taken for
		# Obstacle, so `elif points` would never run and clients would only get AABB size (rectangles).
		var ort: Array = []
		if obs.has_method("get_obstacle_ortho_rects"):
			ort = obs.get_obstacle_ortho_rects()
		if ort.size() >= 2:
			entry["ortho_rects"] = _rect_array_to_dict_list(ort)
			entry["ortho_outline"] = _vec2_array_to_dict_list(obs.get_obstacle_ortho_outline())
			if obs.has_method("get_obstacle_ortho_rotation"):
				entry["ortho_rot"] = obs.get_obstacle_ortho_rotation()
		elif points.size() >= POLY_MIN_SIDES:
			entry["points"] = _vec2_array_to_dict_list(points)
		out.append(entry)
	return out


@rpc("reliable")
func sync_obstacle_layout(entries: Array) -> void:
	if multiplayer.is_server():
		return
	_rebuild_obstacles_from_entries(entries)
	_setup_navigation_region()


func _serialize_difficult_terrain_for_network() -> Array:
	var out: Array = []
	for e0 in _difficult_terrain_entries:
		if typeof(e0) != TYPE_DICTIONARY:
			continue
		var e: Dictionary = e0
		var pos: Vector2 = e["position"]
		var size: Vector2 = e["size"]
		var entry := {"position": pos, "size": size}
		var poly: PackedVector2Array = e.get("points", PackedVector2Array()) as PackedVector2Array
		if poly.size() >= POLY_MIN_SIDES:
			entry["points"] = _vec2_array_to_dict_list(poly)
		out.append(entry)
	return out


@rpc("reliable")
func sync_difficult_terrain_layout(entries: Array) -> void:
	if multiplayer.is_server():
		return
	_rebuild_difficult_terrain_from_entries(entries)


func _clear_difficult_terrain_visuals() -> void:
	var terrain_node: Node2D = $DifficultTerrain
	while terrain_node.get_child_count() > 0:
		var child := terrain_node.get_child(0)
		terrain_node.remove_child(child)
		child.queue_free()


func _rebuild_difficult_terrain_from_entries(entries: Array) -> void:
	_difficult_terrain_entries.clear()
	for e in entries:
		if typeof(e) != TYPE_DICTIONARY:
			continue
		var pos: Vector2 = (e as Dictionary).get("position", Vector2.ZERO)
		var size: Vector2 = (e as Dictionary).get("size", Vector2.ZERO)
		var raw_pts: Variant = (e as Dictionary).get("points", [])
		var pts := _dict_list_to_vec2_array(raw_pts)
		if pts.size() >= POLY_MIN_SIDES:
			_difficult_terrain_entries.append({
				"position": pos,
				"size": _convex_polygon_half_extents(pts) * 2.0,
				"points": pts,
			})
		else:
			if size.x < 8.0 or size.y < 8.0:
				continue
			_difficult_terrain_entries.append({
				"position": pos,
				"size": size,
			})
	_draw_difficult_terrain_visuals()


func _draw_difficult_terrain_visuals() -> void:
	_clear_difficult_terrain_visuals()
	var terrain_node: Node2D = $DifficultTerrain
	terrain_node.z_index = DIFFICULT_TERRAIN_Z_INDEX
	for i in _difficult_terrain_entries.size():
		var e: Dictionary = _difficult_terrain_entries[i]
		var center: Vector2 = e["position"]
		var size: Vector2 = e["size"]
		var poly_local: PackedVector2Array = e.get("points", PackedVector2Array()) as PackedVector2Array
		var patch := Node2D.new()
		patch.name = "Patch%d" % i
		patch.position = center
		terrain_node.add_child(patch)
		var fill := Polygon2D.new()
		if poly_local.size() >= POLY_MIN_SIDES:
			fill.polygon = poly_local
		else:
			var half := size * 0.5
			fill.polygon = PackedVector2Array([
				Vector2(-half.x, -half.y),
				Vector2(half.x, -half.y),
				Vector2(half.x, half.y),
				Vector2(-half.x, half.y),
			])
		fill.color = Color(0.32, 0.34, 0.26, 0.35)
		patch.add_child(fill)
		if poly_local.size() >= POLY_MIN_SIDES:
			_add_diagonal_stripes_convex(patch, poly_local)
		else:
			_add_diagonal_stripes(patch, size)


## Diagonal stripes parallel to (1,1), spaced by DIFFICULT_TERRAIN_STRIPE_SPACING perpendicular to stripe direction.
## Works for any simple polygon (rect passed as 4 corners); clips each stripe to the full chord inside the patch.
func _add_diagonal_stripes_convex(parent: Node2D, poly_local: PackedVector2Array) -> void:
	if poly_local.size() < 3:
		return
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	for p in poly_local:
		mn.x = minf(mn.x, p.x)
		mn.y = minf(mn.y, p.y)
		mx.x = maxf(mx.x, p.x)
		mx.y = maxf(mx.y, p.y)
	var span := mx - mn
	if span.x < 2.0 or span.y < 2.0:
		return
	var u := Vector2(-1.0, 1.0).normalized()
	var v := Vector2(1.0, 1.0).normalized()
	var s_min := INF
	var s_max := -INF
	for p in poly_local:
		var sp: float = p.dot(u)
		s_min = minf(s_min, sp)
		s_max = maxf(s_max, sp)
	var L := span.length() * 2.0 + DIFFICULT_TERRAIN_STRIPE_SPACING * 4.0
	var s := s_min
	while s <= s_max + 0.25:
		var p0: Vector2 = u * s
		var p_line_a: Vector2 = p0 - v * L
		var p_line_b: Vector2 = p0 + v * L
		var hits: Array[Vector2] = []
		var n := poly_local.size()
		for j in n:
			var e0: Vector2 = poly_local[j]
			var e1: Vector2 = poly_local[(j + 1) % n]
			var isect: Dictionary = _segment_intersection_dict(p_line_a, p_line_b, e0, e1)
			if bool(isect.get("ok", false)):
				hits.append(isect["point"] as Vector2)
		if hits.size() >= 2:
			hits.sort_custom(func(a: Vector2, b: Vector2): return a.dot(v) < b.dot(v))
			var uniq: Array[Vector2] = []
			for hpt in hits:
				if uniq.is_empty() or uniq[uniq.size() - 1].distance_squared_to(hpt) > 0.04:
					uniq.append(hpt)
			if uniq.size() >= 2:
				var p_start: Vector2 = uniq[0]
				var p_end: Vector2 = uniq[uniq.size() - 1]
				if p_start.distance_squared_to(p_end) > 4.0:
					var line := Line2D.new()
					line.width = 2.0
					line.default_color = Color(0.16, 0.18, 0.13, 0.75)
					line.points = PackedVector2Array([p_start, p_end])
					parent.add_child(line)
		s += DIFFICULT_TERRAIN_STRIPE_SPACING


func _add_diagonal_stripes(parent: Node2D, size: Vector2) -> void:
	var half := size * 0.5
	var quad := PackedVector2Array([
		Vector2(-half.x, -half.y),
		Vector2(half.x, -half.y),
		Vector2(half.x, half.y),
		Vector2(-half.x, half.y),
	])
	_add_diagonal_stripes_convex(parent, quad)


func _generate_difficult_terrain() -> void:
	_difficult_terrain_entries.clear()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var total_area := LEVEL_WIDTH * LEVEL_HEIGHT * DIFFICULT_TERRAIN_COVERAGE_RATIO
	var base_area := total_area / float(DIFFICULT_TERRAIN_GROUP_COUNT)
	var remaining := total_area
	var terrain_w := LEVEL_WIDTH
	var terrain_h := LEVEL_HEIGHT
	var aspect := terrain_w / terrain_h
	var cols := maxi(1, int(round(sqrt(float(DIFFICULT_TERRAIN_GROUP_COUNT) * aspect))))
	var rows := int(ceil(float(DIFFICULT_TERRAIN_GROUP_COUNT) / float(cols)))
	var cell_w := terrain_w / float(cols)
	var cell_h := terrain_h / float(rows)
	var cell_indices: Array[int] = []
	for i in range(cols * rows):
		cell_indices.append(i)
	cell_indices.shuffle()
	for i in DIFFICULT_TERRAIN_GROUP_COUNT:
		var groups_left := DIFFICULT_TERRAIN_GROUP_COUNT - i
		var area_target := remaining / float(groups_left)
		if groups_left > 1:
			area_target = clampf(area_target * rng.randf_range(0.82, 1.18), base_area * 0.55, base_area * 1.45)
		var patch_aspect := rng.randf_range(1.2, 3.1)
		var w := sqrt(area_target * patch_aspect)
		var h := area_target / maxf(1.0, w)
		w = clampf(w, 180.0, LEVEL_WIDTH * 0.28)
		h = clampf(h, 120.0, LEVEL_HEIGHT * 0.32)
		area_target = w * h
		var half := Vector2(w * 0.5, h * 0.5)
		var poly_local := PackedVector2Array()
		var block_size := Vector2(w, h)
		if rng.randf() < TERRAIN_POLYGON_FRACTION:
			var sides := rng.randi_range(POLY_MIN_SIDES, POLY_MAX_SIDES)
			poly_local = _random_convex_polygon_local(rng, half, sides)
			if poly_local.size() >= POLY_MIN_SIDES:
				var c_poly := _polygon_centroid(poly_local)
				for j in poly_local.size():
					poly_local[j] -= c_poly
				half = _convex_polygon_half_extents(poly_local)
				block_size = half * 2.0
				area_target = block_size.x * block_size.y
		var placed := false
		var cell_pick := cell_indices[i % cell_indices.size()]
		var cell_col := cell_pick % cols
		var cell_row := cell_pick / cols
		var cell_x0 := float(cell_col) * cell_w
		var cell_x1 := cell_x0 + cell_w
		var cell_y0 := float(cell_row) * cell_h
		var cell_y1 := cell_y0 + cell_h
		for _attempt in 28:
			var min_x := maxf(half.x, cell_x0 + half.x)
			var max_x := minf(LEVEL_WIDTH - half.x, cell_x1 - half.x)
			var min_y := maxf(half.y, cell_y0 + half.y)
			var max_y := minf(LEVEL_HEIGHT - half.y, cell_y1 - half.y)
			if max_x < min_x or max_y < min_y:
				break
			var cx := rng.randf_range(min_x, max_x)
			var cy := rng.randf_range(min_y, max_y)
			var candidate_pos := Vector2(cx, cy)
			var overlaps := false
			for existing in _difficult_terrain_entries:
				if _rects_overlap(candidate_pos, block_size, existing["position"], existing["size"]):
					overlaps = true
					break
			if not overlaps:
				if poly_local.size() >= POLY_MIN_SIDES:
					_difficult_terrain_entries.append({
						"position": candidate_pos,
						"size": block_size,
						"points": poly_local,
					})
				else:
					_difficult_terrain_entries.append({
						"position": candidate_pos,
						"size": Vector2(w, h),
					})
				placed = true
				break
		if not placed:
			for _fallback in 64:
				var cx2 := rng.randf_range(half.x, LEVEL_WIDTH - half.x)
				var cy2 := rng.randf_range(half.y, LEVEL_HEIGHT - half.y)
				var candidate2 := Vector2(cx2, cy2)
				var overlaps2 := false
				for existing2 in _difficult_terrain_entries:
					if _rects_overlap(candidate2, block_size, existing2["position"], existing2["size"]):
						overlaps2 = true
						break
				if not overlaps2:
					if poly_local.size() >= POLY_MIN_SIDES:
						_difficult_terrain_entries.append({
							"position": candidate2,
							"size": block_size,
							"points": poly_local,
						})
					else:
						_difficult_terrain_entries.append({
							"position": candidate2,
							"size": Vector2(w, h),
						})
					placed = true
					break
		if not placed:
			# Skip this patch if we cannot place it without overlap.
			continue
		remaining = maxf(0.0, remaining - area_target)
	_draw_difficult_terrain_visuals()


func is_position_in_difficult_terrain(pos: Vector2) -> bool:
	for e in _difficult_terrain_entries:
		var c: Vector2 = e["position"]
		var poly: PackedVector2Array = e.get("points", PackedVector2Array()) as PackedVector2Array
		if poly.size() >= POLY_MIN_SIDES:
			if Geometry2D.is_point_in_polygon(pos - c, poly):
				return true
			continue
		var s: Vector2 = e["size"]
		var h := s * 0.5
		if absf(pos.x - c.x) <= h.x and absf(pos.y - c.y) <= h.y:
			return true
	return false


func _rebuild_obstacles_from_entries(entries: Array) -> void:
	var obstacles_node: Node2D = $Obstacles
	while obstacles_node.get_child_count() > 0:
		var c: Node = obstacles_node.get_child(0)
		obstacles_node.remove_child(c)
		c.free()
	var count := 0
	for e in entries:
		if typeof(e) != TYPE_DICTIONARY:
			continue
		var pos: Vector2 = (e as Dictionary).get("position", Vector2.ZERO)
		var size: Vector2 = _clamp_obstacle_height((e as Dictionary).get("size", Vector2.ZERO) as Vector2)
		var raw_pts: Variant = (e as Dictionary).get("points", [])
		var pts := _dict_list_to_vec2_array(raw_pts)
		var raw_ort: Variant = (e as Dictionary).get("ortho_rects", [])
		var ort_rects := _dict_list_to_rect_array(raw_ort)
		pos = _clamp_obstacle_center_within_bounds(pos, size)
		var obs := OBSTACLE_SCENE.instantiate()
		obs.position = pos
		obs.name = "Obs%d" % count
		count += 1
		obstacles_node.add_child(obs)
		if ort_rects.size() >= 2:
			var raw_ol: Variant = (e as Dictionary).get("ortho_outline", [])
			var ol := _dict_list_to_vec2_array(raw_ol)
			if ol.size() >= 4:
				var ortho_rot: float = float((e as Dictionary).get("ortho_rot", 0.0))
				obs.setup_ortho_union(ol, ort_rects, ortho_rot)
			else:
				obs.setup(size)
		elif pts.size() >= POLY_MIN_SIDES:
			obs.setup_polygon(pts)
		else:
			obs.setup(size)


func _rects_overlap(pos_a: Vector2, size_a: Vector2, pos_b: Vector2, size_b: Vector2) -> bool:
	var half_a := size_a / 2.0
	var half_b := size_b / 2.0
	if abs(pos_a.x - pos_b.x) >= half_a.x + half_b.x:
		return false
	if abs(pos_a.y - pos_b.y) >= half_a.y + half_b.y:
		return false
	return true


func _rects_too_close(pos_a: Vector2, size_a: Vector2, pos_b: Vector2, size_b: Vector2) -> bool:
	# Treat as too close if rects overlap or are within MIN_GAP (expanded half-extents)
	var half_a := size_a / 2.0 + Vector2(MIN_GAP_BETWEEN_OBSTACLES / 2.0, MIN_GAP_BETWEEN_OBSTACLES / 2.0)
	var half_b := size_b / 2.0 + Vector2(MIN_GAP_BETWEEN_OBSTACLES / 2.0, MIN_GAP_BETWEEN_OBSTACLES / 2.0)
	if abs(pos_a.x - pos_b.x) >= half_a.x + half_b.x:
		return false
	if abs(pos_a.y - pos_b.y) >= half_a.y + half_b.y:
		return false
	return true


func _clamp_obstacle_center_within_bounds(center: Vector2, size: Vector2) -> Vector2:
	var half := size * 0.5
	return Vector2(
		clampf(center.x, half.x, LEVEL_WIDTH - half.x),
		clampf(center.y, half.y, LEVEL_HEIGHT - half.y)
	)


func _spawn_obstacles() -> void:
	var obstacles_node: Node2D = $Obstacles
	var rng := RandomNumberGenerator.new()
	rng.randomize()

	var placed: Array = []  # [{ "position": Vector2, "size": Vector2 }, ...]
	var count := 0

	count = _spawn_special_obstacles(obstacles_node, rng, placed, count)

	for i in OBSTACLE_COUNT:
		var placed_this: bool = false
		for attempt in PLACEMENT_ATTEMPTS:
			var generated := _generate_obstacle_shape(rng)
			if generated.is_empty():
				continue
			var size: Vector2 = generated["size"]
			var half := size * 0.5
			# Center must stay inside level so AABB never crosses 0..LEVEL_WIDTH / 0..LEVEL_HEIGHT
			var cx_min := maxf(SPAWN_X_MIN, half.x)
			var cx_max := minf(SPAWN_X_MAX, LEVEL_WIDTH - half.x)
			var cy_min := maxf(SPAWN_Y_MIN, half.y)
			var cy_max := minf(SPAWN_Y_MAX, LEVEL_HEIGHT - half.y)
			if cx_min > cx_max or cy_min > cy_max:
				continue
			var pos := Vector2(
				rng.randf_range(cx_min, cx_max),
				rng.randf_range(cy_min, cy_max)
			)
			pos = _clamp_obstacle_center_within_bounds(pos, size)
			var too_close: bool = false
			for entry in placed:
				if _rects_too_close(pos, size, entry["position"], entry["size"]):
					too_close = true
					break
			if not too_close:
				placed.append({ "position": pos, "size": size })
				_spawn_obstacle_instance(obstacles_node, generated, pos, count)
				count += 1
				placed_this = true
				break
		# If all 5 attempts overlapped, skip this obstacle (no placed_this)
	_spawn_boundary_obstacles(obstacles_node, rng, placed, count)


func _spawn_special_obstacles(obstacles_node: Node2D, rng: RandomNumberGenerator, placed: Array, starting_count: int) -> int:
	var count := starting_count
	count = _spawn_special_obstacles_for_edge(
		obstacles_node,
		rng,
		placed,
		count,
		SPECIAL_OBSTACLE_SPAWN_X_TOP.duplicate(),
		true
	)
	count = _spawn_special_obstacles_for_edge(
		obstacles_node,
		rng,
		placed,
		count,
		SPECIAL_OBSTACLE_SPAWN_X_BOTTOM.duplicate(),
		false
	)
	return count


func _spawn_special_obstacles_for_edge(
	obstacles_node: Node2D,
	rng: RandomNumberGenerator,
	placed: Array,
	starting_count: int,
	spawn_x_points: Array,
	touch_top_boundary: bool
) -> int:
	var count := starting_count
	if spawn_x_points.is_empty():
		return count
	spawn_x_points.shuffle()
	var desired_count := rng.randi_range(SPECIAL_OBSTACLE_MIN_PER_EDGE, SPECIAL_OBSTACLE_MAX_PER_EDGE)
	desired_count = mini(desired_count, spawn_x_points.size())
	var spawned := 0
	for x0 in spawn_x_points:
		var size := Vector2(
			rng.randf_range(SPECIAL_OBSTACLE_WIDTH_MIN, SPECIAL_OBSTACLE_WIDTH_MAX),
			rng.randf_range(SPECIAL_OBSTACLE_HEIGHT_MIN, SPECIAL_OBSTACLE_HEIGHT_MAX)
		)
		var x := clampf(float(x0), size.x * 0.5, LEVEL_WIDTH - size.x * 0.5)
		var inward_offset := SPECIAL_OBSTACLE_INWARD_OFFSET if rng.randf() < SPECIAL_OBSTACLE_INWARD_SPAWN_CHANCE else 0.0
		var center_y := (size.y * 0.5 + inward_offset) if touch_top_boundary else (LEVEL_HEIGHT - size.y * 0.5 - inward_offset)
		var pos := _clamp_obstacle_center_within_bounds(Vector2(x, center_y), size)
		var too_close := false
		for entry in placed:
			if _rects_overlap(pos, size, entry["position"], entry["size"]):
				too_close = true
				break
		if too_close:
			continue
		var generated := {
			"size": size,
			"use_poly": false,
			"poly_ob": PackedVector2Array(),
			"use_ortho": false,
			"ortho_ol": PackedVector2Array(),
			"ortho_rects": [],
			"ortho_rot": 0.0,
		}
		placed.append({"position": pos, "size": size})
		_spawn_obstacle_instance(obstacles_node, generated, pos, count)
		count += 1
		spawned += 1
		if spawned >= desired_count:
			break
	return count


func _generate_obstacle_shape(rng: RandomNumberGenerator, perimeter_min: float = PERIMETER_MIN) -> Dictionary:
	# Use a wide uniform sample so the configured PERIMETER_MAX meaningfully affects size.
	var min_perimeter := minf(perimeter_min, PERIMETER_MAX)
	var P: float = rng.randf_range(min_perimeter, PERIMETER_MAX)
	# Width in [1, P/2 - 1] so height = P/2 - width >= 1
	var half_sum: float = P / 2.0
	var w_min: float = 1.0
	var w_max: float = half_sum - 1.0
	if w_max < w_min:
		return {}
	var w: float = rng.randf_range(w_min, w_max)
	var h: float = half_sum - w
	var size: Vector2
	if rng.randf() > 0.5:
		size = Vector2(w, h)
	else:
		size = Vector2(h, w)
	size = _clamp_obstacle_height(size)
	var half := size * 0.5
	var poly_ob := PackedVector2Array()
	var ortho_ol := PackedVector2Array()
	var ortho_rects: Array = []
	var ortho_rot := 0.0
	var use_ortho := false
	var use_poly := false
	var shape_roll: float = rng.randf()
	if shape_roll < OBSTACLE_POLYGON_FRACTION:
		var sides_o := rng.randi_range(POLY_MIN_SIDES, POLY_MAX_SIDES)
		poly_ob = _random_convex_polygon_local(rng, half, sides_o)
		if poly_ob.size() >= POLY_MIN_SIDES:
			var c_ob := _polygon_centroid(poly_ob)
			for j in poly_ob.size():
				poly_ob[j] -= c_ob
			size = _convex_polygon_half_extents(poly_ob) * 2.0
			size = _clamp_obstacle_height(size)
			half = size * 0.5
			use_poly = true
		else:
			poly_ob = PackedVector2Array()
	if not use_poly and shape_roll < OBSTACLE_POLYGON_FRACTION + BUILDING_LT_FRACTION and minf(size.x, size.y) >= MIN_LT_BUILDING_BOX:
		var ortho_pack: Dictionary
		if rng.randf() < 0.5:
			ortho_pack = _make_l_ortho(size.x, size.y, rng)
		else:
			ortho_pack = _make_t_ortho(size.x, size.y, rng)
		ortho_ol = ortho_pack.get("outline", PackedVector2Array()) as PackedVector2Array
		ortho_rects = ortho_pack.get("rects", []) as Array
		if ortho_rects.size() >= 2:
			ortho_rot = PI * 0.5 * float(rng.randi_range(0, 3))
			var ortho_sz: Vector2 = _ortho_aabb_size_for_spawn(ortho_ol, ortho_rot)
			if ortho_sz.y <= MAX_OBSTACLE_HEIGHT:
				size = ortho_sz
				use_ortho = true
			else:
				# Rotated L/T AABB can exceed height cap — drop ortho and keep last clamped box.
				use_ortho = false
				ortho_rects = []
				ortho_ol = PackedVector2Array()
				ortho_rot = 0.0
				size = _clamp_obstacle_height(size)
	size = _clamp_obstacle_height(size)
	return {
		"size": size,
		"use_poly": use_poly,
		"poly_ob": poly_ob,
		"use_ortho": use_ortho,
		"ortho_ol": ortho_ol,
		"ortho_rects": ortho_rects,
		"ortho_rot": ortho_rot,
	}


func _spawn_obstacle_instance(obstacles_node: Node2D, generated: Dictionary, pos: Vector2, count: int) -> void:
	var obs := OBSTACLE_SCENE.instantiate()
	obs.position = pos
	obs.name = "Obs%d" % count
	obstacles_node.add_child(obs)
	if bool(generated.get("use_poly", false)):
		obs.setup_polygon(generated.get("poly_ob", PackedVector2Array()) as PackedVector2Array)
	elif bool(generated.get("use_ortho", false)):
		obs.setup_ortho_union(
			generated.get("ortho_ol", PackedVector2Array()) as PackedVector2Array,
			generated.get("ortho_rects", []) as Array,
			float(generated.get("ortho_rot", 0.0))
		)
	else:
		obs.setup(generated.get("size", Vector2.ZERO))


func _spawn_boundary_obstacles(obstacles_node: Node2D, rng: RandomNumberGenerator, placed: Array, starting_count: int) -> void:
	var count := starting_count
	var edges := [
		{"top": true},
		{"top": false},
	]
	for edge in edges:
		var spawned_on_edge := 0
		for _i in BOUNDARY_OBSTACLES_PER_EDGE:
			var placed_this := false
			for _attempt in 18:
				var generated := _generate_obstacle_shape(rng, BOUNDARY_OBSTACLE_PERIMETER_MIN)
				if generated.is_empty():
					continue
				var size: Vector2 = generated["size"]
				var half := size * 0.5
				var cx_min := maxf(SPAWN_X_MIN, half.x)
				var cx_max := minf(SPAWN_X_MAX, LEVEL_WIDTH - half.x)
				if cx_min > cx_max:
					continue
				var cy := half.y if bool(edge["top"]) else LEVEL_HEIGHT - half.y
				var pos := Vector2(rng.randf_range(cx_min, cx_max), cy)
				pos = _clamp_obstacle_center_within_bounds(pos, size)
				var too_close := false
				for entry in placed:
					if _rects_too_close(pos, size, entry["position"], entry["size"]):
						too_close = true
						break
				if too_close:
					continue
				placed.append({"position": pos, "size": size})
				_spawn_obstacle_instance(obstacles_node, generated, pos, count)
				count += 1
				spawned_on_edge += 1
				placed_this = true
				break
			if not placed_this:
				continue
			if spawned_on_edge >= BOUNDARY_OBSTACLES_PER_EDGE:
				break


func _setup_navigation_region() -> void:
	var region: NavigationRegion2D = $NavigationRegion2D
	var nav_poly := NavigationPolygon.new()
	# Single outer boundary (walkable area). Obstacles are handled at runtime by
	# NavigationObstacle2D on each obstacle, so we don't add them as holes here
	# (overlapping/touching holes would make make_polygons_from_outlines() fail).
	nav_poly.add_outline(PackedVector2Array([
		Vector2(0, 0),
		Vector2(0, LEVEL_HEIGHT),
		Vector2(LEVEL_WIDTH, LEVEL_HEIGHT),
		Vector2(LEVEL_WIDTH, 0)
	]))
	nav_poly.make_polygons_from_outlines()
	region.navigation_polygon = nav_poly
	region.enabled = true
