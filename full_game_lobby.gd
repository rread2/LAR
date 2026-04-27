extends Control

@onready var title_label: Label = $CenterContainer/VBoxContainer/TitleLabel
@onready var mission_label: Label = $CenterContainer/VBoxContainer/MissionLabel
@onready var assignment_rule_label: Label = $CenterContainer/VBoxContainer/AssignmentRuleLabel
@onready var players_label: Label = $CenterContainer/VBoxContainer/PlayersLabel
@onready var player_list: ItemList = $CenterContainer/VBoxContainer/PlayerListScroll/PlayerList
@onready var captain_label: Label = $CenterContainer/VBoxContainer/CaptainLabel
@onready var primary_state_label: Label = $CenterContainer/VBoxContainer/PrimaryStateLabel
@onready var assignments_label: Label = $CenterContainer/VBoxContainer/AssignmentsLabel
@onready var assignments_container: VBoxContainer = $CenterContainer/VBoxContainer/AssignmentsContainer
@onready var start_mission_button: Button = $CenterContainer/VBoxContainer/StartMissionButton
@onready var status_label: Label = $CenterContainer/VBoxContainer/StatusLabel


func _ready() -> void:
	MusicManager.stop_ambient()
	start_mission_button.pressed.connect(_on_start_mission_pressed)
	Lobby.lobby_players_updated.connect(_on_lobby_players_updated)
	Lobby.game_mode_updated.connect(_on_game_mode_updated)
	Lobby.mission_selection_updated.connect(_on_mission_selection_updated)
	Lobby.primary_state_updated.connect(_on_primary_state_updated)
	Lobby.full_game_player_order_updated.connect(_on_full_game_player_order_updated)
	Lobby.captain_assignment_updated.connect(_on_captain_assignment_updated)
	Lobby.full_game_mission_states_updated.connect(_on_full_game_mission_states_updated)
	if multiplayer.is_server() and Lobby.full_game_rounds_completed == 0:
		Lobby.assign_full_game_primary_states_if_needed()
		Lobby.assign_full_game_player_order_if_needed()
		Lobby.assign_full_game_captain_if_needed()
		Lobby.assign_full_game_mission_states_if_needed()
	if multiplayer.is_server():
		# Each time the round lobby is entered, reopen voting for all players.
		Lobby.reset_full_game_vote_progress()
	if _has_multiplayer_peer() and not multiplayer.is_server():
		Lobby.request_lobby_snapshot.rpc_id(1)
		Lobby.request_selected_mission_snapshot.rpc_id(1)
		Lobby.request_game_mode_snapshot.rpc_id(1)
		Lobby.request_primary_state_snapshot.rpc_id(1)
		Lobby.request_full_game_player_order_snapshot.rpc_id(1)
		Lobby.request_captain_assignment_snapshot.rpc_id(1)
		Lobby.request_full_game_mission_states_snapshot.rpc_id(1)
	_refresh_ui()


func _refresh_ui() -> void:
	title_label.text = "Round %d" % (Lobby.full_game_rounds_completed + 1)
	mission_label.text = "Upcoming mission: %d" % Lobby.selected_mission
	_update_assignment_rule_label()
	primary_state_label.text = "Role: %s" % Lobby.get_local_primary_state()
	_assignments_visibility_refresh()
	var captain_name: String = "Unassigned"
	if Lobby.captain_peer_id != 0 and Lobby.players.has(Lobby.captain_peer_id):
		var captain_info: Dictionary = Lobby.players[Lobby.captain_peer_id] if Lobby.players[Lobby.captain_peer_id] is Dictionary else {}
		captain_name = str(captain_info.get("name", "")).strip_edges()
		if captain_name.is_empty():
			captain_name = "Player %d" % Lobby.captain_peer_id
	captain_label.text = "Captain: %s" % captain_name
	var local_pid: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	start_mission_button.visible = Lobby.is_captain_peer(local_pid)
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
		status_label.text = "Captain can start voting."
	else:
		status_label.text = "Waiting for Captain to start vote."


func _on_lobby_players_updated() -> void:
	_refresh_ui()


func _on_game_mode_updated(_enabled: bool) -> void:
	_refresh_ui()


func _on_mission_selection_updated(_mission_id: int) -> void:
	_refresh_ui()


func _on_primary_state_updated(_state_name: String) -> void:
	_refresh_ui()


func _on_full_game_player_order_updated() -> void:
	_refresh_ui()


func _on_captain_assignment_updated() -> void:
	_refresh_ui()


func _on_full_game_mission_states_updated() -> void:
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
	if not Lobby.is_five_player_mission_one_duty_rule_satisfied():
		status_label.text = "For Mission 1 with 5 players, assign exactly 2 Active and 3 Support."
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
	if not Lobby.is_five_player_mission_one_duty_rule_satisfied():
		return
	Lobby.load_game.rpc("res://voting_lobby_1.tscn")


func _has_multiplayer_peer() -> bool:
	var tree := get_tree()
	if tree == null:
		return false
	var mp := tree.get_multiplayer()
	if mp == null:
		return false
	return mp.multiplayer_peer != null


func _update_assignment_rule_label() -> void:
	if not Lobby.is_five_player_mission_one_duty_rule_required():
		assignment_rule_label.text = ""
		return
	var counts: Dictionary = Lobby.get_full_game_duty_state_counts()
	var active_count: int = int(counts.get("active", 0))
	var support_count: int = int(counts.get("support", 0))
	assignment_rule_label.text = "Mission 1 (5 players): Captain must assign exactly 2 Active and 3 Support. Current: %d Active / %d Support" % [active_count, support_count]
