class_name SignalPushGateway
extends Node

signal signal_received(sig: Dictionary)
signal open_state_changed(is_open: bool)
signal debug_log(line: String)

var _ws: WebSocketPeer
var _url: String = ""
var _should_run: bool = false
var _backoff_sec: float = 1.0
var _open: bool = false


func start(gateway_url: String) -> void:
	stop()
	_url = gateway_url
	if _url.is_empty():
		return
	_should_run = true
	_backoff_sec = 1.0
	_connect()


func stop() -> void:
	_should_run = false
	_set_open(false)
	if _ws != null:
		_ws.close()
		_ws = null


func is_open() -> bool:
	return _open


func _connect() -> void:
	if not _should_run or _url.is_empty():
		return
	_ws = WebSocketPeer.new()
	var err := _ws.connect_to_url(_url)
	if err != OK:
		debug_log.emit("WSS connect error: %s" % error_string(err))
		_schedule_reconnect()
		return
	debug_log.emit("WSS connecting to %s" % _mask_url(_url))


func _schedule_reconnect() -> void:
	if not _should_run:
		return
	_set_open(false)
	if _ws != null:
		_ws.close()
		_ws = null
	var wait := _backoff_sec
	_backoff_sec = minf(_backoff_sec * 2.0, 30.0)
	debug_log.emit("WSS reconnect in %.1fs" % wait)
	await get_tree().create_timer(wait).timeout
	if _should_run:
		_connect()


func _process(_delta: float) -> void:
	if _ws == null or not _should_run:
		return
	_ws.poll()
	var state := _ws.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN:
		if not _open:
			_set_open(true)
			_backoff_sec = 1.0
			debug_log.emit("WSS push gateway open")
		while _ws.get_available_packet_count() > 0:
			_handle_packet(_ws.get_packet())
	elif state == WebSocketPeer.STATE_CLOSED:
		if _open or _should_run:
			debug_log.emit("WSS closed (code=%d reason=%s)" % [
				_ws.get_close_code(),
				_ws.get_close_reason(),
			])
		if _should_run:
			_schedule_reconnect()


func _handle_packet(packet: PackedByteArray) -> void:
	var text := packet.get_string_from_utf8()
	if text.is_empty():
		return
	var parsed: Variant = JSON.parse_string(text)
	if parsed == null or not parsed is Dictionary:
		return
	var msg: Dictionary = parsed
	var msg_type := str(msg.get("type", ""))
	match msg_type:
		"signal":
			var sig: Variant = msg.get("signal", {})
			if sig is Dictionary:
				signal_received.emit(sig)
		"ping":
			_send_json({"type": "pong"})
		"pong":
			pass
		_:
			if msg_type.is_empty():
				return
			debug_log.emit("WSS message: %s" % msg_type)


func _send_json(payload: Dictionary) -> void:
	if _ws == null or _ws.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return
	_ws.send_text(JSON.stringify(payload))


func _set_open(value: bool) -> void:
	if _open == value:
		return
	_open = value
	open_state_changed.emit(_open)


func _mask_url(url: String) -> String:
	var token_idx := url.find("token=")
	if token_idx < 0:
		return url
	return url.substr(0, token_idx + 6) + "…"
