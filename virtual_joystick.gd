extends Control

## Mobile mission: bottom-left touch pad (keeps right-side action buttons clear).

const DEADZONE := 0.1
const PAD_SIZE := 260.0
const LEFT_MARGIN := -16.0
const BOTTOM_MARGIN := 26.0

@export var joystick_radius: float = 80.0
@export var knob_radius: float = 30.0

var _knob_offset := Vector2.ZERO
var _dragging := false
var _pointer_id: int = -1


func get_vector() -> Vector2:
	if _knob_offset.length_squared() < 0.001:
		return Vector2.ZERO
	var v := _knob_offset / joystick_radius
	if v.length() < DEADZONE:
		return Vector2.ZERO
	return v.limit_length(1.0)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process_input(true)
	apply_screen_layout(true, false)
	queue_redraw()


## Bottom-left touch pad. `below_top_hud` is kept for API compatibility and ignored.
func apply_screen_layout(_upper_left: bool, _below_top_hud: bool = false) -> void:
	anchor_left = 0.0
	anchor_top = 1.0
	anchor_right = 0.0
	anchor_bottom = 1.0
	offset_left = LEFT_MARGIN
	offset_top = -PAD_SIZE - BOTTOM_MARGIN
	offset_right = LEFT_MARGIN + PAD_SIZE
	offset_bottom = -BOTTOM_MARGIN
	grow_horizontal = Control.GROW_DIRECTION_END
	grow_vertical = Control.GROW_DIRECTION_BEGIN


func _gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.pressed:
			if _dragging:
				return
			_begin_drag(e.position, e.index)
			accept_event()
		elif _dragging and e.index == _pointer_id:
			_release()
			accept_event()
	elif event is InputEventScreenDrag:
		var e := event as InputEventScreenDrag
		if _dragging and e.index == _pointer_id:
			_apply_local_position(e.position)
			accept_event()
	elif event is InputEventMouseButton:
		var e := event as InputEventMouseButton
		if e.button_index != MOUSE_BUTTON_LEFT:
			return
		if e.pressed:
			if _dragging:
				return
			_begin_drag(e.position, -1)
			accept_event()
		elif _dragging and _pointer_id == -1:
			_release()
			accept_event()
	elif event is InputEventMouseMotion and _dragging and _pointer_id == -1:
		_apply_local_position(event.position)
		accept_event()


func _input(event: InputEvent) -> void:
	if not _dragging:
		return
	if event is InputEventScreenDrag:
		var e := event as InputEventScreenDrag
		if e.index == _pointer_id:
			_apply_global_position(e.position)
	elif event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if not e.pressed and e.index == _pointer_id:
			_release()
	elif event is InputEventMouseButton:
		var e := event as InputEventMouseButton
		if e.button_index == MOUSE_BUTTON_LEFT and not e.pressed and _pointer_id == -1:
			_release()
	elif event is InputEventMouseMotion and _pointer_id == -1:
		_apply_global_position(event.global_position)


func _begin_drag(local_pos: Vector2, pointer_id: int) -> void:
	MusicManager.unlock_from_user_gesture()
	_dragging = true
	_pointer_id = pointer_id
	_apply_local_position(local_pos)


func _apply_local_position(local_pos: Vector2) -> void:
	_update_knob(local_pos - size * 0.5)


func _apply_global_position(global_pos: Vector2) -> void:
	_apply_local_position(get_global_transform().affine_inverse() * global_pos)


func _update_knob(offset: Vector2) -> void:
	var max_r := joystick_radius
	if offset.length() > max_r:
		offset = offset.normalized() * max_r
	_knob_offset = offset
	queue_redraw()


func _release() -> void:
	_dragging = false
	_pointer_id = -1
	_knob_offset = Vector2.ZERO
	queue_redraw()


func reset_touch_state() -> void:
	_release()


func reset_and_hide() -> void:
	reset_touch_state()
	visible = false
	set_process_input(false)


func show_for_play() -> void:
	visible = true
	set_process_input(true)
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, joystick_radius, Color(0.08, 0.1, 0.14, 0.55))
	draw_arc(center, joystick_radius, 0.0, TAU, 64, Color(1, 1, 1, 0.4), 2.5)
	draw_circle(center + _knob_offset, knob_radius, Color(0.85, 0.9, 1.0, 0.75))
	draw_arc(center + _knob_offset, knob_radius, 0.0, TAU, 32, Color(1, 1, 1, 0.5), 1.5)
