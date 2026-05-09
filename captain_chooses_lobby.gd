extends Control

@onready var title_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/TitleLabel
@onready var round_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/RoundLabel
@onready var mission_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionLabel
@onready var mission_record_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionRecordLabel
@onready var captain_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/CaptainLabel
@onready var captain_history_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/CaptainHistoryLabel
@onready var next_captain_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/NextCaptainLabel
@onready var next_captain_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/NextCaptainOption
@onready var help_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/HelpLabel
@onready var submit_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/SubmitButton
@onready var status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/StatusLabel


func _ready() -> void:
	MusicManager.stop_ambient()
	submit_button.pressed.connect(_on_submit_pressed)
	next_captain_option.item_selected.connect(_on_next_captain_selected)
	Lobby.lobby_players_updated.connect(_on_lobby_players_updated)
	Lobby.mission_selection_updated.connect(_on_mission_selection_updated)
	Lobby.captain_assignment_updated.connect(_on_captain_assignment_updated)
	Lobby.mission_results_updated.connect(_on_mission_results_updated)
	Lobby.full_game_captain_history_updated.connect(_on_full_game_captain_history_updated)
	if _has_multiplayer_peer() and not multiplayer.is_server():
		Lobby.request_lobby_snapshot.rpc_id(1)
		Lobby.request_selected_mission_snapshot.rpc_id(1)
		Lobby.request_game_mode_snapshot.rpc_id(1)
		Lobby.request_mission_results_snapshot.rpc_id(1)
		Lobby.request_captain_assignment_snapshot.rpc_id(1)
		Lobby.request_full_game_captain_history_snapshot.rpc_id(1)
		Lobby.request_full_game_round_activity_history_snapshot.rpc_id(1)
	_refresh_ui()


func _refresh_ui() -> void:
	title_label.text = "Captain Chooses"
	round_label.text = "Round %d" % (Lobby.full_game_rounds_completed + 1)
	mission_label.text = "Upcoming mission: %d" % Lobby.selected_mission
	mission_record_label.text = "Missions Passed: %d | Failed: %d" % [Lobby.missions_passed_count, Lobby.missions_failed_count]
	captain_history_label.text = Lobby.get_full_game_captain_history_summary()
	var captain_name: String = "Unassigned"
	if Lobby.captain_peer_id != 0 and Lobby.players.has(Lobby.captain_peer_id):
		var captain_info: Dictionary = Lobby.players[Lobby.captain_peer_id] if Lobby.players[Lobby.captain_peer_id] is Dictionary else {}
		captain_name = str(captain_info.get("name", "")).strip_edges()
		if captain_name.is_empty():
			captain_name = "Player %d" % Lobby.captain_peer_id
	captain_label.text = "Captain: %s" % captain_name
	var local_pid: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var is_cap: bool = Lobby.is_captain_peer(local_pid)
	submit_button.visible = is_cap
	next_captain_label.visible = Lobby.players.size() == 4
	next_captain_option.visible = is_cap and Lobby.players.size() == 4
	if is_cap:
		_refresh_next_captain_option()
		submit_button.disabled = not _is_next_captain_choice_valid()
		status_label.text = (
			"Choose the next Captain (someone who has not been Captain yet this cycle), then Submit."
			if Lobby.players.size() == 4
			else "Submit when ready to open the full game lobby for this round."
		)
	else:
		status_label.text = "Waiting for the Captain to choose the next Captain and submit."


func _refresh_next_captain_option() -> void:
	next_captain_option.set_block_signals(true)
	next_captain_option.clear()
	next_captain_option.add_item("— Choose next Captain —", -1)
	if Lobby.players.size() == 4:
		for pid in Lobby.get_four_player_next_captain_choices():
			var info: Dictionary = Lobby.players[pid] if Lobby.players[pid] is Dictionary else {}
			var name_str: String = str(info.get("name", "")).strip_edges()
			if name_str.is_empty():
				name_str = "Player %d" % int(pid)
			next_captain_option.add_item("Player %d: %s" % [int(pid), name_str], int(pid))
	next_captain_option.selected = 0
	next_captain_option.set_block_signals(false)


func _is_next_captain_choice_valid() -> bool:
	if Lobby.players.size() != 4:
		return true
	if next_captain_option.item_count <= 1:
		return false
	var sel: int = next_captain_option.selected
	if sel < 0 or sel >= next_captain_option.item_count:
		return false
	var chosen: int = next_captain_option.get_item_id(sel)
	return chosen >= 0 and Lobby.is_valid_four_player_captain_successor(chosen)


func _on_next_captain_selected(_index: int) -> void:
	if Lobby.is_captain_peer(multiplayer.get_unique_id() if _has_multiplayer_peer() else 0):
		submit_button.disabled = not _is_next_captain_choice_valid()


func _on_submit_pressed() -> void:
	if not _has_multiplayer_peer():
		get_tree().change_scene_to_file("res://full_game_lobby.tscn")
		return
	var successor_id: int = -1
	if Lobby.players.size() == 4:
		var sel: int = next_captain_option.selected
		if sel >= 0 and sel < next_captain_option.item_count:
			successor_id = next_captain_option.get_item_id(sel)
		if successor_id < 0 or not Lobby.is_valid_four_player_captain_successor(successor_id):
			status_label.text = "Choose a valid next Captain before submitting."
			return
	if multiplayer.is_server():
		if Lobby.is_captain_peer(multiplayer.get_unique_id()):
			if Lobby.players.size() == 4:
				if Lobby.try_apply_four_player_captain_successor(successor_id):
					Lobby.load_game.rpc("res://full_game_lobby.tscn")
			else:
				Lobby.load_game.rpc("res://full_game_lobby.tscn")
		return
	Lobby.request_continue_full_game_from_captain_chooses_lobby.rpc_id(1, successor_id)


func _on_lobby_players_updated() -> void:
	_refresh_ui()


func _on_mission_selection_updated(_mission_id: int) -> void:
	_refresh_ui()


func _on_captain_assignment_updated() -> void:
	_refresh_ui()


func _on_mission_results_updated(_passed_count: int, _failed_count: int) -> void:
	_refresh_ui()


func _on_full_game_captain_history_updated() -> void:
	_refresh_ui()


func _has_multiplayer_peer() -> bool:
	var tree := get_tree()
	if tree == null:
		return false
	var mp := tree.get_multiplayer()
	if mp == null:
		return false
	return mp.multiplayer_peer != null
