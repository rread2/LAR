extends VBoxContainer

signal color_selected(index: int)

const COLOR_BUTTON := preload("res://lobby_color_circle_button.gd")
const ROW1_COUNT := 5

@onready var top_row: HBoxContainer = $TopRow
@onready var bottom_row: HBoxContainer = $BottomRow

var _suppress_signals: bool = false
var _buttons_built: bool = false


func _ready() -> void:
	_ensure_buttons()


func _ensure_buttons() -> void:
	if _buttons_built:
		return
	for child in top_row.get_children():
		child.queue_free()
	for child in bottom_row.get_children():
		child.queue_free()
	for i in Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES.size():
		var cname: String = Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES[i]
		var fill: Color = Lobby.LOBBY_PLAYER_COLORS.get(cname, Color.WHITE)
		var button: Button = COLOR_BUTTON.new()
		button.setup(i, cname, fill)
		button.pressed.connect(_on_color_button_pressed.bind(i))
		var row := top_row if i < ROW1_COUNT else bottom_row
		row.add_child(button)
	_buttons_built = true


func refresh(local_peer_id: int) -> int:
	_ensure_buttons()
	if Lobby.party_lobby_mode and local_peer_id == 1:
		_set_selected_index(-1, local_peer_id)
		return -1
	var idx: int = Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES.find(str(Lobby.player_info.get("color", "Cyan")))
	if idx < 0:
		idx = _first_available_color_index(local_peer_id)
		Lobby.player_info["color"] = Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES[idx]
		Lobby.sync_local_player_info_to_session()
	elif _is_color_taken_by_another(local_peer_id, Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES[idx]):
		idx = _first_available_color_index(local_peer_id)
		Lobby.player_info["color"] = Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES[idx]
		Lobby.sync_local_player_info_to_session()
	_set_selected_index(idx, local_peer_id)
	return idx


func set_selected_index(index: int, local_peer_id: int) -> void:
	_ensure_buttons()
	_set_selected_index(index, local_peer_id)


func set_suppress_signals(suppress: bool) -> void:
	_suppress_signals = suppress


func _set_selected_index(index: int, local_peer_id: int) -> void:
	for row in [top_row, bottom_row]:
		for child in row.get_children():
			if not child.has_method("set_color_taken"):
				continue
			var btn_index: int = int(child.color_index)
			var cname: String = Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES[btn_index]
			var occupant_id: int = _peer_id_for_color(cname)
			var taken: bool = occupant_id != 0 and occupant_id != local_peer_id
			var owner_name: String = ""
			var owner_skill: String = ""
			if occupant_id != 0:
				owner_name = Lobby.get_lobby_player_display_name(occupant_id)
				owner_skill = Lobby.get_lobby_player_skill_level(occupant_id)
			var star_occupant: bool = _occupant_gets_roster_star(occupant_id)
			child.set_color_taken(taken, owner_name, owner_skill, star_occupant)
			var show_local_selection := btn_index == index and occupant_id == local_peer_id
			if Lobby.party_lobby_mode and local_peer_id == 1:
				show_local_selection = false
			child.set_color_selected(show_local_selection)


func _peer_id_for_color(color_name: String) -> int:
	for k in Lobby.players.keys():
		var pid: int = int(k)
		if _should_skip_party_host_on_color_grid(pid):
			continue
		var inf: Variant = Lobby.players[k]
		if inf is Dictionary and str((inf as Dictionary).get("color", "")) == color_name:
			return pid
	return 0


func _should_skip_party_host_on_color_grid(peer_id: int) -> bool:
	return Lobby.party_lobby_mode and peer_id == 1


func _occupant_gets_roster_star(occupant_id: int) -> bool:
	if occupant_id == 0:
		return false
	if Lobby.party_lobby_mode:
		return occupant_id == Lobby.party_first_client_peer_id
	return occupant_id == 1


func _on_color_button_pressed(index: int) -> void:
	if _suppress_signals:
		return
	if index < 0 or index >= Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES.size():
		return
	var local_id: int = multiplayer.get_unique_id() if multiplayer.multiplayer_peer != null else 0
	if Lobby.party_lobby_mode and local_id == 1:
		return
	if _is_color_taken_by_another(local_id, Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES[index]):
		return
	set_selected_index(index, local_id)
	color_selected.emit(index)


func _is_color_taken_by_another(local_peer_id: int, color_name: String) -> bool:
	return not _owner_display_name_for_color(local_peer_id, color_name).is_empty()


func _owner_display_name_for_color(local_peer_id: int, color_name: String) -> String:
	for k in Lobby.players.keys():
		var pid: int = int(k)
		if pid == local_peer_id:
			continue
		if _should_skip_party_host_on_color_grid(pid):
			continue
		var inf: Variant = Lobby.players[k]
		if inf is Dictionary and str((inf as Dictionary).get("color", "")) == color_name:
			return Lobby.get_lobby_player_display_name(pid)
	return ""


func _first_available_color_index(local_peer_id: int) -> int:
	for i in Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES.size():
		var cname: String = Lobby.PLAYER_CHOOSEABLE_COLOR_NAMES[i]
		if not _is_color_taken_by_another(local_peer_id, cname):
			return i
	return 0
