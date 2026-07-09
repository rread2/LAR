extends Node

## Bridges LineEdit focus on web to a real HTML input overlay (mobile-friendly keyboard).

var _active_line_edit: LineEdit = null
var _session_id: int = 0


func is_available() -> bool:
	return OS.has_feature("web") and Engine.has_singleton("JavaScriptBridge")


func is_busy() -> bool:
	return _active_line_edit != null


func open_for(line_edit: LineEdit) -> void:
	if not is_available() or line_edit == null or not is_instance_valid(line_edit):
		return
	if _active_line_edit != null:
		return
	_active_line_edit = line_edit
	_session_id += 1
	var session := _session_id
	if is_instance_valid(line_edit):
		line_edit.release_focus()
	await get_tree().process_frame
	_show_overlay(line_edit)
	while session == _session_id:
		await get_tree().process_frame
		var result := _poll_js()
		if result.get("done", false):
			_finish(line_edit, result)
			break
		_apply_live_text(line_edit, str(result.get("text", "")))


func commit_open() -> void:
	if not is_busy():
		return
	_js_eval("window.GodotWebTextInput && window.GodotWebTextInput.commit()")
	while _active_line_edit != null:
		await get_tree().process_frame


func cancel() -> void:
	if not is_available():
		return
	_js_eval("window.GodotWebTextInput && window.GodotWebTextInput.cancel()")
	_active_line_edit = null
	_session_id += 1


func _show_overlay(line_edit: LineEdit) -> void:
	var vp_size := line_edit.get_viewport().get_visible_rect().size
	var rect := line_edit.get_global_rect()
	var force_uppercase := bool(line_edit.get("force_uppercase"))
	var payload := {
		"rect": {
			"x": rect.position.x / vp_size.x,
			"y": rect.position.y / vp_size.y,
			"w": rect.size.x / vp_size.x,
			"h": rect.size.y / vp_size.y,
		},
		"value": _normalize_web_text(line_edit, line_edit.text),
		"placeholder": line_edit.placeholder_text,
		"maxLength": line_edit.max_length,
		"inputMode": "text",
		"forceUppercase": force_uppercase,
	}
	var json := JSON.stringify(payload)
	_js_eval("window.GodotWebTextInput.open(" + json + ")")


func _poll_js() -> Dictionary:
	var raw = _js_eval(
		"(function(){var p=window.GodotWebTextInput&&window.GodotWebTextInput.poll();"
		+ "return p?JSON.stringify(p):'{\"done\":false}';})()"
	)
	if raw == null:
		return {"done": false}
	var parsed = JSON.parse_string(str(raw))
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"done": false}
	return parsed


func _apply_live_text(line_edit: LineEdit, text: String) -> void:
	if not is_instance_valid(line_edit):
		return
	var normalized := _normalize_web_text(line_edit, text)
	if line_edit.text == normalized:
		return
	line_edit.text = normalized


func _normalize_web_text(line_edit: LineEdit, text: String) -> String:
	if bool(line_edit.get("force_uppercase")):
		return text.to_upper()
	return text


func _finish(line_edit: LineEdit, result: Dictionary) -> void:
	_active_line_edit = null
	if not is_instance_valid(line_edit):
		return
	_apply_live_text(line_edit, str(result.get("text", "")))
	line_edit.text_submitted.emit(line_edit.text)
	line_edit.release_focus()


func _js_eval(code: String):
	if not Engine.has_singleton("JavaScriptBridge"):
		return null
	var bridge: Object = Engine.get_singleton("JavaScriptBridge")
	if bridge == null:
		return null
	return bridge.eval(code)
