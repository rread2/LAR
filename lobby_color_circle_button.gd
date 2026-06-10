extends Button

const FONT_SCALE := 1.33
const DIAMETER := 40.0 * FONT_SCALE
const SELECT_RING_PAD := 4.0 * FONT_SCALE
const SELECT_RING_WIDTH := 4.0 * FONT_SCALE
const SELECT_YELLOW := Color(1.0, 0.9, 0.15, 1.0)
const HOVER_OUTLINE := Color(1.0, 1.0, 1.0, 0.55)
const TAKEN_OVERLAY := Color(0.12, 0.12, 0.14, 0.62)

var color_index: int = -1
var color_name: String = ""
var fill_color: Color = Color.WHITE
var is_color_selected: bool = false
var is_color_taken: bool = false


func setup(index: int, cname: String, fill: Color) -> void:
	color_index = index
	color_name = cname
	fill_color = fill
	flat = true
	focus_mode = Control.FOCUS_NONE
	tooltip_text = cname
	var pad := SELECT_RING_PAD + SELECT_RING_WIDTH
	custom_minimum_size = Vector2(DIAMETER + pad * 2.0, DIAMETER + pad * 2.0)
	size = custom_minimum_size
	queue_redraw()


func set_color_selected(selected: bool) -> void:
	is_color_selected = selected
	queue_redraw()


func set_color_taken(taken: bool) -> void:
	is_color_taken = taken
	disabled = taken
	modulate = Color(0.55, 0.55, 0.58, 1.0) if taken else Color.WHITE
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER or what == NOTIFICATION_MOUSE_EXIT:
		queue_redraw()


func _draw() -> void:
	if color_index < 0:
		return
	var pad := SELECT_RING_PAD + SELECT_RING_WIDTH
	var cx := size.x * 0.5
	var cy := size.y * 0.5
	var radius := DIAMETER * 0.5
	draw_circle(Vector2(cx, cy), radius, fill_color)
	var outline := (
		Color(0.92, 0.92, 0.92, 0.85)
		if fill_color.get_luminance() < 0.22
		else Color(0.08, 0.08, 0.08, 0.45)
	)
	draw_arc(Vector2(cx, cy), radius, 0.0, TAU, 48, outline, 1.5, true)
	if is_color_taken:
		draw_circle(Vector2(cx, cy), radius, TAKEN_OVERLAY)
	elif is_color_selected:
		draw_arc(
			Vector2(cx, cy),
			radius + SELECT_RING_PAD,
			0.0,
			TAU,
			56,
			SELECT_YELLOW,
			SELECT_RING_WIDTH,
			true
		)
	elif not disabled and is_hovered():
		draw_arc(Vector2(cx, cy), radius + 2.0, 0.0, TAU, 48, HOVER_OUTLINE, 2.0, true)
