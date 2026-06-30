extends Control

@onready var title_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/TitleLabel
@onready var mission_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionLabel
@onready var mission_record_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionRecordLabel
@onready var captain_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/CaptainLabel
@onready var failed_votes_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/FailedVotesLabel
@onready var no_confidence_reveal_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/NoConfidenceRevealLabel
@onready var hybrid_team_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/HybridTeamSection
@onready var hybrid_team_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/HybridTeamSection/HybridTeamBody
@onready var players_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/PlayersLabel
@onready var player_order_ring: FullGamePlayerOrderRing = $CenterContainer/ScrollContainer/VBoxContainer/PlayerOrderRing
@onready var vote_outcome_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/VoteOutcomeLabel
@onready var overturn_vote_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/OverturnVoteButton
@onready var start_mission_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/StartMissionButton
@onready var acknowledge_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/AcknowledgeButton
@onready var status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/StatusLabel
@onready var lobby_scroll: ScrollContainer = $CenterContainer/ScrollContainer
@onready var lobby_vbox: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer

var _column_layout: FullGameLobbyColumnLayout


func _ready() -> void:
	LobbyUiStyle.apply_fonts(self)
	start_mission_button.pressed.connect(_on_start_mission_pressed)
	overturn_vote_button.pressed.connect(_on_overturn_vote_pressed)
	acknowledge_button.pressed.connect(_on_acknowledge_pressed)
	Lobby.lobby_players_updated.connect(_on_lobby_players_updated)
	Lobby.mission_selection_updated.connect(_on_mission_selection_updated)
	Lobby.full_game_player_order_updated.connect(_on_full_game_player_order_updated)
	Lobby.captain_assignment_updated.connect(_on_captain_assignment_updated)
	Lobby.full_game_mission_states_updated.connect(_on_full_game_mission_states_updated)
	Lobby.full_game_vote_submissions_updated.connect(_on_full_game_vote_submissions_updated)
	Lobby.full_game_no_confidence_state_updated.connect(_on_full_game_no_confidence_state_updated)
	Lobby.full_game_recount_state_updated.connect(_on_full_game_recount_state_updated)
	Lobby.hybrid_team_roster_updated.connect(_on_hybrid_team_roster_updated)
	Lobby.primary_state_updated.connect(_on_primary_state_updated)
	Lobby.mission_results_updated.connect(_on_mission_results_updated)
	Lobby.full_game_round_activity_history_updated.connect(_on_full_game_round_activity_history_updated)
	Lobby.briefcase_carrier_updated.connect(_on_briefcase_carrier_updated)
	Lobby.full_game_consecutive_vote_failures_updated.connect(_on_full_game_consecutive_vote_failures_updated)
	if _has_multiplayer_peer() and not multiplayer.is_server():
		Lobby.request_lobby_snapshot.rpc_id(1)
		Lobby.request_primary_state_snapshot.rpc_id(1)
		Lobby.request_hybrid_team_roster_snapshot.rpc_id(1)
		Lobby.request_selected_mission_snapshot.rpc_id(1)
		Lobby.request_full_game_player_order_snapshot.rpc_id(1)
		Lobby.request_captain_assignment_snapshot.rpc_id(1)
		Lobby.request_full_game_mission_states_snapshot.rpc_id(1)
		Lobby.request_full_game_vote_submissions_snapshot.rpc_id(1)
		Lobby.request_mission_results_snapshot.rpc_id(1)
		Lobby.request_full_game_round_activity_history_snapshot.rpc_id(1)
		Lobby.request_briefcase_carrier_snapshot.rpc_id(1)
		Lobby.request_full_game_consecutive_vote_failures_snapshot.rpc_id(1)
	_column_layout = FullGameLobbyColumnLayout.new()
	_column_layout.setup_vote_results_three_column(self, lobby_scroll, lobby_vbox)
	resized.connect(_sync_column_layout)
	if is_instance_valid(lobby_scroll):
		lobby_scroll.resized.connect(_sync_column_layout)
	_refresh_ui()


func _sync_column_layout() -> void:
	if _column_layout != null:
		_column_layout.sync_viewport()


func _exit_tree() -> void:
	_disconnect_lobby_signals()


func _disconnect_lobby_signals() -> void:
	if Lobby.lobby_players_updated.is_connected(_on_lobby_players_updated):
		Lobby.lobby_players_updated.disconnect(_on_lobby_players_updated)
	if Lobby.mission_selection_updated.is_connected(_on_mission_selection_updated):
		Lobby.mission_selection_updated.disconnect(_on_mission_selection_updated)
	if Lobby.full_game_player_order_updated.is_connected(_on_full_game_player_order_updated):
		Lobby.full_game_player_order_updated.disconnect(_on_full_game_player_order_updated)
	if Lobby.captain_assignment_updated.is_connected(_on_captain_assignment_updated):
		Lobby.captain_assignment_updated.disconnect(_on_captain_assignment_updated)
	if Lobby.full_game_mission_states_updated.is_connected(_on_full_game_mission_states_updated):
		Lobby.full_game_mission_states_updated.disconnect(_on_full_game_mission_states_updated)
	if Lobby.full_game_vote_submissions_updated.is_connected(_on_full_game_vote_submissions_updated):
		Lobby.full_game_vote_submissions_updated.disconnect(_on_full_game_vote_submissions_updated)
	if Lobby.full_game_no_confidence_state_updated.is_connected(_on_full_game_no_confidence_state_updated):
		Lobby.full_game_no_confidence_state_updated.disconnect(_on_full_game_no_confidence_state_updated)
	if Lobby.full_game_recount_state_updated.is_connected(_on_full_game_recount_state_updated):
		Lobby.full_game_recount_state_updated.disconnect(_on_full_game_recount_state_updated)
	if Lobby.hybrid_team_roster_updated.is_connected(_on_hybrid_team_roster_updated):
		Lobby.hybrid_team_roster_updated.disconnect(_on_hybrid_team_roster_updated)
	if Lobby.primary_state_updated.is_connected(_on_primary_state_updated):
		Lobby.primary_state_updated.disconnect(_on_primary_state_updated)
	if Lobby.mission_results_updated.is_connected(_on_mission_results_updated):
		Lobby.mission_results_updated.disconnect(_on_mission_results_updated)
	if Lobby.full_game_round_activity_history_updated.is_connected(_on_full_game_round_activity_history_updated):
		Lobby.full_game_round_activity_history_updated.disconnect(_on_full_game_round_activity_history_updated)
	if Lobby.briefcase_carrier_updated.is_connected(_on_briefcase_carrier_updated):
		Lobby.briefcase_carrier_updated.disconnect(_on_briefcase_carrier_updated)
	if Lobby.full_game_consecutive_vote_failures_updated.is_connected(_on_full_game_consecutive_vote_failures_updated):
		Lobby.full_game_consecutive_vote_failures_updated.disconnect(_on_full_game_consecutive_vote_failures_updated)


func _refresh_ui() -> void:
	if not is_inside_tree():
		return
	title_label.text = Lobby.get_full_game_round_title()
	mission_label.text = "Upcoming mission: %d" % Lobby.selected_mission
	mission_record_label.text = "Missions Passed: %d | Failed: %d" % [Lobby.missions_passed_count, Lobby.missions_failed_count]
	var show_duty_stars: bool = not Lobby.single_mission_mode
	players_label.text = ""
	players_label.visible = false
	if is_instance_valid(captain_label):
		captain_label.visible = false
	failed_votes_label.text = "Failed Votes: %d" % Lobby.full_game_consecutive_vote_failures
	failed_votes_label.visible = show_duty_stars
	var reveal_line: String = Lobby.get_full_game_no_confidence_first_vote_reveal_line()
	no_confidence_reveal_label.text = reveal_line
	no_confidence_reveal_label.visible = not reveal_line.is_empty()
	_refresh_hybrid_team_roster_ui()
	if player_order_ring != null:
		player_order_ring.refresh(show_duty_stars, false, false, FullGamePlayerOrderRing.VOTE_LABEL_CHOICE, true)
	var peer_ids := Lobby.get_full_game_ordered_peer_ids()
	var approve_count: int = 0
	var reject_count: int = 0
	for peer_id in peer_ids:
		if Lobby.get_full_game_vote_choice(int(peer_id)) == "Approve":
			approve_count += 1
		else:
			reject_count += 1
	var vote_passes: bool = approve_count > reject_count
	vote_outcome_label.text = "VOTE SUCCEEDS" if vote_passes else "VOTE FAILS"
	vote_outcome_label.visible = true
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var show_overturn: bool = vote_passes and Lobby.full_game_recount_overturn_available_for_peer(local_id)
	overturn_vote_button.visible = show_overturn
	overturn_vote_button.disabled = not show_overturn
	var local_is_captain: bool = Lobby.is_captain_peer(local_id)
	start_mission_button.visible = vote_passes and local_is_captain
	acknowledge_button.visible = (not vote_passes) and local_is_captain
	if vote_passes:
		if local_is_captain:
			status_label.text = "Captain can start the mission."
		else:
			status_label.text = "Waiting for Captain to start mission."
	else:
		if local_is_captain:
			status_label.text = "Vote failed. Captain can acknowledge and return to round lobby."
		else:
			status_label.text = "Vote failed. Waiting for Captain to acknowledge."
	call_deferred("_sync_column_layout")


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


func _on_full_game_no_confidence_state_updated() -> void:
	_refresh_ui()


func _on_full_game_recount_state_updated() -> void:
	_refresh_ui()


func _on_primary_state_updated(_state_name: String) -> void:
	if not is_inside_tree():
		return
	if _has_multiplayer_peer() and not multiplayer.is_server():
		if Lobby.is_full_game_pre_first_mission() and Lobby.is_hybrid_primary_state(Lobby.get_local_primary_state()):
			Lobby.request_hybrid_team_roster_snapshot.rpc_id(1)


func _on_hybrid_team_roster_updated() -> void:
	_refresh_hybrid_team_roster_ui()


func _refresh_hybrid_team_roster_ui() -> void:
	if not is_inside_tree():
		return
	var show: bool = Lobby.should_show_hybrid_team_roster_for_local_player()
	hybrid_team_section.visible = show
	if show:
		hybrid_team_body.text = Lobby.get_hybrid_team_roster_display_text()


func _on_mission_results_updated(_passed_count: int, _failed_count: int) -> void:
	_refresh_ui()


func _on_full_game_round_activity_history_updated(_unused: Variant = null) -> void:
	call_deferred("_sync_column_layout")


func _on_briefcase_carrier_updated() -> void:
	_refresh_ui()


func _on_full_game_consecutive_vote_failures_updated(_unused: Variant = null) -> void:
	_refresh_ui()


func _on_start_mission_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if multiplayer.is_server():
		if Lobby.is_captain_peer(multiplayer.get_unique_id()):
			Lobby.mark_vote_results_consumed_for_mission_start()
			Lobby.load_game.rpc("res://game.tscn")
		return
	request_start_mission_from_results.rpc_id(1)


@rpc("any_peer", "reliable")
func request_start_mission_from_results() -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if not Lobby.is_captain_peer(sender_id):
		return
	Lobby.mark_vote_results_consumed_for_mission_start()
	Lobby.load_game.rpc("res://game.tscn")


func _on_overturn_vote_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	var local_id: int = multiplayer.get_unique_id()
	if not Lobby.full_game_recount_overturn_available_for_peer(local_id):
		return
	overturn_vote_button.disabled = true
	if multiplayer.is_server():
		Lobby.server_submit_recount_overturn_vote_from_holder()
	else:
		Lobby.request_recount_overturn_vote.rpc_id(1)


func _on_acknowledge_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if multiplayer.is_server():
		if Lobby.is_captain_peer(multiplayer.get_unique_id()):
			_return_to_round_lobby_for_all()
		return
	request_acknowledge_vote_failure.rpc_id(1)


@rpc("any_peer", "reliable")
func request_acknowledge_vote_failure() -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if not Lobby.is_captain_peer(sender_id):
		return
	_return_to_round_lobby_for_all()


func _return_to_round_lobby_for_all() -> void:
	if Lobby.get_session_participant_count() != 4:
		Lobby.advance_full_game_captain_rotation()
	Lobby.load_game.rpc("res://full_game_lobby.tscn")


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
