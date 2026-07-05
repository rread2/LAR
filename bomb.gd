extends Node2D

const CORE_COLOR := Color(0.1, 0.1, 0.1)
const RING_COLOR := Color(0.9, 0.2, 0.08, 0.95)
const FUSE_COLOR := Color(1.0, 0.55, 0.1, 1.0)
const FUSE_SEC := 3.0

var bomb_id: int = 0
var owner_peer_id: int = 0
var _spawn_msec: int = 0
var _fuse_sec: float = FUSE_SEC


func setup(id: int, owner_id: int, fuse_sec: float = FUSE_SEC) -> void:
	bomb_id = id
	owner_peer_id = owner_id
	_fuse_sec = fuse_sec
	_spawn_msec = Time.get_ticks_msec()
	modulate = Color(1.0, 1.0, 1.0, 1.0)
	set_process(true)
	queue_redraw()


func _process(_delta: float) -> void:
	var elapsed_sec := (Time.get_ticks_msec() - _spawn_msec) / 1000.0
	if elapsed_sec >= _fuse_sec:
		return
	if elapsed_sec < 1.0:
		modulate.a = 1.0
	elif elapsed_sec < 2.0:
		var phase := int(elapsed_sec * 3.0) % 2
		modulate.a = 1.0 if phase == 0 else 0.55
	else:
		var phase := int(elapsed_sec * 10.0) % 2
		modulate.a = 1.0 if phase == 0 else 0.2


func _draw() -> void:
	draw_circle(Vector2.ZERO, 9.0, CORE_COLOR)
	draw_arc(Vector2.ZERO, 13.0, 0.0, TAU, 32, RING_COLOR, 2.5, true)
	draw_circle(Vector2(0.0, -16.0), 3.0, FUSE_COLOR)
