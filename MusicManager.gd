extends Node

## Autoload: plays ambient music when the game loads, chase when any player presses F, ambient again when the game ends.
## On web with the mobile control scheme, audio must be unlocked via unlock_from_user_gesture() during a tap/click.

const AMBIENT_PATH := "res://Assets/ambient-sneaking.mp3"
const CHASE_PATH := "res://Assets/chase.mp3"

var _ambient_player: AudioStreamPlayer
var _chase_player: AudioStreamPlayer
var _audio_unlocked: bool = false
var _pending_ambient: bool = false
var _pending_chase: bool = false
var _ambient_playback_requested: bool = false
var _unlock_layer: CanvasLayer = null


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS

	_ambient_player = AudioStreamPlayer.new()
	_chase_player = AudioStreamPlayer.new()
	_ambient_player.bus = &"Master"
	_chase_player.bus = &"Master"

	var ambient_stream: AudioStream = load(AMBIENT_PATH) as AudioStream
	var chase_stream: AudioStream = load(CHASE_PATH) as AudioStream
	if ambient_stream:
		if ambient_stream is AudioStreamMP3:
			(ambient_stream as AudioStreamMP3).loop = true
		_ambient_player.stream = ambient_stream
	if chase_stream:
		if chase_stream is AudioStreamMP3:
			(chase_stream as AudioStreamMP3).loop = true
		_chase_player.stream = chase_stream

	add_child(_ambient_player)
	add_child(_chase_player)
	call_deferred("_finish_startup_audio_setup")


func _finish_startup_audio_setup() -> void:
	if OS.has_feature("web") and _gesture_unlock_required():
		AudioServer.set("driver/output_latency", 50)
	on_local_control_scheme_changed()
	if not _gesture_unlock_required():
		_audio_unlocked = true
	sync_unlock_prompt()


func _gesture_unlock_required() -> bool:
	return OS.has_feature("web") and Lobby.get_local_control_scheme() == Lobby.CONTROL_SCHEME_MOBILE


func on_local_control_scheme_changed() -> void:
	_apply_playback_for_current_scheme()
	if not _gesture_unlock_required() and not _audio_unlocked:
		_audio_unlocked = true
	sync_unlock_prompt()


func _apply_playback_for_current_scheme() -> void:
	if not OS.has_feature("web"):
		return
	var playback_type: int = AudioServer.PLAYBACK_TYPE_SAMPLE
	if Lobby.get_local_control_scheme() == Lobby.CONTROL_SCHEME_MOBILE:
		playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	for player in [_ambient_player, _chase_player]:
		if player != null:
			player.playback_type = playback_type


func is_audio_unlocked() -> bool:
	return _audio_unlocked


## In party mode only the host machine plays background/chase music; clients use SFX only.
func local_should_play_music() -> bool:
	if not Lobby.party_lobby_mode:
		return true
	if multiplayer.multiplayer_peer == null:
		return false
	return multiplayer.is_server()


func sync_unlock_prompt() -> void:
	if not _gesture_unlock_required() or _audio_unlocked:
		_remove_unlock_prompt()
		return
	if _unlock_layer != null and is_instance_valid(_unlock_layer):
		return
	var tree := get_tree()
	if tree == null or tree.root == null:
		return
	_unlock_layer = CanvasLayer.new()
	_unlock_layer.layer = 200
	_unlock_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	var backdrop := ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	backdrop.color = Color(0.0, 0.0, 0.0, 0.35)
	backdrop.gui_input.connect(_on_unlock_prompt_gui_input)
	var button := Button.new()
	button.set_anchors_preset(Control.PRESET_CENTER)
	button.position = Vector2(-160.0, -28.0)
	button.size = Vector2(320.0, 56.0)
	button.text = "Tap to enable sound"
	button.pressed.connect(_on_unlock_prompt_pressed)
	_unlock_layer.add_child(backdrop)
	_unlock_layer.add_child(button)
	tree.root.add_child(_unlock_layer)


func _on_unlock_prompt_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if (event as InputEventScreenTouch).pressed:
			unlock_from_user_gesture()
	elif event is InputEventMouseButton:
		var e := event as InputEventMouseButton
		if e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			unlock_from_user_gesture()


func _on_unlock_prompt_pressed() -> void:
	unlock_from_user_gesture()


func _remove_unlock_prompt() -> void:
	if _unlock_layer != null and is_instance_valid(_unlock_layer):
		_unlock_layer.queue_free()
	_unlock_layer = null


func try_unlock_from_mobile_input(event: InputEvent) -> void:
	if not _gesture_unlock_required() or _audio_unlocked:
		return
	if event is InputEventScreenTouch:
		if (event as InputEventScreenTouch).pressed:
			unlock_from_user_gesture()
	elif event is InputEventMouseButton:
		var e := event as InputEventMouseButton
		if e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			unlock_from_user_gesture()


func _resume_web_audio() -> void:
	if not OS.has_feature("web") or not Engine.has_singleton("JavaScriptBridge"):
		return
	JavaScriptBridge.eval(
		"""
		(function () {
			function resumeCtx(ctx) {
				if (ctx && ctx.state === 'suspended' && ctx.resume) {
					ctx.resume();
				}
			}
			try {
				if (typeof GodotAudio !== 'undefined') {
					resumeCtx(GodotAudio.audioCtx);
					if (GodotAudio.ctx) resumeCtx(GodotAudio.ctx);
				}
			} catch (e) {}
			try {
				if (typeof window._godot_audio_ctx !== 'undefined') {
					resumeCtx(window._godot_audio_ctx);
				}
			} catch (e) {}
		})();
		""",
		true
	)


func unlock_from_user_gesture() -> void:
	if _audio_unlocked:
		return
	_apply_playback_for_current_scheme()
	_resume_web_audio()
	var master_idx := AudioServer.get_bus_index(&"Master")
	if master_idx >= 0:
		AudioServer.set_bus_mute(master_idx, false)
	_audio_unlocked = true
	_remove_unlock_prompt()
	if not local_should_play_music():
		_pending_ambient = false
		_pending_chase = false
		return
	if _pending_chase:
		play_chase()
	else:
		play_ambient()


func _ensure_playback_allowed() -> bool:
	if not _gesture_unlock_required():
		if not _audio_unlocked:
			_audio_unlocked = true
		return true
	if not _audio_unlocked:
		return false
	_apply_playback_for_current_scheme()
	return true


func play_ambient() -> void:
	if not local_should_play_music():
		_ambient_playback_requested = false
		_pending_ambient = false
		return
	_ambient_playback_requested = true
	if not _ensure_playback_allowed():
		_pending_ambient = true
		_pending_chase = false
		sync_unlock_prompt()
		return
	_pending_ambient = false
	_pending_chase = false
	_chase_player.stop()
	if _ambient_player.stream:
		_ambient_player.play()


func play_chase() -> void:
	if not local_should_play_music():
		_pending_chase = false
		return
	if not _ensure_playback_allowed():
		_pending_chase = true
		_pending_ambient = false
		sync_unlock_prompt()
		return
	_pending_chase = false
	_pending_ambient = false
	_ambient_player.stop()
	if _chase_player.stream:
		_chase_player.play()


func stop_ambient() -> void:
	_ambient_playback_requested = false
	_pending_ambient = false
	_ambient_player.stop()


func stop_all() -> void:
	_ambient_playback_requested = false
	_pending_ambient = false
	_pending_chase = false
	_ambient_player.stop()
	_chase_player.stop()
