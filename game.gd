extends Node2D

@onready var players_container: Node2D = $Players
@onready var spawner: MultiplayerSpawner = $MultiplayerSpawner
@onready var guard_spawner: MultiplayerSpawner = $GuardSpawner
@onready var guards_container: Node2D = $Guards
@onready var orbs_container: Node2D = $Orbs
@onready var artifacts_container: Node2D = $Artifacts
@onready var bombs_container: Node2D = $Bombs
@onready var level: Node2D = $Level
@onready var level_sidescroll: Node2D = $LevelSidescroll
@onready var start_zone: Area2D = $Level/StartZone
@onready var finish_zone: Area2D = $Level/FinishZone
@onready var fog_layer: CanvasLayer = $FogLayer
@onready var orb_spawner: MultiplayerSpawner = $OrbSpawner
@onready var camera: Camera2D = $Camera2D
@onready var mission_label: Label = $GameUI/TopLeft/MissionLabel
@onready var coop_level_label: Label = $GameUI/TopLeft/CoopLevelLabel
@onready var coop_victory_points_label: Label = $GameUI/TopLeft/CoopVictoryPointsLabel
@onready var duty_state_label: Label = $GameUI/TopLeft/DutyStateLabel
@onready var strikes_label: Label = $GameUI/StrikesLabel
@onready var briefcase_label: Label = $GameUI/TopLeft/BriefcaseLabel
@onready var status_label: Label = $GameUI/TopLeft/StatusLabel
@onready var top_left_ui: Control = $GameUI/TopLeft
@onready var mission_timer_label: Label = $GameUI/TopRight/MissionTimerLabel
@onready var envelope_counts_label: RichTextLabel = $GameUI/TopLeft/EnvelopeCountsLabel
@onready var hybrid_envelope_count_label: Label = $GameUI/TopLeft/HybridEnvelopeCountLabel
@onready var controls_bottom_right: Control = $GameUI/BottomRight
@onready var controls_list_label: Label = $GameUI/BottomRight/ControlsListLabel
@onready var joystick_toggle_button: Button = $ControlSchemeLayer/MidRight/JoystickToggleButton
@onready var center_status: Label = $GameUI/CenterStatus
@onready var mission_objective_label: Label = $GameUI/TopCenter/MissionObjectiveLabel
@onready var end_summary_backdrop: ColorRect = $EndSummaryLayer/Backdrop
@onready var end_summary_panel: PanelContainer = $EndSummaryLayer/Panel
@onready var end_summary_title_label: Label = $EndSummaryLayer/Panel/VBox/ResultTitleLabel
@onready var end_summary_winners_label: Label = $EndSummaryLayer/Panel/VBox/EnvelopeWinnersLabel
@onready var end_summary_envelope_tie_hint: Label = $EndSummaryLayer/Panel/VBox/EndSummaryEnvelopeTieHint
@onready var end_summary_envelope_waiting_label: Label = $EndSummaryLayer/Panel/VBox/EndSummaryEnvelopeWaitingLabel
@onready var end_summary_envelope_winner_pick_row: HBoxContainer = $EndSummaryLayer/Panel/VBox/EndSummaryEnvelopeWinnerPickRow
@onready var end_summary_envelope_tie_confirm_button: Button = $EndSummaryLayer/Panel/VBox/EndSummaryEnvelopeTieConfirmButton
@onready var end_summary_host_waiting_label: Label = $EndSummaryLayer/Panel/VBox/EndSummaryHostWaitingLabel
@onready var end_summary_same_group_button: Button = $EndSummaryLayer/Panel/VBox/SameGroupButton
@onready var end_summary_new_players_button: Button = $EndSummaryLayer/Panel/VBox/NewPlayersButton
@onready var end_summary_continue_button: Button = $EndSummaryLayer/Panel/VBox/ContinueButton
@onready var mission_loading_layer: CanvasLayer = $LoadingLayer
@onready var mission_loading_title_label: Label = $LoadingLayer/Center/TitleLabel
@onready var mission_loading_mission_label: Label = $LoadingLayer/Center/MissionLabel
@onready var mission_loading_status_label: Label = $LoadingLayer/Center/StatusLabel
@onready var _hit_flash_rect: ColorRect = $HitFlashLayer/FlashRect
@onready var _victory_sound: AudioStreamPlayer = $VictorySound
var _endurance_label: Label
var _endurance_bar: ProgressBar
var _joystick_layer: CanvasLayer
var _virtual_joystick: Control
var _virtual_mobile_actions: Control
var _mission_multitouch_input_active: bool = false
var _last_end_summary_envelope_tie_sig: String = ""
var _scene_exit_in_progress: bool = false
var _pending_exit_path: String = ""
var _pending_exit_flags: Dictionary = {}
var _player_realm: Dictionary = {}
const LEVEL_LENGTH_MULT := 1.15
var _manhole_portals_root: Node2D = null
var _manhole_left_position := Vector2(320.0, 720.0)
var _manhole_right_position := Vector2(6680.0 * LEVEL_LENGTH_MULT, 720.0)
var _manhole_portal_cooldown_until_msec: Dictionary = {}
var _party_host_ring_layer: CanvasLayer
var _party_host_ring: Control
var _party_host_mission_backdrop: ColorRect
var _party_host_world_hide_roots: Array[Node] = []
const PARTY_COOP_HOST_CAMERA_INTERVAL_MSEC := 5000
var _party_coop_host_camera_peer_id: int = 0
var _party_coop_host_camera_next_check_msec: int = 0

const PLAYER_SCENE := preload("res://player.tscn")
const GUARD_SCENE := preload("res://guard.tscn")
const BOMB_SCENE := preload("res://bomb.tscn")
const BOMB_EXPLOSION_SCENE := preload("res://bomb_explosion.tscn")
const BOMB_EXPLOSION_SCRIPT := preload("res://bomb_explosion.gd")
const BOMB_FUSE_SEC := 3.0
const BOMB_EXPLOSION_RADIUS := 220.0
const BRIEFCASE_SCENE := preload("res://briefcase.tscn")
const ORB_SCENE := preload("res://orb.tscn")
const ARTIFACT_SCENE := preload("res://artifact.tscn")
const CONTROLS_HINT := preload("res://game_controls_hint.gd")
const MISSION_OBJECTIVE_ACTIVE_TEXT := "Reach the blue vent to succeed."
const MISSION_OBJECTIVE_SUPPORT_TEXT := "Collect artifacts!"
const VIRTUAL_JOYSTICK_SCENE := preload("res://virtual_joystick.tscn")
const VIRTUAL_MOBILE_ACTIONS_SCENE := preload("res://virtual_mobile_actions.tscn")
const PARTY_HOST_RING_SCENE := preload("res://full_game_player_order_ring.tscn")
const JOYSTICK_TOGGLE_TOP := 52.0
const JOYSTICK_TOGGLE_HEIGHT := 44.0
const PLAYER_SPAWN_MARGIN := 64.0
const PLAYER_SPAWN_SEPARATION := 48.0
const PLAYER_SPAWN_HALF_EXTENT := Vector2(16.0, 16.0)
const GUARD_SPAWN_OBSTACLE_PAD := 14.0
const ORB_SPAWN_OBSTACLE_PAD := 12.0
const ENVELOPE_SPAWN_OBSTACLE_PAD := 10.0
const NUM_ENVELOPES := 15
const ENVELOPE_PICKUP_DISTANCE := 22.0
const ENVELOPE_Z_INDEX := 700
const MULTIPLAYER_SPAWN_OFFSETS: Array[Vector2] = [
	Vector2(0, 0),
	Vector2(1, 0),
	Vector2(-1, 0),
	Vector2(0, 1),
	Vector2(0, -1),
	Vector2(2, 0),
	Vector2(-2, 0),
	Vector2(0, 2),
	Vector2(0, -2),
	Vector2(3, 0)
]

# Spawn positions: tight cluster in start zone so players are within sight of each other
const SPAWN_OFFSETS := [Vector2(-24, 0), Vector2(24, 0), Vector2(0, -28), Vector2(0, 28), Vector2(-20, -20)]
const START_ZONE_CENTER := Vector2(195, 120)  # X +30%

# Start zone right edge (center + half width); guards must stay beyond this + sight range
const START_ZONE_RIGHT_EDGE := 325.0  # X +30%
const GUARD_SIGHT_RANGE := 280.0
## Longest top-down guard vision (tower elite): 280 * 1.65 * 1.95 ≈ 901 world units.
const GUARD_MAX_SIGHT_RANGE := GUARD_SIGHT_RANGE * 1.65 * 1.95
## Margin beyond the design viewport (~640 px half-width) so patrol guards entering from off-screen are already synced.
const NPC_SYNC_VIEWPORT_MARGIN := 400.0
## Top-down: guards/orbs within this radius of the receiving player are included (~1900 units).
const NPC_SYNC_NEAR_RADIUS_TOPDOWN := GUARD_MAX_SIGHT_RANGE + NPC_SYNC_VIEWPORT_MARGIN + 480.0
## Sidescroll / manhole realms (smaller worlds): ~1100 units.
const NPC_SYNC_NEAR_RADIUS_SIDESCROLL := 1100.0
## MultiplayerSpawner placeholders sit at world origin until the first host sync arrives.
const NPC_ORIGIN_PLACEHOLDER_RADIUS_SQ := 64.0
## Host frees spawner nodes before scene change so clients process despawns in-scene (avoids recv_nodes errors).
const GAME_SCENE_EXIT_DESPAWN_DELAY_SEC := 0.15
const GAME_SCENE_EXIT_POLL_SUPPRESS_MSEC := 4000
const ENVELOPE_TIE_CONFIRM_BUTTON_HEIGHT := 93
## Euclidean distance from `START_ZONE_CENTER` — keeps initial guard cones off the spawn cluster (280 sight + 50 buffer).
const GUARD_MIN_DISTANCE_FROM_START := GUARD_SIGHT_RANGE + 50.0
## Top-down regular guards must stay outside the top-left 60×60 world corner.
const GUARD_SPAWN_TOP_LEFT_MARGIN := 60.0
const FLYING_GUARD_PATROL_X_MIN := 480.0
const GUARD_GRID_CELL_FILL_MIN := 0.06
const GUARD_GRID_CELL_FILL_MAX := 0.94
const IMMUNITY_MSEC := 4000
const MISSION4_TIME_LIMIT_SEC := 300.0
const SIDESCROLL_WORLD_SIZE := Vector2(2800.0 * LEVEL_LENGTH_MULT, 1600.0)
const DESIGN_VIEWPORT_SIZE := Vector2(1280.0, 720.0)
const MISSION4_NUM_FLYING_GUARDS := 16
const MISSION4_NUM_SIDE_GUARDS := 5
const MANHOLE_NUM_SIDE_GUARDS := 5
const SIDE_GUARD_SPAWN_GRID_COLS := 4
const SIDE_GUARD_SPAWN_GRID_ROWS := 4
const MANHOLE_PORTAL_RADIUS := 55.0
const MANHOLE_PORTAL_COOLDOWN_MSEC := 900
const MANHOLE_PORTAL_IMMUNITY_MSEC := 2000
const MANHOLE_PORTAL_SCRIPT := preload("res://manhole_portal.gd")
const MANHOLE_SIDESCROLL_GUARD_GROUP := "manhole_sidescroll_guard"
const MANHOLE_SIDESCROLL_GUARD_NAME_PREFIX := "ManholeFlyGuard"
const MANHOLE_TOWER_GUARD_NAME := "ManholeTowerGuard"
const MANHOLE_TOWER_GUARD_NAME_PREFIX := "ManholeTowerGuard"
const MANHOLE_SIDESCROLL_TOWER_GUARD_CHANCE := 0.2
const MANHOLE_SIDESCROLL_ORB_GROUP := "manhole_sidescroll_orb"
const SIDESCROLL_HUNTER_GROUP := "sidescroll_hunter"
const MANHOLE_NUM_SIDESCROLL_ORBS := 5
const SIDESCROLL_SIDE_GUARD_GROUP := "sidescroll_side_guard"
const SIDE_GUARD_NAME_PREFIX := "SideGuard"
const MANHOLE_SIDESCROLL_WORLD_MARGIN := 12.0
enum PlayerRealm { TOPDOWN, MANHOLE_SIDESCROLL }
const SIDESCROLL_PATROL_MARGIN_X := 48.0
const SIDESCROLL_PATROL_MARGIN_TOP_Y := 96.0
const SIDESCROLL_PATROL_MARGIN_BOTTOM_Y := 0.0
## Mission 3: combined hybrid envelope pickups unlock hunter activation (T) for Hybrid Support.
const MISSION3_HYBRID_SUPPORT_HUNTER_ENVELOPE_THRESHOLD := 7
## Active hybrids need this many hybrid artifact pickups (support + active combined) before FAIL.
const HYBRID_ACTIVE_FAIL_ARTIFACT_THRESHOLD := 3

# Playing area (level) bounds for guard patrol waypoints
const LEVEL_PLAY_WIDTH := 7007.364 * LEVEL_LENGTH_MULT
const LEVEL_PATROL_X_MIN := 780.0
const LEVEL_PATROL_X_MAX := LEVEL_PLAY_WIDTH - 65.0
const LEVEL_PATROL_Y_MIN := 60.0
const LEVEL_PATROL_Y_MAX := 1380.0
const GUARD_PATROL_EDGE_SAMPLE_CHANCE := 0.68
const GUARD_PATROL_EDGE_BAND_RATIO := 0.2
const GUARD_PATROL_WAYPOINTS_PER_PATH := 10
const NUM_TOWER_GUARDS := 2
const BASE_NUM_GUARDS := 29 + NUM_TOWER_GUARDS
const BASE_NUM_ORANGE_ELITE_GUARDS := 4
const BASE_NUM_FLYING_GUARDS := 4
## Per-mission counts (set from host difficulty in `_configure_guard_counts_for_difficulty`).
var _level_num_guards: int = BASE_NUM_GUARDS
var _level_num_elite_guards: int = BASE_NUM_ORANGE_ELITE_GUARDS
var _level_num_tower_guards: int = NUM_TOWER_GUARDS
var _level_num_flying_guards: int = BASE_NUM_FLYING_GUARDS
var _level_num_manhole_flying_guards: int = 10
# These guards spawn in a band around the finish zone (goal end of the level)
const GUARDS_SPAWN_NEAR_FINISH := 2
## Near-finish band: blend random picks toward goal center (0 = uniform in band, 1 = at goal).
const GUARD_SPAWN_NEAR_FINISH_GOAL_PULL := 0.06
## Top-down (missions 1–3): share of grid guards assigned to the end X band (rest spread across full width).
const TOPDOWN_GUARD_SPAWN_END_FRAC := 0.15
## Geographic width of the finish spawn band as a fraction of LEVEL_PATROL span.
const TOPDOWN_GUARD_SPAWN_END_X_BAND := 0.33
const TOPDOWN_GUARD_PATROL_END_X_CHANCE := 0.28
const SIDESCROLL_GUARD_SPAWN_CENTER_TO_GOAL_NUDGE := 55.0

# Server-authoritative state per peer_id
var _player_strikes: Dictionary = {}
var _player_immune_until: Dictionary = {}
var _player_eliminated: Dictionary = {}
# Extra guard hits before elimination (each P press adds 5 to threshold above base 3)
var _player_extra_strike_capacity: Dictionary = {}

# Finish zone tracking (peer_id -> true when body in zone)
var _players_in_finish: Dictionary = {}
var _game_won: bool = false
var _game_failed: bool = false

# Missions 2–3: briefcase carrier (synced via RPC so all clients agree)
var _briefcase_carrier_peer_id: int = 1
var _briefcase: Node2D = null
var _briefcase_drop_owner_peer_id: int = BRIEFCASE_DROPPED_CARRIER_ID
var _briefcase_drop_owner_must_reenter_pickup: bool = false

const TRANSFER_DISTANCE := 80.0
const BRIEFCASE_DROPPED_CARRIER_ID := -1
const BRIEFCASE_PICKUP_DISTANCE := 28.0
const BRIEFCASE_CARRIED_Z_INDEX := 26
const BRIEFCASE_DROPPED_Z_INDEX := 500
# Hunter vs player elimination uses oriented footprint → world AABB (matches side-view art, any rotation)
# Player: player.gd _draw (wider arms at sides) ~ x∈[-8,8], y∈[-16,18]
const PLAYER_HUNTER_HIT_HALF := Vector2(8.5, 17.0)
# Hunter: orb _draw_hunter + Y-flip → visual ~ x∈[-8,8], y∈[-13,11]
const HUNTER_HIT_HALF := Vector2(8.56, 12.84)
const PLAYER_CONE_HIT_RADIUS := 19.0

# Level size (match level.gd / orb.gd) for spawn clamping — LEVEL_PLAY_WIDTH defined above with patrol bounds
const LEVEL_PLAY_HEIGHT := 1440.0
## Tower guards: uniform random spawn in patrol Y; X must be at or right of this (excludes left 20% of level).
const TOWER_GUARD_SPAWN_X_MIN := LEVEL_PLAY_WIDTH * 0.2
# Player within this distance of finish center triggers ambush hunters (once per game)
const FINISH_APPROACH_DISTANCE := 1050.0
# Obstacles whose center is within this range of finish can anchor ambush spawns
const FINISH_AMBUSH_OBSTACLE_RANGE := 920.0
# Spawn hunters this far outside obstacle edge (clear of building hitbox)
const FINISH_AMBUSH_EDGE_GAP := 24.0
# O key: pick a guard within this distance of any player to Swivel (standard and orange elite guards).
const SWIVEL_TRIGGER_PROXIMITY_DISTANCE := 420.0
# Elites use the same Swivel logic; slightly larger radius so “close” matches their longer sight / map placement.
const SWIVEL_TRIGGER_PROXIMITY_ELITE_EXTRA := 140.0
const SPRINT_START_ELITE_RADIUS := 420.0
const SPRINT_START_ELITE_CHANCE := 0.48
const SPRINT_START_SWIVEL_RADIUS := 420.0
const SPRINT_START_SWIVEL_CHANCE := 0.35
const OBSTACLE_TOUCH_SWIVEL_RADIUS := 420.0
const OBSTACLE_TOUCH_SWIVEL_CHANCE := 0.2
const OBSTACLE_TOUCH_ELITE_RADIUS := 420.0
const OBSTACLE_TOUCH_ELITE_CHANCE := 0.2
const GUARD_EFFECT_DELAY_MAX_SEC := 3.0
const ORB_TOUCH_HALF := Vector2(7.8, 11.4)
const MISSION_TIME_LIMIT_SEC := 180.0
const FINISH_SPAWN_OBSTACLE_PAD := 18.0
const FINISH_SPAWN_ATTEMPTS := 64
# Goal X: finish zone center always in [LEVEL_PLAY_WIDTH * frac, LEVEL_PLAY_WIDTH] (rightmost 10%).
const FINISH_ZONE_X_MIN_FRAC := 0.9
const NPC_KEYFRAME_INTERVAL_TICKS := 15
const NPC_SYNC_INTERVAL_TICKS_SMALL_LOBBY := 1
const NPC_SYNC_INTERVAL_TICKS_LARGE_LOBBY := 2
## Extra physics ticks between NPC syncs when hosting from web (reduces mobile uplink pressure).
const WEB_HOST_NPC_SYNC_INTERVAL_EXTRA := 1
## Guard view-cone params (facing/half-angle/range) sync every N NPC sync ticks; clients raycast locally.
const NPC_VIEW_CONE_SYNC_INTERVAL_TICKS := 3

## One `npc_world` RID gather per physics frame for guard→player LOS (was once per guard per frame).
var _npc_sight_rid_cache_frame: int = -1
var _npc_sight_rid_cache: Array[RID] = []

var _game_started := false
## Server: next time (msec) a random guard may begin a Swivel (1–60 s after previous roll).
var _next_random_swivel_time_msec: int = 0
var _finish_ambush_hunters_done: bool = false
# T key: each player may activate hunters at most once per game (peer_id -> true if already used)
var _player_used_f: Dictionary = {}
var _player_used_m: Dictionary = {}
## Cloak: server-only counter for bonus flying guard node names.
var _cloak_bonus_guard_seq: int = 0
var _used_spawn_positions: Array[Vector2] = []
var _runtime_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _delayed_guard_effect_tasks: Array = []
var _bomb_id_seq: int = 0
var _bomb_nodes: Dictionary = {}
var _active_bomb_explosions: Array = []
var _coop_quell_sabotage_armed: bool = false
var _coop_quell_sabotage_trigger_msec: int = 0
var _coop_mission_first_finisher_peer_id: int = 0
var _player_touching_orb_prev: Dictionary = {}
var _player_envelope_counts: Dictionary = {}
var _saved_topdown_envelope_positions: Array = []
## Sidescroll layout indices (0..N-1) already collected this match; persists across manhole trips.
var _collected_sidescroll_envelope_indices: Dictionary = {}
## Match seed for sidescroll flying-guard patrol paths (stable once sidescroller first loads).
var _sidescroll_guard_path_seed: int = 0
var _mission_deadline_msec: int = 0
var _mission_timer_sync_last_sent_sec: int = -1
var _mission_loading_visible: bool = true
var _mission_timer_last_flash_total_sec: int = -1
var _npc_sync_tick: int = 0
## Client: guard name order per realm batch (sent once via sync_npc_guard_roster; transforms use index).
var _client_npc_guard_rosters: Dictionary = {}


func _create_victory_stream() -> AudioStreamWAV:
	# Short major arpeggio + decaying chord (~1.4s mono)
	var duration_sec := 1.4
	var sample_rate := 22050
	var sample_count: int = int(duration_sec * float(sample_rate))
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var freqs: Array = [440.0, 554.37, 659.25, 880.0]
	for i in sample_count:
		var t := float(i) / float(sample_rate)
		var s := 0.0
		for k in freqs.size():
			var t_on := float(k) * 0.11
			var seg := t - t_on
			if seg > 0.0 and seg < 0.36:
				var e := sin(PI * seg / 0.36) * sin(PI * seg / 0.36)
				s += sin(seg * TAU * freqs[k]) * e * 0.28
		if t > 0.52:
			var tt := t - 0.52
			var decay := exp(-tt * 2.6)
			s += decay * (
				sin(t * TAU * 440.0) * 0.09
				+ sin(t * TAU * 554.37) * 0.09
				+ sin(t * TAU * 659.25) * 0.09
				+ sin(t * TAU * 880.0) * 0.07
			)
		s = clampf(s, -1.0, 1.0)
		var sample_i := int(s * 25000.0)
		data[i * 2] = sample_i & 0xFF
		data[i * 2 + 1] = (sample_i >> 8) & 0xFF
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream


func _ready() -> void:
	_runtime_rng.randomize()
	# Ensure clients have the latest authoritative lobby snapshot (names/colors)
	# after scene load so in-game UI (e.g. envelope scoreboard) shows player names.
	if multiplayer.multiplayer_peer != null and not multiplayer.is_server():
		Lobby.request_lobby_snapshot.rpc_id(1)
	Lobby.sync_local_control_scheme_to_players()
	if _victory_sound:
		_victory_sound.stream = _create_victory_stream()
	if end_summary_continue_button:
		end_summary_continue_button.pressed.connect(_on_end_summary_continue_pressed)
	if end_summary_same_group_button:
		end_summary_same_group_button.pressed.connect(_on_end_summary_same_group_pressed)
	if end_summary_new_players_button:
		end_summary_new_players_button.pressed.connect(_on_end_summary_new_players_pressed)
	if end_summary_envelope_tie_confirm_button:
		end_summary_envelope_tie_confirm_button.pressed.connect(_on_end_summary_envelope_tie_confirm_pressed)
	if end_summary_envelope_winner_pick_row:
		end_summary_envelope_winner_pick_row.player_selected.connect(_on_end_summary_envelope_winner_pick_row_player_selected)
	if joystick_toggle_button:
		joystick_toggle_button.pressed.connect(_on_joystick_toggle_pressed)
		_apply_joystick_toggle_button_style()
	Lobby.after_mission_envelope_lobby_updated.connect(_on_lobby_after_mission_envelope_updated_for_end_summary)
	Lobby.coop_session_updated.connect(_on_coop_session_updated_for_end_summary)
	Lobby.lobby_players_updated.connect(_refresh_party_host_ring_overlay)
	spawner.add_spawnable_scene("res://player.tscn")
	guard_spawner.add_spawnable_scene("res://guard.tscn")
	orb_spawner.add_spawnable_scene("res://orb.tscn")
	_show_mission_loading_overlay()
	if Lobby.is_session_participant(multiplayer.get_unique_id()):
		Lobby.player_loaded.rpc_id(1)
	_setup_party_host_ring_overlay()
	_wire_finish_zone(finish_zone)
	if level_sidescroll:
		level_sidescroll.visible = false
		var side_finish: Area2D = level_sidescroll.get_node_or_null("FinishZone") as Area2D
		if side_finish:
			if not side_finish.body_entered.is_connected(_on_sidescroll_finish_zone_body_entered):
				side_finish.body_entered.connect(_on_sidescroll_finish_zone_body_entered)
			if not side_finish.body_exited.is_connected(_on_sidescroll_finish_zone_body_exited):
				side_finish.body_exited.connect(_on_sidescroll_finish_zone_body_exited)
	_setup_mission_level()
	_ensure_endurance_ui()
	if _mission_deadline_msec > 0:
		_hide_mission_loading_overlay()
	MusicManager.play_ambient()
	_update_local_control_interface()
	var vp := get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		_on_app_focus_restored()


func _poll_web_page_visibility() -> void:
	if not OS.has_feature("web") or not Engine.has_singleton("JavaScriptBridge"):
		return
	var raw: Variant = JavaScriptBridge.eval(
		"(function(){var p=window.GodotPageLifecycle&&window.GodotPageLifecycle.poll();"
		+ "return p?JSON.stringify(p):'null';})()",
		true
	)
	if raw == null or str(raw) == "null":
		return
	var parsed: Variant = JSON.parse_string(str(raw))
	if not parsed is Dictionary:
		return
	if bool((parsed as Dictionary).get("justVisible", false)):
		_on_app_focus_restored()


func _on_app_focus_restored() -> void:
	if get_multiplayer() == null or multiplayer.multiplayer_peer == null:
		return
	if _game_won or _game_failed:
		return
	_reset_mission_mobile_touch_state()
	_refresh_local_level_visibility()
	_refresh_player_visibility_for_local_client()
	_refresh_npc_visibility_for_local_client()
	if multiplayer.is_server():
		_sync_all_npc_guard_rosters_to_clients()
		_emit_npc_keyframe_sync()
		_broadcast_player_position_keyframes()
	else:
		request_net_resync.rpc_id(1)
	for child in players_container.get_children():
		if not is_instance_valid(child) or not child.name.is_valid_int():
			continue
		if int(child.name) == multiplayer.get_unique_id() and child.has_method("send_position_keyframe_now"):
			child.send_position_keyframe_now()


func _reset_mission_mobile_touch_state() -> void:
	if _virtual_joystick != null and is_instance_valid(_virtual_joystick):
		if _virtual_joystick.has_method("reset_touch_state"):
			_virtual_joystick.reset_touch_state()
	if _virtual_mobile_actions != null and is_instance_valid(_virtual_mobile_actions):
		if _virtual_mobile_actions.has_method("release_all"):
			_virtual_mobile_actions.release_all()
	_update_local_control_interface()


func _broadcast_player_position_keyframes() -> void:
	if not multiplayer.is_server():
		return
	for child in players_container.get_children():
		if not is_instance_valid(child) or not child.name.is_valid_int():
			continue
		if not child.has_method("update_position_keyframe"):
			continue
		child.update_position_keyframe.rpc(child.position)


@rpc("any_peer", "reliable")
func request_net_resync() -> void:
	if not multiplayer.is_server():
		return
	_sync_all_npc_guard_rosters_to_clients()
	_emit_npc_keyframe_sync()
	_broadcast_player_position_keyframes()


func _unhandled_input(event: InputEvent) -> void:
	MusicManager.try_unlock_from_mobile_input(event)


func _exit_tree() -> void:
	_set_mission_multitouch_input(false)


func _set_mission_multitouch_input(enabled: bool) -> void:
	if _mission_multitouch_input_active == enabled:
		return
	_mission_multitouch_input_active = enabled
	if not OS.has_feature("web"):
		return
	if Lobby.get_local_control_scheme() != Lobby.CONTROL_SCHEME_MOBILE:
		enabled = false
	Input.emulate_mouse_from_touch = not enabled


func get_local_movement_input_vector() -> Vector2:
	if Lobby.get_local_control_scheme() != Lobby.CONTROL_SCHEME_MOBILE:
		return Vector2.ZERO
	if _virtual_joystick == null or not is_instance_valid(_virtual_joystick) or not _virtual_joystick.visible:
		return Vector2.ZERO
	if _virtual_joystick.has_method("get_vector"):
		return _virtual_joystick.get_vector()
	return Vector2.ZERO


func get_mobile_action_pressed(action: String) -> bool:
	if Lobby.get_local_control_scheme() != Lobby.CONTROL_SCHEME_MOBILE:
		return false
	if _virtual_mobile_actions == null or not is_instance_valid(_virtual_mobile_actions):
		return false
	if not _virtual_mobile_actions.visible:
		return false
	return _virtual_mobile_actions.is_action_pressed(action)


func consume_mobile_action_just_pressed(action: String) -> bool:
	if Lobby.get_local_control_scheme() != Lobby.CONTROL_SCHEME_MOBILE:
		return false
	if _virtual_mobile_actions == null or not is_instance_valid(_virtual_mobile_actions):
		return false
	if not _virtual_mobile_actions.visible:
		return false
	return _virtual_mobile_actions.consume_just_pressed(action)


func peer_has_cloak(peer_id: int) -> bool:
	if Lobby.is_single_mission_like():
		return false
	return (
		int(peer_id) == Lobby.full_game_cloak_first_pick_peer_id
		and Lobby.full_game_cloak_reduce_strike_unused
	)


func _local_player_has_cloak() -> bool:
	if get_multiplayer() == null or multiplayer.multiplayer_peer == null:
		return false
	return peer_has_cloak(multiplayer.get_unique_id())


func _local_player_is_hybrid() -> bool:
	if get_multiplayer() == null or multiplayer.multiplayer_peer == null:
		return false
	var peer_id: int = multiplayer.get_unique_id()
	var player: Node = players_container.get_node_or_null(str(peer_id))
	if player != null and player.get("origin_state") != null:
		return int(player.get("origin_state")) != 0
	var info: Variant = Lobby.players.get(peer_id, null)
	if info is Dictionary:
		return str((info as Dictionary).get("role", "")).to_lower().find("hybrid") != -1
	return false


func _local_player_is_active_hybrid() -> bool:
	if not _local_player_is_hybrid():
		return false
	if get_multiplayer() == null or multiplayer.multiplayer_peer == null:
		return false
	var peer_id: int = multiplayer.get_unique_id()
	var player: Node = players_container.get_node_or_null(str(peer_id))
	if player != null and player.get("duty_state") != null:
		return int(player.get("duty_state")) != 1
	if Lobby.is_full_game_mode():
		return (
			Lobby.get_full_game_mission_state_for_peer(peer_id)
			!= Lobby.FULL_GAME_MISSION_STATE_SUPPORT
		)
	var info: Variant = Lobby.players.get(peer_id, null)
	if info is Dictionary:
		var role_name: String = str((info as Dictionary).get("role", "")).to_lower()
		return role_name.find("hybrid") != -1 and role_name.find("support") == -1
	return false


func _build_mobile_action_specs() -> Array:
	var specs: Array = []
	if _spectator_views_sidescroll():
		specs.append({"action": "jump", "label": "Jump", "hold": false})
	else:
		specs.append({"action": "sprint", "label": "SPRINT", "hold": true})
	if _uses_manhole_sidescroll():
		specs.append({"action": "manhole_portal_use", "label": "TRAVERSE", "hold": false})
	if _local_player_has_cloak():
		specs.append({"action": "cloak_reduce_strike", "label": "CLOAK", "hold": false})
	if get_multiplayer() != null and multiplayer.multiplayer_peer != null:
		var peer_id: int = multiplayer.get_unique_id()
		if peer_can_drop_bomb(peer_id):
			specs.append({"action": "drop_bomb", "label": "BOMB", "hold": false})
	if get_multiplayer() != null and multiplayer.multiplayer_peer != null:
		var peer_id: int = multiplayer.get_unique_id()
		if _local_player_is_active_hybrid():
			specs.append({
				"action": "trigger_guard_swivel",
				"label": GameControlsHint.HYBRID_SWIVEL_CONTROL_LABEL,
				"hold": false,
			})
		if _local_player_is_hybrid() and can_peer_activate_hunters(peer_id):
			specs.append({
				"action": "activate_hunters",
				"label": GameControlsHint.HYBRID_HUNTERS_CONTROL_LABEL,
				"hold": false,
			})
	if Lobby.selected_mission_uses_briefcase() and not _local_player_views_sidescroll():
		specs.append({"action": "transfer_briefcase", "label": "DROP BRIEFCASE", "hold": false})
	return specs


func _should_show_mission_mobile_joystick() -> bool:
	if Lobby.get_local_control_scheme() != Lobby.CONTROL_SCHEME_MOBILE:
		return false
	if _game_won or _game_failed:
		return false
	if not _game_started and _mission_deadline_msec <= 0:
		return false
	if _mission_loading_visible:
		return false
	return true


func _ensure_mission_mobile_controls() -> void:
	if _joystick_layer == null or not is_instance_valid(_joystick_layer):
		_joystick_layer = CanvasLayer.new()
		_joystick_layer.name = "JoystickLayer"
		_joystick_layer.layer = 95
		add_child(_joystick_layer)
		_virtual_joystick = VIRTUAL_JOYSTICK_SCENE.instantiate()
		_joystick_layer.add_child(_virtual_joystick)
		_virtual_mobile_actions = VIRTUAL_MOBILE_ACTIONS_SCENE.instantiate()
		_joystick_layer.add_child(_virtual_mobile_actions)


func _hide_mission_mobile_controls() -> void:
	_set_mission_multitouch_input(false)
	if _virtual_mobile_actions != null and is_instance_valid(_virtual_mobile_actions):
		_virtual_mobile_actions.visible = false
	if _virtual_joystick != null and is_instance_valid(_virtual_joystick):
		if _virtual_joystick.has_method("reset_and_hide"):
			_virtual_joystick.reset_and_hide()
		else:
			_virtual_joystick.visible = false
	if _joystick_layer != null and is_instance_valid(_joystick_layer):
		_joystick_layer.visible = false


func _show_mission_mobile_controls() -> void:
	_ensure_mission_mobile_controls()
	_joystick_layer.visible = true
	if _virtual_joystick != null and is_instance_valid(_virtual_joystick):
		if _virtual_joystick.has_method("show_for_play"):
			_virtual_joystick.show_for_play()
		else:
			_virtual_joystick.visible = true
		if _virtual_joystick.has_method("apply_screen_layout"):
			var sidescroll := _local_player_views_sidescroll()
			_virtual_joystick.apply_screen_layout(true, not sidescroll)
	if _virtual_mobile_actions != null and is_instance_valid(_virtual_mobile_actions):
		_virtual_mobile_actions.visible = true
		_virtual_mobile_actions.configure(_build_mobile_action_specs())
	_set_mission_multitouch_input(true)
	MusicManager.sync_unlock_prompt()


func _update_local_control_interface() -> void:
	MusicManager.on_local_control_scheme_changed()
	if _should_show_mission_mobile_joystick():
		_show_mission_mobile_controls()
	else:
		_hide_mission_mobile_controls()
	_refresh_joystick_toggle_button()


func _on_joystick_toggle_pressed() -> void:
	var next_scheme: String = (
		Lobby.CONTROL_SCHEME_KEYBOARD
		if Lobby.get_local_control_scheme() == Lobby.CONTROL_SCHEME_MOBILE
		else Lobby.CONTROL_SCHEME_MOBILE
	)
	Lobby.player_info["control_scheme"] = next_scheme
	Lobby.sync_local_control_scheme_to_players()
	if multiplayer.multiplayer_peer != null:
		Lobby.sync_local_player_info_to_session()
	if next_scheme == Lobby.CONTROL_SCHEME_MOBILE:
		MusicManager.unlock_from_user_gesture()
	_update_local_control_interface()
	_refresh_controls_hint()


func _should_show_joystick_toggle_button() -> bool:
	if _mission_loading_visible or not _game_started or _game_won or _game_failed:
		return false
	if end_summary_panel != null and end_summary_panel.visible:
		return false
	return true


func _position_joystick_toggle_top_right() -> void:
	if joystick_toggle_button == null:
		return
	var mid_right: Control = joystick_toggle_button.get_parent() as Control
	if mid_right == null:
		return
	mid_right.anchor_left = 1.0
	mid_right.anchor_top = 0.0
	mid_right.anchor_right = 1.0
	mid_right.anchor_bottom = 0.0
	mid_right.offset_left = -136.0
	mid_right.offset_right = -16.0
	mid_right.offset_top = JOYSTICK_TOGGLE_TOP
	mid_right.offset_bottom = JOYSTICK_TOGGLE_TOP + JOYSTICK_TOGGLE_HEIGHT
	mid_right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	mid_right.grow_vertical = Control.GROW_DIRECTION_BEGIN


func _refresh_joystick_toggle_button() -> void:
	if joystick_toggle_button == null:
		return
	var mid_right: CanvasItem = joystick_toggle_button.get_parent() as CanvasItem
	var show: bool = _should_show_joystick_toggle_button()
	if mid_right != null:
		mid_right.visible = show
	if not show:
		return
	_position_joystick_toggle_top_right()
	var mobile_mode: bool = Lobby.get_local_control_scheme() == Lobby.CONTROL_SCHEME_MOBILE
	joystick_toggle_button.text = "Keyboard" if mobile_mode else "Joystick"


func _apply_joystick_toggle_button_style() -> void:
	if joystick_toggle_button == null:
		return
	var outline := StyleBoxFlat.new()
	outline.bg_color = Color(0.08, 0.1, 0.14, 0.75)
	outline.set_corner_radius_all(6)
	outline.set_border_width_all(2)
	outline.border_color = Color(1, 1, 1, 0.55)
	outline.content_margin_left = 8.0
	outline.content_margin_right = 8.0
	outline.content_margin_top = 4.0
	outline.content_margin_bottom = 4.0
	var hover := outline.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.14, 0.18, 0.24, 0.85)
	hover.border_color = Color(1, 1, 1, 0.7)
	joystick_toggle_button.add_theme_stylebox_override("normal", outline)
	joystick_toggle_button.add_theme_stylebox_override("hover", hover)
	joystick_toggle_button.add_theme_stylebox_override("pressed", hover)
	joystick_toggle_button.add_theme_stylebox_override("focus", outline)
	joystick_toggle_button.add_theme_stylebox_override("disabled", outline)
	joystick_toggle_button.add_theme_color_override("font_color", Color(0.92, 0.94, 1.0))
	joystick_toggle_button.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	joystick_toggle_button.add_theme_font_size_override("font_size", 14)


func _ensure_endurance_ui() -> void:
	if not top_left_ui:
		return
	_endurance_label = Label.new()
	_endurance_label.text = "Endurance"
	_endurance_label.visible = false
	top_left_ui.add_child(_endurance_label)
	_endurance_bar = ProgressBar.new()
	_endurance_bar.min_value = 0.0
	_endurance_bar.max_value = 100.0
	_endurance_bar.step = 0.1
	_endurance_bar.value = 100.0
	_endurance_bar.custom_minimum_size = Vector2(220.0, 14.0)
	_endurance_bar.show_percentage = false
	var endurance_fill := StyleBoxFlat.new()
	endurance_fill.bg_color = Color(0.15, 0.85, 0.25)
	_endurance_bar.add_theme_stylebox_override("fill", endurance_fill)
	_endurance_bar.visible = false
	top_left_ui.add_child(_endurance_bar)


func _is_mission_sidescroll() -> bool:
	return Lobby.is_sidescroll_mission_id()


func _uses_manhole_sidescroll() -> bool:
	return Lobby.uses_manhole_sidescroll()


func _uses_topdown_manhole_exclusion() -> bool:
	return _uses_manhole_sidescroll() and not _is_mission_sidescroll()


func _manhole_sidescroll_world_rect() -> Rect2:
	return Rect2(Vector2.ZERO, SIDESCROLL_WORLD_SIZE)


func _topdown_patrol_x_min() -> float:
	if _uses_topdown_manhole_exclusion():
		return maxf(LEVEL_PATROL_X_MIN, SIDESCROLL_WORLD_SIZE.x + MANHOLE_SIDESCROLL_WORLD_MARGIN)
	return LEVEL_PATROL_X_MIN


func _regular_guard_spawn_x_min() -> float:
	return GUARD_SPAWN_TOP_LEFT_MARGIN


func _regular_guard_spawn_y_min() -> float:
	return maxf(LEVEL_PATROL_Y_MIN, GUARD_SPAWN_TOP_LEFT_MARGIN)


func _regular_guard_spawn_bounds() -> Rect2:
	return Rect2(
		Vector2(_regular_guard_spawn_x_min(), _regular_guard_spawn_y_min()),
		Vector2(
			LEVEL_PATROL_X_MAX - _regular_guard_spawn_x_min(),
			LEVEL_PATROL_Y_MAX - _regular_guard_spawn_y_min()
		)
	)


func _topdown_patrol_span_width() -> float:
	return LEVEL_PATROL_X_MAX - LEVEL_PATROL_X_MIN


func _topdown_right_quarter_x_min() -> float:
	return LEVEL_PATROL_X_MAX - _topdown_patrol_span_width() * TOPDOWN_GUARD_SPAWN_END_X_BAND


func _topdown_guard_x_band_for_index(grid_index: int, grid_total: int) -> StringName:
	var n := maxi(1, grid_total)
	var end_n := clampi(int(round(float(n) * TOPDOWN_GUARD_SPAWN_END_FRAC)), 0, n)
	var mid_n := maxi(0, n - end_n)
	if grid_index < mid_n:
		return &"mid"
	return &"end"


func _topdown_guard_spawn_x_in_band(rng: RandomNumberGenerator, band: StringName) -> float:
	var right_q := _topdown_right_quarter_x_min()
	if band == &"end":
		return rng.randf_range(right_q, LEVEL_PATROL_X_MAX)
	return rng.randf_range(LEVEL_PATROL_X_MIN, LEVEL_PATROL_X_MAX)


func _topdown_weighted_patrol_x(rng: RandomNumberGenerator, x_min: float, x_max: float) -> float:
	var right_q := _topdown_right_quarter_x_min()
	var x: float
	if rng.randf() < TOPDOWN_GUARD_PATROL_END_X_CHANCE:
		x = rng.randf_range(right_q, LEVEL_PATROL_X_MAX)
	else:
		x = rng.randf_range(LEVEL_PATROL_X_MIN, LEVEL_PATROL_X_MAX)
	return clampf(x, x_min, x_max)


func _flying_guard_patrol_x_min() -> float:
	return FLYING_GUARD_PATROL_X_MIN


func _push_regular_guard_out_of_top_left_corner(pos: Vector2) -> Vector2:
	var out := pos
	if out.x < GUARD_SPAWN_TOP_LEFT_MARGIN:
		out.x = GUARD_SPAWN_TOP_LEFT_MARGIN
	if out.y < GUARD_SPAWN_TOP_LEFT_MARGIN:
		out.y = GUARD_SPAWN_TOP_LEFT_MARGIN
	return out


func _push_guard_clear_of_start(pos: Vector2, min_dist: float = GUARD_MIN_DISTANCE_FROM_START) -> Vector2:
	var offset := pos - START_ZONE_CENTER
	var dist := offset.length()
	if dist >= min_dist or dist < 0.001:
		return pos
	return START_ZONE_CENTER + offset.normalized() * min_dist


func _finalize_guard_world_position(pos: Vector2, regular_guard: bool = true) -> Vector2:
	var out := _push_guard_clear_of_start(pos)
	if regular_guard:
		out = _push_regular_guard_out_of_top_left_corner(out)
		out.x = clampf(out.x, _regular_guard_spawn_x_min(), LEVEL_PATROL_X_MAX)
		out.y = clampf(out.y, _regular_guard_spawn_y_min(), LEVEL_PATROL_Y_MAX)
	else:
		out.x = clampf(out.x, _flying_guard_patrol_x_min(), LEVEL_PATROL_X_MAX)
		out.y = clampf(out.y, LEVEL_PATROL_Y_MIN, LEVEL_PATROL_Y_MAX)
	return out


func _finalize_topdown_world_position(pos: Vector2) -> Vector2:
	var out := pos
	if _uses_topdown_manhole_exclusion():
		var sidescroll_rect := _manhole_sidescroll_world_rect()
		if sidescroll_rect.has_point(out):
			out.x = sidescroll_rect.position.x + sidescroll_rect.size.x + MANHOLE_SIDESCROLL_WORLD_MARGIN
	out.x = clampf(out.x, _topdown_patrol_x_min(), LEVEL_PATROL_X_MAX)
	out.y = clampf(out.y, LEVEL_PATROL_Y_MIN, LEVEL_PATROL_Y_MAX)
	return out


func _player_realm_for_peer(peer_id: int) -> int:
	if _is_mission_sidescroll():
		return PlayerRealm.MANHOLE_SIDESCROLL
	return int(_player_realm.get(int(peer_id), PlayerRealm.TOPDOWN))


func _count_peers_in_manhole_sidescroll() -> int:
	if not _uses_manhole_sidescroll():
		return 0
	var count := 0
	for peer_id in _player_realm.keys():
		if int(_player_realm[peer_id]) == PlayerRealm.MANHOLE_SIDESCROLL:
			if not _player_eliminated.get(int(peer_id), true):
				count += 1
	return count


func _any_peer_in_manhole_sidescroll() -> bool:
	return _count_peers_in_manhole_sidescroll() > 0


func _peer_ids_in_manhole_sidescroll() -> Array:
	var ids: Array = []
	if not _uses_manhole_sidescroll():
		return ids
	for peer_id in _player_realm.keys():
		var pid := int(peer_id)
		if int(_player_realm[peer_id]) != PlayerRealm.MANHOLE_SIDESCROLL:
			continue
		if _player_eliminated.get(pid, true):
			continue
		ids.append(pid)
	return ids


func _manhole_sidescroll_remote_peer_ids() -> Array:
	var ids: Array = []
	if not _uses_manhole_sidescroll() or multiplayer.multiplayer_peer == null:
		return ids
	var server_id := multiplayer.get_unique_id()
	for peer_id in _peer_ids_in_manhole_sidescroll():
		var pid := int(peer_id)
		if pid == server_id:
			continue
		ids.append(pid)
	return ids


func _pregenerate_manhole_sidescroll_layout() -> void:
	## Build procedural sidescroll geometry at match start so the first manhole entry does not hitch.
	if not multiplayer.is_server() or not _uses_manhole_sidescroll() or _is_mission_sidescroll():
		return
	if level_sidescroll == null or not level_sidescroll.has_method("ensure_layout_ready"):
		return
	await level_sidescroll.ensure_layout_ready()


func _ensure_manhole_tunnel_active() -> void:
	if not multiplayer.is_server() or not _uses_manhole_sidescroll():
		return
	await _pregenerate_manhole_sidescroll_layout()
	if level_sidescroll != null and level_sidescroll.has_method("get_finish_position"):
		set_sidescroll_finish_zone_position.rpc(level_sidescroll.get_finish_position())
	_spawn_sidescroll_envelopes()
	_ensure_manhole_sidescroll_guards_spawned()
	_ensure_sidescroll_side_guards_spawned()
	_ensure_manhole_sidescroll_orbs_spawned()


func _deactivate_manhole_tunnel() -> void:
	if not multiplayer.is_server() or not _uses_manhole_sidescroll():
		return
	_restore_topdown_envelopes()


func _update_manhole_tunnel_state() -> void:
	if not _uses_manhole_sidescroll() or not multiplayer.is_server():
		return
	if _any_peer_in_manhole_sidescroll():
		_ensure_manhole_tunnel_active()
	else:
		_deactivate_manhole_tunnel()


func _ensure_manhole_sidescroll_orbs_spawned() -> void:
	if not multiplayer.is_server() or not _uses_manhole_sidescroll():
		return
	for p in orbs_container.get_children():
		if is_instance_valid(p) and p.is_in_group(MANHOLE_SIDESCROLL_ORB_GROUP):
			return
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in MANHOLE_NUM_SIDESCROLL_ORBS:
		var pos := _sidescroll_guard_grid_spawn_position(
			rng,
			i,
			MANHOLE_NUM_SIDESCROLL_ORBS,
			0.0
		)
		var orb := ORB_SCENE.instantiate()
		orb.name = "ManholeOrb%d" % i
		orb.global_position = pos
		orbs_container.add_child(orb)
		orb.add_to_group(MANHOLE_SIDESCROLL_ORB_GROUP)
		orb.set_multiplayer_authority(1)
		if orb.has_method("apply_sidescroll_realm"):
			orb.apply_sidescroll_realm(true)


func _is_manhole_sidescroll_orb_node(node: Node) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	return (
		node.is_in_group(MANHOLE_SIDESCROLL_ORB_GROUP)
		or str(node.name).begins_with("ManholeOrb")
	)


func _is_sidescroll_hunter_node(node: Node) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	return node.is_in_group(SIDESCROLL_HUNTER_GROUP) or (
		_is_manhole_sidescroll_orb_node(node) and bool(node.get("is_hunter"))
	)


func _orb_eligible_for_topdown_hunter_conversion(orb: Node) -> bool:
	return is_instance_valid(orb) and not _is_manhole_sidescroll_orb_node(orb)


func _activate_sidescroll_hunters_on_t() -> void:
	if not _uses_manhole_sidescroll():
		return
	var candidates: Array = []
	for child in orbs_container.get_children():
		var orb: Node2D = child as Node2D
		if orb == null or not is_instance_valid(orb):
			continue
		if not _is_manhole_sidescroll_orb_node(orb):
			continue
		if orb.get("is_hunter"):
			continue
		candidates.append(orb)
	if candidates.is_empty():
		return
	var spawn_items: Array = []
	for orb in candidates:
		if not orb.is_in_group(SIDESCROLL_HUNTER_GROUP):
			orb.add_to_group(SIDESCROLL_HUNTER_GROUP)
		if orb.has_method("apply_sidescroll_realm"):
			orb.apply_sidescroll_realm(true)
		orb.become_hunter()
		var nearest: Node2D = _get_nearest_chase_target_for_hunter(orb)
		if nearest and orb.has_method("set_chase_target"):
			orb.set_chase_target(nearest)
		spawn_items.append({"name": orb.name, "x": orb.position.x, "y": orb.position.y})
	sync_sidescroll_hunters_activation.rpc(spawn_items)
	_push_manhole_orb_npc_sync()


func _retarget_sidescroll_hunters() -> void:
	if not multiplayer.is_server() or not _uses_manhole_sidescroll():
		return
	for child in orbs_container.get_children():
		if not _is_sidescroll_hunter_node(child):
			continue
		var orb: Node2D = child as Node2D
		if orb == null or not is_instance_valid(orb):
			continue
		if orb.has_method("set_chase_target"):
			orb.set_chase_target(_get_nearest_chase_target_for_hunter(orb))


func _get_nearest_non_eliminated_player_for_sidescroll_hunter(from_pos: Vector2) -> Node2D:
	var best: Node2D = null
	var best_dist := 1e10
	for child in players_container.get_children():
		var pid: int = int(child.name)
		if not _peer_eligible_for_hunter_chase(pid, PlayerRealm.MANHOLE_SIDESCROLL):
			continue
		var d: float = (child as Node2D).global_position.distance_squared_to(from_pos)
		if d < best_dist:
			best_dist = d
			best = child as Node2D
	return best


func _get_nearest_chase_target_for_hunter(hunter: Node2D) -> Node2D:
	if hunter == null or not is_instance_valid(hunter):
		return null
	if _is_sidescroll_hunter_node(hunter):
		return _get_nearest_non_eliminated_player_for_sidescroll_hunter(hunter.global_position)
	return _get_nearest_non_eliminated_player_for_topdown_hunter(hunter.global_position)


func _is_valid_hunter_chase_target(hunter: Node, target: Node) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	var pch: CharacterBody2D = target as CharacterBody2D
	if pch and pch.get("eliminated") and pch.eliminated:
		return false
	var pid: int = int(target.name)
	var realm := (
		PlayerRealm.MANHOLE_SIDESCROLL
		if _is_sidescroll_hunter_node(hunter)
		else PlayerRealm.TOPDOWN
	)
	return _peer_eligible_for_hunter_chase(pid, realm)


## Active-duty, non-eliminated player in the hunter's realm (Support players are ignored).
func _peer_eligible_for_hunter_chase(peer_id: int, realm: int) -> bool:
	if _player_eliminated.get(peer_id, true):
		return false
	if not _peer_has_active_duty(peer_id):
		return false
	return _player_realm_for_peer(peer_id) == realm


@rpc("reliable")
func sync_sidescroll_hunters_activation(items: Array) -> void:
	if multiplayer.is_server():
		return
	for item in items:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var orb_name := str(item.get("name", ""))
		if orb_name.is_empty():
			continue
		var orb: Node = orbs_container.get_node_or_null(orb_name)
		if orb == null or not is_instance_valid(orb):
			continue
		if not orb.is_in_group(SIDESCROLL_HUNTER_GROUP):
			orb.add_to_group(SIDESCROLL_HUNTER_GROUP)
		if orb.has_method("apply_sidescroll_realm"):
			orb.apply_sidescroll_realm(true)
		if orb.has_method("become_hunter"):
			orb.become_hunter()
		elif bool(orb.get("is_hunter")) != true:
			orb.set("is_hunter", true)
			if orb.has_method("apply_flight_state"):
				orb.apply_flight_state()
			orb.queue_redraw()
		if orb.has_method("note_remote_sync"):
			orb.note_remote_sync()
	_refresh_npc_visibility_for_local_client()


func _push_manhole_orb_npc_sync() -> void:
	if not multiplayer.is_server() or not _uses_manhole_sidescroll():
		return
	for peer_id in _manhole_sidescroll_remote_peer_ids():
		var sync: Dictionary = _collect_npc_sync_state(false, "manhole", int(peer_id))
		if sync["orb_positions"].is_empty() and sync["guard_positions"].is_empty():
			continue
		_emit_sync_npc_transforms_unreliable(sync, false, 1, int(peer_id))


func _ensure_manhole_sidescroll_guards_spawned() -> void:
	if not multiplayer.is_server() or not _uses_manhole_sidescroll():
		return
	for g in guards_container.get_children():
		if is_instance_valid(g) and g.is_in_group(MANHOLE_SIDESCROLL_GUARD_GROUP):
			return
	_spawn_manhole_sidescroll_guards()
	for peer_id in _peer_ids_in_manhole_sidescroll():
		_send_manhole_guards_keyframe_to_peer(int(peer_id))


func _is_manhole_sidescroll_guard_node(node: Node) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	return (
		node.is_in_group(MANHOLE_SIDESCROLL_GUARD_GROUP)
		or str(node.name).begins_with(MANHOLE_SIDESCROLL_GUARD_NAME_PREFIX)
		or str(node.name).begins_with(MANHOLE_TOWER_GUARD_NAME_PREFIX)
	)


func _is_sidescroll_side_guard_node(node: Node) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	return node.is_in_group(SIDESCROLL_SIDE_GUARD_GROUP) or str(node.name).begins_with(
		SIDE_GUARD_NAME_PREFIX
	)


func _is_sidescroll_realm_guard_node(node: Node) -> bool:
	return _is_manhole_sidescroll_guard_node(node) or _is_sidescroll_side_guard_node(node)


func _ensure_client_manhole_sidescroll_guard(guard_name: String, position: Vector2 = Vector2.ZERO) -> Node:
	if multiplayer.is_server():
		return null
	var g: Node = guards_container.get_node_or_null(guard_name)
	if g == null or not is_instance_valid(g):
		# Wait for GuardSpawner replication; do not add_child on clients (causes despawn desync).
		return null
	if position != Vector2.ZERO:
		g.position = position
	if not g.is_in_group(MANHOLE_SIDESCROLL_GUARD_GROUP):
		g.add_to_group(MANHOLE_SIDESCROLL_GUARD_GROUP)
	if str(guard_name).begins_with(MANHOLE_TOWER_GUARD_NAME_PREFIX):
		if g.has_method("set_tower_guard"):
			g.set_tower_guard(true)
	elif g.has_method("set_flying_guard"):
		g.set_flying_guard(true)
	if g.has_method("apply_collision_realm"):
		g.apply_collision_realm(true)
	return g


func _ensure_client_sidescroll_side_guard(item: Dictionary) -> Node:
	if multiplayer.is_server():
		return null
	var guard_name := str(item.get("name", ""))
	if guard_name.is_empty():
		return null
	var g: Node = guards_container.get_node_or_null(guard_name)
	if g == null or not is_instance_valid(g):
		return null
	if item.has("x") and item.has("y"):
		g.position = Vector2(float(item.get("x", 0.0)), float(item.get("y", 0.0)))
	if not g.is_in_group(SIDESCROLL_SIDE_GUARD_GROUP):
		g.add_to_group(SIDESCROLL_SIDE_GUARD_GROUP)
	if (
		g.has_method("set_side_guard_patrol")
		and item.has("left_x")
		and item.has("right_x")
		and item.has("deck_y")
	):
		g.set_side_guard_patrol(
			float(item.get("left_x", 0.0)),
			float(item.get("right_x", 0.0)),
			float(item.get("deck_y", 0.0))
		)
	if g.has_method("apply_collision_realm"):
		g.apply_collision_realm(true)
	return g


func _pack_manhole_sidescroll_guard_spawn() -> Array:
	var items: Array = []
	for g in guards_container.get_children():
		if not is_instance_valid(g) or not _is_manhole_sidescroll_guard_node(g):
			continue
		items.append({"name": g.name, "x": g.position.x, "y": g.position.y})
	return items


@rpc("reliable")
func sync_manhole_sidescroll_guards_spawn(items: Array) -> void:
	if multiplayer.is_server():
		return
	for item in items:
		var guard_name := str(item.get("name", ""))
		if guard_name.is_empty():
			continue
		var pos := Vector2(float(item.get("x", 0.0)), float(item.get("y", 0.0)))
		_ensure_client_manhole_sidescroll_guard(guard_name, pos)
	_refresh_npc_visibility_for_local_client()


@rpc("reliable")
func sync_sidescroll_side_guards_spawn(items: Array) -> void:
	if multiplayer.is_server():
		return
	for item in items:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		_ensure_client_sidescroll_side_guard(item)
	_refresh_npc_visibility_for_local_client()


func _send_manhole_guards_keyframe_to_peer(peer_id: int) -> void:
	if not multiplayer.is_server() or not _uses_manhole_sidescroll():
		return
	if int(peer_id) == multiplayer.get_unique_id():
		return
	var packed_spawn := _pack_manhole_sidescroll_guard_spawn()
	if not packed_spawn.is_empty():
		sync_manhole_sidescroll_guards_spawn.rpc_id(peer_id, packed_spawn)
	var side_spawn := _pack_sidescroll_side_guard_spawn()
	if not side_spawn.is_empty():
		sync_sidescroll_side_guards_spawn.rpc_id(peer_id, side_spawn)
	var sync: Dictionary = _collect_npc_sync_state(true, "manhole", int(peer_id))
	if sync["guard_positions"].is_empty() and sync["orb_positions"].is_empty():
		return
	_broadcast_npc_guard_roster("manhole", 1, int(peer_id))
	_emit_sync_npc_transforms_keyframe(sync, 1, int(peer_id))


func is_peer_in_manhole_sidescroll(peer_id: int) -> bool:
	return _uses_manhole_sidescroll() and _player_realm_for_peer(peer_id) == PlayerRealm.MANHOLE_SIDESCROLL


func _local_player_in_manhole_sidescroll() -> bool:
	if get_multiplayer() == null or multiplayer.multiplayer_peer == null:
		return false
	return is_peer_in_manhole_sidescroll(multiplayer.get_unique_id())


func _is_sidescroll_layout_ready() -> bool:
	if level_sidescroll == null or not is_instance_valid(level_sidescroll):
		return false
	if level_sidescroll.has_method("is_layout_ready"):
		return level_sidescroll.is_layout_ready()
	return true


func _local_player_views_sidescroll() -> bool:
	if not (_is_mission_sidescroll() or _local_player_in_manhole_sidescroll()):
		return false
	return _is_sidescroll_layout_ready()


func _party_coop_host_mission_view_active() -> bool:
	return (
		Lobby.should_show_party_host_ring()
		and Lobby.is_coop_mode()
		and _game_started
		and not _game_won
		and not _game_failed
		and not _mission_loading_visible
	)


func _party_host_show_envelope_counts_on_ring() -> bool:
	return _party_host_spectator_active() or (
		Lobby.should_show_party_host_ring() and Lobby.is_coop_mode() and _game_started
	)


func _spectator_view_peer_id() -> int:
	if _party_coop_host_mission_view_active() and _party_coop_host_camera_peer_id != 0:
		return _party_coop_host_camera_peer_id
	if get_multiplayer() != null and multiplayer.multiplayer_peer != null:
		return multiplayer.get_unique_id()
	return 0


func _spectator_in_manhole_sidescroll() -> bool:
	if _party_coop_host_mission_view_active() and _party_coop_host_camera_peer_id != 0:
		return is_peer_in_manhole_sidescroll(_party_coop_host_camera_peer_id)
	return _local_player_in_manhole_sidescroll()


func _spectator_views_sidescroll() -> bool:
	if _party_coop_host_mission_view_active():
		if not _is_sidescroll_layout_ready():
			return false
		if _is_mission_sidescroll():
			return true
		if _party_coop_host_camera_peer_id != 0:
			return is_peer_in_manhole_sidescroll(_party_coop_host_camera_peer_id)
		return false
	return _local_player_views_sidescroll()


func _finish_goal_center_for_peer(peer_id: int) -> Vector2:
	if _is_mission_sidescroll():
		if level_sidescroll != null and level_sidescroll.has_method("get_finish_position"):
			return level_sidescroll.get_finish_position()
	if _uses_manhole_sidescroll() and is_peer_in_manhole_sidescroll(peer_id):
		if level_sidescroll != null:
			var zone: Area2D = level_sidescroll.get_node_or_null("FinishZone") as Area2D
			if zone != null and is_instance_valid(zone):
				return zone.global_position
	if finish_zone != null and is_instance_valid(finish_zone):
		return finish_zone.global_position
	return _finish_goal_center()


func _peer_goal_progress_score(peer_id: int) -> float:
	if _player_eliminated.get(peer_id, false):
		return -1e20
	var player := players_container.get_node_or_null(str(peer_id)) as Node2D
	if player == null or not is_instance_valid(player):
		return -1e20
	var goal := _finish_goal_center_for_peer(peer_id)
	return -player.global_position.distance_squared_to(goal)


func _pick_party_coop_lead_peer_id() -> int:
	var best_peer := 0
	var best_score := -1e30
	for pid_v in Lobby.get_session_participant_peer_ids():
		var pid := int(pid_v)
		var score := _peer_goal_progress_score(pid)
		if score > best_score:
			best_score = score
			best_peer = pid
	return best_peer


func _update_party_coop_host_camera_target() -> void:
	if not _party_coop_host_mission_view_active():
		_party_coop_host_camera_peer_id = 0
		_party_coop_host_camera_next_check_msec = 0
		return
	var now := Time.get_ticks_msec()
	if _party_coop_host_camera_peer_id == 0:
		_party_coop_host_camera_peer_id = _pick_party_coop_lead_peer_id()
		_party_coop_host_camera_next_check_msec = now + PARTY_COOP_HOST_CAMERA_INTERVAL_MSEC
		if _party_coop_host_camera_peer_id != 0:
			_setup_mission_level()
		return
	if now < _party_coop_host_camera_next_check_msec:
		return
	var new_peer := _pick_party_coop_lead_peer_id()
	if new_peer != 0 and new_peer != _party_coop_host_camera_peer_id:
		_party_coop_host_camera_peer_id = new_peer
		_setup_mission_level()
	_party_coop_host_camera_next_check_msec = now + PARTY_COOP_HOST_CAMERA_INTERVAL_MSEC


func _on_sidescroll_layout_ready() -> void:
	_setup_mission_level()
	_update_local_control_interface()
	for child in players_container.get_children():
		if not is_instance_valid(child) or not child.name.is_valid_int():
			continue
		if _player_realm_for_peer(int(child.name)) != PlayerRealm.MANHOLE_SIDESCROLL:
			continue
		if child.has_method("apply_play_realm"):
			child.apply_play_realm(true)
	_refresh_player_visibility_for_local_client()
	_update_camera_follow_local_player()


func _viewport_world_size(include_camera_zoom: bool = false) -> Vector2:
	var vp := get_viewport()
	if vp == null:
		return DESIGN_VIEWPORT_SIZE
	var view_size := vp.get_visible_rect().size
	var canvas_scale := vp.get_canvas_transform().get_scale().abs()
	if canvas_scale.x > 0.0001 and canvas_scale.y > 0.0001:
		view_size = Vector2(view_size.x / canvas_scale.x, view_size.y / canvas_scale.y)
	if (
		include_camera_zoom
		and camera != null
		and camera.zoom.x > 0.001
		and camera.zoom.y > 0.001
	):
		view_size = Vector2(view_size.x / camera.zoom.x, view_size.y / camera.zoom.y)
	return view_size


func _design_letterbox_camera_zoom() -> Vector2:
	var view_size := _viewport_world_size(false)
	if view_size.x < 1.0 or view_size.y < 1.0:
		return Vector2.ONE
	var design_aspect := DESIGN_VIEWPORT_SIZE.x / DESIGN_VIEWPORT_SIZE.y
	var view_aspect := view_size.x / view_size.y
	if absf(view_aspect - design_aspect) < 0.001:
		return Vector2.ONE
	if view_aspect > design_aspect:
		var target_w := view_size.y * design_aspect
		return Vector2(view_size.x / target_w, 1.0)
	var target_h := view_size.x / design_aspect
	return Vector2(1.0, view_size.y / target_h)


func _sidescroll_camera_half_view() -> Vector2:
	var view_size := _viewport_world_size(true)
	# Oversized reports collapse manual clamp to world center (1400, 800); cap to design/world size.
	view_size.x = minf(view_size.x, DESIGN_VIEWPORT_SIZE.x)
	view_size.x = minf(view_size.x, SIDESCROLL_WORLD_SIZE.x)
	view_size.y = minf(view_size.y, DESIGN_VIEWPORT_SIZE.y)
	view_size.y = minf(view_size.y, SIDESCROLL_WORLD_SIZE.y)
	var half := view_size * 0.5
	var world_half := SIDESCROLL_WORLD_SIZE * 0.5
	return Vector2(
		minf(half.x, maxf(8.0, world_half.x - 8.0)),
		minf(half.y, maxf(8.0, world_half.y - 8.0))
	)


func _clamp_sidescroll_camera_position(target: Vector2, half: Vector2) -> Vector2:
	var min_x := half.x
	var max_x := SIDESCROLL_WORLD_SIZE.x - half.x
	var min_y := half.y
	var max_y := SIDESCROLL_WORLD_SIZE.y - half.y
	if min_x <= max_x:
		target.x = clampf(target.x, min_x, max_x)
	if min_y <= max_y:
		target.y = clampf(target.y, min_y, max_y)
	return target


func _active_finish_zone() -> Area2D:
	if _is_mission_sidescroll() and level_sidescroll != null and is_instance_valid(level_sidescroll):
		var z: Area2D = level_sidescroll.get_node_or_null("FinishZone") as Area2D
		if z != null:
			return z
	return finish_zone


func _wire_finish_zone(zone: Area2D) -> void:
	if zone == null or not is_instance_valid(zone):
		return
	if not zone.body_entered.is_connected(_on_finish_zone_body_entered):
		zone.body_entered.connect(_on_finish_zone_body_entered)
	if not zone.body_exited.is_connected(_on_finish_zone_body_exited):
		zone.body_exited.connect(_on_finish_zone_body_exited)


func _setup_mission_level() -> void:
	var mission4 := _is_mission_sidescroll()
	var manhole := _uses_manhole_sidescroll()
	var local_sidescroll := _spectator_views_sidescroll()
	if level != null:
		level.visible = not local_sidescroll
		level.process_mode = (
			Node.PROCESS_MODE_DISABLED if (mission4 or local_sidescroll) else Node.PROCESS_MODE_INHERIT
		)
	if level_sidescroll != null:
		level_sidescroll.visible = local_sidescroll
		if mission4:
			level_sidescroll.process_mode = Node.PROCESS_MODE_INHERIT
		elif manhole:
			if multiplayer.is_server():
				level_sidescroll.process_mode = (
					Node.PROCESS_MODE_INHERIT if _any_peer_in_manhole_sidescroll()
					else Node.PROCESS_MODE_DISABLED
				)
			else:
				level_sidescroll.process_mode = (
					Node.PROCESS_MODE_INHERIT if local_sidescroll else Node.PROCESS_MODE_DISABLED
				)
		else:
			level_sidescroll.process_mode = Node.PROCESS_MODE_DISABLED
	if fog_layer != null:
		fog_layer.visible = not local_sidescroll
	if _manhole_portals_root != null and is_instance_valid(_manhole_portals_root):
		_manhole_portals_root.visible = not local_sidescroll
	_update_camera_limits_for_mission()
	_refresh_player_visibility_for_local_client()
	_refresh_npc_visibility_for_local_client()


func _is_npc_origin_placeholder(node: Node2D) -> bool:
	if _is_mission_sidescroll() or _local_player_in_manhole_sidescroll():
		return false
	return node.position.length_squared() <= NPC_ORIGIN_PLACEHOLDER_RADIUS_SQ


func _npc_visible_for_local_client(node: Node) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	if multiplayer.is_server():
		return true
	if node is Node2D and _is_npc_origin_placeholder(node as Node2D):
		return false
	if node.has_method("is_remote_sync_stale") and node.is_remote_sync_stale():
		return false
	return true


func _refresh_npc_visibility_for_local_client() -> void:
	if get_multiplayer() == null or multiplayer.multiplayer_peer == null:
		return
	if not _uses_manhole_sidescroll():
		for child in guards_container.get_children():
			if is_instance_valid(child):
				child.visible = _npc_visible_for_local_client(child)
		for child in orbs_container.get_children():
			if is_instance_valid(child):
				child.visible = _npc_visible_for_local_client(child)
		return
	var in_manhole := _spectator_in_manhole_sidescroll()
	for child in guards_container.get_children():
		if not is_instance_valid(child):
			continue
		var realm_guard := _is_sidescroll_realm_guard_node(child)
		var realm_visible := realm_guard if in_manhole else not realm_guard
		child.visible = realm_visible and _npc_visible_for_local_client(child)
	for child in orbs_container.get_children():
		if not is_instance_valid(child):
			continue
		var manhole_orb := _is_manhole_sidescroll_orb_node(child)
		var realm_visible := manhole_orb if in_manhole else not manhole_orb
		child.visible = realm_visible and _npc_visible_for_local_client(child)


func _update_camera_limits_for_mission() -> void:
	if not camera:
		return
	if _spectator_views_sidescroll():
		# Tight Camera2D limits snap to world center on web; sidescroll follow clamps manually instead.
		camera.limit_enabled = false
		camera.limit_smoothed = false
		camera.position_smoothing_enabled = false
	else:
		camera.limit_enabled = true
		camera.position_smoothing_enabled = false
		camera.limit_left = -100000000
		camera.limit_top = -100000000
		camera.limit_right = 100000000
		camera.limit_bottom = 100000000


func _ensure_camera_on_game_root() -> void:
	if camera == null or camera.get_parent() == self:
		return
	var keep_global := camera.global_position
	camera.get_parent().remove_child(camera)
	add_child(camera)
	camera.global_position = keep_global


func _mission_time_limit_sec() -> float:
	if _is_mission_sidescroll():
		return MISSION4_TIME_LIMIT_SEC
	return MISSION_TIME_LIMIT_SEC


func _finish_zone_half_extents() -> Vector2:
	var zone := _active_finish_zone()
	if zone == null or not is_instance_valid(zone):
		return Vector2(100.0, 75.0)
	var shape_node: CollisionShape2D = zone.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null or shape_node.shape == null:
		return Vector2(100.0, 75.0)
	if shape_node.shape is RectangleShape2D:
		return (shape_node.shape as RectangleShape2D).size / 2.0
	return Vector2(100.0, 75.0)


func _random_finish_zone_position() -> Vector2:
	var rng := RandomNumberGenerator.new()
	rng.seed = Time.get_ticks_usec()
	var half := _finish_zone_half_extents()
	var x_min := maxf(LEVEL_PLAY_WIDTH * FINISH_ZONE_X_MIN_FRAC, half.x)
	var x_max := LEVEL_PLAY_WIDTH - half.x
	if x_min > x_max:
		x_min = x_max
	var y_min := half.y
	var y_max := LEVEL_PLAY_HEIGHT - half.y
	var safety_pad := maxf(half.x, half.y) + FINISH_SPAWN_OBSTACLE_PAD
	for _i in FINISH_SPAWN_ATTEMPTS:
		var candidate := Vector2(
			rng.randf_range(x_min, x_max),
			rng.randf_range(y_min, y_max)
		)
		if not _point_inside_any_obstacle_expand(candidate, safety_pad):
			return candidate
	# Fallback: nudge a random candidate to the nearest clear area.
	var fallback := Vector2(
		rng.randf_range(x_min, x_max),
		rng.randf_range(y_min, y_max)
	)
	var resolved := _resolve_point_outside_obstacles(fallback, safety_pad, rng)
	resolved.x = clampf(resolved.x, x_min, x_max)
	resolved.y = clampf(resolved.y, y_min, y_max)
	return resolved


@rpc("any_peer", "call_local", "reliable")
func set_finish_zone_position(pos: Vector2) -> void:
	if finish_zone and is_instance_valid(finish_zone):
		finish_zone.global_position = pos
	if _is_mission_sidescroll() and level_sidescroll != null:
		var side_zone: Area2D = level_sidescroll.get_node_or_null("FinishZone") as Area2D
		if side_zone != null:
			side_zone.global_position = pos


@rpc("any_peer", "call_local", "reliable")
func set_sidescroll_finish_zone_position(pos: Vector2) -> void:
	if level_sidescroll == null:
		return
	var side_zone: Area2D = level_sidescroll.get_node_or_null("FinishZone") as Area2D
	if side_zone != null:
		side_zone.global_position = pos


func flash_hit_screen() -> void:
	if not _hit_flash_rect:
		return
	_hit_flash_rect.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_hit_flash_rect, "modulate:a", 0.55, 0.05)
	tw.tween_property(_hit_flash_rect, "modulate:a", 0.0, 0.14)


func flash_eliminate_screen() -> void:
	if not _hit_flash_rect:
		return
	_hit_flash_rect.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_hit_flash_rect, "modulate:a", 0.58, 0.05)
	tw.tween_property(_hit_flash_rect, "modulate:a", 0.0, 0.1)
	tw.tween_property(_hit_flash_rect, "modulate:a", 0.58, 0.05)
	tw.tween_property(_hit_flash_rect, "modulate:a", 0.0, 0.16)


func _on_finish_zone_body_entered(body: Node2D) -> void:
	if body.get_parent() != players_container or not body.name.is_valid_int():
		return
	if _is_mission_sidescroll():
		return
	_players_in_finish[int(body.name)] = true
	_note_coop_mission_first_finisher(int(body.name))
	_check_win_condition()


func _on_finish_zone_body_exited(body: Node2D) -> void:
	if body.get_parent() != players_container or not body.name.is_valid_int():
		return
	if _is_mission_sidescroll():
		return
	_players_in_finish.erase(int(body.name))


func _on_sidescroll_finish_zone_body_entered(body: Node2D) -> void:
	if body.get_parent() != players_container or not body.name.is_valid_int():
		return
	var peer_id := int(body.name)
	if _is_mission_sidescroll():
		_players_in_finish[peer_id] = true
		_note_coop_mission_first_finisher(peer_id)
		_check_win_condition()


func _on_sidescroll_finish_zone_body_exited(body: Node2D) -> void:
	if body.get_parent() != players_container or not body.name.is_valid_int():
		return
	if _is_mission_sidescroll():
		_players_in_finish.erase(int(body.name))


func _note_coop_mission_first_finisher(peer_id: int) -> void:
	if not Lobby.is_coop_mode() or _coop_mission_first_finisher_peer_id != 0:
		return
	if not _can_player_activate_win_condition(peer_id):
		return
	_coop_mission_first_finisher_peer_id = peer_id


func _check_win_condition() -> void:
	if _game_won or _game_failed:
		return
	var mission: int = Lobby.selected_mission
	if mission == 1 or mission == 4:
		for pid in _players_in_finish:
			if _can_player_activate_win_condition(int(pid)):
				_game_won = true
				_emit_game_won()
				return
	elif Lobby.selected_mission_uses_briefcase():
		# Briefcase is with carrier; carrier in finish = briefcase in finish
		if not (
			_players_in_finish.has(_briefcase_carrier_peer_id)
			and _can_player_activate_win_condition(_briefcase_carrier_peer_id)
		):
			return
		if mission == 2:
			_game_won = true
			_emit_game_won()
			return
		# Mission 3: same as mission 2, but two Active players must be in the goal
		var active_in_finish := 0
		for pid in _players_in_finish:
			if _can_player_activate_win_condition(int(pid)):
				active_in_finish += 1
		if active_in_finish >= 2:
			_game_won = true
			_emit_game_won()


## True if this peer is on Active (mission) duty, not Support — any mode / player count.
func _peer_has_active_duty(peer_id: int) -> bool:
	var player_node: Node = players_container.get_node_or_null(str(peer_id))
	if player_node != null and player_node.get("duty_state") != null:
		return int(player_node.get("duty_state")) != 1
	var info: Variant = Lobby.players.get(peer_id, null)
	if info is Dictionary:
		if Lobby.is_full_game_mode():
			return Lobby.get_full_game_mission_state_for_peer(peer_id) != Lobby.FULL_GAME_MISSION_STATE_SUPPORT
		var role_name: String = str((info as Dictionary).get("role", "")).to_lower()
		if role_name.find("support") != -1:
			return false
	return true


func _can_player_activate_win_condition(peer_id: int) -> bool:
	if _player_eliminated.get(peer_id, true):
		return false
	return _peer_has_active_duty(peer_id)


@rpc("authority", "call_local", "reliable")
func start_game() -> void:
	print("start_game")
	if _game_started:
		return
	_game_started = true
	_party_coop_host_camera_peer_id = 0
	_party_coop_host_camera_next_check_msec = 0
	_setup_mission_level()
	if not multiplayer.is_server():
		return
	if level != null and level.has_method("ensure_obstacles_ready"):
		await level.ensure_obstacles_ready()
	if _is_mission_sidescroll() and level_sidescroll != null:
		if level_sidescroll.has_method("ensure_layout_ready"):
			await level_sidescroll.ensure_layout_ready()
		if level_sidescroll.has_method("get_finish_position"):
			set_finish_zone_position.rpc(level_sidescroll.get_finish_position())
		_spawn_sidescroll_envelopes()
	elif _uses_manhole_sidescroll():
		await _pregenerate_manhole_sidescroll_layout()
		set_finish_zone_position.rpc(_random_finish_zone_position())
	else:
		set_finish_zone_position.rpc(_random_finish_zone_position())
	_player_realm.clear()
	_manhole_portal_cooldown_until_msec.clear()
	_finish_ambush_hunters_done = false
	_player_used_f = {}
	_coop_quell_sabotage_armed = false
	_coop_quell_sabotage_trigger_msec = 0
	_coop_mission_first_finisher_peer_id = 0
	_player_used_m = {}
	_cloak_bonus_guard_seq = 0
	_used_spawn_positions.clear()
	_delayed_guard_effect_tasks.clear()
	_clear_all_bombs()
	_active_bomb_explosions.clear()
	_bomb_id_seq = 0
	_player_envelope_counts.clear()
	_collected_sidescroll_envelope_indices.clear()
	_sidescroll_guard_path_seed = 0
	_player_extra_strike_capacity.clear()
	_sidescroll_guard_path_seed = randi()
	var idx := 0
	for peer_id in Lobby.get_session_participant_peer_ids():
		_player_strikes[peer_id] = 0
		_player_immune_until[peer_id] = 0
		_player_eliminated[peer_id] = false
		_player_touching_orb_prev[peer_id] = false
		_player_envelope_counts[peer_id] = 0
		_spawn_player(int(peer_id), idx)
		idx += 1
	if _is_mission_sidescroll():
		_spawn_mission4_flying_guards()
		_spawn_sidescroll_side_guards()
	elif _uses_manhole_sidescroll():
		_spawn_guards()
		_schedule_next_random_swivel_time()
		_spawn_orbs()
		_ensure_manhole_sidescroll_orbs_spawned()
		_spawn_envelopes()
		if Lobby.selected_mission_uses_briefcase():
			_spawn_briefcase()
		for peer_id in Lobby.get_session_participant_peer_ids():
			_player_realm[int(peer_id)] = PlayerRealm.TOPDOWN
		var manhole_positions := _roll_manhole_portal_positions()
		sync_manhole_portal_positions.rpc(manhole_positions["left"], manhole_positions["right"])
		_refresh_local_level_visibility()
		_refresh_player_visibility_for_local_client()
	else:
		_spawn_guards()
		_schedule_next_random_swivel_time()
		_spawn_orbs()
		_spawn_envelopes()
		if Lobby.selected_mission_uses_briefcase():
			_spawn_briefcase()
	_mission_deadline_msec = Time.get_ticks_msec() + int(_mission_time_limit_sec() * 1000.0)
	_mission_timer_sync_last_sent_sec = _mission_remaining_ms() / 1000
	_sync_all_npc_guard_rosters_to_clients()
	_broadcast_mission_timer_remaining(true)
	_hide_mission_loading_overlay()
	_refresh_party_host_ring_overlay()
	if Lobby.is_coop_mode() and multiplayer.is_server():
		_apply_coop_mission_loadout()
		_prepare_coop_quell_sabotage_on_mission_start()


func _mission_remaining_ms() -> int:
	if _mission_deadline_msec <= 0:
		return 0
	return maxi(0, _mission_deadline_msec - Time.get_ticks_msec())


func _apply_client_mission_timer_remaining(remaining_ms: int) -> void:
	_mission_deadline_msec = Time.get_ticks_msec() + maxi(0, remaining_ms)


func _broadcast_mission_timer_remaining(force: bool = false) -> void:
	if get_multiplayer() == null or multiplayer.multiplayer_peer == null:
		return
	if not multiplayer.is_server() or Lobby.get_session_participant_count() <= 0:
		return
	if not _game_started or _game_won or _game_failed or _mission_deadline_msec <= 0:
		return
	var remaining_ms := _mission_remaining_ms()
	var remaining_sec := remaining_ms / 1000
	if not force and remaining_sec == _mission_timer_sync_last_sent_sec:
		return
	_mission_timer_sync_last_sent_sec = remaining_sec
	sync_mission_timer_remaining.rpc(remaining_ms)


func _try_sync_mission_timer_to_clients() -> void:
	_broadcast_mission_timer_remaining(false)


@rpc("reliable")
func sync_mission_timer_remaining(remaining_ms: int) -> void:
	if multiplayer.is_server():
		return
	var first_sync := _mission_deadline_msec <= 0 and remaining_ms > 0
	_apply_client_mission_timer_remaining(remaining_ms)
	if first_sync:
		if _uses_manhole_sidescroll():
			if _manhole_portals_root == null or not is_instance_valid(_manhole_portals_root):
				_setup_manhole_portals()
			for peer_id in Lobby.get_session_participant_peer_ids():
				if not _player_realm.has(int(peer_id)):
					_player_realm[int(peer_id)] = PlayerRealm.TOPDOWN
		_setup_mission_level()
		_game_started = true
		_hide_mission_loading_overlay()


func _mission_loading_title_text() -> String:
	if _is_mission_sidescroll():
		return "Mission 4 — Lode Runner climb"
	return "Mission %d" % Lobby.selected_mission


func _show_mission_loading_overlay() -> void:
	if _mission_deadline_msec > 0:
		return
	_mission_loading_visible = true
	if mission_loading_layer:
		mission_loading_layer.visible = true
	if mission_loading_mission_label:
		mission_loading_mission_label.text = _mission_loading_title_text()
	_refresh_mission_loading_status_text()


func _hide_mission_loading_overlay() -> void:
	_mission_loading_visible = false
	if mission_loading_layer:
		mission_loading_layer.visible = false
	if Lobby.should_show_party_host_ring():
		_refresh_party_host_ring_overlay()


func _refresh_mission_loading_status_text() -> void:
	if not _mission_loading_visible or mission_loading_status_label == null:
		return
	var dots := ".".repeat(int(Time.get_ticks_msec() / 420) % 4)
	var base := "Preparing world"
	if multiplayer.multiplayer_peer != null and Lobby.get_session_participant_count() > 0:
		base = "Waiting for players"
	mission_loading_status_label.text = base + dots


func is_full_game_suppressor_first_pick_hunters_blocked_this_mission(peer_id: int) -> bool:
	if Lobby.is_single_mission_like():
		return false
	if int(peer_id) != Lobby.full_game_suppressor_first_pick_peer_id:
		return false
	if _mission_deadline_msec <= 0:
		return false
	var mission_limit_ms: int = int(MISSION_TIME_LIMIT_SEC * 1000.0)
	var remaining_ms: int = maxi(0, _mission_deadline_msec - Time.get_ticks_msec())
	var elapsed_ms: int = mission_limit_ms - remaining_ms
	return elapsed_ms < 30000


func _schedule_next_random_swivel_time() -> void:
	_next_random_swivel_time_msec = Time.get_ticks_msec() + randi_range(1000, 60000)


func _try_trigger_random_guard_swivel() -> void:
	if _game_won or _game_failed:
		return
	var candidates: Array = []
	for g in guards_container.get_children():
		if is_instance_valid(g) and g.has_method("can_begin_swivel") and g.can_begin_swivel():
			if _uses_manhole_sidescroll() and _is_sidescroll_realm_guard_node(g):
				continue
			candidates.append(g)
	if candidates.is_empty():
		return
	var pick: Node = candidates[randi_range(0, candidates.size() - 1)]
	if pick.has_method("begin_swivel"):
		pick.begin_swivel()


func request_guard_swivel_near_players() -> void:
	if multiplayer.multiplayer_peer != null and not multiplayer.is_server():
		request_guard_swivel_near_players_server.rpc_id(1)
		return
	_try_begin_swivel_for_guard_near_any_player()


@rpc("any_peer", "reliable")
func request_guard_swivel_near_players_server() -> void:
	if not multiplayer.is_server():
		return
	var from_peer: int = multiplayer.get_remote_sender_id()
	if not _can_peer_trigger_hybrid_mission_ability(from_peer):
		return
	_try_begin_swivel_for_guard_near_any_player()


func _peer_is_hybrid(peer_id: int) -> bool:
	var pid: int = int(peer_id)
	var player_node: Node = players_container.get_node_or_null(str(pid))
	if player_node != null and player_node.get("origin_state") != null:
		return int(player_node.get("origin_state")) != 0
	if Lobby.is_full_game_mode():
		return Lobby.is_hybrid_primary_state(Lobby.get_primary_state_for_peer(pid))
	var info: Variant = Lobby.players.get(pid, null)
	if info is Dictionary:
		return str((info as Dictionary).get("role", "")).to_lower().find("hybrid") != -1
	return false


func _hybrid_total_envelope_count() -> int:
	var total: int = 0
	for peer_id in Lobby.get_session_participant_peer_ids():
		var pid: int = int(peer_id)
		if not _peer_is_hybrid(pid):
			continue
		total += int(_player_envelope_counts.get(pid, _player_envelope_counts.get(peer_id, 0)))
	return total


func hybrid_support_hunters_unlocked_mission3() -> bool:
	if Lobby.selected_mission != 3:
		return false
	return _hybrid_total_envelope_count() >= MISSION3_HYBRID_SUPPORT_HUNTER_ENVELOPE_THRESHOLD


func hybrid_active_fail_artifacts_unlocked() -> bool:
	return _hybrid_total_envelope_count() >= HYBRID_ACTIVE_FAIL_ARTIFACT_THRESHOLD


func _mission_has_artifacts() -> bool:
	return not _is_mission_sidescroll()


func _peer_is_hybrid_support(peer_id: int) -> bool:
	var pid: int = int(peer_id)
	var player_node: Node = players_container.get_node_or_null(str(pid))
	if player_node != null and player_node.get("origin_state") != null:
		var origin_state: int = int(player_node.get("origin_state"))
		var duty_state: int = int(player_node.get("duty_state")) if player_node.get("duty_state") != null else 0
		return origin_state != 0 and duty_state == 1
	if Lobby.is_full_game_mode():
		return (
			Lobby.is_hybrid_primary_state(Lobby.get_primary_state_for_peer(pid))
			and Lobby.get_full_game_mission_state_for_peer(pid) == Lobby.FULL_GAME_MISSION_STATE_SUPPORT
		)
	var info: Variant = Lobby.players.get(pid, null)
	if info is Dictionary:
		var role_name: String = str((info as Dictionary).get("role", "")).to_lower()
		return role_name.find("hybrid") != -1 and role_name.find("support") != -1
	return false


func _peer_is_hybrid_active(peer_id: int) -> bool:
	return _peer_is_hybrid(peer_id) and not _peer_is_hybrid_support(peer_id)


func can_peer_activate_sidescroll_hunters(peer_id: int) -> bool:
	# Active hybrid only: T converts all manhole orbs to sidescroll hunters.
	if int(peer_id) == 0 or not _uses_manhole_sidescroll():
		return false
	if not _peer_is_hybrid_active(peer_id):
		return false
	if Lobby.is_peer_suppressed_basic_hybrid(peer_id):
		return false
	if _is_full_game_round4_hybrid_ability_disabled():
		return false
	if not hybrid_active_fail_artifacts_unlocked():
		return false
	return true


func can_peer_activate_topdown_hunters(peer_id: int) -> bool:
	if _can_peer_trigger_hybrid_mission_ability(peer_id):
		if _is_full_game_round4_hybrid_ability_disabled():
			return false
		if not hybrid_active_fail_artifacts_unlocked():
			return false
		return true
	if not hybrid_support_hunters_unlocked_mission3():
		return false
	return _peer_is_hybrid_support(peer_id)


func can_peer_activate_hunters(peer_id: int) -> bool:
	return (
		can_peer_activate_topdown_hunters(peer_id)
		or can_peer_activate_sidescroll_hunters(peer_id)
	)


func _can_peer_trigger_hybrid_mission_ability(peer_id: int) -> bool:
	if peer_id == 0:
		return false
	if Lobby.is_peer_suppressed_basic_hybrid(peer_id):
		return false
	if _is_full_game_round4_hybrid_ability_disabled():
		return false
	var player_node: Node = players_container.get_node_or_null(str(peer_id))
	if player_node != null and player_node.get("origin_state") != null:
		var origin_state: int = int(player_node.get("origin_state"))
		var duty_state: int = int(player_node.get("duty_state")) if player_node.get("duty_state") != null else 0
		return origin_state != 0 and duty_state == 0
	var info: Variant = Lobby.players.get(peer_id, null)
	if info is Dictionary:
		if Lobby.is_full_game_mode():
			return (
				Lobby.is_hybrid_primary_state(Lobby.get_primary_state_for_peer(peer_id))
				and Lobby.get_full_game_mission_state_for_peer(peer_id) != Lobby.FULL_GAME_MISSION_STATE_SUPPORT
			)
		var role_name: String = str((info as Dictionary).get("role", "")).to_lower()
		var is_hybrid: bool = role_name.find("hybrid") != -1
		var is_support: bool = role_name.find("support") != -1
		return is_hybrid and not is_support
	return false


func _is_full_game_round4_hybrid_ability_disabled() -> bool:
	if Lobby.is_single_mission_like():
		return false
	var player_count: int = Lobby.get_session_participant_count()
	# Round 4 only, and only for 7-10 player full-game matches.
	if player_count < 7 or player_count > 10 or Lobby.full_game_rounds_completed != 3:
		return false
	return _count_full_game_active_hybrids() < 2


func _count_full_game_active_hybrids() -> int:
	var active_hybrid_count: int = 0
	for pid_v in Lobby.get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		if not Lobby.is_hybrid_primary_state(Lobby.get_primary_state_for_peer(pid)):
			continue
		if Lobby.get_full_game_mission_state_for_peer(pid) == Lobby.FULL_GAME_MISSION_STATE_SUPPORT:
			continue
		active_hybrid_count += 1
	return active_hybrid_count


func _try_begin_swivel_for_guard_near_any_player() -> void:
	if not _game_started or _game_won or _game_failed:
		return
	var candidates: Array = []
	for g in guards_container.get_children():
		if not is_instance_valid(g):
			continue
		if not g.has_method("can_begin_swivel") or not g.can_begin_swivel():
			continue
		var trigger_r: float = SWIVEL_TRIGGER_PROXIMITY_DISTANCE
		if g.has_method("is_elite_orange_guard") and g.is_elite_orange_guard():
			trigger_r += SWIVEL_TRIGGER_PROXIMITY_ELITE_EXTRA
		var max_d_sq: float = trigger_r * trigger_r
		var gp: Vector2 = (g as Node2D).global_position
		var near_any := false
		for child in players_container.get_children():
			var pl: CharacterBody2D = child as CharacterBody2D
			if not pl or not is_instance_valid(pl):
				continue
			if pl.get("eliminated") and pl.eliminated:
				continue
			if gp.distance_squared_to(pl.global_position) <= max_d_sq:
				near_any = true
				break
		if near_any:
			candidates.append(g)
	if candidates.is_empty():
		return
	var pick: Node = candidates[randi_range(0, candidates.size() - 1)]
	if pick.has_method("begin_swivel"):
		pick.begin_swivel()


func schedule_player_guard_effect_delayed(effect_kind: String, peer_id: int) -> void:
	if not multiplayer.is_server() or not _game_started or _game_won or _game_failed:
		return
	if _player_eliminated.get(peer_id, true):
		return
	var delay_sec := _runtime_rng.randf_range(0.0, GUARD_EFFECT_DELAY_MAX_SEC)
	var due_msec := Time.get_ticks_msec() + int(round(delay_sec * 1000.0))
	_delayed_guard_effect_tasks.append({
		"kind": effect_kind,
		"peer_id": peer_id,
		"due_msec": due_msec,
	})


func cancel_player_guard_effect_delayed(effect_kind: String, peer_id: int) -> void:
	if not multiplayer.is_server() or _delayed_guard_effect_tasks.is_empty():
		return
	var remaining: Array = []
	for task in _delayed_guard_effect_tasks:
		if typeof(task) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = task
		var kind: String = str(d.get("kind", ""))
		var task_peer_id: int = int(d.get("peer_id", 0))
		if kind == effect_kind and task_peer_id == peer_id:
			continue
		remaining.append(task)
	_delayed_guard_effect_tasks = remaining


func _process_delayed_guard_effect_tasks() -> void:
	if not multiplayer.is_server():
		return
	if _delayed_guard_effect_tasks.is_empty():
		return
	var now_msec := Time.get_ticks_msec()
	var remaining: Array = []
	for task in _delayed_guard_effect_tasks:
		if typeof(task) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = task
		var due: int = int(d.get("due_msec", 0))
		if now_msec < due:
			remaining.append(task)
			continue
		var kind: String = str(d.get("kind", ""))
		var peer_id: int = int(d.get("peer_id", 0))
		match kind:
			"sprint_start":
				apply_sprint_start_elite_roll(peer_id)
			"bomb_fuse":
				_resolve_bomb_explosion(d)
			_:
				pass
	_delayed_guard_effect_tasks = remaining


@rpc("any_peer", "reliable")
func request_schedule_player_guard_effect_delayed(effect_kind: String) -> void:
	if not multiplayer.is_server():
		return
	schedule_player_guard_effect_delayed(effect_kind, multiplayer.get_remote_sender_id())


@rpc("any_peer", "reliable")
func request_cancel_player_guard_effect_delayed(effect_kind: String) -> void:
	if not multiplayer.is_server():
		return
	cancel_player_guard_effect_delayed(effect_kind, multiplayer.get_remote_sender_id())


## Sprint-start effect: nearby guard may become orange elite and/or swivel. Tower guards are never elite candidates.
func apply_sprint_start_elite_roll(peer_id: int) -> void:
	if not multiplayer.is_server() or not _game_started or _game_won or _game_failed:
		return
	if _player_eliminated.get(peer_id, true):
		return
	var player_node: Node2D = players_container.get_node_or_null(str(peer_id)) as Node2D
	if player_node == null or not is_instance_valid(player_node):
		return
	if _runtime_rng.randf() <= SPRINT_START_ELITE_CHANCE:
		var max_d_sq: float = SPRINT_START_ELITE_RADIUS * SPRINT_START_ELITE_RADIUS
		var candidates: Array = []
		for g in guards_container.get_children():
			if not is_instance_valid(g):
				continue
			# Rule: sprinting must never promote a tower guard to elite.
			if g.has_method("is_tower_guard") and g.is_tower_guard():
				continue
			if g.has_method("is_elite_orange_guard") and g.is_elite_orange_guard():
				continue
			var gp: Vector2 = (g as Node2D).global_position
			if gp.distance_squared_to(player_node.global_position) <= max_d_sq:
				candidates.append(g)
		if not candidates.is_empty():
			var pick: Node = candidates[_runtime_rng.randi_range(0, candidates.size() - 1)]
			if pick.has_method("set_elite_orange"):
				pick.set_elite_orange(true)
	if _runtime_rng.randf() <= SPRINT_START_SWIVEL_CHANCE:
		var swivel_max_d_sq: float = SPRINT_START_SWIVEL_RADIUS * SPRINT_START_SWIVEL_RADIUS
		var swivel_candidates: Array = []
		for g in guards_container.get_children():
			if not is_instance_valid(g):
				continue
			if not g.has_method("can_begin_swivel") or not g.can_begin_swivel():
				continue
			var gp2: Vector2 = (g as Node2D).global_position
			if gp2.distance_squared_to(player_node.global_position) <= swivel_max_d_sq:
				swivel_candidates.append(g)
		if not swivel_candidates.is_empty():
			var swivel_pick: Node = swivel_candidates[_runtime_rng.randi_range(0, swivel_candidates.size() - 1)]
			if swivel_pick.has_method("begin_swivel"):
				swivel_pick.begin_swivel()


@rpc("any_peer", "reliable")
func request_sprint_start_elite_roll() -> void:
	if not multiplayer.is_server():
		return
	schedule_player_guard_effect_delayed("sprint_start", multiplayer.get_remote_sender_id())


func _level_num_mobile_guards() -> int:
	return maxi(0, _level_num_guards - _level_num_tower_guards)


func _configure_guard_counts_for_difficulty() -> void:
	_level_num_guards = BASE_NUM_GUARDS
	_level_num_elite_guards = BASE_NUM_ORANGE_ELITE_GUARDS
	_level_num_tower_guards = NUM_TOWER_GUARDS
	_level_num_flying_guards = BASE_NUM_FLYING_GUARDS
	_level_num_manhole_flying_guards = 10
	var difficulty_name: String = "Normal"
	if not Lobby.is_coop_mode():
		difficulty_name = Lobby.normalize_lobby_difficulty(Lobby.lobby_difficulty)
	match difficulty_name:
		"Easy":
			_level_num_guards -= 6
			_level_num_elite_guards -= 1
			_level_num_flying_guards -= 2
			_level_num_manhole_flying_guards = 8
			_level_num_tower_guards -= 1
			_level_num_guards -= 1
		"Hard":
			_level_num_guards += 5
			_level_num_elite_guards += 2
			_level_num_flying_guards += 2
			_level_num_manhole_flying_guards = 12
		_:
			_level_num_tower_guards -= 1
			_level_num_guards -= 1
	_level_num_elite_guards -= 1
	var min_guards: int = _level_num_tower_guards + 1
	_level_num_guards = maxi(_level_num_guards, min_guards)
	var mobile: int = _level_num_mobile_guards()
	_level_num_elite_guards = clampi(_level_num_elite_guards, 0, mobile)
	_level_num_flying_guards = clampi(_level_num_flying_guards, 0, _level_num_guards)
	_apply_coop_level_guard_bonuses()


func _apply_coop_level_guard_bonuses() -> void:
	if not Lobby.is_coop_mode():
		return
	var level: int = maxi(1, Lobby.coop_level)
	if level <= 1:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = Lobby.coop_guard_bonus_seed
	for _step in range(level - 1):
		match rng.randi() % 3:
			0:
				_level_num_flying_guards += 2
			1:
				_level_num_tower_guards += 2
				_level_num_guards += 2
			2:
				_level_num_flying_guards += 1
				_level_num_tower_guards += 1
				_level_num_guards += 1
	_level_num_flying_guards = clampi(_level_num_flying_guards, 0, _level_num_guards)
	var min_guards: int = _level_num_tower_guards + 1
	_level_num_guards = maxi(_level_num_guards, min_guards)


func _is_tower_guard_index(guard_index: int) -> bool:
	return guard_index >= _level_num_guards - _level_num_tower_guards


func _is_elite_guard_index(guard_index: int) -> bool:
	if _is_tower_guard_index(guard_index):
		return false
	var mobile: int = _level_num_mobile_guards()
	var elite_total := mini(_level_num_elite_guards, mobile)
	if elite_total <= 0:
		return false
	if elite_total == 1:
		return guard_index == mobile / 2
	# Spread elite guards across mobile guards only (tower slots excluded).
	var step := float(mobile - 1) / float(elite_total - 1)
	for e in elite_total:
		var idx := int(round(float(e) * step))
		if guard_index == idx:
			return true
	return false


func _is_flying_guard_index(guard_index: int) -> bool:
	if _is_tower_guard_index(guard_index):
		return false
	var flying_total := mini(_level_num_flying_guards, _level_num_guards)
	if flying_total <= 0:
		return false
	var chosen: Array[int] = []
	var step := float(_level_num_guards) / float(flying_total)
	for f in flying_total:
		var idx := int(floor((float(f) + 0.5) * step))
		idx = clampi(idx, 0, _level_num_guards - 1)
		# Keep flying guards visually distinct from orange elites and tower sentries.
		while (_is_elite_guard_index(idx) or _is_tower_guard_index(idx)) and chosen.size() < _level_num_guards:
			idx = (idx + 1) % _level_num_guards
		chosen.append(idx)
	for pick in chosen:
		if guard_index == pick:
			return true
	return false


func _spawn_guards() -> void:
	if not multiplayer.is_server():
		return
	_configure_guard_counts_for_difficulty()
	for i in _level_num_guards:
		var path: Array = _make_guard_patrol_path(i)
		var guard := GUARD_SCENE.instantiate()
		guard.name = "Guard%d" % i
		guard.position = path[0]
		guard.set_waypoints(path)
		if _is_tower_guard_index(i) and guard.has_method("set_tower_guard"):
			guard.set_tower_guard(true)
		else:
			if _is_elite_guard_index(i) and guard.has_method("set_elite_orange"):
				guard.set_elite_orange(true)
			if _is_flying_guard_index(i) and guard.has_method("set_flying_guard"):
				guard.set_flying_guard(true)
		guards_container.add_child(guard)
		guard.set_multiplayer_authority(1)
		if guard.has_method("apply_collision_realm"):
			guard.apply_collision_realm(false)


func _spawn_mission4_flying_guards() -> void:
	if not multiplayer.is_server():
		return
	for i in MISSION4_NUM_FLYING_GUARDS:
		var path: Array = _make_sidescroll_flying_guard_patrol_path(i)
		var guard := GUARD_SCENE.instantiate()
		guard.name = "Guard%d" % i
		guard.position = path[0]
		guard.set_waypoints(path)
		if guard.has_method("set_flying_guard"):
			guard.set_flying_guard(true)
		guards_container.add_child(guard)
		guard.set_multiplayer_authority(1)
		if guard.has_method("apply_collision_realm"):
			guard.apply_collision_realm(true)
	_schedule_next_random_swivel_time()
	_sync_all_npc_guard_rosters_to_clients()


func _spawn_manhole_sidescroll_guards() -> void:
	if not multiplayer.is_server() or not _uses_manhole_sidescroll():
		return
	_configure_guard_counts_for_difficulty()
	for i in _level_num_manhole_flying_guards:
		var path: Array = _make_sidescroll_flying_guard_patrol_path(i)
		var guard := GUARD_SCENE.instantiate()
		guard.name = "ManholeFlyGuard%d" % i
		guard.position = path[0]
		guard.set_waypoints(path)
		if guard.has_method("set_flying_guard"):
			guard.set_flying_guard(true)
		guard.add_to_group(MANHOLE_SIDESCROLL_GUARD_GROUP)
		guards_container.add_child(guard)
		guard.set_multiplayer_authority(1)
		if guard.has_method("apply_collision_realm"):
			guard.apply_collision_realm(true)
	_spawn_manhole_sidescroll_tower_guard_if_rolled()
	sync_manhole_sidescroll_guards_spawn.rpc(_pack_manhole_sidescroll_guard_spawn())
	_sync_all_npc_guard_rosters_to_clients()


func _spawn_manhole_sidescroll_tower_guard_if_rolled() -> void:
	var rng := RandomNumberGenerator.new()
	if _sidescroll_guard_path_seed == 0:
		_sidescroll_guard_path_seed = randi()
	rng.seed = _sidescroll_guard_path_seed + 837291
	if rng.randf() >= MANHOLE_SIDESCROLL_TOWER_GUARD_CHANCE:
		return
	var x_min := _sidescroll_patrol_x_min()
	var x_max := _sidescroll_patrol_x_max()
	var y_min := _sidescroll_patrol_y_min()
	var y_max := _sidescroll_patrol_y_max()
	var third_w := (x_max - x_min) / 3.0
	var center_x_lo := x_min + third_w
	var center_x_hi := x_min + third_w * 2.0
	var third_h := (y_max - y_min) / 3.0
	var center_y_lo := y_min + third_h
	var center_y_hi := y_min + third_h * 2.0
	var start_center := _sidescroll_start_center()
	var spawn_pos := Vector2((center_x_lo + center_x_hi) * 0.5, (center_y_lo + center_y_hi) * 0.5)
	var picked := false
	if level_sidescroll != null and level_sidescroll.has_method("collect_side_guard_patrol_slots"):
		if level_sidescroll.has_method("is_layout_ready") and level_sidescroll.is_layout_ready():
			var center_slots: Array = []
			for slot in _filter_side_guard_slots_for_spawn(
				level_sidescroll.collect_side_guard_patrol_slots()
			):
				var center := _side_guard_slot_center(slot)
				if center.x < center_x_lo or center.x > center_x_hi:
					continue
				if center.y < center_y_lo or center.y > center_y_hi:
					continue
				center_slots.append(slot)
			if not center_slots.is_empty():
				var pick: Dictionary = center_slots[rng.randi_range(0, center_slots.size() - 1)]
				var slot_center := _side_guard_slot_center(pick)
				spawn_pos = Vector2(slot_center.x, float(pick.get("deck_y", slot_center.y)))
				picked = true
	if not picked:
		for _i in 64:
			var pos := Vector2(
				rng.randf_range(center_x_lo, center_x_hi),
				rng.randf_range(center_y_lo, center_y_hi)
			)
			if pos.distance_to(start_center) >= GUARD_MIN_DISTANCE_FROM_START * 0.75:
				spawn_pos = pos
				break
	var guard := GUARD_SCENE.instantiate()
	guard.name = MANHOLE_TOWER_GUARD_NAME
	guard.position = spawn_pos
	if guard.has_method("set_tower_guard"):
		guard.set_tower_guard(true)
	guard.add_to_group(MANHOLE_SIDESCROLL_GUARD_GROUP)
	guards_container.add_child(guard)
	guard.set_multiplayer_authority(1)
	if guard.has_method("apply_collision_realm"):
		guard.apply_collision_realm(true)


func _ensure_sidescroll_side_guards_spawned() -> void:
	if not multiplayer.is_server():
		return
	for g in guards_container.get_children():
		if is_instance_valid(g) and _is_sidescroll_side_guard_node(g):
			return
	_spawn_sidescroll_side_guards()


func _sidescroll_side_guard_spawn_cap() -> int:
	if _is_mission_sidescroll():
		return MISSION4_NUM_SIDE_GUARDS
	return MANHOLE_NUM_SIDE_GUARDS


func _pack_sidescroll_side_guard_spawn() -> Array:
	var items: Array = []
	for child in guards_container.get_children():
		if not is_instance_valid(child) or not _is_sidescroll_side_guard_node(child):
			continue
		var g := child as Node2D
		if g == null:
			continue
		var left_x := 0.0
		var right_x := 0.0
		var deck_y: float = g.position.y
		if g.has_method("get_side_guard_patrol_bounds"):
			var bounds: Vector3 = g.get_side_guard_patrol_bounds()
			left_x = bounds.x
			right_x = bounds.y
			deck_y = bounds.z
		items.append({
			"name": g.name,
			"x": g.position.x,
			"y": g.position.y,
			"left_x": left_x,
			"right_x": right_x,
			"deck_y": deck_y,
		})
	return items


func _side_guard_slot_center(slot: Dictionary) -> Vector2:
	return Vector2(
		(float(slot.get("left_x", 0.0)) + float(slot.get("right_x", 0.0))) * 0.5,
		float(slot.get("deck_y", 0.0))
	)


func _filter_side_guard_slots_for_spawn(slots: Array) -> Array:
	var start_center := _sidescroll_start_center()
	var out: Array = []
	for slot in slots:
		if typeof(slot) != TYPE_DICTIONARY:
			continue
		if _side_guard_slot_center(slot).distance_to(start_center) < GUARD_MIN_DISTANCE_FROM_START:
			continue
		out.append(slot)
	return out


func _pick_even_side_guard_slots(slots: Array, count: int, rng: RandomNumberGenerator) -> Array:
	if count <= 0 or slots.is_empty():
		return []
	if count >= slots.size():
		return slots.duplicate()
	var x_min := _sidescroll_patrol_x_min()
	var x_max := _sidescroll_patrol_x_max()
	var y_min := _sidescroll_patrol_y_min()
	var y_max := _sidescroll_patrol_y_max()
	var patrol_w := maxf(x_max - x_min, 1.0)
	var patrol_h := maxf(y_max - y_min, 1.0)
	var buckets: Dictionary = {}
	for slot in slots:
		var center := _side_guard_slot_center(slot)
		var col := clampi(
			int(floor((center.x - x_min) / patrol_w * float(SIDE_GUARD_SPAWN_GRID_COLS))),
			0,
			SIDE_GUARD_SPAWN_GRID_COLS - 1
		)
		var row := clampi(
			int(floor((center.y - y_min) / patrol_h * float(SIDE_GUARD_SPAWN_GRID_ROWS))),
			0,
			SIDE_GUARD_SPAWN_GRID_ROWS - 1
		)
		var key := "%d,%d" % [col, row]
		if not buckets.has(key):
			buckets[key] = []
		(buckets[key] as Array).append(slot)
	var keys: Array = buckets.keys()
	for i in range(keys.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = keys[i]
		keys[i] = keys[j]
		keys[j] = tmp
	var picked: Array = []
	var used: Dictionary = {}
	for key in keys:
		if picked.size() >= count:
			break
		var bucket: Array = buckets[key]
		if bucket.is_empty():
			continue
		var slot: Dictionary = bucket[rng.randi_range(0, bucket.size() - 1)]
		var slot_id := "%f,%f" % [slot.get("left_x"), slot.get("deck_y")]
		if used.has(slot_id):
			continue
		used[slot_id] = true
		picked.append(slot)
	var remaining: Array = []
	for slot in slots:
		var slot_id := "%f,%f" % [slot.get("left_x"), slot.get("deck_y")]
		if not used.has(slot_id):
			remaining.append(slot)
	while picked.size() < count and not remaining.is_empty():
		var best_idx := 0
		var best_score := -1.0
		for i in remaining.size():
			var center := _side_guard_slot_center(remaining[i])
			var min_dist_sq := 1e18
			for chosen in picked:
				min_dist_sq = minf(min_dist_sq, center.distance_squared_to(_side_guard_slot_center(chosen)))
			var score := min_dist_sq + rng.randf_range(0.0, 4000.0)
			if score > best_score:
				best_score = score
				best_idx = i
		var pick: Dictionary = remaining[best_idx]
		remaining.remove_at(best_idx)
		picked.append(pick)
	return picked


func _spawn_sidescroll_side_guards() -> void:
	if not multiplayer.is_server():
		return
	if level_sidescroll == null or not level_sidescroll.has_method("collect_side_guard_patrol_slots"):
		return
	if level_sidescroll.has_method("is_layout_ready") and not level_sidescroll.is_layout_ready():
		return
	var slots: Array = _filter_side_guard_slots_for_spawn(
		level_sidescroll.collect_side_guard_patrol_slots()
	)
	if slots.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	if _sidescroll_guard_path_seed == 0:
		_sidescroll_guard_path_seed = randi()
	rng.seed = _sidescroll_guard_path_seed + 424242
	var count := mini(_sidescroll_side_guard_spawn_cap(), slots.size())
	var chosen: Array = _pick_even_side_guard_slots(slots, count, rng)
	var spawn_items: Array = []
	for i in chosen.size():
		var slot: Dictionary = chosen[i]
		var left_x := float(slot.get("left_x", 0.0))
		var right_x := float(slot.get("right_x", 0.0))
		var deck_y := float(slot.get("deck_y", 0.0))
		var guard := GUARD_SCENE.instantiate()
		guard.name = "%s%d" % [SIDE_GUARD_NAME_PREFIX, i]
		guard.add_to_group(SIDESCROLL_SIDE_GUARD_GROUP)
		if guard.has_method("set_side_guard_patrol"):
			guard.set_side_guard_patrol(left_x, right_x, deck_y)
		guards_container.add_child(guard)
		guard.set_multiplayer_authority(1)
		if guard.has_method("apply_collision_realm"):
			guard.apply_collision_realm(true)
		spawn_items.append({
			"name": guard.name,
			"x": guard.position.x,
			"y": guard.position.y,
			"left_x": left_x,
			"right_x": right_x,
			"deck_y": deck_y,
		})
	if spawn_items.is_empty():
		return
	sync_sidescroll_side_guards_spawn.rpc(spawn_items)
	_sync_all_npc_guard_rosters_to_clients()


func _manhole_portal_bounds(zone: String) -> Rect2:
	const EDGE_PAD := 72.0
	var y_min := LEVEL_PATROL_Y_MIN
	var y_max := LEVEL_PATROL_Y_MAX
	var third_w := LEVEL_PLAY_WIDTH / 3.0
	var x_min := EDGE_PAD
	var x_max := LEVEL_PLAY_WIDTH - EDGE_PAD
	match zone:
		"left":
			return Rect2(
				x_min,
				y_min,
				maxf(120.0, third_w - EDGE_PAD - x_min),
				y_max - y_min
			)
		"center":
			return Rect2(
				third_w + EDGE_PAD,
				y_min,
				maxf(120.0, third_w - EDGE_PAD * 2.0),
				y_max - y_min
			)
		_:
			return Rect2(x_min, y_min, maxf(120.0, x_max - x_min), y_max - y_min)


func _pick_manhole_portal_position(zone: String, rng: RandomNumberGenerator) -> Vector2:
	var bounds := _manhole_portal_bounds(zone)
	var obstacle_pad := MANHOLE_PORTAL_RADIUS + 22.0
	for _i in 64:
		var candidate := Vector2(
			rng.randf_range(bounds.position.x, bounds.position.x + bounds.size.x),
			rng.randf_range(bounds.position.y, bounds.position.y + bounds.size.y)
		)
		if not _point_inside_any_obstacle_expand(candidate, obstacle_pad):
			return candidate
	var fallback := Vector2(
		rng.randf_range(bounds.position.x, bounds.position.x + bounds.size.x),
		rng.randf_range(bounds.position.y, bounds.position.y + bounds.size.y)
	)
	var resolved := _resolve_point_outside_obstacles(fallback, obstacle_pad, rng)
	resolved.x = clampf(resolved.x, bounds.position.x, bounds.position.x + bounds.size.x)
	resolved.y = clampf(resolved.y, bounds.position.y, bounds.position.y + bounds.size.y)
	return resolved


func _roll_manhole_portal_positions() -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	return {
		"left": _pick_manhole_portal_position("left", rng),
		"right": _pick_manhole_portal_position("center", rng),
	}


@rpc("authority", "call_local", "reliable")
func sync_manhole_portal_positions(left_pos: Vector2, right_pos: Vector2) -> void:
	_manhole_left_position = left_pos
	_manhole_right_position = right_pos
	if _uses_manhole_sidescroll():
		_setup_manhole_portals()


func _setup_manhole_portals() -> void:
	if not _uses_manhole_sidescroll():
		return
	if _manhole_portals_root != null and is_instance_valid(_manhole_portals_root):
		_manhole_portals_root.queue_free()
	_manhole_portals_root = Node2D.new()
	_manhole_portals_root.name = "ManholePortals"
	_manhole_portals_root.z_index = 22
	add_child(_manhole_portals_root)
	var left := Area2D.new()
	left.set_script(MANHOLE_PORTAL_SCRIPT)
	left.position = _manhole_left_position
	left.set("portal_side", 0)
	_manhole_portals_root.add_child(left)
	var right := Area2D.new()
	right.set_script(MANHOLE_PORTAL_SCRIPT)
	right.position = _manhole_right_position
	right.set("portal_side", 1)
	_manhole_portals_root.add_child(right)


func _manhole_sidescroll_spawn_position() -> Vector2:
	if level_sidescroll != null and level_sidescroll.has_method("get_spawn_position"):
		return level_sidescroll.get_spawn_position()
	return Vector2(SIDESCROLL_WORLD_SIZE.x * 0.5, 1320.0)


func _manhole_sidescroll_finish_position() -> Vector2:
	if level_sidescroll != null and level_sidescroll.has_method("get_finish_position"):
		return level_sidescroll.get_finish_position()
	return Vector2(2620.0 * LEVEL_LENGTH_MULT, 140.0)


func _arm_manhole_portal_cooldown(peer_id: int) -> void:
	_manhole_portal_cooldown_until_msec[int(peer_id)] = Time.get_ticks_msec() + MANHOLE_PORTAL_COOLDOWN_MSEC


func _grant_manhole_portal_immunity(peer_id: int) -> void:
	var until := Time.get_ticks_msec() + MANHOLE_PORTAL_IMMUNITY_MSEC
	_player_immune_until[int(peer_id)] = until
	var player_node: Node = players_container.get_node_or_null(str(peer_id))
	if player_node == null or not is_instance_valid(player_node):
		return
	var s: int = int(_player_strikes.get(peer_id, 0))
	player_node.set_strikes_and_immunity.rpc(s, until)


func _manhole_portal_on_cooldown(peer_id: int) -> bool:
	return Time.get_ticks_msec() < int(_manhole_portal_cooldown_until_msec.get(peer_id, 0))


func _enter_manhole_sidescroll(peer_id: int, at_finish: bool) -> void:
	if not multiplayer.is_server() or not _uses_manhole_sidescroll():
		return
	if _player_eliminated.get(peer_id, true):
		return
	_ensure_manhole_tunnel_active()
	var entry_pos := (
		_manhole_sidescroll_finish_position() if at_finish else _manhole_sidescroll_spawn_position()
	)
	set_player_realm.rpc(peer_id, PlayerRealm.MANHOLE_SIDESCROLL, entry_pos)


func _exit_manhole_sidescroll(peer_id: int, at_left: bool) -> void:
	if not multiplayer.is_server() or not _uses_manhole_sidescroll():
		return
	var exit_pos := _manhole_left_position if at_left else _manhole_right_position
	set_player_realm.rpc(peer_id, PlayerRealm.TOPDOWN, exit_pos)


@rpc("authority", "call_local", "reliable")
func set_player_realm(peer_id: int, realm: int, pos: Vector2) -> void:
	_player_realm[int(peer_id)] = realm
	if multiplayer.is_server() and _uses_manhole_sidescroll():
		_update_manhole_tunnel_state()
		if int(realm) == PlayerRealm.MANHOLE_SIDESCROLL:
			_send_manhole_guards_keyframe_to_peer(int(peer_id))
			_retarget_sidescroll_hunters()
	_arm_manhole_portal_cooldown(peer_id)
	var resolved_pos := pos
	var player: Node = players_container.get_node_or_null(str(peer_id))
	if player == null or not is_instance_valid(player):
		if _uses_manhole_sidescroll():
			_setup_mission_level()
		return
	if multiplayer.is_server() and _uses_manhole_sidescroll():
		_grant_manhole_portal_immunity(peer_id)
	var want_sidescroll := int(realm) == PlayerRealm.MANHOLE_SIDESCROLL
	player.apply_play_realm(want_sidescroll and _is_sidescroll_layout_ready())
	if player.has_method("set_spawn_position"):
		player.set_spawn_position(resolved_pos)
	if _uses_manhole_sidescroll():
		_setup_mission_level()
	elif int(peer_id) == multiplayer.get_unique_id():
		_refresh_local_level_visibility()
	_refresh_player_visibility_for_local_client()
	if want_sidescroll and _is_sidescroll_layout_ready():
		_update_camera_follow_local_player()


func _refresh_local_level_visibility() -> void:
	_setup_mission_level()


func _refresh_player_visibility_for_local_client() -> void:
	if get_multiplayer() == null or multiplayer.multiplayer_peer == null:
		return
	if not _uses_manhole_sidescroll():
		for child in players_container.get_children():
			if is_instance_valid(child):
				child.visible = true
		return
	var view_peer_id: int = _spectator_view_peer_id()
	var view_realm := _player_realm_for_peer(view_peer_id)
	for child in players_container.get_children():
		if not is_instance_valid(child) or not child.name.is_valid_int():
			continue
		var peer_id := int(child.name)
		child.visible = _player_realm_for_peer(peer_id) == view_realm


func _player_overlaps_sidescroll_zone(zone_name: String, player: Node2D) -> bool:
	if level_sidescroll == null or player == null or not is_instance_valid(player):
		return false
	var zone := level_sidescroll.get_node_or_null(zone_name) as Area2D
	if zone == null or not is_instance_valid(zone):
		return false
	if zone.overlaps_body(player):
		return true
	for body in zone.get_overlapping_bodies():
		if body == player:
			return true
	return false


@rpc("any_peer", "reliable")
func request_manhole_portal_use() -> void:
	if not multiplayer.is_server():
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if sender_id == 0:
		sender_id = multiplayer.get_unique_id()
	try_manhole_portal_use(sender_id)


func try_manhole_portal_use(peer_id: int) -> void:
	if not multiplayer.is_server() or not _uses_manhole_sidescroll() or _is_mission_sidescroll():
		return
	if _player_eliminated.get(peer_id, true):
		return
	if _manhole_portal_on_cooldown(peer_id):
		return
	var player := players_container.get_node_or_null(str(peer_id)) as Node2D
	if player == null or not is_instance_valid(player):
		return
	var realm := _player_realm_for_peer(peer_id)
	if realm == PlayerRealm.TOPDOWN:
		var portal_reach := MANHOLE_PORTAL_RADIUS + 18.0
		var player_pos := player.global_position
		var dist_left := player_pos.distance_to(_manhole_left_position)
		var dist_right := player_pos.distance_to(_manhole_right_position)
		if dist_left <= portal_reach and dist_left <= dist_right:
			_enter_manhole_sidescroll(peer_id, false)
		elif dist_right <= portal_reach:
			_enter_manhole_sidescroll(peer_id, true)
	elif realm == PlayerRealm.MANHOLE_SIDESCROLL:
		if _player_overlaps_sidescroll_zone("StartZone", player):
			_exit_manhole_sidescroll(peer_id, true)
		elif _player_overlaps_sidescroll_zone("FinishZone", player):
			_exit_manhole_sidescroll(peer_id, false)


func _make_cloak_bonus_flying_guard_patrol_path(seq: int) -> Array:
	if _is_mission_sidescroll():
		return _make_sidescroll_flying_guard_patrol_path(MISSION4_NUM_FLYING_GUARDS + seq)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("cloak_bonus_fly") + int(seq) * 7919 + Time.get_ticks_msec()
	var points: Array = []
	points.append(_flying_guard_random_spawn_position(rng))
	for _j in GUARD_PATROL_WAYPOINTS_PER_PATH - 1:
		points.append(_edge_weighted_patrol_waypoint(rng, false))
	return points


func _spawn_cloak_bonus_flying_guards() -> void:
	if not multiplayer.is_server():
		return
	for _i in 5:
		_cloak_bonus_guard_seq += 1
		var path: Array = _make_cloak_bonus_flying_guard_patrol_path(_cloak_bonus_guard_seq)
		var guard := GUARD_SCENE.instantiate()
		guard.name = "CloakFlyGuard%d" % _cloak_bonus_guard_seq
		guard.position = path[0]
		guard.set_waypoints(path)
		if guard.has_method("set_flying_guard"):
			guard.set_flying_guard(true)
		guards_container.add_child(guard)
		guard.set_multiplayer_authority(1)
		if guard.has_method("apply_collision_realm"):
			guard.apply_collision_realm(true)
	_sync_all_npc_guard_rosters_to_clients()


func _finish_goal_center() -> Vector2:
	if finish_zone and is_instance_valid(finish_zone):
		return finish_zone.global_position
	return Vector2(7336.004 * LEVEL_LENGTH_MULT, 600.0)


func _guard_grid_spawn_position(rng: RandomNumberGenerator, grid_index: int, grid_total: int, allow_obstacle_overlap: bool = false, min_start_dist: float = GUARD_MIN_DISTANCE_FROM_START) -> Vector2:
	var bounds := _regular_guard_spawn_bounds()
	var x0 := bounds.position.x
	var y0 := bounds.position.y
	var patrol_w := bounds.size.x
	var patrol_h := bounds.size.y
	var n := maxi(1, grid_total)
	var band := _topdown_guard_x_band_for_index(grid_index, n)
	var aspect := patrol_w / patrol_h
	var cols := maxi(1, int(round(sqrt(float(n) * aspect))))
	var rows := maxi(1, int(ceil(float(n) / float(cols))))
	var row := (grid_index * 5 + 11) % rows
	var cell_h := patrol_h / float(rows)
	var cx := _topdown_guard_spawn_x_in_band(rng, band)
	var cy := y0 + float(row) * cell_h + rng.randf_range(
		GUARD_GRID_CELL_FILL_MIN, GUARD_GRID_CELL_FILL_MAX
	) * cell_h
	var spawn := Vector2(cx, cy)
	spawn = _finalize_guard_world_position(spawn)
	if allow_obstacle_overlap:
		return spawn
	spawn = _resolve_point_outside_obstacles(spawn, GUARD_SPAWN_OBSTACLE_PAD, rng)
	return _finalize_guard_world_position(spawn)


func _guard_initial_spawn_position(rng: RandomNumberGenerator, guard_index: int, allow_obstacle_overlap: bool = false, min_start_dist: float = GUARD_MIN_DISTANCE_FROM_START) -> Vector2:
	if _is_flying_guard_index(guard_index):
		return _flying_guard_random_spawn_position(rng)
	var near_finish_count := mini(GUARDS_SPAWN_NEAR_FINISH, _level_num_guards)
	var grid_total := _level_num_guards - near_finish_count
	if guard_index >= grid_total:
		return _guard_spawn_near_finish_goal(rng, allow_obstacle_overlap, min_start_dist)
	return _guard_grid_spawn_position(rng, guard_index, grid_total, allow_obstacle_overlap, min_start_dist)


func _guard_spawn_near_finish_goal(rng: RandomNumberGenerator, allow_obstacle_overlap: bool = false, min_start_dist: float = GUARD_MIN_DISTANCE_FROM_START) -> Vector2:
	var fc := _finish_goal_center()
	var bounds := _regular_guard_spawn_bounds()
	var x0 := maxf(bounds.position.x, fc.x - 540.0)
	var x1 := minf(bounds.position.x + bounds.size.x, fc.x + 45.0)
	var y0 := maxf(bounds.position.y, fc.y - 230.0)
	var y1 := minf(bounds.position.y + bounds.size.y, fc.y + 115.0)
	var spawn := Vector2(rng.randf_range(x0, x1), rng.randf_range(y0, y1))
	spawn = spawn.lerp(fc, GUARD_SPAWN_NEAR_FINISH_GOAL_PULL)
	spawn.x = clampf(spawn.x, x0, x1)
	spawn.y = clampf(spawn.y, y0, y1)
	spawn = _finalize_guard_world_position(spawn)
	if allow_obstacle_overlap:
		return spawn
	spawn = _resolve_point_outside_obstacles(spawn, GUARD_SPAWN_OBSTACLE_PAD, rng)
	return _finalize_guard_world_position(spawn)


func _flying_guard_random_spawn_position(rng: RandomNumberGenerator) -> Vector2:
	# Flying guards should be distributed across the map, but never near player spawn.
	var patrol_x_min := _flying_guard_patrol_x_min()
	for _i in 96:
		var spawn := Vector2(
			_topdown_weighted_patrol_x(rng, patrol_x_min, LEVEL_PATROL_X_MAX),
			rng.randf_range(_regular_guard_spawn_y_min(), LEVEL_PATROL_Y_MAX)
		)
		if spawn.distance_to(START_ZONE_CENTER) >= GUARD_MIN_DISTANCE_FROM_START:
			return _finalize_guard_world_position(spawn, false)
	var fallback := Vector2(
		_topdown_weighted_patrol_x(rng, patrol_x_min, LEVEL_PATROL_X_MAX),
		rng.randf_range(_regular_guard_spawn_y_min(), LEVEL_PATROL_Y_MAX)
	)
	return _finalize_guard_world_position(fallback, false)


func _sidescroll_patrol_x_min() -> float:
	return SIDESCROLL_PATROL_MARGIN_X


func _sidescroll_patrol_x_max() -> float:
	return SIDESCROLL_WORLD_SIZE.x - SIDESCROLL_PATROL_MARGIN_X


func _sidescroll_patrol_y_min() -> float:
	return SIDESCROLL_PATROL_MARGIN_TOP_Y


func _sidescroll_patrol_y_max() -> float:
	return SIDESCROLL_WORLD_SIZE.y - SIDESCROLL_PATROL_MARGIN_BOTTOM_Y


func _sidescroll_start_center() -> Vector2:
	if level_sidescroll != null and level_sidescroll.has_method("get_spawn_position"):
		return level_sidescroll.get_spawn_position()
	return Vector2(160.0, SIDESCROLL_WORLD_SIZE.y - 120.0)


func _sidescroll_guard_patrol_xy_center_weight(pos: Vector2) -> float:
	var x_min := _sidescroll_patrol_x_min()
	var x_max := _sidescroll_patrol_x_max()
	var y_min := _sidescroll_patrol_y_min()
	var y_max := _sidescroll_patrol_y_max()
	var patrol_w := x_max - x_min
	var patrol_h := y_max - y_min
	if patrol_w <= 0.0 or patrol_h <= 0.0:
		return 0.0
	var nx := (pos.x - x_min) / patrol_w
	var ny := (pos.y - y_min) / patrol_h
	var wx := 1.0 - 2.0 * absf(nx - 0.5)
	var wy := 1.0 - 2.0 * absf(ny - 0.5)
	return clampf(wx, 0.0, 1.0) * clampf(wy, 0.0, 1.0)


func _sidescroll_nudge_spawn_toward_goal(pos: Vector2) -> Vector2:
	var w := _sidescroll_guard_patrol_xy_center_weight(pos)
	if w <= 0.0:
		return pos
	var goal := _finish_goal_center()
	var patrol_mid := Vector2(
		(_sidescroll_patrol_x_min() + _sidescroll_patrol_x_max()) * 0.5,
		(_sidescroll_patrol_y_min() + _sidescroll_patrol_y_max()) * 0.5
	)
	var to_goal := goal - patrol_mid
	var len_sq := to_goal.length_squared()
	if len_sq < 1.0:
		to_goal = Vector2(1.0, 0.0)
	else:
		to_goal /= sqrt(len_sq)
	var out := pos + to_goal * (SIDESCROLL_GUARD_SPAWN_CENTER_TO_GOAL_NUDGE * w)
	return Vector2(
		clampf(out.x, _sidescroll_patrol_x_min(), _sidescroll_patrol_x_max()),
		clampf(out.y, _sidescroll_patrol_y_min(), _sidescroll_patrol_y_max())
	)


func _sidescroll_guard_grid_spawn_position(
	rng: RandomNumberGenerator, grid_index: int, grid_total: int, min_start_dist: float = GUARD_MIN_DISTANCE_FROM_START
) -> Vector2:
	var patrol_w := _sidescroll_patrol_x_max() - _sidescroll_patrol_x_min()
	var patrol_h := _sidescroll_patrol_y_max() - _sidescroll_patrol_y_min()
	var n := maxi(1, grid_total)
	var aspect := patrol_w / patrol_h
	var cols := maxi(1, int(round(sqrt(float(n) * aspect))))
	var rows := int(ceil(float(n) / float(cols)))
	var cell_w := patrol_w / float(cols)
	var cell_h := patrol_h / float(rows)
	var col := grid_index % cols
	var row := grid_index / cols
	var jx := rng.randf_range(-0.28, 0.28) * cell_w
	var jy := rng.randf_range(-0.28, 0.28) * cell_h
	var cx := _sidescroll_patrol_x_min() + (float(col) + 0.5) * cell_w + jx
	var cy := _sidescroll_patrol_y_min() + (float(row) + 0.5) * cell_h + jy
	cx = clampf(cx, _sidescroll_patrol_x_min(), _sidescroll_patrol_x_max())
	cy = clampf(cy, _sidescroll_patrol_y_min(), _sidescroll_patrol_y_max())
	var spawn := Vector2(cx, cy)
	var start_center := _sidescroll_start_center()
	if spawn.distance_to(start_center) < min_start_dist:
		spawn.x = maxf(spawn.x, start_center.x + min_start_dist)
		spawn.x = clampf(spawn.x, _sidescroll_patrol_x_min(), _sidescroll_patrol_x_max())
	return _sidescroll_nudge_spawn_toward_goal(spawn)


func _sidescroll_flying_guard_count() -> int:
	if _is_mission_sidescroll():
		return MISSION4_NUM_FLYING_GUARDS
	return _level_num_manhole_flying_guards


func _sidescroll_flying_guard_spawn_position(rng: RandomNumberGenerator, guard_index: int) -> Vector2:
	var grid_total := _sidescroll_flying_guard_count()
	for _i in 96:
		var spawn := _sidescroll_guard_grid_spawn_position(rng, guard_index, grid_total)
		if spawn.distance_to(_sidescroll_start_center()) >= GUARD_MIN_DISTANCE_FROM_START:
			return spawn
	var fallback := _sidescroll_guard_grid_spawn_position(rng, guard_index, grid_total)
	if fallback.distance_to(_sidescroll_start_center()) < GUARD_MIN_DISTANCE_FROM_START:
		fallback.x = maxf(fallback.x, _sidescroll_start_center().x + GUARD_MIN_DISTANCE_FROM_START)
		fallback.x = clampf(fallback.x, _sidescroll_patrol_x_min(), _sidescroll_patrol_x_max())
	return _sidescroll_nudge_spawn_toward_goal(fallback)


func _sidescroll_edge_weighted_patrol_waypoint(rng: RandomNumberGenerator) -> Vector2:
	var x_min := _sidescroll_patrol_x_min()
	var x_max := _sidescroll_patrol_x_max()
	var y_min := _sidescroll_patrol_y_min()
	var y_max := _sidescroll_patrol_y_max()
	var patrol_w := x_max - x_min
	var patrol_h := y_max - y_min
	var band_w := maxf(60.0, patrol_w * GUARD_PATROL_EDGE_BAND_RATIO)
	var band_h := maxf(60.0, patrol_h * GUARD_PATROL_EDGE_BAND_RATIO)
	var p := Vector2(
		rng.randf_range(x_min, x_max),
		rng.randf_range(y_min, y_max)
	)
	if rng.randf() < GUARD_PATROL_EDGE_SAMPLE_CHANCE:
		var edge_pick := rng.randi_range(0, 3)
		match edge_pick:
			0:
				p = Vector2(
					rng.randf_range(x_min, minf(x_max, x_min + band_w)),
					rng.randf_range(y_min, y_max)
				)
			1:
				p = Vector2(
					rng.randf_range(maxf(x_min, x_max - band_w), x_max),
					rng.randf_range(y_min, y_max)
				)
			2:
				p = Vector2(
					rng.randf_range(x_min, x_max),
					rng.randf_range(y_min, minf(y_max, y_min + band_h))
				)
			_:
				p = Vector2(
					rng.randf_range(x_min, x_max),
					rng.randf_range(maxf(y_min, y_max - band_h), y_max)
				)
	var start_center := _sidescroll_start_center()
	if p.distance_to(start_center) < GUARD_MIN_DISTANCE_FROM_START:
		p.x = maxf(p.x, start_center.x + GUARD_MIN_DISTANCE_FROM_START)
	return Vector2(
		clampf(p.x, x_min, x_max),
		clampf(p.y, y_min, y_max)
	)


func _make_sidescroll_flying_guard_patrol_path(guard_index: int) -> Array:
	var rng := RandomNumberGenerator.new()
	if _sidescroll_guard_path_seed == 0:
		_sidescroll_guard_path_seed = randi()
	rng.seed = _sidescroll_guard_path_seed + guard_index * 19349663
	var points: Array = []
	points.append(_sidescroll_flying_guard_spawn_position(rng, guard_index))
	for _j in GUARD_PATROL_WAYPOINTS_PER_PATH - 1:
		points.append(_sidescroll_edge_weighted_patrol_waypoint(rng))
	return points


func _make_guard_patrol_path(guard_index: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("guard_path") + guard_index * 19349663 + Time.get_ticks_msec()
	var points: Array = []
	var flying_guard := _is_flying_guard_index(guard_index)
	if _is_tower_guard_index(guard_index):
		points.append(_tower_guard_random_spawn_position(rng))
		return points
	# First waypoint = spawn: grid for most guards; last GUARDS_SPAWN_NEAR_FINISH near the goal
	points.append(_guard_initial_spawn_position(rng, guard_index, flying_guard))
	for j in GUARD_PATROL_WAYPOINTS_PER_PATH - 1:
		points.append(_edge_weighted_patrol_waypoint(rng, not flying_guard))
	return points


func _tower_guard_random_spawn_position(rng: RandomNumberGenerator) -> Vector2:
	var x_lo: float = maxf(TOWER_GUARD_SPAWN_X_MIN, _flying_guard_patrol_x_min())
	var x_hi: float = LEVEL_PATROL_X_MAX
	var base := Vector2(
		_topdown_weighted_patrol_x(rng, x_lo, x_hi),
		rng.randf_range(_regular_guard_spawn_y_min(), LEVEL_PATROL_Y_MAX)
	)
	var pos := _resolve_point_outside_obstacles(base, GUARD_SPAWN_OBSTACLE_PAD, rng)
	pos.x = clampf(pos.x, x_lo, x_hi)
	pos.y = clampf(pos.y, _regular_guard_spawn_y_min(), LEVEL_PATROL_Y_MAX)
	return _finalize_guard_world_position(pos, false)


func _edge_weighted_patrol_waypoint(rng: RandomNumberGenerator, regular_guard: bool = true) -> Vector2:
	var x_max := LEVEL_PATROL_X_MAX
	var y_max := LEVEL_PATROL_Y_MAX
	var x_min := _regular_guard_spawn_x_min() if regular_guard else _flying_guard_patrol_x_min()
	var y_min := _regular_guard_spawn_y_min() if regular_guard else LEVEL_PATROL_Y_MIN
	var patrol_w := x_max - x_min
	var patrol_h := y_max - y_min
	var band_w := maxf(60.0, patrol_w * GUARD_PATROL_EDGE_BAND_RATIO)
	var band_h := maxf(60.0, patrol_h * GUARD_PATROL_EDGE_BAND_RATIO)
	var p: Vector2
	if rng.randf() < GUARD_PATROL_EDGE_SAMPLE_CHANCE:
		var edge_pick := rng.randi_range(0, 3)
		match edge_pick:
			0: # Left edge band
				p = Vector2(
					rng.randf_range(x_min, minf(x_max, x_min + band_w)),
					rng.randf_range(y_min, y_max)
				)
			1: # Right edge band (match left edge band width)
				p = Vector2(
					rng.randf_range(maxf(x_min, x_max - band_w), x_max),
					rng.randf_range(y_min, y_max)
				)
			2: # Top edge band
				p = Vector2(
					_topdown_weighted_patrol_x(rng, x_min, x_max),
					rng.randf_range(y_min, minf(y_max, y_min + band_h))
				)
			_: # Bottom edge band
				p = Vector2(
					_topdown_weighted_patrol_x(rng, x_min, x_max),
					rng.randf_range(maxf(y_min, y_max - band_h), y_max)
				)
	else:
		p = Vector2(
			_topdown_weighted_patrol_x(rng, x_min, x_max),
			rng.randf_range(y_min, y_max)
		)
	# Keep non-flying patrol waypoints away from player spawn lane.
	x_min = _regular_guard_spawn_x_min() if regular_guard else _flying_guard_patrol_x_min()
	y_min = _regular_guard_spawn_y_min() if regular_guard else LEVEL_PATROL_Y_MIN
	return _finalize_guard_world_position(
		Vector2(clampf(p.x, x_min, x_max), clampf(p.y, y_min, y_max)),
		regular_guard
	)


func _spawn_orbs() -> void:
	if not multiplayer.is_server():
		return
	const N := 12
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var patrol_w := LEVEL_PATROL_X_MAX - LEVEL_PATROL_X_MIN
	var patrol_h := LEVEL_PATROL_Y_MAX - LEVEL_PATROL_Y_MIN
	var aspect := patrol_w / patrol_h
	var cols := maxi(1, int(round(sqrt(float(N) * aspect))))
	var rows := int(ceil(float(N) / float(cols)))
	var cell_w := patrol_w / float(cols)
	var cell_h := patrol_h / float(rows)
	var cell_indices: Array[int] = []
	for i in range(cols * rows):
		cell_indices.append(i)
	cell_indices.shuffle()
	var placed := 0
	for i in N:
		var cell_pick := cell_indices[i % cell_indices.size()]
		var col := cell_pick % cols
		var row := cell_pick / cols
		var x0 := LEVEL_PATROL_X_MIN + float(col) * cell_w
		var x1 := x0 + cell_w
		var y0 := LEVEL_PATROL_Y_MIN + float(row) * cell_h
		var y1 := y0 + cell_h
		var orb := ORB_SCENE.instantiate()
		orb.name = "Orb%d" % i
		var spawned := false
		for _attempt in 40:
			var base := Vector2(
				rng.randf_range(x0, x1),
				rng.randf_range(y0, y1)
			)
			var candidate := _resolve_point_outside_obstacles(base, ORB_SPAWN_OBSTACLE_PAD, rng)
			candidate.x = clampf(candidate.x, x0, x1)
			candidate.y = clampf(candidate.y, y0, y1)
			if _is_point_inside_obstacle_collision(candidate):
				continue
			orb.position = _finalize_topdown_world_position(candidate)
			spawned = true
			break
		if not spawned:
			var fallback := Vector2(
				rng.randf_range(LEVEL_PATROL_X_MIN, LEVEL_PATROL_X_MAX),
				rng.randf_range(LEVEL_PATROL_Y_MIN, LEVEL_PATROL_Y_MAX)
			)
			orb.position = _finalize_topdown_world_position(
				_resolve_point_outside_obstacles(fallback, ORB_SPAWN_OBSTACLE_PAD, rng)
			)
		orb.set_multiplayer_authority(1)
		orbs_container.add_child(orb)
		placed += 1


func _spawn_envelopes() -> void:
	if not multiplayer.is_server():
		return
	while artifacts_container.get_child_count() > 0:
		var c := artifacts_container.get_child(0)
		artifacts_container.remove_child(c)
		c.queue_free()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var spawned_positions: Array[Vector2] = []
	var patrol_w := LEVEL_PATROL_X_MAX - LEVEL_PATROL_X_MIN
	var patrol_h := LEVEL_PATROL_Y_MAX - LEVEL_PATROL_Y_MIN
	var aspect := patrol_w / patrol_h
	var cols := maxi(1, int(round(sqrt(float(NUM_ENVELOPES) * aspect))))
	var rows := int(ceil(float(NUM_ENVELOPES) / float(cols)))
	var cell_w := patrol_w / float(cols)
	var cell_h := patrol_h / float(rows)
	var cell_indices: Array[int] = []
	for i in range(cols * rows):
		cell_indices.append(i)
	cell_indices.shuffle()
	for i in NUM_ENVELOPES:
		var cell_pick := cell_indices[i % cell_indices.size()]
		var col := cell_pick % cols
		var row := cell_pick / cols
		var x0 := LEVEL_PATROL_X_MIN + float(col) * cell_w
		var x1 := x0 + cell_w
		var y0 := LEVEL_PATROL_Y_MIN + float(row) * cell_h
		var y1 := y0 + cell_h
		var placed := false
		for _attempt in 80:
			var base := Vector2(
				rng.randf_range(x0, x1),
				rng.randf_range(y0, y1)
			)
			var candidate := _resolve_point_outside_obstacles(base, ENVELOPE_SPAWN_OBSTACLE_PAD, rng)
			candidate.x = clampf(candidate.x, x0, x1)
			candidate.y = clampf(candidate.y, y0, y1)
			if _is_point_inside_obstacle_collision(candidate):
				continue
			spawned_positions.append(candidate)
			placed = true
			break
		if not placed:
			for _fallback in 160:
				var candidate2 := Vector2(
					rng.randf_range(LEVEL_PATROL_X_MIN, LEVEL_PATROL_X_MAX),
					rng.randf_range(LEVEL_PATROL_Y_MIN, LEVEL_PATROL_Y_MAX)
				)
				candidate2 = _resolve_point_outside_obstacles(candidate2, ENVELOPE_SPAWN_OBSTACLE_PAD, rng)
				if _is_point_inside_obstacle_collision(candidate2):
					continue
				spawned_positions.append(candidate2)
				break
	_saved_topdown_envelope_positions = spawned_positions.duplicate()
	_rebuild_envelopes_from_positions(spawned_positions)
	sync_envelopes_layout.rpc(spawned_positions)


func _should_show_sidescroll_envelopes() -> bool:
	if _is_mission_sidescroll():
		return true
	return _uses_manhole_sidescroll() and _any_peer_in_manhole_sidescroll()


func apply_sidescroll_envelope_positions(_positions: Array) -> void:
	if not _should_show_sidescroll_envelopes():
		return
	if not multiplayer.is_server():
		return
	_rebuild_sidescroll_envelopes()
	sync_sidescroll_envelopes.rpc(_pack_sidescroll_envelope_sync())


func _spawn_sidescroll_envelopes() -> void:
	if not multiplayer.is_server():
		return
	_rebuild_sidescroll_envelopes()
	sync_sidescroll_envelopes.rpc(_pack_sidescroll_envelope_sync())


func _sidescroll_layout_envelope_positions() -> Array:
	if level_sidescroll == null or not level_sidescroll.has_method("get_envelope_positions"):
		return []
	if level_sidescroll.has_method("is_layout_ready") and not level_sidescroll.is_layout_ready():
		return []
	return level_sidescroll.get_envelope_positions()


func _sidescroll_envelope_index_from_name(envelope_name: String) -> int:
	if not envelope_name.begins_with("SidescrollArt") and not envelope_name.begins_with("SidescrollSpec") and not envelope_name.begins_with("SidescrollEnv"):
		return -1
	var prefix := "SidescrollArt"
	if envelope_name.begins_with("SidescrollSpec"):
		prefix = "SidescrollSpec"
	elif envelope_name.begins_with("SidescrollEnv"):
		prefix = "SidescrollEnv"
	var suffix := envelope_name.substr(prefix.length())
	if not suffix.is_valid_int():
		return -1
	return int(suffix)


func _rebuild_sidescroll_envelopes() -> void:
	while artifacts_container.get_child_count() > 0:
		var c := artifacts_container.get_child(0)
		artifacts_container.remove_child(c)
		c.queue_free()
	var positions: Array = _sidescroll_layout_envelope_positions()
	for i in range(positions.size()):
		if _collected_sidescroll_envelope_indices.get(i, false):
			continue
		var env := ARTIFACT_SCENE.instantiate()
		env.name = "SidescrollArt%d" % i
		env.position = positions[i] as Vector2
		env.z_as_relative = false
		env.z_index = ENVELOPE_Z_INDEX
		artifacts_container.add_child(env)


func _pack_sidescroll_envelope_sync() -> Array:
	var packed: Array = []
	var positions: Array = _sidescroll_layout_envelope_positions()
	for i in range(positions.size()):
		if _collected_sidescroll_envelope_indices.get(i, false):
			continue
		var p: Vector2 = positions[i]
		packed.append({"i": i, "x": p.x, "y": p.y})
	return packed


func _rebuild_sidescroll_envelopes_from_sync(items: Array) -> void:
	while artifacts_container.get_child_count() > 0:
		var c := artifacts_container.get_child(0)
		artifacts_container.remove_child(c)
		c.queue_free()
	for item in items:
		var layout_index := int(item.get("i", -1))
		if layout_index < 0:
			continue
		var env := ARTIFACT_SCENE.instantiate()
		env.name = "SidescrollArt%d" % layout_index
		env.position = Vector2(float(item.get("x", 0.0)), float(item.get("y", 0.0)))
		env.z_as_relative = false
		env.z_index = ENVELOPE_Z_INDEX
		artifacts_container.add_child(env)


@rpc("reliable")
func sync_sidescroll_envelopes(items: Array) -> void:
	if multiplayer.is_server():
		return
	if not _should_show_sidescroll_envelopes():
		return
	_rebuild_sidescroll_envelopes_from_sync(items)


func _restore_topdown_envelopes() -> void:
	if not multiplayer.is_server():
		return
	if _saved_topdown_envelope_positions.is_empty():
		return
	_rebuild_envelopes_from_positions(_saved_topdown_envelope_positions)
	sync_envelopes_layout.rpc(_saved_topdown_envelope_positions)


func _rebuild_envelopes_from_positions(positions: Array) -> void:
	while artifacts_container.get_child_count() > 0:
		var c := artifacts_container.get_child(0)
		artifacts_container.remove_child(c)
		c.queue_free()
	var idx := 0
	for p in positions:
		var env := ARTIFACT_SCENE.instantiate()
		env.name = "Artifact%d" % idx
		env.position = p as Vector2
		env.z_as_relative = false
		env.z_index = ENVELOPE_Z_INDEX
		artifacts_container.add_child(env)
		idx += 1


@rpc("reliable")
func sync_envelopes_layout(positions: Array) -> void:
	if multiplayer.is_server():
		return
	_rebuild_envelopes_from_positions(positions)


func _update_envelope_pickups() -> void:
	if artifacts_container.get_child_count() == 0:
		return
	var pickup_d_sq := ENVELOPE_PICKUP_DISTANCE * ENVELOPE_PICKUP_DISTANCE
	for player_child in players_container.get_children():
		var player := player_child as Node2D
		if player == null or not is_instance_valid(player):
			continue
		var pid := int(player.name)
		if _player_eliminated.get(pid, true):
			continue
		var player_pos := player.global_position
		for env in artifacts_container.get_children():
			var envelope := env as Node2D
			if envelope == null or not is_instance_valid(envelope):
				continue
			if player_pos.distance_squared_to(envelope.global_position) > pickup_d_sq:
				continue
			_server_collect_envelope(envelope.name, pid)
			return


func _client_check_local_envelope_pickups() -> void:
	if artifacts_container.get_child_count() == 0:
		return
	var local_id := multiplayer.get_unique_id()
	var local_player := players_container.get_node_or_null(str(local_id)) as Node2D
	if local_player == null or not is_instance_valid(local_player):
		return
	if _player_eliminated.get(local_id, true):
		return
	var pickup_d_sq := ENVELOPE_PICKUP_DISTANCE * ENVELOPE_PICKUP_DISTANCE
	var player_pos := local_player.global_position
	for env in artifacts_container.get_children():
		var envelope := env as Node2D
		if envelope == null or not is_instance_valid(envelope):
			continue
		if player_pos.distance_squared_to(envelope.global_position) > pickup_d_sq:
			continue
		request_envelope_pickup.rpc_id(1, envelope.name)
		return


const ENVELOPE_PICKUP_VALIDATION_DISTANCE := ENVELOPE_PICKUP_DISTANCE * 2.5


@rpc("any_peer", "reliable")
func request_envelope_pickup(envelope_name: String) -> void:
	if not multiplayer.is_server():
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if sender_id == 0:
		sender_id = multiplayer.get_unique_id()
	if _player_eliminated.get(sender_id, true):
		return
	var envelope := artifacts_container.get_node_or_null(envelope_name) as Node2D
	if envelope == null or not is_instance_valid(envelope):
		return
	var player := players_container.get_node_or_null(str(sender_id)) as Node2D
	if player == null or not is_instance_valid(player):
		return
	var dist_sq := player.global_position.distance_squared_to(envelope.global_position)
	if dist_sq > ENVELOPE_PICKUP_VALIDATION_DISTANCE * ENVELOPE_PICKUP_VALIDATION_DISTANCE:
		return
	_server_collect_envelope(envelope_name, sender_id)


func _server_collect_envelope(envelope_name: String, collector_peer_id: int) -> void:
	var envelope := artifacts_container.get_node_or_null(envelope_name)
	if envelope == null or not is_instance_valid(envelope):
		return
	var layout_index := _sidescroll_envelope_index_from_name(envelope_name)
	if layout_index >= 0:
		_collected_sidescroll_envelope_indices[layout_index] = true
	var count := int(_player_envelope_counts.get(collector_peer_id, 0)) + 1
	_player_envelope_counts[collector_peer_id] = count
	envelope_collected.rpc(envelope_name, collector_peer_id, count)


@rpc("reliable", "call_local")
func envelope_collected(envelope_name: String, collector_peer_id: int, collector_count: int) -> void:
	var envelope_node := artifacts_container.get_node_or_null(envelope_name)
	if envelope_node:
		envelope_node.queue_free()
	_player_envelope_counts[collector_peer_id] = collector_count
	var collector_node: Node = players_container.get_node_or_null(str(collector_peer_id))
	if collector_node and collector_node.has_method("play_pickup_ding"):
		collector_node.play_pickup_ding()
	if multiplayer.get_unique_id() == collector_peer_id:
		print("Artifact collected. Total artifacts: %d" % collector_count)
	if Lobby.should_show_party_host_ring():
		_refresh_party_host_ring_overlay()


func _spawn_briefcase() -> void:
	_briefcase_carrier_peer_id = _first_eligible_briefcase_carrier(Lobby.briefcase_carrier_peer_id)
	if _briefcase_carrier_peer_id == 0:
		return
	_briefcase = BRIEFCASE_SCENE.instantiate()
	_briefcase.name = "Briefcase"
	_briefcase.z_as_relative = false
	var carrier_node: Node = players_container.get_node_or_null(str(_briefcase_carrier_peer_id))
	if carrier_node:
		carrier_node.add_child(_briefcase)
		_briefcase.z_index = BRIEFCASE_CARRIED_Z_INDEX
	else:
		players_container.add_child(_briefcase)
		_briefcase.z_index = BRIEFCASE_DROPPED_Z_INDEX
	# Clients need to create their own briefcase (server already has it)
	spawn_briefcase_at_carrier.rpc(_briefcase_carrier_peer_id)


@rpc("reliable")
func spawn_briefcase_at_carrier(carrier_peer_id: int) -> void:
	# Only run on remote peers; server already spawned in _spawn_briefcase
	if multiplayer.is_server():
		return
	_briefcase_carrier_peer_id = carrier_peer_id
	_briefcase = BRIEFCASE_SCENE.instantiate()
	_briefcase.name = "Briefcase"
	_briefcase.z_as_relative = false
	var carrier_node: Node = players_container.get_node_or_null(str(carrier_peer_id))
	if carrier_node:
		carrier_node.add_child(_briefcase)
		_briefcase.z_index = BRIEFCASE_CARRIED_Z_INDEX
	else:
		players_container.add_child(_briefcase)
		_briefcase.z_index = BRIEFCASE_DROPPED_Z_INDEX


func _process(_delta: float) -> void:
	if OS.has_feature("web"):
		_poll_web_page_visibility()
	_update_local_control_interface()
	if get_multiplayer() != null and multiplayer.multiplayer_peer != null and multiplayer.is_server():
		_try_sync_mission_timer_to_clients()
	if _mission_loading_visible and _mission_deadline_msec > 0:
		_hide_mission_loading_overlay()
	elif _mission_loading_visible:
		_refresh_mission_loading_status_text()
	_update_camera_follow_local_player()
	_update_ui()


func _physics_process(_delta: float) -> void:
	if get_multiplayer() == null or multiplayer.multiplayer_peer == null:
		return
	if _game_won or _game_failed:
		return
	if multiplayer.is_server():
		_process_delayed_guard_effect_tasks()
		_process_active_bomb_explosions()
		if not _is_mission_sidescroll():
			_update_dropped_briefcase_pickup()
			_check_player_orb_touch_effects()
			_check_hunter_contact()
			_check_finish_ambush_hunters()
		_update_envelope_pickups()
		_check_guard_sight()
		_check_mission_time_limit()
		_process_coop_quell_sabotage()
		_check_game_failed()
		if _game_started and Time.get_ticks_msec() >= _next_random_swivel_time_msec:
			_try_trigger_random_guard_swivel()
			_schedule_next_random_swivel_time()
		_npc_sync_tick += 1
		var active_players := 0
		for child in players_container.get_children():
			if is_instance_valid(child):
				active_players += 1
		var sync_interval := NPC_SYNC_INTERVAL_TICKS_SMALL_LOBBY if active_players <= 4 else NPC_SYNC_INTERVAL_TICKS_LARGE_LOBBY
		if OS.has_feature("web"):
			sync_interval += WEB_HOST_NPC_SYNC_INTERVAL_EXTRA
		if _npc_sync_tick % sync_interval == 0:
			_sync_npcs_to_clients()
	else:
		_client_check_local_envelope_pickups()


func _refresh_controls_hint() -> void:
	if controls_bottom_right == null or controls_list_label == null:
		return
	var hide := not _game_started or _game_won or _game_failed or _mission_loading_visible
	if end_summary_panel != null and end_summary_panel.visible:
		hide = true
	if Lobby.get_local_control_scheme() == Lobby.CONTROL_SCHEME_MOBILE and _should_show_mission_mobile_joystick():
		hide = true
	controls_bottom_right.visible = not hide
	if hide:
		return
	var peer_id: int = 0
	if multiplayer.multiplayer_peer != null:
		peer_id = multiplayer.get_unique_id()
	var lines: PackedStringArray = CONTROLS_HINT.lines_for_player(self, peer_id)
	if lines.is_empty():
		controls_list_label.text = ""
	else:
		controls_list_label.text = "\n".join(lines)


func _on_viewport_size_changed() -> void:
	_update_camera_follow_local_player()


func _update_camera_follow_local_player() -> void:
	if camera == null:
		return
	if get_multiplayer() == null or multiplayer.multiplayer_peer == null:
		return
	_update_party_coop_host_camera_target()
	_ensure_camera_on_game_root()
	var follow_peer_id: int
	if _party_coop_host_mission_view_active():
		follow_peer_id = _party_coop_host_camera_peer_id
	else:
		follow_peer_id = multiplayer.get_unique_id()
	var follow_player: Node2D = players_container.get_node_or_null(str(follow_peer_id)) as Node2D
	if follow_player == null or not is_instance_valid(follow_player):
		return
	if _spectator_views_sidescroll():
		camera.zoom = Vector2.ONE
		camera.limit_enabled = false
		camera.position_smoothing_enabled = false
		var half := _sidescroll_camera_half_view()
		var target := _clamp_sidescroll_camera_position(follow_player.global_position, half)
		camera.global_position = target
	else:
		camera.global_position = follow_player.global_position
		camera.zoom = _design_letterbox_camera_zoom()
	if not camera.is_current():
		camera.make_current()


func _update_ui() -> void:
	var local_id: int = 0
	if multiplayer.multiplayer_peer != null:
		local_id = multiplayer.get_unique_id()
	var mission: int = Lobby.selected_mission
	if _is_mission_sidescroll():
		mission_label.text = "Mission 4 — Lode Runner climb (goal: top-right)"
	else:
		mission_label.text = "Mission %d" % mission
	if coop_level_label:
		coop_level_label.visible = Lobby.is_coop_mode()
		if Lobby.is_coop_mode():
			coop_level_label.text = Lobby.get_coop_level_display_text()
	if coop_victory_points_label:
		coop_victory_points_label.visible = Lobby.is_coop_mode()
		if Lobby.is_coop_mode():
			coop_victory_points_label.text = Lobby.get_coop_victory_points_display_text()
	if envelope_counts_label:
		envelope_counts_label.visible = true
	if hybrid_envelope_count_label:
		var show_hybrid_env: bool = _mission_has_artifacts() and _peer_is_hybrid(local_id)
		hybrid_envelope_count_label.visible = show_hybrid_env
	if mission_timer_label:
		if _game_failed:
			mission_timer_label.text = "0:00"
			_mission_timer_last_flash_total_sec = -1
		elif _game_won:
			_mission_timer_last_flash_total_sec = -1
			pass
		elif _mission_deadline_msec > 0:
			var left_ms: int = maxi(0, _mission_deadline_msec - Time.get_ticks_msec())
			var total_sec: int = left_ms / 1000
			var m: int = total_sec / 60
			var s: int = total_sec % 60
			mission_timer_label.text = "%d:%02d" % [m, s]
			if not _game_won and not _game_failed and total_sec >= 1 and total_sec <= 10:
				if total_sec != _mission_timer_last_flash_total_sec:
					_mission_timer_last_flash_total_sec = total_sec
					flash_hit_screen()
			else:
				_mission_timer_last_flash_total_sec = -1
		else:
			var limit_sec: int = int(_mission_time_limit_sec())
			mission_timer_label.text = "%d:%02d" % [limit_sec / 60, limit_sec % 60]
			_mission_timer_last_flash_total_sec = -1
	if envelope_counts_label:
		envelope_counts_label.text = _envelope_counts_label_text()
	_refresh_hybrid_envelope_count_label()
	_refresh_controls_hint()
	_refresh_joystick_toggle_button()
	if _game_won:
		center_status.text = "Mission complete!"
		center_status.show()
	elif _game_failed:
		center_status.text = "Mission failed!"
		center_status.show()
	else:
		center_status.text = ""
		center_status.hide()

	if Lobby.should_show_party_host_ring():
		_apply_party_host_mission_visibility()

	var local_player = players_container.get_node_or_null(str(local_id))
	var local_state_name: String = _resolve_local_duty_state_name(local_id, local_player)
	if duty_state_label:
		duty_state_label.text = "State: %s" % local_state_name
	_refresh_mission_objective_label(local_id, local_player, local_state_name)
	_refresh_strikes_label(local_player)
	if _is_mission_sidescroll():
		if _endurance_bar:
			_endurance_bar.visible = false
		if _endurance_label:
			_endurance_label.visible = false
		if local_player and local_player.get("eliminated") and local_player.eliminated:
			status_label.text = "Eliminated"
			status_label.show()
		else:
			status_label.text = ""
			status_label.hide()
	elif _uses_manhole_sidescroll() and _local_player_in_manhole_sidescroll():
		if _endurance_bar:
			_endurance_bar.visible = false
		if _endurance_label:
			_endurance_label.visible = false
		if local_player and local_player.get("eliminated") and local_player.eliminated:
			status_label.text = "Eliminated"
			status_label.show()
		else:
			status_label.text = ""
			status_label.hide()
	elif local_player and local_player.get("strikes") != null:
		if local_player.get("eliminated") and local_player.eliminated:
			status_label.text = "Eliminated"
			status_label.show()
		else:
			status_label.text = ""
			status_label.hide()
	else:
		status_label.hide()
	if not _is_mission_sidescroll() and not _local_player_in_manhole_sidescroll() and _endurance_bar and _endurance_label and local_player:
		var endurance_ratio: float = local_player.get("sprint_endurance_ratio")
		var exhausted: bool = local_player.get("sprint_exhausted")
		var sprint_held := Input.is_action_pressed("sprint") or Input.is_key_pressed(KEY_SHIFT)
		_endurance_bar.value = clampf(endurance_ratio * 100.0, 0.0, 100.0)
		var show_endurance := sprint_held or exhausted or endurance_ratio < 0.999
		_endurance_bar.visible = show_endurance
		_endurance_label.visible = show_endurance
	elif _endurance_bar and _endurance_label:
		_endurance_bar.visible = false
		_endurance_label.visible = false

	if Lobby.selected_mission_uses_briefcase():
		if local_id == _briefcase_carrier_peer_id:
			briefcase_label.hide()
		elif _briefcase_carrier_peer_id == BRIEFCASE_DROPPED_CARRIER_ID:
			briefcase_label.text = "Briefcase dropped. Touch it to pick it up."
			briefcase_label.show()
		else:
			briefcase_label.text = ""
			briefcase_label.hide()
	else:
		briefcase_label.hide()


func _refresh_mission_objective_label(
	local_id: int, local_player: Node, local_state_name: String = ""
) -> void:
	if mission_objective_label == null:
		return
	var hide := not _game_started or _game_won or _game_failed or _mission_loading_visible
	if end_summary_panel != null and end_summary_panel.visible:
		hide = true
	if hide:
		mission_objective_label.hide()
		return
	var duty_name := local_state_name
	if duty_name.is_empty():
		duty_name = _resolve_local_duty_state_name(local_id, local_player)
	if duty_name == "Support":
		mission_objective_label.text = MISSION_OBJECTIVE_SUPPORT_TEXT
	else:
		mission_objective_label.text = MISSION_OBJECTIVE_ACTIVE_TEXT
	mission_objective_label.show()


func _refresh_strikes_label(local_player: Node) -> void:
	if strikes_label == null:
		return
	var hide := not _game_started or _game_won or _game_failed or _mission_loading_visible
	if end_summary_panel != null and end_summary_panel.visible:
		hide = true
	if hide:
		strikes_label.hide()
		return
	var max_s: int = 3
	if local_player != null and local_player.get("elimination_strike_threshold") != null:
		max_s = int(local_player.elimination_strike_threshold)
	if local_player != null and local_player.get("strikes") != null:
		strikes_label.text = "Strikes: %d/%d" % [int(local_player.strikes), max_s]
	else:
		strikes_label.text = "Strikes: 0/%d" % max_s
	strikes_label.show()


func _resolve_local_duty_state_name(local_id: int, local_player: Node) -> String:
	if local_player != null and local_player.get("duty_state") != null:
		return "Support" if int(local_player.get("duty_state")) == 1 else "Active"
	if Lobby.is_full_game_mode():
		if Lobby.get_full_game_mission_state_for_peer(local_id) == Lobby.FULL_GAME_MISSION_STATE_SUPPORT:
			return "Support"
		return "Active"
	var info: Variant = Lobby.players.get(local_id, null)
	if info is Dictionary:
		var role_name: String = str((info as Dictionary).get("role", "")).to_lower()
		if role_name.find("support") != -1:
			return "Support"
	return "Active"


func _filtered_guard_nodes(guard_filter: String) -> Array:
	var nodes: Array = []
	for g in guards_container.get_children():
		if not is_instance_valid(g):
			continue
		var is_realm := _is_sidescroll_realm_guard_node(g)
		match guard_filter:
			"topdown":
				if is_realm:
					continue
			"manhole":
				if not is_realm:
					continue
		nodes.append(g)
	nodes.sort_custom(func(a, b): return str(a.name) < str(b.name))
	return nodes


func _guard_roster_names(guard_filter: String) -> Array:
	var names: Array = []
	for g in _filtered_guard_nodes(guard_filter):
		names.append(g.name)
	return names


func _broadcast_npc_guard_roster(guard_filter: String, realm_batch: int, peer_id: int = 0) -> void:
	if not multiplayer.is_server():
		return
	var names: Array = _guard_roster_names(guard_filter)
	if peer_id == 0:
		sync_npc_guard_roster.rpc(names, realm_batch)
	else:
		sync_npc_guard_roster.rpc_id(peer_id, names, realm_batch)


func _sync_all_npc_guard_rosters_to_clients() -> void:
	if not multiplayer.is_server():
		return
	if _uses_manhole_sidescroll() and not _is_mission_sidescroll():
		_broadcast_npc_guard_roster("topdown", 0)
		if _any_peer_in_manhole_sidescroll():
			for pid in _manhole_sidescroll_remote_peer_ids():
				_broadcast_npc_guard_roster("manhole", 1, int(pid))
	else:
		_broadcast_npc_guard_roster("all", 0)


func _client_guard_name_at(realm_batch: int, index: int) -> String:
	var roster: Variant = _client_npc_guard_rosters.get(realm_batch, [])
	if roster is Array and index >= 0 and index < (roster as Array).size():
		return str((roster as Array)[index])
	return ""


func _npc_sync_remote_peer_ids() -> Array:
	var out: Array = []
	if multiplayer.multiplayer_peer == null:
		return out
	for peer_id in multiplayer.get_peers():
		out.append(int(peer_id))
	return out


func _npc_sync_near_radius(guard_filter: String) -> float:
	if guard_filter == "manhole" or _is_mission_sidescroll():
		return NPC_SYNC_NEAR_RADIUS_SIDESCROLL
	return NPC_SYNC_NEAR_RADIUS_TOPDOWN


func _npc_sync_anchor_positions(peer_id: int, guard_filter: String) -> Array:
	var out: Array = []
	if _player_eliminated.get(peer_id, false):
		return out
	var player := players_container.get_node_or_null(str(peer_id)) as Node2D
	if player == null or not is_instance_valid(player):
		return out
	match guard_filter:
		"manhole":
			if _player_realm_for_peer(peer_id) != PlayerRealm.MANHOLE_SIDESCROLL:
				return out
		"topdown":
			if _player_realm_for_peer(peer_id) != PlayerRealm.TOPDOWN:
				return out
	out.append(player.position)
	return out


func _npc_node_near_anchors(node_pos: Vector2, anchors: Array, near_radius_sq: float) -> bool:
	for anchor in anchors:
		if node_pos.distance_squared_to(anchor as Vector2) <= near_radius_sq:
			return true
	return false


@rpc("reliable")
func sync_npc_guard_roster(guard_names: Array, realm_batch: int = 0) -> void:
	if multiplayer.is_server():
		return
	_client_npc_guard_rosters[realm_batch] = guard_names.duplicate()


func _collect_npc_sync_state(
	include_view_cones: bool,
	guard_filter: String = "all",
	peer_id: int = 0
) -> Dictionary:
	var guard_positions := PackedVector2Array()
	var guard_rotations: Array = []
	var guard_is_elite: Array = []
	var guard_is_flying: Array = []
	var guard_is_tower: Array = []
	var guard_cone_facing: Array = []
	var guard_cone_half_angles: Array = []
	var guard_cone_sight_ranges: Array = []
	var guard_indices: Array = []
	var orb_positions := PackedVector2Array()
	var orb_rotations: Array = []
	var orb_is_hunter: Array = []
	var orb_indices: Array = []
	var guard_nodes: Array = _filtered_guard_nodes(guard_filter)
	var anchors: Array = _npc_sync_anchor_positions(peer_id, guard_filter) if peer_id > 0 else []
	var filter_by_proximity := peer_id > 0 and not anchors.is_empty()
	var near_radius_sq := _npc_sync_near_radius(guard_filter)
	near_radius_sq *= near_radius_sq
	for idx in guard_nodes.size():
		var g: Node = guard_nodes[idx]
		if filter_by_proximity:
			var near := _npc_node_near_anchors(g.position, anchors, near_radius_sq)
			if not near and g.has_method("is_flying_guard") and g.is_flying_guard():
				# Flying guards patrol quickly; always stream them so clients never chase stale ghosts.
				near = true
			if not near:
				continue
		guard_indices.append(idx)
		guard_positions.append(g.position)
		guard_rotations.append(g.rotation)
		if g.has_method("is_elite_orange_guard"):
			guard_is_elite.append(g.is_elite_orange_guard())
		else:
			guard_is_elite.append(false)
		if g.has_method("is_flying_guard"):
			guard_is_flying.append(g.is_flying_guard())
		else:
			guard_is_flying.append(false)
		if g.has_method("is_tower_guard"):
			guard_is_tower.append(g.is_tower_guard())
		else:
			guard_is_tower.append(false)
		if include_view_cones:
			if g.has_method("get_view_cone_params_for_network"):
				var cone_params: Array = g.get_view_cone_params_for_network()
				guard_cone_facing.append(float(cone_params[0]))
				guard_cone_half_angles.append(float(cone_params[1]))
				guard_cone_sight_ranges.append(float(cone_params[2]))
			else:
				guard_cone_facing.append(float(g.rotation))
				guard_cone_half_angles.append(0.0)
				guard_cone_sight_ranges.append(0.0)
	var orb_nodes: Array = []
	for p in orbs_container.get_children():
		if not is_instance_valid(p):
			continue
		var manhole_orb := _is_manhole_sidescroll_orb_node(p)
		match guard_filter:
			"topdown":
				if manhole_orb:
					continue
			"manhole":
				if not manhole_orb:
					continue
		orb_nodes.append(p)
	orb_nodes.sort_custom(func(a, b): return str(a.name) < str(b.name))
	for idx in orb_nodes.size():
		var p: Node = orb_nodes[idx]
		if filter_by_proximity:
			var near := _npc_node_near_anchors(p.position, anchors, near_radius_sq)
			if not near and bool(p.get("is_hunter")):
				# Hunters chase players and move quickly; always stream them like flying guards.
				near = true
			if not near:
				continue
		orb_indices.append(idx)
		orb_positions.append(p.position)
		orb_rotations.append(p.rotation)
		orb_is_hunter.append(p.get("is_hunter"))
	return {
		"guard_positions": guard_positions,
		"guard_rotations": guard_rotations,
		"guard_is_elite": guard_is_elite,
		"guard_is_flying": guard_is_flying,
		"guard_is_tower": guard_is_tower,
		"guard_cone_facing": guard_cone_facing,
		"guard_cone_half_angles": guard_cone_half_angles,
		"guard_cone_sight_ranges": guard_cone_sight_ranges,
		"guard_indices": guard_indices,
		"orb_positions": orb_positions,
		"orb_rotations": orb_rotations,
		"orb_is_hunter": orb_is_hunter,
		"orb_indices": orb_indices,
	}


func _should_ignore_npc_sync_batch(realm_batch: int) -> bool:
	if multiplayer.is_server():
		return true
	if not _uses_manhole_sidescroll() or _is_mission_sidescroll():
		return false
	var in_manhole := _spectator_in_manhole_sidescroll()
	if realm_batch == 0 and in_manhole:
		return true
	if realm_batch == 1 and not in_manhole:
		return true
	return false


func _emit_sync_npc_transforms_unreliable(
	sync: Dictionary,
	sync_view_cones: bool,
	realm_batch: int,
	peer_id: int
) -> void:
	var guard_indices: Array = sync.get("guard_indices", [])
	var orb_indices: Array = sync.get("orb_indices", [])
	sync_npc_transforms.rpc_id(
		peer_id,
		sync["guard_positions"],
		sync["guard_rotations"],
		sync["guard_is_elite"],
		sync["guard_is_flying"],
		sync["guard_is_tower"],
		sync["guard_cone_facing"],
		sync["guard_cone_half_angles"],
		sync["guard_cone_sight_ranges"],
		sync["orb_positions"],
		sync["orb_rotations"],
		sync["orb_is_hunter"],
		sync_view_cones,
		realm_batch,
		guard_indices,
		orb_indices
	)


func _emit_sync_npc_transforms_keyframe(sync: Dictionary, realm_batch: int, peer_id: int) -> void:
	var guard_indices: Array = sync.get("guard_indices", [])
	var orb_indices: Array = sync.get("orb_indices", [])
	sync_npc_transforms_keyframe.rpc_id(
		peer_id,
		sync["guard_positions"],
		sync["guard_rotations"],
		sync["guard_is_elite"],
		sync["guard_is_flying"],
		sync["guard_is_tower"],
		sync["guard_cone_facing"],
		sync["guard_cone_half_angles"],
		sync["guard_cone_sight_ranges"],
		sync["orb_positions"],
		sync["orb_rotations"],
		sync["orb_is_hunter"],
		realm_batch,
		guard_indices,
		orb_indices
	)


func _emit_npc_keyframe_sync() -> void:
	if not multiplayer.is_server():
		return
	for peer_id in _npc_sync_remote_peer_ids():
		if _uses_manhole_sidescroll() and not _is_mission_sidescroll():
			if _player_realm_for_peer(int(peer_id)) == PlayerRealm.TOPDOWN:
				var topdown_sync: Dictionary = _collect_npc_sync_state(true, "topdown", int(peer_id))
				_emit_sync_npc_transforms_keyframe(topdown_sync, 0, int(peer_id))
			if _player_realm_for_peer(int(peer_id)) == PlayerRealm.MANHOLE_SIDESCROLL:
				var manhole_keyframe: Dictionary = _collect_npc_sync_state(true, "manhole", int(peer_id))
				_emit_sync_npc_transforms_keyframe(manhole_keyframe, 1, int(peer_id))
			continue
		var npc_sync: Dictionary = _collect_npc_sync_state(true, "all", int(peer_id))
		_emit_sync_npc_transforms_keyframe(npc_sync, 0, int(peer_id))


func _sync_npcs_to_clients() -> void:
	var sync_view_cones := _npc_sync_tick % NPC_VIEW_CONE_SYNC_INTERVAL_TICKS == 0
	for peer_id in _npc_sync_remote_peer_ids():
		if _uses_manhole_sidescroll() and not _is_mission_sidescroll():
			if _player_realm_for_peer(int(peer_id)) == PlayerRealm.TOPDOWN:
				var topdown_sync: Dictionary = _collect_npc_sync_state(sync_view_cones, "topdown", int(peer_id))
				_emit_sync_npc_transforms_unreliable(topdown_sync, sync_view_cones, 0, int(peer_id))
			if _player_realm_for_peer(int(peer_id)) == PlayerRealm.MANHOLE_SIDESCROLL:
				var manhole_sync: Dictionary = _collect_npc_sync_state(sync_view_cones, "manhole", int(peer_id))
				_emit_sync_npc_transforms_unreliable(manhole_sync, sync_view_cones, 1, int(peer_id))
			continue
		var npc_sync: Dictionary = _collect_npc_sync_state(sync_view_cones, "all", int(peer_id))
		_emit_sync_npc_transforms_unreliable(npc_sync, sync_view_cones, 0, int(peer_id))
	if _npc_sync_tick % NPC_KEYFRAME_INTERVAL_TICKS == 0:
		_emit_npc_keyframe_sync()


@rpc("unreliable_ordered")
func sync_npc_transforms(
	guard_positions: PackedVector2Array,
	guard_rotations: Array,
	guard_is_elite: Array,
	guard_is_flying: Array,
	guard_is_tower: Array,
	guard_cone_facing: Array,
	guard_cone_half_angles: Array,
	guard_cone_sight_ranges: Array,
	orb_positions: PackedVector2Array,
	orb_rotations: Array,
	orb_is_hunter: Array,
	sync_view_cones: bool = true,
	realm_batch: int = 0,
	guard_indices: Array = [],
	orb_indices: Array = []
) -> void:
	if _should_ignore_npc_sync_batch(realm_batch):
		return
	_apply_npc_transforms(
		guard_positions,
		guard_rotations,
		guard_is_elite,
		guard_is_flying,
		guard_is_tower,
		guard_cone_facing,
		guard_cone_half_angles,
		guard_cone_sight_ranges,
		orb_positions,
		orb_rotations,
		orb_is_hunter,
		sync_view_cones,
		realm_batch,
		false,
		guard_indices,
		orb_indices
	)


@rpc("reliable")
func sync_npc_transforms_keyframe(
	guard_positions: PackedVector2Array,
	guard_rotations: Array,
	guard_is_elite: Array,
	guard_is_flying: Array,
	guard_is_tower: Array,
	guard_cone_facing: Array,
	guard_cone_half_angles: Array,
	guard_cone_sight_ranges: Array,
	orb_positions: PackedVector2Array,
	orb_rotations: Array,
	orb_is_hunter: Array,
	realm_batch: int = 0,
	guard_indices: Array = [],
	orb_indices: Array = []
) -> void:
	if _should_ignore_npc_sync_batch(realm_batch):
		return
	_apply_npc_transforms(
		guard_positions,
		guard_rotations,
		guard_is_elite,
		guard_is_flying,
		guard_is_tower,
		guard_cone_facing,
		guard_cone_half_angles,
		guard_cone_sight_ranges,
		orb_positions,
		orb_rotations,
		orb_is_hunter,
		true,
		realm_batch,
		false,
		guard_indices,
		orb_indices
	)


func _apply_npc_transforms(
	guard_positions: PackedVector2Array,
	guard_rotations: Array,
	guard_is_elite: Array,
	guard_is_flying: Array,
	guard_is_tower: Array,
	guard_cone_facing: Array,
	guard_cone_half_angles: Array,
	guard_cone_sight_ranges: Array,
	orb_positions: PackedVector2Array,
	orb_rotations: Array,
	orb_is_hunter: Array,
	sync_view_cones: bool = true,
	realm_batch: int = 0,
	snap_positions: bool = false,
	guard_indices: Array = [],
	orb_indices: Array = []
) -> void:
	if multiplayer.is_server():
		return
	var use_guard_indices := not guard_indices.is_empty()
	for j in guard_positions.size():
		var roster_idx := int(guard_indices[j]) if use_guard_indices else j
		var guard_name := _client_guard_name_at(realm_batch, roster_idx)
		if guard_name.is_empty():
			continue
		if (
			realm_batch == 1
			or str(guard_name).begins_with(MANHOLE_SIDESCROLL_GUARD_NAME_PREFIX)
			or str(guard_name).begins_with(MANHOLE_TOWER_GUARD_NAME_PREFIX)
		):
			_ensure_client_manhole_sidescroll_guard(guard_name, guard_positions[j])
		elif guard_name.begins_with(SIDE_GUARD_NAME_PREFIX):
			_ensure_client_sidescroll_side_guard({
				"name": guard_name,
				"x": guard_positions[j].x,
				"y": guard_positions[j].y,
			})
		var g: Node = guards_container.get_node_or_null(guard_name)
		if g == null or not is_instance_valid(g):
			continue
		var elite := bool(guard_is_elite[j]) if j < guard_is_elite.size() else false
		var flying := bool(guard_is_flying[j]) if j < guard_is_flying.size() else false
		var tower := bool(guard_is_tower[j]) if j < guard_is_tower.size() else false
		var cone_facing := float(guard_rotations[j]) if j < guard_rotations.size() else 0.0
		var cone_half := 0.0
		var cone_range := 0.0
		if sync_view_cones and j < guard_cone_facing.size():
			cone_facing = float(guard_cone_facing[j])
			if j < guard_cone_half_angles.size():
				cone_half = float(guard_cone_half_angles[j])
			if j < guard_cone_sight_ranges.size():
				cone_range = float(guard_cone_sight_ranges[j])
		if g.has_method("apply_remote_state"):
			g.apply_remote_state(
				guard_positions[j],
				float(guard_rotations[j]),
				elite,
				flying,
				cone_facing,
				cone_half,
				cone_range,
				tower,
				sync_view_cones,
				snap_positions
			)
		else:
			g.position = guard_positions[j]
			g.rotation = guard_rotations[j]
			if g.has_method("set_tower_guard"):
				g.set_tower_guard(tower)
			if not tower and g.has_method("set_elite_orange"):
				g.set_elite_orange(elite)
			if not tower and g.has_method("set_flying_guard"):
				g.set_flying_guard(flying)
	if realm_batch == 1:
		_apply_manhole_orb_sync(orb_positions, orb_rotations, orb_is_hunter, orb_indices, snap_positions)
	else:
		_apply_topdown_orb_sync(orb_positions, orb_rotations, orb_is_hunter, orb_indices, snap_positions)
	_refresh_npc_visibility_for_local_client()


func _apply_topdown_orb_sync(
	orb_positions: PackedVector2Array,
	orb_rotations: Array,
	orb_is_hunter: Array,
	orb_indices: Array = [],
	snap_positions: bool = false
) -> void:
	var orb_list: Array = []
	for p in orbs_container.get_children():
		if is_instance_valid(p) and not _is_manhole_sidescroll_orb_node(p):
			orb_list.append(p)
	orb_list.sort_custom(func(a, b): return str(a.name) < str(b.name))
	var use_orb_indices := not orb_indices.is_empty()
	for j in orb_positions.size():
		var roster_idx := int(orb_indices[j]) if use_orb_indices else j
		if roster_idx >= orb_list.size():
			continue
		var orb: Node = orb_list[roster_idx]
		var rot: float = float(orb_rotations[j]) if j < orb_rotations.size() else orb.rotation
		var hunter: bool = bool(orb_is_hunter[j]) if j < orb_is_hunter.size() else bool(orb.get("is_hunter"))
		if orb.has_method("apply_remote_state"):
			orb.apply_remote_state(orb_positions[j], rot, hunter, snap_positions)
			continue
		orb.position = orb_positions[j]
		orb.rotation = rot
		if orb.get("is_hunter") != hunter:
			orb.set("is_hunter", hunter)
			if orb.has_method("apply_flight_state"):
				orb.apply_flight_state()
			orb.queue_redraw()
		if orb.has_method("note_remote_sync"):
			orb.note_remote_sync()


func _apply_manhole_orb_sync(
	orb_positions: PackedVector2Array,
	orb_rotations: Array,
	orb_is_hunter: Array,
	orb_indices: Array = [],
	snap_positions: bool = false
) -> void:
	var orb_list: Array = []
	for p in orbs_container.get_children():
		if is_instance_valid(p) and _is_manhole_sidescroll_orb_node(p):
			orb_list.append(p)
	orb_list.sort_custom(func(a, b): return str(a.name) < str(b.name))
	var use_orb_indices := not orb_indices.is_empty()
	for j in orb_positions.size():
		var roster_idx := int(orb_indices[j]) if use_orb_indices else j
		if roster_idx >= orb_list.size():
			continue
		var orb: Node = orb_list[roster_idx]
		var rot: float = float(orb_rotations[j]) if j < orb_rotations.size() else orb.rotation
		var hunter: bool = bool(orb_is_hunter[j]) if j < orb_is_hunter.size() else bool(orb.get("is_hunter"))
		var became_hunter: bool = bool(orb.get("is_hunter")) != hunter
		if became_hunter and orb.has_method("apply_sidescroll_realm"):
			orb.apply_sidescroll_realm(true)
		if became_hunter and hunter and not orb.is_in_group(SIDESCROLL_HUNTER_GROUP):
			orb.add_to_group(SIDESCROLL_HUNTER_GROUP)
		if orb.has_method("apply_remote_state"):
			orb.apply_remote_state(orb_positions[j], rot, hunter, snap_positions)
			continue
		orb.position = orb_positions[j]
		orb.rotation = rot
		if became_hunter:
			orb.set("is_hunter", hunter)
			if orb.has_method("apply_flight_state"):
				orb.apply_flight_state()
			orb.queue_redraw()
		if orb.has_method("note_remote_sync"):
			orb.note_remote_sync()


func _npc_sight_exclude_rids_cached() -> Array[RID]:
	var f := Engine.get_physics_frames()
	if f == _npc_sight_rid_cache_frame:
		return _npc_sight_rid_cache
	_npc_sight_rid_cache_frame = f
	_npc_sight_rid_cache.clear()
	for n in get_tree().get_nodes_in_group("npc_world"):
		if n is CollisionObject2D:
			_npc_sight_rid_cache.append((n as CollisionObject2D).get_rid())
	return _npc_sight_rid_cache


const GUARD_SIGHT_BATCH_SIZE := 10
var _guard_sight_batch_offset: int = 0


func _guard_los_hits_players_only(guard: Node) -> bool:
	return guard.has_method("is_flying_guard") and guard.is_flying_guard()


func _guard_matches_player_realm(guard: Node, player_realm: int) -> bool:
	if _is_mission_sidescroll():
		return true
	var realm_guard := _is_sidescroll_realm_guard_node(guard)
	if _uses_manhole_sidescroll():
		return realm_guard == (player_realm == PlayerRealm.MANHOLE_SIDESCROLL)
	return not realm_guard


func _check_guard_sight() -> void:
	var space := get_world_2d().direct_space_state
	var exclude_rids: Array[RID] = _npc_sight_exclude_rids_cached()
	var active_players: Array = []
	for child in players_container.get_children():
		var player: CharacterBody2D = child as CharacterBody2D
		if not player:
			continue
		var peer_id := int(player.name)
		if _player_eliminated.get(peer_id, true):
			continue
		active_players.append(player)
	if active_players.is_empty():
		return
	var guards := guards_container.get_children()
	var total := guards.size()
	var batch_start := _guard_sight_batch_offset % maxi(total, 1)
	var batch_end := mini(batch_start + GUARD_SIGHT_BATCH_SIZE, total)
	_guard_sight_batch_offset = batch_end % maxi(total, 1)
	for gi in range(batch_start, batch_end):
		var guard = guards[gi]
		if not is_instance_valid(guard):
			continue
		# Only manhole flying guards idle when the tunnel is empty; side guards always see on Mission 4.
		if _is_manhole_sidescroll_guard_node(guard) and not _any_peer_in_manhole_sidescroll():
			continue
		if (
			not _guard_los_hits_players_only(guard)
			and not (guard.has_method("is_side_guard") and guard.is_side_guard())
			and _is_guard_inside_obstacle(guard)
		):
			continue
		var guard_pos: Vector2 = guard.global_position
		var is_side: bool = (
			guard.has_method("is_side_guard") and bool(guard.call("is_side_guard"))
		)
		if is_side and guard.has_method("ensure_view_cone_fresh"):
			guard.ensure_view_cone_fresh()
		for player in active_players:
			var peer_id := int(player.name)
			if not _guard_matches_player_realm(guard, _player_realm_for_peer(peer_id)):
				continue
			var to_player: Vector2 = player.global_position - guard_pos
			var dist := to_player.length()
			var sight_limit: float = GUARD_SIGHT_RANGE
			if guard.has_method("get_sight_range"):
				sight_limit = guard.get_sight_range()
			if dist > sight_limit + PLAYER_CONE_HIT_RADIUS:
				continue
			# Only count as seen if the player lies inside the guard's visible cone polygon.
			if is_side:
				if not guard.has_method("is_world_point_in_view_cone") or not guard.is_world_point_in_view_cone(
					player.global_position, PLAYER_CONE_HIT_RADIUS
				):
					continue
			elif guard.has_method("get_facing_angle") and guard.has_method("get_cone_half_angle"):
				var facing: float = guard.get_facing_angle()
				var half_cone: float = guard.get_cone_half_angle()
				var angle_to_player: float = atan2(to_player.y, to_player.x)
				var diff: float = angle_to_player - facing
				while diff > PI:
					diff -= TAU
				while diff < -PI:
					diff += TAU
				var cone_margin: float = 0.0
				if dist > 1.0:
					cone_margin = asin(clampf(PLAYER_CONE_HIT_RADIUS / dist, 0.0, 1.0))
				if abs(diff) > (half_cone + cone_margin):
					continue
			if dist < 1.0:
				_seen_by_guard(peer_id)
				continue
			var dir_to_player: Vector2 = to_player / dist
			var perp: Vector2 = Vector2(-dir_to_player.y, dir_to_player.x)
			var ray_targets: Array[Vector2] = [
				player.global_position,
				player.global_position + perp * PLAYER_CONE_HIT_RADIUS,
				player.global_position - perp * PLAYER_CONE_HIT_RADIUS
			]
			var has_los := false
			for target in ray_targets:
				var to_target := target - guard_pos
				var target_dist := to_target.length()
				if target_dist < 0.001:
					has_los = true
					break
				var ray_dir := to_target / target_dist
				var query := PhysicsRayQueryParameters2D.create(guard_pos, target)
				query.exclude = exclude_rids
				# Flying guards ignore world blockers; side guards respect sidescroll platforms.
				if _guard_los_hits_players_only(guard):
					query.collision_mask = PhysicsLayers.PLAYER
				elif _is_sidescroll_realm_guard_node(guard):
					query.collision_mask = PhysicsLayers.PLAYER | PhysicsLayers.SIDESCROLL_WORLD
				else:
					query.collision_mask = (
						PhysicsLayers.PLAYER
						| PhysicsLayers.TOPDOWN_WORLD
						| PhysicsLayers.VISION_BLOCKER
					)
				var result: Dictionary = space.intersect_ray(query)
				if result.is_empty():
					continue
				var collider: Object = result.get("collider", null)
				if collider == player:
					has_los = true
					break
			if has_los:
				_seen_by_guard(peer_id)


func _is_guard_inside_obstacle(guard: Node2D) -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = guard.global_position
	q.collision_mask = PhysicsLayers.TOPDOWN_WORLD
	q.exclude = [guard.get_rid()]
	var hits: Array[Dictionary] = get_world_2d().direct_space_state.intersect_point(q, 8)
	for h in hits:
		var col: Object = h.get("collider", null)
		if col != null and col.has_method("get_obstacle_size_for_network"):
			return true
	return false


func _skill_level_strike_threshold(peer_id: int) -> int:
	var pid: int = int(peer_id)
	var info: Variant = Lobby.players.get(pid, Lobby.players.get(peer_id, {}))
	if info is Dictionary:
		return Lobby.get_elimination_strike_threshold_for_skill_level(
			str((info as Dictionary).get("skill_level", ""))
		)
	return Lobby.get_elimination_strike_threshold_for_skill_level("")


func _strike_elimination_threshold(peer_id: int) -> int:
	return _skill_level_strike_threshold(peer_id) + int(_player_extra_strike_capacity.get(peer_id, 0))


func _apply_strike_threshold_for_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var th: int = _strike_elimination_threshold(peer_id)
	var player_node: Node = players_container.get_node_or_null(str(peer_id))
	if player_node and player_node.has_method("set_elimination_strike_threshold"):
		player_node.set_elimination_strike_threshold.rpc(th)


func apply_extra_hits_for_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if _player_eliminated.get(peer_id, true):
		return
	_player_extra_strike_capacity[peer_id] = _player_extra_strike_capacity.get(peer_id, 0) + 5
	_apply_strike_threshold_for_peer(peer_id)


@rpc("any_peer", "reliable")
func request_extra_hits() -> void:
	if not multiplayer.is_server():
		return
	apply_extra_hits_for_peer(multiplayer.get_remote_sender_id())


func apply_move_speed_boost_for_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if not _game_started or _game_won or _game_failed:
		return
	if _player_eliminated.get(peer_id, true):
		return
	if _player_used_m.get(peer_id, false):
		return
	var player_node: Node = players_container.get_node_or_null(str(peer_id))
	if player_node == null or not is_instance_valid(player_node):
		return
	_player_used_m[peer_id] = true
	if player_node.has_method("apply_move_speed_m_boost"):
		player_node.apply_move_speed_m_boost.rpc()


@rpc("any_peer", "reliable")
func request_move_speed_boost() -> void:
	if not multiplayer.is_server():
		return
	apply_move_speed_boost_for_peer(multiplayer.get_remote_sender_id())


func peer_bombs_remaining(peer_id: int) -> int:
	if Lobby.is_coop_mode():
		return Lobby.get_coop_mission_bombs_for_peer(int(peer_id))
	return Lobby.get_full_game_bombs_remaining(int(peer_id))


func peer_can_drop_bomb(peer_id: int) -> bool:
	return peer_bombs_remaining(peer_id) > 0


func apply_drop_bomb_for_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if not _game_started or _game_won or _game_failed:
		return
	if _player_eliminated.get(peer_id, true):
		return
	var used_bomb: bool = false
	if Lobby.is_coop_mode():
		used_bomb = Lobby.use_coop_mission_bomb_as_server(peer_id)
	elif Lobby.is_full_game_mode():
		used_bomb = Lobby.use_full_game_bomb_as_server(peer_id)
	else:
		return
	if not used_bomb:
		return
	var player_node: Node2D = players_container.get_node_or_null(str(peer_id)) as Node2D
	if player_node == null or not is_instance_valid(player_node):
		return
	var pos: Vector2 = player_node.global_position
	var realm: int = _player_realm_for_peer(peer_id)
	_bomb_id_seq += 1
	var bomb_id: int = _bomb_id_seq
	var due_msec := Time.get_ticks_msec() + int(round(BOMB_FUSE_SEC * 1000.0))
	_delayed_guard_effect_tasks.append({
		"kind": "bomb_fuse",
		"bomb_id": bomb_id,
		"owner_peer_id": peer_id,
		"pos": pos,
		"realm": realm,
		"due_msec": due_msec,
	})
	sync_bomb_placed.rpc(bomb_id, pos, peer_id)


@rpc("any_peer", "reliable")
func request_drop_bomb() -> void:
	if not multiplayer.is_server():
		return
	apply_drop_bomb_for_peer(multiplayer.get_remote_sender_id())


func _refresh_bomb_action_ui() -> void:
	if _virtual_mobile_actions != null and is_instance_valid(_virtual_mobile_actions):
		_virtual_mobile_actions.configure(_build_mobile_action_specs())
	_refresh_controls_hint()


@rpc("call_local", "reliable")
func sync_bomb_placed(bomb_id: int, pos: Vector2, owner_peer_id: int) -> void:
	_spawn_bomb_visual(bomb_id, pos, owner_peer_id)
	_refresh_bomb_action_ui()


@rpc("call_local", "reliable")
func sync_bomb_exploded(bomb_id: int, pos: Vector2) -> void:
	_remove_bomb_visual(bomb_id)
	_spawn_bomb_explosion_visual(pos)
	_refresh_bomb_action_ui()


func _spawn_bomb_visual(bomb_id: int, pos: Vector2, owner_peer_id: int) -> void:
	_remove_bomb_visual(bomb_id)
	if bombs_container == null:
		return
	var bomb: Node2D = BOMB_SCENE.instantiate() as Node2D
	if bomb == null:
		return
	bomb.name = "Bomb%d" % bomb_id
	bomb.global_position = pos
	if bomb.has_method("setup"):
		bomb.setup(bomb_id, owner_peer_id, BOMB_FUSE_SEC)
	bombs_container.add_child(bomb)
	_bomb_nodes[bomb_id] = bomb


func _spawn_bomb_explosion_visual(pos: Vector2) -> void:
	if bombs_container == null:
		return
	var explosion: Node2D = BOMB_EXPLOSION_SCENE.instantiate() as Node2D
	if explosion == null:
		return
	explosion.global_position = pos
	if explosion.has_method("setup"):
		explosion.setup(BOMB_EXPLOSION_RADIUS)
	bombs_container.add_child(explosion)


func _remove_bomb_visual(bomb_id: int) -> void:
	if not _bomb_nodes.has(bomb_id):
		return
	var bomb: Variant = _bomb_nodes[bomb_id]
	_bomb_nodes.erase(bomb_id)
	if bomb is Node and is_instance_valid(bomb):
		(bomb as Node).queue_free()


func _clear_all_bombs() -> void:
	for bomb_id in _bomb_nodes.keys():
		_remove_bomb_visual(int(bomb_id))
	if bombs_container != null:
		for child in bombs_container.get_children():
			if is_instance_valid(child):
				child.queue_free()


func _resolve_bomb_explosion(task: Dictionary) -> void:
	if not multiplayer.is_server():
		return
	var bomb_id: int = int(task.get("bomb_id", 0))
	var pos: Vector2 = task.get("pos", Vector2.ZERO)
	var realm: int = int(task.get("realm", PlayerRealm.TOPDOWN))
	sync_bomb_exploded.rpc(bomb_id, pos)
	_active_bomb_explosions.append({
		"pos": pos,
		"realm": realm,
		"start_msec": Time.get_ticks_msec(),
		"hit_guards": {},
		"players_hit": {},
	})


func _process_active_bomb_explosions() -> void:
	if not multiplayer.is_server() or _active_bomb_explosions.is_empty():
		return
	var now_msec := Time.get_ticks_msec()
	var duration_sec: float = BOMB_EXPLOSION_SCRIPT.DURATION_SEC
	var remaining: Array = []
	var roster_dirty := false
	var fail_check := false
	for exp_v in _active_bomb_explosions:
		if typeof(exp_v) != TYPE_DICTIONARY:
			continue
		var exp: Dictionary = exp_v
		var start_msec: int = int(exp.get("start_msec", 0))
		var elapsed_sec := (now_msec - start_msec) / 1000.0
		if elapsed_sec >= duration_sec:
			continue
		remaining.append(exp)
		var pos: Vector2 = exp.get("pos", Vector2.ZERO)
		var realm: int = int(exp.get("realm", PlayerRealm.TOPDOWN))
		var wave_r := BOMB_EXPLOSION_SCRIPT.wave_radius(BOMB_EXPLOSION_RADIUS, elapsed_sec)
		var wave_r_sq := wave_r * wave_r
		var hit_guards: Dictionary = exp.get("hit_guards", {})
		var players_hit: Dictionary = exp.get("players_hit", {})
		for guard in guards_container.get_children():
			if not is_instance_valid(guard):
				continue
			var guard_id: int = guard.get_instance_id()
			if hit_guards.has(guard_id):
				continue
			if not _guard_matches_player_realm(guard, realm):
				continue
			if pos.distance_squared_to((guard as Node2D).global_position) <= wave_r_sq:
				hit_guards[guard_id] = true
				guard.queue_free()
				roster_dirty = true
		for child in players_container.get_children():
			var player: Node2D = child as Node2D
			if player == null or not is_instance_valid(player):
				continue
			var pid: int = int(player.name)
			if players_hit.has(pid):
				continue
			if _player_eliminated.get(pid, true):
				continue
			if _player_realm_for_peer(pid) != realm:
				continue
			if pos.distance_squared_to(player.global_position) > wave_r_sq:
				continue
			players_hit[pid] = true
			_drop_briefcase_if_carrier_eliminated(pid)
			_player_eliminated[pid] = true
			player.eliminate_by_bomb.rpc()
			fail_check = true
		exp["hit_guards"] = hit_guards
		exp["players_hit"] = players_hit
	_active_bomb_explosions = remaining
	if roster_dirty:
		_sync_all_npc_guard_rosters_to_clients()
	if fail_check:
		_check_game_failed()


func apply_cloak_reduce_strike_for_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if not _game_started or _game_won or _game_failed:
		return
	if Lobby.is_single_mission_like():
		return
	if int(peer_id) != Lobby.full_game_cloak_first_pick_peer_id:
		return
	if not Lobby.full_game_cloak_reduce_strike_unused:
		return
	if _player_eliminated.get(peer_id, true):
		return
	Lobby.mark_full_game_cloak_reduce_strike_used_as_server()
	var cur: int = int(_player_strikes.get(peer_id, 0))
	var new_s: int = maxi(0, cur - 1)
	_player_strikes[peer_id] = new_s
	var player_node: Node = players_container.get_node_or_null(str(peer_id))
	if player_node:
		var elim_th := _strike_elimination_threshold(peer_id)
		player_node.apply_guard_strike_feedback.rpc(new_s, _player_immune_until.get(peer_id, 0), new_s < elim_th)
	_spawn_cloak_bonus_flying_guards()


@rpc("any_peer", "reliable")
func request_cloak_reduce_strike() -> void:
	if not multiplayer.is_server():
		return
	apply_cloak_reduce_strike_for_peer(multiplayer.get_remote_sender_id())


func _seen_by_guard(peer_id: int) -> void:
	if _player_eliminated.get(peer_id, true):
		return
	var now := Time.get_ticks_msec()
	if now < _player_immune_until.get(peer_id, 0):
		return
	_player_strikes[peer_id] = _player_strikes.get(peer_id, 0) + 1
	_player_immune_until[peer_id] = now + IMMUNITY_MSEC
	var player_node: Node = players_container.get_node_or_null(str(peer_id))
	if not player_node:
		return
	var elim_th := _strike_elimination_threshold(peer_id)
	player_node.apply_guard_strike_feedback.rpc(_player_strikes[peer_id], _player_immune_until[peer_id], _player_strikes[peer_id] < elim_th)
	if _player_strikes[peer_id] >= elim_th:
		_drop_briefcase_if_carrier_eliminated(peer_id)
		_player_eliminated[peer_id] = true
		player_node.eliminate.rpc()


func _check_mission_time_limit() -> void:
	if not _game_started or _game_won or _game_failed:
		return
	if _mission_deadline_msec <= 0:
		return
	if Time.get_ticks_msec() < _mission_deadline_msec:
		return
	for peer_id in Lobby.get_session_participant_peer_ids():
		if _player_eliminated.get(peer_id, true):
			continue
		var player_node: Node = players_container.get_node_or_null(str(peer_id))
		if player_node:
			_drop_briefcase_if_carrier_eliminated(peer_id)
			_player_eliminated[peer_id] = true
			player_node.eliminate.rpc()
	_mission_deadline_msec = 0
	_mission_timer_sync_last_sent_sec = -1
	_game_failed = true
	game_failed.rpc()


func _check_game_failed() -> void:
	if _game_won or _game_failed:
		return
	# Only check after game has started and player state is initialized
	if not _game_started:
		return
	var active_duty_roster: int = 0
	var active_alive: int = 0
	for peer_id in Lobby.get_session_participant_peer_ids():
		var pid: int = int(peer_id)
		if not _peer_has_active_duty(pid):
			continue
		active_duty_roster += 1
		if not _player_eliminated.get(pid, false):
			active_alive += 1
	# All Active-duty players eliminated → fail (Support alone cannot complete the mission).
	if active_duty_roster > 0 and active_alive == 0:
		_game_failed = true
		game_failed.rpc()
		return
	var remaining: int = 0
	for peer_id in Lobby.get_session_participant_peer_ids():
		if not _player_eliminated.get(peer_id, false):
			remaining += 1
	# Mission 1 & 2: fail only when no players left (win condition can no longer be met)
	# Mission 3: fail when fewer than 2 players left (need two Active players in the goal with the briefcase)
	var mission: int = Lobby.selected_mission
	var fail_threshold: int = 2 if mission == 3 else 1
	if remaining < fail_threshold:
		_game_failed = true
		game_failed.rpc()


func _emit_game_won() -> void:
	game_won.rpc()


@rpc("any_peer", "call_local", "reliable")
func game_won() -> void:
	_game_won = true
	_mission_deadline_msec = 0
	_mission_timer_sync_last_sent_sec = -1
	if multiplayer.is_server():
		Lobby.record_mission_outcome(true)
		if Lobby.is_coop_mode() and _coop_mission_first_finisher_peer_id != 0:
			Lobby.award_coop_victory_point(_coop_mission_first_finisher_peer_id)
	if _victory_sound and _victory_sound.stream:
		_victory_sound.play()
	_end_game()


@rpc("any_peer", "call_local", "reliable")
func game_failed() -> void:
	_game_failed = true
	_mission_deadline_msec = 0
	_mission_timer_sync_last_sent_sec = -1
	if multiplayer.is_server():
		Lobby.record_mission_outcome(false)
	_end_game()


func _end_game() -> void:
	MusicManager.stop_all()
	# Freeze NPCs
	guards_container.set_process(false)
	guards_container.set_physics_process(false)
	orbs_container.set_process(false)
	orbs_container.set_physics_process(false)
	_show_end_summary()


func _return_to_lobby(show_round_lobby: bool = false) -> void:
	var path := "res://full_game_lobby.tscn" if show_round_lobby else "res://main.tscn"
	begin_host_orchestrated_scene_exit(path, {"show_round_lobby": show_round_lobby})


## Host-only: free spawner nodes while clients are still in-game, then change scene for everyone.
func begin_host_orchestrated_scene_exit(target_path: String, exit_flags: Dictionary = {}) -> void:
	var mp := get_multiplayer()
	if mp == null or mp.multiplayer_peer == null:
		_apply_game_scene_exit_flags(exit_flags)
		Lobby.suppress_multiplayer_poll_for_msec(GAME_SCENE_EXIT_POLL_SUPPRESS_MSEC)
		get_tree().change_scene_to_file(target_path)
		if target_path != "res://game.tscn":
			Lobby.call_deferred("_ensure_lobby_fonts_on_current_scene")
		return
	if not mp.is_server():
		return
	if _scene_exit_in_progress:
		return
	_scene_exit_in_progress = true
	_pending_exit_path = target_path
	_pending_exit_flags = exit_flags.duplicate()
	prepare_game_scene_despawn.rpc()
	_host_scene_exit_delay()


func _host_scene_exit_delay() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(GAME_SCENE_EXIT_DESPAWN_DELAY_SEC).timeout
	if not is_instance_valid(self):
		return
	var cfg := _pending_exit_flags.duplicate()
	cfg["path"] = _pending_exit_path
	complete_game_scene_exit.rpc(cfg)
	_scene_exit_in_progress = false


@rpc("call_local", "reliable")
func prepare_game_scene_despawn() -> void:
	if multiplayer.is_server():
		_release_all_spawner_nodes_on_host()


func _release_all_spawner_nodes_on_host() -> void:
	if not multiplayer.is_server():
		return
	for container in [players_container, guards_container, orbs_container]:
		if container == null or not is_instance_valid(container):
			continue
		for child in container.get_children():
			if is_instance_valid(child):
				child.queue_free()


@rpc("call_local", "reliable")
func complete_game_scene_exit(exit_config: Dictionary) -> void:
	_apply_game_scene_exit_flags(exit_config)
	Lobby.suppress_multiplayer_poll_for_msec(GAME_SCENE_EXIT_POLL_SUPPRESS_MSEC)
	var path: String = str(exit_config.get("path", "res://main.tscn"))
	get_tree().change_scene_to_file(path)
	if path != "res://game.tscn":
		Lobby.call_deferred("_ensure_lobby_fonts_on_current_scene")


func _apply_game_scene_exit_flags(exit_flags: Dictionary) -> void:
	if exit_flags.has("restore_start_lobby"):
		Lobby.restore_start_lobby_on_next_main_load = bool(exit_flags["restore_start_lobby"])
	if exit_flags.has("show_round_lobby"):
		Lobby.show_round_lobby_on_next_main_load = bool(exit_flags["show_round_lobby"])
	if exit_flags.has("full_game_rounds_completed"):
		Lobby.full_game_rounds_completed = maxi(0, int(exit_flags["full_game_rounds_completed"]))
	if exit_flags.get("disconnect", false):
		Lobby.remove_multiplayer_peer()


func _show_end_summary() -> void:
	if end_summary_backdrop:
		end_summary_backdrop.visible = true
	if end_summary_panel:
		end_summary_panel.visible = true
	if end_summary_title_label:
		end_summary_title_label.text = _coop_end_summary_title_text() if Lobby.is_coop_mode() else (
			"Mission Success" if _game_won else "Mission Failed"
		)
	if end_summary_winners_label:
		var winners_text := _envelope_winners_summary_text()
		var env_block := _envelope_counts_label_text(true)
		if Lobby.is_single_mission_like():
			end_summary_winners_label.text = "%s\n\n%s\n%s\n%s" % [
				env_block,
				winners_text,
				_origin_state_counts_summary_text(),
				_duty_state_report_summary_text()
			]
		else:
			end_summary_winners_label.text = "%s\n\n%s" % [env_block, winners_text]
	if end_summary_continue_button:
		_refresh_end_summary_continue_button_visibility()
	if Lobby.is_coop_mode() and multiplayer.is_server():
		if not _game_won:
			Lobby.record_coop_mission_failure()
		Lobby.stash_coop_pending_mission_artifacts(_mission_artifact_counts_for_vote_penalty())
	elif Lobby.is_coop_mode() and multiplayer.multiplayer_peer != null and not multiplayer.is_server():
		Lobby.request_coop_session_snapshot.rpc_id(1)
	_refresh_end_summary_host_choice_ui()
	_push_lobby_envelope_state_from_mission_results()
	call_deferred("_refresh_end_summary_envelope_tie_ui")
	call_deferred("_refresh_end_summary_continue_button_visibility")
	call_deferred("_refresh_end_summary_continue_button_state")


func _refresh_end_summary_host_choice_ui() -> void:
	if Lobby.is_full_game_mode():
		if end_summary_host_waiting_label:
			end_summary_host_waiting_label.visible = false
		if end_summary_same_group_button:
			end_summary_same_group_button.visible = false
		if end_summary_new_players_button:
			end_summary_new_players_button.visible = false
		return
	var can_choose: bool = Lobby.is_local_post_game_exit_chooser()
	var coop_same_group: bool = Lobby.is_coop_mode() and _coop_should_show_same_group_button()
	if end_summary_same_group_button:
		if coop_same_group:
			end_summary_same_group_button.text = "Same Group"
		elif Lobby.is_coop_mode():
			end_summary_same_group_button.text = "Next Level"
		else:
			end_summary_same_group_button.text = "Same Group"
		end_summary_same_group_button.visible = can_choose
	if end_summary_new_players_button:
		end_summary_new_players_button.visible = can_choose and not coop_same_group
	if end_summary_host_waiting_label:
		end_summary_host_waiting_label.visible = not can_choose


func _push_lobby_envelope_state_from_mission_results() -> void:
	if Lobby.is_single_mission_like():
		Lobby.apply_after_mission_envelope_lobby_arrays([], [], [], 0)
		return
	var snap: Dictionary = _build_after_mission_envelope_lobby_snapshot()
	Lobby.apply_after_mission_envelope_lobby_arrays(
		snap["envelope_peer_ids"],
		snap["envelope_counts"],
		snap["tie_peer_ids"],
		snap["winner_peer_id"]
	)


func _full_game_endgame_on_end_summary() -> bool:
	if Lobby.is_single_mission_like():
		return false
	if Lobby.missions_failed_count >= 3:
		return true
	if Lobby.missions_passed_count >= 3:
		return true
	if _game_won and Lobby.selected_mission == 3:
		return true
	if (
		not _game_won
		and Lobby.should_four_player_two_failures_two_hybrid_captains_humans_win()
	):
		return true
	return false


func _end_summary_envelope_tie_breaker_active() -> bool:
	if Lobby.is_single_mission_like() or _full_game_endgame_on_end_summary():
		return false
	return (
		Lobby.after_mission_lobby_envelope_tie_peer_ids.size() > 1
		and Lobby.after_mission_envelope_tie_needs_captain_pick()
	)


func _end_summary_envelope_tie_signature() -> String:
	var parts: Array[String] = []
	for x in Lobby.after_mission_lobby_envelope_tie_peer_ids:
		parts.append(str(int(x)))
	parts.sort()
	return ",".join(parts)


func _refresh_end_summary_envelope_tie_ui() -> void:
	if not end_summary_envelope_tie_hint:
		return
	var mp = get_multiplayer()
	if mp == null:
		return
	var endgame: bool = _full_game_endgame_on_end_summary()
	var show_tie_section: bool = (
		not endgame
		and Lobby.is_full_game_mode()
		and Lobby.after_mission_lobby_envelope_tie_peer_ids.size() > 1
	)
	var tie_needs: bool = Lobby.after_mission_envelope_tie_needs_captain_pick()
	var local_id: int = mp.get_unique_id() if mp.multiplayer_peer != null else 0
	var local_captain: bool = Lobby.is_captain_peer(local_id)
	end_summary_envelope_tie_hint.visible = show_tie_section and tie_needs
	end_summary_envelope_waiting_label.visible = show_tie_section and tie_needs and not local_captain
	end_summary_envelope_winner_pick_row.visible = show_tie_section and tie_needs and local_captain
	end_summary_envelope_tie_confirm_button.visible = show_tie_section and tie_needs and local_captain
	if end_summary_envelope_tie_confirm_button.visible:
		end_summary_envelope_tie_confirm_button.custom_minimum_size = Vector2(
			0, ENVELOPE_TIE_CONFIRM_BUTTON_HEIGHT
		)
	if not show_tie_section or not tie_needs:
		_last_end_summary_envelope_tie_sig = ""
		_refresh_end_summary_continue_button_visibility()
		_refresh_end_summary_continue_button_state()
		return
	if local_captain and end_summary_envelope_winner_pick_row.visible:
		var sig: String = _end_summary_envelope_tie_signature()
		if sig != _last_end_summary_envelope_tie_sig or end_summary_envelope_winner_pick_row.get_player_count() == 0:
			_last_end_summary_envelope_tie_sig = sig
			_populate_end_summary_envelope_tie_pick_row()
		_refresh_end_summary_envelope_tie_confirm_state()
	_refresh_end_summary_continue_button_visibility()
	_refresh_end_summary_continue_button_state()


func _populate_end_summary_envelope_tie_pick_row() -> void:
	if not end_summary_envelope_winner_pick_row:
		return
	var tied: Array = Lobby.after_mission_lobby_envelope_tie_peer_ids.duplicate()
	if tied.is_empty():
		return
	tied.sort_custom(func(a, b):
		var na: String = Lobby.get_lobby_player_display_name(int(a)).to_lower()
		var nb: String = Lobby.get_lobby_player_display_name(int(b)).to_lower()
		if na == nb:
			return int(a) < int(b)
		return na < nb
	)
	end_summary_envelope_winner_pick_row.setup_players(tied, 0, true)


func _refresh_end_summary_envelope_tie_confirm_state() -> void:
	if not end_summary_envelope_tie_confirm_button:
		return
	end_summary_envelope_tie_confirm_button.disabled = (
		not end_summary_envelope_winner_pick_row.has_valid_selection()
	)


func _refresh_end_summary_continue_button_visibility() -> void:
	if not end_summary_continue_button:
		return
	if Lobby.is_single_mission_like():
		end_summary_continue_button.visible = false
		return
	var mp = get_multiplayer()
	if mp == null or mp.multiplayer_peer == null:
		end_summary_continue_button.visible = false
		return
	var is_captain: bool = Lobby.is_captain_peer(mp.get_unique_id())
	end_summary_continue_button.visible = is_captain and not _end_summary_envelope_tie_breaker_active()


func _refresh_end_summary_continue_button_state() -> void:
	if not end_summary_continue_button or not end_summary_continue_button.visible:
		return
	if Lobby.is_single_mission_like():
		end_summary_continue_button.disabled = false
		return
	if _full_game_endgame_on_end_summary():
		end_summary_continue_button.disabled = false
		return
	end_summary_continue_button.disabled = not Lobby.after_mission_envelope_can_captain_continue()


func _on_end_summary_envelope_winner_pick_row_player_selected(_peer_id: int) -> void:
	_refresh_end_summary_envelope_tie_confirm_state()


func _on_end_summary_envelope_tie_confirm_pressed() -> void:
	var mp = get_multiplayer()
	if mp == null or mp.multiplayer_peer == null:
		return
	if not Lobby.is_captain_peer(mp.get_unique_id()):
		return
	if not end_summary_envelope_winner_pick_row.has_valid_selection():
		return
	var chosen: int = end_summary_envelope_winner_pick_row.get_selected_peer_id()
	if chosen < 1:
		return
	if multiplayer.is_server():
		Lobby.server_submit_after_mission_envelope_winner_from_local_captain(chosen)
	else:
		Lobby.request_submit_after_mission_envelope_winner.rpc_id(1, chosen)


func _on_lobby_after_mission_envelope_updated_for_end_summary() -> void:
	if not is_inside_tree():
		return
	if end_summary_panel == null or not end_summary_panel.visible:
		return
	call_deferred("_refresh_end_summary_envelope_tie_ui")
	call_deferred("_refresh_end_summary_continue_button_visibility")
	call_deferred("_refresh_end_summary_continue_button_state")
	call_deferred("_try_auto_continue_after_envelope_tie_resolved")


func _on_coop_session_updated_for_end_summary() -> void:
	if not is_inside_tree():
		return
	if end_summary_panel == null or not end_summary_panel.visible:
		return
	if not Lobby.is_coop_mode():
		return
	if end_summary_title_label:
		end_summary_title_label.text = _coop_end_summary_title_text()
	_refresh_end_summary_host_choice_ui()


func _coop_should_show_same_group_button() -> bool:
	if not Lobby.is_coop_mode():
		return false
	if Lobby.is_coop_run_ended():
		return true
	if not _game_won or _coop_mission_first_finisher_peer_id == 0:
		return false
	var finisher: int = _coop_mission_first_finisher_peer_id
	var target: int = Lobby.get_coop_victory_points_target()
	var pts: int = Lobby.get_coop_victory_points_for_peer(finisher)
	return pts >= target or pts + 1 >= target


func _coop_end_summary_title_text() -> String:
	var title := "Mission Success" if _game_won else "Mission Failed"
	var vp_winner: int = Lobby.get_coop_victory_point_winner_peer_id()
	if vp_winner != 0:
		title = "%s wins Semi Co-op!" % Lobby.get_lobby_player_display_name(vp_winner)
		title += "\n%s" % Lobby.get_coop_victory_points_display_text()
	elif _game_won:
		title += "\n%s" % Lobby.get_coop_victory_points_display_text()
		title += "\n%s" % Lobby.get_coop_fail_count_display_text()
	else:
		title += "\n%s" % Lobby.get_coop_victory_points_display_text()
		title += "\n%s" % Lobby.get_coop_fail_count_display_text()
	if Lobby.is_coop_run_ended() and vp_winner == 0:
		title = "Semi Co-op Run Over\n%s" % Lobby.get_coop_fail_count_display_text()
		title += "\n%s" % Lobby.get_coop_victory_points_display_text()
	return title


func _try_auto_continue_after_envelope_tie_resolved() -> void:
	if not multiplayer.is_server():
		return
	if end_summary_panel == null or not end_summary_panel.visible:
		return
	if not Lobby.after_mission_skip_envelope_recap:
		return
	if not Lobby.after_mission_envelope_can_captain_continue():
		return
	_server_handle_end_summary_continue()


func _peer_shows_eliminated_on_end_summary(pid: int) -> bool:
	return _peer_is_eliminated(pid)


func _peer_is_eliminated(pid: int) -> bool:
	var pl := players_container.get_node_or_null(str(pid))
	if pl != null and pl.get("eliminated") != null:
		return pl.eliminated as bool
	return _player_eliminated.get(pid, false)


func _bbcode_escape_plain(text: String) -> String:
	return text.replace("[", "[lb]")


func _envelope_player_display_label(peer_id: int) -> String:
	var pid: int = int(peer_id)
	var info: Dictionary = {}
	if Lobby.players.has(pid) and Lobby.players[pid] is Dictionary:
		info = Lobby.players[pid]
	elif Lobby.players.has(str(pid)) and Lobby.players[str(pid)] is Dictionary:
		info = Lobby.players[str(pid)]
	var player_name := str(info.get("name", "")).strip_edges()
	if player_name.is_empty():
		player_name = "Player %s" % str(pid)
	var color_name := str(info.get("color", "")).strip_edges()
	if color_name.is_empty():
		color_name = "Unknown"
	return "%s (%s)" % [player_name, color_name]


func _envelope_counts_label_text(end_summary: bool = false) -> String:
	var rows: Array[String] = []
	for peer_id in Lobby.get_session_participant_peer_ids():
		var pid: int = int(peer_id)
		var count := int(_player_envelope_counts.get(peer_id, _player_envelope_counts.get(pid, 0)))
		var display_label := _envelope_player_display_label(pid)
		if end_summary:
			if _peer_shows_eliminated_on_end_summary(pid):
				rows.append("%s: 0 - ELIMINATED (%d)" % [display_label, count])
			else:
				rows.append("%s: %d" % [display_label, count])
		else:
			var name_part := _bbcode_escape_plain(display_label)
			if _peer_is_eliminated(pid):
				rows.append("[s]%s[/s]: %d" % [name_part, count])
			else:
				rows.append("%s: %d" % [name_part, count])
	rows.sort()
	var body := "\n".join(rows)
	if end_summary:
		return "Artifacts\n%s" % body
	return "Artifacts\n%s" % body


func _refresh_hybrid_envelope_count_label() -> void:
	if hybrid_envelope_count_label == null:
		return
	var local_id: int = multiplayer.get_unique_id() if multiplayer.multiplayer_peer != null else 0
	var show: bool = _mission_has_artifacts() and _peer_is_hybrid(local_id)
	hybrid_envelope_count_label.visible = show
	if not show:
		return
	var total: int = _hybrid_total_envelope_count()
	var line: String = ""
	if Lobby.selected_mission == 3 and _peer_is_hybrid_support(local_id):
		line = "Hybrid artifacts: %d / %d" % [total, MISSION3_HYBRID_SUPPORT_HUNTER_ENVELOPE_THRESHOLD]
		if hybrid_support_hunters_unlocked_mission3():
			line += "\nHybrids may use FAIL (hunters)"
	elif _peer_is_hybrid_active(local_id):
		line = "Hybrid artifacts: %d / %d" % [total, HYBRID_ACTIVE_FAIL_ARTIFACT_THRESHOLD]
		if hybrid_active_fail_artifacts_unlocked():
			line += "\nActive may use FAIL"
		else:
			line += "\nCollect %d hybrid artifacts to unlock FAIL" % HYBRID_ACTIVE_FAIL_ARTIFACT_THRESHOLD
	else:
		line = "Hybrid artifacts: %d" % total
	hybrid_envelope_count_label.text = line


func _envelope_winners_summary_text() -> String:
	var max_count := -1
	for pid in Lobby.get_session_participant_peer_ids():
		var pid_i: int = int(pid)
		var effective := 0 if _peer_shows_eliminated_on_end_summary(pid_i) else int(_player_envelope_counts.get(pid, 0))
		max_count = maxi(max_count, effective)
	if max_count < 0:
		max_count = 0
	var winner_names: Array[String] = []
	for pid in Lobby.get_session_participant_peer_ids():
		var pid_i: int = int(pid)
		var effective := 0 if _peer_shows_eliminated_on_end_summary(pid_i) else int(_player_envelope_counts.get(pid, 0))
		if effective != max_count:
			continue
		var info: Dictionary = Lobby.players[pid] if Lobby.players[pid] is Dictionary else {}
		var player_name := str(info.get("name", "")).strip_edges()
		if player_name.is_empty():
			player_name = "Player %s" % str(pid)
		winner_names.append(player_name)
	winner_names.sort()
	if winner_names.size() <= 1:
		var single_name := winner_names[0] if winner_names.size() == 1 else "No player"
		return "Top artifact collector: %s (%d)" % [single_name, max_count]
	return "Top artifact collectors (tie): %s (%d each)" % [", ".join(winner_names), max_count]


func _origin_state_counts_summary_text() -> String:
	var human_count: int = 0
	var hybrid_count: int = 0
	for pid_v in Lobby.get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		var player_node: Node = players_container.get_node_or_null(str(pid))
		if player_node != null and player_node.get("origin_state") != null:
			if int(player_node.get("origin_state")) == 0:
				human_count += 1
			else:
				hybrid_count += 1
			continue
		var info: Variant = Lobby.players.get(pid, null)
		if info is Dictionary:
			if Lobby.is_full_game_mode():
				if Lobby.is_hybrid_primary_state(Lobby.get_primary_state_for_peer(pid)):
					hybrid_count += 1
				else:
					human_count += 1
				continue
			var role_name: String = str((info as Dictionary).get("role", "")).to_lower()
			if role_name.find("hybrid") != -1:
				hybrid_count += 1
			else:
				human_count += 1
		else:
			human_count += 1
	return "Human players: %d\nHybrid players: %d" % [human_count, hybrid_count]


func _duty_state_report_summary_text() -> String:
	var mission_players: Array[String] = []
	var support_players: Array[String] = []
	for pid_v in Lobby.get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		var player_name: String = _player_display_name(pid)
		var player_node: Node = players_container.get_node_or_null(str(pid))
		if player_node != null and player_node.get("duty_state") != null:
			if int(player_node.get("duty_state")) == 1:
				support_players.append(player_name)
			else:
				mission_players.append(player_name)
			continue
		var info: Variant = Lobby.players.get(pid, null)
		if info is Dictionary:
			if Lobby.is_full_game_mode():
				if Lobby.get_full_game_mission_state_for_peer(pid) == Lobby.FULL_GAME_MISSION_STATE_SUPPORT:
					support_players.append(player_name)
				else:
					mission_players.append(player_name)
				continue
			var role_name: String = str((info as Dictionary).get("role", "")).to_lower()
			if role_name.find("support") != -1:
				support_players.append(player_name)
			else:
				mission_players.append(player_name)
		else:
			mission_players.append(player_name)
	mission_players.sort()
	support_players.sort()
	var mission_text: String = ", ".join(mission_players) if not mission_players.is_empty() else "None"
	var support_text: String = ", ".join(support_players) if not support_players.is_empty() else "None"
	return "Active state players: %s\nSupport state players: %s" % [mission_text, support_text]


func _player_display_name(peer_id: int) -> String:
	var info: Dictionary = Lobby.players[peer_id] if Lobby.players[peer_id] is Dictionary else {}
	var player_name := str(info.get("name", "")).strip_edges()
	if player_name.is_empty():
		player_name = "Player %s" % str(peer_id)
	return player_name


func _on_end_summary_same_group_pressed() -> void:
	if not Lobby.is_local_post_game_exit_chooser():
		return
	if Lobby.is_coop_mode():
		if _coop_should_show_same_group_button():
			if multiplayer.is_server():
				Lobby.server_coop_return_to_game_mode_select()
			else:
				Lobby.request_party_coop_same_group_rematch.rpc_id(1)
			return
		if multiplayer.is_server():
			Lobby.server_coop_next_level_from_mission(_mission_artifact_counts_for_vote_penalty())
		else:
			Lobby.request_party_coop_next_level.rpc_id(1)
		return
	if not multiplayer.is_server() or not Lobby.is_pure_single_mission_mode():
		return
	Lobby.prepare_same_group_rematch()
	begin_host_orchestrated_scene_exit(
		"res://main.tscn",
		{"restore_start_lobby": true, "show_round_lobby": false}
	)


func _on_end_summary_new_players_pressed() -> void:
	if not Lobby.is_local_post_game_exit_chooser():
		return
	if not Lobby.is_single_mission_like():
		return
	if not multiplayer.is_server():
		Lobby.request_party_new_players_lobby.rpc_id(1)
		return
	begin_host_orchestrated_scene_exit(
		"res://main.tscn",
		{"disconnect": true, "show_round_lobby": false, "restore_start_lobby": false}
	)


func _on_end_summary_continue_pressed() -> void:
	var mp = get_multiplayer()
	if mp == null or mp.multiplayer_peer == null:
		_return_to_lobby(false)
		return
	if mp.is_server():
		_server_handle_end_summary_continue()
	else:
		request_continue_to_lobby.rpc_id(1)


func _server_handle_end_summary_continue() -> void:
	if Lobby.is_full_game_mode() and Lobby.missions_failed_count >= 3:
		Lobby.reveal_primary_states_for_results()
		Lobby.load_game.rpc("res://final_results_lobby.tscn")
		return
	if Lobby.is_full_game_mode() and _game_won and Lobby.selected_mission == 3:
		Lobby.reveal_primary_states_for_results()
		Lobby.load_game.rpc("res://humans_win_lobby.tscn")
		return
	if (
		Lobby.is_full_game_mode()
		and not _game_won
		and Lobby.should_four_player_two_failures_two_hybrid_captains_humans_win()
	):
		Lobby.reveal_primary_states_for_results()
		Lobby.load_game.rpc("res://humans_win_lobby.tscn")
		return
	if Lobby.is_full_game_mode() and not _game_won and Lobby.should_four_player_last_chance_after_two_failures():
		Lobby.load_game.rpc("res://last_chance_lobby.tscn")
		return
	if Lobby.is_full_game_mode() and not Lobby.after_mission_envelope_can_captain_continue():
		return
	_server_route_after_mission_envelope_summary()


@rpc("any_peer", "reliable")
func request_continue_to_lobby() -> void:
	if not multiplayer.is_server():
		return
	if Lobby.is_full_game_mode() and Lobby.missions_failed_count >= 3:
		Lobby.reveal_primary_states_for_results()
		Lobby.load_game.rpc("res://final_results_lobby.tscn")
		return
	if Lobby.is_full_game_mode() and _game_won and Lobby.selected_mission == 3:
		Lobby.reveal_primary_states_for_results()
		Lobby.load_game.rpc("res://humans_win_lobby.tscn")
		return
	if (
		Lobby.is_full_game_mode()
		and not _game_won
		and Lobby.should_four_player_two_failures_two_hybrid_captains_humans_win()
	):
		Lobby.reveal_primary_states_for_results()
		Lobby.load_game.rpc("res://humans_win_lobby.tscn")
		return
	if Lobby.is_full_game_mode() and not _game_won and Lobby.should_four_player_last_chance_after_two_failures():
		Lobby.load_game.rpc("res://last_chance_lobby.tscn")
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if Lobby.is_full_game_mode():
		if not Lobby.is_captain_peer(sender_id):
			return
		if not Lobby.after_mission_envelope_can_captain_continue():
			return
	_server_route_after_mission_envelope_summary()


## Server-only: after envelope end-summary, advance full-game state and load the next lobby scene.
func _server_route_after_mission_envelope_summary() -> void:
	var full_game_round_lobby: bool = Lobby.is_full_game_mode()
	if not full_game_round_lobby:
		continue_to_lobby.rpc(false, Lobby.full_game_rounds_completed)
		return
	Lobby.apply_mission_artifact_vote_penalties(_mission_artifact_counts_for_vote_penalty())
	Lobby.advance_full_game_round(_game_won)
	if _should_use_after_mission_lobby():
		var n_after: int = Lobby.get_session_participant_count()
		var item_pool: PackedStringArray = Lobby.get_after_mission_item_pool_for_player_count(n_after)
		var picked_item: String = ""
		if item_pool.size() > 0:
			picked_item = item_pool[randi() % item_pool.size()]
			if n_after >= 5:
				Lobby.full_game_used_after_mission_items.append(picked_item)
		var env_snap: Dictionary = _pack_envelope_arrays_from_lobby_or_rebuild()
		Lobby.apply_after_mission_envelope_lobby_arrays(
			env_snap["envelope_peer_ids"],
			env_snap["envelope_counts"],
			env_snap["tie_peer_ids"],
			env_snap["winner_peer_id"]
		)
		continue_to_after_mission_lobby.rpc(
			Lobby.full_game_rounds_completed,
			picked_item,
			env_snap["envelope_peer_ids"],
			env_snap["envelope_counts"],
			env_snap["tie_peer_ids"],
			env_snap["winner_peer_id"]
		)
		return
	if Lobby.get_session_participant_count() == 4 and not _should_use_after_mission_lobby():
		continue_to_captain_chooses_lobby.rpc(Lobby.full_game_rounds_completed)
	else:
		continue_to_lobby.rpc(true, Lobby.full_game_rounds_completed)


func _should_use_after_mission_lobby() -> bool:
	return Lobby.full_game_uses_after_mission_lobby()


@rpc("call_local", "reliable")
func continue_to_lobby(show_round_lobby: bool = false, full_game_rounds_completed: int = 0) -> void:
	Lobby.restore_start_lobby_on_next_main_load = false
	Lobby.show_round_lobby_on_next_main_load = false
	if show_round_lobby:
		Lobby.full_game_rounds_completed = maxi(0, full_game_rounds_completed)
	if not multiplayer.is_server():
		return
	var path := "res://full_game_lobby.tscn" if show_round_lobby else "res://main.tscn"
	var flags := {"show_round_lobby": show_round_lobby}
	if show_round_lobby:
		flags["full_game_rounds_completed"] = Lobby.full_game_rounds_completed
	begin_host_orchestrated_scene_exit(path, flags)


@rpc("call_local", "reliable")
func continue_to_captain_chooses_lobby(full_game_rounds_completed_param: int) -> void:
	Lobby.show_round_lobby_on_next_main_load = false
	Lobby.full_game_rounds_completed = maxi(0, full_game_rounds_completed_param)
	if not multiplayer.is_server():
		return
	begin_host_orchestrated_scene_exit(
		"res://captain_chooses_lobby.tscn",
		{"full_game_rounds_completed": Lobby.full_game_rounds_completed}
	)


func _build_after_mission_envelope_lobby_snapshot() -> Dictionary:
	var effective_by_peer: Dictionary = {}
	var max_count: int = -1
	for peer_id in Lobby.get_session_participant_peer_ids():
		var pid: int = int(peer_id)
		var raw: int = int(_player_envelope_counts.get(pid, _player_envelope_counts.get(peer_id, 0)))
		var elim: bool = _peer_shows_eliminated_on_end_summary(pid)
		var eff: int = 0 if elim else raw
		effective_by_peer[pid] = eff
		max_count = maxi(max_count, eff)
	if max_count < 0:
		max_count = 0
	var at_max: Array[int] = []
	for peer_id in Lobby.get_session_participant_peer_ids():
		var pid: int = int(peer_id)
		if int(effective_by_peer[pid]) == max_count:
			at_max.append(pid)
	at_max.sort()
	var winner_peer_id: int = 0
	var tie_peer_ids: Array = []
	if at_max.size() == 1:
		winner_peer_id = at_max[0]
	else:
		tie_peer_ids.append_array(at_max)
	var envelope_peer_ids: Array = []
	var envelope_counts: Array = []
	for pid_v in effective_by_peer.keys():
		var pk: int = int(pid_v)
		envelope_peer_ids.append(pk)
		envelope_counts.append(int(effective_by_peer[pk]))
	return {
		"effective_by_peer": effective_by_peer,
		"envelope_peer_ids": envelope_peer_ids,
		"envelope_counts": envelope_counts,
		"tie_peer_ids": tie_peer_ids,
		"winner_peer_id": winner_peer_id,
	}


func _pack_envelope_arrays_from_lobby_or_rebuild() -> Dictionary:
	if not Lobby.after_mission_lobby_envelope_effective_by_peer.is_empty():
		var pids: Array = []
		var cnts: Array = []
		for k in Lobby.after_mission_lobby_envelope_effective_by_peer.keys():
			pids.append(int(k))
			cnts.append(int(Lobby.after_mission_lobby_envelope_effective_by_peer[k]))
		return {
			"envelope_peer_ids": pids,
			"envelope_counts": cnts,
			"tie_peer_ids": Lobby.after_mission_lobby_envelope_tie_peer_ids.duplicate(true),
			"winner_peer_id": Lobby.after_mission_lobby_envelope_winner_peer_id,
		}
	return _build_after_mission_envelope_lobby_snapshot()


@rpc("call_local", "reliable")
func continue_to_after_mission_lobby(
	full_game_rounds_completed_param: int,
	after_mission_selected_item: String = "",
	envelope_peer_ids: Array = [],
	envelope_counts: Array = [],
	envelope_tie_peer_ids: Array = [],
	envelope_winner_peer_id: int = 0
) -> void:
	Lobby.show_round_lobby_on_next_main_load = false
	Lobby.full_game_rounds_completed = maxi(0, full_game_rounds_completed_param)
	Lobby.after_mission_lobby_selected_item = after_mission_selected_item
	Lobby.apply_after_mission_envelope_lobby_arrays(
		envelope_peer_ids,
		envelope_counts,
		envelope_tie_peer_ids,
		envelope_winner_peer_id
	)
	Lobby.reset_after_mission_lab_test_for_current_lobby()
	Lobby.reset_after_mission_interrogation_for_current_lobby()
	Lobby.reset_after_mission_confide_for_current_lobby()
	Lobby.reset_after_mission_suppressor_for_current_lobby()
	Lobby.reset_after_mission_blackmail_for_current_lobby()
	Lobby.reset_after_mission_recount_for_current_lobby()
	Lobby.reset_after_mission_no_confidence_for_current_lobby()
	Lobby.reset_after_mission_mysterious_device_for_current_lobby()
	Lobby.reset_after_mission_cloak_for_current_lobby()
	if not multiplayer.is_server():
		return
	begin_host_orchestrated_scene_exit(
		"res://after_mission_lobby.tscn",
		{"full_game_rounds_completed": Lobby.full_game_rounds_completed}
	)


@rpc("any_peer", "reliable")
func request_transfer_briefcase() -> void:
	if not multiplayer.is_server():
		return
	var sender_id := multiplayer.get_remote_sender_id()
	_request_drop_briefcase_from_peer(sender_id)


func request_drop_briefcase_for_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	_request_drop_briefcase_from_peer(peer_id)


func _request_drop_briefcase_from_peer(peer_id: int) -> void:
	if not _can_player_carry_or_pickup_briefcase(peer_id):
		return
	if peer_id != _briefcase_carrier_peer_id:
		return
	if _player_eliminated.get(peer_id, true):
		return
	var carrier_node: Node = players_container.get_node_or_null(str(peer_id))
	if not carrier_node or not _briefcase or not is_instance_valid(_briefcase):
		return
	_drop_briefcase_from_carrier(peer_id)


func _drop_briefcase_if_carrier_eliminated(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if not Lobby.selected_mission_uses_briefcase():
		return
	if peer_id != _briefcase_carrier_peer_id:
		return
	if not _briefcase or not is_instance_valid(_briefcase):
		return
	var carrier_node := players_container.get_node_or_null(str(peer_id)) as Node2D
	if carrier_node == null or not is_instance_valid(carrier_node):
		return
	_drop_briefcase_from_carrier(peer_id)


func _first_eligible_briefcase_carrier(preferred_peer_id: int) -> int:
	if preferred_peer_id != 0 and _can_player_carry_or_pickup_briefcase(preferred_peer_id):
		return preferred_peer_id
	var peer_ids := Lobby.get_session_participant_peer_ids()
	peer_ids.sort()
	for pid_v in peer_ids:
		var pid: int = int(pid_v)
		if _can_player_carry_or_pickup_briefcase(pid):
			return pid
	return 0


func _can_player_carry_or_pickup_briefcase(peer_id: int) -> bool:
	if peer_id == 0:
		return false
	if _player_eliminated.get(peer_id, false):
		return false
	var player_node: Node = players_container.get_node_or_null(str(peer_id))
	if player_node != null and player_node.get("duty_state") != null:
		return int(player_node.get("duty_state")) != 1
	var info: Variant = Lobby.players.get(peer_id, null)
	if info is Dictionary:
		if Lobby.is_full_game_mode():
			return Lobby.get_full_game_mission_state_for_peer(peer_id) != Lobby.FULL_GAME_MISSION_STATE_SUPPORT
		var role_name: String = str((info as Dictionary).get("role", "")).to_lower()
		if role_name.find("support") != -1:
			return false
	return true


func _drop_briefcase_from_carrier(carrier_peer_id: int) -> void:
	if not _briefcase or not is_instance_valid(_briefcase):
		return
	var carrier_node := players_container.get_node_or_null(str(carrier_peer_id)) as Node2D
	if carrier_node == null or not is_instance_valid(carrier_node):
		return
	var drop_pos := carrier_node.global_position
	var old_parent := _briefcase.get_parent()
	if old_parent:
		old_parent.remove_child(_briefcase)
	players_container.add_child(_briefcase)
	_briefcase.global_position = drop_pos
	_briefcase.z_index = BRIEFCASE_DROPPED_Z_INDEX
	_briefcase_carrier_peer_id = BRIEFCASE_DROPPED_CARRIER_ID
	_reset_briefcase_drop_state(carrier_peer_id, true)
	set_briefcase_dropped.rpc(drop_pos, carrier_peer_id)


func _update_dropped_briefcase_pickup() -> void:
	if _briefcase_carrier_peer_id != BRIEFCASE_DROPPED_CARRIER_ID:
		return
	if not _briefcase or not is_instance_valid(_briefcase):
		return
	var briefcase_pos := _briefcase.global_position
	var pickup_d_sq := BRIEFCASE_PICKUP_DISTANCE * BRIEFCASE_PICKUP_DISTANCE
	for child in players_container.get_children():
		var player_node := child as Node2D
		if player_node == null or not is_instance_valid(player_node):
			continue
		var pid := int(player_node.name)
		if _player_eliminated.get(pid, true):
			continue
		if not _can_player_carry_or_pickup_briefcase(pid):
			continue
		var dist_sq := player_node.global_position.distance_squared_to(briefcase_pos)
		if pid == _briefcase_drop_owner_peer_id and _briefcase_drop_owner_must_reenter_pickup:
			if dist_sq <= pickup_d_sq:
				continue
			_briefcase_drop_owner_must_reenter_pickup = false
		if dist_sq <= pickup_d_sq:
			_set_briefcase_carrier_internal(pid)
			set_briefcase_carrier.rpc(pid)
			return


func _set_briefcase_carrier_internal(peer_id: int) -> void:
	_briefcase_carrier_peer_id = peer_id
	_reset_briefcase_drop_state(BRIEFCASE_DROPPED_CARRIER_ID, false)
	if not _briefcase or not is_instance_valid(_briefcase):
		return
	var new_carrier := players_container.get_node_or_null(str(peer_id))
	if new_carrier and _briefcase.get_parent() != new_carrier:
		var old_parent: Node = _briefcase.get_parent()
		if old_parent:
			old_parent.remove_child(_briefcase)
		new_carrier.add_child(_briefcase)
	_briefcase.position = Vector2.ZERO
	_briefcase.z_index = BRIEFCASE_CARRIED_Z_INDEX


@rpc("reliable", "call_local")
func set_briefcase_dropped(world_pos: Vector2, drop_owner_peer_id: int) -> void:
	_briefcase_carrier_peer_id = BRIEFCASE_DROPPED_CARRIER_ID
	_reset_briefcase_drop_state(drop_owner_peer_id, true)
	if not _briefcase or not is_instance_valid(_briefcase):
		return
	var old_parent: Node = _briefcase.get_parent()
	if old_parent:
		old_parent.remove_child(_briefcase)
	players_container.add_child(_briefcase)
	_briefcase.global_position = world_pos
	_briefcase.z_index = BRIEFCASE_DROPPED_Z_INDEX


func _reset_briefcase_drop_state(owner_peer_id: int, must_reenter_pickup: bool) -> void:
	_briefcase_drop_owner_peer_id = owner_peer_id
	_briefcase_drop_owner_must_reenter_pickup = must_reenter_pickup


@rpc("any_peer", "reliable", "call_local")
func request_activate_hunters() -> void:
	MusicManager.play_chase()
	if not multiplayer.is_server():
		return
	var from_peer: int = multiplayer.get_remote_sender_id()
	if from_peer == 0:
		from_peer = multiplayer.get_unique_id()
	_apply_activate_hunters_for_peer(from_peer)


func _apply_activate_hunters_for_peer(from_peer: int) -> void:
	if is_full_game_suppressor_first_pick_hunters_blocked_this_mission(from_peer):
		return
	if Lobby.is_peer_suppressed_basic_hybrid(from_peer):
		return
	var do_topdown_hunters: bool = can_peer_activate_topdown_hunters(from_peer)
	var do_sidescroll_hunters: bool = can_peer_activate_sidescroll_hunters(from_peer)
	if not do_topdown_hunters and not do_sidescroll_hunters:
		return
	if _player_used_f.get(from_peer, false):
		return
	_player_used_f[from_peer] = true
	if do_topdown_hunters:
		_convert_all_eligible_topdown_orbs_to_hunters()
	if _uses_manhole_sidescroll() and (do_topdown_hunters or do_sidescroll_hunters):
		_activate_sidescroll_hunters_on_t()


func _convert_all_eligible_topdown_orbs_to_hunters() -> void:
	for child in orbs_container.get_children():
		if not _orb_eligible_for_topdown_hunter_conversion(child):
			continue
		if child.get("is_hunter"):
			continue
		child.become_hunter()
		var nearest: Node2D = _get_nearest_chase_target_for_hunter(child as Node2D)
		if nearest:
			child.set_chase_target(nearest)


func _apply_coop_mission_loadout() -> void:
	for pid_v in Lobby.get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		var extra_hits: int = Lobby.get_coop_mission_extra_hits_for_peer(pid)
		if extra_hits > 0:
			_player_extra_strike_capacity[pid] = int(_player_extra_strike_capacity.get(pid, 0)) + extra_hits
			_apply_strike_threshold_for_peer(pid)


func _prepare_coop_quell_sabotage_on_mission_start() -> void:
	_coop_quell_sabotage_armed = false
	_coop_quell_sabotage_trigger_msec = 0
	if not Lobby.is_coop_mode():
		return
	if multiplayer.is_server():
		Lobby.ensure_coop_mission_loadout_for_game_start()
	var quell_charges: int = Lobby.get_coop_quell_charges_for_sabotage()
	var chance: float = Lobby.get_coop_quell_sabotage_chance(quell_charges)
	if chance <= 0.0:
		return
	if randf() > chance:
		return
	var delay_ms: int = int(randf_range(0.0, 120.0) * 1000.0)
	_coop_quell_sabotage_trigger_msec = Time.get_ticks_msec() + delay_ms
	_coop_quell_sabotage_armed = true


func _process_coop_quell_sabotage() -> void:
	if not _coop_quell_sabotage_armed or not _game_started:
		return
	if Time.get_ticks_msec() < _coop_quell_sabotage_trigger_msec:
		return
	_coop_quell_sabotage_armed = false
	_trigger_coop_quell_sabotage_fail()


func _trigger_coop_quell_sabotage_fail() -> void:
	if not multiplayer.is_server():
		return
	MusicManager.play_chase()
	var hybrid_peer: int = _pick_coop_quell_sabotage_hybrid_peer()
	if hybrid_peer != 0:
		_player_used_f[hybrid_peer] = true
	_convert_all_eligible_topdown_orbs_to_hunters()
	if _uses_manhole_sidescroll():
		_activate_sidescroll_hunters_on_t()


func _pick_coop_quell_sabotage_hybrid_peer() -> int:
	var hybrids: Array = []
	for pid_v in Lobby.get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		if _peer_is_hybrid(pid) and not bool(_player_eliminated.get(pid, false)):
			hybrids.append(pid)
	if hybrids.is_empty():
		return 0
	return int(hybrids[randi() % hybrids.size()])


func _obstacle_half_extents(obs: Node2D) -> Vector2:
	if obs.has_method("get_obstacle_size_for_network"):
		var sz: Vector2 = obs.get_obstacle_size_for_network()
		if sz != Vector2.ZERO:
			return sz * 0.5
	var shape_node: CollisionShape2D = obs.get_node_or_null("Shape") as CollisionShape2D
	if shape_node == null or shape_node.shape == null:
		return Vector2.ZERO
	var sh = shape_node.shape
	if sh is RectangleShape2D:
		return (sh as RectangleShape2D).size * 0.5
	if sh is ConvexPolygonShape2D:
		var poly: PackedVector2Array = (sh as ConvexPolygonShape2D).points
		var xf: Transform2D = shape_node.global_transform
		if obs is Node2D:
			xf = (obs as Node2D).global_transform * shape_node.transform
		var mn := Vector2(INF, INF)
		var mx := Vector2(-INF, -INF)
		for p in poly:
			var wp: Vector2 = xf * p
			mn.x = minf(mn.x, wp.x)
			mn.y = minf(mn.y, wp.y)
			mx.x = maxf(mx.x, wp.x)
			mx.y = maxf(mx.y, wp.y)
		return (mx - mn) * 0.5
	return Vector2.ZERO


func _resolve_point_outside_obstacles(
	base: Vector2, pad: float, rng: RandomNumberGenerator, prefer_rect: Rect2 = Rect2()
) -> Vector2:
	if not _point_inside_any_obstacle_expand(base, pad):
		return base
	if prefer_rect.size.x > 1.0 and prefer_rect.size.y > 1.0:
		for _i in 40:
			var q := Vector2(
				rng.randf_range(prefer_rect.position.x, prefer_rect.position.x + prefer_rect.size.x),
				rng.randf_range(prefer_rect.position.y, prefer_rect.position.y + prefer_rect.size.y)
			)
			if not _point_inside_any_obstacle_expand(q, pad):
				return q
		for ring in range(1, 18):
			var step := 24.0 * float(ring)
			for k in 12:
				var a := TAU * float(k) / 12.0
				var q := base + Vector2(cos(a), sin(a)) * step
				q.x = clampf(q.x, prefer_rect.position.x, prefer_rect.position.x + prefer_rect.size.x)
				q.y = clampf(q.y, prefer_rect.position.y, prefer_rect.position.y + prefer_rect.size.y)
				if not _point_inside_any_obstacle_expand(q, pad):
					return q
	for _i in 28:
		var q := base + Vector2(rng.randf_range(-200.0, 200.0), rng.randf_range(-200.0, 200.0))
		q.x = clampf(q.x, PLAYER_SPAWN_MARGIN, LEVEL_PLAY_WIDTH - PLAYER_SPAWN_MARGIN)
		q.y = clampf(q.y, PLAYER_SPAWN_MARGIN, LEVEL_PLAY_HEIGHT - PLAYER_SPAWN_MARGIN)
		if not _point_inside_any_obstacle_expand(q, pad):
			return q
	for ring in range(1, 22):
		var step := 28.0 * float(ring)
		for k in 16:
			var a := TAU * float(k) / 16.0
			var q := base + Vector2(cos(a), sin(a)) * step
			q.x = clampf(q.x, PLAYER_SPAWN_MARGIN, LEVEL_PLAY_WIDTH - PLAYER_SPAWN_MARGIN)
			q.y = clampf(q.y, PLAYER_SPAWN_MARGIN, LEVEL_PLAY_HEIGHT - PLAYER_SPAWN_MARGIN)
			if not _point_inside_any_obstacle_expand(q, pad):
				return q
	for _j in 24:
		var q2 := Vector2(
			rng.randf_range(PLAYER_SPAWN_MARGIN, LEVEL_PLAY_WIDTH - PLAYER_SPAWN_MARGIN),
			rng.randf_range(PLAYER_SPAWN_MARGIN, LEVEL_PLAY_HEIGHT - PLAYER_SPAWN_MARGIN)
		)
		if not _point_inside_any_obstacle_expand(q2, pad):
			return q2
	return Vector2(
		clampf(base.x, PLAYER_SPAWN_MARGIN, LEVEL_PLAY_WIDTH - PLAYER_SPAWN_MARGIN),
		clampf(base.y, PLAYER_SPAWN_MARGIN, LEVEL_PLAY_HEIGHT - PLAYER_SPAWN_MARGIN)
	)


func _point_inside_any_obstacle_expand(p: Vector2, pad: float) -> bool:
	var obs_root: Node2D = level.get_node_or_null("Obstacles") as Node2D
	if obs_root == null:
		return false
	for obs in obs_root.get_children():
		if not is_instance_valid(obs):
			continue
		var h: Vector2 = _obstacle_half_extents(obs as Node2D)
		if h.x < 0.5:
			continue
		var c: Vector2 = (obs as Node2D).global_position
		if absf(p.x - c.x) <= h.x + pad and absf(p.y - c.y) <= h.y + pad:
			return true
	return false


func _is_point_inside_obstacle_collision(p: Vector2) -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = p
	q.collision_mask = PhysicsLayers.TOPDOWN_WORLD
	var hits: Array[Dictionary] = get_world_2d().direct_space_state.intersect_point(q, 8)
	for h in hits:
		var col: Object = h.get("collider", null)
		if col != null and col.has_method("get_obstacle_size_for_network"):
			return true
	return false


func _finish_ambush_spawn_positions(finish_c: Vector2) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var obs_root: Node2D = level.get_node_or_null("Obstacles") as Node2D
	if obs_root == null:
		return out
	var range_sq := FINISH_AMBUSH_OBSTACLE_RANGE * FINISH_AMBUSH_OBSTACLE_RANGE
	var gap := FINISH_AMBUSH_EDGE_GAP
	var candidates: Array = []
	for obs in obs_root.get_children():
		if not is_instance_valid(obs):
			continue
		var on := obs as Node2D
		var half := _obstacle_half_extents(on)
		if half.x < 1.0 or half.y < 1.0:
			continue
		var c := on.global_position
		if c.distance_squared_to(finish_c) > range_sq:
			continue
		var offs: Array[Vector2] = [
			Vector2(0.0, -half.y - gap),
			Vector2(0.0, half.y + gap),
			Vector2(-half.x - gap, 0.0),
			Vector2(half.x + gap, 0.0)
		]
		for off in offs:
			var p: Vector2 = c + off
			if p.x < 35.0 or p.x > LEVEL_PLAY_WIDTH - 35.0 or p.y < 35.0 or p.y > LEVEL_PLAY_HEIGHT - 35.0:
				continue
			if _point_inside_any_obstacle_expand(p, 10.0):
				continue
			candidates.append({
				"pos": p,
				"dist_sq": p.distance_squared_to(finish_c),
				"obs": obs
			})
	candidates.sort_custom(func(a, b): return a.dist_sq < b.dist_sq)
	var used_obs: Dictionary = {}
	for item in candidates:
		var o: Node = item.obs
		if used_obs.has(o):
			continue
		used_obs[o] = true
		out.append(item.pos)
		if out.size() >= 3:
			break
	if out.size() < 3:
		for item in candidates:
			var pos: Vector2 = item.pos
			var dup := false
			for existing in out:
				if existing.distance_squared_to(pos) < 4.0:
					dup = true
					break
			if dup:
				continue
			out.append(pos)
			if out.size() >= 3:
				break
	return out


func _any_player_near_finish(finish_c: Vector2) -> bool:
	for child in players_container.get_children():
		var pid := int(child.name)
		if _player_eliminated.get(pid, true):
			continue
		if (child as Node2D).global_position.distance_to(finish_c) <= FINISH_APPROACH_DISTANCE:
			return true
	return false


func _any_hunter_orb_present() -> bool:
	for child in orbs_container.get_children():
		if not is_instance_valid(child):
			continue
		if child.get("is_hunter"):
			return true
	return false


func _check_finish_ambush_hunters() -> void:
	if _finish_ambush_hunters_done or not _game_started or _game_won or _game_failed:
		return
	if finish_zone == null or not is_instance_valid(finish_zone):
		return
	var finish_c := finish_zone.global_position
	if not _any_player_near_finish(finish_c):
		return
	if not _any_hunter_orb_present():
		return
	var slots := _finish_ambush_spawn_positions(finish_c)
	if slots.size() < 3:
		return
	var movers: Array = []
	for child in orbs_container.get_children():
		if not is_instance_valid(child):
			continue
		if child.get("is_hunter"):
			continue
		if _is_manhole_sidescroll_orb_node(child):
			continue
		movers.append(child)
	if movers.size() < 3:
		return
	movers.sort_custom(func(a, b):
		return (a as Node2D).global_position.distance_squared_to(finish_c) > (b as Node2D).global_position.distance_squared_to(finish_c)
	)
	for i in 3:
		var orb: Node2D = movers[i] as Node2D
		orb.global_position = slots[i]
		orb.become_hunter()
		var nearest: Node2D = _get_nearest_chase_target_for_hunter(orb)
		if nearest:
			orb.set_chase_target(nearest)
	_finish_ambush_hunters_done = true


func _is_valid_topdown_hunter_chase_target(target: Node) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	var pch: CharacterBody2D = target as CharacterBody2D
	if pch and pch.get("eliminated") and pch.eliminated:
		return false
	return _peer_eligible_for_hunter_chase(int(target.name), PlayerRealm.TOPDOWN)


func _get_nearest_non_eliminated_player_for_topdown_hunter(from_pos: Vector2) -> Node2D:
	var best: Node2D = null
	var best_dist := 1e10
	for child in players_container.get_children():
		var pid: int = int(child.name)
		if not _peer_eligible_for_hunter_chase(pid, PlayerRealm.TOPDOWN):
			continue
		var d: float = (child as Node2D).global_position.distance_squared_to(from_pos)
		if d < best_dist:
			best_dist = d
			best = child as Node2D
	return best


func _world_hit_aabb(body: Node2D, local_half: Vector2) -> Rect2:
	var xf := body.global_transform
	var hx := local_half.x
	var hy := local_half.y
	var corners := [
		Vector2(-hx, -hy), Vector2(hx, -hy), Vector2(hx, hy), Vector2(-hx, hy)
	]
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	for lc in corners:
		var g: Vector2 = xf * lc
		mn.x = minf(mn.x, g.x)
		mn.y = minf(mn.y, g.y)
		mx.x = maxf(mx.x, g.x)
		mx.y = maxf(mx.y, g.y)
	return Rect2(mn, mx - mn)


func _check_hunter_contact() -> void:
	for child in orbs_container.get_children():
		if not child.get("is_hunter"):
			continue
		var orb_node: Node2D = child as Node2D
		var hunter_aabb := _world_hit_aabb(orb_node, HUNTER_HIT_HALF)
		var target = child.get("_chase_target")
		if (
			not target
			or not is_instance_valid(target)
			or (target.get("eliminated") and target.eliminated)
			or not _is_valid_hunter_chase_target(orb_node, target)
		):
			var next_target: Node2D = _get_nearest_chase_target_for_hunter(orb_node)
			if child.has_method("set_chase_target"):
				child.set_chase_target(next_target)
		for p in players_container.get_children():
			var player: Node2D = p as Node2D
			var pid: int = int(player.name)
			if _player_eliminated.get(pid, true):
				continue
			if not _hunter_orb_matches_player_realm(orb_node, pid):
				continue
			var player_aabb := _world_hit_aabb(player, PLAYER_HUNTER_HIT_HALF)
			if hunter_aabb.intersects(player_aabb, true):
				_drop_briefcase_if_carrier_eliminated(pid)
				_player_eliminated[pid] = true
				player.eliminate.rpc()
				var next: Node2D = _get_nearest_chase_target_for_hunter(orb_node)
				if child.has_method("set_chase_target"):
					child.set_chase_target(next)
				break


func _hunter_orb_matches_player_realm(orb: Node, peer_id: int) -> bool:
	if _is_sidescroll_hunter_node(orb):
		if not _uses_manhole_sidescroll():
			return false
		return _player_realm_for_peer(peer_id) == PlayerRealm.MANHOLE_SIDESCROLL
	return _player_realm_for_peer(peer_id) != PlayerRealm.MANHOLE_SIDESCROLL


func _check_player_orb_touch_effects() -> void:
	for child in players_container.get_children():
		var player: Node2D = child as Node2D
		if player == null or not is_instance_valid(player):
			continue
		var pid: int = int(player.name)
		if _player_eliminated.get(pid, true):
			_player_touching_orb_prev[pid] = false
			continue
		var player_aabb := _world_hit_aabb(player, PLAYER_HUNTER_HIT_HALF)
		var touching_now := false
		for orb_child in orbs_container.get_children():
			var orb: Node2D = orb_child as Node2D
			if orb == null or not is_instance_valid(orb):
				continue
			var orb_half := HUNTER_HIT_HALF if orb_child.get("is_hunter") else ORB_TOUCH_HALF
			var orb_aabb := _world_hit_aabb(orb, orb_half)
			if player_aabb.intersects(orb_aabb, true):
				touching_now = true
				break
		var touching_prev: bool = _player_touching_orb_prev.get(pid, false)
		_player_touching_orb_prev[pid] = touching_now


@rpc("any_peer", "call_local", "reliable")
func set_briefcase_carrier(peer_id: int) -> void:
	_set_briefcase_carrier_internal(peer_id)


func _sidescroll_spawn_position(spawn_index: int) -> Vector2:
	var base := Vector2(160.0, 1320.0)
	if level_sidescroll != null and level_sidescroll.has_method("get_spawn_position"):
		base = level_sidescroll.get_spawn_position()
	return _clamp_sidescroll_spawn_position(base + Vector2(float(spawn_index) * 44.0, 0.0))


func _clamp_sidescroll_spawn_position(pos: Vector2) -> Vector2:
	return Vector2(
		clampf(pos.x, PLAYER_SPAWN_MARGIN, SIDESCROLL_WORLD_SIZE.x - PLAYER_SPAWN_MARGIN),
		clampf(pos.y, PLAYER_SPAWN_MARGIN, SIDESCROLL_WORLD_SIZE.y - PLAYER_SPAWN_MARGIN)
	)


func _spawn_player(peer_id: int, spawn_index: int) -> void:
	if players_container.has_node(str(peer_id)):
		return
	var player := PLAYER_SCENE.instantiate()
	player.name = str(peer_id)
	var spawn_pos: Vector2
	if _is_mission_sidescroll():
		spawn_pos = _sidescroll_spawn_position(spawn_index)
	else:
		var first_spawn := _clamp_player_spawn_position(START_ZONE_CENTER + SPAWN_OFFSETS[0])
		var slot_index := spawn_index
		if slot_index >= MULTIPLAYER_SPAWN_OFFSETS.size():
			slot_index = MULTIPLAYER_SPAWN_OFFSETS.size() - 1
		var slot: Vector2 = MULTIPLAYER_SPAWN_OFFSETS[slot_index]
		var preferred_spawn: Vector2 = _clamp_player_spawn_position(first_spawn + slot * PLAYER_SPAWN_SEPARATION)
		spawn_pos = _resolve_spawn_position(preferred_spawn, first_spawn)
		spawn_pos = _clamp_player_spawn_position(spawn_pos)
	player.position = spawn_pos
	_used_spawn_positions.append(player.position)
	players_container.add_child(player, true)
	var player_info: Dictionary = Lobby.players.get(peer_id, {})
	var color_name := str(player_info.get("color", "Cyan"))
	if player.has_method("set_player_color_by_name"):
		player.set_player_color_by_name.rpc(color_name)
	var display_name := Lobby.get_lobby_player_display_name(peer_id)
	if player.has_method("set_display_name"):
		player.set_display_name.rpc(display_name)
	if Lobby.is_single_mission_like():
		if player.has_method("apply_lobby_role"):
			var role_name := str(player_info.get("role", "Human - Active"))
			player.apply_lobby_role.rpc(role_name, true)
	else:
		if player.has_method("apply_primary_state"):
			player.apply_primary_state.rpc(
				Lobby.get_primary_state_for_peer(peer_id),
				Lobby.get_full_game_mission_state_for_peer(peer_id)
			)
		elif player.has_method("apply_lobby_role"):
			player.apply_lobby_role.rpc("Human - Active", false)
	# Ensure every peer (including the owning authority client) gets the exact spawn transform.
	if player.has_method("set_spawn_position"):
		player.set_spawn_position.rpc(player.position)
	if Lobby.is_full_game_mode():
		var md_mult: float = Lobby.get_full_game_mysterious_device_move_mult_for_peer(peer_id)
		if absf(md_mult - 1.0) > 0.0001 and player.has_method("set_mysterious_device_session_move_mult"):
			player.set_mysterious_device_session_move_mult.rpc(md_mult)
	_apply_strike_threshold_for_peer(peer_id)


func _clamp_player_spawn_position(pos: Vector2) -> Vector2:
	return Vector2(
		clampf(pos.x, PLAYER_SPAWN_MARGIN, LEVEL_PLAY_WIDTH - PLAYER_SPAWN_MARGIN),
		clampf(pos.y, PLAYER_SPAWN_MARGIN, LEVEL_PLAY_HEIGHT - PLAYER_SPAWN_MARGIN)
	)


func _resolve_spawn_position(preferred: Vector2, center: Vector2) -> Vector2:
	var first := _clamp_player_spawn_position(preferred)
	if _is_spawn_position_valid(first):
		return first
	# Search concentric rings near the first player's spawn to keep players grouorb.
	for ring in range(1, 10):
		var r := PLAYER_SPAWN_SEPARATION * float(ring)
		for k in range(16):
			var a := TAU * float(k) / 16.0
			var p := _clamp_player_spawn_position(center + Vector2(cos(a), sin(a)) * r)
			if _is_spawn_position_valid(p):
				return p
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var pad := maxf(PLAYER_SPAWN_HALF_EXTENT.x, PLAYER_SPAWN_HALF_EXTENT.y) + 8.0
	for _i in 48:
		var cand := _resolve_point_outside_obstacles(_clamp_player_spawn_position(center), pad, rng)
		if _is_spawn_position_valid(cand):
			return cand
	return _resolve_point_outside_obstacles(_clamp_player_spawn_position(center), pad, rng)


func _setup_party_host_ring_overlay() -> void:
	_party_host_ring_layer = CanvasLayer.new()
	_party_host_ring_layer.name = "PartyHostRingLayer"
	_party_host_ring_layer.layer = 92
	add_child(_party_host_ring_layer)
	_party_host_mission_backdrop = ColorRect.new()
	_party_host_mission_backdrop.name = "PartyHostMissionBackdrop"
	_party_host_mission_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_party_host_mission_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_party_host_mission_backdrop.color = Color(0.05, 0.05, 0.07, 1.0)
	_party_host_mission_backdrop.visible = false
	_party_host_ring_layer.add_child(_party_host_mission_backdrop)
	_party_host_world_hide_roots = [
		level,
		level_sidescroll,
		players_container,
		guards_container,
		orbs_container,
		artifacts_container,
		camera,
		fog_layer,
		$GameUI,
		$ControlSchemeLayer,
		$HitFlashLayer,
	]
	var host := Control.new()
	host.name = "PartyHostRingHost"
	host.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_party_host_ring_layer.add_child(host)
	_party_host_ring = PARTY_HOST_RING_SCENE.instantiate()
	host.add_child(_party_host_ring)
	_party_host_ring.visible = false
	if get_viewport():
		get_viewport().size_changed.connect(_position_party_host_ring_overlay)
	call_deferred("_refresh_party_host_ring_overlay")


func _party_host_spectator_active() -> bool:
	return (
		Lobby.should_show_party_host_ring()
		and _game_started
		and not _game_won
		and not _game_failed
		and not _mission_loading_visible
	)


func _party_host_envelope_counts_snapshot() -> Dictionary:
	var out := {}
	for pid_v in Lobby.get_session_participant_peer_ids():
		var pid := int(pid_v)
		out[pid] = int(_player_envelope_counts.get(pid, _player_envelope_counts.get(str(pid), 0)))
	return out


func _mission_artifact_counts_for_vote_penalty() -> Dictionary:
	return _party_host_envelope_counts_snapshot()


func _apply_party_host_mission_visibility() -> void:
	# Only the party host uses spectator hiding; clients must not run this or they
	# force level_sidescroll visible and draw its dark backdrop over the top-down map.
	if not Lobby.should_show_party_host_ring():
		return
	if _party_coop_host_mission_view_active():
		if _party_host_mission_backdrop != null and is_instance_valid(_party_host_mission_backdrop):
			_party_host_mission_backdrop.visible = false
		_refresh_local_level_visibility()
		for node in _party_host_world_hide_roots:
			if node == null or not is_instance_valid(node):
				continue
			node.visible = true
		if _joystick_layer != null and is_instance_valid(_joystick_layer):
			_joystick_layer.visible = false
		return
	var spectator := _party_host_spectator_active() and not Lobby.is_coop_mode()
	if _party_host_mission_backdrop != null and is_instance_valid(_party_host_mission_backdrop):
		_party_host_mission_backdrop.visible = spectator
	if spectator:
		for node in _party_host_world_hide_roots:
			if node != null and is_instance_valid(node):
				node.visible = false
		if _joystick_layer != null and is_instance_valid(_joystick_layer):
			_joystick_layer.visible = false
		return
	_refresh_local_level_visibility()
	_refresh_player_visibility_for_local_client()
	_refresh_npc_visibility_for_local_client()
	for node in _party_host_world_hide_roots:
		if node == null or not is_instance_valid(node):
			continue
		if node == level or node == level_sidescroll or node == fog_layer:
			continue
		node.visible = true
	if _joystick_layer != null and is_instance_valid(_joystick_layer):
		_joystick_layer.visible = true


func _position_party_host_ring_overlay() -> void:
	if _party_host_ring == null or not is_instance_valid(_party_host_ring):
		return
	var vp_size: Vector2 = get_viewport_rect().size
	var ring_size: Vector2 = _party_host_ring.get_combined_minimum_size()
	var y: float
	if _party_host_spectator_active() and not Lobby.is_coop_mode():
		y = (vp_size.y - ring_size.y) * 0.5
	elif _party_coop_host_mission_view_active():
		y = LobbyUiStyle.scroll_edge_padding() + 12.0
	else:
		y = vp_size.y - ring_size.y - LobbyUiStyle.scroll_edge_padding() - 12.0
	_party_host_ring.position = Vector2(
		(vp_size.x - ring_size.x) * 0.5,
		y
	)


func _refresh_party_host_ring_overlay() -> void:
	if not Lobby.should_show_party_host_ring():
		return
	if _party_host_ring == null or not is_instance_valid(_party_host_ring):
		return
	var show_duty: bool = Lobby.is_full_game_mode()
	var env_counts: Dictionary = {}
	if _party_host_show_envelope_counts_on_ring():
		env_counts = _party_host_envelope_counts_snapshot()
	Lobby.refresh_party_host_ring(_party_host_ring, show_duty, "", env_counts)
	_apply_party_host_mission_visibility()
	call_deferred("_position_party_host_ring_overlay")


func _is_spawn_position_valid(pos: Vector2) -> bool:
	# Keep spacing between player colliders so physics won't eject overlapping spawns.
	for used in _used_spawn_positions:
		if used.distance_to(pos) < PLAYER_SPAWN_SEPARATION:
			return false
	var spawn_pad := maxf(PLAYER_SPAWN_HALF_EXTENT.x, PLAYER_SPAWN_HALF_EXTENT.y) + 8.0
	if _point_inside_any_obstacle_expand(pos, spawn_pad):
		return false
	return true
