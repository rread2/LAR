extends Control

@onready var title_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/TitleLabel
@onready var mission_record_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionRecordLabel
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
	title_label.text = "Game Over"
	mission_record_label.text = "Missions Passed: %d | Failed: %d" % [Lobby.missions_passed_count, Lobby.missions_failed_count]
	if player_order_ring != null:
		player_order_ring.refresh()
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
