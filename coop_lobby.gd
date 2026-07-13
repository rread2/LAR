extends Control

const SPEND_COST_LABEL := "(%d)" % Lobby.COOP_ARTIFACT_SPEND_COST
const ACTION_BUTTON_HEIGHT := 72.0
const ACTION_BUTTON_GAP := 8.0
const ACTION_BUTTON_MIN_WIDTH := 68.0
const ACTION_BUTTON_MAX_WIDTH := 132.0
const VICTORY_POINTS_LINE_HEIGHT := 22.0
const VICTORY_POINTS_MAX_PLAYERS := 4

@onready var scroll_container: ScrollContainer = $CenterContainer/ScrollContainer
@onready var title_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/TitleLabel
@onready var level_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/LevelLabel
@onready var victory_points_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/VictoryPointsLabel
@onready var victory_points_spacer: Control = $CenterContainer/ScrollContainer/VBoxContainer/VictoryPointsSpacer
@onready var mission_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionLabel
@onready var artifacts_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/ArtifactsLabel
@onready var quell_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/QuellLabel
@onready var fail_count_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/FailCountLabel
@onready var pending_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/PendingLabel
@onready var spend_hint_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/SpendHintLabel
@onready var spend_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/SpendRow
@onready var bomb_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/SpendRow/BombButton
@onready var extra_hit_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/SpendRow/ExtraHitButton
@onready var quell_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/SpendRow/QuellButton
@onready var start_mission_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/SpendRow/StartMissionButton
@onready var player_order_ring: FullGamePlayerOrderRing = $CenterContainer/ScrollContainer/VBoxContainer/PlayerOrderRing
@onready var status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/StatusLabel


func _ready() -> void:
	LobbyUiStyle.apply_fonts(self)
	MusicManager.stop_ambient()
	bomb_button.pressed.connect(_on_bomb_pressed)
	extra_hit_button.pressed.connect(_on_extra_hit_pressed)
	quell_button.pressed.connect(_on_quell_pressed)
	start_mission_button.pressed.connect(_on_start_mission_pressed)
	Lobby.lobby_players_updated.connect(_on_lobby_players_updated)
	Lobby.mission_selection_updated.connect(_on_mission_selection_updated)
	Lobby.coop_session_updated.connect(_on_coop_session_updated)
	if _has_multiplayer_peer() and not multiplayer.is_server():
		Lobby.request_lobby_snapshot.rpc_id(1)
		Lobby.request_game_mode_snapshot.rpc_id(1)
		Lobby.request_selected_mission_snapshot.rpc_id(1)
		Lobby.request_coop_session_snapshot.rpc_id(1)
	var vp := get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)
	_refresh_ui()
	call_deferred("_apply_compact_button_layout")


func _refresh_ui() -> void:
	var party_host: bool = _is_party_host_coop_lobby_view()
	title_label.text = "Co-op Lobby"
	level_label.text = Lobby.get_coop_level_display_text()
	victory_points_label.text = Lobby.get_coop_victory_points_display_text()
	mission_label.text = "Upcoming mission: %d" % Lobby.selected_mission
	artifacts_label.text = Lobby.get_coop_artifacts_display_text()
	artifacts_label.visible = true
	quell_label.text = Lobby.get_coop_quell_display_text()
	quell_label.visible = true
	fail_count_label.text = Lobby.get_coop_fail_count_display_text()
	pending_label.text = _local_pending_purchases_text()
	pending_label.visible = not party_host and not pending_label.text.is_empty()
	spend_hint_label.text = (
		"Spend banked artifacts before the next mission. "
		+ "Quell reduces the odds of orb activation."
	)
	var can_start: bool = Lobby.is_local_coop_mission_starter()
	bomb_button.visible = not party_host
	extra_hit_button.visible = not party_host
	quell_button.visible = not party_host
	start_mission_button.visible = can_start
	spend_hint_label.visible = not party_host
	spend_row.visible = (
		bomb_button.visible
		or extra_hit_button.visible
		or quell_button.visible
		or start_mission_button.visible
	)
	if player_order_ring != null:
		player_order_ring.visible = false
	_refresh_spend_buttons()
	if can_start:
		status_label.text = "Start the next mission when everyone is ready."
	elif Lobby.party_lobby_mode and Lobby.party_first_client_peer_id != 0:
		var host_name := Lobby.get_lobby_player_display_name(Lobby.PARTY_HOST_PEER_ID)
		var first_name := Lobby.get_lobby_player_display_name(Lobby.party_first_client_peer_id)
		status_label.text = "Waiting for %s or %s to start the mission." % [host_name, first_name]
	else:
		status_label.text = "Waiting for host to start the mission."
	_apply_victory_points_section_layout()
	_apply_compact_button_layout()


func _on_viewport_size_changed() -> void:
	_apply_victory_points_section_layout()
	_apply_compact_button_layout()


func _apply_victory_points_section_layout() -> void:
	if not is_instance_valid(victory_points_label):
		return
	var reserved_lines: int = 1 + VICTORY_POINTS_MAX_PLAYERS
	victory_points_label.custom_minimum_size = Vector2(0.0, VICTORY_POINTS_LINE_HEIGHT * reserved_lines)
	if is_instance_valid(victory_points_spacer):
		victory_points_spacer.custom_minimum_size = Vector2(0.0, VICTORY_POINTS_LINE_HEIGHT * 0.5)


func _apply_compact_button_layout() -> void:
	if not is_inside_tree() or not is_instance_valid(spend_row):
		return
	var visible_buttons: Array[Button] = []
	for btn in [bomb_button, extra_hit_button, quell_button, start_mission_button]:
		if is_instance_valid(btn) and btn.visible:
			visible_buttons.append(btn)
	if visible_buttons.is_empty():
		spend_row.custom_minimum_size = Vector2.ZERO
		return
	var usable_w := maxf(180.0, get_viewport_rect().size.x - 32.0)
	var count := visible_buttons.size()
	var total_gap := ACTION_BUTTON_GAP * float(count - 1)
	var btn_w := (usable_w - total_gap) / float(count)
	btn_w = clampf(btn_w, ACTION_BUTTON_MIN_WIDTH, ACTION_BUTTON_MAX_WIDTH)
	spend_row.add_theme_constant_override("separation", int(ACTION_BUTTON_GAP))
	spend_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	spend_row.custom_minimum_size = Vector2(btn_w * float(count) + total_gap, ACTION_BUTTON_HEIGHT)
	for btn in visible_buttons:
		btn.set_meta(LobbyUiStyle.META_JOIN_MENU_VIEWPORT_SIZED, true)
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		btn.size_flags_stretch_ratio = 1.0
		btn.custom_minimum_size = Vector2(btn_w, ACTION_BUTTON_HEIGHT)
	if scroll_container != null:
		scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED


func _local_pending_purchases_text() -> String:
	var local_id: int = _local_peer_id()
	if local_id == 0:
		return ""
	var bombs: int = Lobby.get_coop_pending_bombs_for_peer(local_id)
	var hits: int = Lobby.get_coop_pending_extra_hits_for_peer(local_id)
	if bombs <= 0 and hits <= 0:
		return ""
	return "Your next mission: %d bomb(s), %d extra hit(s)" % [bombs, hits]


func _refresh_spend_buttons() -> void:
	var local_id: int = _local_peer_id()
	var can_spend: bool = local_id != 0 and Lobby.is_session_participant(local_id)
	var artifacts: int = Lobby.get_coop_artifact_count_for_peer(local_id) if can_spend else 0
	var afford: bool = can_spend and artifacts >= Lobby.COOP_ARTIFACT_SPEND_COST
	bomb_button.text = "Bomb %s" % SPEND_COST_LABEL
	extra_hit_button.text = "Hit %s" % SPEND_COST_LABEL
	var quell_charges: int = Lobby.coop_session_quell_charges
	var quell_max: int = Lobby.get_coop_quell_max_charges()
	var quell_maxed: bool = quell_charges >= quell_max
	quell_button.text = "Quell %s" % SPEND_COST_LABEL if not quell_maxed else "Quell %d/%d" % [
		quell_charges, quell_max
	]
	start_mission_button.text = "Start"
	bomb_button.disabled = not afford
	extra_hit_button.disabled = not afford
	quell_button.disabled = not afford or quell_maxed


func _local_peer_id() -> int:
	if not _has_multiplayer_peer():
		return 0
	return multiplayer.get_unique_id()


func _request_coop_purchase(method_name: String) -> void:
	if not _has_multiplayer_peer():
		return
	if multiplayer.is_server():
		match method_name:
			"bomb":
				Lobby.try_coop_purchase_bomb_for_peer(_local_peer_id())
			"extra_hit":
				Lobby.try_coop_purchase_extra_hit_for_peer(_local_peer_id())
			"quell":
				Lobby.try_coop_purchase_quell_for_peer(_local_peer_id())
	else:
		match method_name:
			"bomb":
				Lobby.request_coop_purchase_bomb.rpc_id(1)
			"extra_hit":
				Lobby.request_coop_purchase_extra_hit.rpc_id(1)
			"quell":
				Lobby.request_coop_purchase_quell.rpc_id(1)
	_refresh_ui()


func _on_bomb_pressed() -> void:
	_request_coop_purchase("bomb")


func _on_extra_hit_pressed() -> void:
	_request_coop_purchase("extra_hit")


func _on_quell_pressed() -> void:
	_request_coop_purchase("quell")


func _on_start_mission_pressed() -> void:
	if not _has_multiplayer_peer() or not Lobby.is_local_coop_mission_starter():
		return
	if multiplayer.is_server():
		Lobby.start_coop_mission_from_lobby()
	else:
		Lobby.request_coop_start_mission.rpc_id(1)


func _on_lobby_players_updated() -> void:
	_refresh_ui()


func _on_mission_selection_updated(_mission_id: int) -> void:
	_refresh_ui()


func _on_coop_session_updated() -> void:
	_refresh_ui()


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


func _is_party_coop_lobby() -> bool:
	return Lobby.party_lobby_mode and Lobby.is_coop_mode()


func _is_party_host_coop_lobby_view() -> bool:
	return _is_party_coop_lobby() and Lobby.should_show_party_host_ring()
