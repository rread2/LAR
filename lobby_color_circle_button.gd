extends Button

const FONT_SCALE := 1.33
const DIAMETER := 40.0 * FONT_SCALE
const SELECT_RING_PAD := 4.0 * FONT_SCALE
const SELECT_RING_WIDTH := 4.0 * FONT_SCALE
const SELECT_YELLOW := Color(1.0, 0.9, 0.15, 1.0)
const HOVER_OUTLINE := Color(1.0, 1.0, 1.0, 0.55)
const LABEL_HEIGHT := 20.0 * FONT_SCALE
const SKILL_LABEL_HEIGHT := 16.0 * FONT_SCALE

var color_index: int = -1
var color_name: String = ""
var fill_color: Color = Color.WHITE
var is_color_selected: bool = false
var is_color_taken: bool = false
var owner_display_name: String = ""
var owner_skill_level: String = ""
var is_host_occupant: bool = false

var _owner_label: Label = null
var _skill_label: Label = null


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


func set_color_taken(
	taken: bool,
	owner_name: String = "",
	owner_skill: String = "",
	host_occupant: bool = false
) -> void:
	is_color_taken = taken
	is_host_occupant = host_occupant
	owner_display_name = owner_name.strip_edges()
	owner_skill_level = owner_skill.strip_edges()
	disabled = taken
	modulate = Color.WHITE
	_ensure_owner_labels()
	if _owner_label != null:
		_owner_label.text = owner_display_name
	if _skill_label != null:
		_skill_label.text = owner_skill_level
		_skill_label.visible = not owner_skill_level.is_empty()
	queue_redraw()


func _circle_block_size() -> float:
	var pad := SELECT_RING_PAD + SELECT_RING_WIDTH
	return DIAMETER + pad * 2.0


func _text_block_height() -> float:
	return LABEL_HEIGHT + SKILL_LABEL_HEIGHT


func _apply_fixed_layout() -> void:
	var block := _circle_block_size()
	var text_h := _text_block_height()
	custom_minimum_size = Vector2(block, block + text_h)
	size = custom_minimum_size
	var width := _circle_block_size()
	if _owner_label != null:
		_owner_label.position = Vector2(0.0, block)
		_owner_label.custom_minimum_size = Vector2(width, LABEL_HEIGHT)
		_owner_label.size = _owner_label.custom_minimum_size
	if _skill_label != null:
		_skill_label.position = Vector2(0.0, block + LABEL_HEIGHT)
		_skill_label.custom_minimum_size = Vector2(width, SKILL_LABEL_HEIGHT)
		_skill_label.size = _skill_label.custom_minimum_size


func _ensure_owner_labels() -> void:
	if _owner_label == null or not is_instance_valid(_owner_label):
		_owner_label = Label.new()
		_owner_label.text = ""
		_owner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_owner_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		_owner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_owner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		LobbyUiStyle.stamp_label(_owner_label)
		var font_size: int = _owner_label.get_theme_font_size("font_size")
		_owner_label.add_theme_font_size_override("font_size", maxi(8, int(roundi(float(font_size) * 0.85))))
		_owner_label.set_meta(LobbyUiStyle.META_FONT_APPLIED, true)
		add_child(_owner_label)
	if _skill_label == null or not is_instance_valid(_skill_label):
		_skill_label = Label.new()
		_skill_label.text = ""
		_skill_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_skill_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		_skill_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_skill_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		LobbyUiStyle.stamp_label(_skill_label)
		var skill_font_size: int = _skill_label.get_theme_font_size("font_size")
		_skill_label.add_theme_font_size_override(
			"font_size", maxi(7, int(roundi(float(skill_font_size) * 0.72)))
		)
		_skill_label.add_theme_color_override("font_color", Color(0.78, 0.82, 0.9))
		_skill_label.set_meta(LobbyUiStyle.META_FONT_APPLIED, true)
		add_child(_skill_label)
	_apply_fixed_layout()


func _ensure_owner_label() -> void:
	_ensure_owner_labels()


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
	if is_host_occupant and not owner_display_name.is_empty():
		_draw_host_star(center, radius * 0.42)


func _draw_host_star(center: Vector2, outer_radius: float) -> void:
	var points := PackedVector2Array()
	var inner_radius := outer_radius * 0.42
	for i in 5:
		var outer_angle := -PI * 0.5 + float(i) * TAU / 5.0
		var inner_angle := outer_angle + TAU / 10.0
		points.append(center + Vector2(cos(outer_angle), sin(outer_angle)) * outer_radius)
		points.append(center + Vector2(cos(inner_angle), sin(inner_angle)) * inner_radius)
	var star_fill := Color(1.0, 0.9, 0.15, 0.95)
	if fill_color.get_luminance() > 0.62:
		star_fill = Color(0.92, 0.68, 0.05, 0.98)
	draw_colored_polygon(points, star_fill)
	var star_outline := Color(0.12, 0.1, 0.06, 0.55) if fill_color.get_luminance() > 0.62 else Color(1, 1, 1, 0.35)
	for i in points.size():
		var a: Vector2 = points[i]
		var b: Vector2 = points[(i + 1) % points.size()]
		draw_line(a, b, star_outline, 1.2, true)
