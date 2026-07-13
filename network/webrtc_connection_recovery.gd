class_name WebRtcConnectionRecovery
extends RefCounted

var role_is_offerer: bool = false
var on_ice_restart: Callable = Callable()
var on_tier2_rebuild: Callable = Callable()
var on_terminal_disconnect: Callable = Callable()
var on_recovered: Callable = Callable()
var get_connection_state: Callable = Callable()
var get_ice_connection_state: Callable = Callable()
var is_active: Callable = Callable()

var _recovery_deadline_ms: int = 0
var _tier2_wait_deadline_ms: int = 0
var _ice_restarts: int = 0
var _renegotiated: bool = false
var _terminal_fired: bool = false
var _session_ever_healthy: bool = false
var _was_healthy_before_outage: bool = false


func reset() -> void:
	_recovery_deadline_ms = 0
	_tier2_wait_deadline_ms = 0
	_ice_restarts = 0
	_renegotiated = false
	_terminal_fired = false
	_session_ever_healthy = false
	_was_healthy_before_outage = false


func mark_session_healthy() -> void:
	_session_ever_healthy = true
	_was_healthy_before_outage = true
	_recovery_deadline_ms = 0
	_tier2_wait_deadline_ms = 0
	_ice_restarts = 0
	_renegotiated = false


func was_session_ever_healthy() -> bool:
	return _session_ever_healthy


func poll() -> void:
	if _terminal_fired or not is_active.is_valid() or not is_active.call():
		return
	if not get_connection_state.is_valid():
		return
	var conn: int = int(get_connection_state.call())
	var ice_conn: int = conn
	if get_ice_connection_state.is_valid():
		ice_conn = int(get_ice_connection_state.call())
	var healthy := _is_healthy(conn, ice_conn)
	if healthy:
		if _session_ever_healthy and _ice_restarts > 0 and on_recovered.is_valid():
			on_recovered.call()
		_was_healthy_before_outage = true
		_recovery_deadline_ms = 0
		_tier2_wait_deadline_ms = 0
		_ice_restarts = 0
		_renegotiated = false
		return
	if conn == WebRTCPeerConnection.STATE_CLOSED:
		if _session_ever_healthy:
			_fire_terminal("closed")
		return
	if not _session_ever_healthy:
		return
	if _is_recoverable_outage(conn, ice_conn):
		_start_recovery("connectionState=%d iceState=%d" % [conn, ice_conn])
	var now := Time.get_ticks_msec()
	if _tier2_wait_deadline_ms > 0 and now >= _tier2_wait_deadline_ms:
		_tier2_wait_deadline_ms = 0
		if not _is_healthy(conn, ice_conn):
			_fire_terminal("tier2_timeout")
		return
	if _recovery_deadline_ms > 0 and now >= _recovery_deadline_ms:
		_on_grace_elapsed()


func _is_healthy(conn: int, ice_conn: int) -> bool:
	if conn == WebRTCPeerConnection.STATE_CONNECTED:
		return true
	if get_ice_connection_state.is_valid():
		return ice_conn == WebRTCPeerConnection.STATE_CONNECTED
	return false


func _is_recoverable_outage(conn: int, ice_conn: int) -> bool:
	if conn == WebRTCPeerConnection.STATE_FAILED or conn == WebRTCPeerConnection.STATE_DISCONNECTED:
		return true
	return (
		ice_conn == WebRTCPeerConnection.STATE_FAILED
		or ice_conn == WebRTCPeerConnection.STATE_DISCONNECTED
	)


func _start_recovery(reason: String) -> void:
	if _terminal_fired:
		return
	_was_healthy_before_outage = false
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
	var ice_conn: int = conn
	if get_ice_connection_state.is_valid():
		ice_conn = int(get_ice_connection_state.call())
	if _is_healthy(conn, ice_conn):
		return
	if role_is_offerer and not _renegotiated and on_tier2_rebuild.is_valid():
		_renegotiated = true
		on_tier2_rebuild.call()
		_arm_tier2_wait()
		return
	if not _renegotiated:
		_renegotiated = true
		_arm_tier2_wait()
		return
	_fire_terminal("recovery_timeout")


func _arm_tier2_wait() -> void:
	_tier2_wait_deadline_ms = Time.get_ticks_msec() + WebRtcConfig.CONNECT_TIMEOUT_MS


func _fire_terminal(reason: String) -> void:
	if _terminal_fired:
		return
	_terminal_fired = true
	_recovery_deadline_ms = 0
	_tier2_wait_deadline_ms = 0
	if on_terminal_disconnect.is_valid():
		on_terminal_disconnect.call(reason)
