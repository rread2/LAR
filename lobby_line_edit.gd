extends LineEdit

## Tap/click focuses the field so the OS or web overlay can open a keyboard.

signal web_overlay_opening

@export var force_uppercase: bool = false

var _web_overlay_open: bool = false


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	keep_editing_on_text_submit = true
	text_changed.connect(_on_force_uppercase_text_changed)
	if _get_web_text_input() != null and _web_text_input_available():
		virtual_keyboard_enabled = false
	else:
		virtual_keyboard_enabled = true


func _gui_input(event: InputEvent) -> void:
	if not editable:
		return
	if _web_text_input_available():
		if _is_web_activation_event(event):
			accept_event()
			_try_open_web_overlay()
		return
	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.pressed and mouse_button.button_index == MOUSE_BUTTON_LEFT:
			grab_focus()
			accept_event()
	elif event is InputEventScreenTouch:
		var screen_touch := event as InputEventScreenTouch
		if screen_touch.pressed:
			grab_focus()
			accept_event()


func _try_open_web_overlay() -> void:
	if _web_overlay_open:
		return
	var web_input := _get_web_text_input()
	if web_input == null or web_input.is_busy():
		return
	_run_web_text_overlay(web_input)


func _run_web_text_overlay(web_input: Node) -> void:
	_web_overlay_open = true
	web_overlay_opening.emit()
	await web_input.open_for(self)
	_web_overlay_open = false


func _on_force_uppercase_text_changed(new_text: String) -> void:
	if not force_uppercase:
		return
	var upper := new_text.to_upper()
	if upper == new_text:
		return
	# Reassigning `text` resets the caret to column 0, which makes further typing insert at the
	# front (text appears reversed). Restore the caret so uppercasing is transparent.
	var caret := caret_column
	text = upper
	caret_column = mini(caret, text.length())


func _web_text_input_available() -> bool:
	var web_input := _get_web_text_input()
	return web_input != null and web_input.is_available()


func _is_web_activation_event(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		return (event as InputEventScreenTouch).pressed
	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		return mouse_button.pressed and mouse_button.button_index == MOUSE_BUTTON_LEFT
	return false


func _get_web_text_input() -> Node:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("WebTextInput")
