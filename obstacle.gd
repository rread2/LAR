extends StaticBody2D

## Static obstacle: top-down building roof (parapet, deck, optional rooftop units).
## Large buildings (perimeter > 1000) are hollow with south/north door gaps and a visible interior layer.

const LARGE_BUILDING_PERIMETER := 1000.0
## Doors and hallways sit above roof detail but below players, guards, and pedestrians (see z_index on those scenes).
const INTERIOR_VISUAL_Z := 6
## Separate collision layer used only to block guard vision rays through door openings.
const VISION_BLOCKER_LAYER := PhysicsLayers.VISION_BLOCKER
const LOCKED_DOOR_RATE_MIN := 0.20
const LOCKED_DOOR_RATE_MAX := 0.30

@onready var shape: CollisionShape2D = $Shape
@onready var fill: Polygon2D = $Fill
@onready var outline: Line2D = $Outline

var _network_size: Vector2 = Vector2.ZERO
## When non-empty, this obstacle is an axis-aligned L/T (or similar) union; collision uses multiple rectangles.
var _ortho_outline: PackedVector2Array = PackedVector2Array()
var _ortho_rects: Array = []
var _ortho_rotation: float = 0.0


func _ready() -> void:
	# Obstacles must remain on world layer so guards/pedestrians and sight rays hit them.
	collision_layer = PhysicsLayers.TOPDOWN_WORLD
	collision_mask = 0


func get_obstacle_size_for_network() -> Vector2:
	return _network_size


func get_obstacle_ortho_outline() -> PackedVector2Array:
	return _ortho_outline.duplicate()


func get_obstacle_ortho_rects() -> Array:
	return _ortho_rects.duplicate()


func get_obstacle_ortho_rotation() -> float:
	return _ortho_rotation


## Same basis as Node2D.rotation (matches Transform2D(rot, Vector2.ZERO) when scale is 1).
func _transform_rotation_2d(rot: float) -> Transform2D:
	return Transform2D(Vector2(cos(rot), sin(rot)), Vector2(-sin(rot), cos(rot)), Vector2.ZERO)


func _aabb_size_rotated_outline(outline_ccw: PackedVector2Array, rot: float) -> Vector2:
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	var xf := _transform_rotation_2d(rot)
	for p in outline_ccw:
		var q: Vector2 = xf * p
		mn.x = minf(mn.x, q.x)
		mn.y = minf(mn.y, q.y)
		mx.x = maxf(mx.x, q.x)
		mx.y = maxf(mx.y, q.y)
	return mx - mn


func _ortho_network_size_from_rects(rects: Array) -> Vector2:
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	for r0 in rects:
		if typeof(r0) != TYPE_RECT2:
			continue
		var r: Rect2 = r0
		mn.x = minf(mn.x, r.position.x)
		mn.y = minf(mn.y, r.position.y)
		var br: Vector2 = r.position + r.size
		mx.x = maxf(mx.x, br.x)
		mx.y = maxf(mx.y, br.y)
	return mx - mn


func _strip_generated_children() -> void:
	for ch in get_children():
		if ch == shape or ch == fill or ch == outline:
			continue
		remove_child(ch)
		ch.queue_free()


func _aabb_half_extents_for_points(local_points: PackedVector2Array) -> Vector2:
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	for p in local_points:
		mn.x = minf(mn.x, p.x)
		mn.y = minf(mn.y, p.y)
		mx.x = maxf(mx.x, p.x)
		mx.y = maxf(mx.y, p.y)
	return (mx - mn) * 0.5


## Convex polygon centered on the obstacle origin (centroid at 0,0). Uses ConvexPolygonShape2D.
func setup_polygon(local_points: PackedVector2Array) -> void:
	_ortho_outline = PackedVector2Array()
	_ortho_rects = []
	_ortho_rotation = 0.0
	rotation = 0.0
	_strip_generated_children()
	z_index = 10
	var pts := PackedVector2Array(local_points)
	if pts.size() < 3:
		return
	var centroid := Vector2.ZERO
	for p in pts:
		centroid += p
	centroid /= float(pts.size())
	for i in pts.size():
		pts[i] -= centroid
	var half := _aabb_half_extents_for_points(pts)
	if half.x < 0.5 or half.y < 0.5:
		return
	_network_size = half * 2.0
	shape.position = Vector2.ZERO
	var convex := ConvexPolygonShape2D.new()
	convex.points = pts
	shape.shape = convex
	var nav_obs := NavigationObstacle2D.new()
	nav_obs.radius = maxf(half.x, half.y) * 1.2
	add_child(nav_obs)

	var parapet := Color(0.28, 0.30, 0.34)
	var silhouette := Color(0.14, 0.15, 0.18)
	fill.polygon = pts
	fill.color = parapet
	fill.z_index = 0
	outline.closed = true
	outline.points = PackedVector2Array(pts)
	outline.default_color = silhouette
	outline.width = 4.0
	outline.z_index = 5


func get_obstacle_polygon_local_for_network() -> PackedVector2Array:
	if shape == null or shape.shape == null:
		return PackedVector2Array()
	if shape.shape is ConvexPolygonShape2D:
		return (shape.shape as ConvexPolygonShape2D).points
	return PackedVector2Array()


## L / T building footprint: `outline_ccw` is the outer boundary (concave OK); `rects` are local Rect2 unions (AABB centered on origin).
## `rot` is Node2D.rotation in radians (0, ±PI/2, PI): upright footprint is in local space; whole building is rotated together.
func setup_ortho_union(outline_ccw: PackedVector2Array, rects: Array, rot: float = 0.0) -> void:
	_ortho_outline = outline_ccw.duplicate()
	_ortho_rects = rects.duplicate()
	_ortho_rotation = rot
	rotation = 0.0
	_strip_generated_children()
	z_index = 10
	if rects.is_empty() or outline_ccw.size() < 4:
		_ortho_outline = PackedVector2Array()
		_ortho_rects = []
		_ortho_rotation = 0.0
		return
	_network_size = _aabb_size_rotated_outline(outline_ccw, rot)
	var half := _network_size * 0.5
	var nav_obs := NavigationObstacle2D.new()
	nav_obs.radius = maxf(half.x, half.y) * 1.2
	add_child(nav_obs)
	var parapet := Color(0.28, 0.30, 0.34)
	var deck := Color(0.58, 0.60, 0.64)
	var coping := Color(0.78, 0.79, 0.82)
	var silhouette := Color(0.14, 0.15, 0.18)
	fill.polygon = outline_ccw
	fill.color = parapet
	fill.z_index = 0
	outline.closed = true
	outline.points = outline_ccw.duplicate()
	outline.default_color = silhouette
	outline.width = 4.0
	outline.z_index = 5
	var idx := 0
	for r0 in rects:
		if typeof(r0) != TYPE_RECT2:
			continue
		var r: Rect2 = r0
		if r.size.x < 1.0 or r.size.y < 1.0:
			continue
		var center: Vector2 = r.position + r.size * 0.5
		var rect_shape := RectangleShape2D.new()
		rect_shape.size = r.size
		if idx == 0:
			shape.shape = rect_shape
			shape.position = center
		else:
			var col := CollisionShape2D.new()
			col.name = "ObstacleCol%d" % idx
			col.shape = rect_shape
			col.position = center
			add_child(col)
		idx += 1
	_add_ortho_roof_decks_per_arm(rects, _network_size)
	rotation = rot


func _add_ortho_roof_decks_per_arm(rects: Array, size_for_seed: Vector2) -> void:
	var deck := Color(0.58, 0.60, 0.64)
	var coping := Color(0.78, 0.79, 0.82)
	var arm_i := 0
	for r0 in rects:
		if typeof(r0) != TYPE_RECT2:
			continue
		var r: Rect2 = r0
		if r.size.x < 8.0 or r.size.y < 8.0:
			continue
		var inset := minf(10.0, minf(r.size.x, r.size.y) * 0.13)
		inset = clampf(inset, 0.0, minf(r.size.x, r.size.y) * 0.5 - 2.0)
		var ih := Vector2(r.size.x * 0.5 - inset, r.size.y * 0.5 - inset)
		if inset < 2.0 or ih.x < 3.0 or ih.y < 3.0:
			continue
		var center: Vector2 = r.position + r.size * 0.5
		var roof_deck := Polygon2D.new()
		roof_deck.name = "RoofDeckOrtho%d" % arm_i
		roof_deck.z_index = 1
		roof_deck.polygon = PackedVector2Array([
			Vector2(center.x - ih.x, center.y - ih.y),
			Vector2(center.x + ih.x, center.y - ih.y),
			Vector2(center.x + ih.x, center.y + ih.y),
			Vector2(center.x - ih.x, center.y + ih.y),
		])
		roof_deck.color = deck
		add_child(roof_deck)
		var coping_line := Line2D.new()
		coping_line.name = "CopingOrtho%d" % arm_i
		coping_line.z_index = 2
		coping_line.width = clampf(inset * 0.35, 1.5, 3.5)
		coping_line.default_color = coping
		coping_line.closed = true
		coping_line.points = roof_deck.polygon
		add_child(coping_line)
		var inner_w := ih.x * 2.0
		var inner_h := ih.y * 2.0
		if inner_w > 36.0 and inner_h > 36.0:
			var rng := RandomNumberGenerator.new()
			rng.seed = int(abs(hash(str(name) + str(global_position) + str(size_for_seed.x) + str(size_for_seed.y) + str(arm_i))))
			var n_units := rng.randi_range(0, 2)
			for ui in n_units:
				var bw := rng.randf_range(12.0, minf(32.0, inner_w * 0.38))
				var bh := rng.randf_range(12.0, minf(32.0, inner_h * 0.38))
				var margin := 5.0
				if inner_w < bw + margin * 2.0 or inner_h < bh + margin * 2.0:
					continue
				var cx := rng.randf_range(center.x - ih.x + margin + bw * 0.5, center.x + ih.x - margin - bw * 0.5)
				var cy := rng.randf_range(center.y - ih.y + margin + bh * 0.5, center.y + ih.y - margin - bh * 0.5)
				var uhalf := Vector2(bw * 0.5, bh * 0.5)
				var unit := Polygon2D.new()
				unit.name = "RoofUnitOrtho%d_%d" % [arm_i, ui]
				unit.z_index = 3
				unit.polygon = PackedVector2Array([
					Vector2(cx - uhalf.x, cy - uhalf.y),
					Vector2(cx + uhalf.x, cy - uhalf.y),
					Vector2(cx + uhalf.x, cy + uhalf.y),
					Vector2(cx - uhalf.x, cy + uhalf.y)
				])
				unit.color = Color(0.34, 0.35, 0.38)
				add_child(unit)
		arm_i += 1


func setup(size: Vector2) -> void:
	_ortho_outline = PackedVector2Array()
	_ortho_rects = []
	_ortho_rotation = 0.0
	rotation = 0.0
	_strip_generated_children()
	z_index = 10
	_network_size = size
	var half := size / 2.0
	shape.position = Vector2.ZERO
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	var nav_obs := NavigationObstacle2D.new()
	nav_obs.radius = maxf(half.x, half.y) * 1.2
	add_child(nav_obs)

	var outer_quad := PackedVector2Array([
		Vector2(-half.x, -half.y),
		Vector2(half.x, -half.y),
		Vector2(half.x, half.y),
		Vector2(-half.x, half.y)
	])
	# Parapet / wall seen from above (darker band)
	var parapet := Color(0.28, 0.30, 0.34)
	var deck := Color(0.58, 0.60, 0.64)
	var coping := Color(0.78, 0.79, 0.82)
	var silhouette := Color(0.14, 0.15, 0.18)

	fill.polygon = outer_quad
	fill.color = parapet
	fill.z_index = 0

	var inset := minf(10.0, minf(half.x, half.y) * 0.13)
	inset = clampf(inset, 0.0, minf(half.x, half.y) - 3.0)
	var ih := half - Vector2(inset, inset)

	if inset >= 2.0 and ih.x > 4.0 and ih.y > 4.0:
		var roof_deck := Polygon2D.new()
		roof_deck.name = "RoofDeck"
		roof_deck.z_index = 1
		roof_deck.polygon = PackedVector2Array([
			Vector2(-ih.x, -ih.y),
			Vector2(ih.x, -ih.y),
			Vector2(ih.x, ih.y),
			Vector2(-ih.x, ih.y)
		])
		roof_deck.color = deck
		add_child(roof_deck)

		var coping_line := Line2D.new()
		coping_line.name = "Coping"
		coping_line.z_index = 2
		coping_line.width = clampf(inset * 0.35, 1.5, 3.5)
		coping_line.default_color = coping
		coping_line.closed = true
		coping_line.points = PackedVector2Array([
			Vector2(-ih.x, -ih.y),
			Vector2(ih.x, -ih.y),
			Vector2(ih.x, ih.y),
			Vector2(-ih.x, ih.y)
		])
		add_child(coping_line)

		var inner_w := ih.x * 2.0
		var inner_h := ih.y * 2.0
		if inner_w > 36.0 and inner_h > 36.0:
			var rng := RandomNumberGenerator.new()
			rng.seed = int(abs(hash(str(name) + str(global_position) + str(size.x) + str(size.y))))
			var n_units := rng.randi_range(1, 3)
			for ui in n_units:
				var bw := rng.randf_range(12.0, minf(32.0, inner_w * 0.38))
				var bh := rng.randf_range(12.0, minf(32.0, inner_h * 0.38))
				var margin := 5.0
				if inner_w < bw + margin * 2.0 or inner_h < bh + margin * 2.0:
					continue
				var cx := rng.randf_range(-ih.x + margin + bw * 0.5, ih.x - margin - bw * 0.5)
				var cy := rng.randf_range(-ih.y + margin + bh * 0.5, ih.y - margin - bh * 0.5)
				var uhalf := Vector2(bw * 0.5, bh * 0.5)
				var unit := Polygon2D.new()
				unit.name = "RoofUnit%d" % ui
				unit.z_index = 3
				unit.polygon = PackedVector2Array([
					Vector2(cx - uhalf.x, cy - uhalf.y),
					Vector2(cx + uhalf.x, cy - uhalf.y),
					Vector2(cx + uhalf.x, cy + uhalf.y),
					Vector2(cx - uhalf.x, cy + uhalf.y)
				])
				unit.color = Color(0.34, 0.35, 0.38)
				add_child(unit)
	else:
		fill.color = deck

	outline.closed = true
	outline.points = outer_quad.duplicate()
	outline.default_color = silhouette
	outline.width = 4.0
	outline.z_index = 5


func _compute_hallway_layout(half: Vector2, size: Vector2) -> Dictionary:
	var t := clampf(0.055 * minf(size.x, size.y), 16.0, 44.0)
	var cavity_w := -half.x + t
	var cavity_e := half.x - t
	var cavity_n := -half.y + t
	var cavity_s := half.y - t
	var open_ns := clampf(0.16 * size.x, 64.0, 128.0)
	var open_ew := clampf(0.16 * size.y, 64.0, 128.0)
	open_ns = minf(open_ns, size.x - 4.0 * t)
	open_ew = minf(open_ew, size.y - 4.0 * t)
	# Slightly wider corridors help player/AI bodies round corners without snagging.
	var hw := clampf(minf(open_ns, open_ew) * 0.62, 34.0, 72.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(abs(hash(str(name) + str(global_position) + str(size.x) + str(size.y))))

	var pattern_pool: Array = [
		["north", "south"],
		["west", "east"],
		["north", "east"],
		["north", "west"],
		["south", "east"],
		["south", "west"],
		["north", "south", "east"],
		["north", "south", "west"],
		["north", "east", "west"],
		["south", "east", "west"],
		["north", "south", "east", "west"]
	]
	var picks: Array = pattern_pool[rng.randi_range(0, pattern_pool.size() - 1)]
	var openings := {"north": false, "south": false, "west": false, "east": false}
	for s in picks:
		openings[s] = true
	# Ensure at least one vertical and one horizontal connection so the hall network can turn/branch.
	if not openings["north"] and not openings["south"]:
		openings["north"] = true
	if not openings["west"] and not openings["east"]:
		openings["east"] = true
	var lock_rate := rng.randf_range(LOCKED_DOOR_RATE_MIN, LOCKED_DOOR_RATE_MAX)
	var locked := {"north": false, "south": false, "west": false, "east": false}
	var open_sides: Array = []
	for s in ["north", "south", "west", "east"]:
		if openings[s]:
			open_sides.append(s)
	for s in open_sides:
		if rng.randf() < lock_rate:
			locked[s] = true
	var passable := {"north": false, "south": false, "west": false, "east": false}
	for s in ["north", "south", "west", "east"]:
		passable[s] = bool(openings[s]) and not bool(locked[s])
	# Keep at least one passable side and at least one passable vertical/horizontal side.
	var passable_count := 0
	for s in ["north", "south", "west", "east"]:
		if passable[s]:
			passable_count += 1
	if passable_count == 0 and not open_sides.is_empty():
		var force_any: String = open_sides[rng.randi_range(0, open_sides.size() - 1)]
		locked[force_any] = false
		passable[force_any] = true
	if not passable["north"] and not passable["south"]:
		if openings["north"]:
			locked["north"] = false
			passable["north"] = true
		elif openings["south"]:
			locked["south"] = false
			passable["south"] = true
	if not passable["west"] and not passable["east"]:
		if openings["east"]:
			locked["east"] = false
			passable["east"] = true
		elif openings["west"]:
			locked["west"] = false
			passable["west"] = true

	var cx := rng.randf_range(cavity_w + hw, cavity_e - hw)
	var cy := rng.randf_range(cavity_n + hw, cavity_s - hw)
	var corridors: Array = []
	# Central hub where branches meet.
	corridors.append(Rect2(Vector2(cx - hw * 0.5, cy - hw * 0.5), Vector2(hw, hw)))
	if passable["north"]:
		corridors.append(Rect2(Vector2(cx - hw * 0.5, cavity_n), Vector2(hw, cy - cavity_n + hw * 0.5)))
	if passable["south"]:
		corridors.append(Rect2(Vector2(cx - hw * 0.5, cy - hw * 0.5), Vector2(hw, cavity_s - cy + hw * 0.5)))
	if passable["west"]:
		corridors.append(Rect2(Vector2(cavity_w, cy - hw * 0.5), Vector2(cx - cavity_w + hw * 0.5, hw)))
	if passable["east"]:
		corridors.append(Rect2(Vector2(cx - hw * 0.5, cy - hw * 0.5), Vector2(cavity_e - cx + hw * 0.5, hw)))

	return {
		"t": t,
		"hw": hw,
		"cavity_w": cavity_w,
		"cavity_e": cavity_e,
		"cavity_n": cavity_n,
		"cavity_s": cavity_s,
		"open_ns": open_ns,
		"open_ew": open_ew,
		"corridors": corridors,
		"openings": openings,
		"locked": locked,
		"passable": passable,
	}


func _add_interior_non_walkable_collision(layout: Dictionary) -> void:
	var cw: float = layout["cavity_w"]
	var ce: float = layout["cavity_e"]
	var cn: float = layout["cavity_n"]
	var cs: float = layout["cavity_s"]
	var corridors: Array = layout["corridors"]
	var x_bounds: Array[float] = [cw, ce]
	for r0 in corridors:
		if typeof(r0) != TYPE_RECT2:
			continue
		var r: Rect2 = r0
		x_bounds.append(clampf(r.position.x, cw, ce))
		x_bounds.append(clampf(r.position.x + r.size.x, cw, ce))
	x_bounds.sort()
	var unique_x: Array[float] = []
	for xv in x_bounds:
		if unique_x.is_empty() or absf(xv - unique_x[unique_x.size() - 1]) > 0.25:
			unique_x.append(xv)
	var idx := 0
	for i in range(unique_x.size() - 1):
		var x0: float = unique_x[i]
		var x1: float = unique_x[i + 1]
		if x1 - x0 < 0.5:
			continue
		var spans: Array = []
		for r0 in corridors:
			if typeof(r0) != TYPE_RECT2:
				continue
			var r: Rect2 = r0
			var rx0 := r.position.x
			var rx1 := r.position.x + r.size.x
			if rx0 >= x1 or rx1 <= x0:
				continue
			var y0 := clampf(r.position.y, cn, cs)
			var y1 := clampf(r.position.y + r.size.y, cn, cs)
			if y1 - y0 >= 0.5:
				spans.append(Vector2(y0, y1))
		spans.sort_custom(func(a: Vector2, b: Vector2): return a.x < b.x)
		var merged: Array = []
		for s0 in spans:
			var s: Vector2 = s0
			if merged.is_empty():
				merged.append(s)
			else:
				var last: Vector2 = merged[merged.size() - 1]
				if s.x <= last.y + 0.25:
					last.y = maxf(last.y, s.y)
					merged[merged.size() - 1] = last
				else:
					merged.append(s)
		var y_cursor := cn
		for m0 in merged:
			var m: Vector2 = m0
			if m.x > y_cursor + 0.5:
				_add_interior_block_rect(idx, Rect2(Vector2(x0, y_cursor), Vector2(x1 - x0, m.x - y_cursor)))
				idx += 1
			y_cursor = maxf(y_cursor, m.y)
		if cs > y_cursor + 0.5:
			_add_interior_block_rect(idx, Rect2(Vector2(x0, y_cursor), Vector2(x1 - x0, cs - y_cursor)))
			idx += 1


func _add_interior_block_rect(name_idx: int, r: Rect2) -> void:
	if r.size.x < 0.5 or r.size.y < 0.5:
		return
	var center := r.position + r.size * 0.5
	_add_wall_collision("InteriorBlock%d" % name_idx, center, r.size)


func _add_hollow_ring_collision(half: Vector2, size: Vector2, layout: Dictionary) -> void:
	var t: float = layout["t"]
	var passable: Dictionary = layout["passable"]
	var open_ns: float = layout["open_ns"]
	var open_ew: float = layout["open_ew"]
	_add_horizontal_ring_side("North", -half.y + t * 0.5, size.x, t, bool(passable["north"]), open_ns)
	_add_horizontal_ring_side("South", half.y - t * 0.5, size.x, t, bool(passable["south"]), open_ns)
	_add_vertical_ring_side("West", -half.x + t * 0.5, size.y, t, bool(passable["west"]), open_ew)
	_add_vertical_ring_side("East", half.x - t * 0.5, size.y, t, bool(passable["east"]), open_ew)


func _add_horizontal_ring_side(side_prefix: String, y_pos: float, full_w: float, wall_t: float, has_open: bool, open_w: float) -> void:
	if not has_open:
		_add_wall_collision("RingWall%s" % side_prefix, Vector2(0.0, y_pos), Vector2(full_w, wall_t))
		return
	var seg_w := maxf(0.0, (full_w - open_w) * 0.5)
	if seg_w > 0.5:
		_add_wall_collision("RingWall%sL" % side_prefix, Vector2(-full_w * 0.5 + seg_w * 0.5, y_pos), Vector2(seg_w, wall_t))
		_add_wall_collision("RingWall%sR" % side_prefix, Vector2(full_w * 0.5 - seg_w * 0.5, y_pos), Vector2(seg_w, wall_t))


func _add_vertical_ring_side(side_prefix: String, x_pos: float, full_h: float, wall_t: float, has_open: bool, open_h: float) -> void:
	if not has_open:
		_add_wall_collision("RingWall%s" % side_prefix, Vector2(x_pos, 0.0), Vector2(wall_t, full_h))
		return
	var seg_h := maxf(0.0, (full_h - open_h) * 0.5)
	if seg_h > 0.5:
		_add_wall_collision("RingWall%sT" % side_prefix, Vector2(x_pos, -full_h * 0.5 + seg_h * 0.5), Vector2(wall_t, seg_h))
		_add_wall_collision("RingWall%sB" % side_prefix, Vector2(x_pos, full_h * 0.5 - seg_h * 0.5), Vector2(wall_t, seg_h))


func _add_door_vision_blockers(half: Vector2, size: Vector2, layout: Dictionary) -> void:
	var t: float = layout["t"]
	var passable: Dictionary = layout["passable"]
	var open_ns: float = layout["open_ns"]
	var open_ew: float = layout["open_ew"]
	var blockers := StaticBody2D.new()
	blockers.name = "DoorVisionBlockers"
	blockers.collision_layer = VISION_BLOCKER_LAYER
	blockers.collision_mask = 0
	add_child(blockers)
	if passable["north"]:
		_add_vision_blocker_shape(blockers, "NorthDoorVisionBlocker", Vector2(0.0, -half.y + t * 0.5), Vector2(open_ns, t))
	if passable["south"]:
		_add_vision_blocker_shape(blockers, "SouthDoorVisionBlocker", Vector2(0.0, half.y - t * 0.5), Vector2(open_ns, t))
	if passable["west"]:
		_add_vision_blocker_shape(blockers, "WestDoorVisionBlocker", Vector2(-half.x + t * 0.5, 0.0), Vector2(t, open_ew))
	if passable["east"]:
		_add_vision_blocker_shape(blockers, "EastDoorVisionBlocker", Vector2(half.x - t * 0.5, 0.0), Vector2(t, open_ew))


func _add_vision_blocker_shape(parent: Node, shape_name: String, center_local: Vector2, rect_size: Vector2) -> void:
	var col := CollisionShape2D.new()
	col.name = shape_name
	var r := RectangleShape2D.new()
	r.size = rect_size
	col.shape = r
	col.position = center_local
	parent.add_child(col)


func _add_wall_collision(wall_name: String, center_local: Vector2, rect_size: Vector2) -> void:
	var col := CollisionShape2D.new()
	col.name = wall_name
	var r := RectangleShape2D.new()
	r.size = rect_size
	col.shape = r
	col.position = center_local
	add_child(col)


func _build_interior_visuals(half: Vector2, size: Vector2, layout: Dictionary) -> void:
	var layer := Node2D.new()
	layer.name = "InteriorVisuals"
	layer.z_index = INTERIOR_VISUAL_Z
	layer.z_as_relative = true
	add_child(layer)

	var t: float = layout["t"]
	var open_ns: float = layout["open_ns"]
	var open_ew: float = layout["open_ew"]
	var corridors: Array = layout["corridors"]
	var openings: Dictionary = layout["openings"]

	var floor_col := Color(0.72, 0.68, 0.58, 1.0)
	var trim_col := Color(0.88, 0.82, 0.70, 1.0)
	var wall_line_col := Color(0.42, 0.38, 0.32, 0.95)

	if openings["north"]:
		_add_door_frame(layer, "north", half, t, open_ns, trim_col)
	if openings["south"]:
		_add_door_frame(layer, "south", half, t, open_ns, trim_col)
	if openings["west"]:
		_add_door_frame(layer, "west", half, t, open_ew, trim_col)
	if openings["east"]:
		_add_door_frame(layer, "east", half, t, open_ew, trim_col)

	var line_w := clampf(t * 0.22, 2.0, 4.5)
	for r0 in corridors:
		if typeof(r0) != TYPE_RECT2:
			continue
		var r: Rect2 = r0
		_add_floor_rect(layer, r, floor_col)
		_add_rect_outline_line(layer, r, wall_line_col, line_w)


func _add_door_frame(parent: Node2D, side: String, half: Vector2, wall_t: float, opening_w: float, trim: Color) -> void:
	var jamb := 5.0
	var depth := wall_t + 10.0
	var half_o := opening_w * 0.5
	var poly := Polygon2D.new()
	poly.z_index = 2
	if side == "south":
		var edge_center := Vector2(0.0, half.y)
		poly.polygon = PackedVector2Array([
			Vector2(edge_center.x - half_o - jamb, edge_center.y),
			Vector2(edge_center.x + half_o + jamb, edge_center.y),
			Vector2(edge_center.x + half_o + jamb, edge_center.y - depth),
			Vector2(edge_center.x - half_o - jamb, edge_center.y - depth)
		])
	elif side == "north":
		var edge_center := Vector2(0.0, -half.y)
		poly.polygon = PackedVector2Array([
			Vector2(edge_center.x - half_o - jamb, edge_center.y),
			Vector2(edge_center.x + half_o + jamb, edge_center.y),
			Vector2(edge_center.x + half_o + jamb, edge_center.y + depth),
			Vector2(edge_center.x - half_o - jamb, edge_center.y + depth)
		])
	elif side == "west":
		var edge_center := Vector2(-half.x, 0.0)
		poly.polygon = PackedVector2Array([
			Vector2(edge_center.x, edge_center.y - half_o - jamb),
			Vector2(edge_center.x + depth, edge_center.y - half_o - jamb),
			Vector2(edge_center.x + depth, edge_center.y + half_o + jamb),
			Vector2(edge_center.x, edge_center.y + half_o + jamb)
		])
	else:  # east
		var edge_center := Vector2(half.x, 0.0)
		poly.polygon = PackedVector2Array([
			Vector2(edge_center.x, edge_center.y - half_o - jamb),
			Vector2(edge_center.x - depth, edge_center.y - half_o - jamb),
			Vector2(edge_center.x - depth, edge_center.y + half_o + jamb),
			Vector2(edge_center.x, edge_center.y + half_o + jamb)
		])
	poly.color = trim
	parent.add_child(poly)


func _add_floor_rect(parent: Node2D, r: Rect2, col: Color) -> void:
	if r.size.x < 2.0 or r.size.y < 2.0:
		return
	var poly := Polygon2D.new()
	poly.z_index = 0
	poly.color = col
	poly.polygon = PackedVector2Array([
		r.position,
		r.position + Vector2(r.size.x, 0.0),
		r.position + r.size,
		r.position + Vector2(0.0, r.size.y)
	])
	parent.add_child(poly)


func _add_rect_outline_line(parent: Node2D, r: Rect2, line_col: Color, line_width: float) -> void:
	if r.size.x < 2.0 or r.size.y < 2.0:
		return
	var line := Line2D.new()
	line.z_index = 1
	line.width = line_width
	line.default_color = line_col
	line.closed = true
	var p := r.position
	var s := r.size
	line.points = PackedVector2Array([
		p,
		p + Vector2(s.x, 0.0),
		p + s,
		p + Vector2(0.0, s.y)
	])
	parent.add_child(line)
