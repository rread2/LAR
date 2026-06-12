extends Control

@onready var title_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/TitleLabel
@onready var mission_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionLabel
@onready var mission_record_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionRecordLabel
@onready var assignment_rule_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/AssignmentRuleLabel
@onready var players_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/PlayersLabel
@onready var player_order_ring: FullGamePlayerOrderRing = $CenterContainer/ScrollContainer/VBoxContainer/PlayerOrderRing
@onready var captain_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/CaptainLabel
@onready var captain_history_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/CaptainHistoryLabel
@onready var briefcase_carrier_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/BriefcaseCarrierLabel
@onready var briefcase_carrier_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/BriefcaseCarrierPickRow
@onready var suppressed_player_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/SuppressedPlayerLabel
@onready var suppressed_player_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/SuppressedPlayerPickRow
@onready var primary_state_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/PrimaryStateLabel
@onready var hybrid_team_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/HybridTeamSection
@onready var hybrid_team_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/HybridTeamSection/HybridTeamBody
@onready var blackmail_take_captain_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/BlackmailTakeCaptainButton
@onready var start_mission_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/StartMissionButton
@onready var status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/StatusLabel


func _ready() -> void:
	LobbyUiStyle.apply_fonts(self)
	MusicManager.stop_ambient()
	blackmail_take_captain_button.pressed.connect(_on_blackmail_take_captain_pressed)
	start_mission_button.pressed.connect(_on_start_mission_pressed)
	player_order_ring.duty_assignment_pressed.connect(_on_ring_duty_assignment_pressed)
	player_order_ring.player_order_reordered.connect(_on_ring_player_order_reordered)
	Lobby.lobby_players_updated.connect(_on_lobby_players_updated)
	Lobby.game_mode_updated.connect(_on_game_mode_updated)
	Lobby.mission_selection_updated.connect(_on_mission_selection_updated)
	Lobby.primary_state_updated.connect(_on_primary_state_updated)
	Lobby.hybrid_team_roster_updated.connect(_on_hybrid_team_roster_updated)
	Lobby.full_game_player_order_updated.connect(_on_full_game_player_order_updated)
	Lobby.captain_assignment_updated.connect(_on_captain_assignment_updated)
	Lobby.full_game_captain_history_updated.connect(_on_full_game_captain_history_updated)
	Lobby.full_game_mission_states_updated.connect(_on_full_game_mission_states_updated)
	Lobby.briefcase_carrier_updated.connect(_on_briefcase_carrier_updated)
	Lobby.full_game_suppressed_player_updated.connect(_on_full_game_suppressed_player_updated)
	Lobby.mission_results_updated.connect(_on_mission_results_updated)
	Lobby.full_game_blackmail_state_updated.connect(_on_full_game_blackmail_state_updated)
	briefcase_carrier_pick_row.player_selected.connect(_on_briefcase_carrier_selected)
	suppressed_player_pick_row.player_selected.connect(_on_suppressed_player_selected)
	if multiplayer.is_server() and Lobby.full_game_rounds_completed == 0:
		Lobby.assign_full_game_primary_states_if_needed()
		Lobby.assign_full_game_player_order_if_needed()
		Lobby.assign_full_game_captain_if_needed()
		Lobby.assign_full_game_mission_states_if_needed()
	if multiplayer.is_server():
		# Each time the round lobby is entered, reopen voting for all players.
		Lobby.reset_full_game_vote_progress()
		if not Lobby.single_mission_mode and Lobby.get_session_participant_count() == 4:
			Lobby.reset_full_game_suppressed_peer_for_mission()
	if _has_multiplayer_peer() and not multiplayer.is_server():
		Lobby.request_lobby_snapshot.rpc_id(1)
		Lobby.request_selected_mission_snapshot.rpc_id(1)
		Lobby.request_game_mode_snapshot.rpc_id(1)
		Lobby.request_primary_state_snapshot.rpc_id(1)
		Lobby.request_hybrid_team_roster_snapshot.rpc_id(1)
		Lobby.request_full_game_player_order_snapshot.rpc_id(1)
		Lobby.request_captain_assignment_snapshot.rpc_id(1)
		Lobby.request_full_game_captain_history_snapshot.rpc_id(1)
		Lobby.request_full_game_mission_states_snapshot.rpc_id(1)
		Lobby.request_briefcase_carrier_snapshot.rpc_id(1)
		Lobby.request_full_game_suppressed_player_snapshot.rpc_id(1)
		Lobby.request_mission_results_snapshot.rpc_id(1)
		Lobby.request_full_game_round_activity_history_snapshot.rpc_id(1)
	_refresh_ui()


func _refresh_ui() -> void:
	title_label.text = "Round %d" % (Lobby.full_game_rounds_completed + 1)
	mission_label.text = "Upcoming mission: %d" % Lobby.selected_mission
	mission_record_label.text = "Missions Passed: %d | Failed: %d" % [Lobby.missions_passed_count, Lobby.missions_failed_count]
	_update_assignment_rule_label()
	primary_state_label.text = "Role: %s" % Lobby.get_local_primary_state()
	_refresh_hybrid_team_roster_ui()
	var captain_name: String = "Unassigned"
	if Lobby.captain_peer_id != 0 and Lobby.players.has(Lobby.captain_peer_id):
		var captain_info: Dictionary = Lobby.players[Lobby.captain_peer_id] if Lobby.players[Lobby.captain_peer_id] is Dictionary else {}
		captain_name = str(captain_info.get("name", "")).strip_edges()
		if captain_name.is_empty():
			captain_name = "Player %d" % Lobby.captain_peer_id
	captain_label.text = "Captain: %s" % captain_name
	captain_history_label.visible = _is_four_player_full_game()
	captain_history_label.text = Lobby.get_full_game_captain_history_summary()
	var local_pid: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var show_blackmail_take: bool = (
		not Lobby.single_mission_mode
		and Lobby.get_session_participant_count() >= 5
		and Lobby.full_game_blackmail_unused
		and Lobby.players.has(Lobby.full_game_blackmail_holder_peer_id)
		and int(Lobby.full_game_blackmail_holder_peer_id) == local_pid
	)
	blackmail_take_captain_button.visible = show_blackmail_take
	blackmail_take_captain_button.disabled = not show_blackmail_take
	start_mission_button.visible = Lobby.is_captain_peer(local_pid)
	start_mission_button.text = "Start Mission" if _is_four_player_full_game() else "Start Vote"
	_refresh_briefcase_carrier_ui(local_pid)
	_refresh_suppressed_player_ui(local_pid)
	var show_duty_stars: bool = not Lobby.single_mission_mode
	var can_reorder_order: bool = (
		Lobby.can_captain_reorder_full_game_player_order()
		and Lobby.is_captain_peer(local_pid)
	)
	if player_order_ring != null:
		player_order_ring.refresh(
			show_duty_stars,
			Lobby.is_captain_peer(local_pid) and show_duty_stars,
			can_reorder_order,
			FullGamePlayerOrderRing.VOTE_LABEL_NONE,
			true
		)
	if Lobby.is_captain_peer(local_pid):
		if can_reorder_order:
			players_label.text = (
				"Player order (gold ring = captain). Drag players to reorder once. Tap to toggle Active ★ / Support."
				if show_duty_stars
				else "Player order (gold ring = captain). Drag players to reorder once."
			)
		else:
			players_label.text = (
				"Player order (gold ring = captain). Tap a player to toggle Active ★ / Support."
				if show_duty_stars
				else "Player order (gold ring = captain):"
			)
	else:
		players_label.text = (
			"Player order (gold ring = captain, ★ = Active duty):"
			if show_duty_stars
			else "Player order (gold ring = captain):"
		)
	if Lobby.is_captain_peer(local_pid):
		status_label.text = (
			"Choose who is Suppressed this mission, then start."
			if _is_four_player_full_game()
			else "Tap players to set Active ★ or Support, then start the vote."
		)
	else:
		status_label.text = (
			"Waiting for the captain to choose the Suppressed player and start the mission."
			if _is_four_player_full_game()
			else "Waiting for the captain to assign Active ★ / Support and start the vote."
		)


func _on_lobby_players_updated() -> void:
	_refresh_ui()


func _on_game_mode_updated(_enabled: bool) -> void:
	_refresh_ui()


func _on_mission_selection_updated(_mission_id: int) -> void:
	_refresh_ui()


func _on_primary_state_updated(_state_name: String) -> void:
	_refresh_ui()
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


func _on_full_game_player_order_updated() -> void:
	_refresh_ui()


func _on_captain_assignment_updated() -> void:
	_refresh_ui()


func _on_full_game_captain_history_updated() -> void:
	_refresh_ui()


func _on_full_game_mission_states_updated() -> void:
	_refresh_ui()


func _on_mission_results_updated(_passed_count: int, _failed_count: int) -> void:
	_refresh_ui()


func _on_full_game_blackmail_state_updated() -> void:
	_refresh_ui()


func _on_blackmail_take_captain_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	var local_pid: int = multiplayer.get_unique_id()
	if int(Lobby.full_game_blackmail_holder_peer_id) != local_pid:
		return
	if not Lobby.full_game_blackmail_unused:
		return
	blackmail_take_captain_button.disabled = true
	if multiplayer.is_server():
		Lobby.server_submit_blackmail_take_captain_title_from_holder()
	else:
		Lobby.request_blackmail_take_captain_title.rpc_id(1)


func _on_briefcase_carrier_updated() -> void:
	_refresh_ui()


func _on_full_game_suppressed_player_updated() -> void:
	_refresh_ui()


func _on_ring_player_order_reordered(from_index: int, to_index: int) -> void:
	if not Lobby.can_captain_reorder_full_game_player_order():
		return
	if multiplayer.is_server():
		Lobby.reorder_full_game_player_order(from_index, to_index)
	else:
		Lobby.request_reorder_full_game_player_order.rpc_id(1, from_index, to_index)


func _on_ring_duty_assignment_pressed(peer_id: int) -> void:
	var current: String = Lobby.get_full_game_mission_state_for_peer(peer_id)
	var next_state: String = (
		Lobby.FULL_GAME_MISSION_STATE_SUPPORT
		if current == Lobby.FULL_GAME_MISSION_STATE_MISSION
		else Lobby.FULL_GAME_MISSION_STATE_MISSION
	)
	if multiplayer.is_server():
		Lobby.set_full_game_mission_state_for_peer(peer_id, next_state)
	else:
		Lobby.request_set_full_game_mission_state.rpc_id(1, peer_id, next_state)


func _on_start_mission_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if not Lobby.is_five_player_round_duty_rule_satisfied():
		var required_now: Dictionary = Lobby.get_five_player_required_active_support_counts_for_current_round()
		status_label.text = "For Round %d with %d players, assign exactly %d Active and %d Support." % [
			Lobby.full_game_rounds_completed + 1,
			Lobby.get_session_participant_count(),
			int(required_now.get("active", 0)),
			int(required_now.get("support", 0))
		]
		return
	if _is_four_player_full_game() and not Lobby.is_full_game_suppressed_pick_valid():
		status_label.text = "Captain must choose who is Suppressed for this mission."
		return
	if _is_four_player_full_game():
		if multiplayer.is_server():
			if Lobby.is_captain_peer(multiplayer.get_unique_id()):
				Lobby.load_game.rpc("res://game.tscn")
			return
		request_start_mission_from_full_game_lobby.rpc_id(1)
		return
	if multiplayer.is_server():
		if Lobby.is_captain_peer(multiplayer.get_unique_id()):
			Lobby.load_game.rpc("res://voting_lobby_1.tscn")
		return
	request_start_vote.rpc_id(1)


@rpc("any_peer", "reliable")
func request_start_vote() -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if not Lobby.is_captain_peer(sender_id):
		return
	if not Lobby.is_five_player_round_duty_rule_satisfied():
		return
	Lobby.load_game.rpc("res://voting_lobby_1.tscn")


@rpc("any_peer", "reliable")
func request_start_mission_from_full_game_lobby() -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if not Lobby.is_captain_peer(sender_id):
		return
	if not Lobby.is_five_player_round_duty_rule_satisfied():
		return
	if not _is_four_player_full_game():
		return
	if not Lobby.is_full_game_suppressed_pick_valid():
		return
	Lobby.load_game.rpc("res://game.tscn")


func _is_four_player_full_game() -> bool:
	return not Lobby.single_mission_mode and Lobby.get_session_participant_count() == 4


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


func _update_assignment_rule_label() -> void:
	if not Lobby.is_five_player_round_duty_rule_required():
		assignment_rule_label.text = ""
		return
	var counts: Dictionary = Lobby.get_full_game_duty_state_counts()
	var active_count: int = int(counts.get("active", 0))
	var support_count: int = int(counts.get("support", 0))
	var required: Dictionary = Lobby.get_five_player_required_active_support_counts_for_current_round()
	assignment_rule_label.text = "Round %d (%d players): Captain must assign exactly %d Active and %d Support. Current: %d Active / %d Support" % [
		Lobby.full_game_rounds_completed + 1,
		Lobby.get_session_participant_count(),
		int(required.get("active", 0)),
		int(required.get("support", 0)),
		active_count,
		support_count
	]


func _refresh_suppressed_player_ui(local_pid: int) -> void:
	var four: bool = _is_four_player_full_game()
	suppressed_player_label.visible = four
	suppressed_player_pick_row.visible = four
	if not four:
		return
	var can_edit: bool = Lobby.is_captain_peer(local_pid)
	var eligible_peer_ids: Array = []
	var ordered_ids: Array = Lobby.get_full_game_ordered_peer_ids()
	var want: int = int(Lobby.full_game_suppressed_peer_id)
	for pid_v in ordered_ids:
		var pid: int = int(pid_v)
		if Lobby.get_full_game_mission_state_for_peer(pid) == Lobby.FULL_GAME_MISSION_STATE_SUPPORT:
			continue
		eligible_peer_ids.append(pid)
	if multiplayer.is_server() and want != 0 and not Lobby.is_full_game_four_player_suppressed_target_valid(want):
		Lobby.set_full_game_suppressed_peer_for_mission(0)
		want = int(Lobby.full_game_suppressed_peer_id)
	var selected_pid: int = want if eligible_peer_ids.has(want) else 0
	suppressed_player_pick_row.setup_players(eligible_peer_ids, selected_pid, can_edit)
	suppressed_player_pick_row.set_interactive(can_edit and eligible_peer_ids.size() > 0)


func _on_suppressed_player_selected(peer_id: int) -> void:
	if peer_id <= 0:
		return
	if multiplayer.is_server():
		Lobby.set_full_game_suppressed_peer_for_mission(peer_id)
	else:
		Lobby.request_set_full_game_suppressed_peer_for_mission.rpc_id(1, peer_id)


func _refresh_briefcase_carrier_ui(local_pid: int) -> void:
	var uses_briefcase: bool = Lobby.selected_mission_uses_briefcase()
	briefcase_carrier_label.visible = uses_briefcase
	briefcase_carrier_pick_row.visible = uses_briefcase
	if not uses_briefcase:
		return
	var can_edit: bool = Lobby.is_captain_peer(local_pid)
	var eligible_peer_ids: Array = []
	var ordered_ids: Array = Lobby.get_full_game_ordered_peer_ids()
	for pid_v in ordered_ids:
		var pid: int = int(pid_v)
		if Lobby.get_full_game_mission_state_for_peer(pid) == Lobby.FULL_GAME_MISSION_STATE_SUPPORT:
			continue
		eligible_peer_ids.append(pid)
	var selected_pid: int = int(Lobby.briefcase_carrier_peer_id)
	if selected_pid == 0 and eligible_peer_ids.size() > 0:
		selected_pid = int(eligible_peer_ids[0])
		if multiplayer.is_server():
			Lobby.set_briefcase_carrier_for_peer(selected_pid)
	elif selected_pid != 0 and not eligible_peer_ids.has(selected_pid):
		selected_pid = int(eligible_peer_ids[0]) if eligible_peer_ids.size() > 0 else 0
		if multiplayer.is_server() and selected_pid != 0:
			Lobby.set_briefcase_carrier_for_peer(selected_pid)
	briefcase_carrier_pick_row.setup_players(eligible_peer_ids, selected_pid, can_edit)
	briefcase_carrier_pick_row.set_interactive(can_edit and eligible_peer_ids.size() > 0)


func _on_briefcase_carrier_selected(peer_id: int) -> void:
	if peer_id <= 0:
		return
	if multiplayer.is_server():
		Lobby.set_briefcase_carrier_for_peer(peer_id)
	else:
		Lobby.request_set_briefcase_carrier.rpc_id(1, peer_id)
