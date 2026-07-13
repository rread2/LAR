extends HBoxContainer

signal choice_selected(index: int)

const CHOICE_BUTTON := preload("res://lobby_choice_button.gd")
const SELECTED_YELLOW := Color(1.0, 0.9, 0.15, 1.0)

var _suppress_signals: bool = false


func setup_choices(labels: PackedStringArray, border_color: Color = CHOICE_BUTTON.SELECTED_GOLD) -> void:
	for child in get_children():
		child.queue_free()
	for i in labels.size():
		var button: Button = CHOICE_BUTTON.new()
		button.setup(i, labels[i], border_color)
		button.pressed.connect(_on_choice_button_pressed.bind(i))
		add_child(button)


func set_choice_enabled(index: int, enabled: bool) -> void:
	for child in get_children():
		if child is Button and int(child.choice_index) == index:
			child.disabled = not enabled
			child.modulate = Color(1.0, 1.0, 1.0, 1.0) if enabled else Color(0.55, 0.55, 0.55, 0.65)


func set_selected_index(index: int) -> void:
	for child in get_children():
		if child is Button and child.has_method("set_choice_selected"):
			child.set_choice_selected(int(child.choice_index) == index)


func get_selected_index() -> int:
	for child in get_children():
		if child.has_method("set_choice_selected") and child.is_choice_selected:
			return int(child.choice_index)
	return 0


func set_suppress_signals(suppress: bool) -> void:
	_suppress_signals = suppress


func _on_choice_button_pressed(index: int) -> void:
	if _suppress_signals:
		return
	for child in get_children():
		if child is Button and int(child.choice_index) == index and child.disabled:
			return
	set_selected_index(index)
	choice_selected.emit(index)
