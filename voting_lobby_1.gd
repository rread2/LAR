extends Control

const VOTING_LOBBY_RING_INSTRUCTIONS := (
	"Approve or reject the captain's active roll assignments.\n"
	+ "Majority needed for the vote to pass.\n"
	+ "If the vote fails five times in a row in one round, the hybrids win."
)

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
@onready var approve_vote_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/VoteChoiceRow/ApproveVoteButton
@onready var reject_vote_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/VoteChoiceRow/RejectVoteButton
@onready var submit_vote_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/SubmitVoteButton
@onready var undo_vote_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/UndoVoteButton
@onready var status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/StatusLabel
@onready var lobby_scroll: ScrollContainer = $CenterContainer/ScrollContainer
@onready var lobby_vbox: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer

var _local_vote_choice: String = "Approve"
var _column_layout: FullGameLobbyColumnLayout


func _ready() -> void:
	LobbyUiStyle.apply_fonts(self)
	submit_vote_button.pressed.connect(_on_submit_vote_pressed)
	undo_vote_button.pressed.connect(_on_undo_vote_pressed)
	approve_vote_button.pressed.connect(_on_approve_vote_pressed)
	reject_vote_button.pressed.connect(_on_reject_vote_pressed)
	Lobby.lobby_players_updated.connect(_on_lobby_players_updated)
	Lobby.mission_selection_updated.connect(_on_mission_selection_updated)
	Lobby.full_game_player_order_updated.connect(_on_full_game_player_order_updated)
	Lobby.captain_assignment_updated.connect(_on_captain_assignment_updated)
	Lobby.full_game_mission_states_updated.connect(_on_full_game_mission_states_updated)
	Lobby.full_game_vote_submissions_updated.connect(_on_full_game_vote_submissions_updated)
	Lobby.full_game_no_confidence_state_updated.connect(_on_full_game_no_confidence_state_updated)
	Lobby.hybrid_team_roster_updated.connect(_on_hybrid_team_roster_updated)
	Lobby.primary_state_updated.connect(_on_primary_state_updated)
	Lobby.mission_results_updated.connect(_on_mission_results_updated)
	Lobby.full_game_round_activity_history_updated.connect(_on_full_game_round_activity_history_updated)
	Lobby.briefcase_carrier_updated.connect(_on_briefcase_carrier_updated)
	Lobby.full_game_consecutive_vote_failures_updated.connect(_on_full_game_consecutive_vote_failures_updated)
	Lobby.full_game_vote_disabled_updated.connect(_on_full_game_vote_disabled_updated)
	if multiplayer.is_server():
		Lobby.ensure_full_game_vote_progress_if_needed()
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
		Lobby.request_full_game_vote_disabled_snapshot.rpc_id(1)
	_column_layout = FullGameLobbyColumnLayout.new()
	_column_layout.setup_voting_three_column(self, lobby_scroll, lobby_vbox)
	resized.connect(_sync_column_layout)
	if is_instance_valid(lobby_scroll):
		lobby_scroll.resized.connect(_sync_column_layout)
	_refresh_ui()


func _sync_column_layout() -> void:
	if _column_layout != null:
		_column_layout.sync_viewport()


func _refresh_ui() -> void:
	title_label.text = Lobby.get_full_game_round_title()
	mission_label.text = "Upcoming mission: %d" % Lobby.selected_mission
	mission_record_label.text = "Missions Passed: %d | Failed: %d" % [Lobby.missions_passed_count, Lobby.missions_failed_count]
	var show_duty_stars: bool = Lobby.is_full_game_mode()
	players_label.text = VOTING_LOBBY_RING_INSTRUCTIONS if show_duty_stars else ""
	players_label.visible = show_duty_stars
	if is_instance_valid(captain_label):
		captain_label.visible = false
	failed_votes_label.text = "Failed Votes: %d" % Lobby.full_game_consecutive_vote_failures
	failed_votes_label.visible = show_duty_stars
	var reveal_line: String = Lobby.get_full_game_no_confidence_first_vote_reveal_line()
	no_confidence_reveal_label.text = reveal_line
	no_confidence_reveal_label.visible = not reveal_line.is_empty()
	_refresh_hybrid_team_roster_ui()
	if player_order_ring != null:
		player_order_ring.refresh(show_duty_stars, false, false, FullGamePlayerOrderRing.VOTE_LABEL_VOTED, true)
	var peer_ids := Lobby.get_full_game_ordered_peer_ids()
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var local_submitted: bool = Lobby.is_full_game_vote_submitted(local_id)
	var local_vote_disabled: bool = Lobby.is_full_game_vote_disabled(local_id)
	var nc_fp: int = int(Lobby.full_game_no_confidence_first_pick_peer_id)
	var nc_waiting: bool = (
		nc_fp != 0
		and Lobby.players.has(nc_fp)
		and not Lobby.is_full_game_vote_submitted(nc_fp)
	)
	var must_wait: bool = nc_waiting and local_id != nc_fp
	var all_votes_in: bool = (
		Lobby.get_full_game_vote_submitted_count() >= Lobby.get_full_game_vote_total_count()
		and Lobby.get_full_game_vote_total_count() > 0
	)
	submit_vote_button.disabled = local_submitted or must_wait or local_vote_disabled
	undo_vote_button.disabled = not local_submitted or all_votes_in or local_vote_disabled
	approve_vote_button.disabled = local_submitted or must_wait or local_vote_disabled
	reject_vote_button.disabled = local_submitted or must_wait or local_vote_disabled
	_update_vote_choice_buttons()
	if local_vote_disabled:
		status_label.text = "You collected no artifacts last mission and cannot vote this round."
	elif local_submitted and not all_votes_in:
		status_label.text = "Vote submitted. You can undo before all votes are in."
	elif local_submitted:
		status_label.text = "Vote submitted. Waiting for other players."
	elif must_wait:
		var fp_name: String = Lobby.get_lobby_player_display_name(nc_fp)
		status_label.text = "No Confidence: %s must submit their vote (Accept or Reject) before anyone else." % fp_name
	elif Lobby.get_full_game_vote_total_count() == 0:
		status_label.text = "No players are eligible to vote this round."
	else:
		status_label.text = "Submit your vote (%d/%d submitted)." % [Lobby.get_full_game_vote_submitted_count(), Lobby.get_full_game_vote_total_count()]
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


func _on_primary_state_updated(_state_name: String) -> void:
	if _has_multiplayer_peer() and not multiplayer.is_server():
		if Lobby.is_full_game_pre_first_mission() and Lobby.is_hybrid_primary_state(Lobby.get_local_primary_state()):
			Lobby.request_hybrid_team_roster_snapshot.rpc_id(1)


func _on_hybrid_team_roster_updated() -> void:
	_refresh_hybrid_team_roster_ui()


func _refresh_hybrid_team_roster_ui() -> void:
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


func _on_full_game_vote_disabled_updated() -> void:
	_refresh_ui()


func _on_submit_vote_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if multiplayer.is_server():
		Lobby.submit_full_game_vote_for_peer(multiplayer.get_unique_id(), _local_vote_choice)
	else:
		Lobby.request_submit_full_game_vote.rpc_id(1, _local_vote_choice)


func _on_undo_vote_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if multiplayer.is_server():
		Lobby.undo_full_game_vote_for_peer(multiplayer.get_unique_id())
	else:
		Lobby.request_undo_full_game_vote.rpc_id(1)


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


func _on_approve_vote_pressed() -> void:
	_local_vote_choice = "Approve"
	_update_vote_choice_buttons()


func _on_reject_vote_pressed() -> void:
	_local_vote_choice = "Reject"
	_update_vote_choice_buttons()


func _update_vote_choice_buttons() -> void:
	if approve_vote_button.has_method("set_vote_selected"):
		approve_vote_button.set_vote_selected(_local_vote_choice == "Approve")
	if reject_vote_button.has_method("set_vote_selected"):
		reject_vote_button.set_vote_selected(_local_vote_choice == "Reject")
