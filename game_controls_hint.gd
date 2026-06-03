class_name GameControlsHint
extends RefCounted

## Builds in-level control help from the InputMap and current mission / role.


static func _labels_has(labels: PackedStringArray, value: String) -> bool:
	for label in labels:
		if label == value:
			return true
	return false


static func action_key_label(action: String) -> String:
	if not InputMap.has_action(action):
		return action
	var labels: PackedStringArray = PackedStringArray()
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			var key_ev := ev as InputEventKey
			var code := key_ev.physical_keycode if key_ev.physical_keycode != 0 else key_ev.keycode
			if code == 0:
				continue
			var label := OS.get_keycode_string(code)
			if label.is_empty():
				label = "Key %d" % code
			if not _labels_has(labels, label):
				labels.append(label)
	if labels.is_empty():
		return action
	return "/".join(labels)


static func lines_for_player(game: Node, peer_id: int) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if game == null or peer_id == 0:
		return out
	var sidescroll := false
	var manhole_mission := false
	var briefcase_mission := false
	if game.has_method("_local_player_views_sidescroll"):
		sidescroll = bool(game.call("_local_player_views_sidescroll"))
	elif game.has_method("_is_mission_sidescroll"):
		sidescroll = bool(game.call("_is_mission_sidescroll"))
	if game.has_method("_uses_manhole_sidescroll"):
		manhole_mission = bool(game.call("_uses_manhole_sidescroll"))
	briefcase_mission = Lobby.selected_mission_uses_briefcase()
	var move_keys: PackedStringArray = PackedStringArray()
	for action in ["move_up", "move_down", "move_left", "move_right"]:
		var part := action_key_label(action)
		if not part.is_empty() and not _labels_has(move_keys, part):
			move_keys.append(part)
	if not move_keys.is_empty():
		out.append("%s - Move" % "/".join(move_keys))

	if sidescroll:
		out.append("%s - Jump" % action_key_label("jump"))
		out.append("%s - Climb ladders" % action_key_label("move_up"))
	else:
		out.append("%s - Sprint" % action_key_label("sprint"))

	if manhole_mission:
		out.append("%s - Manhole portal" % action_key_label("manhole_portal_use"))

	if briefcase_mission and not sidescroll:
		out.append("%s - Drop briefcase" % action_key_label("transfer_briefcase"))

	out.append("%s - Cloak: remove strike" % action_key_label("cloak_reduce_strike"))

	var player: Node = game.get_node_or_null("Players/%d" % peer_id)
	var is_hybrid := false
	if player != null:
		if player.get("origin_state") != null:
			is_hybrid = int(player.get("origin_state")) != 0
		else:
			var info: Variant = Lobby.players.get(peer_id, null)
			if info is Dictionary:
				is_hybrid = str((info as Dictionary).get("role", "")).to_lower().find("hybrid") != -1

	if is_hybrid and game.has_method("can_peer_activate_hunters"):
		if bool(game.call("can_peer_activate_hunters", peer_id)):
			out.append("%s - Activate hunters" % action_key_label("activate_hunters"))

	if is_hybrid:
		var hybrid_active := true
		if player != null and player.get("duty_state") != null:
			hybrid_active = int(player.get("duty_state")) != 1
		elif not Lobby.single_mission_mode:
			hybrid_active = (
				Lobby.get_full_game_mission_state_for_peer(peer_id)
				!= Lobby.FULL_GAME_MISSION_STATE_SUPPORT
			)
		else:
			var info2: Variant = Lobby.players.get(peer_id, null)
			if info2 is Dictionary:
				var role_name: String = str((info2 as Dictionary).get("role", "")).to_lower()
				hybrid_active = role_name.find("hybrid") != -1 and role_name.find("support") == -1
		if hybrid_active:
			out.append("%s - Swivel nearby guard" % action_key_label("trigger_guard_swivel"))

	return out
