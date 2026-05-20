extends Control

@onready var title_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/TitleLabel
@onready var mission_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionLabel
@onready var mission_record_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/MissionRecordLabel
@onready var captain_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/CaptainLabel
@onready var envelope_mission_title: Label = $CenterContainer/ScrollContainer/VBoxContainer/EnvelopeMissionTitle
@onready var envelope_mission_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/EnvelopeMissionBody
@onready var envelope_winner_line: Label = $CenterContainer/ScrollContainer/VBoxContainer/EnvelopeWinnerLine
@onready var players_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/PlayersLabel
@onready var player_list: ItemList = $CenterContainer/ScrollContainer/VBoxContainer/PlayerListScroll/PlayerList
@onready var after_mission_items_title: Label = $CenterContainer/ScrollContainer/VBoxContainer/AfterMissionItemsTitle
@onready var after_mission_selected_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/AfterMissionSelectedLabel
@onready var after_mission_instructions_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/AfterMissionInstructionsLabel
@onready var after_mission_pool_title: Label = $CenterContainer/ScrollContainer/VBoxContainer/AfterMissionPoolTitle
@onready var after_mission_items_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/AfterMissionItemsBody
@onready var lab_test_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/LabTestSection
@onready var lab_test_instructions: Label = $CenterContainer/ScrollContainer/VBoxContainer/LabTestSection/LabTestInstructions
@onready var lab_test_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/LabTestSection/LabTestPickRow
@onready var lab_test_player_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/LabTestSection/LabTestPickRow/LabTestPlayerOption
@onready var lab_test_confirm_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/LabTestSection/LabTestPickRow/LabTestConfirmButton
@onready var lab_test_reveal_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/LabTestSection/LabTestRevealLabel
@onready var interrogation_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/InterrogationSection
@onready var interrogation_instructions: Label = $CenterContainer/ScrollContainer/VBoxContainer/InterrogationSection/InterrogationInstructions
@onready var interrogation_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/InterrogationSection/InterrogationPickRow
@onready var interrogation_player_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/InterrogationSection/InterrogationPickRow/InterrogationPlayerOption
@onready var interrogation_confirm_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/InterrogationSection/InterrogationPickRow/InterrogationConfirmButton
@onready var interrogation_reveal_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/InterrogationSection/InterrogationRevealLabel
@onready var confide_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/ConfideSection
@onready var confide_instructions: Label = $CenterContainer/ScrollContainer/VBoxContainer/ConfideSection/ConfideInstructions
@onready var confide_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/ConfideSection/ConfidePickRow
@onready var confide_player_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/ConfideSection/ConfidePickRow/ConfidePlayerOption
@onready var confide_confirm_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/ConfideSection/ConfidePickRow/ConfideConfirmButton
@onready var confide_reveal_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/ConfideSection/ConfideRevealLabel
@onready var suppressor_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/SuppressorSection
@onready var suppressor_instructions: Label = $CenterContainer/ScrollContainer/VBoxContainer/SuppressorSection/SuppressorInstructions
@onready var suppressor_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/SuppressorSection/SuppressorPickRow
@onready var suppressor_player_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/SuppressorSection/SuppressorPickRow/SuppressorPlayerOption
@onready var suppressor_confirm_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/SuppressorSection/SuppressorPickRow/SuppressorConfirmButton
@onready var no_confidence_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/NoConfidenceSection
@onready var no_confidence_instructions: Label = $CenterContainer/ScrollContainer/VBoxContainer/NoConfidenceSection/NoConfidenceInstructions
@onready var no_confidence_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/NoConfidenceSection/NoConfidencePickRow
@onready var no_confidence_player_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/NoConfidenceSection/NoConfidencePickRow/NoConfidencePlayerOption
@onready var no_confidence_confirm_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/NoConfidenceSection/NoConfidencePickRow/NoConfidenceConfirmButton
@onready var recount_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/RecountSection
@onready var recount_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/RecountSection/RecountBody
@onready var blackmail_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/BlackmailSection
@onready var blackmail_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/BlackmailSection/BlackmailBody
@onready var mysterious_device_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection
@onready var mysterious_device_instructions: Label = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDeviceInstructions
@onready var mysterious_device_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDeviceBody
@onready var mysterious_device_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDevicePickRow
@onready var mysterious_device_player_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDevicePickRow/MysteriousDevicePlayerOption
@onready var mysterious_device_confirm_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDevicePickRow/MysteriousDeviceConfirmButton
@onready var mysterious_device_direction_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDeviceDirectionRow
@onready var mysterious_device_increase_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDeviceDirectionRow/MysteriousDeviceIncreaseButton
@onready var mysterious_device_decrease_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/MysteriousDeviceSection/MysteriousDeviceDirectionRow/MysteriousDeviceDecreaseButton
@onready var cloak_section: VBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/CloakSection
@onready var cloak_instructions: Label = $CenterContainer/ScrollContainer/VBoxContainer/CloakSection/CloakInstructions
@onready var cloak_body: Label = $CenterContainer/ScrollContainer/VBoxContainer/CloakSection/CloakBody
@onready var cloak_pick_row: HBoxContainer = $CenterContainer/ScrollContainer/VBoxContainer/CloakSection/CloakPickRow
@onready var cloak_player_option: OptionButton = $CenterContainer/ScrollContainer/VBoxContainer/CloakSection/CloakPickRow/CloakPlayerOption
@onready var cloak_confirm_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/CloakSection/CloakPickRow/CloakConfirmButton
@onready var acknowledge_button: Button = $CenterContainer/ScrollContainer/VBoxContainer/AcknowledgeButton
@onready var status_label: Label = $CenterContainer/ScrollContainer/VBoxContainer/StatusLabel


func _ready() -> void:
	MusicManager.stop_ambient()
	acknowledge_button.pressed.connect(_on_acknowledge_pressed)
	lab_test_confirm_button.pressed.connect(_on_lab_test_confirm_pressed)
	lab_test_player_option.item_selected.connect(_on_lab_test_player_option_item_selected)
	interrogation_confirm_button.pressed.connect(_on_interrogation_confirm_pressed)
	interrogation_player_option.item_selected.connect(_on_interrogation_player_option_item_selected)
	confide_confirm_button.pressed.connect(_on_confide_confirm_pressed)
	confide_player_option.item_selected.connect(_on_confide_player_option_item_selected)
	suppressor_confirm_button.pressed.connect(_on_suppressor_confirm_pressed)
	suppressor_player_option.item_selected.connect(_on_suppressor_player_option_item_selected)
	no_confidence_confirm_button.pressed.connect(_on_no_confidence_confirm_pressed)
	no_confidence_player_option.item_selected.connect(_on_no_confidence_player_option_item_selected)
	mysterious_device_confirm_button.pressed.connect(_on_mysterious_device_confirm_pressed)
	mysterious_device_player_option.item_selected.connect(_on_mysterious_device_player_option_item_selected)
	mysterious_device_increase_button.pressed.connect(_on_mysterious_device_increase_pressed)
	mysterious_device_decrease_button.pressed.connect(_on_mysterious_device_decrease_pressed)
	cloak_confirm_button.pressed.connect(_on_cloak_confirm_pressed)
	cloak_player_option.item_selected.connect(_on_cloak_player_option_item_selected)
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


func _populate_lab_test_player_option(exclude_peer_id: int) -> void:
	lab_test_player_option.clear()
	for peer_id in Lobby.get_full_game_ordered_peer_ids():
		var pid: int = int(peer_id)
		if pid == exclude_peer_id:
			continue
		var label: String = Lobby.get_lobby_player_display_name(pid)
		lab_test_player_option.add_item(label, pid)


func _refresh_lab_test_section() -> void:
	if not _lab_test_section_should_show():
		lab_test_section.visible = false
		return
	lab_test_section.visible = true
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var phase: int = Lobby.after_mission_lab_test_phase
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	var p1: int = Lobby.after_mission_lab_test_first_peer_id
	var p2: int = Lobby.after_mission_lab_test_second_peer_id
	lab_test_pick_row.visible = false
	lab_test_confirm_button.visible = true
	lab_test_reveal_label.visible = false
	if phase < 3:
		lab_test_reveal_label.text = ""
	match phase:
		1:
			if local_id == env_w:
				lab_test_instructions.text = "You are the Envelope Winner. Choose one player, then Confirm."
				lab_test_pick_row.visible = true
				_populate_lab_test_player_option(local_id)
				lab_test_confirm_button.disabled = lab_test_player_option.item_count == 0
			else:
				var wn: String = Lobby.get_lobby_player_display_name(env_w)
				lab_test_instructions.text = "Waiting for %s (Envelope Winner) to choose one player for Lab Test." % wn
		2:
			if local_id == p1:
				lab_test_instructions.text = "You were selected. Choose another player, then Confirm."
				lab_test_pick_row.visible = true
				_populate_lab_test_player_option(local_id)
				lab_test_confirm_button.disabled = lab_test_player_option.item_count == 0
			else:
				var p1n: String = Lobby.get_lobby_player_display_name(p1)
				lab_test_instructions.text = "Waiting for %s to choose another player for Lab Test." % p1n
		3:
			if local_id == p2:
				lab_test_reveal_label.visible = true
				var msg: String = Lobby.after_mission_lab_test_reveal_message_local
				lab_test_reveal_label.text = msg
				lab_test_instructions.text = "You were chosen as the final subject. The line below is shown only to you."
			else:
				lab_test_instructions.text = "Lab Test is complete. Waiting for the Captain to continue."
		_:
			lab_test_instructions.text = ""


func _on_lab_test_confirm_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if lab_test_player_option.item_count == 0 or lab_test_player_option.selected < 0:
		return
	var chosen: int = int(lab_test_player_option.get_item_id(lab_test_player_option.selected))
	var local_id: int = multiplayer.get_unique_id()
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


func _on_lab_test_player_option_item_selected(_index: int) -> void:
	if lab_test_section.visible and lab_test_pick_row.visible:
		lab_test_confirm_button.disabled = lab_test_player_option.item_count == 0


func _interrogation_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "Interrogation" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _populate_interrogation_all_except(exclude_peer_id: int) -> void:
	interrogation_player_option.clear()
	for peer_id in Lobby.get_full_game_ordered_peer_ids():
		var pid: int = int(peer_id)
		if pid == exclude_peer_id:
			continue
		var label: String = Lobby.get_lobby_player_display_name(pid)
		interrogation_player_option.add_item(label, pid)


func _populate_interrogation_two_options() -> void:
	interrogation_player_option.clear()
	var oa: int = Lobby.after_mission_interrogation_option_a_peer_id
	var ob: int = Lobby.after_mission_interrogation_option_b_peer_id
	if oa != 0:
		interrogation_player_option.add_item(Lobby.get_lobby_player_display_name(oa), oa)
	if ob != 0:
		interrogation_player_option.add_item(Lobby.get_lobby_player_display_name(ob), ob)


func _refresh_interrogation_section() -> void:
	if not _interrogation_section_should_show():
		interrogation_section.visible = false
		return
	interrogation_section.visible = true
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var phase: int = Lobby.after_mission_interrogation_phase
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	var p1: int = Lobby.after_mission_interrogation_first_peer_id
	var p2: int = Lobby.after_mission_interrogation_second_peer_id
	interrogation_pick_row.visible = false
	interrogation_confirm_button.visible = true
	interrogation_reveal_label.visible = false
	if phase < 3:
		interrogation_reveal_label.text = ""
	match phase:
		1:
			if local_id == env_w:
				interrogation_instructions.text = "You are the Envelope Winner. Choose First Pick, then Confirm."
				interrogation_pick_row.visible = true
				_populate_interrogation_all_except(local_id)
				interrogation_confirm_button.disabled = interrogation_player_option.item_count == 0
			else:
				var wn: String = Lobby.get_lobby_player_display_name(env_w)
				interrogation_instructions.text = "Waiting for %s (Envelope Winner) to choose First Pick for Interrogation." % wn
		2:
			if local_id == p1:
				interrogation_instructions.text = "You are First Pick. Choose Second Pick from the two players below, then Confirm."
				interrogation_pick_row.visible = true
				_populate_interrogation_two_options()
				interrogation_confirm_button.disabled = interrogation_player_option.item_count == 0
			else:
				var p1n: String = Lobby.get_lobby_player_display_name(p1)
				interrogation_instructions.text = "Waiting for %s (First Pick) to choose Second Pick for Interrogation." % p1n
		3:
			if local_id == p1:
				interrogation_reveal_label.visible = true
				var msg: String = Lobby.after_mission_interrogation_reveal_message_local
				interrogation_reveal_label.text = msg
				interrogation_instructions.text = "You were First Pick. The line below is shown only to you."
			else:
				interrogation_instructions.text = "Interrogation is complete. Waiting for the Captain to continue."
		_:
			interrogation_instructions.text = ""


func _on_interrogation_confirm_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if interrogation_player_option.item_count == 0 or interrogation_player_option.selected < 0:
		return
	var chosen: int = int(interrogation_player_option.get_item_id(interrogation_player_option.selected))
	var local_id: int = multiplayer.get_unique_id()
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


func _on_interrogation_player_option_item_selected(_index: int) -> void:
	if interrogation_section.visible and interrogation_pick_row.visible:
		interrogation_confirm_button.disabled = interrogation_player_option.item_count == 0


func _confide_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "Confide" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _populate_confide_all_except(exclude_peer_id: int) -> void:
	confide_player_option.clear()
	for peer_id in Lobby.get_full_game_ordered_peer_ids():
		var pid: int = int(peer_id)
		if pid == exclude_peer_id:
			continue
		var label: String = Lobby.get_lobby_player_display_name(pid)
		confide_player_option.add_item(label, pid)


func _refresh_confide_section() -> void:
	if not _confide_section_should_show():
		confide_section.visible = false
		return
	confide_section.visible = true
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var phase: int = Lobby.after_mission_confide_phase
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	var p1: int = Lobby.after_mission_confide_first_peer_id
	confide_pick_row.visible = false
	confide_confirm_button.visible = true
	confide_reveal_label.visible = false
	if phase < 2:
		confide_reveal_label.text = ""
	match phase:
		1:
			if local_id == env_w:
				confide_instructions.text = "You are the Envelope Winner. Choose First Pick, then Confirm."
				confide_pick_row.visible = true
				_populate_confide_all_except(local_id)
				confide_confirm_button.disabled = confide_player_option.item_count == 0
			else:
				var wn: String = Lobby.get_lobby_player_display_name(env_w)
				confide_instructions.text = "Waiting for %s (Envelope Winner) to choose First Pick for Confide." % wn
		2:
			if local_id == p1:
				confide_reveal_label.visible = true
				var msg: String = Lobby.after_mission_confide_reveal_message_local
				confide_reveal_label.text = msg
				confide_instructions.text = "You are First Pick. The line below is shown only to you."
			else:
				confide_instructions.text = "Confide is complete. Waiting for the Captain to continue."
		_:
			confide_instructions.text = ""


func _on_confide_confirm_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if confide_player_option.item_count == 0 or confide_player_option.selected < 0:
		return
	var chosen: int = int(confide_player_option.get_item_id(confide_player_option.selected))
	var local_id: int = multiplayer.get_unique_id()
	if Lobby.after_mission_confide_phase != 1:
		return
	if multiplayer.is_server() and local_id == Lobby.after_mission_lobby_envelope_winner_peer_id:
		Lobby.server_submit_after_mission_confide_first_pick_from_envelope_winner(chosen)
	elif not multiplayer.is_server():
		Lobby.request_after_mission_confide_first_pick.rpc_id(1, chosen)


func _on_confide_player_option_item_selected(_index: int) -> void:
	if confide_section.visible and confide_pick_row.visible:
		confide_confirm_button.disabled = confide_player_option.item_count == 0


func _suppressor_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "Suppressor" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _populate_suppressor_all_except(exclude_peer_id: int) -> void:
	suppressor_player_option.clear()
	for peer_id in Lobby.get_full_game_ordered_peer_ids():
		var pid: int = int(peer_id)
		if pid == exclude_peer_id:
			continue
		var label: String = Lobby.get_lobby_player_display_name(pid)
		suppressor_player_option.add_item(label, pid)


func _refresh_suppressor_section() -> void:
	if not _suppressor_section_should_show():
		suppressor_section.visible = false
		return
	suppressor_section.visible = true
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var phase: int = Lobby.after_mission_suppressor_phase
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	suppressor_pick_row.visible = false
	suppressor_confirm_button.visible = true
	match phase:
		1:
			if local_id == env_w:
				suppressor_instructions.text = "You are the Envelope Winner. Choose a player, then Confirm."
				suppressor_pick_row.visible = true
				_populate_suppressor_all_except(local_id)
				suppressor_confirm_button.disabled = suppressor_player_option.item_count == 0
			else:
				var wn: String = Lobby.get_lobby_player_display_name(env_w)
				suppressor_instructions.text = "Waiting for %s (Envelope Winner) to choose a player." % wn
		2:
			var fp: int = Lobby.after_mission_suppressor_first_peer_id
			if fp != 0:
				var fp_name: String = Lobby.get_lobby_player_display_name(fp)
				suppressor_instructions.text = "%s is Suppressed. Waiting for the Captain to continue." % fp_name
			else:
				suppressor_instructions.text = "Suppressor choice is set. Waiting for the Captain to continue."
		_:
			suppressor_instructions.text = ""


func _on_suppressor_confirm_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if suppressor_player_option.item_count == 0 or suppressor_player_option.selected < 0:
		return
	var chosen: int = int(suppressor_player_option.get_item_id(suppressor_player_option.selected))
	var local_id: int = multiplayer.get_unique_id()
	if Lobby.after_mission_suppressor_phase != 1:
		return
	if multiplayer.is_server() and local_id == Lobby.after_mission_lobby_envelope_winner_peer_id:
		Lobby.server_submit_after_mission_suppressor_first_pick_from_envelope_winner(chosen)
	elif not multiplayer.is_server():
		Lobby.request_after_mission_suppressor_first_pick.rpc_id(1, chosen)


func _on_suppressor_player_option_item_selected(_index: int) -> void:
	if suppressor_section.visible and suppressor_pick_row.visible:
		suppressor_confirm_button.disabled = suppressor_player_option.item_count == 0


func _no_confidence_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "No Confidence" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _populate_no_confidence_all_except(exclude_peer_id: int) -> void:
	no_confidence_player_option.clear()
	for peer_id in Lobby.get_full_game_ordered_peer_ids():
		var pid: int = int(peer_id)
		if pid == exclude_peer_id:
			continue
		var label: String = Lobby.get_lobby_player_display_name(pid)
		no_confidence_player_option.add_item(label, pid)


func _refresh_no_confidence_section() -> void:
	if not _no_confidence_section_should_show():
		no_confidence_section.visible = false
		return
	no_confidence_section.visible = true
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var phase: int = Lobby.after_mission_no_confidence_phase
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	no_confidence_pick_row.visible = false
	no_confidence_confirm_button.visible = true
	match phase:
		1:
			if local_id == env_w:
				no_confidence_instructions.text = "You are the Envelope Winner. Choose who will be First Pick, then Confirm."
				no_confidence_pick_row.visible = true
				_populate_no_confidence_all_except(local_id)
				no_confidence_confirm_button.disabled = no_confidence_player_option.item_count == 0
			else:
				var wn: String = Lobby.get_lobby_player_display_name(env_w)
				no_confidence_instructions.text = "Waiting for %s (Envelope Winner) to choose First Pick." % wn
		2:
			var fp: int = Lobby.after_mission_no_confidence_first_peer_id
			if fp != 0:
				var fp_name: String = Lobby.get_lobby_player_display_name(fp)
				no_confidence_instructions.text = "%s is First Pick. Waiting for the Captain to continue." % fp_name
			else:
				no_confidence_instructions.text = "First Pick is set. Waiting for the Captain to continue."
		_:
			no_confidence_instructions.text = ""


func _on_no_confidence_confirm_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if no_confidence_player_option.item_count == 0 or no_confidence_player_option.selected < 0:
		return
	var chosen: int = int(no_confidence_player_option.get_item_id(no_confidence_player_option.selected))
	var local_id: int = multiplayer.get_unique_id()
	if Lobby.after_mission_no_confidence_phase != 1:
		return
	if multiplayer.is_server() and local_id == Lobby.after_mission_lobby_envelope_winner_peer_id:
		Lobby.server_submit_after_mission_no_confidence_first_pick_from_envelope_winner(chosen)
	elif not multiplayer.is_server():
		Lobby.request_after_mission_no_confidence_first_pick.rpc_id(1, chosen)


func _on_no_confidence_player_option_item_selected(_index: int) -> void:
	if no_confidence_section.visible and no_confidence_pick_row.visible:
		no_confidence_confirm_button.disabled = no_confidence_player_option.item_count == 0


func _recount_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "Recount" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _refresh_recount_section() -> void:
	if not _recount_section_should_show():
		recount_section.visible = false
		return
	recount_section.visible = true
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	if local_id == env_w:
		var msg: String = Lobby.after_mission_recount_private_info_local.strip_edges()
		if msg.is_empty():
			recount_body.text = "You are the Envelope Winner. A private Recount instruction will appear here."
		else:
			recount_body.text = msg
	else:
		var wn: String = Lobby.get_lobby_player_display_name(env_w)
		recount_body.text = "Waiting for %s (Envelope Winner) to finish Recount." % wn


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
	blackmail_section.visible = true
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	if local_id == env_w:
		var msg: String = Lobby.after_mission_blackmail_private_info_local.strip_edges()
		if msg.is_empty():
			blackmail_body.text = "You are the Envelope Winner. A private Blackmail instruction will appear here."
		else:
			blackmail_body.text = msg
	else:
		var wn: String = Lobby.get_lobby_player_display_name(env_w)
		blackmail_body.text = "Waiting for %s (Envelope Winner) to finish Blackmail." % wn


func _mysterious_device_section_should_show() -> bool:
	return str(Lobby.after_mission_lobby_selected_item).strip_edges() == "Mysterious Device" and Lobby.after_mission_lobby_envelope_winner_peer_id != 0


func _populate_mysterious_device_player_option(exclude_peer_id: int) -> void:
	mysterious_device_player_option.clear()
	for peer_id in Lobby.get_full_game_ordered_peer_ids():
		var pid: int = int(peer_id)
		if pid == exclude_peer_id:
			continue
		var label: String = Lobby.get_lobby_player_display_name(pid)
		mysterious_device_player_option.add_item(label, pid)


func _refresh_mysterious_device_section() -> void:
	if not _mysterious_device_section_should_show():
		mysterious_device_section.visible = false
		return
	mysterious_device_section.visible = true
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var phase: int = Lobby.after_mission_mysterious_device_phase
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	var fp: int = Lobby.after_mission_mysterious_device_first_peer_id
	var od: int = Lobby.after_mission_mysterious_device_outcome_dir
	mysterious_device_pick_row.visible = false
	mysterious_device_direction_row.visible = false
	mysterious_device_confirm_button.visible = true
	mysterious_device_body.visible = true
	if local_id == env_w:
		var priv: String = Lobby.after_mission_mysterious_device_private_info_local.strip_edges()
		if priv.is_empty():
			mysterious_device_body.text = "You are the Envelope Winner. A private Mysterious Device instruction will appear here."
		else:
			mysterious_device_body.text = priv
	else:
		var wn: String = Lobby.get_lobby_player_display_name(env_w)
		mysterious_device_body.text = "Waiting for %s (Envelope Winner) to finish Mysterious Device." % wn
	match phase:
		1:
			if local_id == env_w:
				mysterious_device_instructions.text = "Choose another player as First Pick, then Confirm."
				mysterious_device_pick_row.visible = true
				_populate_mysterious_device_player_option(local_id)
				mysterious_device_confirm_button.disabled = mysterious_device_player_option.item_count == 0
			else:
				var wn2: String = Lobby.get_lobby_player_display_name(env_w)
				mysterious_device_instructions.text = "Waiting for %s (Envelope Winner) to choose First Pick." % wn2
		2:
			var fpn: String = Lobby.get_lobby_player_display_name(fp)
			if local_id == env_w:
				mysterious_device_instructions.text = (
					"First Pick is %s. Choose whether to increase or decrease their movement speed by 15%% for the rest of this full game."
					% fpn
				)
				mysterious_device_direction_row.visible = true
			else:
				mysterious_device_instructions.text = "Waiting for %s to choose increase or decrease for %s." % [
					Lobby.get_lobby_player_display_name(env_w),
					fpn,
				]
		3:
			var dir_word: String = "increased" if od == 1 else "decreased"
			if fp != 0:
				var fpn3: String = Lobby.get_lobby_player_display_name(fp)
				mysterious_device_instructions.text = (
					"Mysterious Device: %s's movement speed was %s by 15%% for the rest of this full game."
					% [fpn3, dir_word]
				)
			else:
				mysterious_device_instructions.text = "Mysterious Device is complete. Waiting for the Captain to continue."
		_:
			mysterious_device_instructions.text = ""


func _on_mysterious_device_confirm_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if mysterious_device_player_option.item_count == 0 or mysterious_device_player_option.selected < 0:
		return
	var chosen: int = int(mysterious_device_player_option.get_item_id(mysterious_device_player_option.selected))
	var local_id: int = multiplayer.get_unique_id()
	if Lobby.after_mission_mysterious_device_phase != 1:
		return
	if multiplayer.is_server() and local_id == Lobby.after_mission_lobby_envelope_winner_peer_id:
		Lobby.server_submit_after_mission_mysterious_device_first_pick_from_envelope_winner(chosen)
	elif not multiplayer.is_server():
		Lobby.request_after_mission_mysterious_device_first_pick.rpc_id(1, chosen)


func _on_mysterious_device_player_option_item_selected(_index: int) -> void:
	if mysterious_device_section.visible and mysterious_device_pick_row.visible:
		mysterious_device_confirm_button.disabled = mysterious_device_player_option.item_count == 0


func _on_mysterious_device_increase_pressed() -> void:
	_submit_mysterious_device_direction(true)


func _on_mysterious_device_decrease_pressed() -> void:
	_submit_mysterious_device_direction(false)


func _submit_mysterious_device_direction(is_increase: bool) -> void:
	if not _has_multiplayer_peer():
		return
	var local_id: int = multiplayer.get_unique_id()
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


func _populate_cloak_player_option(exclude_peer_id: int) -> void:
	cloak_player_option.clear()
	for peer_id in Lobby.get_full_game_ordered_peer_ids():
		var pid: int = int(peer_id)
		if pid == exclude_peer_id:
			continue
		var label: String = Lobby.get_lobby_player_display_name(pid)
		cloak_player_option.add_item(label, pid)


func _refresh_cloak_section() -> void:
	if not _cloak_section_should_show():
		cloak_section.visible = false
		return
	cloak_section.visible = true
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var phase: int = Lobby.after_mission_cloak_phase
	var env_w: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	var fp: int = Lobby.after_mission_cloak_first_peer_id
	cloak_pick_row.visible = false
	cloak_confirm_button.visible = true
	cloak_body.visible = true
	if local_id == env_w:
		var priv: String = Lobby.after_mission_cloak_private_info_local.strip_edges()
		if priv.is_empty():
			cloak_body.text = "You are the Envelope Winner. A private Cloak instruction will appear here."
		else:
			cloak_body.text = priv
	else:
		var wn: String = Lobby.get_lobby_player_display_name(env_w)
		cloak_body.text = "Waiting for %s (Envelope Winner) to finish Cloak." % wn
	match phase:
		1:
			if local_id == env_w:
				cloak_instructions.text = "Choose another player to receive the Cloak, then Confirm."
				cloak_pick_row.visible = true
				_populate_cloak_player_option(local_id)
				cloak_confirm_button.disabled = cloak_player_option.item_count == 0
			else:
				var wn2: String = Lobby.get_lobby_player_display_name(env_w)
				cloak_instructions.text = "Waiting for %s (Envelope Winner) to assign the Cloak." % wn2
		2:
			if fp != 0:
				var fpn: String = Lobby.get_lobby_player_display_name(fp)
				cloak_instructions.text = "%s has the Cloak. Waiting for the Captain to continue." % fpn
			else:
				cloak_instructions.text = "Cloak assignment is complete. Waiting for the Captain to continue."
		_:
			cloak_instructions.text = ""


func _on_cloak_confirm_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if cloak_player_option.item_count == 0 or cloak_player_option.selected < 0:
		return
	var chosen: int = int(cloak_player_option.get_item_id(cloak_player_option.selected))
	var local_id: int = multiplayer.get_unique_id()
	if Lobby.after_mission_cloak_phase != 1:
		return
	if multiplayer.is_server() and local_id == Lobby.after_mission_lobby_envelope_winner_peer_id:
		Lobby.server_submit_after_mission_cloak_first_pick_from_envelope_winner(chosen)
	elif not multiplayer.is_server():
		Lobby.request_after_mission_cloak_first_pick.rpc_id(1, chosen)


func _on_cloak_player_option_item_selected(_index: int) -> void:
	if cloak_section.visible and cloak_pick_row.visible:
		cloak_confirm_button.disabled = cloak_player_option.item_count == 0


func _maybe_request_envelope_snapshot_if_missing() -> void:
	if not _has_multiplayer_peer() or multiplayer.is_server():
		return
	if Lobby.after_mission_lobby_envelope_effective_by_peer.is_empty():
		Lobby.request_after_mission_envelope_lobby_snapshot.rpc_id(1)


func _refresh_ui() -> void:
	title_label.text = "After Mission"
	mission_label.text = "Upcoming mission: %d" % Lobby.selected_mission
	mission_record_label.text = "Missions Passed: %d | Failed: %d" % [Lobby.missions_passed_count, Lobby.missions_failed_count]
	players_label.text = "Players:"
	var captain_name: String = "Unassigned"
	if Lobby.captain_peer_id != 0 and Lobby.players.has(Lobby.captain_peer_id):
		var captain_info: Dictionary = Lobby.players[Lobby.captain_peer_id] if Lobby.players[Lobby.captain_peer_id] is Dictionary else {}
		captain_name = str(captain_info.get("name", "")).strip_edges()
		if captain_name.is_empty():
			captain_name = "Player %d" % Lobby.captain_peer_id
	captain_label.text = "Captain: %s" % captain_name
	player_list.clear()
	var peer_ids := Lobby.get_full_game_ordered_peer_ids()
	for peer_id in peer_ids:
		var info: Dictionary = Lobby.players[peer_id] if Lobby.players[peer_id] is Dictionary else {}
		var name_str: String = str(info.get("name", "Player")).strip_edges()
		if name_str.is_empty():
			name_str = "Player %d" % int(peer_id)
		var text := "Player %d: %s" % [int(peer_id), name_str]
		if int(peer_id) == 1:
			text += " (Host)"
		if Lobby.is_captain_peer(int(peer_id)):
			text += " (Captain)"
		text += " (Active State: %s)" % Lobby.get_full_game_mission_state_for_peer(int(peer_id))
		player_list.add_item(text)
	_refresh_envelope_mission_section()
	_refresh_after_mission_items()
	_refresh_lab_test_section()
	_refresh_interrogation_section()
	_refresh_confide_section()
	_refresh_suppressor_section()
	_refresh_no_confidence_section()
	_refresh_recount_section()
	_refresh_blackmail_section()
	_refresh_mysterious_device_section()
	_refresh_cloak_section()
	var local_id: int = multiplayer.get_unique_id() if _has_multiplayer_peer() else 0
	var local_is_captain: bool = Lobby.is_captain_peer(local_id)
	acknowledge_button.visible = local_is_captain
	var can_continue: bool = Lobby.after_mission_lobby_captain_can_continue()
	acknowledge_button.disabled = local_is_captain and not can_continue
	if local_is_captain:
		if can_continue:
			status_label.text = "Continue to the round lobby when ready."
		else:
			status_label.text = "Resolve the open items above before continuing."
	else:
		status_label.text = "Waiting for the Captain to continue."


func _refresh_envelope_mission_section() -> void:
	var eff: Dictionary = Lobby.after_mission_lobby_envelope_effective_by_peer
	var has_data: bool = not eff.is_empty()
	envelope_mission_title.visible = has_data
	envelope_mission_body.visible = has_data
	envelope_winner_line.visible = false
	if not has_data:
		return
	var lines: Array[String] = []
	for peer_id in Lobby.get_full_game_ordered_peer_ids():
		var pid: int = int(peer_id)
		if not eff.has(pid):
			continue
		var nm: String = Lobby.get_lobby_player_display_name(pid)
		lines.append("%s: %d" % [nm, int(eff[pid])])
	envelope_mission_body.text = "\n".join(lines)
	var winner_id: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	if winner_id != 0:
		envelope_winner_line.visible = true
		var nm: String = Lobby.get_lobby_player_display_name(int(winner_id))
		envelope_winner_line.text = "Envelope Winner: %s" % nm


func _refresh_after_mission_items() -> void:
	var n: int = Lobby.players.size()
	var show_items: bool = n >= 5 and n <= 10
	after_mission_items_title.visible = show_items
	after_mission_selected_label.visible = show_items
	after_mission_instructions_label.visible = show_items
	after_mission_pool_title.visible = show_items
	after_mission_items_body.visible = show_items
	if not show_items:
		return
	var selected: String = str(Lobby.after_mission_lobby_selected_item).strip_edges()
	if selected.is_empty():
		after_mission_items_title.text = "Events"
		after_mission_selected_label.text = ""
		after_mission_instructions_label.text = "No event was selected for this visit."
		after_mission_pool_title.visible = false
		after_mission_items_body.text = ""
		return
	after_mission_items_title.text = "Tonight's event"
	after_mission_selected_label.text = "► %s ◄" % selected
	var overview: String = Lobby.get_after_mission_selected_item_overview_text()
	after_mission_instructions_label.text = overview
	after_mission_instructions_label.visible = not overview.is_empty()
	var pool: PackedStringArray = Lobby.get_after_mission_item_pool_for_player_count(n)
	if pool.is_empty():
		after_mission_pool_title.visible = false
		after_mission_items_body.text = ""
	else:
		after_mission_pool_title.visible = true
		var lines: Array[String] = []
		for item_name in pool:
			lines.append("  %s" % item_name)
		after_mission_items_body.text = "\n".join(lines)


func _on_acknowledge_pressed() -> void:
	if not _has_multiplayer_peer():
		return
	if Lobby.is_captain_peer(multiplayer.get_unique_id()) and not Lobby.after_mission_lobby_captain_can_continue():
		return
	var wid: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	if multiplayer.is_server():
		if Lobby.is_captain_peer(multiplayer.get_unique_id()):
			if not Lobby.after_mission_lobby_captain_can_continue():
				return
			Lobby.rpc_finalize_after_mission_envelope_lobby.rpc(wid)
			Lobby.load_game.rpc("res://full_game_lobby.tscn")
		return
	request_continue_from_after_mission_lobby.rpc_id(1)


@rpc("any_peer", "reliable")
func request_continue_from_after_mission_lobby() -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if not Lobby.is_captain_peer(sender_id):
		return
	if not Lobby.after_mission_lobby_captain_can_continue():
		return
	var wid: int = Lobby.after_mission_lobby_envelope_winner_peer_id
	Lobby.rpc_finalize_after_mission_envelope_lobby.rpc(wid)
	Lobby.load_game.rpc("res://full_game_lobby.tscn")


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


func _has_multiplayer_peer() -> bool:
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
