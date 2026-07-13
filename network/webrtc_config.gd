class_name WebRtcConfig
extends RefCounted

const API_KEY := "mpk_live_1b9g7PU7TNPJC5LI5-QUdGYzDRA3pVVZ"
const BASE_URL := "https://www.sterlinglong.me"
const GAME_ID := "lar"

## Baseline signal poll interval (§3.2).
const SIGNAL_POLL_SEC := 1.5
## Relaxed poll while WSS push gateway is open (§5).
const SIGNAL_POLL_WS_SEC := 5.0
const ROSTER_POLL_SEC := 1.5
## Faster host roster/signal polling while clients are still connecting.
const ROSTER_POLL_FAST_SEC := 0.35
## Per-connection attempt budget (§4.3).
const CLIENT_CONNECT_TIMEOUT_SEC := 15.0
const CONNECT_TIMEOUT_MS := 15000
const RECOVERY_GRACE_MS := 10000
const MAX_ICE_RESTARTS := 2
const BUFFERED_AMOUNT_MAX := 524288
const MAX_SIGNAL_BATCH := 50
const MAX_PEERS := 8
const JOIN_CODE_LENGTH := 4
const LEGACY_JOIN_CODE_LENGTH := 6

const BACKOFF_START_SEC := 3.0
const BACKOFF_MAX_SEC := 12.0

static var _test_flags_parsed: bool = false
static var _relay_only: bool = false
static var _turn_proto: String = ""
static var _net_debug: bool = false


static func is_api_key_configured() -> bool:
	return not API_KEY.is_empty() and API_KEY != "YOUR_API_KEY"


static func is_webrtc_available() -> bool:
	return ClassDB.class_exists("WebRTCPeerConnection")


static func is_net_debug() -> bool:
	_ensure_test_flags()
	return _net_debug


static func is_relay_only() -> bool:
	_ensure_test_flags()
	return _relay_only


static func get_turn_proto_filter() -> String:
	_ensure_test_flags()
	return _turn_proto


static func ua_hint() -> String:
	if OS.has_feature("web"):
		return "godot-web"
	if OS.get_name() == "Windows":
		return "godot-windows"
	if OS.get_name() == "macOS":
		return "godot-macos"
	if OS.get_name() == "Linux":
		return "godot-linux"
	return "godot-%s" % OS.get_name().to_lower()


static func _ensure_test_flags() -> void:
	if _test_flags_parsed:
		return
	_test_flags_parsed = true
	if OS.has_feature("web") and Engine.has_singleton("JavaScriptBridge"):
		var bridge: Object = Engine.get_singleton("JavaScriptBridge")
		var search: String = str(bridge.eval("window.location.search || ''", true))
		_apply_query_string(search)
	for arg in OS.get_cmdline_user_args():
		var a := str(arg)
		if a.begins_with("?"):
			_apply_query_string(a)
		elif a == "relay=1" or a == "--relay=1":
			_relay_only = true
		elif a.begins_with("turnproto="):
			_turn_proto = a.substr("turnproto=".length())
		elif a == "net=debug" or a == "--net=debug":
			_net_debug = true


static func _apply_query_string(search: String) -> void:
	if search.is_empty():
		return
	var q := search
	if q.begins_with("?"):
		q = q.substr(1)
	for part in q.split("&"):
		if part == "relay=1":
			_relay_only = true
		elif part.begins_with("turnproto="):
			_turn_proto = part.substr("turnproto=".length())
		elif part == "net=debug":
			_net_debug = true


static func normalize_join_code(raw: String) -> String:
	return raw.strip_edges().to_upper().replace(" ", "")


static func _is_letters_only(code: String) -> bool:
	for i in code.length():
		var ch: String = code[i]
		if ch < "A" or ch > "Z":
			return false
	return true


static func _is_alphanumeric_code(code: String) -> bool:
	for i in code.length():
		var ch: String = code[i]
		var is_letter := ch >= "A" and ch <= "Z"
		var is_digit := ch >= "0" and ch <= "9"
		if not is_letter and not is_digit:
			return false
	return true


static func is_join_code_valid(code: String) -> bool:
	if code.is_empty():
		return false
	if code.length() == JOIN_CODE_LENGTH:
		return _is_letters_only(code)
	if code.length() == LEGACY_JOIN_CODE_LENGTH:
		return _is_alphanumeric_code(code)
	return false


static func join_code_prompt() -> String:
	return "Enter the join code shown by the host."


static func is_screen_peer_kind(kind: String) -> bool:
	return kind == "screen" or kind == "client"


static func _turn_url_unsupported_on_libjuice(url: String) -> bool:
	var lower := url.to_lower()
	if lower.begins_with("turns:"):
		return true
	return "transport=tcp" in lower or "transport=tls" in lower


static func _filter_turn_proto(url: String, proto: String) -> bool:
	if proto.is_empty():
		return true
	var lower := url.to_lower()
	match proto:
		"tcp":
			return lower.begins_with("turn:") and "transport=tcp" in lower
		"tls":
			return lower.begins_with("turns:")
		_:
			return true


static func _filter_ice_urls_for_platform(urls: Array) -> Array:
	var turn_proto := get_turn_proto_filter()
	var filtered: Array = []
	for url in urls:
		var url_str := str(url)
		if url_str.is_empty():
			continue
		if not turn_proto.is_empty() and not _filter_turn_proto(url_str, turn_proto):
			continue
		if OS.has_feature("web"):
			filtered.append(url_str)
		elif not _turn_url_unsupported_on_libjuice(url_str):
			filtered.append(url_str)
	return filtered


static func normalize_ice_servers(api_servers: Array) -> Dictionary:
	var ice_servers: Array = []
	for entry in api_servers:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var urls_val: Variant = entry.get("urls", "")
		var urls: Array = []
		if urls_val is Array:
			urls = urls_val.duplicate()
		elif urls_val is String and not str(urls_val).is_empty():
			urls = [str(urls_val)]
		else:
			continue
		urls = _filter_ice_urls_for_platform(urls)
		if urls.is_empty():
			continue
		var server: Dictionary = {"urls": urls}
		if entry.has("username"):
			server["username"] = str(entry.get("username", ""))
		if entry.has("credential"):
			server["credential"] = str(entry.get("credential", ""))
		ice_servers.append(server)
	var config: Dictionary = {"iceServers": ice_servers}
	if is_relay_only():
		config["iceTransportPolicy"] = "relay"
	return config


static func build_signal_gateway_url(signal_gw: String, room_id: String, room_token: String) -> String:
	var base := signal_gw.strip_edges().trim_suffix("/")
	if base.is_empty():
		return ""
	if not base.begins_with("wss://") and not base.begins_with("ws://"):
		base = "wss://%s" % base
	return "%s/rooms/%s?token=%s" % [base, room_id, room_token.uri_encode()]


static func describe_ice_server_lines(api_servers: Array) -> PackedStringArray:
	var lines := PackedStringArray()
	if OS.has_feature("web"):
		lines.append("ICE servers (web — all transports):")
	else:
		lines.append("ICE servers (native — TCP/TLS TURN stripped):")
	if is_relay_only():
		lines.append("  iceTransportPolicy: relay (test flag)")
	var turn_proto := get_turn_proto_filter()
	if not turn_proto.is_empty():
		lines.append("  turnproto filter: %s" % turn_proto)
	var normalized: Dictionary = normalize_ice_servers(api_servers)
	var ice_list: Array = normalized.get("iceServers", [])
	if ice_list.is_empty():
		lines.append("  (none after normalization)")
		return lines
	for i in ice_list.size():
		var entry: Dictionary = ice_list[i]
		var urls: Variant = entry.get("urls", [])
		var url_parts: PackedStringArray = PackedStringArray()
		if urls is Array:
			for u in urls:
				url_parts.append(str(u))
		elif urls is String:
			url_parts.append(str(urls))
		var cred := ""
		if entry.has("username"):
			cred = " [auth]"
		lines.append("  [%d] %s%s" % [i, ", ".join(url_parts), cred])
	return lines
