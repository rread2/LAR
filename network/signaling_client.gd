class_name SignalingClient
extends Node

class SignalingError extends RefCounted:
	var status: int
	var message: String

	func _init(p_status: int, p_message: String) -> void:
		status = p_status
		message = p_message


signal debug_log(line: String)

var _http: HTTPRequest
var _telemetry_http: HTTPRequest
var _busy: bool = false
var _backoff_sec: float = 0.0


func _ready() -> void:
	_http = HTTPRequest.new()
	add_child(_http)
	_telemetry_http = HTTPRequest.new()
	add_child(_telemetry_http)


func create_room(display_name: String = "") -> Dictionary:
	var body := {
		"game_id": WebRtcConfig.GAME_ID,
		"display_name": display_name if not display_name.is_empty() else "Host",
		"host_kind": "screen",
		"max_peers": WebRtcConfig.MAX_PEERS,
		"visibility": "private",
	}
	return await _request_json(HTTPClient.METHOD_POST, "/api/rooms", body)


func lookup_room(join_code: String) -> Dictionary:
	var code := WebRtcConfig.normalize_join_code(join_code)
	return await _request_json(
		HTTPClient.METHOD_GET,
		"/api/rooms/lookup?code=%s" % code.uri_encode()
	)


func get_room(room_id: String) -> Dictionary:
	return await _request_json(HTTPClient.METHOD_GET, "/api/rooms/%s" % room_id)


func end_room(room_id: String, host_secret: String) -> Dictionary:
	return await _request_json(
		HTTPClient.METHOD_DELETE,
		"/api/rooms/%s" % room_id,
		{"host_secret": host_secret}
	)


func join_room(room_id: String, display_name: String = "") -> Dictionary:
	var body := {"kind": "screen"}
	if not display_name.is_empty():
		body["display_name"] = display_name
	return await _request_json(HTTPClient.METHOD_POST, "/api/rooms/%s/peers" % room_id, body)


func refresh_ice(room_id: String, host_secret: String = "", peer_id: String = "", peer_secret: String = "") -> Dictionary:
	var body: Dictionary = {}
	if not host_secret.is_empty():
		body["host_secret"] = host_secret
	elif not peer_secret.is_empty():
		body["peer_secret"] = peer_secret
		body["peer_id"] = peer_id
	return await _request_json(HTTPClient.METHOD_POST, "/api/rooms/%s/refresh-ice" % room_id, body)


func post_telemetry(payload: Dictionary) -> void:
	var url := WebRtcConfig.BASE_URL + "/api/telemetry/connect"
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"X-API-Key: %s" % WebRtcConfig.API_KEY,
	])
	_telemetry_http.request(url, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))


func update_peer_status(room_id: String, peer_id: String, peer_secret: String, status: String) -> Dictionary:
	return await _request_json(
		HTTPClient.METHOD_PATCH,
		"/api/rooms/%s/peers/%s" % [room_id, peer_id],
		{"peer_secret": peer_secret, "status": status}
	)


func leave_room(room_id: String, peer_id: String, peer_secret: String) -> Dictionary:
	return await _request_json(
		HTTPClient.METHOD_DELETE,
		"/api/rooms/%s/peers/%s" % [room_id, peer_id],
		{"peer_secret": peer_secret}
	)


func send_host_signal(
	room_id: String,
	host_secret: String,
	recipient_peer_id: String,
	signal_type: String,
	payload: Dictionary
) -> Dictionary:
	return await _request_json(
		HTTPClient.METHOD_POST,
		"/api/rooms/%s/signals" % room_id,
		{
			"host_secret": host_secret,
			"recipient_peer_id": recipient_peer_id,
			"signal_type": signal_type,
			"payload": payload,
		}
	)


func send_peer_signal(
	room_id: String,
	peer_secret: String,
	sender_peer_id: String,
	signal_type: String,
	payload: Dictionary
) -> Dictionary:
	return await _request_json(
		HTTPClient.METHOD_POST,
		"/api/rooms/%s/signals" % room_id,
		{
			"peer_secret": peer_secret,
			"sender_peer_id": sender_peer_id,
			"recipient_peer_id": "host",
			"signal_type": signal_type,
			"payload": payload,
		}
	)


func poll_signals(
	room_id: String,
	recipient_peer_id: String,
	since_id: int,
	limit: int = WebRtcConfig.MAX_SIGNAL_BATCH
) -> Dictionary:
	var path := "/api/rooms/%s/signals?recipient_peer_id=%s&since_id=%d&limit=%d" % [
		room_id,
		recipient_peer_id.uri_encode(),
		since_id,
		limit,
	]
	return await _request_json(HTTPClient.METHOD_GET, path)


func _request_json(method: int, path: String, body: Variant = null) -> Dictionary:
	while _busy:
		await get_tree().process_frame
	_busy = true
	var url := WebRtcConfig.BASE_URL + path
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"X-API-Key: %s" % WebRtcConfig.API_KEY,
	])
	var payload := ""
	if body != null:
		payload = JSON.stringify(body)
	var req_label := "%s %s" % [_http_method_name(method), path]
	if not payload.is_empty():
		req_label += " (%d bytes body)" % payload.length()
	debug_log.emit("HTTP -> %s" % req_label)
	var err := _http.request(url, headers, method, payload)
	if err != OK:
		_busy = false
		debug_log.emit("HTTP xx transport error: %s" % error_string(err))
		return {"ok": false, "error": "HTTP request failed: %s" % error_string(err)}
	var result: Array = await _http.request_completed
	_busy = false
	var response_code: int = int(result[1])
	var response_body: String = result[3].get_string_from_utf8()
	if response_code >= 500:
		debug_log.emit("HTTP %d server error — retrying after backoff" % response_code)
		_backoff_sec = clampf(
			(_backoff_sec if _backoff_sec > 0.0 else WebRtcConfig.BACKOFF_START_SEC) * 2.0,
			WebRtcConfig.BACKOFF_START_SEC,
			WebRtcConfig.BACKOFF_MAX_SEC
		)
		await get_tree().create_timer(_backoff_sec).timeout
		return await _request_json(method, path, body)
	_backoff_sec = 0.0
	if response_code >= 400:
		var detail := response_body
		var parsed_err: Variant = JSON.parse_string(response_body)
		if parsed_err is Dictionary and parsed_err.has("error"):
			detail = str(parsed_err.get("error"))
		debug_log.emit("HTTP %d error: %s" % [response_code, _truncate(detail, 240)])
		return {"ok": false, "status": response_code, "error": detail}
	debug_log.emit("HTTP %d OK (%d bytes)" % [response_code, response_body.length()])
	if response_body.is_empty():
		return {"ok": true, "status": response_code, "data": {}}
	var parsed: Variant = JSON.parse_string(response_body)
	if parsed == null:
		debug_log.emit("HTTP %d invalid JSON response" % response_code)
		return {"ok": false, "status": response_code, "error": "Invalid JSON response"}
	return {"ok": true, "status": response_code, "data": parsed}


func _http_method_name(method: int) -> String:
	match method:
		HTTPClient.METHOD_GET:
			return "GET"
		HTTPClient.METHOD_POST:
			return "POST"
		HTTPClient.METHOD_PATCH:
			return "PATCH"
		HTTPClient.METHOD_DELETE:
			return "DELETE"
		_:
			return "HTTP"


func _truncate(text: String, max_len: int) -> String:
	if text.length() <= max_len:
		return text
	return text.substr(0, max_len) + "…"
