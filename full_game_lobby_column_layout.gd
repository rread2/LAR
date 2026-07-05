class_name FullGameLobbyColumnLayout
extends RefCounted

const COLUMN_GAP := 20.0
const CONTROL_SEPARATION := 4
const ROW_HEIGHT_MIN := 26.0
const ROW_HEIGHT_MAX := 42.0
const ACTION_BTN_HEIGHT_FRAC := 0.09
const RING_VIEWPORT_HEIGHT_FRAC := 0.44
const CHART_SCROLL_MAX_HEIGHT_FRAC := 0.22

const FULL_GAME_LOBBY_THREE_LEFT_NODES: PackedStringArray = [
	"MissionRecordLabel",
	"MissionLabel",
	"CaptainHistoryLabel",
	"HybridTeamSection",
	"SuppressedPlayerLabel",
	"SuppressedPlayerPickRow",
	"BlackmailTakeCaptainButton",
	"RoundActivityChart",
]
const FULL_GAME_LOBBY_THREE_CENTER_NODES: PackedStringArray = [
	"PlayersLabel",
	"PlayerOrderRing",
	"BriefcaseCarrierLabel",
	"BriefcaseCarrierPickRow",
	"FailedVotesLabel",
]
const LOBBY_CENTER_BOTTOM_NODES: PackedStringArray = ["FailedVotesLabel"]
const LOBBY_PLAYERS_LABEL_NODES: PackedStringArray = ["PlayersLabel"]
const LOBBY_THREE_FOOTER_NODES: PackedStringArray = []
const FULL_GAME_LOBBY_THREE_RIGHT_NODES: PackedStringArray = [
	"StartMissionButton",
	"StatusLabel",
]
const VOTING_LOBBY_THREE_LEFT_NODES: PackedStringArray = [
	"MissionRecordLabel",
	"MissionLabel",
	"NoConfidenceRevealLabel",
	"HybridTeamSection",
	"RoundActivityChart",
]
const VOTING_LOBBY_THREE_RIGHT_NODES: PackedStringArray = [
	"VoteChoiceLabel",
	"VoteChoiceRow",
	"SubmitVoteButton",
	"UndoVoteButton",
	"StatusLabel",
]
const VOTE_RESULTS_LOBBY_THREE_LEFT_NODES: PackedStringArray = [
	"MissionRecordLabel",
	"MissionLabel",
	"NoConfidenceRevealLabel",
	"HybridTeamSection",
	"RoundActivityChart",
]
const VOTE_RESULTS_LOBBY_THREE_CENTER_TOP_NODES: PackedStringArray = ["VoteOutcomeLabel"]
const VOTE_RESULTS_LOBBY_THREE_RIGHT_NODES: PackedStringArray = [
	"OverturnVoteButton",
	"StartMissionButton",
	"AcknowledgeButton",
	"StatusLabel",
]
const AFTER_MISSION_LOBBY_THREE_LEFT_NODES: PackedStringArray = [
	"MissionRecordLabel",
	"MissionLabel",
	"RoundActivityChart",
]
const AFTER_MISSION_LOBBY_CENTER_TOP_NODES: PackedStringArray = ["AfterMissionInstructionsLabel"]
const AFTER_MISSION_LOBBY_THREE_RIGHT_NODES: PackedStringArray = [
	"AfterMissionEventActions",
	"AcknowledgeButton",
	"StatusLabel",
]
const EVENT_SUBTITLE_LABEL := "EventSubtitleLabel"
const AFTER_MISSION_RIGHT_COL_MAX_W := 168.0
const AFTER_MISSION_RIGHT_BTN_HEIGHT_FRAC := 0.055
const AFTER_MISSION_PICK_GRID_COLUMNS := 2
const AFTER_MISSION_PICK_GRID_SEP := 6.0
const AFTER_MISSION_PICK_BUBBLE_MAX := 64.0
const AFTER_MISSION_PICK_BUBBLE_MIN := 48.0
const FULL_GAME_TITLE_TO_COLUMNS_GAP_FRAC := 0.045
const LEFT_TOP_SPACER := "LobbyLeftTopSpacer"
const LEFT_CONTENT := "LobbyLeftContent"
const LEFT_BOTTOM_SPACER := "LobbyLeftBottomSpacer"
const CENTER_RING_HOST := "PlayerOrderRingHost"
const FULL_GAME_LOBBY_SIDE_COL_FRAC := 0.20
const FULL_GAME_LOBBY_CENTER_COL_FRAC := 0.60
const FULL_GAME_LOBBY_EDGE_INSET_FRAC := 0.032
const FULL_GAME_LOBBY_EDGE_INSET_MIN := 16.0
const FULL_GAME_LOBBY_EDGE_INSET_MAX := 40.0
const VOTING_LOBBY_RIGHT_COL_SEP_FRAC := 0.05
const VOTING_LOBBY_RIGHT_COL_SEP_MIN := 24.0
const VOTING_LOBBY_RIGHT_COL_SEP_MAX := 52.0
const FULL_GAME_START_BTN_SQUARE_FRAC := 0.14
const ROUND_TITLE_BOTTOM_SPACER := "RoundTitleBottomSpacer"
const ACTIVE_ROLES_LABEL := "ActiveRolesLabel"

var _root: Control
var _scroll: ScrollContainer
var _vbox: VBoxContainer
var _session_row: HBoxContainer
var _left_column: VBoxContainer
var _left_content: VBoxContainer
var _center_column: VBoxContainer
var _center_ring_host: CenterContainer
var _right_column: VBoxContainer
var _left_nodes: PackedStringArray = PackedStringArray()
var _center_nodes: PackedStringArray = PackedStringArray()
var _center_top_nodes: PackedStringArray = PackedStringArray()
var _right_nodes: PackedStringArray = PackedStringArray()
var _footer_nodes: PackedStringArray = PackedStringArray()
var _three_column_mode: bool = false
var _after_mission_ring_only: bool = false
var _applied: bool = false


func setup_three_column(
	root: Control,
	scroll: ScrollContainer,
	vbox: VBoxContainer,
	left_nodes: PackedStringArray,
	right_nodes: PackedStringArray,
	footer_nodes: PackedStringArray = LOBBY_THREE_FOOTER_NODES,
	center_top_nodes: PackedStringArray = PackedStringArray()
) -> void:
	_root = root
	_scroll = scroll
	_vbox = vbox
	_three_column_mode = true
	_left_nodes = left_nodes
	_right_nodes = right_nodes
	_footer_nodes = footer_nodes
	_center_top_nodes = center_top_nodes
	_center_nodes = FULL_GAME_LOBBY_THREE_CENTER_NODES
	_ensure_title_header()
	_ensure_session_row_three()
	_ensure_round_title_spacing()
	_reparent_three_columns()
	_configure_scroll()
	_applied = true
	sync_viewport()


func setup_full_game_three_column(root: Control, scroll: ScrollContainer, vbox: VBoxContainer) -> void:
	setup_three_column(root, scroll, vbox, FULL_GAME_LOBBY_THREE_LEFT_NODES, FULL_GAME_LOBBY_THREE_RIGHT_NODES)


func setup_voting_three_column(root: Control, scroll: ScrollContainer, vbox: VBoxContainer) -> void:
	setup_three_column(root, scroll, vbox, VOTING_LOBBY_THREE_LEFT_NODES, VOTING_LOBBY_THREE_RIGHT_NODES)


func setup_vote_results_three_column(root: Control, scroll: ScrollContainer, vbox: VBoxContainer) -> void:
	setup_three_column(
		root,
		scroll,
		vbox,
		VOTE_RESULTS_LOBBY_THREE_LEFT_NODES,
		VOTE_RESULTS_LOBBY_THREE_RIGHT_NODES,
		LOBBY_THREE_FOOTER_NODES,
		VOTE_RESULTS_LOBBY_THREE_CENTER_TOP_NODES
	)


func setup_after_mission_three_column(root: Control, scroll: ScrollContainer, vbox: VBoxContainer) -> void:
	_after_mission_ring_only = true
	setup_three_column(
		root,
		scroll,
		vbox,
		AFTER_MISSION_LOBBY_THREE_LEFT_NODES,
		AFTER_MISSION_LOBBY_THREE_RIGHT_NODES,
		LOBBY_THREE_FOOTER_NODES,
		AFTER_MISSION_LOBBY_CENTER_TOP_NODES
	)


func setup(
	root: Control,
	scroll: ScrollContainer,
	vbox: VBoxContainer,
	left_nodes: PackedStringArray,
	right_nodes: PackedStringArray
) -> void:
	_three_column_mode = false
	_center_nodes = PackedStringArray()
	_root = root
	_scroll = scroll
	_vbox = vbox
	_left_nodes = left_nodes
	_right_nodes = right_nodes
	_ensure_session_row()
	_reparent_columns()
	_configure_scroll()
	_applied = true
	sync_viewport()


func sync_viewport() -> void:
	if not _applied or not is_instance_valid(_root) or not is_instance_valid(_scroll):
		return
	if _root.size.y < 1.0:
		return
	_configure_scroll()
	if _three_column_mode:
		_sync_three_column_viewport()
		return
	var col_w := _column_width()
	var row_h := _row_height()
	if is_instance_valid(_left_column):
		_left_column.add_theme_constant_override("separation", CONTROL_SEPARATION)
		_apply_column_sizes(_left_column, col_w, row_h)
	if is_instance_valid(_right_column):
		_right_column.add_theme_constant_override("separation", CONTROL_SEPARATION)
		_apply_column_sizes(_right_column, col_w, row_h)
	if is_instance_valid(_vbox):
		_vbox.add_theme_constant_override("separation", CONTROL_SEPARATION)
	if is_instance_valid(_session_row):
		_session_row.add_theme_constant_override("separation", int(COLUMN_GAP))
	_clamp_player_order_ring(col_w)
	var label_font := int(clampf(_root.size.y * 0.028, 11.0, 16.0))
	_clamp_round_activity_chart(col_w, label_font, _root.size.y)


func _ensure_session_row() -> void:
	if not is_instance_valid(_vbox):
		return
	_session_row = _vbox.get_node_or_null("LobbySessionRow") as HBoxContainer
	if _session_row == null:
		_session_row = HBoxContainer.new()
		_session_row.name = "LobbySessionRow"
		_vbox.add_child(_session_row)
		_vbox.move_child(_session_row, 0)
	_left_column = _session_row.get_node_or_null("LobbyLeftColumn") as VBoxContainer
	if _left_column == null:
		_left_column = VBoxContainer.new()
		_left_column.name = "LobbyLeftColumn"
		_session_row.add_child(_left_column)
	_right_column = _session_row.get_node_or_null("LobbyRightColumn") as VBoxContainer
	if _right_column == null:
		_right_column = VBoxContainer.new()
		_right_column.name = "LobbyRightColumn"
		_session_row.add_child(_right_column)
	_session_row.visible = true
	_session_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_session_row.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_left_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_left_column.size_flags_stretch_ratio = 1.0
	_right_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_column.size_flags_stretch_ratio = 1.0


func _ensure_title_header() -> void:
	if not is_instance_valid(_vbox):
		return
	var title := _vbox.get_node_or_null("TitleLabel") as Control
	if title == null:
		return
	if title.get_parent() != _vbox:
		if title.get_parent() != null:
			title.get_parent().remove_child(title)
		_vbox.add_child(title)
	_vbox.move_child(title, 0)


func _ensure_round_title_spacing() -> void:
	if not is_instance_valid(_vbox):
		return
	var spacer := _vbox.get_node_or_null(ROUND_TITLE_BOTTOM_SPACER) as Control
	if spacer == null:
		spacer = Control.new()
		spacer.name = ROUND_TITLE_BOTTOM_SPACER
		spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_vbox.add_child(spacer)
	var insert_idx := 1
	if _vbox.get_node_or_null("TitleLabel") == null:
		insert_idx = 0
	var event_subtitle := _vbox.get_node_or_null(EVENT_SUBTITLE_LABEL) as Control
	if event_subtitle != null:
		if event_subtitle.get_parent() != _vbox:
			if event_subtitle.get_parent() != null:
				event_subtitle.get_parent().remove_child(event_subtitle)
			_vbox.add_child(event_subtitle)
		_vbox.move_child(event_subtitle, insert_idx)
		insert_idx += 1
	var active_roles := _vbox.get_node_or_null(ACTIVE_ROLES_LABEL) as Control
	if active_roles != null:
		if active_roles.get_parent() != _vbox:
			if active_roles.get_parent() != null:
				active_roles.get_parent().remove_child(active_roles)
			_vbox.add_child(active_roles)
		if active_roles.visible:
			_vbox.move_child(active_roles, insert_idx)
			insert_idx += 1
	_vbox.move_child(spacer, insert_idx)
	insert_idx += 1
	if is_instance_valid(_session_row):
		_vbox.move_child(_session_row, insert_idx)


func _ensure_session_row_three() -> void:
	if not is_instance_valid(_vbox):
		return
	_session_row = _vbox.get_node_or_null("LobbySessionRow") as HBoxContainer
	if _session_row == null:
		_session_row = HBoxContainer.new()
		_session_row.name = "LobbySessionRow"
		_vbox.add_child(_session_row)
	var row_idx := 0
	if _vbox.get_node_or_null("TitleLabel") != null:
		row_idx += 1
	if _vbox.get_node_or_null(ACTIVE_ROLES_LABEL) != null:
		var active_roles := _vbox.get_node_or_null(ACTIVE_ROLES_LABEL) as Control
		if active_roles != null and active_roles.visible:
			row_idx += 1
	if _vbox.get_node_or_null(ROUND_TITLE_BOTTOM_SPACER) != null:
		row_idx += 1
	_vbox.move_child(_session_row, row_idx)
	_left_column = _session_row.get_node_or_null("LobbyLeftColumn") as VBoxContainer
	if _left_column == null:
		_left_column = VBoxContainer.new()
		_left_column.name = "LobbyLeftColumn"
		_session_row.add_child(_left_column)
	_center_column = _session_row.get_node_or_null("LobbyCenterColumn") as VBoxContainer
	if _center_column == null:
		_center_column = VBoxContainer.new()
		_center_column.name = "LobbyCenterColumn"
		var right_idx := _session_row.get_child_count()
		if _session_row.get_node_or_null("LobbyRightColumn") != null:
			right_idx = _session_row.get_node("LobbyRightColumn").get_index()
		_session_row.add_child(_center_column)
		_session_row.move_child(_center_column, right_idx)
	_right_column = _session_row.get_node_or_null("LobbyRightColumn") as VBoxContainer
	if _right_column == null:
		_right_column = VBoxContainer.new()
		_right_column.name = "LobbyRightColumn"
		_session_row.add_child(_right_column)
	_session_row.visible = true
	_session_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_session_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_left_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_left_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_left_column.size_flags_stretch_ratio = FULL_GAME_LOBBY_SIDE_COL_FRAC
	_center_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_center_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_center_column.size_flags_stretch_ratio = FULL_GAME_LOBBY_CENTER_COL_FRAC
	_center_column.alignment = BoxContainer.ALIGNMENT_CENTER
	_right_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_right_column.size_flags_stretch_ratio = FULL_GAME_LOBBY_SIDE_COL_FRAC
	_right_column.alignment = BoxContainer.ALIGNMENT_CENTER
	if _left_column.get_index() != 0:
		_session_row.move_child(_left_column, 0)
	if _center_column.get_index() != 1:
		_session_row.move_child(_center_column, 1)
	if _right_column.get_index() != 2:
		_session_row.move_child(_right_column, 2)


func _reparent_three_columns() -> void:
	_ensure_left_column_vertical_center()
	_ensure_center_ring_host()
	_reparent_to_column(_left_nodes, _left_content)
	_reparent_to_column(_center_top_nodes, _center_column)
	if not _after_mission_ring_only:
		_reparent_to_column(LOBBY_PLAYERS_LABEL_NODES, _center_column)
	var ring := _ui_node("PlayerOrderRing")
	if ring != null and is_instance_valid(_center_ring_host):
		if ring.get_parent() != _center_ring_host:
			if ring.get_parent() != null:
				ring.get_parent().remove_child(ring)
			_center_ring_host.add_child(ring)
		ring.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ring.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_reparent_to_column(_right_nodes, _right_column)
	if not _after_mission_ring_only:
		_reparent_to_column(_center_briefcase_nodes(), _center_column)
		_reparent_to_column(LOBBY_CENTER_BOTTOM_NODES, _center_column)
	for node_name in _footer_nodes:
		var control: Control = _ui_node(node_name)
		if control == null or control.get_parent() == _vbox:
			continue
		if control.get_parent() != null:
			control.get_parent().remove_child(control)
		_vbox.add_child(control)
	for spacer_name in ["StartMissionButtonSpacer", "SubmitVoteButtonSpacer"]:
		var spacer := _ui_node(spacer_name)
		if spacer != null:
			spacer.visible = false
			spacer.custom_minimum_size = Vector2.ZERO


func _center_briefcase_nodes() -> PackedStringArray:
	return PackedStringArray(["BriefcaseCarrierLabel", "BriefcaseCarrierPickRow"])


func _ensure_left_column_vertical_center() -> void:
	if not is_instance_valid(_left_column):
		return
	var top := _left_column.get_node_or_null(LEFT_TOP_SPACER) as Control
	if top == null:
		top = Control.new()
		top.name = LEFT_TOP_SPACER
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_left_column.add_child(top)
	top.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_left_content = _left_column.get_node_or_null(LEFT_CONTENT) as VBoxContainer
	if _left_content == null:
		_left_content = VBoxContainer.new()
		_left_content.name = LEFT_CONTENT
		_left_column.add_child(_left_content)
	_left_content.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_left_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_left_content.alignment = BoxContainer.ALIGNMENT_CENTER
	var bottom := _left_column.get_node_or_null(LEFT_BOTTOM_SPACER) as Control
	if bottom == null:
		bottom = Control.new()
		bottom.name = LEFT_BOTTOM_SPACER
		bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_left_column.add_child(bottom)
	bottom.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_left_column.move_child(top, 0)
	_left_column.move_child(_left_content, 1)
	_left_column.move_child(bottom, 2)
	for child in _left_column.get_children():
		if child == top or child == _left_content or child == bottom:
			continue
		if child is Control:
			var orphan := child as Control
			if orphan.get_parent() != null:
				orphan.get_parent().remove_child(orphan)
			_left_content.add_child(orphan)


func _ensure_center_ring_host() -> void:
	if not is_instance_valid(_center_column):
		return
	_center_ring_host = _center_column.get_node_or_null(CENTER_RING_HOST) as CenterContainer
	if _center_ring_host == null:
		_center_ring_host = CenterContainer.new()
		_center_ring_host.name = CENTER_RING_HOST
		_center_column.add_child(_center_ring_host)
	_center_ring_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_center_ring_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_center_ring_host.size_flags_stretch_ratio = 1.0
	var center_order: PackedStringArray = PackedStringArray()
	center_order.append_array(_center_top_nodes)
	if _after_mission_ring_only:
		center_order.append(CENTER_RING_HOST)
	else:
		center_order.append_array([
			"PlayersLabel",
			CENTER_RING_HOST,
			"BriefcaseCarrierLabel",
			"BriefcaseCarrierPickRow",
			"FailedVotesLabel",
		])
	var target_idx := 0
	for node_name in center_order:
		var node := _center_column.get_node_or_null(node_name) as Control
		if node == null:
			continue
		if node.get_index() != target_idx:
			_center_column.move_child(node, target_idx)
		target_idx += 1


func _three_column_edge_inset(viewport_w: float) -> float:
	return clampf(
		viewport_w * FULL_GAME_LOBBY_EDGE_INSET_FRAC,
		FULL_GAME_LOBBY_EDGE_INSET_MIN,
		FULL_GAME_LOBBY_EDGE_INSET_MAX
	)


func _apply_three_column_edge_insets(viewport_w: float) -> void:
	var margin := _root.get_node_or_null("CenterContainer") as MarginContainer
	if margin == null:
		return
	var inset := int(_three_column_edge_inset(viewport_w))
	margin.add_theme_constant_override("margin_left", inset)
	margin.add_theme_constant_override("margin_right", inset)


func _sync_three_column_viewport() -> void:
	_ensure_left_column_vertical_center()
	_ensure_center_ring_host()
	_ensure_round_title_spacing()
	var vp := _root.size
	_apply_three_column_edge_insets(vp.x)
	var edge_inset := _three_column_edge_inset(vp.x)
	var inner_w := maxf(360.0, vp.x - edge_inset * 2.0)
	var usable_w := maxf(320.0, inner_w - COLUMN_GAP * 2.0)
	var side_w := usable_w * FULL_GAME_LOBBY_SIDE_COL_FRAC
	var center_w := usable_w * FULL_GAME_LOBBY_CENTER_COL_FRAC
	var label_font := int(clampf(vp.y * 0.028, 11.0, 16.0))
	var title_font := int(clampf(vp.y * 0.042, 16.0, 26.0))
	if is_instance_valid(_vbox):
		_vbox.add_theme_constant_override("separation", CONTROL_SEPARATION)
	if is_instance_valid(_session_row):
		_session_row.add_theme_constant_override("separation", int(COLUMN_GAP))
		_left_column.size_flags_stretch_ratio = FULL_GAME_LOBBY_SIDE_COL_FRAC
		_center_column.size_flags_stretch_ratio = FULL_GAME_LOBBY_CENTER_COL_FRAC
		_right_column.size_flags_stretch_ratio = FULL_GAME_LOBBY_SIDE_COL_FRAC
	var title := _vbox.get_node_or_null("TitleLabel") as Label
	if title != null:
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", title_font)
	var active_roles := _vbox.get_node_or_null(ACTIVE_ROLES_LABEL) as Label
	if active_roles != null and active_roles.visible:
		active_roles.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		active_roles.add_theme_font_size_override(
			"font_size", int(clampf(vp.y * 0.032, 12.0, 20.0))
		)
	var event_subtitle := _vbox.get_node_or_null(EVENT_SUBTITLE_LABEL) as Label
	if event_subtitle != null and event_subtitle.visible:
		event_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		event_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		event_subtitle.add_theme_font_size_override(
			"font_size", int(clampf(vp.y * 0.034, 13.0, 22.0))
		)
	var title_spacer := _vbox.get_node_or_null(ROUND_TITLE_BOTTOM_SPACER) as Control
	if title_spacer != null:
		title_spacer.custom_minimum_size = Vector2(0.0, clampf(vp.y * FULL_GAME_TITLE_TO_COLUMNS_GAP_FRAC, 18.0, 56.0))
		title_spacer.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	if is_instance_valid(_left_column):
		_left_column.add_theme_constant_override("separation", 0)
	if is_instance_valid(_left_content):
		_left_content.add_theme_constant_override("separation", CONTROL_SEPARATION)
		_apply_three_column_sizes(_left_content, side_w, vp.y, label_font, false)
	if is_instance_valid(_center_column):
		_center_column.add_theme_constant_override("separation", CONTROL_SEPARATION)
		_apply_three_column_sizes(_center_column, center_w, vp.y, label_font, true)
		if _after_mission_ring_only:
			_apply_after_mission_center_layout(_center_column, center_w, vp.y)
		if is_instance_valid(_center_ring_host):
			_center_ring_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_center_ring_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var ring := _ui_node("PlayerOrderRing") as Control
		if ring != null:
			ring.set_meta(LobbyUiStyle.META_JOIN_MENU_VIEWPORT_SIZED, true)
			ring.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			ring.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_apply_three_column_ring_layout(ring, center_w, vp.y)
	if is_instance_valid(_right_column):
		var right_sep := CONTROL_SEPARATION
		if _right_column.get_node_or_null("VoteChoiceRow") != null:
			right_sep = int(clampf(
				vp.y * VOTING_LOBBY_RIGHT_COL_SEP_FRAC,
				VOTING_LOBBY_RIGHT_COL_SEP_MIN,
				VOTING_LOBBY_RIGHT_COL_SEP_MAX
			))
		_right_column.add_theme_constant_override("separation", right_sep)
		var right_col_w := side_w
		if _after_mission_ring_only:
			right_col_w = minf(side_w, AFTER_MISSION_RIGHT_COL_MAX_W)
		_apply_three_column_sizes(_right_column, right_col_w, vp.y, label_font, false)
		if _after_mission_ring_only:
			_right_column.alignment = BoxContainer.ALIGNMENT_CENTER
	_clamp_round_activity_chart(side_w, label_font, vp.y)


func _apply_three_column_ring_layout(ring: Control, center_w: float, vp_h: float) -> void:
	var natural := ring.custom_minimum_size
	if natural.x < 1.0:
		natural = ring.size
	if natural.x < 1.0:
		return
	var max_dim := minf(center_w * 0.96, vp_h * 0.58)
	var layout_size := natural
	if natural.x > max_dim:
		layout_size = natural * (max_dim / natural.x)
	if ring.has_method("apply_layout_box"):
		ring.call("apply_layout_box", layout_size)
	else:
		ring.scale = Vector2.ONE
		ring.pivot_offset = Vector2.ZERO
		ring.custom_minimum_size = layout_size
		ring.size = layout_size


func _apply_three_column_sizes(
	column: VBoxContainer,
	col_w: float,
	vp_h: float,
	label_font: int,
	is_center: bool
) -> void:
	if column == null:
		return
	for child in column.get_children():
		if not (child is Control):
			continue
		var control := child as Control
		if not control.visible:
			continue
		if control.name == "RoundActivityChart":
			control.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			_clamp_round_activity_chart(col_w, label_font, vp_h)
			continue
		if control.name == "FailedVotesLabel" and control is Label:
			var failed_votes := control as Label
			failed_votes.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			failed_votes.autowrap_mode = TextServer.AUTOWRAP_OFF
			failed_votes.add_theme_font_size_override("font_size", label_font)
			failed_votes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			failed_votes.size_flags_vertical = Control.SIZE_SHRINK_END
			continue
		if control.name == "VoteOutcomeLabel" and control is Label:
			var outcome := control as Label
			outcome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			outcome.autowrap_mode = TextServer.AUTOWRAP_OFF
			outcome.add_theme_font_size_override(
				"font_size", int(clampf(vp_h * 0.038, 14.0, 22.0))
			)
			outcome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			outcome.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			continue
		if is_center and _after_mission_ring_only and control.name == "AfterMissionInstructionsLabel" and control is Label:
			var overview := control as Label
			overview.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			overview.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			overview.add_theme_font_size_override("font_size", label_font)
			overview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			overview.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			overview.custom_minimum_size.x = col_w * 0.94
			continue
		if not is_center and _after_mission_ring_only and control.name == "StatusLabel" and control is Label:
			var status := control as Label
			status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			status.add_theme_font_size_override("font_size", label_font)
			status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			status.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			status.custom_minimum_size.x = col_w * 0.94
			continue
		if control is Label:
			var label := control as Label
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.add_theme_font_size_override("font_size", label_font)
			if is_center and control.name == "PlayersLabel":
				label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		elif control.name == "SubmitVoteButton" or control.name == "UndoVoteButton":
			if control is Button:
				_apply_voting_submit_undo_button(control as Button, col_w, vp_h)
		elif control.name == "StartMissionButton" or control.name == "AcknowledgeButton":
			if control is Button:
				_apply_square_action_button(control as Button, col_w, vp_h)
		elif control.name == "AfterMissionEventActions" and control is VBoxContainer:
			if _after_mission_ring_only:
				_apply_after_mission_event_actions(control as VBoxContainer, col_w, vp_h, label_font)
			else:
				_apply_after_mission_event_actions_legacy(control as VBoxContainer, col_w, vp_h, label_font)
		elif control is Button:
			control.custom_minimum_size = Vector2(col_w * 0.88, clampf(vp_h * 0.08, ROW_HEIGHT_MIN, ROW_HEIGHT_MAX))
			control.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		elif control is HBoxContainer and control.name.ends_with("PickRow"):
			_apply_pick_row(control as HBoxContainer, col_w, clampf(vp_h * 0.08, ROW_HEIGHT_MIN, ROW_HEIGHT_MAX), label_font)
		elif control.name == "HybridTeamSection" and control is VBoxContainer:
			for sub in control.get_children():
				if sub is Label:
					var sub_label := sub as Label
					sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					sub_label.add_theme_font_size_override("font_size", label_font)
		elif control.name == "PlayerOrderRing":
			control.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			control.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		elif control.name == CENTER_RING_HOST:
			control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			control.size_flags_vertical = Control.SIZE_EXPAND_FILL
		elif is_center:
			control.size_flags_horizontal = Control.SIZE_SHRINK_CENTER


func _apply_after_mission_center_layout(center_column: VBoxContainer, center_w: float, vp_h: float) -> void:
	if center_column == null:
		return
	center_column.alignment = BoxContainer.ALIGNMENT_CENTER
	var overview := center_column.get_node_or_null("AfterMissionInstructionsLabel") as Label
	if overview != null:
		overview.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		overview.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		overview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		overview.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		overview.add_theme_font_size_override(
			"font_size", int(clampf(vp_h * 0.026, 11.0, 15.0))
		)
		overview.custom_minimum_size = Vector2(center_w * 0.94, 0.0)


func _apply_after_mission_event_actions(actions: VBoxContainer, col_w: float, vp_h: float, label_font: int) -> void:
	_apply_after_mission_event_action_nodes(actions, minf(col_w, AFTER_MISSION_RIGHT_COL_MAX_W), vp_h, label_font, true)


func _apply_after_mission_event_actions_legacy(actions: VBoxContainer, col_w: float, vp_h: float, label_font: int) -> void:
	_apply_after_mission_event_action_nodes(actions, col_w, vp_h, label_font, false)


func _apply_after_mission_event_action_nodes(
	actions: VBoxContainer,
	action_w: float,
	vp_h: float,
	label_font: int,
	compact: bool
) -> void:
	if actions == null:
		return
	var action_font := label_font if not compact else int(clampf(label_font * 0.9, 10.0, 14.0))
	var row_h := clampf(
		vp_h * (AFTER_MISSION_RIGHT_BTN_HEIGHT_FRAC if compact else ACTION_BTN_HEIGHT_FRAC),
		22.0 if compact else ROW_HEIGHT_MIN,
		34.0 if compact else ROW_HEIGHT_MAX
	)
	var btn_w := action_w * (0.92 if compact else 0.88)
	actions.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if compact else Control.SIZE_EXPAND_FILL
	for sub in actions.get_children():
		if not (sub is Control):
			continue
		_apply_after_mission_event_section(sub as Control, action_w, btn_w, row_h, action_font, compact)


func _apply_after_mission_event_section(
	section: Control,
	action_w: float,
	btn_w: float,
	row_h: float,
	label_font: int,
	compact: bool
) -> void:
	if not section.visible:
		return
	if section is Label and (
		section.name.ends_with("Body")
		or section.name.ends_with("Instructions")
		or section.name.ends_with("RevealLabel")
	):
		(section as Label).visible = false
		return
	if section is Label:
		var section_label := section as Label
		section_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		section_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		section_label.add_theme_font_size_override("font_size", label_font)
		section_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if compact else Control.SIZE_EXPAND_FILL
	elif section is Button:
		section.custom_minimum_size = Vector2(btn_w, row_h)
		section.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	elif section.name.ends_with("PickRow") and section is BoxContainer:
		if compact:
			_apply_after_mission_action_pick_row(section as BoxContainer, action_w, row_h, label_font, btn_w)
		elif section is HBoxContainer:
			_apply_pick_row(section as HBoxContainer, action_w, row_h, label_font)
	elif section.name.ends_with("PlayerPickRow") and section is HBoxContainer:
		if compact:
			_apply_after_mission_player_pick_grid(section as HBoxContainer, action_w, row_h)
	elif section is HBoxContainer and section.name.ends_with("DirectionRow"):
		for dir_btn in section.get_children():
			if dir_btn is Button:
				var btn := dir_btn as Button
				btn.custom_minimum_size = Vector2(btn_w, row_h)
				btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL if not compact else Control.SIZE_SHRINK_CENTER
				btn.add_theme_font_size_override("font_size", label_font)
	elif section is VBoxContainer:
		for nested in section.get_children():
			if nested is Control:
				_apply_after_mission_event_section(nested as Control, action_w, btn_w, row_h, label_font, compact)


func _apply_after_mission_action_pick_row(
	row: BoxContainer,
	col_w: float,
	row_h: float,
	label_font: int,
	btn_w: float
) -> void:
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for child in row.get_children():
		if not (child is Control) or not (child as Control).visible:
			continue
		if child.name.ends_with("PlayerPickRow"):
			_apply_after_mission_player_pick_grid(child as HBoxContainer, col_w, row_h)
		elif child is Button:
			var btn := child as Button
			btn.custom_minimum_size = Vector2(btn_w, row_h)
			btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			btn.add_theme_font_size_override("font_size", label_font)


func _apply_after_mission_player_pick_grid(pick_row: HBoxContainer, col_w: float, row_h: float) -> void:
	pick_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var bubble_w := (
		col_w - AFTER_MISSION_PICK_GRID_SEP * float(AFTER_MISSION_PICK_GRID_COLUMNS - 1)
	) / float(AFTER_MISSION_PICK_GRID_COLUMNS)
	bubble_w = clampf(bubble_w, AFTER_MISSION_PICK_BUBBLE_MIN, AFTER_MISSION_PICK_BUBBLE_MAX)
	var bubble_h := clampf(minf(row_h * 2.4, bubble_w * 1.15), 56.0, 72.0)
	if pick_row.has_method("apply_viewport_size"):
		pick_row.call("apply_viewport_size", col_w, bubble_w, bubble_h)
	else:
		for child in pick_row.get_children():
			if child.has_method("apply_viewport_size"):
				child.call("apply_viewport_size", bubble_w, bubble_h)


func _apply_square_action_button(button: Button, col_w: float, vp_h: float) -> void:
	var square := clampf(minf(col_w * 0.92, vp_h * FULL_GAME_START_BTN_SQUARE_FRAC), 72.0, 112.0)
	button.custom_minimum_size = Vector2(square, square)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", int(clampf(square * 0.14, 12.0, 18.0)))


func _apply_voting_submit_undo_button(button: Button, col_w: float, vp_h: float) -> void:
	var btn_w := col_w * 0.88
	var btn_h := clampf(minf(col_w * 0.92, vp_h * FULL_GAME_START_BTN_SQUARE_FRAC), 72.0, 112.0)
	button.custom_minimum_size = Vector2(btn_w, btn_h)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", int(clampf(btn_h * 0.14, 12.0, 18.0)))


func _reparent_columns() -> void:
	_reparent_to_column(_left_nodes, _left_column)
	_reparent_to_column(_right_nodes, _right_column)


func _reparent_to_column(node_names: PackedStringArray, column: VBoxContainer) -> void:
	if not is_instance_valid(column):
		return
	for node_name in node_names:
		var control: Control = _ui_node(node_name)
		if control == null or control.get_parent() == column:
			continue
		if control.get_parent() != null:
			control.get_parent().remove_child(control)
		column.add_child(control)
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _ui_node(node_name: String) -> Control:
	if not is_instance_valid(_vbox):
		return null
	var node: Node = _vbox.get_node_or_null(node_name)
	if node == null and is_instance_valid(_left_content):
		node = _left_content.get_node_or_null(node_name)
	if node == null and is_instance_valid(_left_column):
		node = _left_column.get_node_or_null(node_name)
	if node == null and is_instance_valid(_center_column):
		node = _center_column.get_node_or_null(node_name)
	if node == null and is_instance_valid(_center_ring_host):
		node = _center_ring_host.get_node_or_null(node_name)
	if node == null and is_instance_valid(_right_column):
		node = _right_column.get_node_or_null(node_name)
	return node as Control


func _configure_scroll() -> void:
	if not is_instance_valid(_scroll):
		return
	_scroll.custom_minimum_size = Vector2.ZERO
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.scroll_vertical = 0
	if is_instance_valid(_vbox):
		_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_vbox.size_flags_vertical = Control.SIZE_SHRINK_BEGIN


func _column_width() -> float:
	var usable := maxf(320.0, _root.size.x - COLUMN_GAP - 24.0)
	return usable * 0.5


func _visible_row_count(column: VBoxContainer) -> int:
	var count := 0
	if column == null:
		return 1
	for child in column.get_children():
		if child is Control and (child as Control).visible:
			if child.name == "PlayerOrderRing":
				count += 3
			elif child.name.ends_with("Spacer"):
				continue
			else:
				count += 1
	return maxi(count, 1)


func _row_height() -> float:
	var vp_h := _root.size.y
	var rows := maxi(_visible_row_count(_left_column), _visible_row_count(_right_column))
	return clampf(vp_h / float(rows + 2), ROW_HEIGHT_MIN, ROW_HEIGHT_MAX)


func _apply_column_sizes(column: VBoxContainer, col_w: float, row_h: float) -> void:
	if column == null:
		return
	var label_font := int(clampf(row_h * 0.38, 11.0, 18.0))
	var btn_h := clampf(_root.size.y * ACTION_BTN_HEIGHT_FRAC, ROW_HEIGHT_MIN, ROW_HEIGHT_MAX + 8.0)
	for child in column.get_children():
		if not (child is Control):
			continue
		var control := child as Control
		if not control.visible:
			continue
		if control is Label:
			control.add_theme_font_size_override("font_size", label_font)
		elif control is Button:
			control.custom_minimum_size = Vector2(col_w * 0.88, btn_h)
			control.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			control.add_theme_font_size_override("font_size", int(clampf(btn_h * 0.32, 12.0, 20.0)))
		elif control.name == "VoteChoiceRow":
			if control is HBoxContainer:
				_apply_vote_choice_row(control as HBoxContainer, col_w, row_h)
		elif control is HBoxContainer and control.name.ends_with("PickRow"):
			_apply_pick_row(control as HBoxContainer, col_w, row_h, label_font)
		elif control.name == "HybridTeamSection":
			if not (control is VBoxContainer):
				continue
			for sub in control.get_children():
				if sub is Label:
					(sub as Label).add_theme_font_size_override("font_size", label_font)


func _apply_vote_choice_row(row: HBoxContainer, col_w: float, row_h: float) -> void:
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var thumb := clampf(row_h * 1.35, 52.0, 72.0)
	for child in row.get_children():
		if child is Control:
			(child as Control).custom_minimum_size = Vector2(thumb, thumb)


func _apply_pick_row(row: HBoxContainer, col_w: float, row_h: float, label_font: int) -> void:
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var visible_controls: Array = []
	for child in row.get_children():
		if child is Control and (child as Control).visible:
			visible_controls.append(child as Control)
	if visible_controls.is_empty():
		return
	var sep := 8.0
	var bubble_w := maxf(52.0, (col_w - sep * float(visible_controls.size() - 1)) / float(visible_controls.size()))
	var bubble_h := clampf(maxf(row_h * 2.0, bubble_w * 1.05), 56.0, 88.0)
	for bubble in visible_controls:
		if bubble.has_method("apply_viewport_size"):
			bubble.call("apply_viewport_size", bubble_w, bubble_h)
		else:
			bubble.custom_minimum_size = Vector2(bubble_w, bubble_h)


func _clamp_player_order_ring(col_w: float) -> void:
	var ring := _ui_node("PlayerOrderRing") as Control
	if ring == null or not ring.visible:
		return
	var max_dim_frac := RING_VIEWPORT_HEIGHT_FRAC
	if _three_column_mode:
		max_dim_frac = 0.58
	var max_dim := minf(col_w * 0.96, _root.size.y * max_dim_frac)
	var natural := ring.custom_minimum_size
	if natural.x < 1.0:
		natural = ring.size
	if natural.x < 1.0:
		return
	if natural.x <= max_dim:
		ring.scale = Vector2.ONE
		return
	var s := max_dim / natural.x
	ring.scale = Vector2(s, s)
	ring.custom_minimum_size = Vector2(max_dim, max_dim)
	ring.size = ring.custom_minimum_size


func _clamp_round_activity_chart(col_w: float, label_font: int = 0, viewport_h: float = 0.0) -> void:
	var chart := _ui_node("RoundActivityChart")
	if chart == null or not chart.visible:
		return
	if chart.has_method("apply_column_layout"):
		chart.call("apply_column_layout", col_w, label_font, viewport_h)
		return
	var scroll := chart.get_node_or_null("VBox/Scroll") as ScrollContainer
	if scroll != null:
		var grid := scroll.get_node_or_null("Grid") as Control
		var grid_h := grid.custom_minimum_size.y if grid != null else 0.0
		scroll.custom_minimum_size = Vector2(col_w * 0.98, grid_h)
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
