extends Control

@onready var title_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/TitleLabel
@onready var event_subtitle_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/EventSubtitleLabel
@onready var mission_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionLabel
@onready var mission_record_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionRecordLabel
@onready var captain_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/CaptainLabel
@onready var envelope_mission_title: Label = $CenterContainer/ScrollContainer/VBoxContainer/EnvelopeMissionTitle
@onready var envelope_mission_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/EnvelopeMissionBody
@onready var envelope_winner_line: Label = $CenterContainer/ScrollContainer/VBoxContainer/EnvelopeWinnerLine
@onready var players_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/PlayersLabel
@onready var player_order_ring: FullGamePlayerOrderRing = $CenterContainer/ScrollContainer/VBoxContainer/PlayerOrderRing
@onready var after_mission_items_title: Label = $CenterContainer/ScrollContainer/VBoxContainer/AfterMissionItemsTitle
@onready var after_mission_selected_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/AfterMissionSelectedLabel
@onready var after_mission_instructions_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/AfterMissionInstructionsLabel
@onready var after_mission_pool_title: Label = $CenterContainer/ScrollContainer/VBoxContainer/AfterMissionPoolTitle
@onready var after_mission_items_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/AfterMissionItemsBody
@onready var lab_test_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/LabTestSection
@onready var lab_test_instructions: Label = $CenterContainer/ScrollContainer/VBoxContainer/LabTestSection/LabTestInstructions
@onready var lab_test_pick_row: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/LabTestSection/LabTestPickRow
@onready var lab_test_player_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/LabTestSection/LabTestPickRow/LabTestPlayerPickRow
@onready var lab_test_confirm_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/LabTestSection/LabTestPickRow/LabTestConfirmButton
@onready var lab_test_reveal_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/LabTestSection/LabTestRevealLabel
@onready var interrogation_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/InterrogationSection
@onready var interrogation_instructions: Label = $CenterContainer/ScrollContainer/VBoxContainer/InterrogationSection/InterrogationInstructions
@onready var interrogation_pick_row: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/InterrogationSection/InterrogationPickRow
@onready var interrogation_player_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/InterrogationSection/InterrogationPickRow/InterrogationPlayerPickRow
@onready var interrogation_confirm_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/InterrogationSection/InterrogationPickRow/InterrogationConfirmButton
@onready var interrogation_reveal_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/InterrogationSection/InterrogationRevealLabel
@onready var confide_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/ConfideSection
@onready var confide_instructions: Label = $CenterContainer/ScrollContainer/VBoxContainer/ConfideSection/ConfideInstructions
@onready var confide_pick_row: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/ConfideSection/ConfidePickRow
@onready var confide_player_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/ConfideSection/ConfidePickRow/ConfidePlayerPickRow
@onready var confide_confirm_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/ConfideSection/ConfidePickRow/ConfideConfirmButton
@onready var confide_reveal_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/ConfideSection/ConfideRevealLabel
@onready var suppressor_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/SuppressorSection
@onready var suppressor_instructions: Label = $CenterContainer/ScrollContainer/VBoxContainer/SuppressorSection/SuppressorInstructions
@onready var suppressor_pick_row: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/SuppressorSection/SuppressorPickRow
@onready var suppressor_player_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/SuppressorSection/SuppressorPickRow/SuppressorPlayerPickRow
@onready var suppressor_confirm_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/SuppressorSection/SuppressorPickRow/SuppressorConfirmButton
@onready var no_confidence_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/NoConfidenceSection
@onready var no_confidence_instructions: Label = $CenterContainer/ScrollContainer/VBoxContainer/NoConfidenceSection/NoConfidenceInstructions
@onready var no_confidence_pick_row: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/NoConfidenceSection/NoConfidencePickRow
@onready var no_confidence_player_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/NoConfidenceSection/NoConfidencePickRow/NoConfidencePlayerPickRow
@onready var no_confidence_confirm_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/NoConfidenceSection/NoConfidencePickRow/NoConfidenceConfirmButton
@onready var recount_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/RecountSection
@onready var recount_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/RecountSection/RecountBody
@onready var blackmail_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/BlackmailSection
@onready var blackmail_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/BlackmailSection/BlackmailBody
@onready var mysterious_device_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection
@onready var mysterious_device_instructions: Label = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDeviceInstructions
@onready var mysterious_device_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDeviceBody
@onready var mysterious_device_pick_row: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDevicePickRow
@onready var mysterious_device_player_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDevicePickRow/MysteriousDevicePlayerPickRow
@onready var mysterious_device_confirm_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDevicePickRow/MysteriousDeviceConfirmButton
@onready var mysterious_device_direction_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDeviceDirectionRow
@onready var mysterious_device_increase_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDeviceDirectionRow/MysteriousDeviceIncreaseButton
@onready var mysterious_device_decrease_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDeviceDirectionRow/MysteriousDeviceDecreaseButton
@onready var cloak_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/CloakSection
@onready var cloak_instructions: Label = $CenterContainer/ScrollContainer/VBoxContainer/CloakSection/CloakInstructions
@onready var cloak_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/CloakSection/CloakBody
@onready var cloak_pick_row: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/CloakSection/CloakPickRow
@onready var cloak_player_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/CloakSection/CloakPickRow/CloakPlayerPickRow
@onready var cloak_confirm_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/CloakSection/CloakPickRow/CloakConfirmButton
@onready var acknowledge_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/AcknowledgeButton
@onready var status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/StatusLabel
@onready var lobby_scroll: ScrollContainer = $CenterContainer/ScrollContainer
@onready var lobby_vbox: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer

var _column_layout: FullGameLobbyColumnLayout
var _event_actions_section: VBoxContainer
var _phase_instructions: String = ""
var _status_instructions: String = ""


func _ready() -> void:
	LobbyUiStyle.apply_fonts(self)
	MusicManager.stop_ambient()
	_setup_event_actions_container()
	_configure_after_mission_pick_rows()
	_hide_removed_ui_nodes()
	_column_layout = FullGameLobbyColumnLayout.new()
	_column_layout.setup_after_mission_three_column(self, lobby_scroll, lobby_vbox)
	resized.connect(_sync_column_layout)
	if lobby_scroll != null:
		lobby_scroll.resized.connect(_sync_column_layout)
	acknowledge_button.pressed.connect(_on_acknowledge_pressed)
	lab_test_confirm_button.pressed.connect(_on_lab_test_confirm_pressed)
	lab_test_player_pick_row.player_selected.connect(_on_lab_test_player_pick_row_player_selected)
	interrogation_confirm_button.pressed.connect(_on_interrogation_confirm_pressed)
	interrogation_player_pick_row.player_selected.connect(_on_interrogation_player_pick_row_player_selected)
	confide_confirm_button.pressed.connect(_on_confide_confirm_pressed)
	confide_player_pick_row.player_selected.connect(_on_confide_player_pick_row_player_selected)
	suppressor_confirm_button.pressed.connect(_on_suppressor_confirm_pressed)
	suppressor_player_pick_row.player_selected.connect(_on_suppressor_player_pick_row_player_selected)
	no_confidence_confirm_button.pressed.connect(_on_no_confidence_confirm_pressed)
	no_confidence_player_pick_row.player_selected.connect(_on_no_confidence_player_pick_row_player_selected)
	mysterious_device_confirm_button.pressed.connect(_on_mysterious_device_confirm_pressed)
	mysterious_device_player_pick_row.player_selected.connect(_on_mysterious_device_player_pick_row_player_selected)
	mysterious_device_increase_button.pressed.connect(_on_mysterious_device_increase_pressed)
	mysterious_device_decrease_button.pressed.connect(_on_mysterious_device_decrease_pressed)
	cloak_confirm_button.pressed.connect(_on_cloak_confirm_pressed)
	cloak_player_pick_row.player_selected.connect(_on_cloak_player_pick_row_player_selected)
	Lobby.lobby_players_updated.connect(_on_lobby_players_updated)
	Lobby.mission_selection_updated.connect(_on_mission_selection_updated)
	Lobby.full_game_player_order_updated.connect(_on_full_game_player_order_updated)
	Lobby.captain_assignment_updated.connect(_on_captain_assignment_updated)
	Lobby.full_game_mission_states_updated.connect(_on_full_game_mission_states_updated)
	Lobby.mission_results_updated.connect(_on_mission_results_updated)
	Lobby.after_mission_envelope_lobby_updated.connect(_on_after_mission_envelope_lobby_updated)
	Lobby.after_mission_lab_test_updated.connect(_on_after_mission_lab_test_updated)
	Lobby.after_mission_interrogation_updated.connect(_on_after_mission_interrogation_updated)
	Lobby.after_mission_confide_updated.connect(_on_after_mission_confide_updated)
	Lobby.after_mission_suppressor_updated.connect(_on_after_mission_suppressor_updated)
	Lobby.after_mission_no_confidence_updated.connect(_on_after_mission_no_confidence_updated)
	Lobby.after_mission_recount_updated.connect(_on_after_mission_recount_updated)
	Lobby.after_mission_blackmail_updated.connect(_on_after_mission_blackmail_updated)
	Lobby.after_mission_mysterious_device_updated.connect(_on_after_mission_mysterious_device_updated)
	Lobby.after_mission_cloak_updated.connect(_on_after_mission_cloak_updated)
	if _has_multiplayer_peer() and not multiplayer.is_server():
		Lobby.request_lobby_snapshot.rpc_id(1)
		Lobby.request_selected_mission_snapshot.rpc_id(1)
		Lobby.request_full_game_player_order_snapshot.rpc_id(1)
		Lobby.request_captain_assignment_snapshot.rpc_id(1)
		Lobby.request_full_game_mission_states_snapshot.rpc_id(1)
		Lobby.request_mission_results_snapshot.rpc_id(1)
		Lobby.request_full_game_round_activity_history_snapshot.rpc_id(1)
		call_deferred("_maybe_request_envelope_snapshot_if_missing")
	_refresh_ui()
	call_deferred("_sync_column_layout")


func _sync_column_layout() -> void:
	if _column_layout != null:
		_column_layout.sync_viewport()


func _setup_event_actions_container() -> void:
	_event_actions_section = lobby_vbox.get_node_or_null("AfterMissionEventActions") as VBoxContainer
	if _event_actions_section == null:
		_event_actions_section = VBoxContainer.new()
		_event_actions_section.name = "AfterMissionEventActions"
		lobby_vbox.add_child(_event_actions_section)
	_event_actions_section.add_theme_constant_override("separation", 8)
	var sections: Array[VBoxContainer] = [
		lab_test_section,
		interrogation_section,
		confide_section,
		suppressor_section,
		no_confidence_section,
		recount_section,
		blackmail_section,
		mysterious_device_section,
		cloak_section,
	]
	for section in sections:
		if section.get_parent() != _event_actions_section:
			section.get_parent().remove_child(section)
			_event_actions_section.add_child(section)


func _configure_after_mission_pick_rows() -> void:
	var rows: Array = [
		lab_test_player_pick_row,
		interrogation_player_pick_row,
		confide_player_pick_row,
		suppressor_player_pick_row,
		no_confidence_player_pick_row,
		mysterious_device_player_pick_row,
		cloak_player_pick_row,
	]
	for row in rows:
		row.grid_columns = 2


func _hide_removed_ui_nodes() -> void:
	captain_label.visible = false
	players_label.visible = false
	envelope_mission_title.visible = false
	envelope_mission_body.visible = false
	envelope_winner_line.visible = false
	after_mission_items_title.visible = false
	after_mission_selected_label.visible = false
	after_mission_pool_title.visible = false
	after_mission_items_body.visible = false
	for section in _event_actions_section.get_children() if _event_actions_section != null else []:
		if not (section is VBoxContainer):
			continue
		for child in (section as VBoxContainer).get_children():
			if child is Label and str(child.name).ends_with("Title"):
				child.visible = false


func _set_center_event_overview(text: String) -> void:
	var parts: PackedStringArray = []
	for part in [text, _status_instructions, _phase_instructions]:
		var stripped := str(part).strip_edges()
		if not stripped.is_empty():
			parts.append(stripped)
	var combined := "\n\n".join(parts)
	after_mission_instructions_label.text = combined
	after_mission_instructions_label.visible = not combined.is_empty()


func _set_center_status(label: Label, text: String) -> void:
	label.text = ""
	label.visible = false
	var trimmed := text.strip_edges()
	if not trimmed.is_empty():
		_status_instructions = trimmed


func _set_section_instructions(label: Label, text: String) -> void:
	label.text = ""
	label.visible = false
	var trimmed := text.strip_edges()
	if not trimmed.is_empty():
		_phase_instructions = trimmed


func _on_after_mission_lab_test_updated() -> void:
	_refresh_ui()


func _on_after_mission_interrogation_updated() -> void:
	_refresh_ui()


func _on_after_mission_confide_updated() -> void:
	_refresh_ui()


func _on_after_mission_suppressor_updated() -> void:
	_refresh_ui()


func _on_after_mission_no_confidence_updated() -> void:
	_refresh_ui()


func _on_after_mission_recount_updated() -> void:
	_refresh_ui()


func _lab_test_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "Lab Test" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _peer_ids_excluding(exclude_peer_id: int) -> Array:
	var peer_ids: Array = []
	for peer_id in Lobby.get_full_game_ordered_peer_ids():
		var pid: int = int(peer_id)
		if pid != exclude_peer_id:
			peer_ids.append(pid)
	return peer_ids


func _update_pick_confirm_button(pick_row: Node, confirm_button: Button) -> void:
	confirm_button.disabled = pick_row.get_player_count() == 0 or not pick_row.has_valid_selection()


func _populate_lab_test_player_pick(exclude_peer_id: int) -> void:
	lab_test_player_pick_row.setup_players(_peer_ids_excluding(exclude_peer_id))
	_update_pick_confirm_button(lab_test_player_pick_row, lab_test_confirm_button)


func _refresh_lab_test_section() -> void:
	if not _lab_test_section_should_show():
		lab_test_section.visible = false
		_set_section_instructions(lab_test_instructions, "")
		return
	lab_test_section.visible = true
	var local_id: int = _local_peer_id()
	var phase: int = Lobby.after_mission_lab_test_phase
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	var p1: int = Lobby.after_mission_lab_test_first_peer_id
	var p2: int = Lobby.after_mission_lab_test_second_peer_id
	lab_test_pick_row.visible = false
	lab_test_confirm_button.visible = true
	lab_test_reveal_label.visible = false
	if phase < 3:
		_set_center_status(lab_test_reveal_label, "")
	match phase:
		1:
			if local_id == env_w:
				_set_section_instructions(lab_test_instructions,
					"Choose a player who will reveal their role to someone."
				)
				lab_test_pick_row.visible = true
				_populate_lab_test_player_pick(local_id)
			else:
				var wn: String = Lobby.get_lobby_player_display_name(env_w)
				_set_section_instructions(lab_test_instructions,
					"Waiting for %s to choose another player for the lab test." % wn
				)
		2:
			if local_id == p1:
				_set_section_instructions(lab_test_instructions,
					"You were selected. Choose another player to reveal your role to in secret."
				)
				lab_test_pick_row.visible = true
				_populate_lab_test_player_pick(local_id)
			else:
				var p1n: String = Lobby.get_lobby_player_display_name(p1)
				_set_section_instructions(lab_test_instructions,
					"Waiting for %s to choose another player to reveal their role to in secret." % p1n
				)
		3:
			if local_id == p2:
				_set_center_status(lab_test_reveal_label, Lobby.after_mission_lab_test_reveal_message_local)
				_set_section_instructions(lab_test_instructions,
					"You may say what the lab result is (and lie about it), but may not show your screen to other players."
				)
			else:
				var p2n: String = Lobby.get_lobby_player_display_name(p2)
				_set_section_instructions(lab_test_instructions,
					"The lab test is complete. Waiting for %s to continue." % p2n
				)
		_:
			_set_section_instructions(lab_test_instructions,"")


func _on_lab_test_confirm_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if not lab_test_player_pick_row.has_valid_selection():
		return
	var chosen: int = lab_test_player_pick_row.get_selected_peer_id()
	var local_id: int = _local_peer_id()
	var phase: int = Lobby.after_mission_lab_test_phase
	if phase == 1:
		if multiplayer.is_server() and local_id == Lobby.after_mission_lobby_envelope_winner_peer_id:
			Lobby.server_submit_after_mission_lab_test_first_pick_from_envelope_winner(chosen)
		elif not multiplayer.is_server():
			Lobby.request_after_mission_lab_test_first_pick.rpc_id(1, chosen)
	elif phase == 2:
		if multiplayer.is_server() and local_id == Lobby.after_mission_lab_test_first_peer_id:
			Lobby.server_submit_after_mission_lab_test_second_pick_from_first_selected(chosen)
		elif not multiplayer.is_server():
			Lobby.request_after_mission_lab_test_second_pick.rpc_id(1, chosen)


func _on_lab_test_player_pick_row_player_selected(_peer_id: int) -> void:
	if lab_test_section.visible and lab_test_pick_row.visible:
		_update_pick_confirm_button(lab_test_player_pick_row, lab_test_confirm_button)


func _interrogation_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "Interrogation" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _populate_interrogation_all_except(exclude_peer_id: int) -> void:
	interrogation_player_pick_row.setup_players(_peer_ids_excluding(exclude_peer_id))
	_update_pick_confirm_button(interrogation_player_pick_row, interrogation_confirm_button)


func _populate_interrogation_two_options() -> void:
	var peer_ids: Array = []
	var oa: int = Lobby.after_mission_interrogation_option_a_peer_id
	var ob: int = Lobby.after_mission_interrogation_option_b_peer_id
	if oa != 0:
		peer_ids.append(oa)
	if ob != 0:
		peer_ids.append(ob)
	interrogation_player_pick_row.setup_players(peer_ids)
	_update_pick_confirm_button(interrogation_player_pick_row, interrogation_confirm_button)


func _refresh_interrogation_section() -> void:
	if not _interrogation_section_should_show():
		interrogation_section.visible = false
		_set_section_instructions(interrogation_instructions, "")
		return
	interrogation_section.visible = true
	var local_id: int = _local_peer_id()
	var phase: int = Lobby.after_mission_interrogation_phase
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	var p1: int = Lobby.after_mission_interrogation_first_peer_id
	var p2: int = Lobby.after_mission_interrogation_second_peer_id
	interrogation_pick_row.visible = false
	interrogation_confirm_button.visible = true
	interrogation_reveal_label.visible = false
	if phase < 3:
		_set_center_status(interrogation_reveal_label, "")
	match phase:
		1:
			if local_id == env_w:
				_set_section_instructions(interrogation_instructions,
					"You are the Artifact Winner. Choose another player who will see one of their neighbor's roles."
				)
				interrogation_pick_row.visible = true
				_populate_interrogation_all_except(local_id)
				_update_pick_confirm_button(interrogation_player_pick_row, interrogation_confirm_button)
			else:
				var wn: String = Lobby.get_lobby_player_display_name(env_w)
				_set_section_instructions(interrogation_instructions,
					"Waiting for %s to choose another player." % wn
				)
		2:
			if local_id == p1:
				_set_section_instructions(interrogation_instructions,
					"Choose which neighbor whose role will be secretly revealed to you."
				)
				interrogation_pick_row.visible = true
				_populate_interrogation_two_options()
				_update_pick_confirm_button(interrogation_player_pick_row, interrogation_confirm_button)
			else:
				var p1n: String = Lobby.get_lobby_player_display_name(p1)
				_set_section_instructions(interrogation_instructions,
					"Waiting for %s to select a neighbor." % p1n
				)
		3:
			if local_id == p1:
				_set_center_status(interrogation_reveal_label, Lobby.after_mission_interrogation_reveal_message_local)
				_set_section_instructions(interrogation_instructions,
					"You may say what the interrogation revealed (and lie about it), but may not show your screen to other players."
				)
			else:
				var p1n: String = Lobby.get_lobby_player_display_name(p1)
				_set_section_instructions(interrogation_instructions,
					"The interrogation is complete. Waiting for %s to continue." % p1n
				)
		_:
			_set_section_instructions(interrogation_instructions, "")


func _on_interrogation_confirm_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if not interrogation_player_pick_row.has_valid_selection():
		return
	var chosen: int = interrogation_player_pick_row.get_selected_peer_id()
	var local_id: int = _local_peer_id()
	var phase: int = Lobby.after_mission_interrogation_phase
	if phase == 1:
		if multiplayer.is_server() and local_id == Lobby.after_mission_lobby_envelope_winner_peer_id:
			Lobby.server_submit_after_mission_interrogation_first_pick_from_envelope_winner(chosen)
		elif not multiplayer.is_server():
			Lobby.request_after_mission_interrogation_first_pick.rpc_id(1, chosen)
	elif phase == 2:
		if multiplayer.is_server() and local_id == Lobby.after_mission_interrogation_first_peer_id:
			Lobby.server_submit_after_mission_interrogation_second_pick_from_first_selected(chosen)
		elif not multiplayer.is_server():
			Lobby.request_after_mission_interrogation_second_pick.rpc_id(1, chosen)


func _on_interrogation_player_pick_row_player_selected(_peer_id: int) -> void:
	if interrogation_section.visible and interrogation_pick_row.visible:
		_update_pick_confirm_button(interrogation_player_pick_row, interrogation_confirm_button)


func _confide_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "Confide" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _populate_confide_all_except(exclude_peer_id: int) -> void:
	confide_player_pick_row.setup_players(_peer_ids_excluding(exclude_peer_id))
	_update_pick_confirm_button(confide_player_pick_row, confide_confirm_button)


func _refresh_confide_section() -> void:
	if not _confide_section_should_show():
		confide_section.visible = false
		_set_section_instructions(confide_instructions, "")
		return
	confide_section.visible = true
	var local_id: int = _local_peer_id()
	var phase: int = Lobby.after_mission_confide_phase
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	var p1: int = Lobby.after_mission_confide_first_peer_id
	confide_pick_row.visible = false
	confide_confirm_button.visible = true
	confide_reveal_label.visible = false
	if phase < 2:
		_set_center_status(confide_reveal_label, "")
	match phase:
		1:
			if local_id == env_w:
				_set_section_instructions(confide_instructions,
					"You are the Artifact Winner. Choose another player to reveal your role to."
				)
				confide_pick_row.visible = true
				_populate_confide_all_except(local_id)
				_update_pick_confirm_button(confide_player_pick_row, confide_confirm_button)
			else:
				var wn: String = Lobby.get_lobby_player_display_name(env_w)
				_set_section_instructions(confide_instructions,
					"Waiting for %s to choose another player." % wn
				)
		2:
			if local_id == p1:
				_set_center_status(confide_reveal_label, Lobby.after_mission_confide_reveal_message_local)
				_set_section_instructions(confide_instructions,
					"You may say what was confided to you (and lie about it), but may not show your screen to other players."
				)
			else:
				var p1n: String = Lobby.get_lobby_player_display_name(p1)
				_set_section_instructions(confide_instructions,
					"This event is complete. Waiting for %s to continue." % p1n
				)
		_:
			_set_section_instructions(confide_instructions, "")


func _on_confide_confirm_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if not confide_player_pick_row.has_valid_selection():
		return
	var chosen: int = confide_player_pick_row.get_selected_peer_id()
	var local_id: int = _local_peer_id()
	if Lobby.after_mission_confide_phase != 1:
		return
	if multiplayer.is_server() and local_id == Lobby.after_mission_lobby_envelope_winner_peer_id:
		Lobby.server_submit_after_mission_confide_first_pick_from_envelope_winner(chosen)
	elif not multiplayer.is_server():
		Lobby.request_after_mission_confide_first_pick.rpc_id(1, chosen)


func _on_confide_player_pick_row_player_selected(_peer_id: int) -> void:
	if confide_section.visible and confide_pick_row.visible:
		_update_pick_confirm_button(confide_player_pick_row, confide_confirm_button)


func _suppressor_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "Suppressor" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _populate_suppressor_all_except(exclude_peer_id: int) -> void:
	suppressor_player_pick_row.setup_players(_peer_ids_excluding(exclude_peer_id))
	_update_pick_confirm_button(suppressor_player_pick_row, suppressor_confirm_button)


func _refresh_suppressor_section() -> void:
	if not _suppressor_section_should_show():
		suppressor_section.visible = false
		_set_section_instructions(suppressor_instructions, "")
		return
	suppressor_section.visible = true
	var local_id: int = _local_peer_id()
	var phase: int = Lobby.after_mission_suppressor_phase
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	suppressor_pick_row.visible = false
	suppressor_confirm_button.visible = true
	match phase:
		1:
			if local_id == env_w:
				_set_section_instructions(suppressor_instructions,
					"You are the Artifact Winner. Choose a player, then Confirm."
				)
				suppressor_pick_row.visible = true
				_populate_suppressor_all_except(local_id)
				_update_pick_confirm_button(suppressor_player_pick_row, suppressor_confirm_button)
			else:
				var wn: String = Lobby.get_lobby_player_display_name(env_w)
				_set_section_instructions(suppressor_instructions,
					"Waiting for %s to choose a player." % wn
				)
		2:
			var fp: int = Lobby.after_mission_suppressor_first_peer_id
			if fp != 0:
				var fp_name: String = Lobby.get_lobby_player_display_name(fp)
				_set_section_instructions(suppressor_instructions,
					"%s is Suppressed. Waiting for the Captain to continue." % fp_name
				)
			else:
				_set_section_instructions(suppressor_instructions,
					"Suppressor choice is set. Waiting for the Captain to continue."
				)
		_:
			_set_section_instructions(suppressor_instructions, "")


func _on_suppressor_confirm_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if not suppressor_player_pick_row.has_valid_selection():
		return
	var chosen: int = suppressor_player_pick_row.get_selected_peer_id()
	var local_id: int = _local_peer_id()
	if Lobby.after_mission_suppressor_phase != 1:
		return
	if multiplayer.is_server() and local_id == Lobby.after_mission_lobby_envelope_winner_peer_id:
		Lobby.server_submit_after_mission_suppressor_first_pick_from_envelope_winner(chosen)
	elif not multiplayer.is_server():
		Lobby.request_after_mission_suppressor_first_pick.rpc_id(1, chosen)


func _on_suppressor_player_pick_row_player_selected(_peer_id: int) -> void:
	if suppressor_section.visible and suppressor_pick_row.visible:
		_update_pick_confirm_button(suppressor_player_pick_row, suppressor_confirm_button)


func _no_confidence_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "No Confidence" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _populate_no_confidence_all_except(exclude_peer_id: int) -> void:
	no_confidence_player_pick_row.setup_players(_peer_ids_excluding(exclude_peer_id))
	_update_pick_confirm_button(no_confidence_player_pick_row, no_confidence_confirm_button)


func _refresh_no_confidence_section() -> void:
	if not _no_confidence_section_should_show():
		no_confidence_section.visible = false
		_set_section_instructions(no_confidence_instructions, "")
		return
	no_confidence_section.visible = true
	var local_id: int = _local_peer_id()
	var phase: int = Lobby.after_mission_no_confidence_phase
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	no_confidence_pick_row.visible = false
	no_confidence_confirm_button.visible = true
	match phase:
		1:
			if local_id == env_w:
				_set_section_instructions(no_confidence_instructions,
					"You are the Artifact Winner. Choose who must vote first for the rest of the game."
				)
				no_confidence_pick_row.visible = true
				_populate_no_confidence_all_except(local_id)
				_update_pick_confirm_button(no_confidence_player_pick_row, no_confidence_confirm_button)
			else:
				var wn: String = Lobby.get_lobby_player_display_name(env_w)
				_set_section_instructions(no_confidence_instructions,
					"Waiting for %s to choose the player." % wn
				)
		2:
			var fp: int = Lobby.after_mission_no_confidence_first_peer_id
			if fp != 0:
				var fp_name: String = Lobby.get_lobby_player_display_name(fp)
				_set_section_instructions(no_confidence_instructions,
					"%s was chosen to vote first. Waiting for the Captain to continue." % fp_name
				)
			else:
				_set_section_instructions(no_confidence_instructions,
					"A player was chosen to vote first. Waiting for the Captain to continue."
				)
		_:
			_set_section_instructions(no_confidence_instructions, "")


func _on_no_confidence_confirm_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if not no_confidence_player_pick_row.has_valid_selection():
		return
	var chosen: int = no_confidence_player_pick_row.get_selected_peer_id()
	var local_id: int = _local_peer_id()
	if Lobby.after_mission_no_confidence_phase != 1:
		return
	if multiplayer.is_server() and local_id == Lobby.after_mission_lobby_envelope_winner_peer_id:
		Lobby.server_submit_after_mission_no_confidence_first_pick_from_envelope_winner(chosen)
	elif not multiplayer.is_server():
		Lobby.request_after_mission_no_confidence_first_pick.rpc_id(1, chosen)


func _on_no_confidence_player_pick_row_player_selected(_peer_id: int) -> void:
	if no_confidence_section.visible and no_confidence_pick_row.visible:
		_update_pick_confirm_button(no_confidence_player_pick_row, no_confidence_confirm_button)


func _recount_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "Recount" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _refresh_recount_section() -> void:
	if not _recount_section_should_show():
		recount_section.visible = false
		return
	recount_section.visible = false
	var local_id: int = _local_peer_id()
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	if local_id == env_w:
		var msg: String = Lobby.after_mission_recount_private_info_local.strip_edges()
		if msg.is_empty():
			_set_center_status(recount_body, "You gain a one-time ability to overturn a successful vote.")
		else:
			_set_center_status(recount_body, msg)


func _on_after_mission_blackmail_updated() -> void:
	_refresh_ui()


func _on_after_mission_mysterious_device_updated() -> void:
	_refresh_ui()


func _on_after_mission_cloak_updated() -> void:
	_refresh_ui()


func _blackmail_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "Blackmail" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _refresh_blackmail_section() -> void:
	if not _blackmail_section_should_show():
		blackmail_section.visible = false
		return
	blackmail_section.visible = false
	var local_id: int = _local_peer_id()
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	if local_id == env_w:
		var msg: String = Lobby.after_mission_blackmail_private_info_local.strip_edges()
		if msg.is_empty():
			_set_center_status(
				blackmail_body,
				"Blackmail: You may become Captain before a mission starts. You may only use this ability once."
			)
		else:
			_set_center_status(blackmail_body, msg)


func _mysterious_device_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "Mysterious Device" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _populate_mysterious_device_player_pick(exclude_peer_id: int) -> void:
	mysterious_device_player_pick_row.setup_players(_peer_ids_excluding(exclude_peer_id))
	_update_pick_confirm_button(mysterious_device_player_pick_row, mysterious_device_confirm_button)


func _refresh_mysterious_device_section() -> void:
	if not _mysterious_device_section_should_show():
		mysterious_device_section.visible = false
		_set_section_instructions(mysterious_device_instructions, "")
		return
	mysterious_device_section.visible = true
	var local_id: int = _local_peer_id()
	var phase: int = Lobby.after_mission_mysterious_device_phase
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	var fp: int = Lobby.after_mission_mysterious_device_first_peer_id
	var od: int = Lobby.after_mission_mysterious_device_outcome_dir
	mysterious_device_pick_row.visible = false
	mysterious_device_direction_row.visible = false
	mysterious_device_confirm_button.visible = true
	mysterious_device_body.visible = false
	if local_id == env_w:
		var priv: String = Lobby.after_mission_mysterious_device_private_info_local.strip_edges()
		if priv.is_empty():
			_set_center_status(
				mysterious_device_body,
				"Choose another player to receive an increase or decrease to their movement speed by 15% for the rest of the game."
			)
		else:
			_set_center_status(mysterious_device_body, priv)
	else:
		_set_center_status(mysterious_device_body, "")
	match phase:
		1:
			if local_id == env_w:
				_set_section_instructions(mysterious_device_instructions, "")
				mysterious_device_pick_row.visible = true
				_populate_mysterious_device_player_pick(local_id)
			else:
				var wn2: String = Lobby.get_lobby_player_display_name(env_w)
				_set_section_instructions(mysterious_device_instructions,
					"Waiting for %s to assign the Mysterious Device." % wn2
				)
		2:
			if local_id == env_w:
				_set_section_instructions(mysterious_device_instructions, "Increase or Decrease?")
				mysterious_device_direction_row.visible = true
			else:
				var wn3: String = Lobby.get_lobby_player_display_name(env_w)
				_set_section_instructions(mysterious_device_instructions,
					"Waiting for %s to assign the Mysterious Device." % wn3
				)
		3:
			var dir_word: String = "increased" if od == 1 else "decreased"
			if fp != 0:
				var fpn3: String = Lobby.get_lobby_player_display_name(fp)
				_set_section_instructions(mysterious_device_instructions,
					"%s's movement speed was %s by 15%% for the rest of the game."
					% [fpn3, dir_word]
				)
			else:
				_set_section_instructions(mysterious_device_instructions,
					"The Mysterious Device has been assigned."
				)
		_:
			_set_section_instructions(mysterious_device_instructions, "")


func _on_mysterious_device_confirm_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if not mysterious_device_player_pick_row.has_valid_selection():
		return
	var chosen: int = mysterious_device_player_pick_row.get_selected_peer_id()
	var local_id: int = _local_peer_id()
	if Lobby.after_mission_mysterious_device_phase != 1:
		return
	if multiplayer.is_server() and local_id == Lobby.after_mission_lobby_envelope_winner_peer_id:
		Lobby.server_submit_after_mission_mysterious_device_first_pick_from_envelope_winner(chosen)
	elif not multiplayer.is_server():
		Lobby.request_after_mission_mysterious_device_first_pick.rpc_id(1, chosen)


func _on_mysterious_device_player_pick_row_player_selected(_peer_id: int) -> void:
	if mysterious_device_section.visible and mysterious_device_pick_row.visible:
		_update_pick_confirm_button(mysterious_device_player_pick_row, mysterious_device_confirm_button)


func _on_mysterious_device_increase_pressed() -> void:
	_submit_mysterious_device_direction(true)


func _on_mysterious_device_decrease_pressed() -> void:
	_submit_mysterious_device_direction(false)


func _submit_mysterious_device_direction(is_increase: bool) -> void:
	if not _has_multiplayer_peer():
		return
	var local_id: int = _local_peer_id()
	if Lobby.after_mission_mysterious_device_phase != 2:
		return
	if local_id != Lobby.after_mission_lobby_envelope_winner_peer_id:
		return
	if multiplayer.is_server():
		Lobby.server_submit_after_mission_mysterious_device_direction_from_envelope_winner(is_increase)
	else:
		Lobby.request_after_mission_mysterious_device_direction.rpc_id(1, is_increase)


func _cloak_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "Cloak" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _populate_cloak_player_pick(exclude_peer_id: int) -> void:
	cloak_player_pick_row.setup_players(_peer_ids_excluding(exclude_peer_id))
	_update_pick_confirm_button(cloak_player_pick_row, cloak_confirm_button)


func _refresh_cloak_section() -> void:
	if not _cloak_section_should_show():
		cloak_section.visible = false
		_set_section_instructions(cloak_instructions, "")
		return
	cloak_section.visible = true
	var local_id: int = _local_peer_id()
	var phase: int = Lobby.after_mission_cloak_phase
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	var fp: int = Lobby.after_mission_cloak_first_peer_id
	cloak_pick_row.visible = false
	cloak_confirm_button.visible = true
	cloak_body.visible = false
	if local_id == env_w:
		var priv: String = Lobby.after_mission_cloak_private_info_local.strip_edges()
		if priv.is_empty():
			_set_center_status(cloak_body, "Choose another player to receive the Cloak.")
		else:
			_set_center_status(cloak_body, priv)
	else:
		_set_center_status(cloak_body, "")
	match phase:
		1:
			if local_id == env_w:
				_set_section_instructions(cloak_instructions, "")
				cloak_pick_row.visible = true
				_populate_cloak_player_pick(local_id)
			else:
				var wn2: String = Lobby.get_lobby_player_display_name(env_w)
				_set_section_instructions(cloak_instructions,
					"Waiting for %s to assign the Cloak." % wn2
				)
		2:
			if fp != 0:
				var fpn: String = Lobby.get_lobby_player_display_name(fp)
				_set_section_instructions(cloak_instructions,
					"The cloak has been given to %s." % fpn
				)
			else:
				_set_section_instructions(cloak_instructions,
					"The cloak has been assigned."
				)
		_:
			_set_section_instructions(cloak_instructions, "")


func _on_cloak_confirm_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if not cloak_player_pick_row.has_valid_selection():
		return
	var chosen: int = cloak_player_pick_row.get_selected_peer_id()
	var local_id: int = _local_peer_id()
	if Lobby.after_mission_cloak_phase != 1:
		return
	if multiplayer.is_server() and local_id == Lobby.after_mission_lobby_envelope_winner_peer_id:
		Lobby.server_submit_after_mission_cloak_first_pick_from_envelope_winner(chosen)
	elif not multiplayer.is_server():
		Lobby.request_after_mission_cloak_first_pick.rpc_id(1, chosen)


func _on_cloak_player_pick_row_player_selected(_peer_id: int) -> void:
	if cloak_section.visible and cloak_pick_row.visible:
		_update_pick_confirm_button(cloak_player_pick_row, cloak_confirm_button)


func _maybe_request_envelope_snapshot_if_missing() -> void:
	if not _has_multiplayer_peer() or multiplayer.is_server():
		return
	if Lobby.after_mission_lobby_envelope_effective_by_peer.is_empty():
		Lobby.request_after_mission_envelope_lobby_snapshot.rpc_id(1)


func _refresh_ui() -> void:
	_phase_instructions = ""
	_status_instructions = ""
	var round_num: int = Lobby.full_game_rounds_completed + 1
	title_label.text = "Round %d - Post Mission" % round_num
	mission_label.text = "Upcoming mission: %d" % Lobby.selected_mission
	mission_record_label.text = "Missions Passed: %d | Failed: %d" % [
		Lobby.missions_passed_count,
		Lobby.missions_failed_count,
	]
	if player_order_ring != null:
		player_order_ring.refresh(
			false,
			false,
			false,
			FullGamePlayerOrderRing.VOTE_LABEL_NONE,
			false,
			{},
			false
		)
	_refresh_lab_test_section()
	_refresh_interrogation_section()
	_refresh_confide_section()
	_refresh_suppressor_section()
	_refresh_no_confidence_section()
	_refresh_recount_section()
	_refresh_blackmail_section()
	_refresh_mysterious_device_section()
	_refresh_cloak_section()
	_refresh_after_mission_items()
	var local_id: int = _local_peer_id()
	var local_is_captain: bool = Lobby.is_captain_peer(local_id)
	acknowledge_button.text = "Continue to round lobby"
	var continue_peer_id: int = Lobby.after_mission_lobby_continue_peer_id()
	var uses_viewer_continue: bool = Lobby.after_mission_lobby_uses_identity_viewer_continue()
	var can_continue: bool = Lobby.after_mission_lobby_captain_can_continue()
	if uses_viewer_continue:
		acknowledge_button.visible = local_id != 0 and local_id == continue_peer_id
	else:
		acknowledge_button.visible = local_is_captain
	acknowledge_button.disabled = acknowledge_button.visible and not can_continue
	if continue_peer_id > 0 and local_id == continue_peer_id:
		if can_continue:
			status_label.text = "Continue to the round lobby when ready."
		else:
			status_label.text = "Resolve the open items before continuing."
	elif continue_peer_id > 0:
		status_label.text = "Waiting for %s to continue." % Lobby.get_lobby_player_display_name(continue_peer_id)
	elif local_is_captain:
		if can_continue:
			status_label.text = "Continue to the round lobby when ready."
		else:
			status_label.text = "Resolve the open items before continuing."
	else:
		status_label.text = "Waiting for the Captain to continue."
	call_deferred("_sync_column_layout")


func _refresh_after_mission_items() -> void:
	var n: int = Lobby.get_session_participant_count()
	var show_items: bool = n >= 4 and n <= 10
	var selected: String = str(Lobby.after_mission_lobby_selected_item).strip_edges()
	var winner_id: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	if show_items and winner_id != 0 and not selected.is_empty():
		var winner_name: String = Lobby.get_lobby_player_display_name(winner_id)
		event_subtitle_label.text = "%s - %s" % [winner_name, selected]
		event_subtitle_label.visible = true
	else:
		event_subtitle_label.text = ""
		event_subtitle_label.visible = false
	if not show_items or selected.is_empty():
		_set_center_event_overview(
			"No event was selected for this visit." if show_items else ""
		)
		return
	var overview: String = Lobby.get_after_mission_selected_item_overview_text()
	_set_center_event_overview(overview)


func _on_acknowledge_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	var local_id: int = _local_peer_id()
	var continue_peer_id: int = Lobby.after_mission_lobby_continue_peer_id()
	if continue_peer_id <= 0 or local_id != continue_peer_id:
		return
	if not Lobby.after_mission_lobby_captain_can_continue():
		return
	var wid: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	var next_scene: String = Lobby.get_after_mission_lobby_continue_scene_path()
	if multiplayer.is_server():
		Lobby.rpc_finalize_after_mission_envelope_lobby.rpc(wid)
		Lobby.load_game.rpc(next_scene)
		return
	request_continue_from_after_mission_lobby.rpc_id(1)


@rpc("any_peer", "reliable")
func request_continue_from_after_mission_lobby() -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id != Lobby.after_mission_lobby_continue_peer_id():
		return
	if not Lobby.after_mission_lobby_captain_can_continue():
		return
	var wid: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	var next_scene: String = Lobby.get_after_mission_lobby_continue_scene_path()
	Lobby.rpc_finalize_after_mission_envelope_lobby.rpc(wid)
	Lobby.load_game.rpc(next_scene)


func _on_after_mission_envelope_lobby_updated() -> void:
	_refresh_ui()


func _on_lobby_players_updated() -> void:
	_refresh_ui()


func _on_mission_selection_updated(_mission_id: int) -> void:
	_refresh_ui()


func _on_full_game_player_order_updated() -> void:
	_refresh_ui()


func _on_captain_assignment_updated() -> void:
	_refresh_ui()


func _on_full_game_mission_states_updated() -> void:
	_refresh_ui()


func _on_mission_results_updated(_passed_count: int, _failed_count: int) -> void:
	_refresh_ui()


func _local_peer_id() -> int:
	if _has_multiplayer_peer():
		return multiplayer.get_unique_id()
	return 0


func _has_multiplayer_peer() -> bool:
	if not is_inside_tree():
		return false
	var tree := get_tree()
	if tree == null:
		return false
	var mp = get_multiplayer()
	if mp == null:
		return false
	var peer = mp.multiplayer_peer
	if peer == null:
		return false
	return true
