extends Control

enum LobbyState { NORMAL, HOSTING, CLIENT }

@onready var host_button: Button = $CenterContainer/VBoxContainer/HostButton
@onready var start_button: Button = $CenterContainer/VBoxContainer/StartButton
@onready var join_button: Button = $CenterContainer/VBoxContainer/JoinButton
@onready var ip_edit: LineEdit = $CenterContainer/VBoxContainer/IPEdit
@onready var players_label: Label = $CenterContainer/VBoxContainer/PlayersLabel
@onready var player_list: ItemList = $CenterContainer/VBoxContainer/PlayerList
@onready var status_label: Label = $CenterContainer/VBoxContainer/StatusLabel
@onready var mission_label: Label = $CenterContainer/VBoxContainer/MissionLabel
@onready var mission_option: OptionButton = $CenterContainer/VBoxContainer/MissionOption
@onready var briefcase_carrier_label: Label = $CenterContainer/VBoxContainer/BriefcaseCarrierLabel
@onready var briefcase_carrier_option: OptionButton = $CenterContainer/VBoxContainer/BriefcaseCarrierOption
@onready var color_label: Label = $CenterContainer/VBoxContainer/ColorLabel
@onready var color_list: ItemList = $CenterContainer/VBoxContainer/ColorList

var _last_lobby_sig: int = -1
var _lobby_live_timer: Timer


func _ready() -> void:
	_lobby_live_timer = Timer.new()
	_lobby_live_timer.wait_time = 0.12
	_lobby_live_timer.timeout.connect(_on_lobby_live_poll)
	add_child(_lobby_live_timer)

	host_button.pressed.connect(_on_host_pressed)
	start_button.pressed.connect(_on_start_pressed)
	join_button.pressed.connect(_on_join_pressed)
	mission_option.item_selected.connect(_on_mission_selected)
	briefcase_carrier_option.item_selected.connect(_on_briefcase_carrier_selected)
	color_list.item_selected.connect(_on_color_item_selected)
	color_list.item_clicked.connect(_on_color_item_clicked)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	Lobby.server_disconnected.connect(_on_server_disconnected)
	Lobby.lobby_players_updated.connect(_on_lobby_players_updated)
	_refresh_color_options()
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
			mission_label.visible = false
			mission_option.visible = false
			briefcase_carrier_label.visible = false
			briefcase_carrier_option.visible = false
			player_list.clear()
		LobbyState.HOSTING:
			_last_lobby_sig = -1
			if _lobby_live_timer:
				_lobby_live_timer.start()
			host_button.visible = false
			start_button.visible = true
			join_button.visible = false
			ip_edit.visible = false
			players_label.visible = true
			player_list.visible = true
			mission_label.visible = true
			mission_option.visible = true
			mission_option.selected = Lobby.selected_mission - 1
			_update_briefcase_ui_visibility()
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
			mission_label.visible = false
			mission_option.visible = false
			briefcase_carrier_label.visible = false
			briefcase_carrier_option.visible = false
			_refresh_lobby_lists_and_colors()
	_update_color_lobby_hint()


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
	if multiplayer.multiplayer_peer == null:
		color_label.text = "Player color (Host or Join to see what others picked):"
	else:
		color_label.text = "Player color (list updates live as players choose):"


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
		return
	Lobby.player_info = Lobby.players[pid].duplicate(true)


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
	var mission_2 := (mission_option.selected + 1) == 2
	briefcase_carrier_label.visible = mission_2
	briefcase_carrier_option.visible = mission_2


func _refresh_briefcase_carrier_option() -> void:
	briefcase_carrier_option.clear()
	var peer_ids := Lobby.players.keys()
	peer_ids.sort()
	var select_idx := 0
	for i in peer_ids.size():
		var pid: int = peer_ids[i]
		var info: Dictionary = Lobby.players[pid]
		var name_str: String = info.get("name", "Player")
		briefcase_carrier_option.add_item("Player %d: %s" % [pid, name_str], pid)
		if pid == Lobby.briefcase_carrier_peer_id:
			select_idx = i
	if briefcase_carrier_option.item_count > 0:
		briefcase_carrier_option.selected = select_idx


func _on_mission_selected(_index: int) -> void:
	if not multiplayer.is_server():
		return
	Lobby.selected_mission = mission_option.selected + 1
	_update_briefcase_ui_visibility()
	_refresh_briefcase_carrier_option()
	if briefcase_carrier_option.item_count > 0:
		Lobby.briefcase_carrier_peer_id = briefcase_carrier_option.get_item_id(briefcase_carrier_option.selected)


func _on_briefcase_carrier_selected(index: int) -> void:
	if not multiplayer.is_server():
		return
	Lobby.briefcase_carrier_peer_id = briefcase_carrier_option.get_item_id(index)


func _on_host_pressed() -> void:
	var err = Lobby.create_game()
	if err != OK:
		status_label.text = "Failed to create game: %s" % error_string(err)
		return
	status_label.text = "Hosting. Click Start when ready."
	_set_lobby_state(LobbyState.HOSTING)


func _on_start_pressed() -> void:
	Lobby.load_game.rpc("res://game.tscn")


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
	_set_lobby_state(LobbyState.CLIENT)


func _on_connection_failed() -> void:
	status_label.text = "Connection failed."
	_set_lobby_state(LobbyState.NORMAL)


func _on_server_disconnected() -> void:
	if is_instance_valid(status_label):
		status_label.text = "Disconnected from server."
	_set_lobby_state(LobbyState.NORMAL)
