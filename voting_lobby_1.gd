extends Control

@onready var title_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/TitleLabel
@onready var mission_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionLabel
@onready var mission_record_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionRecordLabel
@onready var captain_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/CaptainLabel
@onready var players_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/PlayersLabel
@onready var player_list: ItemList = $CenterContainer/ScrollContainer/VBoxContainer/PlayerListScroll/PlayerList
@onready var vote_choice_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/VoteChoiceOption
@onready var submit_vote_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/SubmitVoteButton
@onready var status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/StatusLabel

var _local_vote_choice: String = "Approve"


func _ready() -> void:
	submit_vote_button.pressed.connect(_on_submit_vote_pressed)
	vote_choice_option.item_selected.connect(_on_vote_choice_selected)
	Lobby.lobby_players_updated.connect(_on_lobby_players_updated)
	Lobby.mission_selection_updated.connect(_on_mission_selection_updated)
	Lobby.full_game_player_order_updated.connect(_on_full_game_player_order_updated)
	Lobby.captain_assignment_updated.connect(_on_captain_assignment_updated)
	Lobby.full_game_mission_states_updated.connect(_on_full_game_mission_states_updated)
	Lobby.full_game_vote_submissions_updated.connect(_on_full_game_vote_submissions_updated)
	Lobby.mission_results_updated.connect(_on_mission_results_updated)
	if multiplayer.is_server():
		Lobby.ensure_full_game_vote_progress_if_needed()
	if _has_multiplayer_peer() and not multiplayer.is_server():
		Lobby.request_lobby_snapshot.rpc_id(1)
		Lobby.request_selected_mission_snapshot.rpc_id(1)
		Lobby.request_full_game_player_order_snapshot.rpc_id(1)
		Lobby.request_captain_assignment_snapshot.rpc_id(1)
		Lobby.request_full_game_mission_states_snapshot.rpc_id(1)
		Lobby.request_full_game_vote_submissions_snapshot.rpc_id(1)
		Lobby.request_mission_results_snapshot.rpc_id(1)
		Lobby.request_full_game_round_activity_history_snapshot.rpc_id(1)
	_refresh_ui()


func _refresh_ui() -> void:
	title_label.text = "Voting Lobby 1"
	mission_label.text = "Upcoming mission: %d" % Lobby.selected_mission
	mission_record_label.text = "Missions Passed: %d | Failed: %d" % [Lobby.missions_passed_count, Lobby.missions_failed_count]
	players_label.text = "Players:"
	var captain_name: String = "Unassigned"
	if Lobby.captain_peer_id != 0 and Lobby.players.has(Lobby.captain_peer_id):
		var captain_info: Dictionary = Lobby.players[Lobby.captain_peer_id] if Lobby.players[Lobby.captain_peer_id] is Dictionary else {}
		captain_name = str(captain_info.get("name", "")).strip_edges()
		if captain_name.is_empty():
			captain_name = "Player %d" % Lobby.captain_peer_id
	captain_label.text = "Captain: %s" % captain_name
	player_list.clear()
	var peer_ids := Lobby.get_full_game_ordered_peer_ids()
	for peer_id in peer_ids:
		var info: Dictionary = Lobby.players[peer_id] if Lobby.players[peer_id] is Dictionary else {}
		var name_str: String = str(info.get("name", "Player")).strip_edges()
		if name_str.is_empty():
			name_str = "Player %d" % int(peer_id)
		var text := "Player %d: %s" % [int(peer_id), name_str]
		if int(peer_id) == 1:
			text += " (Host)"
		if Lobby.is_captain_peer(int(peer_id)):
			text += " (Captain)"
		text += " (Active State: %s)" % Lobby.get_full_game_mission_state_for_peer(int(peer_id))
		if Lobby.is_full_game_vote_submitted(int(peer_id)):
			text += " (Vote Submitted)"
		player_list.add_item(text)
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var local_submitted: bool = Lobby.is_full_game_vote_submitted(local_id)
	submit_vote_button.disabled = local_submitted
	vote_choice_option.disabled = local_submitted
	if local_submitted:
		status_label.text = "Vote submitted. Waiting for other players."
	else:
		status_label.text = "Submit your vote (%d/%d submitted)." % [Lobby.get_full_game_vote_submitted_count(), Lobby.get_full_game_vote_total_count()]


func _on_lobby_players_updated() -> void:
	_refresh_ui()


func _on_mission_selection_updated(_mission_id: int) -> void:
	_refresh_ui()


func _on_full_game_player_order_updated() -> void:
	_refresh_ui()


func _on_captain_assignment_updated() -> void:
	_refresh_ui()


func _on_full_game_mission_states_updated() -> void:
	_refresh_ui()


func _on_full_game_vote_submissions_updated() -> void:
	_refresh_ui()


func _on_mission_results_updated(_passed_count: int, _failed_count: int) -> void:
	_refresh_ui()


func _on_submit_vote_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if multiplayer.is_server():
		Lobby.submit_full_game_vote_for_peer(multiplayer.get_unique_id(), _local_vote_choice)
	else:
		Lobby.request_submit_full_game_vote.rpc_id(1, _local_vote_choice)


func _has_multiplayer_peer() -> bool:
	var tree := get_tree()
	if tree == null:
		return false
	var mp := tree.get_multiplayer()
	if mp == null:
		return false
	return mp.multiplayer_peer != null


func _on_vote_choice_selected(index: int) -> void:
	_local_vote_choice = "Reject" if index == 1 else "Approve"
