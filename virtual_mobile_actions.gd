extends Control

## Mobile mission: right half of the screen (STOP). Touches on action buttons are tracked per finger.

const BUTTON_DIAMETER := 88.0
const BUTTON_MIN_SIZE := Vector2(BUTTON_DIAMETER, BUTTON_DIAMETER)

var _column: VBoxContainer
var _spec_signature := ""
var _held: Dictionary = {}
var _just_pressed: Dictionary = {}
var _buttons: Array = []
var _button_meta: Array = []
var _button_normal_styles: Array = []
## touch_index -> { "action": String, "hold": bool }
var _active_touches: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_column = get_node("ButtonColumn") as VBoxContainer
	_column.mouse_filter = Control.MOUSE_FILTER_IGNORE


func configure(specs: Array) -> void:
	var sig := str(specs)
	if sig == _spec_signature:
		return
	_spec_signature = sig
	_held.clear()
	_just_pressed.clear()
	_active_touches.clear()
	_buttons.clear()
	_button_meta.clear()
	_button_normal_styles.clear()
	for child in _column.get_children():
		child.queue_free()
	for spec in specs:
		_add_button(spec)
	call_deferred("_sync_button_layout")


func _sync_button_layout() -> void:
	for btn in _buttons:
		if is_instance_valid(btn):
			btn.custom_minimum_size = BUTTON_MIN_SIZE
			btn.size = BUTTON_MIN_SIZE


func is_action_pressed(action: String) -> bool:
	return bool(_held.get(action, false))


func consume_just_pressed(action: String) -> bool:
	if not bool(_just_pressed.get(action, false)):
		return false
	_just_pressed.erase(action)
	return true


func release_all() -> void:
	_active_touches.clear()
	_held.clear()
	_just_pressed.clear()
	_sync_button_press_visuals()


func _add_button(spec: Dictionary) -> void:
	var action: String = str(spec.get("action", ""))
	var label: String = str(spec.get("label", action))
	var hold: bool = bool(spec.get("hold", false))
	var btn := Button.new()
	btn.text = label
	btn.custom_minimum_size = BUTTON_MIN_SIZE
	btn.size = BUTTON_MIN_SIZE
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.clip_text = true
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.add_theme_constant_override("outline_size", 0)
	var corner := int(BUTTON_DIAMETER * 0.5)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.1, 0.14, 0.75)
	sb.set_corner_radius_all(corner)
	sb.set_border_width_all(2)
	sb.border_color = Color(1, 1, 1, 0.4)
	sb.content_margin_left = 6.0
	sb.content_margin_right = 6.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("normal", sb)
	var sb_active := sb.duplicate()
	sb_active.bg_color = Color(0.2, 0.35, 0.5, 0.85)
	btn.add_theme_stylebox_override("pressed", sb_active)
	btn.add_theme_stylebox_override("hover", sb_active)
	btn.add_theme_color_override("font_color", Color(0.92, 0.94, 1.0))
	btn.add_theme_font_size_override("font_size", _button_font_size_for_label(label))
	_column.add_child(btn)
	_buttons.append(btn)
	_button_meta.append({"action": action, "hold": hold})
	_button_normal_styles.append(sb)


func _button_font_size_for_label(label: String) -> int:
	var text := label.strip_edges()
	if text.length() <= 8:
		return 15
	if text.length() <= 12:
		return 12
	return 10


func _pointer_global_position(event: InputEvent) -> Vector2:
	if event is InputEventMouse:
		return (event as InputEventMouse).global_position
	# In _gui_input, event.position is local to this Control — convert for hit tests.
	return get_global_transform() * event.position


func _action_at_global_pos(global_pos: Vector2) -> Dictionary:
	for i in _buttons.size():
		var btn: Control = _buttons[i]
		if not is_instance_valid(btn) or not btn.visible:
			continue
		var rect := btn.get_global_rect()
		# Slightly expand hit area for touch (fat-finger friendly).
		rect = rect.grow(8.0)
		if rect.has_point(global_pos):
			var meta: Dictionary = _button_meta[i]
			return {"action": str(meta.get("action", "")), "hold": bool(meta.get("hold", false))}
	return {}


func _rebuild_held_from_touches() -> void:
	_held.clear()
	for _idx in _active_touches:
		var hit: Dictionary = _active_touches[_idx]
		if bool(hit.get("hold", false)):
			var action: String = str(hit.get("action", ""))
			if not action.is_empty():
				_held[action] = true
	_sync_button_press_visuals()


func _sync_button_press_visuals() -> void:
	var pressed_actions: Dictionary = {}
	for _idx in _active_touches:
		var hit: Dictionary = _active_touches[_idx]
		var action: String = str(hit.get("action", ""))
		if not action.is_empty():
			pressed_actions[action] = true
	for i in _buttons.size():
		var btn: Button = _buttons[i] as Button
		if not is_instance_valid(btn):
			continue
		var action_name: String = str((_button_meta[i] as Dictionary).get("action", ""))
		var highlighted: bool = pressed_actions.has(action_name)
		var normal_sb: StyleBox = _button_normal_styles[i] as StyleBox
		var pressed_sb: StyleBox = btn.get_theme_stylebox("pressed")
		if highlighted and pressed_sb != null:
			btn.add_theme_stylebox_override("normal", pressed_sb)
		elif normal_sb != null:
			btn.add_theme_stylebox_override("normal", normal_sb)


func _gui_input(event: InputEvent) -> void:
	if not visible:
		return
	var global_pos := _pointer_global_position(event)
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.pressed:
			var hit := _action_at_global_pos(global_pos)
			var action: String = str(hit.get("action", ""))
			if action.is_empty():
				return
			MusicManager.unlock_from_user_gesture()
			_active_touches[e.index] = hit
			if bool(hit.get("hold", false)):
				_rebuild_held_from_touches()
			else:
				_just_pressed[action] = true
				_sync_button_press_visuals()
			accept_event()
		elif _active_touches.has(e.index):
			_active_touches.erase(e.index)
			_rebuild_held_from_touches()
			accept_event()
	elif event is InputEventMouseButton:
		var e := event as InputEventMouseButton
		if e.button_index != MOUSE_BUTTON_LEFT:
			return
		if e.pressed:
			var hit := _action_at_global_pos(global_pos)
			var action: String = str(hit.get("action", ""))
			if action.is_empty():
				return
			MusicManager.unlock_from_user_gesture()
			_active_touches[-1] = hit
			if bool(hit.get("hold", false)):
				_rebuild_held_from_touches()
			else:
				_just_pressed[action] = true
				_sync_button_press_visuals()
			accept_event()
		elif _active_touches.has(-1):
			_active_touches.erase(-1)
			_rebuild_held_from_touches()
			accept_event()
