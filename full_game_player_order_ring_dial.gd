extends Control

signal rotation_delta(delta_radians: float)

const DIAL_SIZE := 56.0

var _dragging: bool = false
var _drag_start_angle: float = 0.0
var _knob_angle: float = -PI * 0.5


func _ready() -> void:
	apply_display_scale(1.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	tooltip_text = "Drag to rotate the player ring (your view only)"


func apply_display_scale(mult: float) -> void:
	var dial_size: float = DIAL_SIZE * mult
	custom_minimum_size = Vector2(dial_size, dial_size)
	size = custom_minimum_size
	queue_redraw()


func set_knob_angle(angle_radians: float) -> void:
	_knob_angle = angle_radians
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_dragging = true
			_drag_start_angle = _angle_from_local(mb.position)
			accept_event()
		elif _dragging:
			_dragging = false
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		var current_angle := _angle_from_local(mm.position)
		var delta := wrapf(current_angle - _drag_start_angle, -PI, PI)
		if absf(delta) > 0.001:
			rotation_delta.emit(delta)
			_drag_start_angle = current_angle
		accept_event()


func _angle_from_local(local_pos: Vector2) -> float:
	var center := size * 0.5
	return atan2(local_pos.y - center.y, local_pos.x - center.x)


func _draw() -> void:
	var center := size * 0.5
	var radius := size.x * 0.5 - 4.0
	draw_circle(center, radius, Color(0.14, 0.14, 0.17, 0.94))
	draw_arc(center, radius, 0.0, TAU, 48, Color(0.72, 0.72, 0.78, 0.95), 2.0, true)
	for i in 8:
		var tick_angle: float = float(i) * TAU / 8.0
		var dir := Vector2(cos(tick_angle), sin(tick_angle))
		draw_line(
			center + dir * (radius - 7.0),
			center + dir * (radius - 2.0),
			Color(0.88, 0.88, 0.92, 0.85),
			2.0,
			true
		)
	var pointer := center + Vector2(cos(_knob_angle), sin(_knob_angle)) * (radius - 12.0)
	draw_line(center, pointer, Color(1.0, 0.86, 0.22, 0.95), 3.0, true)
	draw_circle(pointer, 4.0, Color(1.0, 0.86, 0.22, 0.95))
	if _dragging:
		draw_arc(center, radius + 2.0, 0.0, TAU, 48, Color(1.0, 0.86, 0.22, 0.45), 2.0, true)
