extends HBoxContainer

signal player_selected(peer_id: int)

const PICK_BUBBLE := preload("res://lobby_player_pick_bubble.gd")

var _suppress_signals: bool = false
var _interactive: bool = true
var _selected_peer_id: int = 0
var grid_columns: int = 0
var _grid: GridContainer = null


func setup_players(peer_ids: Array, selected_peer_id: int = 0, interactive: bool = true) -> void:
	_interactive = interactive
	_selected_peer_id = selected_peer_id
	for child in get_children():
		child.queue_free()
	_grid = null
	var target: Node = self
	alignment = BoxContainer.ALIGNMENT_CENTER
	if grid_columns >= 2:
		_grid = GridContainer.new()
		_grid.columns = grid_columns
		_grid.add_theme_constant_override("h_separation", 6)
		_grid.add_theme_constant_override("v_separation", 6)
		_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		add_child(_grid)
		target = _grid
		size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for pid_v in peer_ids:
		var pid: int = int(pid_v)
		var bubble: Button = PICK_BUBBLE.new()
		bubble.setup(pid, Lobby.get_lobby_player_display_name(pid), interactive)
		bubble.pressed.connect(_on_bubble_pressed.bind(pid))
		target.add_child(bubble)
	set_selected_peer_id(_selected_peer_id)


func apply_viewport_size(_col_w: float, bubble_w: float, bubble_h: float) -> void:
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for bubble in _get_bubbles():
		bubble.apply_viewport_size(bubble_w, bubble_h)
	if _grid != null:
		_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER


func set_interactive(interactive: bool) -> void:
	_interactive = interactive
	for child in _get_bubbles():
		child.disabled = not interactive


func set_selected_peer_id(peer_id: int) -> void:
	_selected_peer_id = peer_id
	for child in _get_bubbles():
		if child.has_method("set_pick_selected"):
			child.set_pick_selected(int(child.peer_id) == peer_id and peer_id > 0)


func get_selected_peer_id() -> int:
	return _selected_peer_id


func get_player_count() -> int:
	return _get_bubbles().size()


func has_valid_selection() -> bool:
	if _selected_peer_id <= 0:
		return false
	for child in _get_bubbles():
		if int(child.peer_id) == _selected_peer_id:
			return true
	return false


func set_suppress_signals(suppress: bool) -> void:
	_suppress_signals = suppress


func _get_bubbles() -> Array:
	var bubbles: Array = []
	var parent: Node = _grid if _grid != null else self
	for child in parent.get_children():
		if child.has_method("set_pick_selected"):
			bubbles.append(child)
	return bubbles


func _on_bubble_pressed(peer_id: int) -> void:
	if _suppress_signals or not _interactive:
		return
	set_selected_peer_id(peer_id)
	player_selected.emit(peer_id)
