extends Control
class_name FullGamePlayerOrderRing

signal duty_assignment_pressed(peer_id: int)
signal player_order_reordered(from_index: int, to_index: int)

const PLAYER_ORDER_BUBBLE := preload("res://full_game_player_order_bubble.gd")
const VIEW_DIAL := preload("res://full_game_player_order_ring_dial.gd")
const FONT_SCALE := 1.33
const BUBBLE_LABEL_HEIGHT := 24.0 * FONT_SCALE
const RING_MARGIN := 16.0
const VOTE_LABEL_NONE := ""
const VOTE_LABEL_VOTED := "voted"
const VOTE_LABEL_CHOICE := "choice"
const COMPACT_BUBBLE_LABEL_FONT_MULT := 0.65
const COMPACT_BUBBLE_LABEL_FONT_MULT_HIGH_COUNT := 0.58
const ROUND_LOBBY_DIAL_SIZE_MULT := 1.45
const RING_RADIUS_PER_PLAYER := 18.0
const RING_RADIUS_BASE := 10.0
const RING_RADIUS_MIN := 50.0
const DIAL_SIZE := 56.0
const BUBBLE_VISUAL_HALF_EXTENT := 40.0
const VIEW_DIAL_RING_RADIUS_BY_COUNT := {
	1: 98.0,
	2: 114.0,
	3: 122.0,
	4: 130.0,
	5: 124.0,
	6: 126.0,
	7: 134.0,
	8: 142.0,
	9: 152.0,
	10: 162.0,
}
const VIEW_DIAL_BUBBLE_MULT_BY_COUNT := {
	1: 1.0,
	2: 1.12,
	3: 1.16,
	4: 1.20,
	5: 1.20,
	6: 1.14,
	7: 1.10,
	8: 1.06,
	9: 1.02,
	10: 0.98,
}
const VIEW_DIAL_GAP_BY_COUNT := {
	1: 12.0,
	2: 11.0,
	3: 10.0,
	4: 14.0,
	5: 10.0,
	6: 11.0,
	7: 12.0,
	8: 13.0,
	9: 14.0,
	10: 14.0,
}
const VIEW_DIAL_RING_RADIUS_EXTRA := 24.0
const VIEW_DIAL_GAP_EXTRA := 16.0
const RING_LABEL_OUTER_GAP := 10.0

var _show_duty_stars: bool = false
var _duty_editable: bool = false
var _order_editable: bool = false
var _vote_label_mode: String = VOTE_LABEL_NONE
var _show_view_dial: bool = false
var _show_briefcase_carrier_label: bool = true
var _envelope_counts_by_peer: Dictionary = {}
var _view_rotation_offset: float = 0.0
var _peer_ids: Array = []
var _ring_center: Vector2 = Vector2.ZERO
var _ring_radius: float = 0.0
var _bubble_by_peer: Dictionary = {}
var _bubbles_layer: Control = null
var _view_dial: Control = null
var _drag_bubble: Control = null
var _drag_from_index: int = -1
var _drag_preview_to_index: int = -1
var _drag_home_position: Vector2 = Vector2.ZERO


func _ready() -> void:
	_bubbles_layer = Control.new()
	_bubbles_layer.name = "BubblesLayer"
	_bubbles_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bubbles_layer)


func refresh(
	show_duty_stars: bool = false,
	duty_editable: bool = false,
	order_editable: bool = false,
	vote_label_mode: String = VOTE_LABEL_NONE,
	show_view_dial: bool = false,
	envelope_counts_by_peer: Dictionary = {},
	show_briefcase_carrier_label: bool = true
) -> void:
	if _drag_bubble != null:
		_cancel_order_drag()
	_show_duty_stars = show_duty_stars
	_duty_editable = duty_editable
	_order_editable = order_editable
	_vote_label_mode = vote_label_mode
	_show_view_dial = show_view_dial
	_show_briefcase_carrier_label = show_briefcase_carrier_label
	_envelope_counts_by_peer = envelope_counts_by_peer.duplicate()
	_view_rotation_offset = Lobby.local_player_order_ring_view_rotation
	if not _show_view_dial and Lobby.should_show_party_host_ring():
		_show_view_dial = true
	if _bubbles_layer == null:
		_ready()
	for child in _bubbles_layer.get_children():
		child.queue_free()
	_bubble_by_peer.clear()
	_peer_ids = Lobby.get_full_game_ordered_peer_ids()
	var count: int = _peer_ids.size()
	if count == 0:
		custom_minimum_size = Vector2(220.0, 220.0)
		_ensure_view_dial()
		return
	var bubble_mult: float = _round_lobby_bubble_mult(count)
	_ring_radius = _compute_ring_radius(count, bubble_mult)
	var label_height: float = BUBBLE_LABEL_HEIGHT * _bubble_label_font_mult(count)
	var envelope_line_h: float = 0.0
	if not _envelope_counts_by_peer.is_empty():
		envelope_line_h = 16.0 * FONT_SCALE * _bubble_label_font_mult(count)
	var label_block_h: float = label_height + envelope_line_h + RING_LABEL_OUTER_GAP
	var bubble_outer_r: float = BUBBLE_VISUAL_HALF_EXTENT * bubble_mult + label_block_h
	if _show_view_dial:
		bubble_outer_r += 8.0
	var half_extent: float = _ring_radius + bubble_outer_r
	custom_minimum_size = Vector2(half_extent * 2.0 + RING_MARGIN, half_extent * 2.0 + RING_MARGIN)
	size = custom_minimum_size
	_ring_center = custom_minimum_size * 0.5
	for i in count:
		var pid: int = int(_peer_ids[i])
		var bubble: Button = PLAYER_ORDER_BUBBLE.new()
		var is_active: bool = (
			Lobby.get_full_game_mission_state_for_peer(pid) == Lobby.FULL_GAME_MISSION_STATE_MISSION
		)
		var envelope_count: int = -1
		if not _envelope_counts_by_peer.is_empty():
			envelope_count = int(_envelope_counts_by_peer.get(pid, _envelope_counts_by_peer.get(str(pid), 0)))
		bubble.setup(
			pid,
			Lobby.get_lobby_player_display_name(pid),
			is_active,
			show_duty_stars,
			duty_editable,
			order_editable,
			i,
			_vote_status_line_for_peer(pid),
			_bubble_label_font_mult(count),
			bubble_mult,
			envelope_count
		)
		bubble.duty_pressed.connect(_on_bubble_duty_pressed)
		if order_editable:
			bubble.order_drag_started.connect(_on_bubble_order_drag_started)
			bubble.order_drag_moved.connect(_on_bubble_order_drag_moved)
			bubble.order_drag_ended.connect(_on_bubble_order_drag_ended)
		_bubbles_layer.add_child(bubble)
		_bubble_by_peer[pid] = bubble
	_apply_bubble_layout()
	_ensure_view_dial()


func _bubble_label_font_mult(count: int) -> float:
	if not _show_view_dial:
		return 1.0
	if count >= 9:
		return COMPACT_BUBBLE_LABEL_FONT_MULT_HIGH_COUNT
	return COMPACT_BUBBLE_LABEL_FONT_MULT


func _round_lobby_bubble_mult(count: int) -> float:
	if not _show_view_dial:
		return 1.0
	return float(VIEW_DIAL_BUBBLE_MULT_BY_COUNT.get(count, _interpolate_count_table(VIEW_DIAL_BUBBLE_MULT_BY_COUNT, count)))


func _round_lobby_dial_mult() -> float:
	return ROUND_LOBBY_DIAL_SIZE_MULT if _show_view_dial else 1.0


func _dial_to_bubble_gap_for_count(count: int) -> float:
	if not _show_view_dial:
		return 0.0
	return float(VIEW_DIAL_GAP_BY_COUNT.get(count, _interpolate_count_table(VIEW_DIAL_GAP_BY_COUNT, count))) + VIEW_DIAL_GAP_EXTRA


func _target_view_dial_ring_radius(count: int) -> float:
	var base: float
	if VIEW_DIAL_RING_RADIUS_BY_COUNT.has(count):
		base = float(VIEW_DIAL_RING_RADIUS_BY_COUNT[count])
	else:
		base = _interpolate_count_table(VIEW_DIAL_RING_RADIUS_BY_COUNT, count)
	return base + VIEW_DIAL_RING_RADIUS_EXTRA


func _interpolate_count_table(table: Dictionary, count: int) -> float:
	var keys: Array = table.keys()
	keys.sort()
	if keys.is_empty():
		return 1.0
	if count <= int(keys[0]):
		return float(table[keys[0]])
	if count >= int(keys[keys.size() - 1]):
		return float(table[keys[keys.size() - 1]])
	for i in range(keys.size() - 1):
		var lo: int = int(keys[i])
		var hi: int = int(keys[i + 1])
		if count >= lo and count <= hi:
			var t := float(count - lo) / float(hi - lo)
			return lerpf(float(table[lo]), float(table[hi]), t)
	return float(table[keys[keys.size() - 1]])


func _compute_ring_radius(count: int, bubble_mult: float) -> float:
	if count <= 0:
		return 0.0
	var bubble_span := (64.0 + 18.0) * bubble_mult
	var min_spacing_r := 0.0
	if count > 1:
		var angle_step := TAU / float(count)
		min_spacing_r = bubble_span / (2.0 * sin(angle_step * 0.5))
	var radius := maxf(RING_RADIUS_MIN, RING_RADIUS_PER_PLAYER * float(count) + RING_RADIUS_BASE)
	if _show_view_dial:
		radius = _target_view_dial_ring_radius(count)
		var dial_outer_r := (DIAL_SIZE * _round_lobby_dial_mult()) * 0.5
		var bubble_body_r := 42.0 * bubble_mult
		var min_from_dial := dial_outer_r + _dial_to_bubble_gap_for_count(count) + bubble_body_r
		radius = maxf(maxf(radius, min_from_dial), min_spacing_r)
	else:
		radius = maxf(radius, min_spacing_r)
	return radius


func _vote_status_line_for_peer(peer_id: int) -> String:
	if _show_briefcase_carrier_label and Lobby.selected_mission_uses_briefcase():
		var carrier_id: int = int(Lobby.briefcase_carrier_peer_id)
		if carrier_id != 0 and int(peer_id) == carrier_id:
			return "CARRIER"
	match _vote_label_mode:
		VOTE_LABEL_VOTED:
			if Lobby.is_full_game_vote_disabled(peer_id):
				return "NO VOTE"
			return "VOTED" if Lobby.is_full_game_vote_submitted(peer_id) else ""
		VOTE_LABEL_CHOICE:
			if not Lobby.is_full_game_vote_submitted(peer_id):
				return ""
			return Lobby.get_full_game_vote_choice_ui(Lobby.get_full_game_vote_choice(peer_id)).to_upper()
		_:
			return ""


func _slot_position_for_index(index: int) -> Vector2:
	var count: int = _peer_ids.size()
	if count == 0:
		return _ring_center
	var angle: float = -PI * 0.5 + float(index) * TAU / float(count) + _view_rotation_offset
	return _ring_center + Vector2(cos(angle), sin(angle)) * _ring_radius


func _apply_bubble_layout() -> void:
	for i in _peer_ids.size():
		var pid: int = int(_peer_ids[i])
		var bubble: Control = _bubble_by_peer.get(pid) as Control
		if bubble == null or bubble == _drag_bubble:
			continue
		var slot: Vector2 = _slot_position_for_index(i)
		bubble.position = slot - bubble.size * 0.5


func apply_layout_box(layout_size: Vector2) -> void:
	custom_minimum_size = layout_size
	size = layout_size
	scale = Vector2.ONE
	pivot_offset = Vector2.ZERO
	_ring_center = layout_size * 0.5
	_apply_bubble_layout()
	_ensure_view_dial()


func _ensure_view_dial() -> void:
	if not _show_view_dial or _peer_ids.is_empty():
		if _view_dial != null:
			_view_dial.visible = false
		return
	if _view_dial == null:
		_view_dial = VIEW_DIAL.new()
		_view_dial.name = "ViewDial"
		if _view_dial.has_signal("rotation_delta"):
			_view_dial.rotation_delta.connect(_on_view_dial_rotation_delta)
		add_child(_view_dial)
		_view_dial.z_index = 20
	_view_dial.visible = true
	if _view_dial.has_method("apply_display_scale"):
		_view_dial.apply_display_scale(_round_lobby_dial_mult())
	_view_dial.position = _ring_center - _view_dial.size * 0.5
	if _view_dial.has_method("set_knob_angle"):
		_view_dial.set_knob_angle(_view_rotation_offset - PI * 0.5)


func _on_view_dial_rotation_delta(delta: float) -> void:
	_view_rotation_offset += delta
	Lobby.local_player_order_ring_view_rotation = _view_rotation_offset
	_apply_bubble_layout()
	if _drag_bubble != null and _drag_from_index >= 0:
		_apply_preview_layout(_drag_from_index, _drag_preview_to_index)
	if _view_dial != null and _view_dial.has_method("set_knob_angle"):
		_view_dial.set_knob_angle(_view_rotation_offset - PI * 0.5)


func _slot_index_for_global_pos(global_pos: Vector2) -> int:
	var count: int = _peer_ids.size()
	if count == 0:
		return 0
	var local_pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * global_pos
	var offset: Vector2 = local_pos - _ring_center
	if offset.length_squared() < 1.0:
		return _drag_from_index if _drag_from_index >= 0 else 0
	var angle: float = atan2(offset.y, offset.x)
	var rel: float = angle + PI * 0.5 - _view_rotation_offset
	rel = fposmod(rel, TAU)
	return int(round(rel / TAU * float(count))) % count


func _preview_peer_order(from_index: int, to_index: int) -> Array:
	var preview: Array = _peer_ids.duplicate()
	if from_index < 0 or from_index >= preview.size() or to_index < 0 or to_index >= preview.size():
		return preview
	if from_index == to_index:
		return preview
	var moved_peer: Variant = preview[from_index]
	preview.remove_at(from_index)
	preview.insert(to_index, moved_peer)
	return preview


func _apply_preview_layout(from_index: int, to_index: int) -> void:
	var preview: Array = _preview_peer_order(from_index, to_index)
	for i in preview.size():
		var pid: int = int(preview[i])
		var bubble: Control = _bubble_by_peer.get(pid) as Control
		if bubble == null or bubble == _drag_bubble:
			continue
		var slot: Vector2 = _slot_position_for_index(i)
		bubble.position = slot - bubble.size * 0.5


func _on_bubble_order_drag_started(peer_id: int, slot_index: int) -> void:
	var bubble: Control = _bubble_by_peer.get(peer_id) as Control
	if bubble == null:
		return
	_drag_bubble = bubble
	_drag_from_index = slot_index
	_drag_preview_to_index = slot_index
	_drag_home_position = bubble.position
	bubble.z_index = 10


func _on_bubble_order_drag_moved(_peer_id: int, global_position: Vector2) -> void:
	if _drag_bubble == null:
		return
	_drag_bubble.global_position = global_position - _drag_bubble.size * 0.5
	_drag_preview_to_index = _slot_index_for_global_pos(global_position)
	_apply_preview_layout(_drag_from_index, _drag_preview_to_index)


func _on_bubble_order_drag_ended(_peer_id: int, _slot_index: int) -> void:
	if _drag_bubble == null:
		return
	var from_index: int = _drag_from_index
	var to_index: int = _drag_preview_to_index
	_cancel_order_drag()
	if from_index >= 0 and to_index >= 0 and from_index != to_index:
		player_order_reordered.emit(from_index, to_index)
	else:
		refresh(
			_show_duty_stars,
			_duty_editable,
			_order_editable,
			_vote_label_mode,
			_show_view_dial,
			_envelope_counts_by_peer
		)


func _cancel_order_drag() -> void:
	if _drag_bubble != null:
		_drag_bubble.z_index = 0
		_drag_bubble.position = _drag_home_position
	_drag_bubble = null
	_drag_from_index = -1
	_drag_preview_to_index = -1
	_drag_home_position = Vector2.ZERO


func _on_bubble_duty_pressed(peer_id: int) -> void:
	duty_assignment_pressed.emit(peer_id)
