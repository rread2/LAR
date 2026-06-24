extends ScrollContainer

## Centers lobby scroll content: full-width centered labels, shrink-centered controls.

const DEFAULT_BUTTON_WIDTH := 480.0
const MARGIN_WRAPPER := "LobbyScrollMargin"
const LEGACY_TOP_SPACER := "LobbyEdgeTopSpacer"
const LEGACY_BOTTOM_SPACER := "LobbyEdgeBottomSpacer"
const CONTAINER_LAYOUT_MODE := 2


func _ready() -> void:
	call_deferred("_apply_layout_pass")


func _apply_layout_pass() -> void:
	_ensure_scroll_margins()
	var vbox := _get_content_vbox()
	if vbox != null and not vbox.has_meta("lobby_scroll_watched"):
		vbox.set_meta("lobby_scroll_watched", true)
		_watch_container_tree(vbox)
	_apply_lobby_ui_fonts()
	_apply_centered_layout()


func _edge_padding_y() -> float:
	return LobbyUiStyle.scroll_edge_padding()


func _get_content_vbox() -> VBoxContainer:
	if get_child_count() == 0:
		return null
	var root := get_child(0)
	if root is VBoxContainer:
		return root as VBoxContainer
	if root is MarginContainer:
		for child in root.get_children():
			if child is VBoxContainer:
				return child as VBoxContainer
	return null


func _ensure_scroll_margins() -> void:
	if get_child_count() == 0:
		return
	var root := get_child(0)
	var vbox: VBoxContainer = null
	var margin: MarginContainer = null
	if root is MarginContainer and root.name == MARGIN_WRAPPER:
		margin = root as MarginContainer
		vbox = _get_content_vbox()
	elif root is VBoxContainer:
		vbox = root as VBoxContainer
		margin = MarginContainer.new()
		margin.name = MARGIN_WRAPPER
		remove_child(vbox)
		margin.add_child(vbox)
		add_child(margin)
		vbox.layout_mode = CONTAINER_LAYOUT_MODE
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		margin.layout_mode = CONTAINER_LAYOUT_MODE
		margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if margin == null or vbox == null:
		return
	_remove_legacy_edge_spacers(vbox)
	var pad := int(round(_edge_padding_y()))
	margin.add_theme_constant_override("margin_top", pad)
	margin.add_theme_constant_override("margin_bottom", pad)
	margin.add_theme_constant_override("margin_left", 0)
	margin.add_theme_constant_override("margin_right", 0)


func _remove_legacy_edge_spacers(vbox: VBoxContainer) -> void:
	for spacer_name in [LEGACY_TOP_SPACER, LEGACY_BOTTOM_SPACER]:
		var spacer := vbox.get_node_or_null(spacer_name)
		if spacer != null:
			vbox.remove_child(spacer)
			spacer.queue_free()


func _apply_lobby_ui_fonts() -> void:
	var scene_root := _scene_root()
	if scene_root != null:
		LobbyUiStyle.apply_fonts(scene_root)


func _scene_root() -> Control:
	var node: Node = self
	while node.get_parent() != null:
		node = node.get_parent()
	return node as Control


func _watch_container_tree(node: Node) -> void:
	if node is Container:
		if not node.child_entered_tree.is_connected(_on_child_entered_tree):
			node.child_entered_tree.connect(_on_child_entered_tree)
		for child in node.get_children():
			_watch_container_tree(child)


func _on_child_entered_tree(node: Node) -> void:
	call_deferred("_apply_centered_layout")
	call_deferred("_apply_lobby_ui_fonts_to_node", node)


func _apply_lobby_ui_fonts_to_node(node: Node) -> void:
	if node != null:
		LobbyUiStyle.apply_fonts_tree(node)


func _apply_centered_layout() -> void:
	_ensure_scroll_margins()
	var vbox := _get_content_vbox()
	if vbox == null:
		return
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_center_container_children(vbox)


func _center_container_children(container: Container) -> void:
	for child in container.get_children():
		if child is Control:
			_center_control(child as Control)
		if child is Container:
			_center_container_children(child as Container)


func _ensure_button_width(node: Control) -> void:
	if node.get_meta(LobbyUiStyle.META_JOIN_MENU_VIEWPORT_SIZED, false):
		return
	var min_size := node.custom_minimum_size
	if min_size.x >= 1.0:
		return
	node.custom_minimum_size = Vector2(DEFAULT_BUTTON_WIDTH, min_size.y)


func _center_control(node: Control) -> void:
	if node.get_meta(LobbyUiStyle.META_JOIN_MENU_VIEWPORT_SIZED, false):
		node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		return
	if node.name.ends_with("Spacer"):
		return
	if node is Label:
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	elif node is Button:
		node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_ensure_button_width(node)
	elif node is LineEdit:
		node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_ensure_button_width(node)
	elif node is CheckBox:
		node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	elif node is ItemList:
		node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	elif node is HBoxContainer:
		var row := node as HBoxContainer
		row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		row.alignment = BoxContainer.ALIGNMENT_CENTER
	elif node is VBoxContainer:
		(node as VBoxContainer).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	elif node is ScrollContainer or node is MarginContainer:
		node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	elif node.custom_minimum_size.x > 0.0 or node.custom_minimum_size.y > 0.0:
		node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
