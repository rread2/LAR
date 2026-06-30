extends Button

const FONT_SCALE := 1.33
const BUTTON_HEIGHT := 56.0 * FONT_SCALE
const BUTTON_MIN_WIDTH := 72.0 * FONT_SCALE
const HORIZONTAL_PADDING := 24.0 * FONT_SCALE
const BUTTON_FILL := Color(0.12, 0.12, 0.14, 1.0)
const SELECTED_GOLD := Color(1.0, 0.84, 0.12, 1.0)
const SELECTED_YELLOW := Color(1.0, 0.9, 0.15, 1.0)
const BORDER_WIDTH := 4.0
const HOVER_OUTLINE := Color(1.0, 1.0, 1.0, 0.45)

var choice_index: int = -1
var is_choice_selected: bool = false
var selected_border_color: Color = SELECTED_GOLD


func setup(index: int, label_text: String, border_color: Color = SELECTED_GOLD) -> void:
	selected_border_color = border_color
	choice_index = index
	flat = true
	focus_mode = Control.FOCUS_NONE
	var font := ThemeDB.fallback_font
	var label_font_size := LobbyUiStyle.scaled_font_size()
	var text_width := font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, label_font_size).x
	var button_width := maxf(BUTTON_MIN_WIDTH, text_width + HORIZONTAL_PADDING)
	custom_minimum_size = Vector2(button_width, BUTTON_HEIGHT)
	size = custom_minimum_size
	for child in get_children():
		child.queue_free()
	var caption := Label.new()
	caption.text = label_text
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.set_anchors_preset(Control.PRESET_FULL_RECT)
	caption.offset_left = 8.0
	caption.offset_top = 4.0
	caption.offset_right = -8.0
	caption.offset_bottom = -4.0
	LobbyUiStyle.stamp_label(caption)
	caption.set_meta(LobbyUiStyle.META_FONT_APPLIED, true)
	add_child(caption)
	queue_redraw()


func set_choice_selected(selected: bool) -> void:
	is_choice_selected = selected
	queue_redraw()


func apply_viewport_size(width: float, height: float) -> void:
	custom_minimum_size = Vector2(width, height)
	size = custom_minimum_size
	set_meta(LobbyUiStyle.META_JOIN_MENU_VIEWPORT_SIZED, true)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var font_px := int(clampf(height * 0.36, 11.0, 22.0))
	for child in get_children():
		if child is Label:
			(child as Label).add_theme_font_size_override("font_size", font_px)
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER or what == NOTIFICATION_MOUSE_EXIT:
		queue_redraw()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, BUTTON_FILL)
	if is_choice_selected:
		draw_rect(rect.grow(-BORDER_WIDTH * 0.5), selected_border_color, false, BORDER_WIDTH)
	elif is_hovered():
		draw_rect(rect.grow(-1.5), HOVER_OUTLINE, false, 1.5)
