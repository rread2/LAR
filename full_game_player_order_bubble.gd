extends Button

signal duty_pressed(peer_id: int)
signal order_drag_started(peer_id: int, slot_index: int)
signal order_drag_moved(peer_id: int, global_position: Vector2)
signal order_drag_ended(peer_id: int, slot_index: int)

const DIAMETER := 64.0
const CAPTAIN_RING_PAD := 5.0
const CAPTAIN_RING_WIDTH := 4.0
const CAPTAIN_GOLD := Color(1.0, 0.84, 0.12, 1.0)
const ACTIVE_STAR_COLOR := Color(1.0, 0.95, 0.35, 1.0)
const ACTIVE_STAR_OUTLINE := Color(0.08, 0.08, 0.08, 0.75)
const FONT_SCALE := 1.33
const LABEL_HEIGHT := 24.0 * FONT_SCALE
const ENVELOPE_LABEL_HEIGHT := 16.0 * FONT_SCALE
const DRAG_THRESHOLD := 8.0

var peer_id: int = -1
var show_active_star: bool = false
var is_active_duty: bool = true
var order_draggable: bool = false
var ring_slot_index: int = -1

var _size_mult: float = 1.0
var _circle_top: float = 0.0
var _drag_start_mouse: Vector2 = Vector2.ZERO
var _is_order_dragging: bool = false


func setup(
	pid: int,
	display_name: String,
	active_duty: bool,
	show_star: bool,
	editable: bool,
	draggable: bool = false,
	slot_index: int = -1,
	status_line: String = "",
	label_font_scale_mult: float = 1.0,
	bubble_size_mult: float = 1.0,
	envelope_count: int = -1
) -> void:
	_size_mult = bubble_size_mult
	peer_id = pid
	is_active_duty = active_duty
	show_active_star = show_star
	order_draggable = draggable
	ring_slot_index = slot_index
	flat = true
	focus_mode = Control.FOCUS_NONE
	disabled = not editable and not draggable
	for child in get_children():
		child.queue_free()
	var name_label := Label.new()
	var label_text: String = display_name
	var status: String = str(status_line).strip_edges()
	if not status.is_empty():
		label_text = "%s %s" % [display_name, status]
	name_label.text = label_text
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var diameter: float = _diameter()
	var ring_pad: float = CAPTAIN_RING_PAD * _size_mult
	var ring_width: float = CAPTAIN_RING_WIDTH * _size_mult
	var label_height: float = LABEL_HEIGHT * label_font_scale_mult
	var envelope_line_h: float = 0.0
	if envelope_count >= 0:
		envelope_line_h = ENVELOPE_LABEL_HEIGHT * label_font_scale_mult
	var label_w: float = diameter + 18.0 * _size_mult
	name_label.custom_minimum_size = Vector2(label_w, label_height)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_circle_top = ring_width + ring_pad
	var bubble_w: float = maxf(label_w, name_label.custom_minimum_size.x)
	var bubble_h: float = _circle_top + diameter + ring_pad + ring_width + label_height + envelope_line_h + 2.0
	custom_minimum_size = Vector2(bubble_w, bubble_h)
	size = custom_minimum_size
	name_label.position = Vector2(
		(bubble_w - name_label.custom_minimum_size.x) * 0.5,
		_circle_top + diameter + ring_pad + ring_width
	)
	name_label.size = name_label.custom_minimum_size
	LobbyUiStyle.stamp_label(name_label)
	if label_font_scale_mult != 1.0:
		var font_size: int = name_label.get_theme_font_size("font_size")
		name_label.add_theme_font_size_override(
			"font_size",
			maxi(8, int(roundi(float(font_size) * label_font_scale_mult)))
		)
	name_label.set_meta(LobbyUiStyle.META_FONT_APPLIED, true)
	add_child(name_label)
	if envelope_count >= 0:
		var envelope_label := Label.new()
		envelope_label.text = "Artifacts: %d" % envelope_count
		envelope_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		envelope_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		envelope_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		envelope_label.custom_minimum_size = Vector2(label_w, envelope_line_h)
		envelope_label.size = envelope_label.custom_minimum_size
		envelope_label.position = Vector2(
			(bubble_w - envelope_label.custom_minimum_size.x) * 0.5,
			name_label.position.y + label_height
		)
		envelope_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		LobbyUiStyle.stamp_label(envelope_label)
		var env_font_size: int = envelope_label.get_theme_font_size("font_size")
		envelope_label.add_theme_font_size_override(
			"font_size",
			maxi(7, int(roundi(float(env_font_size) * label_font_scale_mult * 0.85)))
		)
		envelope_label.add_theme_color_override("font_color", Color(0.78, 0.82, 0.9))
		envelope_label.set_meta(LobbyUiStyle.META_FONT_APPLIED, true)
		add_child(envelope_label)
	if order_draggable:
		if pressed.is_connected(_on_pressed):
			pressed.disconnect(_on_pressed)
	elif not pressed.is_connected(_on_pressed):
		pressed.connect(_on_pressed)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if not order_draggable:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_drag_start_mouse = mb.position
			_is_order_dragging = false
			accept_event()
		else:
			if _is_order_dragging:
				order_drag_ended.emit(peer_id, ring_slot_index)
			elif not disabled:
				duty_pressed.emit(peer_id)
			_is_order_dragging = false
			accept_event()
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var mm := event as InputEventMouseMotion
		if _drag_start_mouse.distance_to(mm.position) >= DRAG_THRESHOLD:
			if not _is_order_dragging:
				_is_order_dragging = true
				order_drag_started.emit(peer_id, ring_slot_index)
			order_drag_moved.emit(peer_id, get_global_mouse_position())
			accept_event()


func _on_pressed() -> void:
	if peer_id >= 0:
		duty_pressed.emit(peer_id)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER or what == NOTIFICATION_MOUSE_EXIT:
		queue_redraw()


func _diameter() -> float:
	return DIAMETER * _size_mult


func _draw() -> void:
	if peer_id < 0:
		return
	var diameter: float = _diameter()
	var ring_pad: float = CAPTAIN_RING_PAD * _size_mult
	var ring_width: float = CAPTAIN_RING_WIDTH * _size_mult
	var cx := size.x * 0.5
	var cy := _circle_top + diameter * 0.5
	var radius := diameter * 0.5
	var fill: Color = Lobby.get_lobby_player_color(peer_id)
	draw_circle(Vector2(cx, cy), radius, fill)
	var outline := Color(0.92, 0.92, 0.92, 0.85) if fill.get_luminance() < 0.22 else Color(0.08, 0.08, 0.08, 0.45)
	draw_arc(Vector2(cx, cy), radius, 0.0, TAU, 48, outline, 1.5, true)
	if Lobby.is_captain_peer(peer_id):
		draw_arc(
			Vector2(cx, cy),
			radius + ring_pad,
			0.0,
			TAU,
			56,
			CAPTAIN_GOLD,
			ring_width,
			true
		)
	if show_active_star and is_active_duty:
		_draw_active_star(Vector2(cx, cy), radius * 0.52)
	if not disabled and is_hovered() and not _is_order_dragging:
		draw_arc(Vector2(cx, cy), radius + 2.0, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, 0.55), 2.0, true)


func _draw_active_star(center: Vector2, outer_radius: float) -> void:
	var points := PackedVector2Array()
	for i in 5:
		var angle: float = -PI * 0.5 + float(i) * TAU / 5.0
		points.append(center + Vector2(cos(angle), sin(angle)) * outer_radius)
		angle += TAU / 10.0
		points.append(center + Vector2(cos(angle), sin(angle)) * outer_radius * 0.42)
	draw_colored_polygon(points, ACTIVE_STAR_COLOR)
	for i in points.size():
		var a: Vector2 = points[i]
		var b: Vector2 = points[(i + 1) % points.size()]
		draw_line(a, b, ACTIVE_STAR_OUTLINE, 1.25, true)
