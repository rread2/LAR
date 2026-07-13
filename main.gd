extends Control

enum LobbyState { NORMAL, HOSTING, CLIENT }

@onready var host_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/HostButton
@onready var title_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/TitleLabel
@onready var start_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/StartButton
@onready var party_start_bottom_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/PartyStartBottomSpacer
@onready var party_start_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/PartyStartButton
@onready var join_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/JoinButton
@onready var join_mode_choice_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/JoinModeChoiceRow
@onready var join_code_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/JoinCodeLabel
@onready var join_code_edit: LineEdit = $CenterContainer/ScrollContainer/VBoxContainer/JoinCodeEdit
@onready var players_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/PlayersLabel
@onready var mission_record_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionRecordLabel
@onready var player_list: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/PlayerList
@onready var player_list_bottom_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/PlayerListBottomSpacer
@onready var status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/StatusLabel
@onready var connection_log_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/ConnectionLogLabel
@onready var connection_log_scroll: ScrollContainer = $CenterContainer/ScrollContainer/VBoxContainer/ConnectionLogScroll
@onready var connection_log_text: TextEdit = $CenterContainer/ScrollContainer/VBoxContainer/ConnectionLogScroll/ConnectionLogText
@onready var connection_log_copy_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/ConnectionLogCopyButton
@onready var connection_log_copy_menu_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/ConnectionLogCopyMenuButton
@onready var connection_log_copy_host_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/ConnectionLogCopyHostButton
@onready var name_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/NameLabel
@onready var name_edit: LineEdit = $CenterContainer/ScrollContainer/VBoxContainer/NameEdit
@onready var game_mode_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/GameModeLabel
@onready var game_mode_choice_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/GameModeChoiceRow
@onready var difficulty_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/DifficultyLabel
@onready var difficulty_choice_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/DifficultyChoiceRow
@onready var coop_victory_points_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/CoopVictoryPointsLabel
@onready var coop_victory_points_choice_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/CoopVictoryPointsChoiceRow
@onready var skill_level_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/SkillLevelLabel
@onready var skill_level_choice_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/SkillLevelChoiceRow
@onready var control_scheme_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/ControlSchemeLabel
@onready var control_scheme_choice_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/ControlSchemeChoiceRow
@onready var mission_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionLabel
@onready var mission_choice_row: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/MissionChoiceRow
@onready var briefcase_carrier_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/BriefcaseCarrierLabel
@onready var briefcase_carrier_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/BriefcaseCarrierPickRow
@onready var briefcase_difficulty_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/BriefcaseDifficultySpacer
@onready var role_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/RoleLabel
@onready var role_choice_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/RoleChoiceRow
@onready var full_game_status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/FullGameStatusLabel
@onready var full_game_status_choice_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/FullGameStatusChoiceRow
@onready var color_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/ColorLabel
@onready var color_pick_rows: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/ColorPickRows
@onready var lobby_scroll: ScrollContainer = $CenterContainer/ScrollContainer
@onready var lobby_vbox: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer
@onready var lobby_session_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/LobbySessionRow
@onready var lobby_left_column: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/LobbySessionRow/LobbyLeftColumn
@onready var lobby_right_column: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/LobbySessionRow/LobbyRightColumn
@onready var lobby_session_start_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/LobbySessionStartSpacer
@onready var lobby_session_bottom_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/LobbySessionBottomSpacer
@onready var initial_layout_top_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/InitialLayoutTopSpacer
@onready var join_menu_host_top_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/JoinMenuHostTopSpacer
@onready var join_menu_join_section_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/JoinMenuJoinSectionSpacer
@onready var initial_layout_bottom_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/InitialLayoutBottomSpacer
@onready var join_menu_bottom_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/JoinMenuBottomSpacer
@onready var host_name_section_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/HostNameSectionSpacer

var _last_lobby_sig: int = -1
var _lobby_live_timer: Timer
var _lobby_state: LobbyState = LobbyState.NORMAL
var _suppress_name_edit_events: bool = false
var _name_edit_default_cleared: bool = false
var _connection_log_lines: PackedStringArray = PackedStringArray()
const MAX_CONNECTION_LOG_LINES := 200
const ROLE_OPTIONS: PackedStringArray = [
	"Human - Active",
	"Human - Support",
	"Hybrid - Active",
	"Hybrid - Support"
]
const FULL_GAME_STATUS_OPTIONS: PackedStringArray = [
	"Human",
	"Hybrid"
]
const LOBBY_SELECTED_YELLOW := Color(1.0, 0.9, 0.15, 1.0)
const SINGLE_MISSION_MAX_ID := 3
const MISSION_CHOICE_LABELS: PackedStringArray = [
	"Mission 1 (one player to finish)",
	"Mission 2 (briefcase to finish)",
	"Mission 3 (briefcase + two Active to finish)",
]
const JOIN_MENU_BTN_WIDTH_FRAC := 0.32
const JOIN_MENU_BTN_HEIGHT_FRAC := 0.12
const JOIN_MENU_CODE_WIDTH_FRAC := 0.32
const JOIN_MENU_CODE_HEIGHT_FRAC := 0.10
const JOIN_MENU_MODE_BTN_WIDTH_FRAC := 0.16
const JOIN_MENU_MODE_BTN_HEIGHT_FRAC := 0.10
const JOIN_MENU_MIN_TOP_PAD_FRAC := 0.04
const JOIN_MENU_MIN_HOST_TOP_PAD_FRAC := 0.025
const JOIN_MENU_JOIN_SECTION_PAD_FRAC := 0.035
const JOIN_MENU_MIN_BOTTOM_PAD_FRAC := 0.04
const HOSTING_LOBBY_SCROLL_MIN_SIZE := Vector2(840.0, 680.0)
const SESSION_LOBBY_TOP_PAD_FRAC := 0.075
const SESSION_LOBBY_BOTTOM_PAD_FRAC := 0.065
const SESSION_LOBBY_FOOTER_FRAC := 0.14
const SESSION_LOBBY_START_PAD_FRAC := 0.03
const SESSION_LOBBY_JOIN_CODE_FRAC := 0.045
const SESSION_LOBBY_START_BTN_WIDTH_FRAC := 0.34
const SESSION_LOBBY_ROW_HEIGHT_MIN := 30.0
const SESSION_LOBBY_ROW_HEIGHT_MAX := 48.0
const SESSION_LOBBY_COLUMN_GAP := 20.0
const SESSION_LOBBY_CONTROL_SEPARATION := 4
const LOBBY_PLAYER_NAME_MAX_LEN := 12
const LOBBY_SESSION_LEFT_NODES := [
	"GameModeLabel",
	"GameModeChoiceRow",
	"MissionLabel",
	"MissionChoiceRow",
	"BriefcaseCarrierLabel",
	"BriefcaseCarrierPickRow",
	"BriefcaseDifficultySpacer",
	"DifficultyLabel",
	"DifficultyChoiceRow",
	"CoopVictoryPointsLabel",
	"CoopVictoryPointsChoiceRow",
]
const LOBBY_SESSION_RIGHT_NODES := [
	"HostNameSectionSpacer",
	"NameLabel",
	"NameEdit",
	"ControlSchemeLabel",
	"ControlSchemeChoiceRow",
	"SkillLevelLabel",
	"SkillLevelChoiceRow",
	"RoleLabel",
	"RoleChoiceRow",
	"ColorLabel",
	"ColorPickRows",
	"PlayersLabel",
	"MissionRecordLabel",
	"PlayerList",
	"PlayerListBottomSpacer",
]
const LOBBY_SESSION_CLIENT_NODES := [
	"NameLabel",
	"NameEdit",
	"ControlSchemeLabel",
	"ControlSchemeChoiceRow",
	"SkillLevelLabel",
	"SkillLevelChoiceRow",
	"RoleLabel",
	"RoleChoiceRow",
	"ColorLabel",
	"ColorPickRows",
]
const LOBBY_SESSION_FOOTER_NODES := ["StartButton", "PartyStartButton"]
const HOST_START_WAIT_MESSAGE := "Wait for all players to join before starting the game."
var _lobby_vbox_child_order: PackedStringArray = PackedStringArray()


func _ready() -> void:
	LobbyUiStyle.apply_fonts(self)
	_apply_join_code_label_style()
	_lobby_live_timer = Timer.new()
	_lobby_live_timer.wait_time = 0.12
	_lobby_live_timer.timeout.connect(_on_lobby_live_poll)
	add_child(_lobby_live_timer)

	host_button.pressed.connect(_on_host_pressed)
	start_button.pressed.connect(_on_start_pressed)
	party_start_button.pressed.connect(_on_party_start_pressed)
	join_button.pressed.connect(_on_join_pressed)
	name_edit.text_submitted.connect(_on_name_submitted)
	name_edit.focus_entered.connect(_on_name_focus_entered)
	name_edit.web_overlay_opening.connect(_on_name_focus_entered)
	name_edit.focus_exited.connect(_on_name_focus_exited)
	name_edit.text_changed.connect(_on_name_changed)
	join_code_edit.force_uppercase = true
	game_mode_choice_row.choice_selected.connect(_on_game_mode_selected)
	difficulty_choice_row.choice_selected.connect(_on_difficulty_selected)
	if is_instance_valid(coop_victory_points_choice_row):
		coop_victory_points_choice_row.choice_selected.connect(_on_coop_victory_points_selected)
	skill_level_choice_row.choice_selected.connect(_on_skill_level_selected)
	control_scheme_choice_row.choice_selected.connect(_on_control_scheme_selected)
	mission_choice_row.choice_selected.connect(_on_mission_selected)
	briefcase_carrier_pick_row.player_selected.connect(_on_briefcase_carrier_selected)
	role_choice_row.choice_selected.connect(_on_role_selected)
	color_pick_rows.color_selected.connect(_on_color_selected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	Lobby.server_disconnected.connect(_on_server_disconnected)
	Lobby.lobby_players_updated.connect(_on_lobby_players_updated)
	Lobby.game_mode_updated.connect(_on_game_mode_updated)
	Lobby.lobby_difficulty_updated.connect(_on_lobby_difficulty_updated)
	Lobby.coop_starting_level_updated.connect(_on_coop_starting_level_updated)
	Lobby.coop_victory_points_to_win_updated.connect(_on_coop_victory_points_to_win_updated)
	Lobby.mission_selection_updated.connect(_on_mission_selection_updated)
	Lobby.mission_results_updated.connect(_on_mission_results_updated)
	Lobby.webrtc_host_ready.connect(_on_webrtc_host_ready)
	Lobby.webrtc_client_join_ready.connect(_on_webrtc_client_join_ready)
	Lobby.webrtc_connection_failed.connect(_on_webrtc_connection_failed)
	Lobby.webrtc_debug_log.connect(_on_webrtc_debug_log)
	if is_instance_valid(connection_log_copy_button):
		connection_log_copy_button.pressed.connect(_on_connection_log_copy_pressed)
	if is_instance_valid(connection_log_copy_menu_button):
		connection_log_copy_menu_button.pressed.connect(_on_connection_log_copy_pressed)
	if is_instance_valid(connection_log_copy_host_button):
		connection_log_copy_host_button.pressed.connect(_on_connection_log_copy_pressed)
	_setup_role_option()
	_setup_game_mode_option()
	_setup_mission_option()
	_setup_difficulty_option()
	_setup_coop_victory_points_option()
	_setup_skill_level_option()
	_setup_control_scheme_option()
	_setup_join_mode_option()
	_refresh_color_options()
	_set_name_edit_text_safely(str(Lobby.player_info.get("name", "Player")))
	if Lobby.restore_start_lobby_on_next_main_load:
		Lobby.restore_start_lobby_on_next_main_load = false
		_restore_or_set_initial_lobby_state()
	elif Lobby.show_round_lobby_on_next_main_load:
		Lobby.show_round_lobby_on_next_main_load = false
		_restore_or_set_initial_lobby_state()
	else:
		_set_lobby_state(LobbyState.NORMAL)
	_update_webrtc_availability()
	MusicManager.on_local_control_scheme_changed()
	MusicManager.sync_unlock_prompt()
	resized.connect(_on_main_resized)
	if is_instance_valid(lobby_scroll):
		lobby_scroll.resized.connect(_on_main_resized)
	_capture_lobby_vbox_child_order()
	if is_instance_valid(name_edit):
		name_edit.max_length = LOBBY_PLAYER_NAME_MAX_LEN


func _capture_lobby_vbox_child_order() -> void:
	if not is_instance_valid(lobby_vbox):
		return
	_lobby_vbox_child_order.clear()
	for child in lobby_vbox.get_children():
		_lobby_vbox_child_order.append(child.name)


func _on_main_resized() -> void:
	_sync_join_menu_viewport_layout()
	if _lobby_state == LobbyState.HOSTING or _lobby_state == LobbyState.CLIENT:
		_sync_session_lobby_viewport_layout()


func get_lobby_scroll_edge_padding_y() -> float:
	if _lobby_state == LobbyState.NORMAL:
		return 0.0
	if _lobby_state == LobbyState.HOSTING or _lobby_state == LobbyState.CLIENT:
		return 0.0
	return LobbyUiStyle.scroll_edge_padding()


func _unhandled_input(event: InputEvent) -> void:
	MusicManager.try_unlock_from_mobile_input(event)


func _apply_join_code_label_style() -> void:
	if not is_instance_valid(join_code_label):
		return
	var base_size: int = join_code_label.get_theme_font_size("font_size")
	if base_size <= 0:
		base_size = LobbyUiStyle.scaled_font_size()
	join_code_label.add_theme_font_size_override("font_size", int(roundi(float(base_size) * 1.2)))


func _scroll_lobby_to_top() -> void:
	if is_instance_valid(lobby_scroll):
		lobby_scroll.scroll_vertical = 0


func _update_webrtc_availability() -> void:
	var available := WebRtcConfig.is_webrtc_available()
	var key_ok := WebRtcConfig.is_api_key_configured()
	host_button.disabled = not available or not key_ok
	join_button.disabled = not available or not key_ok
	if not available:
		status_label.text = (
			"WebRTC unavailable. Install webrtc-native (Windows editor) or use the Web export."
		)
	elif not key_ok:
		status_label.text = "Set your API key in network/webrtc_config.gd (replace YOUR_API_KEY)."


func _on_webrtc_host_ready(join_code: String) -> void:
	if is_instance_valid(join_code_label):
		join_code_label.text = "Join Code: %s" % join_code
		join_code_label.visible = true
	status_label.text = HOST_START_WAIT_MESSAGE
	if _lobby_state == LobbyState.HOSTING:
		call_deferred("_layout_session_lobby_footer")
		call_deferred("_sync_session_lobby_viewport_layout")
	_scroll_lobby_to_top()


func _on_webrtc_client_join_ready() -> void:
	_on_client_join_ui_ready()


func _on_webrtc_connection_failed(reason: String) -> void:
	status_label.text = "Connection failed: %s" % reason
	_append_connection_log("FAILED: %s" % reason)
	_set_connection_log_visible(true)
	_set_lobby_state(LobbyState.NORMAL)
	_update_webrtc_availability()


func _set_connection_log_visible(visible: bool) -> void:
	if is_instance_valid(connection_log_label):
		connection_log_label.visible = visible
	if is_instance_valid(connection_log_scroll):
		connection_log_scroll.visible = visible
	if is_instance_valid(connection_log_copy_button):
		connection_log_copy_button.visible = visible
	_refresh_connection_log_copy_button()
	_refresh_connection_log_menu_copy_buttons()
	if _lobby_state == LobbyState.NORMAL:
		call_deferred("_sync_join_menu_viewport_layout")


func _refresh_connection_log_menu_copy_buttons() -> void:
	if is_instance_valid(connection_log_copy_menu_button):
		connection_log_copy_menu_button.visible = _lobby_state == LobbyState.NORMAL
	if is_instance_valid(connection_log_copy_host_button):
		connection_log_copy_host_button.visible = (
			_lobby_state == LobbyState.HOSTING or _lobby_state == LobbyState.CLIENT
		)


func _refresh_connection_log_copy_button() -> void:
	var disabled := _connection_log_lines.is_empty()
	if is_instance_valid(connection_log_copy_button):
		connection_log_copy_button.disabled = disabled
	if is_instance_valid(connection_log_copy_menu_button):
		connection_log_copy_menu_button.disabled = disabled
	if is_instance_valid(connection_log_copy_host_button):
		connection_log_copy_host_button.disabled = disabled


func _clear_connection_log() -> void:
	_connection_log_lines = PackedStringArray()
	if is_instance_valid(connection_log_text):
		connection_log_text.text = ""
	_refresh_connection_log_copy_button()


func _connection_log_plain_text() -> String:
	if is_instance_valid(connection_log_text) and not connection_log_text.text.is_empty():
		return connection_log_text.text
	return "\n".join(_connection_log_lines)


func _copy_text_to_clipboard(text: String) -> bool:
	if text.is_empty():
		return false
	if OS.has_feature("web") and Engine.has_singleton("JavaScriptBridge"):
		var copied: Variant = JavaScriptBridge.eval(
			"window.GodotClipboard && window.GodotClipboard.copyText(%s)" % JSON.stringify(text),
			true
		)
		return copied == true
	DisplayServer.clipboard_set(text)
	return DisplayServer.clipboard_get() == text


func _on_connection_log_copy_pressed() -> void:
	var log_text := _connection_log_plain_text().strip_edges()
	if log_text.is_empty():
		status_label.text = "Nothing to copy in the connection log."
		return
	if _copy_text_to_clipboard(log_text):
		status_label.text = "Connection log copied to clipboard."
	else:
		status_label.text = "Could not copy the connection log."


func _append_connection_log(line: String) -> void:
	_connection_log_lines.append(line)
	if _connection_log_lines.size() > MAX_CONNECTION_LOG_LINES:
		_connection_log_lines = _connection_log_lines.slice(_connection_log_lines.size() - MAX_CONNECTION_LOG_LINES)
	if is_instance_valid(connection_log_text):
		connection_log_text.text = "\n".join(_connection_log_lines)
	_refresh_connection_log_copy_button()
	if _lobby_state == LobbyState.NORMAL and _connection_log_lines.size() > 0:
		_set_connection_log_visible(true)
	if _lobby_state == LobbyState.NORMAL:
		call_deferred("_sync_join_menu_viewport_layout")
	call_deferred("_scroll_connection_log_to_bottom")
	print("[Lobby] ", line)


func _scroll_connection_log_to_bottom() -> void:
	if not is_instance_valid(connection_log_text):
		return
	var line_count := connection_log_text.get_line_count()
	if line_count > 0:
		connection_log_text.set_caret_line(line_count - 1)
	if is_instance_valid(connection_log_scroll):
		var vscroll := connection_log_scroll.get_v_scroll_bar()
		if vscroll:
			vscroll.value = vscroll.max_value


func _on_webrtc_debug_log(line: String) -> void:
	_append_connection_log(line)


func _set_lobby_state(state: LobbyState) -> void:
	_lobby_state = state
	match state:
		LobbyState.NORMAL:
			_last_lobby_sig = -1
			if _lobby_live_timer:
				_lobby_live_timer.stop()
			_set_connection_log_visible(_connection_log_lines.size() > 0)
			if is_instance_valid(title_label):
				title_label.visible = false
			host_button.visible = true
			start_button.visible = false
			join_button.visible = true
			join_code_edit.visible = true
			join_mode_choice_row.visible = true
			if is_instance_valid(join_code_label):
				join_code_label.visible = false
			players_label.visible = false
			player_list.visible = false
			_set_player_list_bottom_spacer_visible(false)
			name_label.visible = false
			name_edit.visible = false
			game_mode_label.visible = false
			game_mode_choice_row.visible = false
			difficulty_label.visible = false
			difficulty_choice_row.visible = false
			_apply_coop_victory_points_ui(Lobby.GAME_MODE_FULL_GAME)
			skill_level_label.visible = false
			skill_level_choice_row.visible = false
			control_scheme_label.visible = false
			control_scheme_choice_row.visible = false
			mission_label.visible = false
			mission_choice_row.visible = false
			briefcase_carrier_label.visible = false
			briefcase_carrier_pick_row.visible = false
			if is_instance_valid(briefcase_difficulty_spacer):
				briefcase_difficulty_spacer.visible = false
			role_label.visible = false
			role_choice_row.visible = false
			full_game_status_label.visible = false
			full_game_status_choice_row.visible = false
			color_label.visible = false
			color_pick_rows.visible = false
			if is_instance_valid(player_list):
				for child in player_list.get_children():
					child.queue_free()
		LobbyState.HOSTING:
			_last_lobby_sig = -1
			if _lobby_live_timer:
				_lobby_live_timer.start()
			_set_connection_log_visible(false)
			if is_instance_valid(title_label):
				title_label.visible = false
			host_button.visible = false
			start_button.visible = true
			_update_start_button_text()
			join_button.visible = false
			join_code_edit.visible = false
			join_mode_choice_row.visible = false
			if is_instance_valid(join_code_label):
				join_code_label.visible = true
			players_label.visible = false
			player_list.visible = false
			_set_player_list_bottom_spacer_visible(false)
			game_mode_label.visible = true
			game_mode_choice_row.visible = true
			difficulty_label.visible = true
			difficulty_choice_row.visible = true
			_apply_coop_victory_points_ui(Lobby.game_mode)
			_apply_host_profile_section_visibility()
			_sync_game_mode_from_lobby()
			_apply_host_game_mode_ui()
			if not Lobby.party_lobby_mode:
				_sync_skill_level_from_player_info()
				_sync_control_scheme_from_player_info()
			_update_role_ui_visibility()
			_update_full_game_status_ui_visibility()
			_refresh_lobby_lists_and_colors()
			_scroll_lobby_to_top()
		LobbyState.CLIENT:
			_last_lobby_sig = -1
			if _lobby_live_timer:
				_lobby_live_timer.start()
			_set_connection_log_visible(false)
			if is_instance_valid(title_label):
				title_label.visible = false
			host_button.visible = false
			start_button.visible = false
			join_button.visible = false
			join_code_edit.visible = false
			join_mode_choice_row.visible = false
			if is_instance_valid(join_code_label):
				join_code_label.visible = false
			players_label.visible = false
			player_list.visible = false
			_set_player_list_bottom_spacer_visible(false)
			if Lobby.is_local_party_first_client():
				_apply_party_first_client_session_visibility()
			else:
				name_label.visible = true
				name_edit.visible = true
				game_mode_label.visible = false
				game_mode_choice_row.visible = false
				difficulty_label.visible = false
				difficulty_choice_row.visible = false
				_apply_coop_victory_points_ui(Lobby.GAME_MODE_FULL_GAME)
				skill_level_label.visible = true
				skill_level_choice_row.visible = true
				control_scheme_label.visible = true
				control_scheme_choice_row.visible = true
				mission_label.visible = false
				mission_choice_row.visible = false
				briefcase_carrier_label.visible = false
				briefcase_carrier_pick_row.visible = false
				if is_instance_valid(briefcase_difficulty_spacer):
					briefcase_difficulty_spacer.visible = false
				if is_instance_valid(host_name_section_spacer):
					host_name_section_spacer.visible = false
				_sync_skill_level_from_player_info()
				_sync_control_scheme_from_player_info()
				_update_role_ui_visibility()
				_update_full_game_status_ui_visibility()
				color_label.visible = true
				color_pick_rows.visible = true
				status_label.text = "Connected. Waiting for host to start."
			_refresh_lobby_lists_and_colors()
	_update_color_lobby_hint()
	_update_mission_record_label()
	_update_party_start_button_visibility()
	_refresh_connection_log_menu_copy_buttons()
	_update_initial_vertical_layout(state)
	if state == LobbyState.NORMAL:
		call_deferred("_sync_join_menu_viewport_layout")
		_apply_lobby_two_column_layout(false)
	else:
		_configure_join_menu_scroll(false)
		if state == LobbyState.HOSTING or state == LobbyState.CLIENT:
			_configure_session_lobby_scroll()
			if _uses_session_two_column_layout():
				_apply_lobby_two_column_layout(true)
			else:
				_apply_lobby_client_single_column_layout()
			call_deferred("_sync_session_lobby_viewport_layout")
		else:
			_apply_lobby_two_column_layout(false)


func _set_player_list_bottom_spacer_visible(visible: bool) -> void:
	if not is_instance_valid(player_list_bottom_spacer):
		return
	player_list_bottom_spacer.visible = visible
	if visible:
		var gap := LobbyUiStyle.scroll_edge_padding()
		player_list_bottom_spacer.custom_minimum_size = Vector2(0.0, gap)
	else:
		player_list_bottom_spacer.custom_minimum_size = Vector2.ZERO


func _update_initial_vertical_layout(state: LobbyState) -> void:
	if not is_instance_valid(lobby_vbox):
		return
	var center_initial: bool = state == LobbyState.NORMAL
	var pad_session: bool = state == LobbyState.HOSTING or state == LobbyState.CLIENT
	if is_instance_valid(initial_layout_top_spacer):
		initial_layout_top_spacer.visible = center_initial or pad_session
		if not center_initial and not pad_session:
			initial_layout_top_spacer.custom_minimum_size = Vector2.ZERO
	if is_instance_valid(initial_layout_bottom_spacer):
		initial_layout_bottom_spacer.visible = center_initial
	if is_instance_valid(join_menu_host_top_spacer):
		join_menu_host_top_spacer.visible = center_initial
	if is_instance_valid(join_menu_join_section_spacer):
		join_menu_join_section_spacer.visible = center_initial
	if is_instance_valid(join_menu_bottom_spacer):
		join_menu_bottom_spacer.visible = center_initial
	if center_initial:
		call_deferred("_sync_join_menu_viewport_layout")
	elif not pad_session:
		if is_instance_valid(initial_layout_bottom_spacer):
			initial_layout_bottom_spacer.custom_minimum_size = Vector2.ZERO
		if is_instance_valid(join_menu_host_top_spacer):
			join_menu_host_top_spacer.custom_minimum_size = Vector2.ZERO
		if is_instance_valid(join_menu_join_section_spacer):
			join_menu_join_section_spacer.custom_minimum_size = Vector2.ZERO
		if is_instance_valid(join_menu_bottom_spacer):
			join_menu_bottom_spacer.custom_minimum_size = Vector2.ZERO


func _visible_control_height(control: Control) -> float:
	if not is_instance_valid(control) or not control.visible:
		return 0.0
	var min_size := control.get_combined_minimum_size()
	if min_size.y > 0.0:
		return min_size.y
	return control.size.y


func _sum_visible_heights(controls: Array) -> float:
	var total := 0.0
	var sep := float(lobby_vbox.get_theme_constant("separation"))
	var added := false
	for item in controls:
		var control := item as Control
		var h := _visible_control_height(control)
		if h <= 0.0:
			continue
		if added:
			total += sep
		total += h
		added = true
	return total


func _measure_initial_menu_height() -> float:
	return _sum_visible_heights([
		host_button,
		join_mode_choice_row,
		join_menu_join_section_spacer,
		join_code_edit,
		join_button,
		connection_log_copy_menu_button,
	])


func _measure_initial_tail_height() -> float:
	return _sum_visible_heights([
		status_label,
		connection_log_label,
		connection_log_scroll,
		connection_log_copy_button,
	])


func _sync_join_menu_viewport_layout() -> void:
	if _lobby_state != LobbyState.NORMAL:
		_configure_join_menu_scroll(false)
		return
	if not is_instance_valid(lobby_scroll):
		return
	var window_size := size
	if window_size.y < 1.0:
		return
	_configure_join_menu_scroll(true)
	var btn_w: float = window_size.x * JOIN_MENU_BTN_WIDTH_FRAC
	var btn_h: float = window_size.y * JOIN_MENU_BTN_HEIGHT_FRAC
	var code_w: float = window_size.x * JOIN_MENU_CODE_WIDTH_FRAC
	var code_h: float = window_size.y * JOIN_MENU_CODE_HEIGHT_FRAC
	_apply_join_menu_viewport_control(host_button, btn_w, btn_h)
	_apply_join_menu_viewport_control(join_button, btn_w, btn_h)
	_apply_join_menu_viewport_control(join_code_edit, code_w, code_h)
	_apply_join_mode_viewport_controls(window_size)
	if is_instance_valid(connection_log_copy_menu_button) and connection_log_copy_menu_button.visible:
		_apply_join_menu_viewport_control(connection_log_copy_menu_button, btn_w, btn_h * 0.66)
	_sync_join_menu_vertical_spacers()
	_position_join_menu_copy_button()


func _configure_join_menu_scroll(join_menu: bool) -> void:
	if not is_instance_valid(lobby_scroll):
		return
	if join_menu:
		lobby_scroll.custom_minimum_size = Vector2.ZERO
		lobby_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		lobby_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lobby_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		lobby_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		lobby_scroll.scroll_vertical = 0
		if is_instance_valid(lobby_vbox):
			lobby_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lobby_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var margin_root := lobby_scroll.get_node_or_null("LobbyScrollMargin")
		if margin_root is MarginContainer:
			(margin_root as MarginContainer).size_flags_horizontal = Control.SIZE_EXPAND_FILL
			(margin_root as MarginContainer).size_flags_vertical = Control.SIZE_EXPAND_FILL
	elif _lobby_state == LobbyState.HOSTING or _lobby_state == LobbyState.CLIENT:
		_configure_session_lobby_scroll()
	else:
		lobby_scroll.custom_minimum_size = HOSTING_LOBBY_SCROLL_MIN_SIZE
		lobby_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_set_join_menu_scroll_margins(join_menu)


func _configure_session_lobby_scroll() -> void:
	if not is_instance_valid(lobby_scroll):
		return
	lobby_scroll.custom_minimum_size = Vector2.ZERO
	lobby_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lobby_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lobby_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lobby_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lobby_scroll.scroll_vertical = 0
	_set_join_menu_scroll_margins(false)
	if is_instance_valid(lobby_vbox):
		lobby_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lobby_vbox.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var margin_root := lobby_scroll.get_node_or_null("LobbyScrollMargin")
	if margin_root is MarginContainer:
		(margin_root as MarginContainer).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		(margin_root as MarginContainer).size_flags_vertical = Control.SIZE_EXPAND_FILL


func _lobby_ui_node(node_name: String) -> Control:
	if not is_instance_valid(lobby_vbox):
		return null
	var node: Node = lobby_vbox.get_node_or_null(node_name)
	if node == null and is_instance_valid(lobby_left_column):
		node = lobby_left_column.get_node_or_null(node_name)
	if node == null and is_instance_valid(lobby_right_column):
		node = lobby_right_column.get_node_or_null(node_name)
	return node as Control


func _reparent_lobby_nodes_to_column(node_names: PackedStringArray, column: VBoxContainer) -> void:
	if not is_instance_valid(column):
		return
	for node_name in node_names:
		var control := _lobby_ui_node(node_name)
		if control == null or control.get_parent() == column:
			continue
		if control.get_parent() != null:
			control.get_parent().remove_child(control)
		column.add_child(control)
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _restore_lobby_vbox_flat_layout() -> void:
	if not is_instance_valid(lobby_vbox) or _lobby_vbox_child_order.is_empty():
		return
	for node_name in _lobby_vbox_child_order:
		var node := _lobby_ui_node(node_name)
		if node == null:
			continue
		if node.get_parent() != lobby_vbox:
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			lobby_vbox.add_child(node)
	for i in range(_lobby_vbox_child_order.size()):
		var node := lobby_vbox.get_node_or_null(_lobby_vbox_child_order[i])
		if node != null:
			lobby_vbox.move_child(node, i)
	if is_instance_valid(lobby_session_row):
		lobby_session_row.visible = false
	if is_instance_valid(lobby_session_start_spacer):
		lobby_session_start_spacer.visible = false
		lobby_session_start_spacer.custom_minimum_size = Vector2.ZERO


func _apply_lobby_two_column_layout(use_columns: bool) -> void:
	if not is_instance_valid(lobby_session_row):
		return
	if not use_columns:
		if is_instance_valid(lobby_session_bottom_spacer):
			lobby_session_bottom_spacer.visible = false
			lobby_session_bottom_spacer.custom_minimum_size = Vector2.ZERO
		_restore_lobby_vbox_flat_layout()
		_refresh_lobby_scroll_layout()
		return
	lobby_session_row.visible = true
	lobby_session_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lobby_session_row.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	if is_instance_valid(lobby_vbox):
		lobby_vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	if is_instance_valid(lobby_left_column):
		lobby_left_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lobby_left_column.size_flags_stretch_ratio = 1.0
	if is_instance_valid(lobby_right_column):
		lobby_right_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lobby_right_column.size_flags_stretch_ratio = 1.0
	_reparent_lobby_nodes_to_column(LOBBY_SESSION_LEFT_NODES, lobby_left_column)
	_reparent_lobby_nodes_to_column(LOBBY_SESSION_RIGHT_NODES, lobby_right_column)
	var anchor_idx := 0
	if is_instance_valid(join_code_label):
		anchor_idx = join_code_label.get_index() + 1
	elif is_instance_valid(title_label):
		anchor_idx = title_label.get_index() + 1
	lobby_vbox.move_child(lobby_session_row, mini(anchor_idx, lobby_vbox.get_child_count() - 1))
	_layout_session_lobby_footer()
	_sync_session_lobby_viewport_layout()
	_refresh_lobby_scroll_layout()


func _apply_lobby_client_single_column_layout() -> void:
	if not is_instance_valid(lobby_vbox):
		return
	if is_instance_valid(lobby_session_row):
		lobby_session_row.visible = false
	if is_instance_valid(lobby_session_bottom_spacer):
		lobby_session_bottom_spacer.visible = true
	lobby_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	for node_name in LOBBY_SESSION_CLIENT_NODES:
		var control := _lobby_ui_node(node_name)
		if control == null:
			continue
		if control.get_parent() != lobby_vbox:
			if control.get_parent() != null:
				control.get_parent().remove_child(control)
			lobby_vbox.add_child(control)
		control.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var insert_idx := 0
	if is_instance_valid(initial_layout_top_spacer) and initial_layout_top_spacer.visible:
		insert_idx = initial_layout_top_spacer.get_index() + 1
	for node_name in LOBBY_SESSION_CLIENT_NODES:
		var control := _lobby_ui_node(node_name)
		if control == null or control.get_parent() != lobby_vbox or not control.visible:
			continue
		lobby_vbox.move_child(control, insert_idx)
		insert_idx += 1
	_layout_session_lobby_footer()
	_refresh_lobby_scroll_layout()


func _layout_session_lobby_footer() -> void:
	if not is_instance_valid(lobby_vbox) or not is_instance_valid(lobby_session_row):
		return
	for node_name in LOBBY_SESSION_FOOTER_NODES:
		var control := _lobby_ui_node(node_name)
		if control == null:
			continue
		if control.get_parent() != lobby_vbox:
			if control.get_parent() != null:
				control.get_parent().remove_child(control)
			lobby_vbox.add_child(control)
		control.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var show_footer := (
		(is_instance_valid(start_button) and start_button.visible)
		or (is_instance_valid(party_start_button) and party_start_button.visible)
	)
	var insert_idx := _session_lobby_footer_insert_index()
	if is_instance_valid(lobby_session_start_spacer):
		lobby_session_start_spacer.visible = show_footer
		if lobby_session_start_spacer.get_parent() != lobby_vbox:
			if lobby_session_start_spacer.get_parent() != null:
				lobby_session_start_spacer.get_parent().remove_child(lobby_session_start_spacer)
			lobby_vbox.add_child(lobby_session_start_spacer)
		if show_footer:
			lobby_vbox.move_child(lobby_session_start_spacer, insert_idx)
			insert_idx += 1
		else:
			lobby_session_start_spacer.custom_minimum_size = Vector2.ZERO
	insert_idx = _layout_session_lobby_status_label(show_footer, insert_idx)
	if is_instance_valid(start_button) and start_button.visible:
		lobby_vbox.move_child(start_button, insert_idx)
		insert_idx += 1
	if is_instance_valid(party_start_button) and party_start_button.visible:
		lobby_vbox.move_child(party_start_button, insert_idx)
		insert_idx += 1
	if is_instance_valid(connection_log_copy_host_button) and connection_log_copy_host_button.visible:
		if connection_log_copy_host_button.get_parent() != lobby_vbox:
			if connection_log_copy_host_button.get_parent() != null:
				connection_log_copy_host_button.get_parent().remove_child(connection_log_copy_host_button)
			lobby_vbox.add_child(connection_log_copy_host_button)
		connection_log_copy_host_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		lobby_vbox.move_child(connection_log_copy_host_button, insert_idx)
		insert_idx += 1
	if is_instance_valid(lobby_session_bottom_spacer):
		var is_session := (
			_lobby_state == LobbyState.HOSTING or _lobby_state == LobbyState.CLIENT
		)
		lobby_session_bottom_spacer.visible = is_session
		if lobby_session_bottom_spacer.get_parent() != lobby_vbox:
			if lobby_session_bottom_spacer.get_parent() != null:
				lobby_session_bottom_spacer.get_parent().remove_child(lobby_session_bottom_spacer)
			lobby_vbox.add_child(lobby_session_bottom_spacer)
		if is_session:
			lobby_vbox.move_child(lobby_session_bottom_spacer, insert_idx)
		else:
			lobby_session_bottom_spacer.custom_minimum_size = Vector2.ZERO


func _layout_session_lobby_status_label(show_start_footer: bool, insert_idx: int) -> int:
	if not is_instance_valid(lobby_vbox):
		return insert_idx
	if not is_instance_valid(status_label):
		return insert_idx
	var is_session := (
		_lobby_state == LobbyState.HOSTING or _lobby_state == LobbyState.CLIENT
	)
	if not is_session:
		return insert_idx
	if status_label.get_parent() != lobby_vbox:
		if status_label.get_parent() != null:
			status_label.get_parent().remove_child(status_label)
		lobby_vbox.add_child(status_label)
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.visible = not status_label.text.is_empty()
	if show_start_footer and status_label.visible:
		lobby_vbox.move_child(status_label, insert_idx)
		return insert_idx + 1
	if status_label.visible:
		var status_idx := insert_idx
		if _lobby_state == LobbyState.CLIENT and not _uses_session_two_column_layout():
			status_idx = _session_lobby_footer_insert_index()
		elif is_instance_valid(lobby_session_row) and lobby_session_row.visible:
			status_idx = lobby_session_row.get_index() + 1
		lobby_vbox.move_child(status_label, status_idx)
	return insert_idx


func _session_lobby_footer_insert_index() -> int:
	if not is_instance_valid(lobby_vbox):
		return 0
	if _lobby_state == LobbyState.CLIENT and not _uses_session_two_column_layout():
		var idx := 0
		if is_instance_valid(initial_layout_top_spacer) and initial_layout_top_spacer.visible:
			idx = initial_layout_top_spacer.get_index() + 1
		for node_name in LOBBY_SESSION_CLIENT_NODES:
			var control := _lobby_ui_node(node_name)
			if control != null and control.visible and control.get_parent() == lobby_vbox:
				idx = control.get_index() + 1
		return idx
	if is_instance_valid(lobby_session_row) and lobby_session_row.visible:
		return lobby_session_row.get_index() + 1
	return maxi(lobby_vbox.get_child_count() - 1, 0)


func _session_lobby_has_start_footer() -> bool:
	return (
		(is_instance_valid(start_button) and start_button.visible)
		or (is_instance_valid(party_start_button) and party_start_button.visible)
	)


func _apply_session_lobby_vertical_spacers() -> void:
	var vp_h := size.y
	if vp_h < 1.0:
		return
	var top_pad := vp_h * SESSION_LOBBY_TOP_PAD_FRAC
	var bottom_pad := vp_h * SESSION_LOBBY_BOTTOM_PAD_FRAC
	if is_instance_valid(initial_layout_top_spacer) and initial_layout_top_spacer.visible:
		initial_layout_top_spacer.custom_minimum_size = Vector2(0.0, top_pad)
	if is_instance_valid(lobby_session_bottom_spacer) and lobby_session_bottom_spacer.visible:
		lobby_session_bottom_spacer.custom_minimum_size = Vector2(0.0, bottom_pad)
	var show_start := _session_lobby_has_start_footer()
	if is_instance_valid(lobby_session_start_spacer):
		lobby_session_start_spacer.visible = show_start
		if show_start:
			lobby_session_start_spacer.custom_minimum_size = Vector2(0.0, vp_h * SESSION_LOBBY_START_PAD_FRAC)
		else:
			lobby_session_start_spacer.custom_minimum_size = Vector2.ZERO


func _session_lobby_column_width() -> float:
	var usable := maxf(320.0, size.x - SESSION_LOBBY_COLUMN_GAP - 24.0)
	return usable * 0.5


func _session_lobby_visible_row_count() -> int:
	if _lobby_state == LobbyState.CLIENT and not _uses_session_two_column_layout():
		var rows := 0
		for node_name in LOBBY_SESSION_CLIENT_NODES:
			var control := _lobby_ui_node(node_name)
			if control != null and control.visible:
				rows += 1
		return maxi(rows, 1)
	var rows := 0
	if is_instance_valid(lobby_left_column):
		rows = maxi(rows, _count_visible_column_controls(lobby_left_column))
	if is_instance_valid(lobby_right_column):
		rows = maxi(rows, _count_visible_column_controls(lobby_right_column))
	return maxi(rows, 1)


func _count_visible_column_controls(column: VBoxContainer) -> int:
	var count := 0
	for child in column.get_children():
		if not (child is Control) or not (child as Control).visible:
			continue
		if child.name == "BriefcaseCarrierPickRow":
			count += 2
		elif child.name.ends_with("Spacer"):
			continue
		else:
			count += 1
	return count


func _session_lobby_row_height() -> float:
	var vp_h := size.y
	if vp_h < 1.0:
		return SESSION_LOBBY_ROW_HEIGHT_MAX
	var top_pad := vp_h * SESSION_LOBBY_TOP_PAD_FRAC
	var bottom_pad := vp_h * SESSION_LOBBY_BOTTOM_PAD_FRAC
	var join_code_h := vp_h * SESSION_LOBBY_JOIN_CODE_FRAC if (
		is_instance_valid(join_code_label) and join_code_label.visible
	) else vp_h * 0.02
	var start_pad := vp_h * SESSION_LOBBY_START_PAD_FRAC if _session_lobby_has_start_footer() else 0.0
	var start_btn_h := clampf(vp_h * SESSION_LOBBY_FOOTER_FRAC * 0.55, SESSION_LOBBY_ROW_HEIGHT_MIN, SESSION_LOBBY_ROW_HEIGHT_MAX + 6.0)
	if not _session_lobby_has_start_footer():
		start_btn_h = 0.0
	var rows := _session_lobby_visible_row_count()
	var stack_sep := float(SESSION_LOBBY_CONTROL_SEPARATION * maxi(rows + 4, 4))
	var available := vp_h - top_pad - bottom_pad - join_code_h - start_pad - start_btn_h - stack_sep
	return clampf(
		available / float(rows),
		SESSION_LOBBY_ROW_HEIGHT_MIN,
		SESSION_LOBBY_ROW_HEIGHT_MAX
	)


func _sync_session_lobby_viewport_layout() -> void:
	if _lobby_state != LobbyState.HOSTING and _lobby_state != LobbyState.CLIENT:
		return
	if _lobby_state == LobbyState.CLIENT and not _uses_session_two_column_layout():
		if not is_instance_valid(lobby_vbox):
			return
	elif not is_instance_valid(lobby_session_row) or not lobby_session_row.visible:
		return
	if size.y < 1.0:
		return
	var col_w := _session_lobby_column_width()
	var row_h := _session_lobby_row_height()
	var label_font := int(clampf(row_h * 0.38, 12.0, 20.0))
	if is_instance_valid(lobby_vbox):
		lobby_vbox.add_theme_constant_override("separation", SESSION_LOBBY_CONTROL_SEPARATION)
	if _lobby_state == LobbyState.CLIENT and not _uses_session_two_column_layout():
		for node_name in LOBBY_SESSION_CLIENT_NODES:
			var control := _lobby_ui_node(node_name)
			if control == null or not control.visible:
				continue
			_apply_session_viewport_to_control(control, col_w, row_h, label_font)
			_center_client_session_control(control, col_w)
	elif is_instance_valid(lobby_left_column):
		lobby_left_column.add_theme_constant_override("separation", SESSION_LOBBY_CONTROL_SEPARATION)
		_apply_session_viewport_to_column(lobby_left_column, col_w, row_h, label_font)
	if is_instance_valid(lobby_right_column):
		lobby_right_column.add_theme_constant_override("separation", SESSION_LOBBY_CONTROL_SEPARATION)
		_apply_session_viewport_to_column(lobby_right_column, col_w, row_h, label_font)
	if is_instance_valid(join_code_label) and join_code_label.visible:
		join_code_label.add_theme_font_size_override("font_size", int(clampf(row_h * 0.42, 12.0, 20.0)))
	if is_instance_valid(host_name_section_spacer) and host_name_section_spacer.visible:
		host_name_section_spacer.custom_minimum_size = Vector2(0.0, maxf(4.0, row_h * 0.15))
	if (
		is_instance_valid(status_label)
		and status_label.visible
	):
		status_label.add_theme_font_size_override(
			"font_size", int(clampf(row_h * 0.36, 11.0, 18.0))
		)
		if _lobby_state == LobbyState.CLIENT and not _uses_session_two_column_layout():
			status_label.custom_minimum_size = Vector2(col_w, status_label.custom_minimum_size.y)
			status_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_apply_session_lobby_vertical_spacers()
	var start_btn_w := size.x * SESSION_LOBBY_START_BTN_WIDTH_FRAC
	var start_btn_h := clampf(row_h * 1.2, SESSION_LOBBY_ROW_HEIGHT_MIN, SESSION_LOBBY_ROW_HEIGHT_MAX + 6.0)
	if is_instance_valid(start_button) and start_button.visible:
		_apply_session_viewport_sized_control(start_button, start_btn_w, start_btn_h, label_font)
		start_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if is_instance_valid(party_start_button) and party_start_button.visible:
		_apply_session_viewport_sized_control(party_start_button, start_btn_w, start_btn_h, label_font)
		party_start_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if is_instance_valid(connection_log_copy_host_button) and connection_log_copy_host_button.visible:
		var copy_btn_h := clampf(start_btn_h * 0.66, SESSION_LOBBY_ROW_HEIGHT_MIN, SESSION_LOBBY_ROW_HEIGHT_MAX)
		_apply_session_viewport_sized_control(
			connection_log_copy_host_button, start_btn_w, copy_btn_h, label_font
		)
		connection_log_copy_host_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_set_join_menu_scroll_margins(false)


func _center_client_session_control(control: Control, col_w: float) -> void:
	if not is_instance_valid(control) or not control.visible:
		return
	if control.name.ends_with("Spacer"):
		return
	control.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if control is Label:
		control.custom_minimum_size = Vector2(col_w, control.custom_minimum_size.y)
	elif control.name.ends_with("ChoiceRow") or control.name == "ColorPickRows":
		control.custom_minimum_size.x = col_w
	elif control.custom_minimum_size.x > 0.0:
		control.custom_minimum_size.x = minf(control.custom_minimum_size.x, col_w)
	else:
		control.custom_minimum_size.x = col_w


func _apply_session_viewport_to_column(column: VBoxContainer, col_w: float, row_h: float, label_font: int) -> void:
	for child in column.get_children():
		if child is Control:
			_apply_session_viewport_to_control(child as Control, col_w, row_h, label_font)


func _apply_session_viewport_to_control(control: Control, col_w: float, row_h: float, label_font: int) -> void:
	if not is_instance_valid(control) or not control.visible:
		return
	if control.name.ends_with("Spacer"):
		if control.name == "BriefcaseDifficultySpacer":
			control.custom_minimum_size = Vector2(0.0, maxf(12.0, row_h * 0.45))
		elif control.custom_minimum_size.y > row_h:
			control.custom_minimum_size = Vector2(0.0, maxf(4.0, row_h * 0.2))
		return
	if control == briefcase_carrier_pick_row:
		_apply_session_viewport_to_briefcase_row(control as HBoxContainer, col_w, row_h, label_font)
		return
	if control is Label:
		control.set_meta(LobbyUiStyle.META_JOIN_MENU_VIEWPORT_SIZED, true)
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		control.add_theme_font_size_override("font_size", label_font)
		return
	if control is LineEdit:
		_apply_session_viewport_sized_control(control, col_w, row_h, label_font)
		return
	if control is Button:
		if control.has_method("apply_viewport_size"):
			control.call("apply_viewport_size", col_w, row_h)
		else:
			_apply_session_viewport_sized_control(control, col_w, row_h, label_font)
		return
	if control is HBoxContainer:
		_apply_session_viewport_to_choice_row(control as HBoxContainer, col_w, row_h, label_font)
		return
	if control is VBoxContainer and control == mission_choice_row:
		_apply_session_viewport_to_mission_row(control as VBoxContainer, col_w, row_h, label_font)
		return
	if control.name == "ColorPickRows":
		_apply_session_viewport_to_color_picks(control, col_w, row_h, label_font)
		return
	if control is Container:
		for sub in control.get_children():
			if sub is Control:
				_apply_session_viewport_to_control(sub as Control, col_w, row_h, label_font)


func _apply_session_viewport_sized_control(control: Control, width: float, height: float, font_px: int) -> void:
	control.set_meta(LobbyUiStyle.META_JOIN_MENU_VIEWPORT_SIZED, true)
	control.custom_minimum_size = Vector2(width, height)
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if control is Button or control is LineEdit:
		control.add_theme_font_size_override("font_size", font_px)
	for sub in control.get_children():
		if sub is Label:
			(sub as Label).add_theme_font_size_override("font_size", font_px)


func _apply_session_viewport_to_choice_row(row: HBoxContainer, col_w: float, row_h: float, label_font: int) -> void:
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 6)
	var visible_buttons: Array[Control] = []
	for child in row.get_children():
		if child is Control and (child as Control).visible:
			visible_buttons.append(child as Control)
	var count := visible_buttons.size()
	if count < 1:
		return
	var sep := float(row.get_theme_constant("separation"))
	var btn_w := maxf(48.0, (col_w - sep * float(count - 1)) / float(count))
	for btn in visible_buttons:
		if btn.has_method("apply_viewport_size"):
			btn.call("apply_viewport_size", btn_w, row_h)
		else:
			_apply_session_viewport_sized_control(btn, btn_w, row_h, label_font)


func _apply_session_viewport_to_briefcase_row(row: HBoxContainer, col_w: float, row_h: float, label_font: int) -> void:
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 8)
	var visible_bubbles: Array[Control] = []
	for child in row.get_children():
		if child is Control and (child as Control).visible:
			visible_bubbles.append(child as Control)
	var count := visible_bubbles.size()
	if count < 1:
		return
	var sep := float(row.get_theme_constant("separation"))
	var bubble_w := maxf(52.0, (col_w - sep * float(count - 1)) / float(count))
	var bubble_h := clampf(maxf(row_h * 2.0, bubble_w * 1.05), 64.0, 96.0)
	for bubble in visible_bubbles:
		if bubble.has_method("apply_viewport_size"):
			bubble.call("apply_viewport_size", bubble_w, bubble_h)
		else:
			_apply_session_viewport_sized_control(bubble, bubble_w, bubble_h, label_font)


func _apply_session_viewport_to_mission_row(row: VBoxContainer, col_w: float, row_h: float, label_font: int) -> void:
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 3)
	var mission_h := maxf(SESSION_LOBBY_ROW_HEIGHT_MIN, row_h * 0.92)
	for child in row.get_children():
		if child is Button and (child as Button).visible:
			if child.has_method("apply_viewport_size"):
				child.call("apply_viewport_size", col_w, mission_h)
			else:
				_apply_session_viewport_sized_control(child as Button, col_w, mission_h, label_font)


func _apply_session_viewport_to_color_picks(root: Control, col_w: float, row_h: float, _label_font: int) -> void:
	var scale := clampf(row_h / 46.0, 0.52, 0.82)
	if root is VBoxContainer:
		(root as VBoxContainer).add_theme_constant_override("separation", 0)
	for row_name in ["TopRow", "BottomRow"]:
		var row := root.get_node_or_null(row_name)
		if row is HBoxContainer:
			(row as HBoxContainer).add_theme_constant_override("separation", 4)
			(row as HBoxContainer).alignment = BoxContainer.ALIGNMENT_CENTER
			for child in row.get_children():
				if child is Button and child.has_method("apply_viewport_scale"):
					child.call("apply_viewport_scale", scale)


func _refresh_lobby_scroll_layout() -> void:
	if is_instance_valid(lobby_scroll) and lobby_scroll.has_method("_apply_centered_layout"):
		lobby_scroll.call_deferred("_apply_centered_layout")


func _set_join_menu_scroll_margins(join_menu: bool) -> void:
	if not is_instance_valid(lobby_scroll):
		return
	var pad := 0 if join_menu else int(round(get_lobby_scroll_edge_padding_y()))
	for child in lobby_scroll.get_children():
		if child is MarginContainer and child.name == "LobbyScrollMargin":
			child.add_theme_constant_override("margin_top", pad)
			child.add_theme_constant_override("margin_bottom", pad)
			return


func _apply_join_mode_viewport_controls(window_size: Vector2) -> void:
	if not is_instance_valid(join_mode_choice_row) or not join_mode_choice_row.visible:
		return
	var mode_w: float = window_size.x * JOIN_MENU_MODE_BTN_WIDTH_FRAC
	var mode_h: float = window_size.y * JOIN_MENU_MODE_BTN_HEIGHT_FRAC
	join_mode_choice_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for child in join_mode_choice_row.get_children():
		if child is Control:
			_apply_join_menu_viewport_control(child as Control, mode_w, mode_h)


func _apply_join_menu_viewport_control(control: Control, width: float, height: float) -> void:
	if not is_instance_valid(control) or not control.visible:
		return
	control.set_meta(LobbyUiStyle.META_JOIN_MENU_VIEWPORT_SIZED, true)
	control.custom_minimum_size = Vector2(width, height)
	control.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var font_px := int(clampf(height * 0.32, 14.0, 72.0))
	if control is Button:
		(control as Button).add_theme_font_size_override("font_size", font_px)
		for sub in control.get_children():
			if sub is Label:
				(sub as Label).add_theme_font_size_override("font_size", font_px)
	elif control is LineEdit:
		(control as LineEdit).add_theme_font_size_override("font_size", font_px)


func _sync_join_menu_vertical_spacers() -> void:
	if _lobby_state != LobbyState.NORMAL:
		return
	if not is_instance_valid(lobby_scroll) or not is_instance_valid(initial_layout_top_spacer):
		return
	if not is_instance_valid(initial_layout_bottom_spacer):
		return
	if not is_instance_valid(join_menu_host_top_spacer) or not is_instance_valid(join_menu_bottom_spacer):
		return
	if not is_instance_valid(join_menu_join_section_spacer):
		return
	var viewport_h: float = size.y
	if viewport_h < 1.0:
		return
	var host_gap_h: float = viewport_h * JOIN_MENU_MIN_HOST_TOP_PAD_FRAC
	join_menu_host_top_spacer.custom_minimum_size = Vector2(0.0, host_gap_h)
	var join_section_gap_h: float = viewport_h * JOIN_MENU_JOIN_SECTION_PAD_FRAC
	join_menu_join_section_spacer.custom_minimum_size = Vector2(0.0, join_section_gap_h)
	join_menu_join_section_spacer.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	join_menu_host_top_spacer.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	initial_layout_bottom_spacer.custom_minimum_size = Vector2.ZERO
	initial_layout_bottom_spacer.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	initial_layout_top_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	initial_layout_top_spacer.size_flags_stretch_ratio = 1.0
	initial_layout_top_spacer.custom_minimum_size = Vector2.ZERO
	join_menu_bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	join_menu_bottom_spacer.size_flags_stretch_ratio = 1.0
	join_menu_bottom_spacer.custom_minimum_size = Vector2.ZERO


func _position_join_menu_copy_button() -> void:
	if _lobby_state != LobbyState.NORMAL or not is_instance_valid(lobby_vbox):
		return
	if not is_instance_valid(connection_log_copy_menu_button) or not connection_log_copy_menu_button.visible:
		return
	if connection_log_copy_menu_button.get_parent() != lobby_vbox:
		if connection_log_copy_menu_button.get_parent() != null:
			connection_log_copy_menu_button.get_parent().remove_child(connection_log_copy_menu_button)
		lobby_vbox.add_child(connection_log_copy_menu_button)
	var insert_idx := 0
	if is_instance_valid(join_button) and join_button.get_parent() == lobby_vbox:
		insert_idx = join_button.get_index() + 1
	elif is_instance_valid(join_mode_choice_row) and join_mode_choice_row.get_parent() == lobby_vbox:
		insert_idx = join_mode_choice_row.get_index() + 1
	lobby_vbox.move_child(connection_log_copy_menu_button, insert_idx)
	connection_log_copy_menu_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER


func _restore_or_set_initial_lobby_state() -> void:
	if multiplayer.multiplayer_peer == null:
		_set_lobby_state(LobbyState.NORMAL)
		return
	if multiplayer.is_server():
		status_label.text = HOST_START_WAIT_MESSAGE
		_set_lobby_state(LobbyState.HOSTING)
	else:
		status_label.text = "Connected. Waiting for host to start."
		_set_lobby_state(LobbyState.CLIENT)
		Lobby.request_lobby_snapshot.rpc_id(1)
		Lobby.request_game_mode_snapshot.rpc_id(1)
		Lobby.request_lobby_difficulty_snapshot.rpc_id(1)
		Lobby.request_coop_starting_level_snapshot.rpc_id(1)
		Lobby.request_coop_victory_points_to_win_snapshot.rpc_id(1)
		Lobby.request_selected_mission_snapshot.rpc_id(1)


func _update_start_button_text() -> void:
	if not is_instance_valid(start_button):
		return
	if Lobby.is_coop_mode():
		start_button.text = "Start Co-op"
		return
	if Lobby.is_pure_single_mission_mode():
		start_button.text = "Start Game"
		return
	if Lobby.full_game_rounds_completed > 0:
		start_button.text = "Start New Mission"
	else:
		start_button.text = "Start Game"


func _update_party_start_button_visibility() -> void:
	var show_party_start: bool = (
		_lobby_state == LobbyState.CLIENT
		and Lobby.is_local_party_first_client()
	)
	if is_instance_valid(party_start_button):
		party_start_button.visible = show_party_start
		if show_party_start:
			_update_start_button_text_on(party_start_button)
	if is_instance_valid(party_start_bottom_spacer):
		party_start_bottom_spacer.visible = show_party_start and _lobby_state == LobbyState.NORMAL
		if show_party_start and _lobby_state == LobbyState.NORMAL:
			party_start_bottom_spacer.custom_minimum_size = Vector2(
				0.0, LobbyUiStyle.scroll_edge_padding()
			)
		else:
			party_start_bottom_spacer.custom_minimum_size = Vector2.ZERO
	call_deferred("_sync_session_lobby_viewport_layout")


func _update_start_button_text_on(button: Button) -> void:
	if not is_instance_valid(button):
		return
	if Lobby.is_coop_mode():
		button.text = "Start Co-op"
		return
	if Lobby.is_pure_single_mission_mode():
		button.text = "Start Game"
	elif Lobby.full_game_rounds_completed > 0:
		button.text = "Start New Mission"
	else:
		button.text = "Start Game"


func _on_lobby_live_poll() -> void:
	if multiplayer.multiplayer_peer == null:
		return
	var sig: int = Lobby.lobby_players_signature()
	if sig == _last_lobby_sig:
		return
	_last_lobby_sig = sig
	_sync_local_player_info_from_lobby_dict()
	_refresh_lobby_lists_and_colors()


func _update_color_lobby_hint() -> void:
	if color_label == null:
		return
	color_label.text = "Color:"


func _refresh_lobby_lists_and_colors() -> void:
	_refresh_color_options()
	_refresh_briefcase_carrier_option()
	_refresh_game_mode_availability()


func _uses_session_two_column_layout() -> bool:
	if _lobby_state == LobbyState.HOSTING:
		return true
	return _lobby_state == LobbyState.CLIENT and Lobby.is_local_party_first_client()


func _can_configure_session_lobby_from_ui() -> bool:
	if multiplayer.multiplayer_peer == null:
		return false
	return multiplayer.is_server() or Lobby.is_local_party_first_client()


func _apply_host_profile_section_visibility() -> void:
	if _lobby_state != LobbyState.HOSTING or not multiplayer.is_server():
		return
	var show_profile := not Lobby.party_lobby_mode
	name_label.visible = show_profile
	name_edit.visible = show_profile
	skill_level_label.visible = show_profile
	skill_level_choice_row.visible = show_profile
	control_scheme_label.visible = show_profile
	control_scheme_choice_row.visible = show_profile
	color_label.visible = true
	color_pick_rows.visible = true
	if is_instance_valid(host_name_section_spacer):
		host_name_section_spacer.visible = show_profile


func _apply_party_first_client_session_visibility() -> void:
	if _lobby_state != LobbyState.CLIENT or not Lobby.is_local_party_first_client():
		return
	game_mode_label.visible = true
	game_mode_choice_row.visible = true
	difficulty_label.visible = true
	difficulty_choice_row.visible = true
	name_label.visible = true
	name_edit.visible = true
	skill_level_label.visible = true
	skill_level_choice_row.visible = true
	control_scheme_label.visible = true
	control_scheme_choice_row.visible = true
	color_label.visible = true
	color_pick_rows.visible = true
	if is_instance_valid(host_name_section_spacer):
		host_name_section_spacer.visible = true
	_sync_game_mode_from_lobby()
	_sync_party_first_client_game_mode_ui()
	_sync_skill_level_from_player_info()
	_sync_control_scheme_from_player_info()
	_update_role_ui_visibility()
	_update_full_game_status_ui_visibility()
	status_label.text = HOST_START_WAIT_MESSAGE


func _on_lobby_players_updated() -> void:
	_sync_local_player_info_from_lobby_dict()
	_refresh_lobby_lists_and_colors()
	_update_party_start_button_visibility()
	_refresh_party_first_client_session_layout()
	_last_lobby_sig = Lobby.lobby_players_signature()


func _refresh_party_first_client_session_layout() -> void:
	if _lobby_state == LobbyState.CLIENT:
		_set_lobby_state(LobbyState.CLIENT)


func _sync_local_player_info_from_lobby_dict() -> void:
	if multiplayer.multiplayer_peer == null:
		return
	var pid: int = multiplayer.get_unique_id()
	if not Lobby.players.has(pid):
		return
	# Host keeps `player_info` and `players[1]` as the same reference from create_game.
	if multiplayer.is_server() and pid == 1:
		if is_instance_valid(name_edit) and not name_edit.has_focus() and not Lobby.party_lobby_mode:
			_set_name_edit_text_safely(str(Lobby.player_info.get("name", "Player")))
		if not Lobby.party_lobby_mode:
			_sync_control_scheme_from_player_info()
		return
	var preserved_control_scheme: String = Lobby.normalize_control_scheme(
		str(Lobby.player_info.get("control_scheme", Lobby.CONTROL_SCHEME_DEFAULT))
	)
	Lobby.player_info = Lobby.players[pid].duplicate(true)
	# Control scheme is chosen locally; do not let a stale roster snapshot revert it.
	Lobby.player_info["control_scheme"] = preserved_control_scheme
	if Lobby.players[pid] is Dictionary:
		(Lobby.players[pid] as Dictionary)["control_scheme"] = preserved_control_scheme
	_sync_role_from_player_info()
	_sync_full_game_status_from_player_info()
	_sync_skill_level_from_player_info()
	_sync_control_scheme_from_player_info()
	if is_instance_valid(name_edit) and not name_edit.has_focus():
		_set_name_edit_text_safely(str(Lobby.player_info.get("name", "Player")))


func _setup_game_mode_option() -> void:
	game_mode_choice_row.setup_choices(PackedStringArray(["Full Game", "Single Mission", "Semi Co-op"]))
	_sync_game_mode_from_lobby()


func _game_mode_id_from_choice_index(index: int) -> int:
	match index:
		1:
			return Lobby.GAME_MODE_SINGLE_MISSION
		2:
			return Lobby.GAME_MODE_COOP
		_:
			return Lobby.GAME_MODE_FULL_GAME


func _choice_index_from_game_mode(mode_id: int) -> int:
	match mode_id:
		Lobby.GAME_MODE_SINGLE_MISSION:
			return 1
		Lobby.GAME_MODE_COOP:
			return 2
		_:
			return 0


func _is_single_mission_mode_ui() -> bool:
	return game_mode_choice_row.get_selected_index() == 1


func _apply_session_difficulty_ui(mode_id: int) -> void:
	if not is_instance_valid(difficulty_label) or not is_instance_valid(difficulty_choice_row):
		return
	difficulty_label.visible = true
	difficulty_choice_row.visible = true
	if mode_id == Lobby.GAME_MODE_COOP:
		difficulty_label.text = "Starting Level:"
		difficulty_choice_row.setup_choices(Lobby.COOP_STARTING_LEVEL_LABELS)
		_sync_coop_starting_level_from_lobby()
	else:
		difficulty_label.text = "Difficulty:"
		difficulty_choice_row.setup_choices(Lobby.LOBBY_DIFFICULTY_OPTIONS)
		_sync_difficulty_from_lobby()
	_apply_coop_victory_points_ui(mode_id)


func _apply_coop_victory_points_ui(mode_id: int) -> void:
	var show: bool = mode_id == Lobby.GAME_MODE_COOP
	if is_instance_valid(coop_victory_points_label):
		coop_victory_points_label.visible = show
	if is_instance_valid(coop_victory_points_choice_row):
		coop_victory_points_choice_row.visible = show
		if show:
			coop_victory_points_choice_row.setup_choices(Lobby.COOP_VICTORY_POINTS_TO_WIN_LABELS)
			_sync_coop_victory_points_to_win_from_lobby()


func _sync_coop_victory_points_to_win_from_lobby() -> void:
	if not is_instance_valid(coop_victory_points_choice_row):
		return
	coop_victory_points_choice_row.set_suppress_signals(true)
	var target: int = Lobby.get_coop_victory_points_target()
	var idx: int = Lobby.COOP_VICTORY_POINTS_TO_WIN_LABELS.find(str(target))
	if idx < 0:
		idx = 0
	coop_victory_points_choice_row.set_selected_index(idx)
	coop_victory_points_choice_row.set_suppress_signals(false)


func _sync_coop_starting_level_from_lobby() -> void:
	if not is_instance_valid(difficulty_choice_row):
		return
	difficulty_choice_row.set_suppress_signals(true)
	var idx: int = Lobby.normalize_coop_starting_level(Lobby.coop_starting_level) - 1
	difficulty_choice_row.set_selected_index(idx)
	difficulty_choice_row.set_suppress_signals(false)


func _setup_mission_option() -> void:
	mission_choice_row.setup_choices(MISSION_CHOICE_LABELS)
	_sync_mission_from_lobby()


func _sync_mission_from_lobby() -> void:
	if not is_instance_valid(mission_choice_row):
		return
	mission_choice_row.set_suppress_signals(true)
	var max_id := SINGLE_MISSION_MAX_ID if Lobby.is_pure_single_mission_mode() else 4
	var mission_id := clampi(Lobby.selected_mission, 1, max_id)
	mission_choice_row.set_selected_index(mission_id - 1)
	mission_choice_row.set_suppress_signals(false)


func _sync_game_mode_from_lobby() -> void:
	if not is_instance_valid(game_mode_choice_row):
		return
	game_mode_choice_row.set_suppress_signals(true)
	var idx: int = _choice_index_from_game_mode(Lobby.game_mode)
	game_mode_choice_row.set_selected_index(idx)
	game_mode_choice_row.set_suppress_signals(false)


func _is_game_mode_choice_available(choice_index: int) -> bool:
	return Lobby.is_game_mode_allowed_for_participant_count(
		_game_mode_id_from_choice_index(choice_index)
	)


func _refresh_game_mode_availability() -> void:
	if not is_instance_valid(game_mode_choice_row) or not game_mode_choice_row.visible:
		return
	for choice_index in 3:
		game_mode_choice_row.set_choice_enabled(choice_index, _is_game_mode_choice_available(choice_index))
	if _is_game_mode_choice_available(game_mode_choice_row.get_selected_index()):
		return
	for choice_index in 3:
		if not _is_game_mode_choice_available(choice_index):
			continue
		game_mode_choice_row.set_suppress_signals(true)
		game_mode_choice_row.set_selected_index(choice_index)
		game_mode_choice_row.set_suppress_signals(false)
		if _can_configure_session_lobby_from_ui():
			_apply_host_game_mode_ui()
		break


func _setup_control_scheme_option() -> void:
	var labels := PackedStringArray()
	for scheme in Lobby.CONTROL_SCHEME_OPTIONS:
		labels.append(Lobby.control_scheme_display_name(scheme))
	control_scheme_choice_row.setup_choices(labels)
	_sync_control_scheme_from_player_info()


func _setup_join_mode_option() -> void:
	join_mode_choice_row.setup_choices(PackedStringArray(["LAN", "Party"]), LOBBY_SELECTED_YELLOW)
	join_mode_choice_row.set_selected_index(0)


func _sync_control_scheme_from_player_info() -> void:
	if not is_instance_valid(control_scheme_choice_row):
		return
	control_scheme_choice_row.set_suppress_signals(true)
	var current: String = Lobby.normalize_control_scheme(str(Lobby.player_info.get("control_scheme", "")))
	var idx: int = Lobby.CONTROL_SCHEME_OPTIONS.find(current)
	if idx < 0:
		idx = 0
	control_scheme_choice_row.set_selected_index(idx)
	Lobby.player_info["control_scheme"] = Lobby.CONTROL_SCHEME_OPTIONS[idx]
	control_scheme_choice_row.set_suppress_signals(false)


func _on_control_scheme_selected(index: int) -> void:
	if index < 0 or index >= Lobby.CONTROL_SCHEME_OPTIONS.size():
		return
	Lobby.player_info["control_scheme"] = Lobby.CONTROL_SCHEME_OPTIONS[index]
	Lobby.sync_local_control_scheme_to_players()
	MusicManager.on_local_control_scheme_changed()
	if Lobby.CONTROL_SCHEME_OPTIONS[index] == Lobby.CONTROL_SCHEME_MOBILE:
		MusicManager.unlock_from_user_gesture()
	elif OS.has_feature("web"):
		# Keyboard on web: allow music without a separate gesture gate.
		if not MusicManager.is_audio_unlocked():
			MusicManager.unlock_from_user_gesture()
	if multiplayer.multiplayer_peer != null:
		Lobby.sync_local_player_info_to_session()


func _maybe_unlock_mobile_audio() -> void:
	if Lobby.get_local_control_scheme() == Lobby.CONTROL_SCHEME_MOBILE:
		MusicManager.unlock_from_user_gesture()


func _setup_role_option() -> void:
	role_choice_row.setup_choices(ROLE_OPTIONS, LOBBY_SELECTED_YELLOW)


func _setup_difficulty_option() -> void:
	difficulty_choice_row.setup_choices(Lobby.LOBBY_DIFFICULTY_OPTIONS)


func _setup_coop_victory_points_option() -> void:
	if not is_instance_valid(coop_victory_points_choice_row):
		return
	coop_victory_points_choice_row.setup_choices(Lobby.COOP_VICTORY_POINTS_TO_WIN_LABELS)
	_sync_coop_victory_points_to_win_from_lobby()


func _setup_skill_level_option() -> void:
	skill_level_choice_row.setup_choices(Lobby.LOBBY_SKILL_LEVEL_OPTIONS)


func _sync_difficulty_from_lobby() -> void:
	if not is_instance_valid(difficulty_choice_row):
		return
	difficulty_choice_row.set_suppress_signals(true)
	var current: String = Lobby.lobby_difficulty
	var idx: int = Lobby.LOBBY_DIFFICULTY_OPTIONS.find(current)
	if idx < 0:
		idx = Lobby.LOBBY_DIFFICULTY_OPTIONS.find(Lobby.LOBBY_DIFFICULTY_DEFAULT)
	if idx < 0:
		idx = 0
	difficulty_choice_row.set_selected_index(idx)
	difficulty_choice_row.set_suppress_signals(false)


func _sync_skill_level_from_player_info() -> void:
	if not is_instance_valid(skill_level_choice_row):
		return
	skill_level_choice_row.set_suppress_signals(true)
	var current: String = Lobby.normalize_lobby_skill_level(str(Lobby.player_info.get("skill_level", "")))
	var idx: int = Lobby.LOBBY_SKILL_LEVEL_OPTIONS.find(current)
	if idx < 0:
		idx = Lobby.LOBBY_SKILL_LEVEL_OPTIONS.find(Lobby.LOBBY_SKILL_LEVEL_DEFAULT)
	if idx < 0:
		idx = 0
	skill_level_choice_row.set_selected_index(idx)
	skill_level_choice_row.set_suppress_signals(false)
	_sync_role_from_player_info()


func _sync_role_from_player_info() -> void:
	if not is_instance_valid(role_choice_row):
		return
	var role_name: String = str(Lobby.player_info.get("role", ROLE_OPTIONS[0]))
	var idx: int = ROLE_OPTIONS.find(role_name)
	if idx < 0:
		idx = 0
		Lobby.player_info["role"] = ROLE_OPTIONS[idx]
	role_choice_row.set_suppress_signals(true)
	role_choice_row.set_selected_index(idx)
	role_choice_row.set_suppress_signals(false)


func _setup_full_game_status_option() -> void:
	full_game_status_choice_row.setup_choices(FULL_GAME_STATUS_OPTIONS, LOBBY_SELECTED_YELLOW)
	_sync_full_game_status_from_player_info()


func _sync_full_game_status_from_player_info() -> void:
	if not is_instance_valid(full_game_status_choice_row):
		return
	var status_name: String = str(Lobby.player_info.get("full_game_status", FULL_GAME_STATUS_OPTIONS[0]))
	var idx: int = FULL_GAME_STATUS_OPTIONS.find(status_name)
	if idx < 0:
		idx = 0
		Lobby.player_info["full_game_status"] = FULL_GAME_STATUS_OPTIONS[idx]
	full_game_status_choice_row.set_suppress_signals(true)
	full_game_status_choice_row.set_selected_index(idx)
	full_game_status_choice_row.set_suppress_signals(false)


func _clamp_player_name(raw_name: String) -> String:
	return raw_name.strip_edges().left(LOBBY_PLAYER_NAME_MAX_LEN)


func _on_name_focus_entered() -> void:
	if _name_edit_default_cleared:
		return
	_name_edit_default_cleared = true
	if not is_instance_valid(name_edit):
		return
	if name_edit.text == "Player":
		_set_name_edit_text_safely("")


func _on_name_changed(new_text: String) -> void:
	if _suppress_name_edit_events:
		return
	var clamped := _clamp_player_name(new_text)
	if clamped != new_text:
		_set_name_edit_text_safely(clamped)
		return
	Lobby.player_info["name"] = clamped
	if multiplayer.multiplayer_peer != null:
		Lobby.sync_local_player_info_to_session()


func _on_name_submitted(new_text: String) -> void:
	_commit_name_change(new_text)


func _on_name_focus_exited() -> void:
	_commit_name_change(name_edit.text)


func _commit_name_change(raw_name: String) -> void:
	var trimmed := _clamp_player_name(raw_name)
	if trimmed.is_empty():
		trimmed = "Player"
	if str(Lobby.player_info.get("name", "Player")) == trimmed:
		if is_instance_valid(name_edit):
			_set_name_edit_text_safely(trimmed)
		return
	Lobby.player_info["name"] = trimmed
	if is_instance_valid(name_edit):
		_set_name_edit_text_safely(trimmed)
	Lobby.sync_local_player_info_to_session()


func _set_name_edit_text_safely(value: String) -> void:
	if not is_instance_valid(name_edit):
		return
	if name_edit.text == value:
		return
	_suppress_name_edit_events = true
	# Preserve the caret; assigning `text` resets it to column 0, which would make typing
	# insert characters backwards while the name is being clamped mid-edit.
	var caret := name_edit.caret_column
	name_edit.text = value
	name_edit.caret_column = mini(caret, value.length())
	_suppress_name_edit_events = false


func _is_color_taken_by_another_player(local_peer_id: int, color_name: String) -> bool:
	if multiplayer.multiplayer_peer == null:
		return false
	if Lobby.players.is_empty():
		return false
	var self_id: int = int(local_peer_id)
	for k in Lobby.players:
		var pid: int = int(k)
		if pid == self_id:
			continue
		if Lobby.party_lobby_mode and pid == 1:
			continue
		var inf: Variant = Lobby.players[k]
		if inf is Dictionary and str((inf as Dictionary).get("color", "")) == color_name:
			return true
	return false


func _first_available_color_index(local_peer_id: int) -> int:
	for i in Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES.size():
		var cname: String = Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES[i]
		if not _is_color_taken_by_another_player(local_peer_id, cname):
			return i
	return 0


func _refresh_color_options() -> void:
	var local_id: int = multiplayer.get_unique_id() if multiplayer.multiplayer_peer != null else 0
	color_pick_rows.set_suppress_signals(true)
	var idx: int = color_pick_rows.refresh(local_id)
	color_pick_rows.set_suppress_signals(false)
	if Lobby.party_lobby_mode and local_id == 1:
		return
	if idx >= 0:
		Lobby.player_info["color"] = Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES[idx]


func _on_color_selected(index: int) -> void:
	if index < 0 or index >= Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES.size():
		return
	var local_id: int = multiplayer.get_unique_id() if multiplayer.multiplayer_peer != null else 0
	if Lobby.party_lobby_mode and local_id == 1:
		return
	if _is_color_taken_by_another_player(local_id, Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES[index]):
		_reassert_valid_color_selection()
		return
	Lobby.player_info["color"] = Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES[index]
	Lobby.sync_local_player_info_to_session()


func _reassert_valid_color_selection() -> void:
	var local_id: int = multiplayer.get_unique_id() if multiplayer.multiplayer_peer != null else 0
	var idx: int = Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES.find(str(Lobby.player_info.get("color", "Cyan")))
	if idx < 0:
		idx = _first_available_color_index(local_id)
		Lobby.player_info["color"] = Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES[idx]
		Lobby.sync_local_player_info_to_session()
	elif _is_color_taken_by_another_player(local_id, Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES[idx]):
		idx = _first_available_color_index(local_id)
		Lobby.player_info["color"] = Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES[idx]
		Lobby.sync_local_player_info_to_session()
	color_pick_rows.set_suppress_signals(true)
	color_pick_rows.set_selected_index(idx, local_id)
	color_pick_rows.set_suppress_signals(false)


func _selected_mission_id_for_lobby_ui() -> int:
	if is_instance_valid(mission_choice_row):
		return mission_choice_row.get_selected_index() + 1
	return Lobby.selected_mission


func _should_show_briefcase_carrier_picker(mission_id: int = -1) -> bool:
	var mid: int = mission_id if mission_id > 0 else _selected_mission_id_for_lobby_ui()
	if not Lobby.mission_id_uses_briefcase(mid):
		return false
	# Party clients pick color/role locally; host assigns the briefcase carrier in lobby.
	if Lobby.party_lobby_mode and not multiplayer.is_server():
		return Lobby.is_local_party_first_client()
	return true


func _eligible_briefcase_carrier_peer_ids() -> Array:
	var eligible_peer_ids: Array = []
	var peer_ids: Array = (
		Lobby.get_session_participant_peer_ids()
		if Lobby.party_lobby_mode
		else Lobby.players.keys()
	)
	if not Lobby.party_lobby_mode:
		peer_ids.sort()
	for pid_v in peer_ids:
		var pid: int = int(pid_v)
		var info: Variant = Lobby.players.get(pid, null)
		if info is Dictionary and _is_support_role_info(info):
			continue
		eligible_peer_ids.append(pid)
	return eligible_peer_ids


func _auto_assign_party_briefcase_carrier() -> void:
	if not multiplayer.is_server():
		return
	if not Lobby.party_lobby_mode or not Lobby.is_single_mission_like():
		return
	if not Lobby.mission_id_uses_briefcase(_selected_mission_id_for_lobby_ui()):
		return
	var eligible_peer_ids: Array = _eligible_briefcase_carrier_peer_ids()
	var selected_pid: int = int(Lobby.briefcase_carrier_peer_id)
	if selected_pid != 0 and eligible_peer_ids.has(selected_pid):
		return
	selected_pid = int(eligible_peer_ids[0]) if eligible_peer_ids.size() > 0 else 0
	if selected_pid != 0:
		Lobby.set_briefcase_carrier_for_peer(selected_pid)
	else:
		Lobby.briefcase_carrier_peer_id = 0


func _update_briefcase_ui_visibility() -> void:
	var show_briefcase := _should_show_briefcase_carrier_picker()
	briefcase_carrier_label.visible = show_briefcase
	briefcase_carrier_pick_row.visible = show_briefcase
	if is_instance_valid(briefcase_difficulty_spacer):
		briefcase_difficulty_spacer.visible = show_briefcase
	if not show_briefcase:
		_auto_assign_party_briefcase_carrier()
	if _lobby_state == LobbyState.HOSTING or _lobby_state == LobbyState.CLIENT:
		call_deferred("_sync_session_lobby_viewport_layout")


func _is_single_mission_mode() -> bool:
	return game_mode_choice_row.get_selected_index() == 1


func _apply_host_game_mode_ui() -> void:
	if not _can_configure_session_lobby_from_ui():
		return
	var mode_id: int = _game_mode_id_from_choice_index(game_mode_choice_row.get_selected_index())
	if not Lobby.is_game_mode_allowed_for_participant_count(mode_id):
		mode_id = Lobby.clamp_game_mode_for_participant_count(mode_id)
		game_mode_choice_row.set_suppress_signals(true)
		game_mode_choice_row.set_selected_index(_choice_index_from_game_mode(mode_id))
		game_mode_choice_row.set_suppress_signals(false)
	if multiplayer.is_server():
		Lobby.set_game_mode(mode_id)
	else:
		Lobby.request_party_set_game_mode.rpc_id(1, mode_id)
	_update_start_button_text()
	_apply_session_difficulty_ui(mode_id)
	var show_mission: bool = mode_id == Lobby.GAME_MODE_SINGLE_MISSION
	mission_label.visible = show_mission
	mission_choice_row.visible = show_mission
	_update_role_ui_visibility()
	if show_mission:
		var mission_id := clampi(Lobby.selected_mission, 1, SINGLE_MISSION_MAX_ID)
		if multiplayer.is_server():
			if Lobby.selected_mission != mission_id:
				Lobby.set_selected_mission(mission_id)
		else:
			Lobby.request_party_set_selected_mission.rpc_id(1, mission_id)
		_sync_mission_from_lobby()
		_update_briefcase_ui_visibility()
	elif mode_id == Lobby.GAME_MODE_COOP:
		if multiplayer.is_server():
			Lobby.set_selected_mission(1)
		else:
			Lobby.request_party_set_selected_mission.rpc_id(1, 1)
		briefcase_carrier_label.visible = false
		briefcase_carrier_pick_row.visible = false
		if is_instance_valid(briefcase_difficulty_spacer):
			briefcase_difficulty_spacer.visible = false
	else:
		# Full Game: mission picker hidden; start from Mission 1.
		if multiplayer.is_server():
			Lobby.set_selected_mission(1)
		else:
			Lobby.request_party_set_selected_mission.rpc_id(1, 1)
		_sync_mission_from_lobby()
		briefcase_carrier_label.visible = false
		briefcase_carrier_pick_row.visible = false
		if is_instance_valid(briefcase_difficulty_spacer):
			briefcase_difficulty_spacer.visible = false
	call_deferred("_sync_session_lobby_viewport_layout")


func _sync_party_first_client_game_mode_ui() -> void:
	if not Lobby.is_local_party_first_client():
		return
	var mode_id: int = Lobby.game_mode
	_apply_session_difficulty_ui(mode_id)
	var show_mission: bool = mode_id == Lobby.GAME_MODE_SINGLE_MISSION
	mission_label.visible = show_mission
	mission_choice_row.visible = show_mission
	if show_mission:
		_sync_mission_from_lobby()
		_update_briefcase_ui_visibility()
	else:
		briefcase_carrier_label.visible = false
		briefcase_carrier_pick_row.visible = false
		if is_instance_valid(briefcase_difficulty_spacer):
			briefcase_difficulty_spacer.visible = false
	call_deferred("_sync_session_lobby_viewport_layout")


func _on_game_mode_selected(_index: int) -> void:
	if not _can_configure_session_lobby_from_ui():
		return
	_apply_host_game_mode_ui()


func _on_difficulty_selected(index: int) -> void:
	if not _can_configure_session_lobby_from_ui():
		return
	var mode_id: int = _game_mode_id_from_choice_index(game_mode_choice_row.get_selected_index())
	if mode_id == Lobby.GAME_MODE_COOP:
		if index < 0 or index >= Lobby.COOP_STARTING_LEVEL_LABELS.size():
			return
		var starting_level: int = index + 1
		if multiplayer.is_server():
			Lobby.set_coop_starting_level(starting_level)
		else:
			Lobby.request_party_set_coop_starting_level.rpc_id(1, starting_level)
		return
	if index < 0 or index >= Lobby.LOBBY_DIFFICULTY_OPTIONS.size():
		return
	var difficulty_name: String = Lobby.LOBBY_DIFFICULTY_OPTIONS[index]
	if multiplayer.is_server():
		Lobby.set_lobby_difficulty(difficulty_name)
	else:
		Lobby.request_party_set_lobby_difficulty.rpc_id(1, difficulty_name)


func _on_skill_level_selected(index: int) -> void:
	if index < 0 or index >= Lobby.LOBBY_SKILL_LEVEL_OPTIONS.size():
		return
	Lobby.player_info["skill_level"] = Lobby.LOBBY_SKILL_LEVEL_OPTIONS[index]
	if multiplayer.multiplayer_peer != null:
		Lobby.sync_local_player_info_to_session()
	_refresh_color_options()


func _on_lobby_difficulty_updated(_difficulty: String) -> void:
	if multiplayer.is_server() or Lobby.is_local_party_first_client():
		if not Lobby.is_coop_mode():
			_sync_difficulty_from_lobby()


func _on_coop_victory_points_selected(index: int) -> void:
	if not _can_configure_session_lobby_from_ui():
		return
	if index < 0 or index >= Lobby.COOP_VICTORY_POINTS_TO_WIN_LABELS.size():
		return
	var points: int = int(Lobby.COOP_VICTORY_POINTS_TO_WIN_LABELS[index])
	if multiplayer.is_server():
		Lobby.set_coop_victory_points_to_win(points)
	else:
		Lobby.request_party_set_coop_victory_points_to_win.rpc_id(1, points)


func _on_coop_starting_level_updated(_level: int) -> void:
	if multiplayer.is_server() or Lobby.is_local_party_first_client():
		if Lobby.is_coop_mode():
			_sync_coop_starting_level_from_lobby()


func _on_coop_victory_points_to_win_updated(_points: int) -> void:
	if multiplayer.is_server() or Lobby.is_local_party_first_client():
		if Lobby.is_coop_mode():
			_sync_coop_victory_points_to_win_from_lobby()


func _on_game_mode_updated(_game_mode_id: int) -> void:
	_update_start_button_text()
	_update_role_ui_visibility()
	_update_full_game_status_ui_visibility()
	_refresh_game_mode_availability()
	if multiplayer.is_server() or Lobby.is_local_party_first_client():
		_sync_game_mode_from_lobby()
	if Lobby.is_local_party_first_client():
		_sync_party_first_client_game_mode_ui()
	elif multiplayer.is_server() and _lobby_state == LobbyState.HOSTING:
		var mode_id: int = Lobby.game_mode
		_apply_session_difficulty_ui(mode_id)
		var show_mission: bool = mode_id == Lobby.GAME_MODE_SINGLE_MISSION
		mission_label.visible = show_mission
		mission_choice_row.visible = show_mission
		if show_mission:
			_sync_mission_from_lobby()
			_update_briefcase_ui_visibility()
		else:
			briefcase_carrier_label.visible = false
			briefcase_carrier_pick_row.visible = false
			if is_instance_valid(briefcase_difficulty_spacer):
				briefcase_difficulty_spacer.visible = false
		call_deferred("_sync_session_lobby_viewport_layout")


func _on_mission_selection_updated(selected_mission_id: int) -> void:
	if is_instance_valid(mission_choice_row):
		var max_id := SINGLE_MISSION_MAX_ID if Lobby.is_pure_single_mission_mode() else 4
		mission_choice_row.set_suppress_signals(true)
		mission_choice_row.set_selected_index(clampi(selected_mission_id, 1, max_id) - 1)
		mission_choice_row.set_suppress_signals(false)
	if Lobby.is_local_party_first_client():
		_update_briefcase_ui_visibility()


func _on_mission_results_updated(_passed_count: int, _failed_count: int) -> void:
	_update_mission_record_label()


func _update_role_ui_visibility() -> void:
	var is_in_lobby: bool = multiplayer.multiplayer_peer != null
	var is_party_host: bool = (
		is_in_lobby
		and Lobby.party_lobby_mode
		and multiplayer.is_server()
	)
	var show_role: bool = is_in_lobby and Lobby.is_pure_single_mission_mode() and not is_party_host
	role_label.visible = show_role
	role_choice_row.visible = show_role
	if show_role:
		_sync_role_from_player_info()
	call_deferred("_sync_session_lobby_viewport_layout")


func _update_full_game_status_ui_visibility() -> void:
	# Full Game status is assigned later; players do not pick it in lobby.
	full_game_status_label.visible = false
	full_game_status_choice_row.visible = false


func _refresh_briefcase_carrier_option() -> void:
	if not _should_show_briefcase_carrier_picker():
		_auto_assign_party_briefcase_carrier()
		return
	var eligible_peer_ids: Array = _eligible_briefcase_carrier_peer_ids()
	var selected_pid: int = int(Lobby.briefcase_carrier_peer_id)
	if selected_pid == 0 and eligible_peer_ids.size() > 0:
		selected_pid = int(eligible_peer_ids[0])
		if multiplayer.is_server():
			Lobby.set_briefcase_carrier_for_peer(selected_pid)
	elif selected_pid != 0 and not eligible_peer_ids.has(selected_pid):
		selected_pid = int(eligible_peer_ids[0]) if eligible_peer_ids.size() > 0 else 0
		if multiplayer.is_server() and selected_pid != 0:
			Lobby.set_briefcase_carrier_for_peer(selected_pid)
		elif multiplayer.is_server():
			Lobby.briefcase_carrier_peer_id = 0
	briefcase_carrier_pick_row.setup_players(eligible_peer_ids, selected_pid)
	briefcase_carrier_pick_row.set_interactive(true)
	if eligible_peer_ids.is_empty():
		Lobby.briefcase_carrier_peer_id = 0


func _is_support_role_info(info: Dictionary) -> bool:
	var role_name: String = str(info.get("role", "")).to_lower()
	return role_name.find("support") != -1


func _on_mission_selected(_index: int) -> void:
	if not _can_configure_session_lobby_from_ui():
		return
	if not _is_single_mission_mode_ui():
		return
	var mission_id := clampi(mission_choice_row.get_selected_index() + 1, 1, SINGLE_MISSION_MAX_ID)
	if multiplayer.is_server():
		Lobby.set_selected_mission(mission_id)
	else:
		Lobby.request_party_set_selected_mission.rpc_id(1, mission_id)
	_update_briefcase_ui_visibility()
	if _should_show_briefcase_carrier_picker():
		_refresh_briefcase_carrier_option()
		if briefcase_carrier_pick_row.get_player_count() > 0:
			var carrier_id: int = briefcase_carrier_pick_row.get_selected_peer_id()
			if multiplayer.is_server():
				Lobby.set_briefcase_carrier_for_peer(carrier_id)
			else:
				Lobby.request_party_set_briefcase_carrier.rpc_id(1, carrier_id)
		elif multiplayer.is_server():
			Lobby.briefcase_carrier_peer_id = 0
	else:
		_auto_assign_party_briefcase_carrier()


func _on_briefcase_carrier_selected(peer_id: int) -> void:
	if not _can_configure_session_lobby_from_ui():
		return
	if multiplayer.is_server():
		Lobby.set_briefcase_carrier_for_peer(peer_id)
	else:
		Lobby.request_party_set_briefcase_carrier.rpc_id(1, peer_id)


func _on_role_selected(index: int) -> void:
	if index < 0 or index >= ROLE_OPTIONS.size():
		return
	Lobby.player_info["role"] = ROLE_OPTIONS[index]
	if multiplayer.multiplayer_peer != null:
		Lobby.sync_local_player_info_to_session()
	_refresh_briefcase_carrier_option()


func _flush_active_text_fields() -> void:
	if WebTextInput.is_busy():
		await WebTextInput.commit_open()
	if is_instance_valid(name_edit):
		_commit_name_change(name_edit.text)


func _on_host_pressed() -> void:
	_maybe_unlock_mobile_audio()
	await _flush_active_text_fields()
	var party_mode: bool = join_mode_choice_row.get_selected_index() == 1
	host_button.disabled = true
	_clear_connection_log()
	_append_connection_log("Creating room…")
	var err: Error = await Lobby.create_game()
	host_button.disabled = not WebRtcConfig.is_webrtc_available()
	if err != OK:
		var detail := Lobby.get_last_webrtc_error()
		if detail.is_empty():
			detail = error_string(err)
		status_label.text = "Failed to create game: %s" % detail
		return
	Lobby.set_party_lobby_mode(party_mode)
	_set_lobby_state(LobbyState.HOSTING)


func _on_start_pressed() -> void:
	_maybe_unlock_mobile_audio()
	Lobby.start_game_from_host()


func _on_party_start_pressed() -> void:
	_maybe_unlock_mobile_audio()
	if multiplayer.multiplayer_peer == null or multiplayer.is_server():
		return
	Lobby.request_party_start_game.rpc_id(1)


func _on_join_pressed() -> void:
	_maybe_unlock_mobile_audio()
	await _flush_active_text_fields()
	var join_code := WebRtcConfig.normalize_join_code(join_code_edit.text)
	if not WebRtcConfig.is_join_code_valid(join_code):
		status_label.text = WebRtcConfig.join_code_prompt()
		return
	join_button.disabled = true
	_clear_connection_log()
	_append_connection_log("Join requested for code %s" % join_code)
	status_label.text = "Joining..."
	var err: Error = await Lobby.join_game(join_code)
	join_button.disabled = not WebRtcConfig.is_webrtc_available()
	if err != OK:
		var detail := Lobby.get_last_webrtc_error()
		if detail.is_empty():
			detail = error_string(err)
		status_label.text = "Failed to join: %s" % detail
		_append_connection_log("Join failed: %s" % detail)
		return
	_on_client_join_ui_ready()


func _on_connected_to_server() -> void:
	_append_connection_log("Godot multiplayer connected_to_server fired.")
	Lobby.finalize_client_join_after_webrtc()
	_on_client_join_ui_ready()


func _on_client_join_ui_ready() -> void:
	if multiplayer.multiplayer_peer == null or multiplayer.is_server():
		return
	_set_lobby_state(LobbyState.CLIENT)
	Lobby.request_lobby_snapshot.rpc_id(1)
	Lobby.request_game_mode_snapshot.rpc_id(1)
	Lobby.request_lobby_difficulty_snapshot.rpc_id(1)
	Lobby.request_selected_mission_snapshot.rpc_id(1)


func _on_connection_failed() -> void:
	status_label.text = "Connection failed."
	_set_lobby_state(LobbyState.NORMAL)


func _on_server_disconnected() -> void:
	if is_instance_valid(status_label):
		status_label.text = "Disconnected from server."
	_set_lobby_state(LobbyState.NORMAL)


func _update_mission_record_label() -> void:
	if not is_instance_valid(mission_record_label):
		return
	mission_record_label.visible = false
	mission_record_label.text = "Missions Passed: %d | Failed: %d" % [Lobby.missions_passed_count, Lobby.missions_failed_count]
