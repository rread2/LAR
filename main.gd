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
@onready var skill_level_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/SkillLevelLabel
@onready var skill_level_choice_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/SkillLevelChoiceRow
@onready var control_scheme_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/ControlSchemeLabel
@onready var control_scheme_choice_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/ControlSchemeChoiceRow
@onready var mission_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionLabel
@onready var mission_choice_row: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/MissionChoiceRow
@onready var briefcase_carrier_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/BriefcaseCarrierLabel
@onready var briefcase_carrier_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/BriefcaseCarrierPickRow
@onready var role_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/RoleLabel
@onready var role_choice_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/RoleChoiceRow
@onready var full_game_status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/FullGameStatusLabel
@onready var full_game_status_choice_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/FullGameStatusChoiceRow
@onready var color_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/ColorLabel
@onready var color_pick_rows: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/ColorPickRows
@onready var lobby_scroll: ScrollContainer = $CenterContainer/ScrollContainer
@onready var lobby_vbox: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer
@onready var initial_layout_top_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/InitialLayoutTopSpacer
@onready var initial_layout_bottom_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/InitialLayoutBottomSpacer
@onready var host_name_section_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/HostNameSectionSpacer

var _last_lobby_sig: int = -1
var _lobby_live_timer: Timer
var _lobby_state: LobbyState = LobbyState.NORMAL
var _suppress_name_edit_events: bool = false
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
const JOIN_MENU_BTN_WIDTH_FRAC := 0.40
const JOIN_MENU_BTN_HEIGHT_FRAC := 0.18
const JOIN_MENU_CODE_WIDTH_FRAC := 0.40
const JOIN_MENU_CODE_HEIGHT_FRAC := 0.15
const JOIN_MENU_MODE_BTN_WIDTH_FRAC := 0.20
const JOIN_MENU_MODE_BTN_HEIGHT_FRAC := 0.15
const HOSTING_LOBBY_SCROLL_MIN_SIZE := Vector2(840.0, 680.0)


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
	name_edit.focus_exited.connect(_on_name_focus_exited)
	name_edit.text_changed.connect(_on_name_changed)
	game_mode_choice_row.choice_selected.connect(_on_game_mode_selected)
	difficulty_choice_row.choice_selected.connect(_on_difficulty_selected)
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


func _on_main_resized() -> void:
	_sync_join_menu_viewport_layout()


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
		join_code_label.text = "Share join code: %s" % join_code
		join_code_label.visible = true
	status_label.text = (
		"Keep this tab open while players join, then click Start."
	)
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
	# Web: DisplayServer only updates Godot's internal clipboard, not the browser's.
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
	if not is_instance_valid(connection_log_text):
		return
	connection_log_text.text = "\n".join(_connection_log_lines)
	_refresh_connection_log_copy_button()
	if _lobby_state == LobbyState.NORMAL and _connection_log_lines.size() > 0:
		_set_connection_log_visible(true)
	if _lobby_state == LobbyState.NORMAL:
		call_deferred("_sync_join_menu_viewport_layout")
	call_deferred("_scroll_connection_log_to_bottom")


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
			skill_level_label.visible = false
			skill_level_choice_row.visible = false
			control_scheme_label.visible = false
			control_scheme_choice_row.visible = false
			mission_label.visible = false
			mission_choice_row.visible = false
			briefcase_carrier_label.visible = false
			briefcase_carrier_pick_row.visible = false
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
			_apply_host_profile_section_visibility()
			_sync_game_mode_from_lobby()
			_apply_host_game_mode_ui()
			_sync_difficulty_from_lobby()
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
			name_label.visible = true
			name_edit.visible = true
			game_mode_label.visible = false
			game_mode_choice_row.visible = false
			difficulty_label.visible = false
			difficulty_choice_row.visible = false
			skill_level_label.visible = true
			skill_level_choice_row.visible = true
			control_scheme_label.visible = true
			control_scheme_choice_row.visible = true
			mission_label.visible = false
			mission_choice_row.visible = false
			briefcase_carrier_label.visible = false
			briefcase_carrier_pick_row.visible = false
			_sync_skill_level_from_player_info()
			_sync_control_scheme_from_player_info()
			_update_role_ui_visibility()
			_update_full_game_status_ui_visibility()
			color_label.visible = true
			color_pick_rows.visible = true
			_refresh_lobby_lists_and_colors()
	_update_color_lobby_hint()
	_update_mission_record_label()
	_update_party_start_button_visibility()
	_update_initial_vertical_layout(state)
	if state == LobbyState.NORMAL:
		call_deferred("_sync_join_menu_viewport_layout")
	else:
		_configure_join_menu_scroll(false)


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
	var pad_host_code: bool = state == LobbyState.HOSTING
	if is_instance_valid(initial_layout_top_spacer):
		initial_layout_top_spacer.visible = center_initial or pad_host_code
		if pad_host_code:
			initial_layout_top_spacer.custom_minimum_size = Vector2(0.0, LobbyUiStyle.scroll_edge_padding())
		elif center_initial:
			pass
		else:
			initial_layout_top_spacer.custom_minimum_size = Vector2.ZERO
	if is_instance_valid(initial_layout_bottom_spacer):
		initial_layout_bottom_spacer.visible = center_initial
	if center_initial:
		call_deferred("_sync_join_menu_viewport_layout")
	elif not pad_host_code:
		if is_instance_valid(initial_layout_bottom_spacer):
			initial_layout_bottom_spacer.custom_minimum_size = Vector2.ZERO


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
	return _sum_visible_heights([title_label, host_button, join_code_edit, join_button, join_mode_choice_row, connection_log_copy_menu_button])


func _measure_initial_tail_height() -> float:
	return _sum_visible_heights([status_label, connection_log_label, connection_log_scroll, connection_log_copy_button])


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
	_sync_join_menu_vertical_spacers()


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
	else:
		lobby_scroll.custom_minimum_size = HOSTING_LOBBY_SCROLL_MIN_SIZE
		lobby_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_set_join_menu_scroll_margins(join_menu)


func _set_join_menu_scroll_margins(join_menu: bool) -> void:
	if not is_instance_valid(lobby_scroll):
		return
	var pad := 0 if join_menu else int(round(LobbyUiStyle.scroll_edge_padding()))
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
	var viewport_h: float = size.y
	if viewport_h < 1.0:
		return
	var menu_h: float = _measure_initial_menu_height()
	var tail_h: float = _measure_initial_tail_height()
	var free_h: float = viewport_h - menu_h - tail_h
	var pad: float = maxf(0.0, free_h * 0.5)
	initial_layout_top_spacer.custom_minimum_size = Vector2(0.0, pad)
	initial_layout_bottom_spacer.custom_minimum_size = Vector2(0.0, pad)


func _restore_or_set_initial_lobby_state() -> void:
	if multiplayer.multiplayer_peer == null:
		_set_lobby_state(LobbyState.NORMAL)
		return
	if multiplayer.is_server():
		status_label.text = "Hosting. Click Start when ready."
		_set_lobby_state(LobbyState.HOSTING)
	else:
		status_label.text = "Connected. Waiting for host to start."
		_set_lobby_state(LobbyState.CLIENT)
		Lobby.request_lobby_snapshot.rpc_id(1)
		Lobby.request_game_mode_snapshot.rpc_id(1)
		Lobby.request_lobby_difficulty_snapshot.rpc_id(1)
		Lobby.request_selected_mission_snapshot.rpc_id(1)


func _update_start_button_text() -> void:
	if not is_instance_valid(start_button):
		return
	if Lobby.single_mission_mode:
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
		party_start_bottom_spacer.visible = show_party_start
		if show_party_start:
			party_start_bottom_spacer.custom_minimum_size = Vector2(
				0.0, LobbyUiStyle.scroll_edge_padding()
			)
		else:
			party_start_bottom_spacer.custom_minimum_size = Vector2.ZERO


func _update_start_button_text_on(button: Button) -> void:
	if not is_instance_valid(button):
		return
	if Lobby.single_mission_mode:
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


func _on_lobby_players_updated() -> void:
	_sync_local_player_info_from_lobby_dict()
	_refresh_lobby_lists_and_colors()
	_update_party_start_button_visibility()
	_last_lobby_sig = Lobby.lobby_players_signature()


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
	game_mode_choice_row.setup_choices(PackedStringArray(["Full Game", "Single Mission"]))
	_sync_game_mode_from_lobby()


func _setup_mission_option() -> void:
	mission_choice_row.setup_choices(MISSION_CHOICE_LABELS)
	_sync_mission_from_lobby()


func _sync_mission_from_lobby() -> void:
	if not is_instance_valid(mission_choice_row):
		return
	mission_choice_row.set_suppress_signals(true)
	var max_id := SINGLE_MISSION_MAX_ID if Lobby.single_mission_mode else 4
	var mission_id := clampi(Lobby.selected_mission, 1, max_id)
	mission_choice_row.set_selected_index(mission_id - 1)
	mission_choice_row.set_suppress_signals(false)


func _sync_game_mode_from_lobby() -> void:
	if not is_instance_valid(game_mode_choice_row):
		return
	game_mode_choice_row.set_suppress_signals(true)
	var idx: int = 1 if Lobby.single_mission_mode else 0
	game_mode_choice_row.set_selected_index(idx)
	game_mode_choice_row.set_suppress_signals(false)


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


func _on_name_changed(new_text: String) -> void:
	if _suppress_name_edit_events:
		return
	Lobby.player_info["name"] = new_text
	if multiplayer.multiplayer_peer != null:
		Lobby.sync_local_player_info_to_session()


func _on_name_submitted(new_text: String) -> void:
	_commit_name_change(new_text)


func _on_name_focus_exited() -> void:
	_commit_name_change(name_edit.text)


func _commit_name_change(raw_name: String) -> void:
	var trimmed := raw_name.strip_edges()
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
	name_edit.text = value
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
	# Party host picks mission/roles; clients auto-get the briefcase at mission start.
	return not (Lobby.party_lobby_mode and Lobby.single_mission_mode)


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
	if not Lobby.party_lobby_mode or not Lobby.single_mission_mode:
		return
	if not Lobby.mission_id_uses_briefcase(_selected_mission_id_for_lobby_ui()):
		return
	var eligible_peer_ids: Array = _eligible_briefcase_carrier_peer_ids()
	var selected_pid: int = int(Lobby.briefcase_carrier_peer_id)
	if selected_pid != 0 and eligible_peer_ids.has(selected_pid):
		return
	selected_pid = int(eligible_peer_ids[0]) if eligible_peer_ids.size() > 0 else 0
	Lobby.briefcase_carrier_peer_id = selected_pid


func _update_briefcase_ui_visibility() -> void:
	var show_briefcase := _should_show_briefcase_carrier_picker()
	briefcase_carrier_label.visible = show_briefcase
	briefcase_carrier_pick_row.visible = show_briefcase
	if not show_briefcase:
		_auto_assign_party_briefcase_carrier()


func _is_single_mission_mode() -> bool:
	return game_mode_choice_row.get_selected_index() == 1


func _apply_host_game_mode_ui() -> void:
	if not multiplayer.is_server():
		return
	var single_mode := _is_single_mission_mode()
	Lobby.set_single_mission_mode(single_mode)
	_update_start_button_text()
	mission_label.visible = single_mode
	mission_choice_row.visible = single_mode
	_update_role_ui_visibility()
	if single_mode:
		var mission_id := clampi(Lobby.selected_mission, 1, SINGLE_MISSION_MAX_ID)
		if Lobby.selected_mission != mission_id:
			Lobby.set_selected_mission(mission_id)
		_sync_mission_from_lobby()
		_update_briefcase_ui_visibility()
	else:
		# Full Game: mission picker hidden; start from Mission 1.
		Lobby.set_selected_mission(1)
		_sync_mission_from_lobby()
		briefcase_carrier_label.visible = false
		briefcase_carrier_pick_row.visible = false


func _on_game_mode_selected(_index: int) -> void:
	if not multiplayer.is_server():
		return
	_apply_host_game_mode_ui()


func _on_difficulty_selected(index: int) -> void:
	if not multiplayer.is_server():
		return
	if index < 0 or index >= Lobby.LOBBY_DIFFICULTY_OPTIONS.size():
		return
	Lobby.set_lobby_difficulty(Lobby.LOBBY_DIFFICULTY_OPTIONS[index])


func _on_skill_level_selected(index: int) -> void:
	if index < 0 or index >= Lobby.LOBBY_SKILL_LEVEL_OPTIONS.size():
		return
	Lobby.player_info["skill_level"] = Lobby.LOBBY_SKILL_LEVEL_OPTIONS[index]
	if multiplayer.multiplayer_peer != null:
		Lobby.sync_local_player_info_to_session()
	_refresh_color_options()


func _on_lobby_difficulty_updated(_difficulty: String) -> void:
	if multiplayer.is_server():
		_sync_difficulty_from_lobby()


func _on_game_mode_updated(_single_mission_enabled: bool) -> void:
	_update_start_button_text()
	_update_role_ui_visibility()
	_update_full_game_status_ui_visibility()


func _on_mission_selection_updated(selected_mission_id: int) -> void:
	if is_instance_valid(mission_choice_row):
		var max_id := SINGLE_MISSION_MAX_ID if Lobby.single_mission_mode else 4
		mission_choice_row.set_suppress_signals(true)
		mission_choice_row.set_selected_index(clampi(selected_mission_id, 1, max_id) - 1)
		mission_choice_row.set_suppress_signals(false)


func _on_mission_results_updated(_passed_count: int, _failed_count: int) -> void:
	_update_mission_record_label()


func _update_role_ui_visibility() -> void:
	var is_in_lobby: bool = multiplayer.multiplayer_peer != null
	var is_party_host: bool = (
		is_in_lobby
		and Lobby.party_lobby_mode
		and multiplayer.is_server()
	)
	var show_role: bool = is_in_lobby and Lobby.single_mission_mode and not is_party_host
	role_label.visible = show_role
	role_choice_row.visible = show_role
	if show_role:
		_sync_role_from_player_info()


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
		Lobby.briefcase_carrier_peer_id = selected_pid
	elif selected_pid != 0 and not eligible_peer_ids.has(selected_pid):
		selected_pid = int(eligible_peer_ids[0]) if eligible_peer_ids.size() > 0 else 0
		Lobby.briefcase_carrier_peer_id = selected_pid
	briefcase_carrier_pick_row.setup_players(eligible_peer_ids, selected_pid)
	briefcase_carrier_pick_row.set_interactive(true)
	if eligible_peer_ids.is_empty():
		Lobby.briefcase_carrier_peer_id = 0


func _is_support_role_info(info: Dictionary) -> bool:
	var role_name: String = str(info.get("role", "")).to_lower()
	return role_name.find("support") != -1


func _on_mission_selected(_index: int) -> void:
	if not multiplayer.is_server():
		return
	if not _is_single_mission_mode():
		return
	Lobby.set_selected_mission(clampi(mission_choice_row.get_selected_index() + 1, 1, SINGLE_MISSION_MAX_ID))
	_update_briefcase_ui_visibility()
	if _should_show_briefcase_carrier_picker():
		_refresh_briefcase_carrier_option()
		if briefcase_carrier_pick_row.get_player_count() > 0:
			Lobby.briefcase_carrier_peer_id = briefcase_carrier_pick_row.get_selected_peer_id()
		else:
			Lobby.briefcase_carrier_peer_id = 0
	else:
		_auto_assign_party_briefcase_carrier()


func _on_briefcase_carrier_selected(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	Lobby.briefcase_carrier_peer_id = peer_id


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
	status_label.text = "Waiting for host to start."
	_set_lobby_state(LobbyState.CLIENT)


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
