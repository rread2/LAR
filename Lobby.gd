extends Node

# Autoload named Lobby
# Handles lobby creation, joining, and player registration

signal player_connected(peer_id: int, player_info: Dictionary)
signal player_disconnected(peer_id: int)
signal server_disconnected
## Emitted when `players` changes (join, leave, or any peer updates lobby info such as color).
signal lobby_players_updated
## Emitted when host changes whether Single Mission mode is active.
signal game_mode_updated(single_mission_enabled: bool)
## Emitted when host changes selected mission.
signal mission_selection_updated(selected_mission_id: int)
## Emitted when mission pass/fail counters change.
signal mission_results_updated(passed_count: int, failed_count: int)
## Emitted when local player's private full-game primary state is updated.
signal primary_state_updated(state_name: String)
## Emitted when the shared full-game lobby player order changes.
signal full_game_player_order_updated
## Emitted when Captain assignment is updated.
signal captain_assignment_updated
## Emitted when full-game mission state assignments change.
signal full_game_mission_states_updated
## Emitted when briefcase carrier assignment changes.
signal briefcase_carrier_updated
## Emitted when full-game vote submissions change.
signal full_game_vote_submissions_updated
## Emitted when revealed primary states are synced for final results.
signal revealed_primary_states_updated

const PORT = 7000
const DEFAULT_SERVER_IP = "127.0.0.1"
const MAX_CONNECTIONS = 20
const PRIMARY_STATE_HUMAN := "Human"
const PRIMARY_STATE_HYBRID := "Hybrid"
const PRIMARY_STATE_OPTIONS: PackedStringArray = [
	PRIMARY_STATE_HUMAN,
	PRIMARY_STATE_HYBRID
]
const FULL_GAME_MISSION_STATE_MISSION := "Active"
const FULL_GAME_MISSION_STATE_SUPPORT := "Support"

# Must match player.gd PLAYER_COLORS / main lobby UI order
const PLAYER_COLOR_NAMES: PackedStringArray = [
	"Cyan", "Magenta", "Olive", "Black", "White",
	"Blue", "Green", "Pink", "Brown", "Lavender"
]

# Player info for every player, keyed by unique ID
var players: Dictionary = {}

# Local player info, modified before connection
var player_info: Dictionary = {
	"name": "Player",
	"color": "Cyan",
	"role": "Human - Active",
	"full_game_status": "Human"
}

var players_loaded: int = 0
## Server authoritative full-game primary state (Human/Hybrid) keyed by peer_id.
var primary_states_by_peer: Dictionary = {}
## Local player's private primary state; each peer only receives their own state.
var local_primary_state: String = PRIMARY_STATE_HUMAN
## Server-authoritative mission result counters for current session.
var missions_passed_count: int = 0
var missions_failed_count: int = 0

# Mission selection (1, 2, or 3). Host sets this before Start Game.
var selected_mission: int = 1
## True when host selected "Single Mission" in lobby.
var single_mission_mode: bool = false
## Number of completed rounds in Full Game mode.
var full_game_rounds_completed: int = 0
## True only when returning from a Full Game round to the between-round lobby.
var show_round_lobby_on_next_main_load: bool = false
## Server authoritative player order for full-game round lobbies.
var full_game_player_order: Array = []
## Server authoritative captain assignment for full game.
var captain_peer_id: int = 0
## First captain assigned for this full-game session (start of rotation cycle).
var initial_full_game_captain_peer_id: int = 0
## Server authoritative full-game duty assignment keyed by peer_id ("Mission"/"Support").
var full_game_mission_states_by_peer: Dictionary = {}
## Server authoritative vote choice by peer_id ("Approve"/"Reject").
var full_game_vote_choice_by_peer: Dictionary = {}
## Server authoritative vote submission state by peer_id.
var full_game_vote_submitted_by_peer: Dictionary = {}
## Prevent duplicate transition to vote results once all votes are submitted.
var full_game_vote_results_transitioned: bool = false
## Historical record of completed full-game vote rounds (not displayed yet).
var full_game_vote_history: Array = []
## Consecutive failed vote-results count in current round.
var full_game_consecutive_vote_failures: int = 0
## Revealed primary states for final results display (synced to all clients when needed).
var revealed_primary_states_by_peer: Dictionary = {}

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
	selected_mission = 1
	single_mission_mode = false
	full_game_rounds_completed = 0
	show_round_lobby_on_next_main_load = false
	primary_states_by_peer.clear()
	local_primary_state = PRIMARY_STATE_HUMAN
	full_game_player_order.clear()
	captain_peer_id = 0
	initial_full_game_captain_peer_id = 0
	full_game_mission_states_by_peer.clear()
	full_game_vote_choice_by_peer.clear()
	full_game_vote_submitted_by_peer.clear()
	full_game_vote_results_transitioned = false
	full_game_vote_history.clear()
	full_game_consecutive_vote_failures = 0
	revealed_primary_states_by_peer.clear()
	missions_passed_count = 0
	missions_failed_count = 0
	players[1] = player_info
	player_connected.emit(1, player_info)
	lobby_players_updated.emit()
	return OK


func remove_multiplayer_peer() -> void:
	multiplayer.multiplayer_peer = null
	players.clear()
	primary_states_by_peer.clear()
	local_primary_state = PRIMARY_STATE_HUMAN
	full_game_player_order.clear()
	captain_peer_id = 0
	initial_full_game_captain_peer_id = 0
	full_game_mission_states_by_peer.clear()
	full_game_vote_choice_by_peer.clear()
	full_game_vote_submitted_by_peer.clear()
	full_game_vote_results_transitioned = false
	full_game_vote_history.clear()
	full_game_consecutive_vote_failures = 0
	revealed_primary_states_by_peer.clear()
	missions_passed_count = 0
	missions_failed_count = 0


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
	if not info.has("role"):
		info["role"] = "Human - Active"
	if not info.has("full_game_status"):
		info["full_game_status"] = "Human"
	if multiplayer.is_server():
		info["color"] = _assign_unique_color_for_peer(new_player_id, str(info.get("color", "Cyan")))
	players[new_player_id] = info
	if multiplayer.is_server() and not primary_states_by_peer.is_empty():
		if not primary_states_by_peer.has(new_player_id):
			_set_primary_state_for_peer(new_player_id, _random_primary_state())
		_send_primary_state_to_peer(new_player_id)
	if multiplayer.is_server() and not full_game_player_order.is_empty():
		if not full_game_player_order.has(new_player_id):
			full_game_player_order.append(new_player_id)
			_broadcast_full_game_player_order()
	if multiplayer.is_server() and not full_game_mission_states_by_peer.is_empty():
		if not full_game_mission_states_by_peer.has(new_player_id):
			full_game_mission_states_by_peer[new_player_id] = FULL_GAME_MISSION_STATE_MISSION
		_broadcast_full_game_mission_states()
	if multiplayer.is_server() and not full_game_vote_submitted_by_peer.is_empty():
		if not full_game_vote_submitted_by_peer.has(new_player_id):
			full_game_vote_submitted_by_peer[new_player_id] = false
			full_game_vote_choice_by_peer[new_player_id] = "Approve"
		_broadcast_full_game_vote_submissions()
	if multiplayer.is_server() and captain_peer_id != 0:
		relay_captain_assignment.rpc_id(new_player_id, captain_peer_id)
	player_connected.emit(new_player_id, info)
	if multiplayer.is_server():
		lobby_players_updated.emit()
		_broadcast_lobby_to_remote_peers()
	# Client responds by sending their info to the server so server has full player list
	if not multiplayer.is_server():
		_register_player.rpc_id(1, player_info)


func _on_player_disconnected(id: int) -> void:
	players.erase(id)
	primary_states_by_peer.erase(id)
	if full_game_player_order.has(id):
		full_game_player_order.erase(id)
		if multiplayer.is_server():
			_broadcast_full_game_player_order()
	if captain_peer_id == id:
		captain_peer_id = 0
		if multiplayer.is_server():
			assign_full_game_captain_if_needed()
	if initial_full_game_captain_peer_id == id:
		initial_full_game_captain_peer_id = 0
	if full_game_mission_states_by_peer.has(id):
		full_game_mission_states_by_peer.erase(id)
		if multiplayer.is_server():
			_broadcast_full_game_mission_states()
	if full_game_vote_submitted_by_peer.has(id):
		full_game_vote_submitted_by_peer.erase(id)
	if full_game_vote_choice_by_peer.has(id):
		full_game_vote_choice_by_peer.erase(id)
	if multiplayer.is_server() and (not full_game_vote_submitted_by_peer.is_empty() or not full_game_vote_choice_by_peer.is_empty()):
		_broadcast_full_game_vote_submissions()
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
	request_game_mode_snapshot.rpc_id(1)
	request_selected_mission_snapshot.rpc_id(1)
	request_mission_results_snapshot.rpc_id(1)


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
		var n: String = ""
		if inf is Dictionary:
			c = str((inf as Dictionary).get("color", ""))
			n = str((inf as Dictionary).get("name", ""))
		parts.append("%d:%s:%s" % [pid, c, n])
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
	primary_states_by_peer.clear()
	local_primary_state = PRIMARY_STATE_HUMAN
	full_game_player_order.clear()
	captain_peer_id = 0
	initial_full_game_captain_peer_id = 0
	full_game_mission_states_by_peer.clear()
	full_game_vote_choice_by_peer.clear()
	full_game_vote_submitted_by_peer.clear()
	full_game_vote_results_transitioned = false
	full_game_vote_history.clear()
	full_game_consecutive_vote_failures = 0
	revealed_primary_states_by_peer.clear()
	missions_passed_count = 0
	missions_failed_count = 0
	server_disconnected.emit()


func _random_primary_state() -> String:
	var idx: int = randi() % PRIMARY_STATE_OPTIONS.size()
	return PRIMARY_STATE_OPTIONS[idx]


func _set_primary_state_for_peer(peer_id: int, state_name: String) -> void:
	var normalized: String = str(state_name)
	if normalized != PRIMARY_STATE_HUMAN and normalized != PRIMARY_STATE_HYBRID:
		normalized = PRIMARY_STATE_HUMAN
	primary_states_by_peer[peer_id] = normalized


func get_primary_state_for_peer(peer_id: int) -> String:
	var state_name: String = str(primary_states_by_peer.get(peer_id, PRIMARY_STATE_HUMAN))
	if state_name != PRIMARY_STATE_HUMAN and state_name != PRIMARY_STATE_HYBRID:
		return PRIMARY_STATE_HUMAN
	return state_name


func get_local_primary_state() -> String:
	if local_primary_state != PRIMARY_STATE_HUMAN and local_primary_state != PRIMARY_STATE_HYBRID:
		return PRIMARY_STATE_HUMAN
	return local_primary_state


func assign_full_game_primary_states_if_needed() -> void:
	if not multiplayer.is_server():
		return
	if not primary_states_by_peer.is_empty():
		return
	var peer_ids := players.keys()
	peer_ids.sort()
	if peer_ids.size() >= 5 and peer_ids.size() <= 10:
		# Full-game balancing rules:
		# - 5 players: 3 Human, 2 Hybrid
		# - 6 players: 4 Human, 2 Hybrid
		# - 7 players: 4 Human, 3 Hybrid
		# - 8 players: 5 Human, 3 Hybrid
		# - 9 players: 6 Human, 3 Hybrid
		# - 10 players: 6 Human, 4 Hybrid
		peer_ids.shuffle()
		var hybrid_target: int = 2 if peer_ids.size() <= 6 else (3 if peer_ids.size() <= 9 else 4)
		for i in peer_ids.size():
			var pid: int = int(peer_ids[i])
			var state_name: String = PRIMARY_STATE_HYBRID if i < hybrid_target else PRIMARY_STATE_HUMAN
			_set_primary_state_for_peer(pid, state_name)
	else:
		for pid_v in peer_ids:
			var pid: int = int(pid_v)
			_set_primary_state_for_peer(pid, _random_primary_state())
	for pid_v in peer_ids:
		_send_primary_state_to_peer(int(pid_v))


func assign_full_game_player_order_if_needed() -> void:
	if not multiplayer.is_server():
		return
	if not full_game_player_order.is_empty():
		return
	var peer_ids := players.keys()
	peer_ids.sort_custom(func(a, b):
		var name_a: String = _player_display_name_for_order(int(a)).to_lower()
		var name_b: String = _player_display_name_for_order(int(b)).to_lower()
		if name_a == name_b:
			return int(a) < int(b)
		return name_a < name_b
	)
	peer_ids.shuffle()
	full_game_player_order.clear()
	for pid_v in peer_ids:
		full_game_player_order.append(int(pid_v))
	_broadcast_full_game_player_order()


func assign_full_game_captain_if_needed() -> void:
	if not multiplayer.is_server():
		return
	if captain_peer_id != 0 and players.has(captain_peer_id):
		return
	if full_game_player_order.is_empty():
		assign_full_game_player_order_if_needed()
	if full_game_player_order.is_empty():
		return
	var first_pid: int = int(full_game_player_order[0])
	if not players.has(first_pid):
		var ordered_now: Array = get_full_game_ordered_peer_ids()
		if ordered_now.is_empty():
			return
		first_pid = int(ordered_now[0])
	captain_peer_id = first_pid
	if initial_full_game_captain_peer_id == 0:
		initial_full_game_captain_peer_id = captain_peer_id
	_broadcast_captain_assignment()


func advance_full_game_captain_rotation() -> void:
	if not multiplayer.is_server():
		return
	var ordered_ids: Array = get_full_game_ordered_peer_ids()
	if ordered_ids.is_empty():
		return
	if captain_peer_id == 0 or not players.has(captain_peer_id):
		assign_full_game_captain_if_needed()
		return
	var current_idx: int = ordered_ids.find(captain_peer_id)
	if current_idx < 0:
		# Fallback: continue from initial captain if available.
		current_idx = ordered_ids.find(initial_full_game_captain_peer_id)
	if current_idx < 0:
		current_idx = -1
	var next_idx: int = (current_idx + 1) % ordered_ids.size()
	captain_peer_id = int(ordered_ids[next_idx])
	if initial_full_game_captain_peer_id == 0 and not ordered_ids.is_empty():
		initial_full_game_captain_peer_id = int(ordered_ids[0])
	_broadcast_captain_assignment()


func assign_full_game_mission_states_if_needed() -> void:
	if not multiplayer.is_server():
		return
	if not full_game_mission_states_by_peer.is_empty():
		return
	var ordered_ids: Array = get_full_game_ordered_peer_ids()
	for pid_v in ordered_ids:
		var pid: int = int(pid_v)
		full_game_mission_states_by_peer[pid] = FULL_GAME_MISSION_STATE_MISSION
	_broadcast_full_game_mission_states()


func get_full_game_mission_state_for_peer(peer_id: int) -> String:
	var state_name: String = str(full_game_mission_states_by_peer.get(peer_id, FULL_GAME_MISSION_STATE_MISSION))
	if state_name != FULL_GAME_MISSION_STATE_SUPPORT:
		return FULL_GAME_MISSION_STATE_MISSION
	return FULL_GAME_MISSION_STATE_SUPPORT


func is_five_player_round_duty_rule_required() -> bool:
	var player_count: int = players.size()
	return (
		not single_mission_mode
		and (
			full_game_rounds_completed == 0
			or full_game_rounds_completed == 1
			or full_game_rounds_completed == 2
			or full_game_rounds_completed == 3
			or full_game_rounds_completed == 4
		)
		and (
			player_count == 5
			or (
				player_count == 6
				and (
					full_game_rounds_completed == 0
					or full_game_rounds_completed == 1
					or full_game_rounds_completed == 2
					or full_game_rounds_completed == 3
					or full_game_rounds_completed == 4
				)
			)
			or (
				player_count == 7
				and (
					full_game_rounds_completed == 0
					or full_game_rounds_completed == 1
					or full_game_rounds_completed == 2
					or full_game_rounds_completed == 3
					or full_game_rounds_completed == 4
				)
			)
			or (
				player_count == 8
				and (
					full_game_rounds_completed == 0
					or full_game_rounds_completed == 1
					or full_game_rounds_completed == 2
					or full_game_rounds_completed == 3
					or full_game_rounds_completed == 4
				)
			)
			or (
				player_count == 9
				and (
					full_game_rounds_completed == 0
					or full_game_rounds_completed == 1
					or full_game_rounds_completed == 2
					or full_game_rounds_completed == 3
					or full_game_rounds_completed == 4
				)
			)
			or (
				player_count == 10
				and (
					full_game_rounds_completed == 0
					or full_game_rounds_completed == 1
					or full_game_rounds_completed == 2
					or full_game_rounds_completed == 3
					or full_game_rounds_completed == 4
				)
			)
		)
	)


func get_full_game_duty_state_counts() -> Dictionary:
	var active_count: int = 0
	var support_count: int = 0
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if get_full_game_mission_state_for_peer(pid) == FULL_GAME_MISSION_STATE_SUPPORT:
			support_count += 1
		else:
			active_count += 1
	return {
		"active": active_count,
		"support": support_count
	}


func get_five_player_required_active_support_counts_for_current_round() -> Dictionary:
	var player_count: int = players.size()
	if player_count == 6 and full_game_rounds_completed == 0:
		return {"active": 2, "support": 4}
	if player_count == 6 and full_game_rounds_completed == 1:
		return {"active": 3, "support": 3}
	if player_count == 6 and full_game_rounds_completed == 2:
		return {"active": 4, "support": 2}
	if player_count == 6 and full_game_rounds_completed == 3:
		return {"active": 3, "support": 3}
	if player_count == 6 and full_game_rounds_completed == 4:
		return {"active": 4, "support": 2}
	if player_count == 7 and full_game_rounds_completed == 0:
		return {"active": 2, "support": 5}
	if (
		player_count == 7
		and (full_game_rounds_completed == 1 or full_game_rounds_completed == 2)
	):
		return {"active": 3, "support": 4}
	if (
		player_count == 7
		and (full_game_rounds_completed == 3 or full_game_rounds_completed == 4)
	):
		return {"active": 4, "support": 3}
	if player_count == 8 and full_game_rounds_completed == 0:
		return {"active": 3, "support": 5}
	if (
		player_count == 8
		and (full_game_rounds_completed == 1 or full_game_rounds_completed == 2)
	):
		return {"active": 4, "support": 4}
	if (
		player_count == 8
		and (full_game_rounds_completed == 3 or full_game_rounds_completed == 4)
	):
		return {"active": 5, "support": 3}
	if player_count == 9 and full_game_rounds_completed == 0:
		return {"active": 3, "support": 6}
	if (
		player_count == 9
		and (full_game_rounds_completed == 1 or full_game_rounds_completed == 2)
	):
		return {"active": 4, "support": 5}
	if (
		player_count == 9
		and (full_game_rounds_completed == 3 or full_game_rounds_completed == 4)
	):
		return {"active": 5, "support": 4}
	if player_count == 10 and full_game_rounds_completed == 0:
		return {"active": 3, "support": 7}
	if (
		player_count == 10
		and (full_game_rounds_completed == 1 or full_game_rounds_completed == 2)
	):
		return {"active": 4, "support": 6}
	if (
		player_count == 10
		and (full_game_rounds_completed == 3 or full_game_rounds_completed == 4)
	):
		return {"active": 5, "support": 5}
	if full_game_rounds_completed == 0:
		return {"active": 2, "support": 3}
	if full_game_rounds_completed == 2:
		return {"active": 2, "support": 3}
	if (
		full_game_rounds_completed == 1
		or full_game_rounds_completed == 3
		or full_game_rounds_completed == 4
	):
		return {"active": 3, "support": 2}
	return {"active": 0, "support": 0}


func is_five_player_round_duty_rule_satisfied() -> bool:
	if not is_five_player_round_duty_rule_required():
		return true
	var counts: Dictionary = get_full_game_duty_state_counts()
	var required: Dictionary = get_five_player_required_active_support_counts_for_current_round()
	return (
		int(counts.get("active", 0)) == int(required.get("active", 0))
		and int(counts.get("support", 0)) == int(required.get("support", 0))
	)


func _set_full_game_mission_state_for_peer(peer_id: int, mission_state_name: String) -> void:
	var normalized: String = FULL_GAME_MISSION_STATE_SUPPORT if str(mission_state_name) == FULL_GAME_MISSION_STATE_SUPPORT else FULL_GAME_MISSION_STATE_MISSION
	full_game_mission_states_by_peer[peer_id] = normalized


func set_full_game_mission_state_for_peer(peer_id: int, mission_state_name: String) -> void:
	if not multiplayer.is_server():
		return
	var pid: int = int(peer_id)
	if not players.has(pid):
		return
	_set_full_game_mission_state_for_peer(pid, mission_state_name)
	_broadcast_full_game_mission_states()


func set_briefcase_carrier_for_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var pid: int = int(peer_id)
	if not players.has(pid):
		return
	briefcase_carrier_peer_id = pid
	_broadcast_briefcase_carrier()


@rpc("any_peer", "reliable")
func request_set_briefcase_carrier(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if sender != captain_peer_id:
		return
	set_briefcase_carrier_for_peer(peer_id)


func reset_full_game_vote_progress() -> void:
	if not multiplayer.is_server():
		return
	full_game_vote_choice_by_peer.clear()
	full_game_vote_submitted_by_peer.clear()
	full_game_vote_results_transitioned = false
	var ordered_ids: Array = get_full_game_ordered_peer_ids()
	for pid_v in ordered_ids:
		var pid: int = int(pid_v)
		full_game_vote_choice_by_peer[pid] = "Approve"
		full_game_vote_submitted_by_peer[pid] = false
	_broadcast_full_game_vote_submissions()


func ensure_full_game_vote_progress_if_needed() -> void:
	if not multiplayer.is_server():
		return
	if full_game_vote_submitted_by_peer.is_empty():
		reset_full_game_vote_progress()
		return
	var changed: bool = false
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if not full_game_vote_submitted_by_peer.has(pid):
			full_game_vote_submitted_by_peer[pid] = false
			full_game_vote_choice_by_peer[pid] = "Approve"
			changed = true
	if changed:
		_broadcast_full_game_vote_submissions()


func is_full_game_vote_submitted(peer_id: int) -> bool:
	return bool(full_game_vote_submitted_by_peer.get(int(peer_id), false))


func get_full_game_vote_choice(peer_id: int) -> String:
	var vote_choice: String = str(full_game_vote_choice_by_peer.get(int(peer_id), "Approve"))
	return "Reject" if vote_choice == "Reject" else "Approve"


func get_full_game_vote_submitted_count() -> int:
	var count: int = 0
	for pid_v in players.keys():
		if is_full_game_vote_submitted(int(pid_v)):
			count += 1
	return count


func get_full_game_vote_total_count() -> int:
	return players.size()


func _all_full_game_votes_submitted() -> bool:
	if players.is_empty():
		return false
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if not bool(full_game_vote_submitted_by_peer.get(pid, false)):
			return false
	return true


func _record_completed_full_game_vote_round() -> void:
	var approve_count: int = 0
	var reject_count: int = 0
	var vote_entries: Array = []
	var ordered_ids: Array = get_full_game_ordered_peer_ids()
	for pid_v in ordered_ids:
		var pid: int = int(pid_v)
		var choice: String = get_full_game_vote_choice(pid)
		if choice == "Approve":
			approve_count += 1
		else:
			reject_count += 1
		vote_entries.append({
			"peer_id": pid,
			"choice": choice
		})
	full_game_vote_history.append({
		"round_index": full_game_rounds_completed + 1,
		"approve_count": approve_count,
		"reject_count": reject_count,
		"passed": approve_count > reject_count,
		"votes": vote_entries,
		"recorded_at_msec": Time.get_ticks_msec()
	})


func _reveal_primary_states_for_final_results() -> void:
	revealed_primary_states_by_peer.clear()
	for pid_v in get_full_game_ordered_peer_ids():
		var pid: int = int(pid_v)
		revealed_primary_states_by_peer[pid] = get_primary_state_for_peer(pid)
	_broadcast_revealed_primary_states()


func reveal_primary_states_for_results() -> void:
	if not multiplayer.is_server():
		return
	_reveal_primary_states_for_final_results()


func get_revealed_primary_state_for_peer(peer_id: int) -> String:
	var pid: int = int(peer_id)
	var state_name: String = str(revealed_primary_states_by_peer.get(pid, PRIMARY_STATE_HUMAN))
	return PRIMARY_STATE_HYBRID if state_name == PRIMARY_STATE_HYBRID else PRIMARY_STATE_HUMAN


func _revealed_primary_states_snapshot_for_network() -> Array:
	var out: Array = []
	for pid_v in revealed_primary_states_by_peer.keys():
		var pid: int = int(pid_v)
		out.append({
			"peer_id": pid,
			"state_name": get_revealed_primary_state_for_peer(pid)
		})
	out.sort_custom(func(a, b): return int(a["peer_id"]) < int(b["peer_id"]))
	return out


func _broadcast_revealed_primary_states() -> void:
	if not multiplayer.is_server():
		return
	var snap: Array = _revealed_primary_states_snapshot_for_network()
	relay_revealed_primary_states(snap)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_revealed_primary_states.rpc_id(pid, snap)


@rpc("any_peer", "reliable")
func relay_revealed_primary_states(entries: Array) -> void:
	revealed_primary_states_by_peer.clear()
	for e in entries:
		if e is Dictionary and e.has("peer_id") and e.has("state_name"):
			var pid: int = int(e["peer_id"])
			revealed_primary_states_by_peer[pid] = PRIMARY_STATE_HYBRID if str(e["state_name"]) == PRIMARY_STATE_HYBRID else PRIMARY_STATE_HUMAN
	revealed_primary_states_updated.emit()


@rpc("any_peer", "reliable")
func request_revealed_primary_states_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_revealed_primary_states.rpc_id(requester, _revealed_primary_states_snapshot_for_network())


func record_mission_outcome(mission_passed: bool) -> void:
	if not multiplayer.is_server():
		return
	if mission_passed:
		missions_passed_count += 1
	else:
		missions_failed_count += 1
	_broadcast_mission_results()


func _broadcast_mission_results() -> void:
	if not multiplayer.is_server():
		return
	relay_mission_results(missions_passed_count, missions_failed_count)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_mission_results.rpc_id(pid, missions_passed_count, missions_failed_count)


@rpc("any_peer", "reliable")
func relay_mission_results(passed_count: int, failed_count: int) -> void:
	missions_passed_count = maxi(0, int(passed_count))
	missions_failed_count = maxi(0, int(failed_count))
	mission_results_updated.emit(missions_passed_count, missions_failed_count)


@rpc("any_peer", "reliable")
func request_mission_results_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_mission_results.rpc_id(requester, missions_passed_count, missions_failed_count)


func submit_full_game_vote_for_peer(peer_id: int, vote_choice: String) -> void:
	if not multiplayer.is_server():
		return
	var pid: int = int(peer_id)
	if not players.has(pid):
		return
	full_game_vote_choice_by_peer[pid] = "Reject" if vote_choice == "Reject" else "Approve"
	full_game_vote_submitted_by_peer[pid] = true
	_broadcast_full_game_vote_submissions()
	if not full_game_vote_results_transitioned and _all_full_game_votes_submitted():
		_record_completed_full_game_vote_round()
		var approve_count: int = 0
		var reject_count: int = 0
		for player_id_v in players.keys():
			var player_id: int = int(player_id_v)
			if get_full_game_vote_choice(player_id) == "Approve":
				approve_count += 1
			else:
				reject_count += 1
		if approve_count > reject_count:
			full_game_consecutive_vote_failures = 0
		else:
			full_game_consecutive_vote_failures += 1
		full_game_vote_results_transitioned = true
		if full_game_consecutive_vote_failures >= 5:
			_reveal_primary_states_for_final_results()
			load_game.rpc("res://final_results_lobby.tscn")
		else:
			load_game.rpc("res://vote_results_lobby.tscn")


@rpc("any_peer", "reliable")
func request_submit_full_game_vote(vote_choice: String) -> void:
	if not multiplayer.is_server():
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if sender == 0:
		return
	submit_full_game_vote_for_peer(sender, vote_choice)


@rpc("any_peer", "reliable")
func request_set_full_game_mission_state(peer_id: int, mission_state_name: String) -> void:
	if not multiplayer.is_server():
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if sender != captain_peer_id:
		return
	set_full_game_mission_state_for_peer(int(peer_id), mission_state_name)


func is_captain_peer(peer_id: int) -> bool:
	return captain_peer_id != 0 and int(peer_id) == captain_peer_id


func _player_display_name_for_order(peer_id: int) -> String:
	var info: Variant = players.get(peer_id, null)
	if info is Dictionary:
		var raw_name: String = str((info as Dictionary).get("name", "")).strip_edges()
		if not raw_name.is_empty():
			return raw_name
	return "Player %d" % peer_id


func get_full_game_ordered_peer_ids() -> Array:
	var ordered: Array = []
	for pid_v in full_game_player_order:
		var pid: int = int(pid_v)
		if players.has(pid):
			ordered.append(pid)
	var missing: Array = []
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if not ordered.has(pid):
			missing.append(pid)
	missing.sort_custom(func(a, b):
		var name_a: String = _player_display_name_for_order(int(a)).to_lower()
		var name_b: String = _player_display_name_for_order(int(b)).to_lower()
		if name_a == name_b:
			return int(a) < int(b)
		return name_a < name_b
	)
	for pid in missing:
		ordered.append(int(pid))
	return ordered


func _broadcast_full_game_player_order() -> void:
	if not multiplayer.is_server():
		return
	relay_full_game_player_order(full_game_player_order.duplicate())
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_player_order.rpc_id(pid, full_game_player_order.duplicate())


func _broadcast_captain_assignment() -> void:
	if not multiplayer.is_server():
		return
	relay_captain_assignment(captain_peer_id)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_captain_assignment.rpc_id(pid, captain_peer_id)


func _broadcast_briefcase_carrier() -> void:
	if not multiplayer.is_server():
		return
	relay_briefcase_carrier(briefcase_carrier_peer_id)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_briefcase_carrier.rpc_id(pid, briefcase_carrier_peer_id)


func _full_game_mission_states_snapshot_for_network() -> Array:
	var out: Array = []
	for pid_v in full_game_mission_states_by_peer.keys():
		var pid: int = int(pid_v)
		out.append({
			"peer_id": pid,
			"mission_state": get_full_game_mission_state_for_peer(pid)
		})
	out.sort_custom(func(a, b): return int(a["peer_id"]) < int(b["peer_id"]))
	return out


func _broadcast_full_game_mission_states() -> void:
	if not multiplayer.is_server():
		return
	var snap: Array = _full_game_mission_states_snapshot_for_network()
	relay_full_game_mission_states(snap)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_mission_states.rpc_id(pid, snap)


func _full_game_vote_submissions_snapshot_for_network() -> Array:
	var out: Array = []
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		out.append({
			"peer_id": pid,
			"vote_choice": get_full_game_vote_choice(pid),
			"submitted": is_full_game_vote_submitted(pid)
		})
	out.sort_custom(func(a, b): return int(a["peer_id"]) < int(b["peer_id"]))
	return out


func _broadcast_full_game_vote_submissions() -> void:
	if not multiplayer.is_server():
		return
	var snap: Array = _full_game_vote_submissions_snapshot_for_network()
	relay_full_game_vote_submissions(snap)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_vote_submissions.rpc_id(pid, snap)


@rpc("any_peer", "reliable")
func relay_full_game_player_order(peer_ids: Array) -> void:
	full_game_player_order.clear()
	for pid_v in peer_ids:
		full_game_player_order.append(int(pid_v))
	full_game_player_order_updated.emit()


@rpc("any_peer", "reliable")
func request_full_game_player_order_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_full_game_player_order.rpc_id(requester, full_game_player_order.duplicate())


@rpc("any_peer", "reliable")
func relay_captain_assignment(peer_id: int) -> void:
	captain_peer_id = int(peer_id)
	captain_assignment_updated.emit()


@rpc("any_peer", "reliable")
func request_captain_assignment_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_captain_assignment.rpc_id(requester, captain_peer_id)


@rpc("any_peer", "reliable")
func relay_briefcase_carrier(peer_id: int) -> void:
	briefcase_carrier_peer_id = int(peer_id)
	briefcase_carrier_updated.emit()


@rpc("any_peer", "reliable")
func request_briefcase_carrier_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_briefcase_carrier.rpc_id(requester, briefcase_carrier_peer_id)


@rpc("any_peer", "reliable")
func relay_full_game_mission_states(entries: Array) -> void:
	full_game_mission_states_by_peer.clear()
	for e in entries:
		if e is Dictionary and e.has("peer_id") and e.has("mission_state"):
			var pid: int = int(e["peer_id"])
			_set_full_game_mission_state_for_peer(pid, str(e["mission_state"]))
	full_game_mission_states_updated.emit()


@rpc("any_peer", "reliable")
func request_full_game_mission_states_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_full_game_mission_states.rpc_id(requester, _full_game_mission_states_snapshot_for_network())


@rpc("any_peer", "reliable")
func relay_full_game_vote_submissions(entries: Array) -> void:
	full_game_vote_choice_by_peer.clear()
	full_game_vote_submitted_by_peer.clear()
	for e in entries:
		if e is Dictionary and e.has("peer_id"):
			var pid: int = int(e["peer_id"])
			full_game_vote_choice_by_peer[pid] = "Reject" if str(e.get("vote_choice", "Approve")) == "Reject" else "Approve"
			full_game_vote_submitted_by_peer[pid] = bool(e.get("submitted", false))
	full_game_vote_submissions_updated.emit()


@rpc("any_peer", "reliable")
func request_full_game_vote_submissions_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_full_game_vote_submissions.rpc_id(requester, _full_game_vote_submissions_snapshot_for_network())


func _send_primary_state_to_peer(peer_id: int) -> void:
	var state_name: String = get_primary_state_for_peer(peer_id)
	if peer_id == 1:
		relay_primary_state(state_name)
		return
	relay_primary_state.rpc_id(peer_id, state_name)


@rpc("any_peer", "reliable")
func relay_primary_state(state_name: String) -> void:
	local_primary_state = PRIMARY_STATE_HYBRID if state_name == PRIMARY_STATE_HYBRID else PRIMARY_STATE_HUMAN
	primary_state_updated.emit(local_primary_state)


@rpc("any_peer", "reliable")
func request_primary_state_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	_send_primary_state_to_peer(requester)


@rpc("any_peer", "reliable")
func relay_single_mission_mode(enabled: bool) -> void:
	single_mission_mode = enabled
	game_mode_updated.emit(single_mission_mode)


@rpc("any_peer", "reliable")
func request_game_mode_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_single_mission_mode.rpc_id(requester, single_mission_mode)


@rpc("any_peer", "reliable")
func relay_selected_mission(mission_id: int) -> void:
	selected_mission = clampi(mission_id, 1, 3)
	mission_selection_updated.emit(selected_mission)


@rpc("any_peer", "reliable")
func request_selected_mission_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_selected_mission.rpc_id(requester, selected_mission)


func set_single_mission_mode(enabled: bool) -> void:
	if not multiplayer.is_server():
		return
	if single_mission_mode == enabled:
		return
	single_mission_mode = enabled
	game_mode_updated.emit(single_mission_mode)
	relay_single_mission_mode.rpc(single_mission_mode)


func set_selected_mission(mission_id: int) -> void:
	if not multiplayer.is_server():
		return
	var clamped: int = clampi(mission_id, 1, 3)
	if selected_mission == clamped:
		return
	selected_mission = clamped
	mission_selection_updated.emit(selected_mission)
	relay_selected_mission.rpc(selected_mission)


func advance_full_game_round(mission_passed: bool = true) -> void:
	if not multiplayer.is_server():
		return
	if single_mission_mode:
		return
	full_game_rounds_completed += 1
	advance_full_game_captain_rotation()
	if mission_passed:
		set_selected_mission((selected_mission % 3) + 1)
	full_game_consecutive_vote_failures = 0
	reset_full_game_vote_progress()
