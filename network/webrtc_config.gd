class_name WebRtcConfig
extends RefCounted

const API_KEY := "mpk_live_1b9g7PU7TNPJC5LI5-QUdGYzDRA3pVVZ"
const BASE_URL := "https://www.sterlinglong.me"
const GAME_ID := "lar"

const SIGNAL_POLL_SEC := 0.5
const ROSTER_POLL_SEC := 0.5
const CLIENT_CONNECT_TIMEOUT_SEC := 120.0
const MAX_SIGNAL_BATCH := 50
const MAX_PEERS := 8
const JOIN_CODE_LENGTH := 4
const LEGACY_JOIN_CODE_LENGTH := 6

const BACKOFF_START_SEC := 3.0
const BACKOFF_MAX_SEC := 12.0


static func is_api_key_configured() -> bool:
	return not API_KEY.is_empty() and API_KEY != "YOUR_API_KEY"


static func is_webrtc_available() -> bool:
	return ClassDB.class_exists("WebRTCPeerConnection")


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
	# API still issues 6-character codes; accept legacy length until backend honors code_length.
	return "Enter the join code shown by the host."


static func _turn_url_unsupported_on_libjuice(url: String) -> bool:
	var lower := url.to_lower()
	if lower.begins_with("turns:"):
		return true
	return "transport=tcp" in lower or "transport=tls" in lower


static func _filter_ice_urls_for_platform(urls: Array) -> Array:
	if OS.has_feature("web"):
		return urls
	var filtered: Array = []
	for url in urls:
		var url_str := str(url)
		if url_str.is_empty() or _turn_url_unsupported_on_libjuice(url_str):
			continue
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
	return {"iceServers": ice_servers}


static func describe_ice_server_lines(api_servers: Array) -> PackedStringArray:
	var lines := PackedStringArray()
	if OS.has_feature("web"):
		lines.append("ICE servers (web — all transports):")
	else:
		lines.append("ICE servers (native — TCP/TLS TURN stripped):")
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
