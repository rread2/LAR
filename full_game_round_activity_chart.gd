extends MarginContainer

const FONT_SCALE := 1.33
const _ROUND_COL_W := 52.0 * FONT_SCALE
const _NAME_COL_W := 168.0 * FONT_SCALE
const _ROW_H := 26.0 * FONT_SCALE

@onready var _grid: GridContainer = $VBox/Scroll/Grid


func _ready() -> void:
	Lobby.full_game_round_activity_history_updated.connect(_refresh)
	Lobby.lobby_players_updated.connect(_refresh)
	Lobby.full_game_player_order_updated.connect(_refresh)
	Lobby.game_mode_updated.connect(_refresh)
	call_deferred("_refresh")


func _refresh(_unused: Variant = null) -> void:
	while _grid.get_child_count() > 0:
		_grid.get_child(0).free()
	if Lobby.single_mission_mode or Lobby.full_game_round_activity_history.is_empty():
		visible = false
		return
	visible = true
	var history: Array = Lobby.full_game_round_activity_history
	var peer_ids: Array = Lobby.get_full_game_ordered_peer_ids()
	var n_rounds: int = history.size()
	var n_players: int = peer_ids.size()
	_grid.columns = n_rounds + 1
	_grid.custom_minimum_size = Vector2(
		_NAME_COL_W + float(n_rounds) * _ROUND_COL_W,
		_ROW_H * float(n_players + 1)
	)
	_add_grid_label("", HORIZONTAL_ALIGNMENT_LEFT, _NAME_COL_W)
	for r in range(n_rounds):
		_add_grid_label("%d" % (r + 1), HORIZONTAL_ALIGNMENT_CENTER, _ROUND_COL_W)
	for row in range(n_players):
		var pid: int = int(peer_ids[row])
		var name_lbl := _add_grid_label(
			Lobby.get_lobby_player_display_name(pid),
			HORIZONTAL_ALIGNMENT_LEFT,
			_NAME_COL_W
		)
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		for c in range(n_rounds):
			var sym := ""
			var entry: Variant = history[c]
			if entry is Dictionary:
				var passed: bool = bool(entry.get("passed", false))
				var actives: Variant = entry.get("active_peer_ids", [])
				var is_active := false
				if actives is Array:
					for ap in actives:
						if int(ap) == pid:
							is_active = true
							break
				if is_active:
					sym = "✓" if passed else "✗"
			_add_grid_label(sym, HORIZONTAL_ALIGNMENT_CENTER, _ROUND_COL_W)


func _add_grid_label(text: String, align: HorizontalAlignment, min_w: float) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = align
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.custom_minimum_size = Vector2(min_w, _ROW_H)
	LobbyUiStyle.stamp_label(lbl)
	lbl.set_meta(LobbyUiStyle.META_FONT_APPLIED, true)
	_grid.add_child(lbl)
	return lbl
