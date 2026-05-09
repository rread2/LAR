extends Control

@onready var title_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/TitleLabel
@onready var mission_record_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionRecordLabel
@onready var body_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/BodyLabel
@onready var hybrid_instruction_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/HybridInstructionLabel
@onready var hybrid_checkbox_container: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/HybridCheckboxContainer
@onready var players_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/PlayersLabel
@onready var player_list: ItemList = $CenterContainer/ScrollContainer/VBoxContainer/PlayerListScroll/PlayerList
@onready var submit_vote_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/SubmitVoteButton
@onready var status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/StatusLabel

## Up to two distinct peer_ids the local player thinks are hybrids (FIFO when a third is chosen).
var _hybrid_pick_order: Array[int] = []


func _ready() -> void:
	MusicManager.stop_ambient()
	submit_vote_button.pressed.connect(_on_submit_vote_pressed)
	Lobby.lobby_players_updated.connect(_on_lobby_players_updated)
	Lobby.full_game_player_order_updated.connect(_on_full_game_player_order_updated)
	Lobby.full_game_last_chance_submissions_updated.connect(_on_full_game_last_chance_submissions_updated)
	Lobby.mission_results_updated.connect(_on_mission_results_updated)
	if multiplayer.is_server():
		Lobby.reset_full_game_last_chance_progress()
	if _has_multiplayer_peer() and not multiplayer.is_server():
		Lobby.request_lobby_snapshot.rpc_id(1)
		Lobby.request_full_game_player_order_snapshot.rpc_id(1)
		Lobby.request_full_game_last_chance_submissions_snapshot.rpc_id(1)
		Lobby.request_mission_results_snapshot.rpc_id(1)
		Lobby.request_full_game_round_activity_history_snapshot.rpc_id(1)
	_refresh_ui()


func _refresh_ui() -> void:
	title_label.text = "Last Chance"
	mission_record_label.text = "Missions Passed: %d | Failed: %d" % [Lobby.missions_passed_count, Lobby.missions_failed_count]
	body_label.text = (
		"The team has failed two missions. Each player must choose two players they think are hybrids, then submit their vote. "
		+ "When everyone has submitted, the session moves to Game Over."
	)
	hybrid_instruction_label.text = "Choose who you think are hybrids."
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var local_submitted: bool = Lobby.is_full_game_last_chance_submitted(local_id)
	hybrid_instruction_label.visible = not local_submitted
	hybrid_checkbox_container.visible = not local_submitted
	if local_submitted:
		_hybrid_pick_order.clear()
		_clear_hybrid_checkboxes()
	else:
		_rebuild_hybrid_checkboxes(local_id)
	players_label.text = "Players:"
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
		if Lobby.is_full_game_last_chance_submitted(int(peer_id)):
			text += " (Vote Submitted)"
		player_list.add_item(text)
	submit_vote_button.disabled = local_submitted or _hybrid_pick_order.size() != 2
	var total: int = Lobby.players.size()
	var done: int = Lobby.get_full_game_last_chance_submitted_count()
	if local_submitted:
		var picks: Array = Lobby.get_full_game_last_chance_hybrid_picks_for_peer(local_id)
		if picks.size() == 2:
			var n1: String = _peer_display_name(int(picks[0]))
			var n2: String = _peer_display_name(int(picks[1]))
			status_label.text = "Vote submitted. You chose %s and %s as hybrids. Waiting for others (%d/%d)." % [n1, n2, done, total]
		else:
			status_label.text = "Vote submitted. Waiting for other players (%d/%d)." % [done, total]
	else:
		if _hybrid_pick_order.size() < 2:
			status_label.text = "Select exactly two players (%d/2), then submit (%d/%d submitted)." % [_hybrid_pick_order.size(), done, total]
		else:
			status_label.text = "Ready to submit your vote (%d/%d submitted)." % [done, total]


func _clear_hybrid_checkboxes() -> void:
	for child in hybrid_checkbox_container.get_children():
		hybrid_checkbox_container.remove_child(child)
		child.queue_free()


func _rebuild_hybrid_checkboxes(local_id: int) -> void:
	_clear_hybrid_checkboxes()
	var ordered_ids: Array = Lobby.get_full_game_ordered_peer_ids()
	for pid_v in ordered_ids:
		var pid: int = int(pid_v)
		var info: Dictionary = Lobby.players[pid] if Lobby.players[pid] is Dictionary else {}
		var name_str: String = str(info.get("name", "Player")).strip_edges()
		if name_str.is_empty():
			name_str = "Player %d" % pid
		var cb := CheckBox.new()
		cb.name = str(pid)
		cb.text = "Player %d: %s" % [pid, name_str]
		cb.button_pressed = _hybrid_pick_order.find(pid) != -1
		cb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		cb.toggled.connect(_on_hybrid_pick_toggled.bind(pid))
		hybrid_checkbox_container.add_child(cb)


func _on_hybrid_pick_toggled(pressed: bool, pid: int) -> void:
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	if Lobby.is_full_game_last_chance_submitted(local_id):
		return
	var p: int = int(pid)
	if pressed:
		if _hybrid_pick_order.find(p) != -1:
			return
		if _hybrid_pick_order.size() >= 2:
			var evict: int = int(_hybrid_pick_order[0])
			_hybrid_pick_order.remove_at(0)
			var evict_cb: Node = hybrid_checkbox_container.get_node_or_null(str(evict))
			if evict_cb is CheckBox:
				(evict_cb as CheckBox).set_pressed_no_signal(false)
		_hybrid_pick_order.append(p)
	else:
		_hybrid_pick_order.erase(p)
	call_deferred("_refresh_ui")


func _peer_display_name(peer_id: int) -> String:
	var pid: int = int(peer_id)
	var info: Dictionary = (
		Lobby.players[pid] if (Lobby.players.get(pid) is Dictionary) else {}
	)
	var name_str: String = str(info.get("name", "")).strip_edges()
	if name_str.is_empty():
		name_str = "Player %d" % pid
	return name_str


func _on_lobby_players_updated() -> void:
	if multiplayer.is_server():
		Lobby.ensure_full_game_last_chance_progress_if_needed()
	_refresh_ui()


func _on_full_game_player_order_updated() -> void:
	_refresh_ui()


func _on_full_game_last_chance_submissions_updated() -> void:
	_refresh_ui()


func _on_mission_results_updated(_passed_count: int, _failed_count: int) -> void:
	_refresh_ui()


func _on_submit_vote_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if _hybrid_pick_order.size() != 2:
		return
	var a: int = int(_hybrid_pick_order[0])
	var b: int = int(_hybrid_pick_order[1])
	if multiplayer.is_server():
		Lobby.submit_full_game_last_chance_vote_for_peer(multiplayer.get_unique_id(), a, b)
	else:
		Lobby.request_submit_full_game_last_chance_vote.rpc_id(1, a, b)


func _has_multiplayer_peer() -> bool:
	var tree := get_tree()
	if tree == null:
		return false
	var mp := tree.get_multiplayer()
	if mp == null:
		return false
	return mp.multiplayer_peer != null
