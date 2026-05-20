extends Control

enum LobbyState { NORMAL, HOSTING, CLIENT }

@onready var host_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/HostButton
@onready var start_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/StartButton
@onready var join_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/JoinButton
@onready var ip_edit: LineEdit = $CenterContainer/ScrollContainer/VBoxContainer/IPEdit
@onready var players_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/PlayersLabel
@onready var mission_record_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionRecordLabel
@onready var player_list: ItemList = $CenterContainer/ScrollContainer/VBoxContainer/PlayerList
@onready var status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/StatusLabel
@onready var name_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/NameLabel
@onready var name_edit: LineEdit = $CenterContainer/ScrollContainer/VBoxContainer/NameEdit
@onready var game_mode_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/GameModeLabel
@onready var game_mode_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/GameModeOption
@onready var difficulty_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/DifficultyLabel
@onready var difficulty_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/DifficultyOption
@onready var skill_level_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/SkillLevelLabel
@onready var skill_level_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/SkillLevelOption
@onready var mission_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionLabel
@onready var mission_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/MissionOption
@onready var briefcase_carrier_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/BriefcaseCarrierLabel
@onready var briefcase_carrier_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/BriefcaseCarrierOption
@onready var role_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/RoleLabel
@onready var role_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/RoleOption
@onready var full_game_status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/FullGameStatusLabel
@onready var full_game_status_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/FullGameStatusOption
@onready var color_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/ColorLabel
@onready var color_list: ItemList = $CenterContainer/ScrollContainer/VBoxContainer/ColorList

var _last_lobby_sig: int = -1
var _lobby_live_timer: Timer
var _suppress_name_edit_events: bool = false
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


func _ready() -> void:
	_lobby_live_timer = Timer.new()
	_lobby_live_timer.wait_time = 0.12
	_lobby_live_timer.timeout.connect(_on_lobby_live_poll)
	add_child(_lobby_live_timer)

	host_button.pressed.connect(_on_host_pressed)
	start_button.pressed.connect(_on_start_pressed)
	join_button.pressed.connect(_on_join_pressed)
	name_edit.text_submitted.connect(_on_name_submitted)
	name_edit.focus_exited.connect(_on_name_focus_exited)
	name_edit.text_changed.connect(_on_name_changed)
	game_mode_option.item_selected.connect(_on_game_mode_selected)
	difficulty_option.item_selected.connect(_on_difficulty_selected)
	skill_level_option.item_selected.connect(_on_skill_level_selected)
	mission_option.item_selected.connect(_on_mission_selected)
	briefcase_carrier_option.item_selected.connect(_on_briefcase_carrier_selected)
	role_option.item_selected.connect(_on_role_selected)
	color_list.item_selected.connect(_on_color_item_selected)
	color_list.item_clicked.connect(_on_color_item_clicked)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	Lobby.server_disconnected.connect(_on_server_disconnected)
	Lobby.lobby_players_updated.connect(_on_lobby_players_updated)
	Lobby.game_mode_updated.connect(_on_game_mode_updated)
	Lobby.lobby_difficulty_updated.connect(_on_lobby_difficulty_updated)
	Lobby.mission_selection_updated.connect(_on_mission_selection_updated)
	Lobby.mission_results_updated.connect(_on_mission_results_updated)
	_setup_role_option()
	_setup_difficulty_option()
	_setup_skill_level_option()
	_refresh_color_options()
	_set_name_edit_text_safely(str(Lobby.player_info.get("name", "Player")))
	if Lobby.show_round_lobby_on_next_main_load:
		Lobby.show_round_lobby_on_next_main_load = false
		_restore_or_set_initial_lobby_state()
	else:
		_set_lobby_state(LobbyState.NORMAL)


func _set_lobby_state(state: LobbyState) -> void:
	match state:
		LobbyState.NORMAL:
			_last_lobby_sig = -1
			if _lobby_live_timer:
				_lobby_live_timer.stop()
			host_button.visible = true
			start_button.visible = false
			join_button.visible = true
			ip_edit.visible = true
			players_label.visible = false
			player_list.visible = false
			name_label.visible = false
			name_edit.visible = false
			game_mode_label.visible = false
			game_mode_option.visible = false
			difficulty_label.visible = false
			difficulty_option.visible = false
			skill_level_label.visible = false
			skill_level_option.visible = false
			mission_label.visible = false
			mission_option.visible = false
			briefcase_carrier_label.visible = false
			briefcase_carrier_option.visible = false
			role_label.visible = false
			role_option.visible = false
			full_game_status_label.visible = false
			full_game_status_option.visible = false
			player_list.clear()
		LobbyState.HOSTING:
			_last_lobby_sig = -1
			if _lobby_live_timer:
				_lobby_live_timer.start()
			host_button.visible = false
			start_button.visible = true
			_update_start_button_text()
			join_button.visible = false
			ip_edit.visible = false
			players_label.visible = true
			player_list.visible = true
			name_label.visible = true
			name_edit.visible = true
			game_mode_label.visible = true
			game_mode_option.visible = true
			difficulty_label.visible = true
			difficulty_option.visible = true
			skill_level_label.visible = true
			skill_level_option.visible = true
			_apply_host_game_mode_ui()
			_sync_difficulty_from_lobby()
			_sync_skill_level_from_player_info()
			_update_role_ui_visibility()
			_update_full_game_status_ui_visibility()
			_refresh_lobby_lists_and_colors()
		LobbyState.CLIENT:
			_last_lobby_sig = -1
			if _lobby_live_timer:
				_lobby_live_timer.start()
			host_button.visible = false
			start_button.visible = false
			join_button.visible = false
			ip_edit.visible = false
			players_label.visible = true
			player_list.visible = true
			name_label.visible = true
			name_edit.visible = true
			game_mode_label.visible = false
			game_mode_option.visible = false
			difficulty_label.visible = false
			difficulty_option.visible = false
			skill_level_label.visible = true
			skill_level_option.visible = true
			mission_label.visible = false
			mission_option.visible = false
			briefcase_carrier_label.visible = false
			briefcase_carrier_option.visible = false
			_sync_skill_level_from_player_info()
			_update_role_ui_visibility()
			_update_full_game_status_ui_visibility()
			_refresh_lobby_lists_and_colors()
	_update_color_lobby_hint()
	_update_mission_record_label()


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
	_refresh_player_list()
	_refresh_color_options()


func _refresh_player_list() -> void:
	player_list.clear()
	var peer_ids := Lobby.players.keys()
	peer_ids.sort()
	for peer_id in peer_ids:
		var info: Dictionary = Lobby.players[peer_id]
		var name_str: String = info.get("name", "Player")
		var color_name: String = info.get("color", "Cyan")
		var label: String = "Player %d: %s (%s)" % [peer_id, name_str, color_name]
		if peer_id == 1:
			label += " (Host)"
		player_list.add_item(label)
	_refresh_briefcase_carrier_option()


func _on_lobby_players_updated() -> void:
	_sync_local_player_info_from_lobby_dict()
	_refresh_lobby_lists_and_colors()
	_last_lobby_sig = Lobby.lobby_players_signature()


func _sync_local_player_info_from_lobby_dict() -> void:
	if multiplayer.multiplayer_peer == null:
		return
	var pid: int = multiplayer.get_unique_id()
	if not Lobby.players.has(pid):
		return
	# Host keeps `player_info` and `players[1]` as the same reference from create_game.
	if multiplayer.is_server() and pid == 1:
		if is_instance_valid(name_edit) and not name_edit.has_focus():
			_set_name_edit_text_safely(str(Lobby.player_info.get("name", "Player")))
		return
	Lobby.player_info = Lobby.players[pid].duplicate(true)
	_sync_role_from_player_info()
	_sync_full_game_status_from_player_info()
	_sync_skill_level_from_player_info()
	if is_instance_valid(name_edit) and not name_edit.has_focus():
		_set_name_edit_text_safely(str(Lobby.player_info.get("name", "Player")))


func _setup_role_option() -> void:
	role_option.clear()
	for role_name in ROLE_OPTIONS:
		role_option.add_item(role_name)


func _setup_difficulty_option() -> void:
	difficulty_option.clear()
	for difficulty_name in Lobby.LOBBY_DIFFICULTY_OPTIONS:
		difficulty_option.add_item(difficulty_name)


func _setup_skill_level_option() -> void:
	skill_level_option.clear()
	for skill_name in Lobby.LOBBY_SKILL_LEVEL_OPTIONS:
		skill_level_option.add_item(skill_name)


func _sync_difficulty_from_lobby() -> void:
	if not is_instance_valid(difficulty_option):
		return
	difficulty_option.set_block_signals(true)
	var current: String = Lobby.lobby_difficulty
	var idx: int = Lobby.LOBBY_DIFFICULTY_OPTIONS.find(current)
	if idx < 0:
		idx = Lobby.LOBBY_DIFFICULTY_OPTIONS.find(Lobby.LOBBY_DIFFICULTY_DEFAULT)
	if idx < 0:
		idx = 0
	difficulty_option.selected = idx
	difficulty_option.set_block_signals(false)


func _sync_skill_level_from_player_info() -> void:
	if not is_instance_valid(skill_level_option):
		return
	skill_level_option.set_block_signals(true)
	var current: String = Lobby.normalize_lobby_skill_level(str(Lobby.player_info.get("skill_level", "")))
	var idx: int = Lobby.LOBBY_SKILL_LEVEL_OPTIONS.find(current)
	if idx < 0:
		idx = Lobby.LOBBY_SKILL_LEVEL_OPTIONS.find(Lobby.LOBBY_SKILL_LEVEL_DEFAULT)
	if idx < 0:
		idx = 0
	skill_level_option.selected = idx
	skill_level_option.set_block_signals(false)
	_sync_role_from_player_info()


func _sync_role_from_player_info() -> void:
	if not is_instance_valid(role_option):
		return
	var role_name: String = str(Lobby.player_info.get("role", ROLE_OPTIONS[0]))
	var idx: int = ROLE_OPTIONS.find(role_name)
	if idx < 0:
		idx = 0
		Lobby.player_info["role"] = ROLE_OPTIONS[idx]
	role_option.set_block_signals(true)
	role_option.selected = idx
	role_option.set_block_signals(false)


func _setup_full_game_status_option() -> void:
	full_game_status_option.clear()
	for status_name in FULL_GAME_STATUS_OPTIONS:
		full_game_status_option.add_item(status_name)
	_sync_full_game_status_from_player_info()


func _sync_full_game_status_from_player_info() -> void:
	if not is_instance_valid(full_game_status_option):
		return
	var status_name: String = str(Lobby.player_info.get("full_game_status", FULL_GAME_STATUS_OPTIONS[0]))
	var idx: int = FULL_GAME_STATUS_OPTIONS.find(status_name)
	if idx < 0:
		idx = 0
		Lobby.player_info["full_game_status"] = FULL_GAME_STATUS_OPTIONS[idx]
	full_game_status_option.set_block_signals(true)
	full_game_status_option.selected = idx
	full_game_status_option.set_block_signals(false)


func _on_name_changed(new_text: String) -> void:
	if _suppress_name_edit_events:
		return
	var trimmed := new_text.strip_edges()
	Lobby.player_info["name"] = trimmed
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
		var inf: Variant = Lobby.players[k]
		if inf is Dictionary and str((inf as Dictionary).get("color", "")) == color_name:
			return true
	return false


func _first_available_color_index(local_peer_id: int) -> int:
	for i in Lobby.PLAYER_COLOR_NAMES.size():
		var cname: String = Lobby.PLAYER_COLOR_NAMES[i]
		if not _is_color_taken_by_another_player(local_peer_id, cname):
			return i
	return 0


func _refresh_color_options() -> void:
	var local_id: int = multiplayer.get_unique_id() if multiplayer.multiplayer_peer != null else 0
	color_list.set_block_signals(true)
	color_list.clear()
	for i in Lobby.PLAYER_COLOR_NAMES.size():
		var cname: String = Lobby.PLAYER_COLOR_NAMES[i]
		var taken_by_other: bool = _is_color_taken_by_another_player(local_id, cname)
		var label: String = cname
		if taken_by_other:
			label = "%s  (in use)" % cname
		color_list.add_item(label)
		color_list.set_item_disabled(i, taken_by_other)
	# Disabled rows use theme font_disabled_color — clearly not choosable.
	color_list.add_theme_color_override("font_disabled_color", Color(0.38, 0.38, 0.42))
	color_list.add_theme_color_override("font_color", Color(0.92, 0.92, 0.95))
	var current_name := str(Lobby.player_info.get("color", "Cyan"))
	var idx: int = Lobby.PLAYER_COLOR_NAMES.find(current_name)
	if idx < 0:
		idx = 0
	if color_list.is_item_disabled(idx):
		idx = _first_available_color_index(local_id)
		Lobby.player_info["color"] = Lobby.PLAYER_COLOR_NAMES[idx]
		Lobby.sync_local_player_info_to_session()
	color_list.select(idx)
	color_list.ensure_current_is_visible()
	color_list.set_block_signals(false)
	Lobby.player_info["color"] = Lobby.PLAYER_COLOR_NAMES[idx]


func _on_color_item_clicked(index: int, at_position: Vector2, mouse_button_index: int) -> void:
	if index < 0 or index >= Lobby.PLAYER_COLOR_NAMES.size():
		return
	if mouse_button_index != MOUSE_BUTTON_LEFT:
		return
	if color_list.is_item_disabled(index):
		# Block choosing taken colors (ItemList may still emit on some builds).
		_reassert_valid_color_selection()


func _on_color_item_selected(index: int) -> void:
	if index < 0 or index >= Lobby.PLAYER_COLOR_NAMES.size():
		return
	if color_list.is_item_disabled(index):
		_reassert_valid_color_selection()
		return
	Lobby.player_info["color"] = Lobby.PLAYER_COLOR_NAMES[index]
	Lobby.sync_local_player_info_to_session()


func _reassert_valid_color_selection() -> void:
	var local_id: int = multiplayer.get_unique_id() if multiplayer.multiplayer_peer != null else 0
	var idx: int = Lobby.PLAYER_COLOR_NAMES.find(str(Lobby.player_info.get("color", "Cyan")))
	if idx < 0:
		idx = 0
	if color_list.is_item_disabled(idx):
		idx = _first_available_color_index(local_id)
		Lobby.player_info["color"] = Lobby.PLAYER_COLOR_NAMES[idx]
		Lobby.sync_local_player_info_to_session()
	color_list.set_block_signals(true)
	color_list.select(idx)
	color_list.ensure_current_is_visible()
	color_list.set_block_signals(false)


func _update_briefcase_ui_visibility() -> void:
	var show_briefcase := Lobby.mission_id_uses_briefcase(mission_option.selected + 1)
	briefcase_carrier_label.visible = show_briefcase
	briefcase_carrier_option.visible = show_briefcase


func _is_single_mission_mode() -> bool:
	return game_mode_option.selected == 1


func _apply_host_game_mode_ui() -> void:
	if not multiplayer.is_server():
		return
	var single_mode := _is_single_mission_mode()
	Lobby.set_single_mission_mode(single_mode)
	_update_start_button_text()
	mission_label.visible = single_mode
	mission_option.visible = single_mode
	_update_role_ui_visibility()
	if single_mode:
		mission_option.selected = Lobby.selected_mission - 1
		_update_briefcase_ui_visibility()
	else:
		# Full Game: mission picker hidden; start from Mission 1.
		Lobby.set_selected_mission(1)
		mission_option.selected = 0
		briefcase_carrier_label.visible = false
		briefcase_carrier_option.visible = false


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


func _on_lobby_difficulty_updated(_difficulty: String) -> void:
	if multiplayer.is_server():
		_sync_difficulty_from_lobby()


func _on_game_mode_updated(_single_mission_enabled: bool) -> void:
	_update_start_button_text()
	_update_role_ui_visibility()
	_update_full_game_status_ui_visibility()


func _on_mission_selection_updated(selected_mission_id: int) -> void:
	if is_instance_valid(mission_option):
		mission_option.selected = clampi(selected_mission_id, 1, 3) - 1


func _on_mission_results_updated(_passed_count: int, _failed_count: int) -> void:
	_update_mission_record_label()


func _update_role_ui_visibility() -> void:
	var is_in_lobby: bool = multiplayer.multiplayer_peer != null
	var show_role: bool = is_in_lobby and Lobby.single_mission_mode
	role_label.visible = show_role
	role_option.visible = show_role
	if show_role:
		_sync_role_from_player_info()


func _update_full_game_status_ui_visibility() -> void:
	# Full Game status is assigned later; players do not pick it in lobby.
	full_game_status_label.visible = false
	full_game_status_option.visible = false


func _refresh_briefcase_carrier_option() -> void:
	briefcase_carrier_option.clear()
	var peer_ids := Lobby.players.keys()
	peer_ids.sort()
	var select_idx := 0
	var item_added := false
	for i in peer_ids.size():
		var pid: int = peer_ids[i]
		var info: Dictionary = Lobby.players[pid]
		if _is_support_role_info(info):
			continue
		var name_str: String = info.get("name", "Player")
		briefcase_carrier_option.add_item("Player %d: %s" % [pid, name_str], pid)
		item_added = true
		if pid == Lobby.briefcase_carrier_peer_id:
			select_idx = briefcase_carrier_option.item_count - 1
	if item_added:
		briefcase_carrier_option.selected = select_idx
		Lobby.briefcase_carrier_peer_id = briefcase_carrier_option.get_item_id(select_idx)
	else:
		Lobby.briefcase_carrier_peer_id = 0


func _is_support_role_info(info: Dictionary) -> bool:
	var role_name: String = str(info.get("role", "")).to_lower()
	return role_name.find("support") != -1


func _on_mission_selected(_index: int) -> void:
	if not multiplayer.is_server():
		return
	if not _is_single_mission_mode():
		return
	Lobby.set_selected_mission(mission_option.selected + 1)
	_update_briefcase_ui_visibility()
	_refresh_briefcase_carrier_option()
	if briefcase_carrier_option.item_count > 0:
		Lobby.briefcase_carrier_peer_id = briefcase_carrier_option.get_item_id(briefcase_carrier_option.selected)
	else:
		Lobby.briefcase_carrier_peer_id = 0


func _on_briefcase_carrier_selected(index: int) -> void:
	if not multiplayer.is_server():
		return
	Lobby.briefcase_carrier_peer_id = briefcase_carrier_option.get_item_id(index)


func _on_role_selected(index: int) -> void:
	if index < 0 or index >= ROLE_OPTIONS.size():
		return
	Lobby.player_info["role"] = ROLE_OPTIONS[index]
	if multiplayer.multiplayer_peer != null:
		Lobby.sync_local_player_info_to_session()
	_refresh_briefcase_carrier_option()


func _on_host_pressed() -> void:
	var err = Lobby.create_game()
	if err != OK:
		status_label.text = "Failed to create game: %s" % error_string(err)
		return
	status_label.text = "Hosting. Click Start when ready."
	_set_lobby_state(LobbyState.HOSTING)


func _on_start_pressed() -> void:
	if Lobby.single_mission_mode:
		Lobby.load_game.rpc("res://game.tscn")
	else:
		Lobby.assign_full_game_primary_states_if_needed()
		Lobby.assign_full_game_player_order_if_needed()
		Lobby.assign_full_game_captain_if_needed()
		Lobby.assign_full_game_mission_states_if_needed()
		Lobby.load_game.rpc("res://full_game_lobby.tscn")


func _on_join_pressed() -> void:
	var address = ip_edit.text.strip_edges()
	if address.is_empty():
		address = Lobby.DEFAULT_SERVER_IP
	var err = Lobby.join_game(address)
	if err != OK:
		status_label.text = "Failed to join: %s" % error_string(err)
		return
	status_label.text = "Joining..."


func _on_connected_to_server() -> void:
	status_label.text = "Waiting for host to start."
	Lobby.request_mission_results_snapshot.rpc_id(1)
	Lobby.request_lobby_difficulty_snapshot.rpc_id(1)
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
