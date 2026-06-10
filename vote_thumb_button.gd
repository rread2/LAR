extends Button

@export var is_approve_vote: bool = true

const FONT_SCALE := 1.33
const BUTTON_SIZE := 72.0 * FONT_SCALE
const APPROVE_COLOR := Color(0.22, 0.78, 0.34, 1.0)
const REJECT_COLOR := Color(0.92, 0.18, 0.18, 1.0)
const BUTTON_FILL := Color(0.12, 0.12, 0.14, 1.0)
const SELECTED_BORDER := Color(1.0, 0.9, 0.15, 1.0)
const BORDER_WIDTH := 4.0

var is_vote_selected: bool = false


func _ready() -> void:
	flat = true
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = Vector2(BUTTON_SIZE, BUTTON_SIZE)
	size = custom_minimum_size
	queue_redraw()


func set_vote_selected(selected: bool) -> void:
	is_vote_selected = selected
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER or what == NOTIFICATION_MOUSE_EXIT:
		queue_redraw()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, BUTTON_FILL)
	if is_vote_selected:
		draw_rect(rect.grow(-BORDER_WIDTH * 0.5), SELECTED_BORDER, false, BORDER_WIDTH)
	var cx := size.x * 0.5
	var cy := size.y * 0.5
	var icon_color: Color = APPROVE_COLOR if is_approve_vote else REJECT_COLOR
	if is_approve_vote:
		_draw_thumb_up(Vector2(cx, cy + 2.0), 1.0, icon_color)
	else:
		_draw_thumb_down(Vector2(cx, cy - 2.0), 1.0, icon_color)


func _draw_thumb_up(center: Vector2, scale: float, color: Color) -> void:
	var cx := center.x
	var cy := center.y
	var palm := PackedVector2Array([
		Vector2(cx - 11.0 * scale, cy + 10.0 * scale),
		Vector2(cx + 11.0 * scale, cy + 10.0 * scale),
		Vector2(cx + 11.0 * scale, cy - 2.0 * scale),
		Vector2(cx - 11.0 * scale, cy - 2.0 * scale),
	])
	draw_colored_polygon(palm, color)
	var thumb := PackedVector2Array([
		Vector2(cx + 5.0 * scale, cy - 2.0 * scale),
		Vector2(cx + 16.0 * scale, cy - 20.0 * scale),
		Vector2(cx + 9.0 * scale, cy - 24.0 * scale),
		Vector2(cx + 1.0 * scale, cy - 6.0 * scale),
	])
	draw_colored_polygon(thumb, color)


func _draw_thumb_down(center: Vector2, scale: float, color: Color) -> void:
	var cx := center.x
	var cy := center.y
	var palm := PackedVector2Array([
		Vector2(cx - 11.0 * scale, cy - 10.0 * scale),
		Vector2(cx + 11.0 * scale, cy - 10.0 * scale),
		Vector2(cx + 11.0 * scale, cy + 2.0 * scale),
		Vector2(cx - 11.0 * scale, cy + 2.0 * scale),
	])
	draw_colored_polygon(palm, color)
	var thumb := PackedVector2Array([
		Vector2(cx + 5.0 * scale, cy + 2.0 * scale),
		Vector2(cx + 16.0 * scale, cy + 20.0 * scale),
		Vector2(cx + 9.0 * scale, cy + 24.0 * scale),
		Vector2(cx + 1.0 * scale, cy + 6.0 * scale),
	])
	draw_colored_polygon(thumb, color)
