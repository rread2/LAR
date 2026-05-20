extends Control

@onready var title_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/TitleLabel
@onready var mission_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionLabel
@onready var mission_record_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionRecordLabel
@onready var assignment_rule_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/AssignmentRuleLabel
@onready var players_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/PlayersLabel
@onready var player_list: ItemList = $CenterContainer/ScrollContainer/VBoxContainer/PlayerListScroll/PlayerList
@onready var captain_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/CaptainLabel
@onready var captain_history_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/CaptainHistoryLabel
@onready var briefcase_carrier_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/BriefcaseCarrierLabel
@onready var briefcase_carrier_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/BriefcaseCarrierOption
@onready var suppressed_player_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/SuppressedPlayerLabel
@onready var suppressed_player_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/SuppressedPlayerOption
@onready var primary_state_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/PrimaryStateLabel
@onready var hybrid_team_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/HybridTeamSection
@onready var hybrid_team_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/HybridTeamSection/HybridTeamBody
@onready var assignments_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/AssignmentsLabel
@onready var assignments_container: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/AssignmentsContainer
@onready var blackmail_take_captain_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/BlackmailTakeCaptainButton
@onready var start_mission_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/StartMissionButton
@onready var status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/StatusLabel


func _ready() -> void:
	MusicManager.stop_ambient()
	blackmail_take_captain_button.pressed.connect(_on_blackmail_take_captain_pressed)
	start_mission_button.pressed.connect(_on_start_mission_pressed)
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
	briefcase_carrier_option.item_selected.connect(_on_briefcase_carrier_selected)
	suppressed_player_option.item_selected.connect(_on_suppressed_player_selected)
	if multiplayer.is_server() and Lobby.full_game_rounds_completed == 0:
		Lobby.assign_full_game_primary_states_if_needed()
		Lobby.assign_full_game_player_order_if_needed()
		Lobby.assign_full_game_captain_if_needed()
		Lobby.assign_full_game_mission_states_if_needed()
	if multiplayer.is_server():
		# Each time the round lobby is entered, reopen voting for all players.
		Lobby.reset_full_game_vote_progress()
		if not Lobby.single_mission_mode and Lobby.players.size() == 4:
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
	_assignments_visibility_refresh()
	var captain_name: String = "Unassigned"
	if Lobby.captain_peer_id != 0 and Lobby.players.has(Lobby.captain_peer_id):
		var captain_info: Dictionary = Lobby.players[Lobby.captain_peer_id] if Lobby.players[Lobby.captain_peer_id] is Dictionary else {}
		captain_name = str(captain_info.get("name", "")).strip_edges()
		if captain_name.is_empty():
			captain_name = "Player %d" % Lobby.captain_peer_id
	captain_label.text = "Captain: %s" % captain_name
	captain_history_label.visible = not Lobby.single_mission_mode
	captain_history_label.text = Lobby.get_full_game_captain_history_summary()
	var local_pid: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var show_blackmail_take: bool = (
		not Lobby.single_mission_mode
		and Lobby.players.size() >= 5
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
		player_list.add_item(text)
	_refresh_assignment_rows()
	if Lobby.is_captain_peer(local_pid):
		status_label.text = (
			"Choose who is Suppressed this asmission, then start."
			if _is_four_player_full_game()
			else "Assign mission roles."
		)
	else:
		status_label.text = (
			"Waiting for the captain to choose the Suppressed player and start the mission."
			if _is_four_player_full_game()
			else "Waiting for the captain to assign mission roles."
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


func _assignments_visibility_refresh() -> void:
	var local_pid: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var can_edit: bool = Lobby.is_captain_peer(local_pid)
	assignments_container.visible = can_edit
	assignments_label.visible = can_edit


func _refresh_assignment_rows() -> void:
	for child in assignments_container.get_children():
		assignments_container.remove_child(child)
		child.queue_free()
	var local_pid: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	if not Lobby.is_captain_peer(local_pid):
		return
	var ordered_ids: Array = Lobby.get_full_game_ordered_peer_ids()
	for pid_v in ordered_ids:
		var pid: int = int(pid_v)
		var row := HBoxContainer.new()
		var info: Dictionary = Lobby.players[pid] if Lobby.players[pid] is Dictionary else {}
		var name_str: String = str(info.get("name", "Player")).strip_edges()
		if name_str.is_empty():
			name_str = "Player %d" % pid
		var name_label := Label.new()
		name_label.text = name_str
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		var state_picker := OptionButton.new()
		state_picker.add_item(Lobby.FULL_GAME_MISSION_STATE_MISSION)
		state_picker.add_item(Lobby.FULL_GAME_MISSION_STATE_SUPPORT)
		var state_name: String = Lobby.get_full_game_mission_state_for_peer(pid)
		state_picker.selected = 1 if state_name == Lobby.FULL_GAME_MISSION_STATE_SUPPORT else 0
		state_picker.item_selected.connect(_on_assignment_state_selected.bind(pid))
		row.add_child(state_picker)
		assignments_container.add_child(row)


func _on_assignment_state_selected(index: int, peer_id: int) -> void:
	var selected_state: String = Lobby.FULL_GAME_MISSION_STATE_SUPPORT if index == 1 else Lobby.FULL_GAME_MISSION_STATE_MISSION
	if multiplayer.is_server():
		Lobby.set_full_game_mission_state_for_peer(peer_id, selected_state)
	else:
		Lobby.request_set_full_game_mission_state.rpc_id(1, peer_id, selected_state)


func _on_start_mission_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if not Lobby.is_five_player_round_duty_rule_satisfied():
		var required_now: Dictionary = Lobby.get_five_player_required_active_support_counts_for_current_round()
		status_label.text = "For Round %d with %d players, assign exactly %d Active and %d Support." % [
			Lobby.full_game_rounds_completed + 1,
			Lobby.players.size(),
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
	return not Lobby.single_mission_mode and Lobby.players.size() == 4


func _has_multiplayer_peer() -> bool:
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
		Lobby.players.size(),
		int(required.get("active", 0)),
		int(required.get("support", 0)),
		active_count,
		support_count
	]


func _refresh_suppressed_player_ui(local_pid: int) -> void:
	var four: bool = _is_four_player_full_game()
	suppressed_player_label.visible = four
	suppressed_player_option.visible = four
	if not four:
		return
	var can_edit: bool = Lobby.is_captain_peer(local_pid)
	suppressed_player_option.disabled = not can_edit
	suppressed_player_option.clear()
	suppressed_player_option.add_item("— Choose player —", -1)
	var ordered_ids: Array = Lobby.get_full_game_ordered_peer_ids()
	var selected_idx: int = 0
	var want: int = int(Lobby.full_game_suppressed_peer_id)
	for pid_v in ordered_ids:
		var pid: int = int(pid_v)
		if Lobby.get_full_game_mission_state_for_peer(pid) == Lobby.FULL_GAME_MISSION_STATE_SUPPORT:
			continue
		var info: Dictionary = Lobby.players[pid] if Lobby.players[pid] is Dictionary else {}
		var name_str: String = str(info.get("name", "")).strip_edges()
		if name_str.is_empty():
			name_str = "Player %d" % pid
		suppressed_player_option.add_item("Player %d: %s" % [pid, name_str], pid)
		if pid == want:
			selected_idx = suppressed_player_option.item_count - 1
	if multiplayer.is_server() and want != 0 and not Lobby.is_full_game_four_player_suppressed_target_valid(want):
		Lobby.set_full_game_suppressed_peer_for_mission(0)
		want = int(Lobby.full_game_suppressed_peer_id)
		selected_idx = 0
	if suppressed_player_option.item_count <= 1:
		suppressed_player_option.disabled = true
		return
	suppressed_player_option.set_block_signals(true)
	suppressed_player_option.selected = selected_idx
	suppressed_player_option.set_block_signals(false)


func _on_suppressed_player_selected(index: int) -> void:
	if index < 0 or index >= suppressed_player_option.item_count:
		return
	var chosen_id: int = suppressed_player_option.get_item_id(index)
	if chosen_id < 0:
		return
	if multiplayer.is_server():
		Lobby.set_full_game_suppressed_peer_for_mission(chosen_id)
	else:
		Lobby.request_set_full_game_suppressed_peer_for_mission.rpc_id(1, chosen_id)


func _refresh_briefcase_carrier_ui(local_pid: int) -> void:
	var uses_briefcase: bool = Lobby.selected_mission_uses_briefcase()
	briefcase_carrier_label.visible = uses_briefcase
	briefcase_carrier_option.visible = uses_briefcase
	if not uses_briefcase:
		return
	var can_edit: bool = Lobby.is_captain_peer(local_pid)
	briefcase_carrier_option.disabled = not can_edit
	briefcase_carrier_option.clear()
	var ordered_ids: Array = Lobby.get_full_game_ordered_peer_ids()
	var selected_idx: int = -1
	for pid_v in ordered_ids:
		var pid: int = int(pid_v)
		if Lobby.get_full_game_mission_state_for_peer(pid) == Lobby.FULL_GAME_MISSION_STATE_SUPPORT:
			continue
		var info: Dictionary = Lobby.players[pid] if Lobby.players[pid] is Dictionary else {}
		var name_str: String = str(info.get("name", "")).strip_edges()
		if name_str.is_empty():
			name_str = "Player %d" % pid
		briefcase_carrier_option.add_item("Player %d: %s" % [pid, name_str], pid)
		if pid == Lobby.briefcase_carrier_peer_id:
			selected_idx = briefcase_carrier_option.item_count - 1
	if briefcase_carrier_option.item_count == 0:
		briefcase_carrier_option.disabled = true
		return
	if selected_idx < 0:
		selected_idx = 0
		var fallback_pid: int = briefcase_carrier_option.get_item_id(selected_idx)
		if multiplayer.is_server():
			Lobby.set_briefcase_carrier_for_peer(fallback_pid)
	briefcase_carrier_option.set_block_signals(true)
	briefcase_carrier_option.selected = selected_idx
	briefcase_carrier_option.set_block_signals(false)


func _on_briefcase_carrier_selected(index: int) -> void:
	if index < 0 or index >= briefcase_carrier_option.item_count:
		return
	var chosen_pid: int = briefcase_carrier_option.get_item_id(index)
	if multiplayer.is_server():
		Lobby.set_briefcase_carrier_for_peer(chosen_pid)
	else:
		Lobby.request_set_briefcase_carrier.rpc_id(1, chosen_pid)
