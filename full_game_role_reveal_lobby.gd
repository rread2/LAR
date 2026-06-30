extends Control

const REVEAL_DURATION_SEC := 8.0
const PARTY_HOST_REVEAL_MESSAGE := "Look on your devices for your role. Keep it a secret."

@onready var role_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/RoleLabel
@onready var other_hybrids_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/OtherHybridsSection
@onready var other_hybrids_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/OtherHybridsSection/OtherHybridsBody
@onready var countdown_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/CountdownLabel
@onready var reveal_top_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/RevealTopSpacer
@onready var reveal_bottom_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/RevealBottomSpacer
@onready var lobby_scroll: ScrollContainer = $CenterContainer/ScrollContainer
@onready var lobby_vbox: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer
@onready var center_root: MarginContainer = $CenterContainer


func _ready() -> void:
	LobbyUiStyle.apply_fonts(self)
	MusicManager.stop_ambient()
	Lobby.primary_state_updated.connect(_on_primary_state_updated)
	Lobby.hybrid_team_roster_updated.connect(_on_hybrid_team_roster_updated)
	_request_reveal_data()
	call_deferred("_refresh_ui")
	call_deferred("_sync_reveal_vertical_layout")
	resized.connect(_sync_reveal_vertical_layout)
	_run_countdown_display()
	if multiplayer.is_server() or not _has_multiplayer_peer():
		_schedule_transition()


func _request_reveal_data() -> void:
	if not _has_multiplayer_peer():
		return
	if _is_party_host_reveal_view():
		return
	if multiplayer.is_server():
		Lobby.refresh_local_other_hybrid_roster()
	else:
		Lobby.request_primary_state_snapshot.rpc_id(1)
		Lobby.request_hybrid_team_roster_snapshot.rpc_id(1)


func _exit_tree() -> void:
	if Lobby.primary_state_updated.is_connected(_on_primary_state_updated):
		Lobby.primary_state_updated.disconnect(_on_primary_state_updated)
	if Lobby.hybrid_team_roster_updated.is_connected(_on_hybrid_team_roster_updated):
		Lobby.hybrid_team_roster_updated.disconnect(_on_hybrid_team_roster_updated)


func _run_countdown_display() -> void:
	if _is_party_host_reveal_view():
		return
	var remaining_sec: float = REVEAL_DURATION_SEC
	while remaining_sec > 0.0:
		if not is_inside_tree():
			return
		countdown_label.text = "Round lobby in %d..." % int(ceilf(remaining_sec))
		var step: float = minf(1.0, remaining_sec)
		await get_tree().create_timer(step).timeout
		remaining_sec -= step
	if is_inside_tree():
		countdown_label.text = "Entering round lobby..."


func _schedule_transition() -> void:
	await get_tree().create_timer(REVEAL_DURATION_SEC).timeout
	if not is_inside_tree():
		return
	Lobby.load_game.rpc("res://full_game_lobby.tscn")


func get_lobby_scroll_edge_padding_y() -> float:
	return 0.0


func _refresh_ui() -> void:
	if _is_party_host_reveal_view():
		role_label.text = PARTY_HOST_REVEAL_MESSAGE
		other_hybrids_section.visible = false
		countdown_label.visible = false
		call_deferred("_sync_reveal_vertical_layout")
		return
	countdown_label.visible = true
	role_label.text = _local_role_display_text()
	_refresh_other_hybrids_ui()
	call_deferred("_sync_reveal_vertical_layout")


func _refresh_other_hybrids_ui() -> void:
	var show: bool = Lobby.should_show_other_hybrids_for_local_player()
	other_hybrids_section.visible = show
	if show:
		other_hybrids_body.text = Lobby.get_other_hybrids_display_text()
	call_deferred("_sync_reveal_vertical_layout")


func _local_role_display_text() -> String:
	var state_name: String = Lobby.get_local_primary_state()
	if Lobby.is_hybrid_primary_state(state_name):
		return "You are a Hybrid"
	return "You are a Human"


func _on_primary_state_updated(_state_name: String) -> void:
	call_deferred("_refresh_ui")


func _on_hybrid_team_roster_updated() -> void:
	call_deferred("_refresh_other_hybrids_ui")
	call_deferred("_sync_reveal_vertical_layout")


func _sync_reveal_vertical_layout() -> void:
	if lobby_vbox == null or lobby_scroll == null:
		return
	lobby_scroll.custom_minimum_size = Vector2.ZERO
	lobby_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lobby_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lobby_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lobby_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lobby_scroll.scroll_vertical = 0
	if is_instance_valid(center_root):
		center_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		center_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var viewport_h: float = size.y
	if viewport_h < 1.0:
		return
	lobby_vbox.custom_minimum_size = Vector2(0.0, viewport_h)
	if reveal_top_spacer != null:
		reveal_top_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		reveal_top_spacer.custom_minimum_size = Vector2.ZERO
	if reveal_bottom_spacer != null:
		reveal_bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		reveal_bottom_spacer.custom_minimum_size = Vector2.ZERO
	lobby_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL


func _is_party_host_reveal_view() -> bool:
	return Lobby.should_show_party_host_ring()


func _has_multiplayer_peer() -> bool:
	if not is_inside_tree():
		return false
	var tree := get_tree()
	if tree == null:
		return false
	var mp := tree.get_multiplayer()
	if mp == null:
		return false
	return mp.multiplayer_peer != null
