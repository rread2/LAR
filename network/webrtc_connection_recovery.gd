class_name WebRtcConnectionRecovery
extends RefCounted

const RECOVERY_GRACE_SEC := WebRtcConfig.RECOVERY_GRACE_MS / 1000.0

var role_is_offerer: bool = false
var on_ice_restart: Callable = Callable()
var on_tier2_rebuild: Callable = Callable()
var on_terminal_disconnect: Callable = Callable()
var on_recovered: Callable = Callable()
var get_connection_state: Callable = Callable()
var is_active: Callable = Callable()

var _recovery_deadline_ms: int = 0
var _ice_restarts: int = 0
var _renegotiated: bool = false
var _terminal_fired: bool = false
var _was_healthy: bool = false


func reset() -> void:
	_recovery_deadline_ms = 0
	_ice_restarts = 0
	_renegotiated = false
	_terminal_fired = false
	_was_healthy = false


func poll() -> void:
	if _terminal_fired or not is_active.is_valid() or not is_active.call():
		return
	if not get_connection_state.is_valid():
		return
	var conn: int = int(get_connection_state.call())
	var healthy := conn == WebRTCPeerConnection.STATE_CONNECTED
	if healthy:
		if _was_healthy == false and _ice_restarts > 0 and on_recovered.is_valid():
			on_recovered.call()
		_was_healthy = true
		_recovery_deadline_ms = 0
		_ice_restarts = 0
		_renegotiated = false
		return
	_was_healthy = false
	if conn == WebRTCPeerConnection.STATE_CLOSED:
		_fire_terminal("closed")
		return
	if conn == WebRTCPeerConnection.STATE_FAILED or conn == WebRTCPeerConnection.STATE_DISCONNECTED:
		_start_recovery("connectionState=%d" % conn)
	if _recovery_deadline_ms > 0 and Time.get_ticks_msec() >= _recovery_deadline_ms:
		_on_grace_elapsed()


func _start_recovery(reason: String) -> void:
	if _terminal_fired:
		return
	if _recovery_deadline_ms == 0:
		_recovery_deadline_ms = Time.get_ticks_msec() + WebRtcConfig.RECOVERY_GRACE_MS
		if role_is_offerer and _ice_restarts < WebRtcConfig.MAX_ICE_RESTARTS and on_ice_restart.is_valid():
			_ice_restarts += 1
			on_ice_restart.call()
	if WebRtcConfig.is_net_debug():
		print("[WebRTC recovery] started (%s)" % reason)


func _on_grace_elapsed() -> void:
	_recovery_deadline_ms = 0
	if _terminal_fired or not is_active.is_valid() or not is_active.call():
		return
	if not get_connection_state.is_valid():
		return
	var conn: int = int(get_connection_state.call())
	if conn == WebRTCPeerConnection.STATE_CONNECTED:
		return
	if role_is_offerer and not _renegotiated and on_tier2_rebuild.is_valid():
		_renegotiated = true
		on_tier2_rebuild.call()
		return
	_fire_terminal("recovery_timeout")


func _fire_terminal(reason: String) -> void:
	if _terminal_fired:
		return
	_terminal_fired = true
	if on_terminal_disconnect.is_valid():
		on_terminal_disconnect.call(reason)
