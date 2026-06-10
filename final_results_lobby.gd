extends Control

@onready var title_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/TitleLabel
@onready var result_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/ResultLabel
@onready var mission_record_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionRecordLabel
@onready var humans_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/HumansLabel
@onready var hybrids_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/HybridsLabel
@onready var player_order_ring: FullGamePlayerOrderRing = $CenterContainer/ScrollContainer/VBoxContainer/PlayerOrderRing
@onready var acknowledge_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/AcknowledgeButton
@onready var status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/StatusLabel


func _ready() -> void:
	LobbyUiStyle.apply_fonts(self)
	MusicManager.stop_all()
	acknowledge_button.pressed.connect(_on_acknowledge_pressed)
	Lobby.lobby_players_updated.connect(_on_lobby_players_updated)
	Lobby.full_game_player_order_updated.connect(_on_full_game_player_order_updated)
	Lobby.revealed_primary_states_updated.connect(_on_revealed_primary_states_updated)
	Lobby.mission_results_updated.connect(_on_mission_results_updated)
	acknowledge_button.visible = multiplayer.is_server()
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
	if multiplayer.is_server():
		status_label.text = "Host can acknowledge to end the game."
	else:
		status_label.text = "Waiting for host to end the game."


func _on_acknowledge_pressed() -> void:
	if not multiplayer.is_server():
		return
	_end_game_for_all.rpc()


@rpc("call_local", "reliable")
func _end_game_for_all() -> void:
	Lobby.remove_multiplayer_peer()
	get_tree().change_scene_to_file("res://main.tscn")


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
