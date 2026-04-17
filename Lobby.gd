extends Node

# Autoload named Lobby
# Handles lobby creation, joining, and player registration

signal player_connected(peer_id: int, player_info: Dictionary)
signal player_disconnected(peer_id: int)
signal server_disconnected
## Emitted when `players` changes (join, leave, or any peer updates lobby info such as color).
signal lobby_players_updated

const PORT = 7000
const DEFAULT_SERVER_IP = "127.0.0.1"
const MAX_CONNECTIONS = 20

# Must match player.gd PLAYER_COLORS / main lobby UI order
const PLAYER_COLOR_NAMES: PackedStringArray = [
	"Cyan", "Magenta", "Olive", "Black", "White",
	"Blue", "Green", "Pink", "Brown", "Lavender"
]

# Player info for every player, keyed by unique ID
var players: Dictionary = {}

# Local player info, modified before connection
var player_info: Dictionary = {"name": "Player", "color": "Cyan"}

var players_loaded: int = 0

# Mission selection (1, 2, or 3). Host sets this before Start Game.
var selected_mission: int = 1

# For Mission 2 only: peer_id of the player who carries the briefcase. Host sets in lobby.
var briefcase_carrier_peer_id: int = 1


func _ready() -> void:
	# Each OS process gets its own default color so multiple game instances are not all Cyan.
	var pick_idx: int = absi(hash(str(OS.get_process_id()) + "_" + str(Time.get_ticks_usec()))) % PLAYER_COLOR_NAMES.size()
	player_info["color"] = PLAYER_COLOR_NAMES[pick_idx]

	multiplayer.peer_connected.connect(_on_player_connected)
	multiplayer.peer_disconnected.connect(_on_player_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_ok)
	multiplayer.connection_failed.connect(_on_connected_fail)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func join_game(address: String = "") -> Error:
	if address.is_empty():
		address = DEFAULT_SERVER_IP
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_client(address, PORT)
	if error:
		return error
	multiplayer.multiplayer_peer = peer
	return OK


func create_game() -> Error:
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(PORT, MAX_CONNECTIONS)
	if error:
		return error
	multiplayer.multiplayer_peer = peer
	players[1] = player_info
	player_connected.emit(1, player_info)
	lobby_players_updated.emit()
	return OK


func remove_multiplayer_peer() -> void:
	multiplayer.multiplayer_peer = null
	players.clear()


@rpc("call_local", "reliable")
func load_game(game_scene_path: String) -> void:
	get_tree().change_scene_to_file(game_scene_path)


@rpc("any_peer", "call_local", "reliable")
func player_loaded() -> void:
	print("player_loaded")
	if multiplayer.is_server():
		players_loaded += 1
		print("players_loaded: ", players_loaded)
		print("players.size(): ", players.size())
		if players_loaded == players.size():
			get_tree().current_scene.start_game()
			players_loaded = 0


func _on_player_connected(id: int) -> void:
	_register_player.rpc_id(id, player_info)


@rpc("any_peer", "reliable")
func _register_player(new_player_info: Dictionary) -> void:
	var new_player_id: int = multiplayer.get_remote_sender_id()
	if new_player_id == 0:
		return
	var info: Dictionary = new_player_info.duplicate(true)
	if multiplayer.is_server():
		info["color"] = _assign_unique_color_for_peer(new_player_id, str(info.get("color", "Cyan")))
	players[new_player_id] = info
	player_connected.emit(new_player_id, info)
	if multiplayer.is_server():
		lobby_players_updated.emit()
		_broadcast_lobby_to_remote_peers()
	# Client responds by sending their info to the server so server has full player list
	if not multiplayer.is_server():
		_register_player.rpc_id(1, player_info)


func _on_player_disconnected(id: int) -> void:
	players.erase(id)
	player_disconnected.emit(id)
	if multiplayer.is_server():
		lobby_players_updated.emit()
		_broadcast_lobby_to_remote_peers()


func _on_connected_ok() -> void:
	var peer_id: int = multiplayer.get_unique_id()
	players[peer_id] = player_info
	player_connected.emit(peer_id, player_info)
	# Do not emit lobby_players_updated here — only self is in `players` until the server
	# snapshot arrives; Main requests a full snapshot deferred to avoid stale color UI.
	call_deferred("_request_full_lobby_after_connect")


func _request_full_lobby_after_connect() -> void:
	if multiplayer.multiplayer_peer == null or multiplayer.is_server():
		return
	request_lobby_snapshot.rpc_id(1)


## Array snapshot avoids Dictionary key/value quirks over RPC (int keys / nested dicts).
func _lobby_snapshot_for_network() -> Array:
	var out: Array = []
	for k in players:
		var pid: int = int(k)
		var v: Variant = players[k]
		if v is Dictionary:
			out.append({"peer_id": pid, "info": (v as Dictionary).duplicate(true)})
	out.sort_custom(func(a, b): return int(a["peer_id"]) < int(b["peer_id"]))
	return out


func _apply_lobby_snapshot(entries: Array) -> void:
	players.clear()
	for e in entries:
		if e is Dictionary and e.has("peer_id") and e.has("info"):
			var pid: int = int(e["peer_id"])
			var inf: Variant = e["info"]
			if inf is Dictionary:
				players[pid] = (inf as Dictionary).duplicate(true)


@rpc("any_peer", "reliable")
func relay_lobby_players(entries: Array) -> void:
	if multiplayer.is_server():
		return
	_apply_lobby_snapshot(entries)
	lobby_players_updated.emit()


## Clients call so the host pushes the authoritative lobby (all peers' colors) — keeps UI in sync with live picks.
@rpc("any_peer", "reliable")
func request_lobby_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	var snap: Array = _lobby_snapshot_for_network()
	relay_lobby_players.rpc_id(requester, snap)


func lobby_players_signature() -> int:
	var parts: Array = []
	for k in players:
		var pid: int = int(k)
		var inf: Variant = players[k]
		var c: String = ""
		if inf is Dictionary:
			c = str((inf as Dictionary).get("color", ""))
		parts.append("%d:%s" % [pid, c])
	parts.sort()
	var joined: String = ""
	for i in parts.size():
		if i > 0:
			joined += "|"
		joined += str(parts[i])
	return hash(joined)


func _broadcast_lobby_to_remote_peers() -> void:
	if not multiplayer.is_server():
		return
	var snap: Array = _lobby_snapshot_for_network()
	relay_lobby_players.rpc(snap)


func _assign_unique_color_for_peer(peer_id: int, requested_color: String) -> String:
	var used: Dictionary = {}
	for pid in players:
		if int(pid) == int(peer_id):
			continue
		var inf: Variant = players[pid]
		if inf is Dictionary:
			var c: String = str((inf as Dictionary).get("color", ""))
			if c != "":
				used[c] = true
	if not used.get(requested_color, false):
		return requested_color
	for cname in PLAYER_COLOR_NAMES:
		if not used.get(cname, false):
			return cname
	return str(PLAYER_COLOR_NAMES[0])


## Call on the host after changing local `player_info` so clients get the latest colors/names.
func broadcast_lobby_from_host() -> void:
	if not multiplayer.is_server():
		return
	player_info["color"] = _assign_unique_color_for_peer(1, str(player_info.get("color", "Cyan")))
	lobby_players_updated.emit()
	_broadcast_lobby_to_remote_peers()


## After editing `player_info` in the lobby (e.g. color), push to the session so `players` stays in sync everywhere.
func sync_local_player_info_to_session() -> void:
	if multiplayer.multiplayer_peer == null:
		return
	if multiplayer.is_server():
		broadcast_lobby_from_host()
	else:
		_register_player.rpc_id(1, player_info.duplicate(true))


func _on_connected_fail() -> void:
	multiplayer.multiplayer_peer = null


func _on_server_disconnected() -> void:
	multiplayer.multiplayer_peer = null
	players.clear()
	server_disconnected.emit()
