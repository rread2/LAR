extends Button

const FONT_SCALE := 1.33
const DIAMETER := 52.0 * FONT_SCALE
const SELECT_RING_PAD := 4.0 * FONT_SCALE
const SELECT_RING_WIDTH := 4.0 * FONT_SCALE
const SELECT_GOLD := Color(1.0, 0.84, 0.12, 1.0)
const LABEL_HEIGHT := 22.0 * FONT_SCALE
const HOVER_OUTLINE := Color(1.0, 1.0, 1.0, 0.55)

var peer_id: int = -1
var is_pick_selected: bool = false


func setup(pid: int, display_name: String, interactive: bool = true) -> void:
	peer_id = pid
	flat = true
	focus_mode = Control.FOCUS_NONE
	disabled = not interactive
	for child in get_children():
		child.queue_free()
	var ring_pad := SELECT_RING_PAD + SELECT_RING_WIDTH
	var circle_top := ring_pad
	var bubble_w := maxf(DIAMETER + 28.0, 72.0)
	var bubble_h := circle_top + DIAMETER + ring_pad + LABEL_HEIGHT + 2.0
	custom_minimum_size = Vector2(bubble_w, bubble_h)
	size = custom_minimum_size
	var name_label := Label.new()
	name_label.name = "NameLabel"
	name_label.text = display_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	LobbyUiStyle.stamp_label(name_label)
	name_label.set_meta(LobbyUiStyle.META_FONT_APPLIED, true)
	add_child(name_label)
	_apply_layout()
	queue_redraw()


func apply_viewport_size(width: float, height: float) -> void:
	custom_minimum_size = Vector2(width, height)
	size = custom_minimum_size
	set_meta(LobbyUiStyle.META_JOIN_MENU_VIEWPORT_SIZED, true)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_apply_layout()
	queue_redraw()


func _layout_metrics() -> Dictionary:
	var w := maxf(size.x, 1.0)
	var h := maxf(size.y, 1.0)
	var label_h := maxf(14.0, h * 0.22)
	var ring_pad := maxf(2.0, minf(w, h) * 0.05)
	var ring_w := maxf(2.0, minf(w, h) * 0.06)
	var circle_d := maxf(18.0, h - label_h - (ring_pad + ring_w) * 2.0 - 4.0)
	var circle_top := ring_pad + ring_w
	var cx := w * 0.5
	var cy := circle_top + circle_d * 0.5
	return {
		"label_h": label_h,
		"ring_pad": ring_pad,
		"ring_w": ring_w,
		"circle_d": circle_d,
		"circle_top": circle_top,
		"cx": cx,
		"cy": cy,
		"radius": circle_d * 0.5,
	}


func _apply_layout() -> void:
	var name_label := get_node_or_null("NameLabel") as Label
	if name_label == null:
		return
	var metrics := _layout_metrics()
	name_label.custom_minimum_size = Vector2(size.x, metrics.label_h)
	name_label.position = Vector2(0.0, metrics.circle_top + metrics.circle_d + metrics.ring_pad)
	name_label.size = name_label.custom_minimum_size
	var font_px := int(clampf(size.y * 0.14, 9.0, 18.0))
	name_label.add_theme_font_size_override("font_size", font_px)


func set_pick_selected(selected: bool) -> void:
	is_pick_selected = selected
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER or what == NOTIFICATION_MOUSE_EXIT:
		queue_redraw()


func _draw() -> void:
	if peer_id < 0:
		return
	var metrics := _layout_metrics()
	var cx: float = metrics.cx
	var cy: float = metrics.cy
	var radius: float = metrics.radius
	var ring_pad: float = metrics.ring_pad
	var ring_w: float = metrics.ring_w
	var fill: Color = Lobby.get_lobby_player_color(peer_id)
	draw_circle(Vector2(cx, cy), radius, fill)
	var outline := Color(0.92, 0.92, 0.92, 0.85) if fill.get_luminance() < 0.22 else Color(0.08, 0.08, 0.08, 0.45)
	draw_arc(Vector2(cx, cy), radius, 0.0, TAU, 48, outline, 1.5, true)
	if is_pick_selected:
		draw_arc(
			Vector2(cx, cy),
			radius + ring_pad,
			0.0,
			TAU,
			56,
			SELECT_GOLD,
			ring_w,
			true
		)
	if not disabled and is_hovered():
		draw_arc(Vector2(cx, cy), radius + 2.0, 0.0, TAU, 48, HOVER_OUTLINE, 2.0, true)
