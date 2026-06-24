extends Control

@onready var title_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/TitleLabel
@onready var result_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/ResultLabel
@onready var mission_record_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionRecordLabel
@onready var humans_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/HumansLabel
@onready var hybrids_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/HybridsLabel
@onready var player_order_ring: FullGamePlayerOrderRing = $CenterContainer/ScrollContainer/VBoxContainer/PlayerOrderRing
@onready var same_group_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/SameGroupButton
@onready var new_players_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/NewPlayersButton
@onready var status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/StatusLabel


func _ready() -> void:
	LobbyUiStyle.apply_fonts(self)
	MusicManager.stop_all()
	same_group_button.pressed.connect(_on_same_group_pressed)
	new_players_button.pressed.connect(_on_new_players_pressed)
	Lobby.lobby_players_updated.connect(_on_lobby_players_updated)
	Lobby.full_game_player_order_updated.connect(_on_full_game_player_order_updated)
	Lobby.revealed_primary_states_updated.connect(_on_revealed_primary_states_updated)
	Lobby.mission_results_updated.connect(_on_mission_results_updated)
	if _has_multiplayer_peer() and not multiplayer.is_server():
		Lobby.request_lobby_snapshot.rpc_id(1)
		Lobby.request_full_game_player_order_snapshot.rpc_id(1)
		Lobby.request_revealed_primary_states_snapshot.rpc_id(1)
		Lobby.request_mission_results_snapshot.rpc_id(1)
		Lobby.request_full_game_round_activity_history_snapshot.rpc_id(1)
	_refresh_ui()


func _refresh_ui() -> void:
	title_label.text = "Final Results"
	result_label.text = "Hybrids Win"
	mission_record_label.text = "Missions Passed: %d | Failed: %d" % [Lobby.missions_passed_count, Lobby.missions_failed_count]
	var humans: Array[String] = []
	var hybrids: Array[String] = []
	if player_order_ring != null:
		player_order_ring.refresh()
	var peer_ids := Lobby.players.keys()
	peer_ids.sort()
	for peer_id in peer_ids:
		var pid: int = int(peer_id)
		var info: Dictionary = Lobby.players[pid] if Lobby.players[pid] is Dictionary else {}
		var name_str: String = str(info.get("name", "")).strip_edges()
		if name_str.is_empty():
			name_str = "Player %d" % pid
		var state_name: String = Lobby.get_revealed_primary_state_for_peer(pid)
		if Lobby.is_hybrid_primary_state(state_name):
			hybrids.append(name_str)
		else:
			humans.append(name_str)
	humans.sort()
	hybrids.sort()
	humans_label.text = "Humans: %s" % (", ".join(humans) if not humans.is_empty() else "None")
	hybrids_label.text = "Hybrids: %s" % (", ".join(hybrids) if not hybrids.is_empty() else "None")
	var can_choose: bool = Lobby.is_local_post_game_exit_chooser()
	same_group_button.visible = can_choose
	new_players_button.visible = can_choose
	if can_choose:
		status_label.text = "Same Group keeps everyone connected for a new game. New Players returns to Join/Host."
	else:
		status_label.text = _waiting_for_chooser_status_text()


func _waiting_for_chooser_status_text() -> String:
	if Lobby.party_lobby_mode and Lobby.party_first_client_peer_id != 0:
		var host_name := Lobby.get_lobby_player_display_name(Lobby.PARTY_HOST_PEER_ID)
		var first_name := Lobby.get_lobby_player_display_name(Lobby.party_first_client_peer_id)
		return "Waiting for %s or %s to choose." % [host_name, first_name]
	return "Waiting for host to choose."


func _on_same_group_pressed() -> void:
	if not Lobby.is_local_post_game_exit_chooser():
		return
	if multiplayer.is_server():
		Lobby.server_same_group_rematch()
	else:
		Lobby.request_party_same_group_rematch.rpc_id(1)


func _on_new_players_pressed() -> void:
	if not Lobby.is_local_post_game_exit_chooser():
		return
	if multiplayer.is_server():
		Lobby.server_new_players_lobby()
	else:
		Lobby.request_party_new_players_lobby.rpc_id(1)


func _on_lobby_players_updated() -> void:
	_refresh_ui()


func _on_full_game_player_order_updated() -> void:
	_refresh_ui()


func _on_revealed_primary_states_updated() -> void:
	_refresh_ui()


func _on_mission_results_updated(_passed_count: int, _failed_count: int) -> void:
	_refresh_ui()


func _has_multiplayer_peer() -> bool:
	if not is_inside_tree():
		return false
	var tree := get_tree()
	if tree == null:
		return false
	var mp := tree.get_multiplayer()
	if mp == null:
		return false
	return mp.multiplayer_peer != null
