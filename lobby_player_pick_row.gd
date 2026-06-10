extends HBoxContainer

signal player_selected(peer_id: int)

const PICK_BUBBLE := preload("res://lobby_player_pick_bubble.gd")

var _suppress_signals: bool = false
var _interactive: bool = true
var _selected_peer_id: int = 0


func setup_players(peer_ids: Array, selected_peer_id: int = 0, interactive: bool = true) -> void:
	_interactive = interactive
	_selected_peer_id = selected_peer_id
	for child in get_children():
		child.queue_free()
	alignment = BoxContainer.ALIGNMENT_CENTER
	for pid_v in peer_ids:
		var pid: int = int(pid_v)
		var bubble: Button = PICK_BUBBLE.new()
		bubble.setup(pid, Lobby.get_lobby_player_display_name(pid), interactive)
		bubble.pressed.connect(_on_bubble_pressed.bind(pid))
		add_child(bubble)
	set_selected_peer_id(_selected_peer_id)


func set_interactive(interactive: bool) -> void:
	_interactive = interactive
	for child in get_children():
		child.disabled = not interactive


func set_selected_peer_id(peer_id: int) -> void:
	_selected_peer_id = peer_id
	for child in get_children():
		if child.has_method("set_pick_selected"):
			child.set_pick_selected(int(child.peer_id) == peer_id and peer_id > 0)


func get_selected_peer_id() -> int:
	return _selected_peer_id


func get_player_count() -> int:
	return get_child_count()


func has_valid_selection() -> bool:
	if _selected_peer_id <= 0:
		return false
	for child in get_children():
		if int(child.peer_id) == _selected_peer_id:
			return true
	return false


func set_suppress_signals(suppress: bool) -> void:
	_suppress_signals = suppress


func _on_bubble_pressed(peer_id: int) -> void:
	if _suppress_signals or not _interactive:
		return
	set_selected_peer_id(peer_id)
	player_selected.emit(peer_id)
