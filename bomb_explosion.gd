extends Node2D

const DURATION_SEC := 0.5
const CORE_COLOR := Color(1.0, 0.92, 0.35, 1.0)
const MID_COLOR := Color(1.0, 0.45, 0.08, 1.0)
const EDGE_COLOR := Color(0.95, 0.18, 0.02, 1.0)

var _radius: float = 220.0
var _elapsed_sec: float = 0.0


static func wave_radius(max_radius: float, elapsed_sec: float) -> float:
	var t := clampf(elapsed_sec / DURATION_SEC, 0.0, 1.0)
	return lerpf(max_radius * 0.08, max_radius, ease(t, 0.35))


func setup(radius: float) -> void:
	_radius = radius
	z_index = 800
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	_elapsed_sec += delta
	if _elapsed_sec >= DURATION_SEC:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := clampf(_elapsed_sec / DURATION_SEC, 0.0, 1.0)
	var fade := 1.0 - t
	var expand := wave_radius(_radius, _elapsed_sec)
	var core_r := expand * lerpf(0.55, 0.2, t)
	var mid_r := expand * lerpf(0.85, 0.45, t)
	draw_circle(Vector2.ZERO, core_r, Color(CORE_COLOR.r, CORE_COLOR.g, CORE_COLOR.b, fade * 0.95))
	draw_circle(Vector2.ZERO, mid_r, Color(MID_COLOR.r, MID_COLOR.g, MID_COLOR.b, fade * 0.7))
	draw_arc(Vector2.ZERO, expand, 0.0, TAU, 48, Color(EDGE_COLOR.r, EDGE_COLOR.g, EDGE_COLOR.b, fade * 0.85), 5.0, true)
	draw_arc(Vector2.ZERO, expand, 0.0, TAU, 48, Color(1.0, 0.55, 0.1, fade * 0.35), 10.0, false)
