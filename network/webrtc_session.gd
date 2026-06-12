extends Node

signal host_ready(join_code: String)
signal connection_failed(reason: String)
signal client_join_ready()
signal session_ended()
signal debug_log(line: String)

enum Role { NONE, HOST, CLIENT }

var _signaling: SignalingClient
var _role: Role = Role.NONE
var _room_id: String = ""
var _join_code: String = ""
var _host_secret: String = ""
var _peer_id: String = ""
var _peer_secret: String = ""
var _ice_servers: Array = []
var _godot_id: int = 0
var _webrtc_mp: WebRTCMultiplayerPeer
var _signal_since_id: int = 0
var _signal_poll_active: bool = false
var _client_poll_active: bool = false
var _client_pc: WebRTCPeerConnection
var _client_remote_desc_set: bool = false
var _client_pending_candidates: Array = []
var _client_status_patch_started: bool = false
var _peer_sessions: Dictionary = {}
var _closing: bool = false
var last_error: String = ""
var _debug_origin_ms: int = 0
var _client_last_conn_state: int = -1
var _client_last_gather_state: int = -1
var _client_last_signal_state: int = -1
var _client_last_mp_connected: bool = false


func _ready() -> void:
	_signaling = SignalingClient.new()
	add_child(_signaling)
	_signaling.debug_log.connect(_log)


func _log(message: String) -> void:
	var line := message
	if _debug_origin_ms > 0:
		var elapsed := (Time.get_ticks_msec() - _debug_origin_ms) / 1000.0
		line = "[+%.1fs] %s" % [elapsed, message]
	debug_log.emit(line)


func _session_active() -> bool:
	return not _closing and _webrtc_mp != null and _role != Role.NONE


func _host_session_active() -> bool:
	return _session_active() and _role == Role.HOST


func _client_session_active() -> bool:
	return _session_active() and _role == Role.CLIENT


func _process(_delta: float) -> void:
	if _webrtc_mp == null:
		return
	_webrtc_mp.poll()
	var lobby: Node = get_parent()
	if lobby != null and lobby.multiplayer.multiplayer_peer == _webrtc_mp:
		if not lobby.has_method("should_poll_multiplayer") or lobby.should_poll_multiplayer():
			lobby.multiplayer.poll()
	if _role == Role.HOST:
		for api_id in _peer_sessions.keys():
			var session: Dictionary = _peer_sessions[api_id]
			var godot_id: int = int(session.get("godot_id", 0))
			if godot_id <= 0 or not _webrtc_mp.has_peer(godot_id):
				continue
			var conn: WebRTCPeerConnection = _webrtc_mp.get_peer(godot_id).connection
			conn.poll()
			_host_notify_peer_connected_if_ready(api_id, session, godot_id)
	elif _role == Role.CLIENT and _client_pc != null:
		_client_pc.poll()
		_client_log_webrtc_states()
		_client_check_connected()


func start_host(display_name: String = "") -> Error:
	last_error = ""
	if not WebRtcConfig.is_webrtc_available():
		last_error = "WebRTC is not available on this platform."
		return ERR_UNAVAILABLE
	if not WebRtcConfig.is_api_key_configured():
		last_error = "Set your API key in network/webrtc_config.gd (replace YOUR_API_KEY)."
		return ERR_CANT_CREATE
	await close_session()
	_role = Role.HOST
	var result: Dictionary = await _signaling.create_room(display_name)
	if not result.get("ok", false):
		_role = Role.NONE
		last_error = str(result.get("error", "Failed to create room"))
		connection_failed.emit(last_error)
		return ERR_CANT_CREATE
	var data: Dictionary = result.data
	_room_id = str(data.get("room_id", ""))
	_join_code = str(data.get("join_code", ""))
	_host_secret = str(data.get("host_secret", ""))
	_ice_servers = data.get("ice_servers", [])
	if _room_id.is_empty() or _host_secret.is_empty():
		_role = Role.NONE
		last_error = "Invalid create room response"
		connection_failed.emit(last_error)
		return ERR_PARSE_ERROR
	_webrtc_mp = WebRTCMultiplayerPeer.new()
	var err := _webrtc_mp.create_server()
	if err != OK:
		_role = Role.NONE
		last_error = "WebRTC server init failed: %s" % error_string(err)
		connection_failed.emit(last_error)
		return err
	get_parent().multiplayer.multiplayer_peer = _webrtc_mp
	_signal_since_id = 0
	await _host_poll_roster_once()
	_host_signal_poll_loop()
	host_ready.emit(_join_code)
	return OK


func start_client(join_code: String, display_name: String = "") -> Error:
	last_error = ""
	_debug_origin_ms = Time.get_ticks_msec()
	_reset_client_debug_state()
	_log("--- Client join started (code=%s) ---" % WebRtcConfig.normalize_join_code(join_code))
	if not WebRtcConfig.is_webrtc_available():
		last_error = "WebRTC is not available on this platform."
		_log("ERROR: %s" % last_error)
		return ERR_UNAVAILABLE
	if not WebRtcConfig.is_api_key_configured():
		last_error = "Set your API key in network/webrtc_config.gd (replace YOUR_API_KEY)."
		_log("ERROR: %s" % last_error)
		return ERR_CANT_CREATE
	_log("Closing any previous session…")
	await close_session()
	_role = Role.CLIENT
	var code := WebRtcConfig.normalize_join_code(join_code)
	if not WebRtcConfig.is_join_code_valid(code):
		_role = Role.NONE
		last_error = WebRtcConfig.join_code_prompt()
		_log("ERROR: %s" % last_error)
		connection_failed.emit(last_error)
		return ERR_INVALID_PARAMETER
	_log("Looking up room for code %s…" % code)
	var lookup: Dictionary = await _signaling.lookup_room(code)
	if not lookup.get("ok", false):
		_role = Role.NONE
		last_error = str(lookup.get("error", "Room not found"))
		_log("ERROR: lookup failed — %s" % last_error)
		connection_failed.emit(last_error)
		return ERR_DOES_NOT_EXIST
	var lookup_data: Dictionary = lookup.data
	_room_id = str(lookup_data.get("room_id", ""))
	_log("Lookup OK — room_id=%s" % _room_id)
	if _room_id.is_empty():
		_role = Role.NONE
		last_error = "Invalid lookup response"
		_log("ERROR: %s" % last_error)
		connection_failed.emit(last_error)
		return ERR_PARSE_ERROR
	_log("Joining room as client (display_name=%s)…" % display_name)
	var joined: Dictionary = await _signaling.join_room(_room_id, display_name)
	if not joined.get("ok", false):
		_role = Role.NONE
		last_error = str(joined.get("error", "Failed to join room"))
		_log("ERROR: join failed — %s" % last_error)
		connection_failed.emit(last_error)
		return ERR_CANT_CREATE
	var join_data: Dictionary = joined.data
	_peer_id = str(join_data.get("peer_id", ""))
	_peer_secret = str(join_data.get("peer_secret", ""))
	_ice_servers = join_data.get("ice_servers", [])
	var slot: int = int(join_data.get("slot", 0))
	_godot_id = slot
	_log("Join OK — peer_id=%s slot=%d godot_id=%d" % [_peer_id, slot, _godot_id])
	for ice_line in WebRtcConfig.describe_ice_server_lines(_ice_servers):
		_log(ice_line)
	if _peer_id.is_empty() or _peer_secret.is_empty() or _godot_id < 2:
		_role = Role.NONE
		last_error = "Invalid join response"
		_log("ERROR: %s" % last_error)
		connection_failed.emit(last_error)
		return ERR_PARSE_ERROR
	_log("Creating WebRTCMultiplayerPeer client (unique_id=%d)…" % _godot_id)
	_webrtc_mp = WebRTCMultiplayerPeer.new()
	var err := _webrtc_mp.create_client(_godot_id)
	if err != OK:
		_role = Role.NONE
		last_error = "WebRTC client init failed: %s" % error_string(err)
		_log("ERROR: %s" % last_error)
		connection_failed.emit(last_error)
		return err
	_log("Initializing WebRTCPeerConnection to host (peer 1)…")
	_client_pc = WebRTCPeerConnection.new()
	err = _client_pc.initialize(WebRtcConfig.normalize_ice_servers(_ice_servers))
	if err != OK:
		_role = Role.NONE
		last_error = "WebRTC init failed: %s" % error_string(err)
		_log("ERROR: %s" % last_error)
		connection_failed.emit(last_error)
		return err
	_client_pc.session_description_created.connect(_client_on_session_description)
	_client_pc.ice_candidate_created.connect(_client_on_ice_candidate)
	if not _client_session_active():
		_role = Role.NONE
		last_error = "WebRTC client session ended before peer setup."
		_log("ERROR: %s" % last_error)
		connection_failed.emit(last_error)
		return ERR_CANT_CONNECT
	err = _webrtc_mp.add_peer(_client_pc, 1)
	if err != OK:
		_role = Role.NONE
		last_error = "Failed to add host peer: %s" % error_string(err)
		_log("ERROR: %s" % last_error)
		connection_failed.emit(last_error)
		return err
	_assign_multiplayer_peer()
	_log("WebRTC multiplayer peer assigned (unique_id=%d)" % _godot_id)
	_log("Peer added — polling signaling for host offer (up to %.0fs)…" % WebRtcConfig.CLIENT_CONNECT_TIMEOUT_SEC)
	_signal_since_id = 0
	_client_signal_poll_loop()
	return await _await_client_connected(WebRtcConfig.CLIENT_CONNECT_TIMEOUT_SEC)


func close_session() -> void:
	if _closing:
		return
	_closing = true
	_signal_poll_active = false
	_client_poll_active = false
	if _role == Role.CLIENT and not _peer_id.is_empty() and not _peer_secret.is_empty():
		_signaling.leave_room(_room_id, _peer_id, _peer_secret)
	elif _role == Role.HOST and not _host_secret.is_empty() and not _room_id.is_empty():
		_signaling.end_room(_room_id, _host_secret)
	if _webrtc_mp != null:
		_webrtc_mp.close()
	_webrtc_mp = null
	_client_pc = null
	if is_instance_valid(get_parent()):
		get_parent().multiplayer.multiplayer_peer = null
	_reset_state()
	_closing = false
	session_ended.emit()


func get_join_code() -> String:
	return _join_code


func _reset_state() -> void:
	_role = Role.NONE
	_room_id = ""
	_join_code = ""
	_host_secret = ""
	_peer_id = ""
	_peer_secret = ""
	_ice_servers = []
	_godot_id = 0
	_signal_since_id = 0
	_client_remote_desc_set = false
	_client_pending_candidates.clear()
	_client_status_patch_started = false
	_peer_sessions.clear()
	_reset_client_debug_state()


func _reset_client_debug_state() -> void:
	_client_last_conn_state = -1
	_client_last_gather_state = -1
	_client_last_signal_state = -1
	_client_last_mp_connected = false


func _client_log_webrtc_states() -> void:
	if _client_pc == null or _role != Role.CLIENT:
		return
	var conn_state: int = _client_pc.get_connection_state()
	if conn_state != _client_last_conn_state:
		_client_last_conn_state = conn_state
		_log("WebRTC connection: %s" % _connection_state_name(conn_state))
	var gather_state: int = _client_pc.get_gathering_state()
	if gather_state != _client_last_gather_state:
		_client_last_gather_state = gather_state
		_log("ICE gathering: %s" % _gathering_state_name(gather_state))
	var signal_state: int = _client_pc.get_signaling_state()
	if signal_state != _client_last_signal_state:
		_client_last_signal_state = signal_state
		_log("Signaling: %s" % _signaling_state_name(signal_state))
	if _webrtc_mp != null and _webrtc_mp.has_peer(1):
		var mp_connected: bool = bool(_webrtc_mp.get_peer(1).get("connected", false))
		if mp_connected != _client_last_mp_connected:
			_client_last_mp_connected = mp_connected
			_log("Multiplayer data channel to host: %s" % ("connected" if mp_connected else "not connected"))


func _connection_state_name(state: int) -> String:
	match state:
		WebRTCPeerConnection.STATE_NEW:
			return "new"
		WebRTCPeerConnection.STATE_CONNECTING:
			return "connecting"
		WebRTCPeerConnection.STATE_CONNECTED:
			return "connected"
		WebRTCPeerConnection.STATE_DISCONNECTED:
			return "disconnected"
		WebRTCPeerConnection.STATE_FAILED:
			return "failed"
		WebRTCPeerConnection.STATE_CLOSED:
			return "closed"
		_:
			return "unknown(%d)" % state


func _gathering_state_name(state: int) -> String:
	match state:
		WebRTCPeerConnection.GATHERING_STATE_NEW:
			return "new"
		WebRTCPeerConnection.GATHERING_STATE_GATHERING:
			return "gathering"
		WebRTCPeerConnection.GATHERING_STATE_COMPLETE:
			return "complete"
		_:
			return "unknown(%d)" % state


func _signaling_state_name(state: int) -> String:
	match state:
		WebRTCPeerConnection.SIGNALING_STATE_STABLE:
			return "stable"
		WebRTCPeerConnection.SIGNALING_STATE_HAVE_LOCAL_OFFER:
			return "have-local-offer"
		WebRTCPeerConnection.SIGNALING_STATE_HAVE_REMOTE_OFFER:
			return "have-remote-offer"
		WebRTCPeerConnection.SIGNALING_STATE_HAVE_LOCAL_PRANSWER:
			return "have-local-pranswer"
		WebRTCPeerConnection.SIGNALING_STATE_HAVE_REMOTE_PRANSWER:
			return "have-remote-pranswer"
		WebRTCPeerConnection.SIGNALING_STATE_CLOSED:
			return "closed"
		_:
			return "unknown(%d)" % state


func _wait_poll_interval(interval_sec: float) -> void:
	var deadline := Time.get_ticks_msec() + int(interval_sec * 1000.0)
	while Time.get_ticks_msec() < deadline and not _closing:
		await get_tree().process_frame


func _host_signal_poll_loop() -> void:
	_signal_poll_active = true
	while _signal_poll_active and _role == Role.HOST and not _closing:
		await _host_poll_roster_once()
		var keep_polling := await _host_poll_signals_once()
		if not keep_polling or not _signal_poll_active:
			break
		await _wait_poll_interval(WebRtcConfig.SIGNAL_POLL_SEC)


func _host_poll_signals_once() -> bool:
	if not _host_session_active():
		return false
	var keep_polling := true
	while keep_polling and _signal_poll_active:
		var result: Dictionary = await _signaling.poll_signals(_room_id, "host", _signal_since_id)
		if not _host_session_active():
			return false
		if not result.get("ok", false):
			if int(result.get("status", 0)) >= 400:
				last_error = str(result.get("error", "Signal poll failed"))
				connection_failed.emit(last_error)
				_signal_poll_active = false
			return false
		var data: Dictionary = result.data
		var signals: Array = data.get("signals", [])
		for sig in signals:
			if sig is Dictionary:
				_host_process_signal(sig)
		_signal_since_id = int(data.get("next_since_id", _signal_since_id))
		keep_polling = signals.size() >= WebRtcConfig.MAX_SIGNAL_BATCH
	return true


func _host_poll_roster_once() -> void:
	if not _host_session_active():
		return
	var result: Dictionary = await _signaling.get_room(_room_id)
	if not _host_session_active():
		return
	if not result.get("ok", false):
		push_warning("Host roster poll failed: %s" % str(result.get("error", "unknown")))
		return
	var room: Dictionary = result.data
	_process_roster_peers(room.get("peers", []))


func _process_roster_peers(peers: Array) -> void:
	if not _host_session_active():
		return
	for p in peers:
		if typeof(p) != TYPE_DICTIONARY:
			continue
		if str(p.get("kind", "")) != "client":
			continue
		var api_id := str(p.get("peer_id", ""))
		if api_id.is_empty() or _peer_sessions.has(api_id):
			continue
		var slot: int = int(p.get("slot", 0))
		_log("Roster: new client %s (slot %d) — starting WebRTC offer" % [api_id, slot])
		_host_begin_peer(api_id, slot)


func _host_notify_peer_connected_if_ready(api_peer_id: String, session: Dictionary, godot_id: int) -> void:
	if not _host_session_active():
		return
	if session.get("multiplayer_notified", false):
		return
	if not _webrtc_mp.get_peer(godot_id).get("connected", false):
		return
	session["multiplayer_notified"] = true
	var lobby: Node = get_parent()
	if lobby == null or not lobby.multiplayer.is_server():
		return
	if lobby.has_method("_on_player_connected"):
		lobby.call_deferred("_on_player_connected", godot_id)
	_host_send_lobby_snapshot_to_api_peer(api_peer_id)


func _host_begin_peer(api_peer_id: String, slot: int) -> void:
	if not _host_session_active():
		return
	var godot_id: int = slot
	var pc := WebRTCPeerConnection.new()
	var init_err := pc.initialize(WebRtcConfig.normalize_ice_servers(_ice_servers))
	if init_err != OK:
		push_warning("WebRTC init failed for peer %s" % api_peer_id)
		return
	pc.session_description_created.connect(_host_on_session_description.bind(api_peer_id, godot_id))
	pc.ice_candidate_created.connect(_host_on_ice_candidate.bind(api_peer_id))
	if not _host_session_active():
		pc.close()
		return
	var add_err := _webrtc_mp.add_peer(pc, godot_id)
	if add_err != OK:
		pc.close()
		push_warning("add_peer failed for %s: %s" % [api_peer_id, error_string(add_err)])
		return
	_peer_sessions[api_peer_id] = {
		"godot_id": godot_id,
		"remote_desc_set": false,
		"pending_candidates": [],
		"signaling_done": false,
		"multiplayer_notified": false,
	}
	pc.create_offer()


func _host_on_session_description(type: String, sdp: String, api_peer_id: String, godot_id: int) -> void:
	if not _host_session_active() or not _webrtc_mp.has_peer(godot_id):
		return
	_webrtc_mp.get_peer(godot_id).connection.set_local_description(type, sdp)
	if type != "offer":
		return
	await _signaling.send_host_signal(
		_room_id,
		_host_secret,
		api_peer_id,
		"offer",
		{"type": type, "sdp": sdp}
	)


func _host_on_ice_candidate(mid: String, index: int, sdp: String, api_peer_id: String) -> void:
	if not _peer_sessions.has(api_peer_id):
		return
	var session: Dictionary = _peer_sessions[api_peer_id]
	if session.get("signaling_done", false):
		return
	await _signaling.send_host_signal(
		_room_id,
		_host_secret,
		api_peer_id,
		"ice_candidate",
		{"candidate": sdp, "sdpMid": mid, "sdpMLineIndex": index}
	)


func _host_process_signal(sig: Dictionary) -> void:
	if not _host_session_active():
		return
	var sender := str(sig.get("sender_peer_id", ""))
	var sig_type := str(sig.get("signal_type", ""))
	var payload: Dictionary = sig.get("payload", {})
	match sig_type:
		"lobby_register":
			_host_handle_lobby_register(sender, payload)
			return
		"lobby_snapshot_request":
			_host_send_lobby_snapshot_to_api_peer(sender)
			return
	if not _peer_sessions.has(sender):
		return
	var session: Dictionary = _peer_sessions[sender]
	if session.get("signaling_done", false):
		return
	var godot_id: int = int(session.get("godot_id", 0))
	if not _webrtc_mp.has_peer(godot_id):
		return
	var pc: WebRTCPeerConnection = _webrtc_mp.get_peer(godot_id).connection
	match sig_type:
		"answer":
			pc.set_remote_description("answer", str(payload.get("sdp", "")))
			session["remote_desc_set"] = true
			_flush_pending_candidates(pc, session)
			if _webrtc_mp.get_peer(godot_id).get("connected", false):
				session["signaling_done"] = true
		"ice_candidate":
			_queue_ice_candidate(pc, session, payload)


func _client_signal_poll_loop() -> void:
	_client_poll_active = true
	while _client_poll_active and _role == Role.CLIENT and not _closing:
		var keep_polling := await _client_poll_signals_once()
		if not keep_polling or not _client_poll_active or _client_status_patch_started:
			break
		await _wait_poll_interval(WebRtcConfig.SIGNAL_POLL_SEC)


func _client_poll_signals_once() -> bool:
	var keep_polling := true
	while keep_polling and _client_poll_active:
		var result: Dictionary = await _signaling.poll_signals(_room_id, _peer_id, _signal_since_id)
		if not result.get("ok", false):
			if int(result.get("status", 0)) >= 400:
				last_error = str(result.get("error", "Signal poll failed"))
				_log("ERROR: signal poll failed — %s" % last_error)
				connection_failed.emit(last_error)
				_client_poll_active = false
			return false
		var data: Dictionary = result.data
		var signals: Array = data.get("signals", [])
		if not signals.is_empty():
			_log("Signal poll: %d message(s), since_id=%d" % [signals.size(), _signal_since_id])
		for sig in signals:
			if sig is Dictionary:
				_client_process_signal(sig)
		_signal_since_id = int(data.get("next_since_id", _signal_since_id))
		keep_polling = signals.size() >= WebRtcConfig.MAX_SIGNAL_BATCH
		if _client_status_patch_started:
			_client_poll_active = false
			return false
	return true


func _client_process_signal(sig: Dictionary) -> void:
	if _client_pc == null:
		return
	var sig_type := str(sig.get("signal_type", ""))
	var payload: Dictionary = sig.get("payload", {})
	match sig_type:
		"offer":
			var sdp := str(payload.get("sdp", ""))
			_log("Received offer from host (%d bytes SDP)" % sdp.length())
			_client_pc.set_remote_description("offer", sdp)
			_client_remote_desc_set = true
			_flush_client_pending()
		"lobby_snapshot":
			_client_handle_lobby_snapshot(payload)
		"ice_candidate":
			var candidate := str(payload.get("candidate", ""))
			if _client_remote_desc_set:
				_log("Received ICE candidate from host: %s" % _short_ice_candidate(candidate))
				_add_ice_candidate(_client_pc, payload)
			else:
				_log("Queued ICE candidate from host (waiting for offer): %s" % _short_ice_candidate(candidate))
				_client_pending_candidates.append(payload)
		_:
			_log("Received unknown signal type: %s" % sig_type)


func _client_on_session_description(type: String, sdp: String) -> void:
	if _client_pc == null:
		return
	_log("Local session description created: %s (%d bytes)" % [type, sdp.length()])
	_client_pc.set_local_description(type, sdp)
	if type != "answer":
		return
	_log("Sending answer to host via signaling…")
	await _signaling.send_peer_signal(
		_room_id,
		_peer_secret,
		_peer_id,
		"answer",
		{"type": type, "sdp": sdp}
	)
	_log("Answer sent to host")


func _client_on_ice_candidate(mid: String, index: int, sdp: String) -> void:
	if _client_status_patch_started:
		return
	_log("Sending local ICE candidate: %s" % _short_ice_candidate(sdp))
	await _signaling.send_peer_signal(
		_room_id,
		_peer_secret,
		_peer_id,
		"ice_candidate",
		{"candidate": sdp, "sdpMid": mid, "sdpMLineIndex": index}
	)


func _client_check_connected() -> void:
	if _client_status_patch_started or _webrtc_mp == null:
		return
	if not _webrtc_mp.has_peer(1):
		return
	if not _webrtc_mp.get_peer(1).get("connected", false):
		return
	_client_status_patch_started = true
	_client_poll_active = false
	_log("Data channel open — WebRTC ready")
	_client_patch_peer_status()


func _client_patch_peer_status() -> void:
	_log("Updating peer status to connected on server…")
	await _signaling.update_peer_status(_room_id, _peer_id, _peer_secret, "connected")
	_log("Peer status updated — WebRTC join complete")
	client_join_ready.emit()


func _await_client_connected(timeout_sec: float) -> Error:
	var deadline := Time.get_ticks_msec() + int(timeout_sec * 1000.0)
	while _role == Role.CLIENT and not _client_status_patch_started and not _closing:
		if Time.get_ticks_msec() >= deadline:
			last_error = (
				"Timed out waiting for host connection after %.0fs. "
				% timeout_sec
				+ "Keep the host browser tab visible and check its connection log for "
				+ "'Roster: new client' and 'Received offer from host'."
			)
			_log("ERROR: %s" % last_error)
			_client_poll_active = false
			connection_failed.emit(last_error)
			await close_session()
			return ERR_TIMEOUT
		await get_tree().process_frame
	if _client_status_patch_started:
		_log("--- Client join succeeded ---")
		return OK
	last_error = "Connection cancelled."
	_log("ERROR: %s" % last_error)
	return ERR_CANT_CONNECT


func _short_ice_candidate(candidate: String) -> String:
	if candidate.length() <= 96:
		return candidate
	return candidate.substr(0, 96) + "…"


func _assign_multiplayer_peer() -> void:
	var lobby: Node = get_parent()
	if lobby == null or _webrtc_mp == null:
		return
	lobby.multiplayer.multiplayer_peer = _webrtc_mp


func sync_lobby_via_signaling(player_info: Dictionary) -> void:
	if _role != Role.CLIENT or _peer_id.is_empty():
		return
	_log("Sending lobby_register via signaling…")
	await _signaling.send_peer_signal(
		_room_id,
		_peer_secret,
		_peer_id,
		"lobby_register",
		{"godot_id": _godot_id, "info": player_info}
	)
	_log("Requesting lobby_snapshot via signaling…")
	await _signaling.send_peer_signal(
		_room_id,
		_peer_secret,
		_peer_id,
		"lobby_snapshot_request",
		{"godot_id": _godot_id}
	)


func _host_handle_lobby_register(api_peer_id: String, payload: Dictionary) -> void:
	var godot_id: int = int(payload.get("godot_id", 0))
	var info: Variant = payload.get("info", {})
	if godot_id < 2 or info is not Dictionary:
		_log("Ignored lobby_register from %s (invalid payload)" % api_peer_id)
		return
	_log("Received lobby_register via signaling for godot_id=%d" % godot_id)
	var lobby: Node = get_parent()
	if lobby != null and lobby.has_method("register_player_from_signaling"):
		lobby.register_player_from_signaling(godot_id, info as Dictionary)
	await _host_send_lobby_snapshot_to_api_peer(api_peer_id)


func _host_send_lobby_snapshot_to_api_peer(api_peer_id: String) -> void:
	if api_peer_id.is_empty() or _host_secret.is_empty():
		return
	var lobby: Node = get_parent()
	if lobby == null or not lobby.has_method("_lobby_snapshot_for_network"):
		return
	var snap: Array = lobby._lobby_snapshot_for_network()
	_log("Sending lobby_snapshot via signaling to %s (%d entries)" % [api_peer_id, snap.size()])
	await _signaling.send_host_signal(
		_room_id,
		_host_secret,
		api_peer_id,
		"lobby_snapshot",
		{"entries": snap}
	)


func _client_handle_lobby_snapshot(payload: Dictionary) -> void:
	var entries: Variant = payload.get("entries", [])
	if entries is not Array:
		return
	_log("Received lobby_snapshot via signaling (%d entries)" % (entries as Array).size())
	var lobby: Node = get_parent()
	if lobby != null and lobby.has_method("apply_lobby_snapshot_from_signaling"):
		lobby.apply_lobby_snapshot_from_signaling(entries as Array)


func _queue_ice_candidate(pc: WebRTCPeerConnection, session: Dictionary, payload: Dictionary) -> void:
	if session.get("remote_desc_set", false):
		_add_ice_candidate(pc, payload)
	else:
		var pending: Array = session.get("pending_candidates", [])
		pending.append(payload)
		session["pending_candidates"] = pending


func _flush_pending_candidates(pc: WebRTCPeerConnection, session: Dictionary) -> void:
	var pending: Array = session.get("pending_candidates", [])
	for payload in pending:
		if payload is Dictionary:
			_add_ice_candidate(pc, payload)
	session["pending_candidates"] = []


func _flush_client_pending() -> void:
	for payload in _client_pending_candidates:
		if payload is Dictionary:
			_add_ice_candidate(_client_pc, payload)
	_client_pending_candidates.clear()


func _add_ice_candidate(pc: WebRTCPeerConnection, payload: Dictionary) -> void:
	var mid := str(payload.get("sdpMid", ""))
	var index: int = int(payload.get("sdpMLineIndex", 0))
	var candidate := str(payload.get("candidate", ""))
	if candidate.is_empty():
		return
	pc.add_ice_candidate(mid, index, candidate)
