class_name LobbyUiStyle
extends RefCounted

const FONT_SCALE := 1.33
const SCROLL_EDGE_PADDING := 80.0
const META_FONT_APPLIED := "lobby_ui_font_applied"
const META_JOIN_MENU_VIEWPORT_SIZED := "join_menu_viewport_sized"


static func scaled(value: float) -> float:
	return value * FONT_SCALE


static func scroll_edge_padding() -> float:
	return scaled(SCROLL_EDGE_PADDING)


static func scaled_font_size(existing: int = -1) -> int:
	if existing > 0:
		return int(roundi(float(existing) * FONT_SCALE))
	return int(roundi(float(ThemeDB.fallback_font_size) * FONT_SCALE))


static func apply_fonts(root: Control) -> void:
	if root == null:
		return
	apply_fonts_tree(root)


static func apply_fonts_tree(node: Node) -> void:
	if node == null:
		return
	_apply_fonts_node(node)
	for child in node.get_children():
		apply_fonts_tree(child)


static func _apply_fonts_node(node: Node) -> void:
	if node.get_meta(META_FONT_APPLIED, false):
		return
	if node is Label:
		stamp_label(node as Label)
	elif node is Button:
		stamp_button(node as Button)
	elif node is LineEdit:
		stamp_line_edit(node as LineEdit)
	elif node is TextEdit:
		stamp_text_edit(node as TextEdit)
	elif node is RichTextLabel:
		stamp_rich_text(node as RichTextLabel)
	elif node is ItemList:
		stamp_item_list(node as ItemList)
	elif node is CheckBox:
		stamp_check_box(node as CheckBox)
	elif node is BoxContainer:
		if node.has_theme_constant_override("separation"):
			var sep: int = node.get_theme_constant("separation")
			node.add_theme_constant_override("separation", int(roundi(float(sep) * FONT_SCALE)))
	stamp_control_minimum_size(node)
	node.set_meta(META_FONT_APPLIED, true)


static func stamp_label(label: Label) -> void:
	var base := ThemeDB.fallback_font_size
	if label.has_theme_font_size_override("font_size"):
		base = label.get_theme_font_size("font_size")
	else:
		var themed := label.get_theme_font_size("font_size")
		if themed > 0:
			base = themed
	label.add_theme_font_size_override("font_size", scaled_font_size(base))


static func stamp_button(button: Button) -> void:
	var base := ThemeDB.fallback_font_size
	if button.has_theme_font_size_override("font_size"):
		base = button.get_theme_font_size("font_size")
	else:
		var themed := button.get_theme_font_size("font_size")
		if themed > 0:
			base = themed
	button.add_theme_font_size_override("font_size", scaled_font_size(base))


static func stamp_line_edit(line_edit: LineEdit) -> void:
	var base := ThemeDB.fallback_font_size
	if line_edit.has_theme_font_size_override("font_size"):
		base = line_edit.get_theme_font_size("font_size")
	line_edit.add_theme_font_size_override("font_size", scaled_font_size(base))


static func stamp_text_edit(text_edit: TextEdit) -> void:
	var base := ThemeDB.fallback_font_size
	if text_edit.has_theme_font_size_override("font_size"):
		base = text_edit.get_theme_font_size("font_size")
	text_edit.add_theme_font_size_override("font_size", scaled_font_size(base))


static func stamp_rich_text(rich_text: RichTextLabel) -> void:
	var base := ThemeDB.fallback_font_size
	if rich_text.has_theme_font_size_override("normal_font_size"):
		base = rich_text.get_theme_font_size("normal_font_size")
	rich_text.add_theme_font_size_override("normal_font_size", scaled_font_size(base))


static func stamp_item_list(item_list: ItemList) -> void:
	item_list.add_theme_font_size_override("font_size", scaled_font_size())


static func stamp_check_box(check_box: CheckBox) -> void:
	var base := ThemeDB.fallback_font_size
	if check_box.has_theme_font_size_override("font_size"):
		base = check_box.get_theme_font_size("font_size")
	check_box.add_theme_font_size_override("font_size", scaled_font_size(base))


static func stamp_control_minimum_size(node: Node) -> void:
	if node is not Control:
		return
	var control := node as Control
	var min_sz := control.custom_minimum_size
	if min_sz == Vector2.ZERO:
		return
	var new_min := min_sz
	var changed := false
	if min_sz.y > 18.0:
		new_min = Vector2(new_min.x, scaled(min_sz.y))
		changed = true
	if min_sz.x >= 790.0:
		new_min = Vector2(scaled(min_sz.x), new_min.y)
		changed = true
	if changed:
		control.custom_minimum_size = new_min
