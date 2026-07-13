extends MarginContainer

const DISPLAY_ROUND_COUNT := 5
const _NAME_COL_PAD := 6.0
const _NAME_COL_MIN := 28.0
const _FONT_SIZE_BASE := 14

@onready var _hint: Label = $VBox/HintLabel
@onready var _scroll: ScrollContainer = $VBox/Scroll
@onready var _grid: GridContainer = $VBox/Scroll/Grid

var _font_size: int = _FONT_SIZE_BASE
var _round_col_w: float = 24.0
var _row_h: float = 19.0


func _ready() -> void:
	add_theme_constant_override("margin_left", 0)
	add_theme_constant_override("margin_top", 16)
	add_theme_constant_override("margin_right", 0)
	add_theme_constant_override("margin_bottom", 2)
	var vbox := get_node_or_null("VBox") as VBoxContainer
	if vbox != null:
		vbox.add_theme_constant_override("separation", 10)
		vbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_grid.add_theme_constant_override("h_separation", 2)
	_grid.add_theme_constant_override("v_separation", 1)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	Lobby.full_game_round_activity_history_updated.connect(_refresh)
	Lobby.lobby_players_updated.connect(_refresh)
	Lobby.full_game_player_order_updated.connect(_refresh)
	Lobby.game_mode_updated.connect(_refresh)
	call_deferred("_refresh")


func apply_column_layout(max_w: float, label_font: int = 0, viewport_h: float = 0.0) -> void:
	if label_font > 0:
		_font_size = label_font
		var scale := float(_font_size) / float(_FONT_SIZE_BASE)
		_round_col_w = maxf(22.0, 24.0 * scale)
		_row_h = maxf(17.0, 19.0 * scale)
	if viewport_h > 1.0:
		add_theme_constant_override("margin_top", int(clampf(viewport_h * 0.022, 12.0, 24.0)))
		var vbox := get_node_or_null("VBox") as VBoxContainer
		if vbox != null:
			vbox.add_theme_constant_override("separation", int(clampf(viewport_h * 0.012, 8.0, 16.0)))
	_refresh()
	if not visible or _scroll == null or _grid == null:
		return
	var grid_size := _grid.custom_minimum_size
	var fit_w := minf(grid_size.x, maxf(1.0, max_w * 0.98))
	_scroll.custom_minimum_size = Vector2(fit_w, grid_size.y)
	_scroll.size = _scroll.custom_minimum_size


func _refresh(_unused: Variant = null) -> void:
	while _grid.get_child_count() > 0:
		_grid.get_child(0).free()
	if Lobby.is_single_mission_like():
		visible = false
		return
	visible = true
	if _hint != null:
		_hint.text = "Round History"
		_style_hint_label(_hint)
	var history: Array = Lobby.full_game_round_activity_history
	var peer_ids: Array = Lobby.get_full_game_ordered_peer_ids()
	var n_players: int = peer_ids.size()
	var name_col_w := _measure_name_column_width(peer_ids)
	var h_sep := float(_grid.get_theme_constant("h_separation"))
	_grid.columns = DISPLAY_ROUND_COUNT + 1
	_grid.custom_minimum_size = Vector2(
		name_col_w + float(DISPLAY_ROUND_COUNT) * _round_col_w + float(DISPLAY_ROUND_COUNT) * h_sep,
		_row_h * float(n_players + 1)
	)
	_add_grid_label("", HORIZONTAL_ALIGNMENT_LEFT, name_col_w)
	for r in range(DISPLAY_ROUND_COUNT):
		_add_grid_label("%d" % (r + 1), HORIZONTAL_ALIGNMENT_CENTER, _round_col_w)
	for row in range(n_players):
		var pid: int = int(peer_ids[row])
		var name_lbl := _add_grid_label(
			Lobby.get_lobby_player_display_name(pid),
			HORIZONTAL_ALIGNMENT_LEFT,
			name_col_w
		)
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		name_lbl.clip_text = true
		name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		for c in range(DISPLAY_ROUND_COUNT):
			var sym := ""
			if c < history.size():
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
						sym = "S" if passed else "F"
			_add_grid_label(sym, HORIZONTAL_ALIGNMENT_CENTER, _round_col_w)
	if _scroll != null:
		_scroll.custom_minimum_size = _grid.custom_minimum_size
		_scroll.size = _scroll.custom_minimum_size


func _measure_name_column_width(peer_ids: Array) -> float:
	var font := ThemeDB.fallback_font
	var max_w := 0.0
	for pid_v in peer_ids:
		var name := Lobby.get_lobby_player_display_name(int(pid_v))
		var w := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size).x
		max_w = maxf(max_w, w)
	return maxf(_NAME_COL_MIN, ceil(max_w) + _NAME_COL_PAD)


func _style_hint_label(label: Label) -> void:
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", _font_size)
	label.set_meta(LobbyUiStyle.META_FONT_APPLIED, true)


func _add_grid_label(text: String, align: HorizontalAlignment, min_w: float) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = align
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.custom_minimum_size = Vector2(min_w, _row_h)
	lbl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	lbl.add_theme_font_size_override("font_size", _font_size)
	lbl.set_meta(LobbyUiStyle.META_FONT_APPLIED, true)
	_grid.add_child(lbl)
	return lbl
