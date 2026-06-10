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
	name_label.text = display_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.custom_minimum_size = Vector2(bubble_w, LABEL_HEIGHT)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_label.position = Vector2(0.0, circle_top + DIAMETER + ring_pad)
	name_label.size = name_label.custom_minimum_size
	LobbyUiStyle.stamp_label(name_label)
	name_label.set_meta(LobbyUiStyle.META_FONT_APPLIED, true)
	add_child(name_label)
	queue_redraw()


func set_pick_selected(selected: bool) -> void:
	is_pick_selected = selected
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER or what == NOTIFICATION_MOUSE_EXIT:
		queue_redraw()


func _draw() -> void:
	if peer_id < 0:
		return
	var cx := size.x * 0.5
	var cy := SELECT_RING_PAD + SELECT_RING_WIDTH + DIAMETER * 0.5
	var radius := DIAMETER * 0.5
	var fill: Color = Lobby.get_lobby_player_color(peer_id)
	draw_circle(Vector2(cx, cy), radius, fill)
	var outline := Color(0.92, 0.92, 0.92, 0.85) if fill.get_luminance() < 0.22 else Color(0.08, 0.08, 0.08, 0.45)
	draw_arc(Vector2(cx, cy), radius, 0.0, TAU, 48, outline, 1.5, true)
	if is_pick_selected:
		draw_arc(
			Vector2(cx, cy),
			radius + SELECT_RING_PAD,
			0.0,
			TAU,
			56,
			SELECT_GOLD,
			SELECT_RING_WIDTH,
			true
		)
	if not disabled and is_hovered():
		draw_arc(Vector2(cx, cy), radius + 2.0, 0.0, TAU, 48, HOVER_OUTLINE, 2.0, true)
