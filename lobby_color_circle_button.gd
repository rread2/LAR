extends Button

const FONT_SCALE := 1.33
const DIAMETER := 40.0 * FONT_SCALE
const SELECT_RING_PAD := 4.0 * FONT_SCALE
const SELECT_RING_WIDTH := 4.0 * FONT_SCALE
const SELECT_YELLOW := Color(1.0, 0.9, 0.15, 1.0)
const HOVER_OUTLINE := Color(1.0, 1.0, 1.0, 0.55)
const LABEL_HEIGHT := 20.0 * FONT_SCALE

var color_index: int = -1
var color_name: String = ""
var fill_color: Color = Color.WHITE
var is_color_selected: bool = false
var is_color_taken: bool = false
var owner_display_name: String = ""

var _owner_label: Label = null


func setup(index: int, cname: String, fill: Color) -> void:
	color_index = index
	color_name = cname
	fill_color = fill
	flat = true
	focus_mode = Control.FOCUS_NONE
	tooltip_text = cname
	_ensure_owner_label()
	_apply_fixed_layout()
	queue_redraw()


func set_color_selected(selected: bool) -> void:
	is_color_selected = selected
	queue_redraw()


func set_color_taken(taken: bool, owner_name: String = "") -> void:
	is_color_taken = taken
	owner_display_name = owner_name.strip_edges()
	disabled = taken
	modulate = Color.WHITE
	_ensure_owner_label()
	if _owner_label != null:
		_owner_label.text = owner_display_name
	queue_redraw()


func _circle_block_size() -> float:
	var pad := SELECT_RING_PAD + SELECT_RING_WIDTH
	return DIAMETER + pad * 2.0


func _apply_fixed_layout() -> void:
	var block := _circle_block_size()
	custom_minimum_size = Vector2(block, block + LABEL_HEIGHT)
	size = custom_minimum_size
	if _owner_label != null:
		_owner_label.position = Vector2(0.0, block)


func _ensure_owner_label() -> void:
	if _owner_label != null and is_instance_valid(_owner_label):
		return
	_owner_label = Label.new()
	_owner_label.text = ""
	_owner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_owner_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_owner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_owner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_owner_label.custom_minimum_size = Vector2(_circle_block_size(), LABEL_HEIGHT)
	_owner_label.size = _owner_label.custom_minimum_size
	LobbyUiStyle.stamp_label(_owner_label)
	var font_size: int = _owner_label.get_theme_font_size("font_size")
	_owner_label.add_theme_font_size_override("font_size", maxi(8, int(roundi(float(font_size) * 0.85))))
	_owner_label.set_meta(LobbyUiStyle.META_FONT_APPLIED, true)
	add_child(_owner_label)
	_apply_fixed_layout()


func _circle_center() -> Vector2:
	var block := _circle_block_size()
	return Vector2(size.x * 0.5, block * 0.5)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER or what == NOTIFICATION_MOUSE_EXIT:
		queue_redraw()


func _draw() -> void:
	if color_index < 0:
		return
	var center := _circle_center()
	var radius := DIAMETER * 0.5
	draw_circle(center, radius, fill_color)
	var outline := (
		Color(0.92, 0.92, 0.92, 0.85)
		if fill_color.get_luminance() < 0.22
		else Color(0.08, 0.08, 0.08, 0.45)
	)
	draw_arc(center, radius, 0.0, TAU, 48, outline, 1.5, true)
	if is_color_selected and not is_color_taken:
		draw_arc(
			center,
			radius + SELECT_RING_PAD,
			0.0,
			TAU,
			56,
			SELECT_YELLOW,
			SELECT_RING_WIDTH,
			true
		)
	elif not disabled and is_hovered():
		draw_arc(center, radius + 2.0, 0.0, TAU, 48, HOVER_OUTLINE, 2.0, true)
