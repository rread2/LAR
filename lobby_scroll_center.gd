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
	var scene_root := _scene_root()
	if scene_root != null and scene_root.has_method("get_lobby_scroll_edge_padding_y"):
		return float(scene_root.call("get_lobby_scroll_edge_padding_y"))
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
	if not is_instance_valid(node):
		return
	if _is_round_activity_chart_grid_label(node):
		return
	call_deferred("_apply_centered_layout")
	call_deferred("_apply_lobby_ui_fonts_to_instance_id", node.get_instance_id())


func _apply_lobby_ui_fonts_to_instance_id(instance_id: int) -> void:
	var node: Node = instance_from_id(instance_id)
	if not is_instance_valid(node):
		return
	LobbyUiStyle.apply_fonts_tree(node)


func _is_round_activity_chart_grid_label(node: Node) -> bool:
	if not (node is Label):
		return false
	var parent := node.get_parent()
	if parent == null or parent.name != "Grid":
		return false
	var current: Node = parent
	while current != null:
		if current.name == "FullGameRoundActivityChart" or current.name == "RoundActivityChart":
			return true
		current = current.get_parent()
	return false


func _apply_centered_layout() -> void:
	_ensure_scroll_margins()
	var vbox := _get_content_vbox()
	if vbox == null:
		return
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_center_container_children(vbox)
	if vbox.get_node_or_null("LobbySessionRow") != null:
		_apply_lobby_session_row_layout(vbox.get_node("LobbySessionRow") as HBoxContainer)


func _apply_lobby_session_row_layout(row: HBoxContainer) -> void:
	if row == null:
		return
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var left_col := row.get_node_or_null("LobbyLeftColumn") as VBoxContainer
	var center_col := row.get_node_or_null("LobbyCenterColumn") as VBoxContainer
	var right_col := row.get_node_or_null("LobbyRightColumn") as VBoxContainer
	if center_col != null and left_col != null and right_col != null:
		left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		left_col.size_flags_stretch_ratio = FullGameLobbyColumnLayout.FULL_GAME_LOBBY_SIDE_COL_FRAC
		center_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		center_col.size_flags_stretch_ratio = FullGameLobbyColumnLayout.FULL_GAME_LOBBY_CENTER_COL_FRAC
		right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		right_col.size_flags_stretch_ratio = FullGameLobbyColumnLayout.FULL_GAME_LOBBY_SIDE_COL_FRAC
		_expand_column_children(left_col)
		_expand_column_children(center_col)
		_expand_column_children(right_col)
		return
	for child in row.get_children():
		if child is VBoxContainer:
			var col := child as VBoxContainer
			col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			col.size_flags_stretch_ratio = 1.0
			_expand_column_children(col)


func _is_lobby_column_container(node: Control) -> bool:
	var current: Node = node.get_parent()
	while current != null:
		if current.name == "LobbyLeftColumn" or current.name == "LobbyLeftContent" or current.name == "LobbyCenterColumn" or current.name == "LobbyRightColumn":
			return true
		current = current.get_parent()
	return false


func _expand_column_children(container: Container) -> void:
	for child in container.get_children():
		if child is Control:
			_expand_control_in_column(child as Control)
		if child is Container:
			_expand_column_children(child as Container)


func _expand_control_in_column(node: Control) -> void:
	if node.get_meta(LobbyUiStyle.META_JOIN_MENU_VIEWPORT_SIZED, false):
		return
	if node.name.ends_with("Spacer"):
		return
	if node.name == "PlayerOrderRing" or node.name == "PlayerOrderRingHost":
		if node.name == "PlayerOrderRing":
			node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		return
	if node is Label:
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	elif node is Button:
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	elif node is LineEdit:
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	elif node is CheckBox:
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	elif node is ItemList:
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	elif node is HBoxContainer:
		var row := node as HBoxContainer
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.alignment = BoxContainer.ALIGNMENT_CENTER
	elif node is VBoxContainer:
		(node as VBoxContainer).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	elif node is ScrollContainer or node is MarginContainer or node is CenterContainer:
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	elif node.custom_minimum_size.x > 0.0 or node.custom_minimum_size.y > 0.0:
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _is_lobby_session_layout_node(node: Control) -> bool:
	if node.name == "LobbySessionRow" or node.name == "LobbyLeftColumn" or node.name == "LobbyLeftContent" or node.name == "LobbyLeftTopSpacer" or node.name == "LobbyLeftBottomSpacer" or node.name == "LobbyCenterColumn" or node.name == "PlayerOrderRingHost" or node.name == "LobbyRightColumn" or node.name == "RoundTitleBottomSpacer":
		return true
	return _is_lobby_column_container(node)


func _center_container_children(container: Container) -> void:
	for child in container.get_children():
		if child is Control:
			var control := child as Control
			if not _is_lobby_session_layout_node(control):
				_center_control(control)
		if child is Container:
			if child is Control and _is_lobby_session_layout_node(child as Control):
				continue
			_center_container_children(child as Container)


func _is_coop_spend_row_control(node: Control) -> bool:
	var current: Node = node
	while current != null:
		if current.name == "SpendRow":
			return true
		current = current.get_parent()
	return false


func _ensure_button_width(node: Control) -> void:
	if node.get_meta(LobbyUiStyle.META_JOIN_MENU_VIEWPORT_SIZED, false):
		return
	if _is_coop_spend_row_control(node):
		return
	var min_size := node.custom_minimum_size
	if min_size.x >= 1.0:
		return
	node.custom_minimum_size = Vector2(DEFAULT_BUTTON_WIDTH, min_size.y)


func _center_control(node: Control) -> void:
	if _is_lobby_session_layout_node(node):
		return
	if _is_lobby_column_container(node):
		_expand_control_in_column(node)
		return
	if node.get_meta(LobbyUiStyle.META_JOIN_MENU_VIEWPORT_SIZED, false):
		node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		return
	if node.name.ends_with("Spacer"):
		return
	if node is Label:
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	elif node is Button:
		if _is_coop_spend_row_control(node):
			node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			return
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
