extends Area2D
## Manhole portal on the top-down map (missions 1–3). Left ↔ sidescroll start; right ↔ sidescroll end.

enum PortalSide { LEFT, RIGHT }

@export var portal_side: PortalSide = PortalSide.LEFT

const PORTAL_RADIUS := 42.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = PhysicsLayers.PLAYER
	monitoring = true
	monitorable = false
	z_index = 22
	z_as_relative = false
	add_to_group("manhole_portal")
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = PORTAL_RADIUS
	shape.shape = circle
	add_child(shape)
	var ring := Polygon2D.new()
	var pts: PackedVector2Array = []
	const SEGMENTS := 24
	for i in range(SEGMENTS):
		var a := TAU * float(i) / float(SEGMENTS)
		pts.append(Vector2(cos(a), sin(a)) * PORTAL_RADIUS)
	ring.polygon = pts
	ring.color = Color(0.12, 0.12, 0.14, 0.95)
	add_child(ring)
	var inner := Polygon2D.new()
	var inner_pts: PackedVector2Array = []
	for i in range(SEGMENTS):
		var a := TAU * float(i) / float(SEGMENTS)
		inner_pts.append(Vector2(cos(a), sin(a)) * (PORTAL_RADIUS * 0.62))
	inner.polygon = inner_pts
	inner.color = Color(0.05, 0.05, 0.07, 1.0)
	add_child(inner)
	var bars := Line2D.new()
	bars.width = 3.0
	bars.default_color = Color(0.35, 0.35, 0.38, 1.0)
	bars.points = PackedVector2Array([
		Vector2(-PORTAL_RADIUS * 0.55, 0.0),
		Vector2(PORTAL_RADIUS * 0.55, 0.0),
		Vector2(0.0, -PORTAL_RADIUS * 0.55),
		Vector2(0.0, PORTAL_RADIUS * 0.55),
	])
	add_child(bars)
