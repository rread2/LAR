extends Node

# Autoload named Lobby
# Handles lobby creation, joining, and player registration

signal player_connected(peer_id: int, player_info: Dictionary)
signal player_disconnected(peer_id: int)
signal server_disconnected
## Emitted when `players` changes (join, leave, or any peer updates lobby info such as color).
signal lobby_players_updated
## Emitted when host changes whether Single Mission mode is active.
signal game_mode_updated(game_mode_id: int)
## Emitted when co-op level or banked artifact totals change.
signal coop_session_updated
signal lobby_difficulty_updated(difficulty: String)
signal coop_starting_level_updated(level: int)
signal coop_victory_points_to_win_updated(points: int)
## Emitted when host changes selected mission.
signal mission_selection_updated(selected_mission_id: int)
## Emitted when mission pass/fail counters change.
signal mission_results_updated(passed_count: int, failed_count: int)
## Emitted when local player's private full-game primary state is updated.
signal primary_state_updated(state_name: String)
## Emitted when the local hybrid-only team roster changes (pre-first-mission lobbies).
signal hybrid_team_roster_updated
## Emitted when the shared full-game lobby player order changes.
signal full_game_player_order_updated
## Emitted when Captain assignment is updated.
signal captain_assignment_updated
## Emitted when the ordered full-game captain history list is synced.
signal full_game_captain_history_updated
## Emitted when full-game mission state assignments change.
signal full_game_mission_states_updated
## Emitted when briefcase carrier assignment changes.
signal briefcase_carrier_updated
## Emitted when four-player full-game "Suppressed" pick changes.
signal full_game_suppressed_player_updated
## Emitted when full-game vote submissions change.
signal full_game_vote_submissions_updated
## Emitted when peers barred from voting (0 artifacts last mission) change.
signal full_game_vote_disabled_updated
## Emitted when four-player "Last Chance" vote submissions change.
signal full_game_last_chance_submissions_updated
## Emitted when revealed primary states are synced for final results.
signal revealed_primary_states_updated
## Emitted when per-round Active-duty mission outcomes history is synced.
signal full_game_round_activity_history_updated
signal full_game_consecutive_vote_failures_updated
## After-mission lobby: envelope counts / tie-break / winner display changed.
signal after_mission_envelope_lobby_updated
## After-mission "Lab Test" event: picker phase or private reveal line changed.
signal after_mission_lab_test_updated
## After-mission "Interrogation" event: picker phase or private reveal line changed.
signal after_mission_interrogation_updated
## After-mission "Confide" event: picker phase or private reveal line changed.
signal after_mission_confide_updated
## After-mission "Suppressor" event: envelope winner pick step changed.
signal after_mission_suppressor_updated
## After-mission "Blackmail" event: private info line for envelope winner changed.
signal after_mission_blackmail_updated
## Full-game Blackmail ability: holder peer id / unused flag synced for round lobby UI.
signal full_game_blackmail_state_updated
## After-mission "No Confidence" event: envelope winner must choose First Pick before continue.
signal after_mission_no_confidence_updated
## Full-game No Confidence: First Pick peer id and current-round revealed vote (synced).
signal full_game_no_confidence_state_updated
## After-mission "Recount" event: private info for envelope winner changed.
signal after_mission_recount_updated
## After-mission "Mysterious Device" event: pick First Pick then speed direction.
signal after_mission_mysterious_device_updated
## After-mission "Cloak" event: envelope winner assigns First Pick (cloak holder for missions).
signal after_mission_cloak_updated
## Full-game Recount ability: holder peer id / unused flag synced for vote results UI.
signal full_game_recount_state_updated
## Emitted when WebRTC host room is ready with a join code for clients.
signal webrtc_host_ready(join_code: String)
## Emitted when the client WebRTC data channel is open and lobby registration can finish.
signal webrtc_client_join_ready()
## Emitted when WebRTC signaling or ICE connection fails.
signal webrtc_connection_failed(reason: String)
## Emitted during WebRTC connect/join for client-side debug logging.
signal webrtc_debug_log(line: String)

const PRIMARY_STATE_HUMAN := "Human"
const PRIMARY_STATE_HYBRID := "Hybrid"
## Distinct full-game assignments; gameplay treats these the same as `PRIMARY_STATE_HYBRID` via `is_hybrid_primary_state`.
const PRIMARY_STATE_HYBRID_BASIC := "Hybrid Basic"
const PRIMARY_STATE_HYBRID_ELITE := "Hybrid Elite"
const PRIMARY_STATE_OPTIONS: PackedStringArray = [
	PRIMARY_STATE_HUMAN,
	PRIMARY_STATE_HYBRID
]
const FULL_GAME_MISSION_STATE_MISSION := "Active"
const FULL_GAME_MISSION_STATE_SUPPORT := "Support"

# Must match player.gd PLAYER_COLORS / main lobby UI order
const PLAYER_COLOR_NAMES: PackedStringArray = [
	"Cyan", "Magenta", "Olive", "Light Gray", "White",
	"Blue", "Green", "Pink", "Brown", "Lavender",
	"Orange", "Red",
]
## Subset of PLAYER_COLOR_NAMES shown in the lobby color picker (White/Magenta excluded).
const PLAYER_CHOOSEABLE_COLOR_NAMES: PackedStringArray = [
	"Cyan", "Olive", "Blue", "Green", "Pink",
	"Brown", "Lavender", "Orange", "Red", "Light Gray",
]
## Must match player.gd PLAYER_COLORS.
const LOBBY_PLAYER_COLORS: Dictionary = {
	"Cyan": Color(0.2, 0.85, 0.9),
	"Magenta": Color(0.9, 0.2, 0.85),
	"Olive": Color(0.34, 0.36, 0.09),
	"Light Gray": Color(0.75, 0.75, 0.78),
	"Black": Color(0.75, 0.75, 0.78),
	"White": Color(0.95, 0.95, 0.95),
	"Blue": Color(0.2, 0.45, 0.95),
	"Green": Color(0.2, 0.75, 0.3),
	"Pink": Color(1.0, 0.55, 0.75),
	"Brown": Color(0.5, 0.3, 0.18),
	"Lavender": Color(0.72, 0.58, 0.95),
	"Orange": Color(1.0, 0.5, 0.08),
	"Red": Color(0.92, 0.12, 0.12),
	"Yellow": Color(0.98, 0.9, 0.15),
}
## After-mission lobby (full game 5–10 players): base pool for the random item.
const AFTER_MISSION_LOBBY_ITEMS_BASE: PackedStringArray = [
	"Suppressor", "Blackmail", "No Confidence", "Recount", "Cloak", "Mysterious Device",
]
## Four-player full game: smaller pool; events may repeat across rounds.
const AFTER_MISSION_LOBBY_ITEMS_FOUR_PLAYER: PackedStringArray = [
	"Suppressor", "Blackmail", "Cloak", "Mysterious Device",
]
## Added to the pool when the game has 7–10 players (still eligible for random pick).
const AFTER_MISSION_LOBBY_ITEMS_SEVEN_PLUS: PackedStringArray = [
	"Lab Test", "Interrogation", "Confide",
]
const MYSTERIOUS_DEVICE_SPEED_MULT_UP := 1.15
const MYSTERIOUS_DEVICE_SPEED_MULT_DOWN := 0.85
const FULL_GAME_BOMBS_PER_PLAYER := 3
## Host-only lobby setting before Start Game (gameplay hooks added later).
const LOBBY_DIFFICULTY_OPTIONS: PackedStringArray = ["Easy", "Normal", "Hard"]
const LOBBY_DIFFICULTY_DEFAULT := "Normal"
const COOP_STARTING_LEVEL_MIN := 1
const COOP_STARTING_LEVEL_MAX := 5
const COOP_STARTING_LEVEL_DEFAULT := 1
const COOP_STARTING_LEVEL_LABELS: PackedStringArray = ["1", "2", "3", "4", "5"]
const COOP_VICTORY_POINTS_TO_WIN_DEFAULT := 3
const COOP_VICTORY_POINTS_TO_WIN_LABELS: PackedStringArray = ["3", "4", "5"]
const GAME_MODE_FULL_GAME := 0
const GAME_MODE_SINGLE_MISSION := 1
const GAME_MODE_COOP := 2
const COOP_ARTIFACT_SPEND_COST := 3
const COOP_STARTING_ARTIFACTS := 3
const COOP_FAIL_COUNT_MAX := 3
## Each player picks their own skill level in the first lobby (gameplay hooks added later).
const LOBBY_SKILL_LEVEL_OPTIONS: PackedStringArray = ["Grandma", "Beginner", "Average", "Skilled"]
const LOBBY_SKILL_LEVEL_DEFAULT := "Average"

# Player info for every player, keyed by unique ID
var players: Dictionary = {}

# Local player info, modified before connection
const CONTROL_SCHEME_KEYBOARD := "keyboard"
const CONTROL_SCHEME_MOBILE := "mobile"
const CONTROL_SCHEME_OPTIONS: PackedStringArray = ["keyboard", "mobile"]
const CONTROL_SCHEME_DEFAULT := CONTROL_SCHEME_KEYBOARD

var player_info: Dictionary = {
	"name": "Player",
	"color": "Cyan",
	"role": "Human - Active",
	"full_game_status": "Human",
	"skill_level": LOBBY_SKILL_LEVEL_DEFAULT,
	"control_scheme": CONTROL_SCHEME_DEFAULT,
}

var players_loaded: int = 0
## Server authoritative full-game primary state (Human, Hybrid, Hybrid Basic, Hybrid Elite) keyed by peer_id.
var primary_states_by_peer: Dictionary = {}
## Local player's private primary state; each peer only receives their own state.
var local_primary_state: String = PRIMARY_STATE_HUMAN
## Display lines for other hybrids; only populated for local hybrid players before mission 1.
var hybrid_team_roster_lines_local: Array = []
## Fellow hybrid names only (excludes local player); used on role reveal and round 1 lobbies.
var other_hybrid_roster_lines_local: Array = []
## Server-authoritative mission result counters for current session.
var missions_passed_count: int = 0
var missions_failed_count: int = 0

# Mission selection (1, 2, or 3). Host sets this before Start Game.
var selected_mission: int = 1
var lobby_difficulty: String = LOBBY_DIFFICULTY_DEFAULT
## Semi Co-op host lobby: first mission level (1–5) before the run begins.
var coop_starting_level: int = COOP_STARTING_LEVEL_DEFAULT
## Semi Co-op host lobby: victory points needed to win the run (3, 4, or 5).
var coop_victory_points_to_win: int = COOP_VICTORY_POINTS_TO_WIN_DEFAULT
## Semi Co-op: banked victory points per session participant peer_id.
var coop_victory_points_by_peer: Dictionary = {}
## Host-selected session mode (Full Game, Single Mission, or Co-op).
var game_mode: int = GAME_MODE_FULL_GAME
## Co-op: upcoming mission level (first mission is level 1).
var coop_level: int = 1
## Co-op: banked artifact totals per session participant peer_id.
var coop_artifact_counts_by_peer: Dictionary = {}
## Co-op: seed for deterministic per-level guard bonus rolls on the server.
var coop_guard_bonus_seed: int = 0
## Co-op: last mission artifact totals waiting for Next Level (server only).
var coop_pending_mission_artifacts: Dictionary = {}
## Co-op lobby: team Quell meter (0–3) for the upcoming mission; resets when a mission starts.
var coop_session_quell_charges: int = 0
## Co-op mission: Quell snapshot applied when the current mission began.
var coop_mission_quell_charges: int = 0
## Co-op lobby purchases (applied when the next mission starts).
var coop_pending_bombs_by_peer: Dictionary = {}
var coop_pending_extra_hits_by_peer: Dictionary = {}
## Co-op active mission loadout (server authoritative during `game.tscn`).
var coop_mission_bombs_by_peer: Dictionary = {}
var coop_mission_extra_hits_by_peer: Dictionary = {}
## Co-op: failed mission tally for the current run (3 failures ends the run).
var coop_fail_count: int = 0
## True after `prepare_coop_mission_start_from_lobby()` snapshots lobby loadout for the active mission.
var _coop_mission_loadout_applied: bool = false
## True when host created the session with Party join mode (host profile/color roster differs).
var party_lobby_mode: bool = false
## First non-host client to join a party lobby; may start the game and gets the roster star.
var party_first_client_peer_id: int = 0
const PARTY_HOST_PEER_ID := 1
## Local-only player-order ring dial rotation (radians); persists across lobby scenes in one session.
var local_player_order_ring_view_rotation: float = 0.0
## Number of completed rounds in Full Game mode.
var full_game_rounds_completed: int = 0
## Completed rounds only: each entry is `{ "passed": bool, "active_peer_ids": Array[int] }` (Active duty, not Support).
var full_game_round_activity_history: Array = []
## True only when returning from a Full Game round to the between-round lobby.
var show_round_lobby_on_next_main_load: bool = false
## True when returning from a completed single-mission game to the Start Game lobby (same group).
var restore_start_lobby_on_next_main_load: bool = false
## Server authoritative player order for full-game round lobbies.
var full_game_player_order: Array = []
## Server authoritative captain assignment for full game.
var captain_peer_id: int = 0
## First captain assigned for this full-game session (start of rotation cycle).
var initial_full_game_captain_peer_id: int = 0
## Ordered peer_ids who have become captain this session (synced for lobby UI).
var full_game_captain_history: Array = []
## Four-player: who has already had a captain turn in the current eligibility cycle (server-only).
var full_game_captain_term_served: Dictionary = {}
## Server authoritative full-game duty assignment keyed by peer_id ("Mission"/"Support").
var full_game_mission_states_by_peer: Dictionary = {}
## Server authoritative vote choice by peer_id ("Approve"/"Reject").
var full_game_vote_choice_by_peer: Dictionary = {}
## Server authoritative vote submission state by peer_id.
var full_game_vote_submitted_by_peer: Dictionary = {}
## Session participants who collected no artifacts last mission and cannot vote this round.
var full_game_vote_disabled_peer_ids: Array = []
## Prevent duplicate transition to vote results once all votes are submitted.
var full_game_vote_results_transitioned: bool = false
## Historical record of completed full-game vote rounds (not displayed yet).
var full_game_vote_history: Array = []
## Consecutive failed vote-results count in current round.
var full_game_consecutive_vote_failures: int = 0
## Four-player Last Chance lobby: each player submits once before Game Over.
var full_game_last_chance_submitted_by_peer: Dictionary = {}
## After submit: chooser_peer_id -> [hybrid_guess_peer_id, hybrid_guess_peer_id] (sorted ascending).
var full_game_last_chance_hybrid_picks_by_peer: Dictionary = {}
var full_game_last_chance_sealed: bool = false
var full_game_last_chance_session_active: bool = false
## Revealed primary states for final results display (synced to all clients when needed).
var revealed_primary_states_by_peer: Dictionary = {}

# For missions 2 and 3 (briefcase): peer_id of the carrier. Host sets in lobby (single mission / full-game captain).
var briefcase_carrier_peer_id: int = 1
## Four-player full game: captain picks one peer to be Suppressed for the upcoming mission (`0` = not chosen yet).
var full_game_suppressed_peer_id: int = 0
## Full game: After Mission "Suppressor" First Pick — hunter activation (T) has no effect in the first 30s of each mission for this peer until session ends or a new Suppressor pick overwrites.
var full_game_suppressor_first_pick_peer_id: int = 0
## After-mission lobby: server-chosen item name for this visit (synced via `game.continue_to_after_mission_lobby`).
var after_mission_lobby_selected_item: String = ""
## Effective envelope totals for the mission just ended (eliminated players count as 0 for top-collector purposes).
var after_mission_lobby_envelope_effective_by_peer: Dictionary = {}
## When two or more players tie for the max count, captain must pick one of these peer_ids.
var after_mission_lobby_envelope_tie_peer_ids: Array = []
## Resolved envelope winner for the ended mission (`0` while a tie is unresolved).
var after_mission_lobby_envelope_winner_peer_id: int = 0
## Skip envelope recap on After Mission lobby when captain already resolved a tie on the end summary.
var after_mission_skip_envelope_recap: bool = false
## After leaving After Mission: envelope winner for the last completed mission (session bookkeeping).
var full_game_last_mission_envelope_winner_peer_id: int = 0
## Lab Test (Events): 0 inactive, 1 envelope winner picks first player, 2 first player picks second, 3 chain done.
var after_mission_lab_test_phase: int = 0
var after_mission_lab_test_first_peer_id: int = 0
var after_mission_lab_test_second_peer_id: int = 0
## Only the second-selected player receives the reveal text (via `relay_after_mission_lab_test_private_reveal`).
var after_mission_lab_test_reveal_message_local: String = ""
## Interrogation: 0 inactive, 1 envelope winner picks First Pick, 2 First Pick chooses Second from two options, 3 done.
var after_mission_interrogation_phase: int = 0
var after_mission_interrogation_first_peer_id: int = 0
var after_mission_interrogation_second_peer_id: int = 0
## Server-chosen candidates for phase 2 (both != First Pick); `0` while not in phase 2+.
var after_mission_interrogation_option_a_peer_id: int = 0
var after_mission_interrogation_option_b_peer_id: int = 0
## Only First Pick receives the reveal about Second Pick (`relay_after_mission_interrogation_private_reveal`).
var after_mission_interrogation_reveal_message_local: String = ""
## Confide: 0 inactive, 1 envelope winner picks First Pick, 2 complete (reveal sent to First Pick only).
var after_mission_confide_phase: int = 0
var after_mission_confide_first_peer_id: int = 0
## Only First Pick sees whether the Artifact Winner is Human or Hybrid.
var after_mission_confide_reveal_message_local: String = ""
## Suppressor: 0 inactive, 1 envelope winner picks First Pick, 2 complete (First Pick stored for mission hunter block).
var after_mission_suppressor_phase: int = 0
var after_mission_suppressor_first_peer_id: int = 0
## Full game (5–10): Envelope winner for a "Blackmail" after-mission event may take captain once in a future round lobby.
var full_game_blackmail_holder_peer_id: int = 0
var full_game_blackmail_unused: bool = false
## Full game (5–10): Envelope winner for "Recount" may overturn one passed vote from Vote Results once per session.
var full_game_recount_holder_peer_id: int = 0
var full_game_recount_unused: bool = false
## True after Overturn Vote is used; remains set for the rest of the full game.
var full_game_recount_overturn_used: bool = false
## After-mission Blackmail: shown only to the envelope winner (via `relay_after_mission_blackmail_private_info`).
var after_mission_blackmail_private_info_local: String = ""
## After-mission Recount: shown only to the envelope winner (`relay_after_mission_recount_private_info`).
var after_mission_recount_private_info_local: String = ""
## Public overview for each after-mission random event (shown once to all players in the lobby).
const AFTER_MISSION_ITEM_OVERVIEW_TEXTS: Dictionary = {
	"Suppressor": (
		"The Artifact Winner chooses a player who cannot fail the mission during the first 30 seconds "
		+ "of each future mission."
	),
	"Blackmail": (
		"The Artifact Winner gains a one-time ability to take the Captain title in a future round lobby "
		+ "before a mission starts."
	),
	"No Confidence": (
		"The Artifact Winner chooses another player who must submit their vote first, which is "
		+ "immediately revealed before other players vote."
	),
	"Recount": (
		"The Artifact Winner gains a one-time ability to overturn a successful vote. "
		+ "This counts as a failed vote."
	),
	"Cloak": (
		"The Artifact Winner assigns the Cloak to another player. That player may activate the cloak "
		+ "once during a mission to reduce their strikes by 1. If they do this, five extra flying guards "
		+ "immediately spawn throughout the level."
	),
	"Mysterious Device": (
		"The Artifact Winner chooses another player, then chooses whether to increase or decrease "
		+ "that player's movement speed by 15% for the rest of the game."
	),
	"Lab Test": (
		"The Artifact Winner chooses a player. That player must choose another player to reveal "
		+ "their role to in secret."
	),
	"Interrogation": (
		"The Artifact Winner chooses a player. That player chooses a neighbor and discovers "
		+ "their role in secret."
	),
	"Confide": (
		"The Artifact Winner chooses a player to reveal their role to in secret."
	),
}
## No Confidence: 0 inactive, 1 envelope winner picks First Pick, 2 complete (First Pick stored for voting order this session).
var after_mission_no_confidence_phase: int = 0
var after_mission_no_confidence_first_peer_id: int = 0
## Full game: No Confidence First Pick must submit each vote round before anyone else; first submission is revealed to all.
var full_game_no_confidence_first_pick_peer_id: int = 0
## Empty until First Pick submits this vote round; then `Approve` or `Reject` (cleared when vote round resets).
var full_game_no_confidence_revealed_vote_choice: String = ""
## Mysterious Device: 0 inactive, 1 envelope winner picks First Pick, 2 winner picks increase/decrease, 3 done.
var after_mission_mysterious_device_phase: int = 0
var after_mission_mysterious_device_first_peer_id: int = 0
## -1 none yet, 0 decrease chosen, 1 increase chosen (meaningful at phase 3 for UI).
var after_mission_mysterious_device_outcome_dir: int = -1
var after_mission_mysterious_device_private_info_local: String = ""
## Full game: cumulative movement speed multiplier from Mysterious Device (per peer_id).
var full_game_mysterious_device_move_mult_by_peer: Dictionary = {}
## Cloak: 0 inactive, 1 envelope winner picks First Pick, 2 complete (cloak holder stored for missions).
var after_mission_cloak_phase: int = 0
var after_mission_cloak_first_peer_id: int = 0
## After-mission Cloak: private instruction for envelope winner only.
var after_mission_cloak_private_info_local: String = ""
## Full game: peer who holds the Cloak (may press K once per assignment to reduce strikes and spawn guards).
var full_game_cloak_first_pick_peer_id: int = 0
## Full game: while true, cloak holder may use K once; becomes false after use until a new Cloak First Pick is set.
var full_game_cloak_reduce_strike_unused: bool = false
## Full game: bombs remaining per peer (3 at session start).
var full_game_bombs_remaining_by_peer: Dictionary = {}
## Full game: items already selected in previous after-mission lobbies this session (no repeats).
var full_game_used_after_mission_items: Array = []

var _webrtc_session: Node
var _client_join_finalized: bool = false
## Briefly skip multiplayer.poll() after scene changes to avoid stale spawn/despawn packets.
var _multiplayer_poll_blocked_until_msec: int = 0


func _ready() -> void:
	# Each OS process gets its own default color so multiple game instances are not all Cyan.
	var pick_idx: int = absi(hash(str(OS.get_process_id()) + "_" + str(Time.get_ticks_usec()))) % PLAYER_CHOOSEABLE_COLOR_NAMES.size()
	player_info["color"] = PLAYER_CHOOSEABLE_COLOR_NAMES[pick_idx]

	multiplayer.peer_connected.connect(_on_player_connected)
	multiplayer.peer_disconnected.connect(_on_player_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_ok)
	multiplayer.connection_failed.connect(_on_connected_fail)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

	_webrtc_session = load("res://network/webrtc_session.gd").new()
	add_child(_webrtc_session)
	_webrtc_session.host_ready.connect(_on_webrtc_host_ready)
	_webrtc_session.client_join_ready.connect(_on_webrtc_client_join_ready)
	_webrtc_session.connection_failed.connect(_on_webrtc_connection_failed)
	_webrtc_session.debug_log.connect(_on_webrtc_debug_log)


func _on_webrtc_debug_log(line: String) -> void:
	webrtc_debug_log.emit(line)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(_webrtc_session):
		_webrtc_session.close_session()


func join_game(join_code: String = "") -> Error:
	if not WebRtcConfig.is_webrtc_available():
		return ERR_UNAVAILABLE
	_client_join_finalized = false
	var err: Error = await _webrtc_session.start_client(
		join_code, str(player_info.get("name", "Player"))
	)
	if err != OK:
		return err
	finalize_client_join_after_webrtc()
	return OK


func finalize_client_join_after_webrtc() -> void:
	if _client_join_finalized:
		return
	if multiplayer.multiplayer_peer == null or multiplayer.is_server():
		return
	_client_join_finalized = true
	_on_connected_ok()


func get_last_webrtc_error() -> String:
	if is_instance_valid(_webrtc_session):
		return _webrtc_session.last_error
	return ""


func create_game() -> Error:
	if not WebRtcConfig.is_webrtc_available():
		return ERR_UNAVAILABLE
	selected_mission = 1
	lobby_difficulty = LOBBY_DIFFICULTY_DEFAULT
	coop_starting_level = COOP_STARTING_LEVEL_DEFAULT
	coop_victory_points_to_win = COOP_VICTORY_POINTS_TO_WIN_DEFAULT
	game_mode = GAME_MODE_FULL_GAME
	_reset_coop_session_progress()
	party_lobby_mode = false
	party_first_client_peer_id = 0
	local_player_order_ring_view_rotation = 0.0
	full_game_rounds_completed = 0
	full_game_round_activity_history.clear()
	show_round_lobby_on_next_main_load = false
	restore_start_lobby_on_next_main_load = false
	_clear_session_game_stats_for_rematch_local()
	full_game_player_order.clear()
	captain_peer_id = 0
	initial_full_game_captain_peer_id = 0
	full_game_captain_history.clear()
	full_game_captain_term_served.clear()
	players[1] = player_info
	var error: Error = await _webrtc_session.start_host(str(player_info.get("name", "Player")))
	if error != OK:
		players.clear()
		return error
	player_connected.emit(1, player_info)
	lobby_players_updated.emit()
	return OK


func remove_multiplayer_peer() -> void:
	if is_instance_valid(_webrtc_session):
		_webrtc_session.close_session()
	_client_join_finalized = false
	multiplayer.multiplayer_peer = null
	players.clear()
	restore_start_lobby_on_next_main_load = false
	_clear_session_game_stats_for_rematch_local()
	full_game_player_order.clear()
	captain_peer_id = 0
	initial_full_game_captain_peer_id = 0
	full_game_captain_history.clear()
	full_game_captain_term_served.clear()


## Clears roles and session stats while keeping the WebRTC group connected (Same Group rematch).
func _clear_session_game_stats_for_rematch_local() -> void:
	primary_states_by_peer.clear()
	local_primary_state = PRIMARY_STATE_HUMAN
	hybrid_team_roster_lines_local.clear()
	other_hybrid_roster_lines_local.clear()
	full_game_mission_states_by_peer.clear()
	full_game_vote_choice_by_peer.clear()
	full_game_vote_submitted_by_peer.clear()
	full_game_vote_disabled_peer_ids.clear()
	full_game_vote_results_transitioned = false
	full_game_vote_history.clear()
	_set_full_game_consecutive_vote_failures(0)
	full_game_last_chance_submitted_by_peer.clear()
	full_game_last_chance_hybrid_picks_by_peer.clear()
	full_game_last_chance_sealed = false
	full_game_last_chance_session_active = false
	revealed_primary_states_by_peer.clear()
	missions_passed_count = 0
	missions_failed_count = 0
	briefcase_carrier_peer_id = 1
	full_game_suppressed_peer_id = 0
	full_game_suppressor_first_pick_peer_id = 0
	full_game_blackmail_holder_peer_id = 0
	full_game_blackmail_unused = false
	full_game_recount_holder_peer_id = 0
	full_game_recount_unused = false
	full_game_recount_overturn_used = false
	full_game_no_confidence_first_pick_peer_id = 0
	full_game_no_confidence_revealed_vote_choice = ""
	full_game_mysterious_device_move_mult_by_peer.clear()
	full_game_cloak_first_pick_peer_id = 0
	full_game_cloak_reduce_strike_unused = false
	full_game_bombs_remaining_by_peer.clear()
	full_game_used_after_mission_items.clear()
	full_game_rounds_completed = 0
	full_game_round_activity_history.clear()
	after_mission_lobby_selected_item = ""
	full_game_last_mission_envelope_winner_peer_id = 0
	after_mission_skip_envelope_recap = false
	_clear_after_mission_envelope_lobby_transient()
	_clear_after_mission_lab_test_transient()
	_clear_after_mission_interrogation_transient()
	_clear_after_mission_confide_transient()
	_clear_after_mission_suppressor_transient()
	_clear_after_mission_blackmail_transient()
	_clear_after_mission_recount_transient()
	_clear_after_mission_no_confidence_transient()
	_clear_after_mission_mysterious_device_transient()
	_clear_after_mission_cloak_transient()
	_reset_coop_session_progress()
	player_info.erase("role")
	for pid_v in players.keys():
		var info: Variant = players[pid_v]
		if info is Dictionary:
			(info as Dictionary).erase("role")
			players[pid_v] = info


## Host-only: reset session stats/roles for a rematch with the same connected group.
func prepare_same_group_rematch() -> void:
	if not multiplayer.is_server():
		return
	_clear_session_game_stats_for_rematch_local()
	apply_same_group_rematch_state.rpc()
	broadcast_lobby_from_host()
	_broadcast_mission_results()
	_broadcast_revealed_primary_states()
	_broadcast_briefcase_carrier()
	_broadcast_full_game_mysterious_device_move_mults()
	init_full_game_bombs_for_session()


@rpc("call_local", "reliable")
func apply_same_group_rematch_state() -> void:
	_clear_session_game_stats_for_rematch_local()
	primary_state_updated.emit(local_primary_state)
	mission_results_updated.emit(missions_passed_count, missions_failed_count)
	revealed_primary_states_updated.emit()
	briefcase_carrier_updated.emit()
	lobby_players_updated.emit()


func is_local_post_game_exit_chooser() -> bool:
	if multiplayer.multiplayer_peer == null:
		return true
	if multiplayer.is_server():
		return true
	return is_local_party_first_client()


@rpc("call_local", "reliable")
func return_to_start_lobby_for_same_group() -> void:
	restore_start_lobby_on_next_main_load = true
	show_round_lobby_on_next_main_load = false
	suppress_multiplayer_poll_for_msec(4000)
	get_tree().change_scene_to_file("res://main.tscn")


@rpc("call_local", "reliable")
func return_to_join_host_lobby_for_all() -> void:
	restore_start_lobby_on_next_main_load = false
	show_round_lobby_on_next_main_load = false
	remove_multiplayer_peer()
	suppress_multiplayer_poll_for_msec(4000)
	get_tree().change_scene_to_file("res://main.tscn")


func server_same_group_rematch() -> void:
	if not multiplayer.is_server():
		return
	prepare_same_group_rematch()
	return_to_start_lobby_for_same_group.rpc()


func server_new_players_lobby() -> void:
	if not multiplayer.is_server():
		return
	return_to_join_host_lobby_for_all.rpc()


@rpc("any_peer", "reliable")
func request_party_same_group_rematch() -> void:
	if not multiplayer.is_server():
		return
	if int(multiplayer.get_remote_sender_id()) != party_first_client_peer_id:
		return
	server_same_group_rematch()


@rpc("any_peer", "reliable")
func request_party_new_players_lobby() -> void:
	if not multiplayer.is_server():
		return
	if int(multiplayer.get_remote_sender_id()) != party_first_client_peer_id:
		return
	server_new_players_lobby()


func suppress_multiplayer_poll_for_msec(duration_msec: int = 500) -> void:
	var until := Time.get_ticks_msec() + duration_msec
	_multiplayer_poll_blocked_until_msec = maxi(_multiplayer_poll_blocked_until_msec, until)


func should_poll_multiplayer() -> bool:
	return Time.get_ticks_msec() >= _multiplayer_poll_blocked_until_msec


@rpc("call_local", "reliable")
func load_game(game_scene_path: String) -> void:
	if game_scene_path != "res://game.tscn":
		var scene := get_tree().current_scene
		if scene != null and scene.has_method("begin_host_orchestrated_scene_exit"):
			if multiplayer.is_server():
				scene.begin_host_orchestrated_scene_exit(game_scene_path)
			return
	_load_game_scene_immediate(game_scene_path)


func _load_game_scene_immediate(game_scene_path: String) -> void:
	suppress_multiplayer_poll_for_msec(4000)
	get_tree().change_scene_to_file(game_scene_path)
	if game_scene_path != "res://game.tscn":
		call_deferred("_ensure_lobby_fonts_on_current_scene")


func _ensure_lobby_fonts_on_current_scene() -> void:
	var scene := get_tree().current_scene
	if scene is Control:
		LobbyUiStyle.apply_fonts(scene as Control)


## Four-player full game: Captain submits next captain from post-mission "Captain Chooses" lobby.
@rpc("any_peer", "reliable")
func request_continue_full_game_from_captain_chooses_lobby(next_captain_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if not is_captain_peer(sender_id):
		return
	if get_session_participant_count() != 4:
		load_game.rpc("res://full_game_lobby.tscn")
		return
	if not try_apply_four_player_captain_successor(int(next_captain_peer_id)):
		return
	load_game.rpc("res://full_game_lobby.tscn")


@rpc("any_peer", "call_local", "reliable")
func player_loaded() -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		sender_id = multiplayer.get_unique_id()
	if not is_session_participant(sender_id):
		return
	players_loaded += 1
	print("player_loaded")
	print("players_loaded: ", players_loaded)
	print("session participants: ", get_session_participant_count())
	if players_loaded >= get_session_participant_count():
		var scene := get_tree().current_scene
		if scene != null and scene.has_method("start_game"):
			scene.start_game.rpc()
		players_loaded = 0


func _on_player_connected(id: int) -> void:
	if id <= 1:
		return
	call_deferred("_send_host_player_info_to_peer", id)


func _resolve_rpc_peer_id(explicit_peer_id: int = 0) -> int:
	if explicit_peer_id > 0:
		return explicit_peer_id
	return multiplayer.get_remote_sender_id()


func _lobby_net_log(message: String) -> void:
	webrtc_debug_log.emit("Lobby: %s" % message)


func _send_host_player_info_to_peer(peer_id: int) -> void:
	if multiplayer.multiplayer_peer == null or not multiplayer.is_server():
		return
	if peer_id <= 1:
		return
	_register_player.rpc_id(peer_id, player_info.duplicate(true), 1)


@rpc("any_peer", "reliable")
func _register_player(new_player_info: Dictionary, declared_peer_id: int = 0) -> void:
	var new_player_id: int = _resolve_rpc_peer_id(declared_peer_id)
	if new_player_id == 0:
		_lobby_net_log("_register_player ignored (peer id 0)")
		return
	_lobby_net_log(
		"_register_player id=%d server=%s declared=%d" % [
			new_player_id, multiplayer.is_server(), declared_peer_id
		]
	)
	_apply_registered_player(new_player_id, new_player_info)
	if not multiplayer.is_server():
		var my_id: int = multiplayer.get_unique_id()
		_register_player.rpc_id(1, player_info.duplicate(true), my_id)


func register_player_from_signaling(godot_id: int, new_player_info: Dictionary) -> void:
	if not multiplayer.is_server():
		return
	_lobby_net_log("register_player_from_signaling id=%d" % godot_id)
	_apply_registered_player(godot_id, new_player_info)


func apply_lobby_snapshot_from_signaling(entries: Array) -> void:
	if multiplayer.is_server():
		return
	_apply_lobby_snapshot(entries)
	_lobby_net_log("apply_lobby_snapshot_from_signaling (%d entries)" % entries.size())
	lobby_players_updated.emit()


func _apply_registered_player(new_player_id: int, new_player_info: Dictionary) -> void:
	var info: Dictionary = new_player_info.duplicate(true)
	if not info.has("role"):
		info["role"] = "Human - Active"
	if not info.has("full_game_status"):
		info["full_game_status"] = "Human"
	if not info.has("skill_level"):
		info["skill_level"] = LOBBY_SKILL_LEVEL_DEFAULT
	else:
		info["skill_level"] = normalize_lobby_skill_level(str(info.get("skill_level", "")))
	info["control_scheme"] = normalize_control_scheme(str(info.get("control_scheme", "")))
	if multiplayer.is_server():
		info["color"] = _assign_unique_color_for_peer(new_player_id, str(info.get("color", "Cyan")))
	players[new_player_id] = info
	if multiplayer.is_server() and not primary_states_by_peer.is_empty():
		if not is_party_host_peer(new_player_id) and not primary_states_by_peer.has(new_player_id):
			_set_primary_state_for_peer(new_player_id, _random_primary_state())
		if not is_party_host_peer(new_player_id):
			_send_primary_state_to_peer(new_player_id)
			_send_hybrid_team_roster_to_peer(new_player_id)
			_broadcast_hybrid_team_rosters_if_needed()
	if multiplayer.is_server() and not full_game_player_order.is_empty():
		if not full_game_player_order.has(new_player_id):
			full_game_player_order.append(new_player_id)
			_broadcast_full_game_player_order()
	if multiplayer.is_server() and not full_game_mission_states_by_peer.is_empty():
		if not full_game_mission_states_by_peer.has(new_player_id):
			full_game_mission_states_by_peer[new_player_id] = FULL_GAME_MISSION_STATE_MISSION
		_broadcast_full_game_mission_states()
	if multiplayer.is_server() and not full_game_vote_submitted_by_peer.is_empty():
		if not full_game_vote_submitted_by_peer.has(new_player_id):
			full_game_vote_submitted_by_peer[new_player_id] = false
			full_game_vote_choice_by_peer[new_player_id] = "Approve"
		_broadcast_full_game_vote_submissions()
	if (
		multiplayer.is_server()
		and full_game_last_chance_session_active
		and not full_game_last_chance_sealed
	):
		if not full_game_last_chance_submitted_by_peer.has(new_player_id):
			full_game_last_chance_submitted_by_peer[new_player_id] = false
			_broadcast_full_game_last_chance_submissions()
	if multiplayer.is_server() and captain_peer_id != 0:
		relay_captain_assignment.rpc_id(new_player_id, captain_peer_id)
	if multiplayer.is_server():
		relay_full_game_blackmail_state.rpc_id(
			new_player_id, full_game_blackmail_holder_peer_id, full_game_blackmail_unused
		)
		relay_full_game_no_confidence_state.rpc_id(
			new_player_id,
			full_game_no_confidence_first_pick_peer_id,
			full_game_no_confidence_revealed_vote_choice
		)
		relay_full_game_recount_state.rpc_id(
			new_player_id,
			full_game_recount_holder_peer_id,
			full_game_recount_unused,
			full_game_recount_overturn_used
		)
		_relay_full_game_mysterious_device_move_mults_to_peer(new_player_id)
		relay_full_game_cloak_state.rpc_id(
			new_player_id, full_game_cloak_first_pick_peer_id, full_game_cloak_reduce_strike_unused
		)
		init_full_game_bombs_for_session()
		_relay_full_game_bombs_state_to_peer(new_player_id)
		ensure_coop_artifact_bank_for_peer(new_player_id)
		sync_game_mode_to_participant_count()
	player_connected.emit(new_player_id, info)
	if multiplayer.is_server():
		_ensure_party_first_client_on_host()
		lobby_players_updated.emit()
		_broadcast_lobby_to_remote_peers()
		_lobby_net_log("host roster now %s" % str(players.keys()))


func _on_player_disconnected(id: int) -> void:
	if is_instance_valid(_webrtc_session) and _webrtc_session.should_suppress_lobby_disconnect_for_peer(id):
		_lobby_net_log("ignored peer_disconnected(%d) during WebRTC recovery" % id)
		return
	players.erase(id)
	primary_states_by_peer.erase(id)
	if full_game_player_order.has(id):
		full_game_player_order.erase(id)
		if multiplayer.is_server():
			_broadcast_full_game_player_order()
	if captain_peer_id == id:
		captain_peer_id = 0
		if multiplayer.is_server():
			assign_full_game_captain_if_needed()
	if initial_full_game_captain_peer_id == id:
		initial_full_game_captain_peer_id = 0
	if full_game_mission_states_by_peer.has(id):
		full_game_mission_states_by_peer.erase(id)
		if multiplayer.is_server():
			_broadcast_full_game_mission_states()
	if full_game_vote_submitted_by_peer.has(id):
		full_game_vote_submitted_by_peer.erase(id)
	if full_game_vote_choice_by_peer.has(id):
		full_game_vote_choice_by_peer.erase(id)
	if full_game_last_chance_submitted_by_peer.has(id):
		full_game_last_chance_submitted_by_peer.erase(id)
	if full_game_last_chance_hybrid_picks_by_peer.has(id):
		full_game_last_chance_hybrid_picks_by_peer.erase(id)
	if multiplayer.is_server() and full_game_last_chance_session_active and not full_game_last_chance_sealed:
		var disc_id: int = int(id)
		for pick_peer_v in full_game_last_chance_hybrid_picks_by_peer.keys().duplicate():
			var pick_peer: int = int(pick_peer_v)
			var arr: Variant = full_game_last_chance_hybrid_picks_by_peer.get(pick_peer, null)
			if arr is not Array or (arr as Array).size() != 2:
				continue
			var ha: int = int((arr as Array)[0])
			var hb: int = int((arr as Array)[1])
			if ha == disc_id or hb == disc_id:
				full_game_last_chance_hybrid_picks_by_peer.erase(pick_peer)
				full_game_last_chance_submitted_by_peer[pick_peer] = false
	if multiplayer.is_server() and (not full_game_vote_submitted_by_peer.is_empty() or not full_game_vote_choice_by_peer.is_empty()):
		_broadcast_full_game_vote_submissions()
	if multiplayer.is_server() and full_game_last_chance_session_active and not full_game_last_chance_sealed:
		_broadcast_full_game_last_chance_submissions()
		_try_finish_full_game_last_chance_if_complete()
	if multiplayer.is_server() and full_game_suppressed_peer_id == id:
		full_game_suppressed_peer_id = 0
		_broadcast_full_game_suppressed_player()
	if int(full_game_blackmail_holder_peer_id) == int(id):
		full_game_blackmail_holder_peer_id = 0
		full_game_blackmail_unused = false
		if multiplayer.is_server():
			_broadcast_full_game_blackmail_state()
	if int(full_game_no_confidence_first_pick_peer_id) == int(id):
		full_game_no_confidence_first_pick_peer_id = 0
		full_game_no_confidence_revealed_vote_choice = ""
		if multiplayer.is_server():
			_broadcast_full_game_no_confidence_state()
	if int(full_game_recount_holder_peer_id) == int(id):
		full_game_recount_holder_peer_id = 0
		full_game_recount_unused = false
		if multiplayer.is_server():
			_broadcast_full_game_recount_state()
	# full_game_recount_overturn_used persists if holder leaves — ability stays spent for the game.
	if full_game_mysterious_device_move_mult_by_peer.has(id):
		full_game_mysterious_device_move_mult_by_peer.erase(id)
		if multiplayer.is_server():
			_broadcast_full_game_mysterious_device_move_mults()
	if int(full_game_cloak_first_pick_peer_id) == int(id):
		full_game_cloak_first_pick_peer_id = 0
		full_game_cloak_reduce_strike_unused = false
		if multiplayer.is_server():
			_broadcast_full_game_cloak_state()
	if full_game_bombs_remaining_by_peer.has(id):
		full_game_bombs_remaining_by_peer.erase(id)
		if multiplayer.is_server():
			_broadcast_full_game_bombs_state()
	player_disconnected.emit(id)
	if multiplayer.is_server():
		_ensure_party_first_client_on_host()
		sync_game_mode_to_participant_count()
		lobby_players_updated.emit()
		_broadcast_lobby_to_remote_peers()


func _on_connected_ok() -> void:
	var peer_id: int = multiplayer.get_unique_id()
	players[peer_id] = player_info.duplicate(true)
	player_connected.emit(peer_id, player_info)
	lobby_players_updated.emit()
	call_deferred("_start_client_lobby_sync")


func _start_client_lobby_sync() -> void:
	_client_lobby_sync_after_connect()


func _client_lobby_sync_after_connect() -> void:
	if multiplayer.multiplayer_peer == null or multiplayer.is_server():
		return
	var my_id: int = multiplayer.get_unique_id()
	await get_tree().process_frame
	_lobby_net_log("client lobby sync starting (my_id=%d)" % my_id)
	if is_instance_valid(_webrtc_session):
		for attempt in range(3):
			_lobby_net_log("signaling lobby sync attempt %d/3" % (attempt + 1))
			await _webrtc_session.sync_lobby_via_signaling(player_info.duplicate(true))
			await get_tree().create_timer(1.0).timeout
			if players.size() > 1:
				break
	_register_player.rpc_id(1, player_info.duplicate(true), my_id)
	request_lobby_snapshot.rpc_id(1, my_id)
	request_game_mode_snapshot.rpc_id(1, my_id)
	request_coop_starting_level_snapshot.rpc_id(1, my_id)
	request_coop_victory_points_to_win_snapshot.rpc_id(1, my_id)
	request_selected_mission_snapshot.rpc_id(1, my_id)
	request_mission_results_snapshot.rpc_id(1, my_id)


## Array snapshot avoids Dictionary key/value quirks over RPC (int keys / nested dicts).
func _lobby_snapshot_for_network() -> Array:
	var out: Array = []
	for k in players:
		var pid: int = int(k)
		var v: Variant = players[k]
		if v is Dictionary:
			out.append({"peer_id": pid, "info": (v as Dictionary).duplicate(true)})
	out.sort_custom(func(a, b): return int(a["peer_id"]) < int(b["peer_id"]))
	return out


func _apply_lobby_snapshot(entries: Array) -> void:
	players.clear()
	for e in entries:
		if e is Dictionary and e.has("peer_id") and e.has("info"):
			var pid: int = int(e["peer_id"])
			var inf: Variant = e["info"]
			if inf is Dictionary:
				players[pid] = (inf as Dictionary).duplicate(true)
	sync_local_control_scheme_to_players()


@rpc("any_peer", "reliable")
func relay_lobby_players(entries: Array) -> void:
	if multiplayer.is_server():
		return
	_apply_lobby_snapshot(entries)
	_lobby_net_log("relay_lobby_players received %d entries" % entries.size())
	lobby_players_updated.emit()


@rpc("any_peer", "reliable")
func relay_full_game_suppressor_first_pick(peer_id: int) -> void:
	if multiplayer.is_server():
		return
	full_game_suppressor_first_pick_peer_id = int(peer_id)


## Clients call so the host pushes the authoritative lobby (all peers' colors) — keeps UI in sync with live picks.
@rpc("any_peer", "reliable")
func request_lobby_snapshot(for_peer_id: int = 0) -> void:
	if not multiplayer.is_server():
		return
	var requester: int = _resolve_rpc_peer_id(for_peer_id)
	if requester == 0:
		_lobby_net_log("request_lobby_snapshot ignored (peer id 0)")
		return
	var snap: Array = _lobby_snapshot_for_network()
	_lobby_net_log("request_lobby_snapshot -> peer %d (%d entries)" % [requester, snap.size()])
	relay_lobby_players.rpc_id(requester, snap)
	relay_full_game_suppressor_first_pick.rpc_id(requester, full_game_suppressor_first_pick_peer_id)
	relay_full_game_blackmail_state.rpc_id(requester, full_game_blackmail_holder_peer_id, full_game_blackmail_unused)
	relay_full_game_no_confidence_state.rpc_id(
		requester, full_game_no_confidence_first_pick_peer_id, full_game_no_confidence_revealed_vote_choice
	)
	relay_full_game_recount_state.rpc_id(
		requester,
		full_game_recount_holder_peer_id,
		full_game_recount_unused,
		full_game_recount_overturn_used
	)
	var md_pids: Array = []
	var md_mults: Array = []
	for pid_v in players.keys():
		var md_pid: int = int(pid_v)
		md_pids.append(md_pid)
		md_mults.append(get_full_game_mysterious_device_move_mult_for_peer(md_pid))
	relay_full_game_mysterious_device_move_mults.rpc_id(requester, md_pids, md_mults)
	relay_full_game_cloak_state.rpc_id(
		requester, full_game_cloak_first_pick_peer_id, full_game_cloak_reduce_strike_unused
	)
	relay_full_game_vote_disabled.rpc_id(requester, full_game_vote_disabled_peer_ids.duplicate())


func lobby_players_signature() -> int:
	var parts: Array = []
	for k in players:
		var pid: int = int(k)
		var inf: Variant = players[k]
		var c: String = ""
		var n: String = ""
		var sk: String = ""
		if inf is Dictionary:
			c = str((inf as Dictionary).get("color", ""))
			n = str((inf as Dictionary).get("name", ""))
			sk = str((inf as Dictionary).get("skill_level", ""))
		parts.append("%d:%s:%s:%s" % [pid, c, n, sk])
	parts.sort()
	var joined: String = ""
	for i in parts.size():
		if i > 0:
			joined += "|"
		joined += str(parts[i])
	return hash(joined)


func _broadcast_lobby_to_remote_peers() -> void:
	if not multiplayer.is_server():
		return
	var snap: Array = _lobby_snapshot_for_network()
	relay_lobby_players.rpc(snap)


func _assign_unique_color_for_peer(peer_id: int, requested_color: String) -> String:
	var used: Dictionary = {}
	for pid in players:
		if int(pid) == int(peer_id):
			continue
		var inf: Variant = players[pid]
		if inf is Dictionary:
			var c: String = str((inf as Dictionary).get("color", ""))
			if c != "":
				used[c] = true
	if requested_color in PLAYER_CHOOSEABLE_COLOR_NAMES and not used.get(requested_color, false):
		return requested_color
	for cname in PLAYER_CHOOSEABLE_COLOR_NAMES:
		if not used.get(cname, false):
			return cname
	return str(PLAYER_CHOOSEABLE_COLOR_NAMES[0])


## Call on the host after changing local `player_info` so clients get the latest colors/names.
func broadcast_lobby_from_host() -> void:
	if not multiplayer.is_server():
		return
	if party_lobby_mode:
		_clear_party_host_color()
	else:
		player_info["color"] = _assign_unique_color_for_peer(1, str(player_info.get("color", "Cyan")))
	lobby_players_updated.emit()
	_broadcast_lobby_to_remote_peers()


func _clear_party_host_color() -> void:
	player_info["color"] = ""
	if players.has(1) and players[1] is Dictionary:
		(players[1] as Dictionary)["color"] = ""


func _lowest_client_peer_id() -> int:
	var best: int = 0
	for pid in players.keys():
		var id: int = int(pid)
		if id == 1:
			continue
		if best == 0 or id < best:
			best = id
	return best


func _ensure_party_first_client_on_host() -> void:
	if not multiplayer.is_server():
		return
	var next_id: int = 0
	if party_lobby_mode:
		next_id = _lowest_client_peer_id()
	if next_id == party_first_client_peer_id:
		return
	party_first_client_peer_id = next_id
	relay_party_first_client_peer_id.rpc(next_id)


func is_local_party_first_client() -> bool:
	if not party_lobby_mode or party_first_client_peer_id == 0:
		return false
	if multiplayer.multiplayer_peer == null:
		return false
	return multiplayer.get_unique_id() == party_first_client_peer_id


func is_party_host_peer(peer_id: int) -> bool:
	return party_lobby_mode and int(peer_id) == PARTY_HOST_PEER_ID


func is_session_participant(peer_id: int) -> bool:
	return players.has(peer_id) and not is_party_host_peer(peer_id)


func get_session_participant_peer_ids() -> Array:
	var ids: Array = []
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if is_session_participant(pid):
			ids.append(pid)
	ids.sort()
	return ids


func get_session_participant_count() -> int:
	return get_session_participant_peer_ids().size()


func should_show_party_host_ring() -> bool:
	return (
		party_lobby_mode
		and multiplayer.multiplayer_peer != null
		and multiplayer.is_server()
	)


func refresh_party_host_ring(
	ring: Node,
	show_duty_stars: bool = false,
	vote_label_mode: String = "",
	envelope_counts_by_peer: Dictionary = {}
) -> void:
	if ring == null:
		return
	if not should_show_party_host_ring():
		ring.visible = false
		return
	ring.visible = true
	if ring.has_method("refresh"):
		ring.refresh(show_duty_stars, false, false, vote_label_mode, true, envelope_counts_by_peer)


func _purge_party_host_from_session_rosters() -> void:
	if not party_lobby_mode:
		return
	var host_id: int = PARTY_HOST_PEER_ID
	var order_idx: int = full_game_player_order.find(host_id)
	if order_idx >= 0:
		full_game_player_order.remove_at(order_idx)
	full_game_mission_states_by_peer.erase(host_id)
	full_game_vote_submitted_by_peer.erase(host_id)
	full_game_vote_choice_by_peer.erase(host_id)
	primary_states_by_peer.erase(host_id)
	if captain_peer_id == host_id:
		captain_peer_id = 0
	if initial_full_game_captain_peer_id == host_id:
		initial_full_game_captain_peer_id = 0


func _is_party_first_client_sender() -> bool:
	if not party_lobby_mode or party_first_client_peer_id == 0:
		return false
	return int(multiplayer.get_remote_sender_id()) == party_first_client_peer_id


@rpc("any_peer", "reliable")
func request_party_start_game() -> void:
	if not multiplayer.is_server():
		return
	if not party_lobby_mode:
		return
	if not _is_party_first_client_sender():
		return
	start_game_from_host()


@rpc("any_peer", "reliable")
func request_party_set_game_mode(mode_id: int) -> void:
	if not multiplayer.is_server():
		return
	if not party_lobby_mode or not _is_party_first_client_sender():
		return
	set_game_mode(mode_id)


@rpc("any_peer", "reliable")
func request_party_set_single_mission_mode(enabled: bool) -> void:
	if not multiplayer.is_server():
		return
	if not party_lobby_mode or not _is_party_first_client_sender():
		return
	set_single_mission_mode(enabled)


@rpc("any_peer", "reliable")
func request_party_set_coop_starting_level(level: int) -> void:
	if not multiplayer.is_server():
		return
	if not party_lobby_mode or not _is_party_first_client_sender():
		return
	set_coop_starting_level(level)


@rpc("any_peer", "reliable")
func request_party_set_coop_victory_points_to_win(points: int) -> void:
	if not multiplayer.is_server():
		return
	if not party_lobby_mode or not _is_party_first_client_sender():
		return
	set_coop_victory_points_to_win(points)


@rpc("any_peer", "reliable")
func request_party_set_lobby_difficulty(difficulty_name: String) -> void:
	if not multiplayer.is_server():
		return
	if not party_lobby_mode or not _is_party_first_client_sender():
		return
	set_lobby_difficulty(difficulty_name)


@rpc("any_peer", "reliable")
func request_party_set_selected_mission(mission_id: int) -> void:
	if not multiplayer.is_server():
		return
	if not party_lobby_mode or not _is_party_first_client_sender():
		return
	set_selected_mission(mission_id)


@rpc("any_peer", "reliable")
func request_party_set_briefcase_carrier(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if not party_lobby_mode or not _is_party_first_client_sender():
		return
	set_briefcase_carrier_for_peer(peer_id)


func start_game_from_host() -> void:
	if not multiplayer.is_server():
		return
	sync_game_mode_to_participant_count()
	if not is_game_mode_allowed_for_participant_count(game_mode):
		return
	if is_coop_mode():
		coop_level = normalize_coop_starting_level(coop_starting_level)
		_broadcast_coop_session_state()
		_grant_coop_starting_artifacts_if_run_fresh()
		load_game.rpc("res://coop_lobby.tscn")
	elif is_pure_single_mission_mode():
		load_game.rpc("res://game.tscn")
	else:
		assign_full_game_primary_states_if_needed()
		assign_full_game_player_order_if_needed()
		assign_full_game_captain_if_needed()
		assign_full_game_mission_states_if_needed()
		load_game.rpc("res://full_game_role_reveal_lobby.tscn")


## After editing `player_info` in the lobby (e.g. color), push to the session so `players` stays in sync everywhere.
func sync_local_player_info_to_session() -> void:
	if multiplayer.multiplayer_peer == null:
		return
	if multiplayer.is_server():
		broadcast_lobby_from_host()
	else:
		_register_player.rpc_id(1, player_info.duplicate(true), multiplayer.get_unique_id())


func _on_connected_fail() -> void:
	_client_join_finalized = false
	multiplayer.multiplayer_peer = null


func _on_webrtc_host_ready(join_code: String) -> void:
	webrtc_host_ready.emit(join_code)


func _on_webrtc_client_join_ready() -> void:
	finalize_client_join_after_webrtc()
	webrtc_client_join_ready.emit()


func _on_webrtc_connection_failed(reason: String) -> void:
	_on_connected_fail()
	webrtc_connection_failed.emit(reason)


func _on_server_disconnected() -> void:
	full_game_consecutive_vote_failures = 0
	multiplayer.multiplayer_peer = null
	players.clear()
	primary_states_by_peer.clear()
	local_primary_state = PRIMARY_STATE_HUMAN
	full_game_player_order.clear()
	captain_peer_id = 0
	initial_full_game_captain_peer_id = 0
	full_game_captain_history.clear()
	full_game_captain_term_served.clear()
	full_game_mission_states_by_peer.clear()
	full_game_vote_choice_by_peer.clear()
	full_game_vote_submitted_by_peer.clear()
	full_game_vote_disabled_peer_ids.clear()
	full_game_vote_results_transitioned = false
	full_game_vote_history.clear()
	full_game_last_chance_submitted_by_peer.clear()
	full_game_last_chance_hybrid_picks_by_peer.clear()
	full_game_last_chance_sealed = false
	full_game_last_chance_session_active = false
	revealed_primary_states_by_peer.clear()
	missions_passed_count = 0
	missions_failed_count = 0
	full_game_suppressed_peer_id = 0
	lobby_difficulty = LOBBY_DIFFICULTY_DEFAULT
	coop_starting_level = COOP_STARTING_LEVEL_DEFAULT
	coop_victory_points_to_win = COOP_VICTORY_POINTS_TO_WIN_DEFAULT
	party_lobby_mode = false
	party_first_client_peer_id = 0
	local_player_order_ring_view_rotation = 0.0
	server_disconnected.emit()


func _random_primary_state() -> String:
	var idx: int = randi() % PRIMARY_STATE_OPTIONS.size()
	return PRIMARY_STATE_OPTIONS[idx]


func is_hybrid_primary_state(state_name: String) -> bool:
	var s: String = str(state_name).strip_edges()
	return (
		s == PRIMARY_STATE_HYBRID
		or s == PRIMARY_STATE_HYBRID_BASIC
		or s == PRIMARY_STATE_HYBRID_ELITE
	)


func is_basic_hybrid_primary_state(state_name: String) -> bool:
	return str(state_name).strip_edges() == PRIMARY_STATE_HYBRID_BASIC


func is_peer_suppressed_basic_hybrid(peer_id: int) -> bool:
	if is_single_mission_like() or get_session_participant_count() != 4:
		return false
	if int(full_game_suppressed_peer_id) != int(peer_id):
		return false
	return is_basic_hybrid_primary_state(get_primary_state_for_peer(peer_id))


func is_full_game_four_player_suppressed_target_valid(peer_id: int) -> bool:
	var pid: int = int(peer_id)
	if pid == 0 or not is_session_participant(pid):
		return false
	return get_full_game_mission_state_for_peer(pid) == FULL_GAME_MISSION_STATE_MISSION


func is_full_game_suppressed_pick_valid() -> bool:
	if is_single_mission_like() or get_session_participant_count() != 4:
		return true
	var sid: int = int(full_game_suppressed_peer_id)
	return sid != 0 and is_full_game_four_player_suppressed_target_valid(sid)


func _is_valid_primary_state(state_name: String) -> bool:
	var s: String = str(state_name).strip_edges()
	return s == PRIMARY_STATE_HUMAN or is_hybrid_primary_state(s)


func _set_primary_state_for_peer(peer_id: int, state_name: String) -> void:
	var normalized: String = str(state_name).strip_edges()
	if not _is_valid_primary_state(normalized):
		normalized = PRIMARY_STATE_HUMAN
	primary_states_by_peer[peer_id] = normalized


func get_primary_state_for_peer(peer_id: int) -> String:
	if is_party_host_peer(peer_id):
		return ""
	if not primary_states_by_peer.has(peer_id):
		return PRIMARY_STATE_HUMAN
	var state_name: String = str(primary_states_by_peer.get(peer_id, PRIMARY_STATE_HUMAN)).strip_edges()
	if not _is_valid_primary_state(state_name):
		return PRIMARY_STATE_HUMAN
	return state_name


func get_local_primary_state() -> String:
	if should_show_party_host_ring():
		return ""
	var s: String = str(local_primary_state).strip_edges()
	if not _is_valid_primary_state(s):
		return PRIMARY_STATE_HUMAN
	return s


func assign_full_game_primary_states_if_needed() -> void:
	if not multiplayer.is_server():
		return
	if not primary_states_by_peer.is_empty():
		return
	var peer_ids := get_session_participant_peer_ids()
	peer_ids.sort()
	if peer_ids.size() == 4:
		# Two Human, one Hybrid Basic, one Hybrid Elite (order randomized among peers).
		peer_ids.shuffle()
		var four_player_states: Array[String] = [
			PRIMARY_STATE_HUMAN,
			PRIMARY_STATE_HUMAN,
			PRIMARY_STATE_HYBRID_BASIC,
			PRIMARY_STATE_HYBRID_ELITE
		]
		for i in peer_ids.size():
			_set_primary_state_for_peer(int(peer_ids[i]), four_player_states[i])
	elif peer_ids.size() >= 5 and peer_ids.size() <= 10:
		# Full-game balancing rules:
		# - 5 players: 3 Human, 2 Hybrid
		# - 6 players: 4 Human, 2 Hybrid
		# - 7 players: 4 Human, 3 Hybrid
		# - 8 players: 5 Human, 3 Hybrid
		# - 9 players: 6 Human, 3 Hybrid
		# - 10 players: 6 Human, 4 Hybrid
		peer_ids.shuffle()
		var hybrid_target: int = 2 if peer_ids.size() <= 6 else (3 if peer_ids.size() <= 9 else 4)
		for i in peer_ids.size():
			var pid: int = int(peer_ids[i])
			var state_name: String = PRIMARY_STATE_HYBRID if i < hybrid_target else PRIMARY_STATE_HUMAN
			_set_primary_state_for_peer(pid, state_name)
	else:
		for pid_v in peer_ids:
			var pid: int = int(pid_v)
			_set_primary_state_for_peer(pid, _random_primary_state())
	for pid_v in peer_ids:
		_send_primary_state_to_peer(int(pid_v))
	_broadcast_hybrid_team_rosters_if_needed()
	if party_lobby_mode:
		primary_states_by_peer.erase(PARTY_HOST_PEER_ID)


func is_full_game_pre_first_mission() -> bool:
	return is_full_game_mode() and full_game_rounds_completed == 0


func should_show_hybrid_team_roster_for_local_player() -> bool:
	if not is_full_game_pre_first_mission():
		return false
	if not is_hybrid_primary_state(get_local_primary_state()):
		return false
	return not hybrid_team_roster_lines_local.is_empty()


func get_hybrid_team_roster_display_text() -> String:
	var lines: Array[String] = []
	for line in hybrid_team_roster_lines_local:
		lines.append(str(line))
	return "\n".join(lines)


func get_other_hybrids_display_text() -> String:
	if not is_hybrid_primary_state(get_local_primary_state()):
		return ""
	if not is_full_game_pre_first_mission():
		return ""
	var lines: Array[String] = []
	for line_v in other_hybrid_roster_lines_local:
		var line: String = str(line_v).strip_edges()
		if not line.is_empty():
			lines.append(line)
	if lines.is_empty() and multiplayer.is_server():
		lines = _compute_other_hybrid_lines_for_peer(multiplayer.get_unique_id())
	lines.sort()
	return "\n".join(lines)


func should_show_other_hybrids_for_local_player() -> bool:
	if not is_hybrid_primary_state(get_local_primary_state()):
		return false
	if not is_full_game_pre_first_mission():
		return false
	return not get_other_hybrids_display_text().strip_edges().is_empty()


func refresh_local_other_hybrid_roster() -> void:
	if multiplayer.multiplayer_peer == null or not multiplayer.is_server():
		return
	var local_pid: int = multiplayer.get_unique_id()
	_apply_local_other_hybrid_roster(_compute_other_hybrid_lines_for_peer(local_pid))


func _compute_other_hybrid_lines_for_peer(peer_id: int) -> Array[String]:
	var lines: Array[String] = []
	if not is_hybrid_primary_state(get_primary_state_for_peer(peer_id)):
		return lines
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == peer_id:
			continue
		if not is_hybrid_primary_state(get_primary_state_for_peer(pid)):
			continue
		var state_name: String = get_primary_state_for_peer(pid)
		var label: String = get_lobby_player_display_name(pid)
		if state_name != PRIMARY_STATE_HYBRID:
			label = "%s (%s)" % [label, state_name]
		lines.append(label)
	return lines


func _apply_local_other_hybrid_roster(lines: Array) -> void:
	other_hybrid_roster_lines_local.clear()
	for line in lines:
		var text: String = str(line).strip_edges()
		if not text.is_empty():
			other_hybrid_roster_lines_local.append(text)
	hybrid_team_roster_updated.emit()


func _hybrid_team_roster_lines_for_peer(peer_id: int) -> PackedStringArray:
	if not is_full_game_pre_first_mission():
		return PackedStringArray()
	if not is_hybrid_primary_state(get_primary_state_for_peer(peer_id)):
		return PackedStringArray()
	var hybrid_ids: Array[int] = []
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if is_hybrid_primary_state(get_primary_state_for_peer(pid)):
			hybrid_ids.append(pid)
	hybrid_ids.sort()
	var lines := PackedStringArray()
	for pid in hybrid_ids:
		var state_name: String = get_primary_state_for_peer(pid)
		var label: String = get_lobby_player_display_name(pid)
		if state_name != PRIMARY_STATE_HYBRID:
			label = "%s (%s)" % [label, state_name]
		lines.append(label)
	return lines


func _send_hybrid_team_roster_to_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var lines: PackedStringArray = _hybrid_team_roster_lines_for_peer(peer_id)
	if peer_id == 1:
		relay_hybrid_team_roster(lines)
	else:
		relay_hybrid_team_roster.rpc_id(peer_id, lines)
	_send_other_hybrid_roster_to_peer(peer_id)


func _send_other_hybrid_roster_to_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var other_lines: Array[String] = _compute_other_hybrid_lines_for_peer(peer_id)
	var packed := PackedStringArray()
	for line in other_lines:
		packed.append(line)
	if peer_id == 1:
		relay_other_hybrid_roster(packed)
	else:
		relay_other_hybrid_roster.rpc_id(peer_id, packed)


func _broadcast_hybrid_team_rosters_if_needed() -> void:
	if not multiplayer.is_server():
		return
	for pid_v in players.keys():
		_send_hybrid_team_roster_to_peer(int(pid_v))


func _clear_hybrid_team_rosters_for_all_peers() -> void:
	if not multiplayer.is_server():
		return
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			relay_hybrid_team_roster(PackedStringArray())
			relay_other_hybrid_roster(PackedStringArray())
		else:
			relay_hybrid_team_roster.rpc_id(pid, PackedStringArray())
			relay_other_hybrid_roster.rpc_id(pid, PackedStringArray())


func assign_full_game_player_order_if_needed() -> void:
	if not multiplayer.is_server():
		return
	if not full_game_player_order.is_empty():
		return
	var peer_ids := get_session_participant_peer_ids()
	peer_ids.sort_custom(func(a, b):
		var name_a: String = _player_display_name_for_order(int(a)).to_lower()
		var name_b: String = _player_display_name_for_order(int(b)).to_lower()
		if name_a == name_b:
			return int(a) < int(b)
		return name_a < name_b
	)
	peer_ids.shuffle()
	full_game_player_order.clear()
	for pid_v in peer_ids:
		full_game_player_order.append(int(pid_v))
	_broadcast_full_game_player_order()


func assign_full_game_captain_if_needed() -> void:
	if not multiplayer.is_server():
		return
	if captain_peer_id != 0 and players.has(captain_peer_id):
		return
	if full_game_player_order.is_empty():
		assign_full_game_player_order_if_needed()
	if full_game_player_order.is_empty():
		return
	var first_pid: int = int(full_game_player_order[0])
	if not players.has(first_pid):
		var ordered_now: Array = get_full_game_ordered_peer_ids()
		if ordered_now.is_empty():
			return
		first_pid = int(ordered_now[0])
	captain_peer_id = first_pid
	if initial_full_game_captain_peer_id == 0:
		initial_full_game_captain_peer_id = captain_peer_id
	_append_full_game_captain_milestone(int(captain_peer_id))
	_broadcast_captain_assignment()


func advance_full_game_captain_rotation() -> void:
	if not multiplayer.is_server():
		return
	var ordered_ids: Array = get_full_game_ordered_peer_ids()
	if ordered_ids.is_empty():
		return
	if captain_peer_id == 0 or not players.has(captain_peer_id):
		assign_full_game_captain_if_needed()
		return
	var old_captain: int = int(captain_peer_id)
	var current_idx: int = ordered_ids.find(captain_peer_id)
	if current_idx < 0:
		# Fallback: continue from initial captain if available.
		current_idx = ordered_ids.find(initial_full_game_captain_peer_id)
	if current_idx < 0:
		current_idx = -1
	var next_idx: int = (current_idx + 1) % ordered_ids.size()
	captain_peer_id = int(ordered_ids[next_idx])
	if initial_full_game_captain_peer_id == 0 and not ordered_ids.is_empty():
		initial_full_game_captain_peer_id = int(ordered_ids[0])
	if old_captain != captain_peer_id:
		_append_full_game_captain_milestone(int(captain_peer_id))
	_broadcast_captain_assignment()


func assign_full_game_mission_states_if_needed() -> void:
	if not multiplayer.is_server():
		return
	if not full_game_mission_states_by_peer.is_empty():
		return
	var ordered_ids: Array = get_full_game_ordered_peer_ids()
	for pid_v in ordered_ids:
		var pid: int = int(pid_v)
		full_game_mission_states_by_peer[pid] = FULL_GAME_MISSION_STATE_MISSION
	init_full_game_bombs_for_session()
	_broadcast_full_game_mission_states()


func init_full_game_bombs_for_session() -> void:
	if is_single_mission_like():
		return
	for pid_v in get_full_game_ordered_peer_ids():
		var pid: int = int(pid_v)
		if not full_game_bombs_remaining_by_peer.has(pid):
			full_game_bombs_remaining_by_peer[pid] = FULL_GAME_BOMBS_PER_PLAYER
	if multiplayer.is_server():
		_broadcast_full_game_bombs_state()


func get_full_game_bombs_remaining(peer_id: int) -> int:
	if is_single_mission_like():
		return 0
	return int(full_game_bombs_remaining_by_peer.get(int(peer_id), 0))


func use_full_game_bomb_as_server(peer_id: int) -> bool:
	if not multiplayer.is_server() or is_single_mission_like():
		return false
	var pid: int = int(peer_id)
	var remaining: int = int(full_game_bombs_remaining_by_peer.get(pid, 0))
	if remaining <= 0:
		return false
	full_game_bombs_remaining_by_peer[pid] = remaining - 1
	_broadcast_full_game_bombs_state()
	return true


func _broadcast_full_game_bombs_state() -> void:
	if not multiplayer.is_server():
		return
	var pids: Array = []
	var counts: Array = []
	for pid_v in full_game_bombs_remaining_by_peer.keys():
		pids.append(int(pid_v))
		counts.append(int(full_game_bombs_remaining_by_peer[pid_v]))
	relay_full_game_bombs_state(pids, counts)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_bombs_state.rpc_id(pid, pids, counts)


func _relay_full_game_bombs_state_to_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var pids: Array = []
	var counts: Array = []
	for pid_v in full_game_bombs_remaining_by_peer.keys():
		pids.append(int(pid_v))
		counts.append(int(full_game_bombs_remaining_by_peer[pid_v]))
	if int(peer_id) == 1:
		relay_full_game_bombs_state(pids, counts)
	else:
		relay_full_game_bombs_state.rpc_id(int(peer_id), pids, counts)


@rpc("call_local", "reliable")
func relay_full_game_bombs_state(peer_ids: Array, counts: Array) -> void:
	full_game_bombs_remaining_by_peer.clear()
	for i in peer_ids.size():
		if i >= counts.size():
			break
		full_game_bombs_remaining_by_peer[int(peer_ids[i])] = int(counts[i])


func get_full_game_mission_state_for_peer(peer_id: int) -> String:
	var state_name: String = str(full_game_mission_states_by_peer.get(peer_id, FULL_GAME_MISSION_STATE_MISSION))
	if state_name != FULL_GAME_MISSION_STATE_SUPPORT:
		return FULL_GAME_MISSION_STATE_MISSION
	return FULL_GAME_MISSION_STATE_SUPPORT


func is_five_player_round_duty_rule_required() -> bool:
	var player_count: int = get_session_participant_count()
	return (
		is_full_game_mode()
		and (
			full_game_rounds_completed == 0
			or full_game_rounds_completed == 1
			or full_game_rounds_completed == 2
			or full_game_rounds_completed == 3
			or full_game_rounds_completed == 4
		)
		and (
			(
				player_count == 4
				and (
					full_game_rounds_completed == 0
					or full_game_rounds_completed == 1
					or full_game_rounds_completed == 2
					or full_game_rounds_completed == 3
				)
			)
			or player_count == 5
			or (
				player_count == 6
				and (
					full_game_rounds_completed == 0
					or full_game_rounds_completed == 1
					or full_game_rounds_completed == 2
					or full_game_rounds_completed == 3
					or full_game_rounds_completed == 4
				)
			)
			or (
				player_count == 7
				and (
					full_game_rounds_completed == 0
					or full_game_rounds_completed == 1
					or full_game_rounds_completed == 2
					or full_game_rounds_completed == 3
					or full_game_rounds_completed == 4
				)
			)
			or (
				player_count == 8
				and (
					full_game_rounds_completed == 0
					or full_game_rounds_completed == 1
					or full_game_rounds_completed == 2
					or full_game_rounds_completed == 3
					or full_game_rounds_completed == 4
				)
			)
			or (
				player_count == 9
				and (
					full_game_rounds_completed == 0
					or full_game_rounds_completed == 1
					or full_game_rounds_completed == 2
					or full_game_rounds_completed == 3
					or full_game_rounds_completed == 4
				)
			)
			or (
				player_count == 10
				and (
					full_game_rounds_completed == 0
					or full_game_rounds_completed == 1
					or full_game_rounds_completed == 2
					or full_game_rounds_completed == 3
					or full_game_rounds_completed == 4
				)
			)
		)
	)


func get_full_game_duty_state_counts() -> Dictionary:
	var active_count: int = 0
	var support_count: int = 0
	for pid_v in get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		if get_full_game_mission_state_for_peer(pid) == FULL_GAME_MISSION_STATE_SUPPORT:
			support_count += 1
		else:
			active_count += 1
	return {
		"active": active_count,
		"support": support_count
	}


func get_five_player_required_active_support_counts_for_current_round() -> Dictionary:
	var player_count: int = get_session_participant_count()
	if player_count == 4:
		if full_game_rounds_completed == 0 or full_game_rounds_completed == 2:
			return {"active": 2, "support": 2}
		if full_game_rounds_completed == 1 or full_game_rounds_completed == 3:
			return {"active": 3, "support": 1}
	if player_count == 6 and full_game_rounds_completed == 0:
		return {"active": 2, "support": 4}
	if player_count == 6 and full_game_rounds_completed == 1:
		return {"active": 3, "support": 3}
	if player_count == 6 and full_game_rounds_completed == 2:
		return {"active": 4, "support": 2}
	if player_count == 6 and full_game_rounds_completed == 3:
		return {"active": 3, "support": 3}
	if player_count == 6 and full_game_rounds_completed == 4:
		return {"active": 4, "support": 2}
	if player_count == 7 and full_game_rounds_completed == 0:
		return {"active": 2, "support": 5}
	if (
		player_count == 7
		and (full_game_rounds_completed == 1 or full_game_rounds_completed == 2)
	):
		return {"active": 3, "support": 4}
	if (
		player_count == 7
		and (full_game_rounds_completed == 3 or full_game_rounds_completed == 4)
	):
		return {"active": 4, "support": 3}
	if player_count == 8 and full_game_rounds_completed == 0:
		return {"active": 3, "support": 5}
	if (
		player_count == 8
		and (full_game_rounds_completed == 1 or full_game_rounds_completed == 2)
	):
		return {"active": 4, "support": 4}
	if (
		player_count == 8
		and (full_game_rounds_completed == 3 or full_game_rounds_completed == 4)
	):
		return {"active": 5, "support": 3}
	if player_count == 9 and full_game_rounds_completed == 0:
		return {"active": 3, "support": 6}
	if (
		player_count == 9
		and (full_game_rounds_completed == 1 or full_game_rounds_completed == 2)
	):
		return {"active": 4, "support": 5}
	if (
		player_count == 9
		and (full_game_rounds_completed == 3 or full_game_rounds_completed == 4)
	):
		return {"active": 5, "support": 4}
	if player_count == 10 and full_game_rounds_completed == 0:
		return {"active": 3, "support": 7}
	if (
		player_count == 10
		and (full_game_rounds_completed == 1 or full_game_rounds_completed == 2)
	):
		return {"active": 4, "support": 6}
	if (
		player_count == 10
		and (full_game_rounds_completed == 3 or full_game_rounds_completed == 4)
	):
		return {"active": 5, "support": 5}
	if full_game_rounds_completed == 0:
		return {"active": 2, "support": 3}
	if full_game_rounds_completed == 2:
		return {"active": 2, "support": 3}
	if (
		full_game_rounds_completed == 1
		or full_game_rounds_completed == 3
		or full_game_rounds_completed == 4
	):
		return {"active": 3, "support": 2}
	return {"active": 0, "support": 0}


func is_five_player_round_duty_rule_satisfied() -> bool:
	if not is_five_player_round_duty_rule_required():
		return true
	var counts: Dictionary = get_full_game_duty_state_counts()
	var required: Dictionary = get_five_player_required_active_support_counts_for_current_round()
	return (
		int(counts.get("active", 0)) == int(required.get("active", 0))
		and int(counts.get("support", 0)) == int(required.get("support", 0))
	)


func _set_full_game_mission_state_for_peer(peer_id: int, mission_state_name: String) -> void:
	var normalized: String = FULL_GAME_MISSION_STATE_SUPPORT if str(mission_state_name) == FULL_GAME_MISSION_STATE_SUPPORT else FULL_GAME_MISSION_STATE_MISSION
	full_game_mission_states_by_peer[peer_id] = normalized


func set_full_game_mission_state_for_peer(peer_id: int, mission_state_name: String) -> void:
	if not multiplayer.is_server():
		return
	var pid: int = int(peer_id)
	if not players.has(pid):
		return
	_set_full_game_mission_state_for_peer(pid, mission_state_name)
	_broadcast_full_game_mission_states()
	_clear_four_player_suppressed_if_peer_no_longer_active()


func _clear_four_player_suppressed_if_peer_no_longer_active() -> void:
	if not multiplayer.is_server() or is_single_mission_like() or get_session_participant_count() != 4:
		return
	var sid: int = int(full_game_suppressed_peer_id)
	if sid == 0:
		return
	if get_full_game_mission_state_for_peer(sid) == FULL_GAME_MISSION_STATE_MISSION:
		return
	full_game_suppressed_peer_id = 0
	_broadcast_full_game_suppressed_player()


func set_briefcase_carrier_for_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var pid: int = int(peer_id)
	if not players.has(pid):
		return
	briefcase_carrier_peer_id = pid
	_broadcast_briefcase_carrier()


@rpc("any_peer", "reliable")
func request_set_briefcase_carrier(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if sender != captain_peer_id:
		return
	set_briefcase_carrier_for_peer(peer_id)


func reset_full_game_suppressed_peer_for_mission() -> void:
	if not multiplayer.is_server():
		return
	full_game_suppressed_peer_id = 0
	_broadcast_full_game_suppressed_player()


func set_full_game_suppressed_peer_for_mission(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if is_single_mission_like() or get_session_participant_count() != 4:
		return
	var pid: int = int(peer_id)
	if pid != 0:
		if not players.has(pid) or not is_full_game_four_player_suppressed_target_valid(pid):
			return
	full_game_suppressed_peer_id = pid
	_broadcast_full_game_suppressed_player()


@rpc("any_peer", "reliable")
func request_set_full_game_suppressed_peer_for_mission(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if sender != captain_peer_id:
		return
	set_full_game_suppressed_peer_for_mission(peer_id)


func reset_full_game_vote_progress() -> void:
	if not multiplayer.is_server():
		return
	full_game_vote_choice_by_peer.clear()
	full_game_vote_submitted_by_peer.clear()
	full_game_vote_results_transitioned = false
	var ordered_ids: Array = get_full_game_ordered_peer_ids()
	for pid_v in ordered_ids:
		var pid: int = int(pid_v)
		full_game_vote_choice_by_peer[pid] = "Approve"
		full_game_vote_submitted_by_peer[pid] = false
	full_game_no_confidence_revealed_vote_choice = ""
	_broadcast_full_game_vote_submissions()
	if int(full_game_no_confidence_first_pick_peer_id) != 0:
		_broadcast_full_game_no_confidence_state()


func ensure_full_game_vote_progress_if_needed() -> void:
	if not multiplayer.is_server():
		return
	if full_game_vote_submitted_by_peer.is_empty():
		reset_full_game_vote_progress()
		return
	var changed: bool = false
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if not full_game_vote_submitted_by_peer.has(pid):
			full_game_vote_submitted_by_peer[pid] = false
			full_game_vote_choice_by_peer[pid] = "Approve"
			changed = true
	if changed:
		_broadcast_full_game_vote_submissions()


func is_full_game_vote_submitted(peer_id: int) -> bool:
	return bool(full_game_vote_submitted_by_peer.get(int(peer_id), false))


func get_full_game_vote_choice(peer_id: int) -> String:
	var vote_choice: String = str(full_game_vote_choice_by_peer.get(int(peer_id), "Approve"))
	return "Reject" if vote_choice == "Reject" else "Approve"


func is_full_game_vote_disabled(peer_id: int) -> bool:
	return full_game_vote_disabled_peer_ids.has(int(peer_id))


func _get_full_game_voting_peer_ids() -> Array:
	var ids: Array = []
	for pid_v in get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		if not is_full_game_vote_disabled(pid):
			ids.append(pid)
	return ids


func get_full_game_vote_submitted_count() -> int:
	var count: int = 0
	for pid_v in _get_full_game_voting_peer_ids():
		if is_full_game_vote_submitted(int(pid_v)):
			count += 1
	return count


func get_full_game_vote_total_count() -> int:
	return _get_full_game_voting_peer_ids().size()


func _all_full_game_votes_submitted() -> bool:
	var voting_peer_ids: Array = _get_full_game_voting_peer_ids()
	if voting_peer_ids.is_empty():
		return true
	for pid_v in voting_peer_ids:
		var pid: int = int(pid_v)
		if not bool(full_game_vote_submitted_by_peer.get(pid, false)):
			return false
	return true


func _count_full_game_vote_tally() -> Dictionary:
	var approve_count: int = 0
	var reject_count: int = 0
	for pid_v in _get_full_game_voting_peer_ids():
		var pid: int = int(pid_v)
		if get_full_game_vote_choice(pid) == "Approve":
			approve_count += 1
		else:
			reject_count += 1
	return {"approve": approve_count, "reject": reject_count}


func _try_finalize_full_game_vote_round() -> void:
	if not multiplayer.is_server():
		return
	if full_game_vote_results_transitioned:
		return
	if not _all_full_game_votes_submitted():
		return
	_record_completed_full_game_vote_round()
	var tally: Dictionary = _count_full_game_vote_tally()
	var approve_count: int = int(tally.get("approve", 0))
	var reject_count: int = int(tally.get("reject", 0))
	var voting_peer_ids: Array = _get_full_game_voting_peer_ids()
	var vote_passed: bool = (
		voting_peer_ids.is_empty()
		or approve_count > reject_count
	)
	if vote_passed:
		_set_full_game_consecutive_vote_failures(0)
	else:
		_set_full_game_consecutive_vote_failures(full_game_consecutive_vote_failures + 1)
	full_game_vote_results_transitioned = true
	if full_game_consecutive_vote_failures >= 5:
		_reveal_primary_states_for_final_results()
		load_game.rpc("res://final_results_lobby.tscn")
	else:
		load_game.rpc("res://vote_results_lobby.tscn")


func ensure_full_game_vote_round_resolved_if_needed() -> void:
	if not multiplayer.is_server():
		return
	_try_finalize_full_game_vote_round()


## Server-only: after captain assigns roles, open voting or skip straight to passed results.
func begin_full_game_vote_from_round_lobby() -> void:
	if not multiplayer.is_server():
		return
	if _get_full_game_voting_peer_ids().is_empty():
		_try_finalize_full_game_vote_round()
		return
	load_game.rpc("res://voting_lobby_1.tscn")


## Server-only: bar session participants with zero artifacts from the next vote round.
func apply_mission_artifact_vote_penalties(artifact_counts_by_peer: Dictionary) -> void:
	if not multiplayer.is_server():
		return
	if is_single_mission_like():
		return
	full_game_vote_disabled_peer_ids.clear()
	for pid_v in get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		var count: int = int(artifact_counts_by_peer.get(pid, artifact_counts_by_peer.get(str(pid), 0)))
		if count < 1:
			full_game_vote_disabled_peer_ids.append(pid)
	_broadcast_full_game_vote_disabled()


func _record_completed_full_game_vote_round() -> void:
	var approve_count: int = 0
	var reject_count: int = 0
	var vote_entries: Array = []
	var ordered_ids: Array = get_full_game_ordered_peer_ids()
	for pid_v in ordered_ids:
		var pid: int = int(pid_v)
		if is_full_game_vote_disabled(pid):
			vote_entries.append({
				"peer_id": pid,
				"choice": "Disabled"
			})
			continue
		var choice: String = get_full_game_vote_choice(pid)
		if choice == "Approve":
			approve_count += 1
		else:
			reject_count += 1
		vote_entries.append({
			"peer_id": pid,
			"choice": choice
		})
	full_game_vote_history.append({
		"round_index": full_game_rounds_completed + 1,
		"approve_count": approve_count,
		"reject_count": reject_count,
		"passed": approve_count > reject_count,
		"votes": vote_entries,
		"recorded_at_msec": Time.get_ticks_msec()
	})


func _reveal_primary_states_for_final_results() -> void:
	revealed_primary_states_by_peer.clear()
	for pid_v in get_full_game_ordered_peer_ids():
		var pid: int = int(pid_v)
		revealed_primary_states_by_peer[pid] = get_primary_state_for_peer(pid)
	_broadcast_revealed_primary_states()


func reveal_primary_states_for_results() -> void:
	if not multiplayer.is_server():
		return
	_reveal_primary_states_for_final_results()


func get_revealed_primary_state_for_peer(peer_id: int) -> String:
	var pid: int = int(peer_id)
	var state_name: String = str(revealed_primary_states_by_peer.get(pid, PRIMARY_STATE_HUMAN)).strip_edges()
	if not _is_valid_primary_state(state_name):
		return PRIMARY_STATE_HUMAN
	return state_name


func _revealed_primary_states_snapshot_for_network() -> Array:
	var out: Array = []
	for pid_v in revealed_primary_states_by_peer.keys():
		var pid: int = int(pid_v)
		var state_name: String = get_revealed_primary_state_for_peer(pid)
		out.append({
			"peer_id": pid,
			"state_name": state_name
		})
	out.sort_custom(func(a, b): return int(a["peer_id"]) < int(b["peer_id"]))
	return out


func _broadcast_revealed_primary_states() -> void:
	if not multiplayer.is_server():
		return
	var snap: Array = _revealed_primary_states_snapshot_for_network()
	relay_revealed_primary_states(snap)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_revealed_primary_states.rpc_id(pid, snap)


@rpc("any_peer", "reliable")
func relay_revealed_primary_states(entries: Array) -> void:
	revealed_primary_states_by_peer.clear()
	for e in entries:
		if e is Dictionary and e.has("peer_id") and e.has("state_name"):
			var pid: int = int(e["peer_id"])
			var incoming: String = str(e["state_name"]).strip_edges()
			revealed_primary_states_by_peer[pid] = (
				incoming if _is_valid_primary_state(incoming) else PRIMARY_STATE_HUMAN
			)
	revealed_primary_states_updated.emit()


@rpc("any_peer", "reliable")
func request_revealed_primary_states_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_revealed_primary_states.rpc_id(requester, _revealed_primary_states_snapshot_for_network())


func record_mission_outcome(mission_passed: bool) -> void:
	if not multiplayer.is_server():
		return
	if mission_passed:
		missions_passed_count += 1
	else:
		missions_failed_count += 1
	_broadcast_mission_results()


func _broadcast_mission_results() -> void:
	if not multiplayer.is_server():
		return
	relay_mission_results(missions_passed_count, missions_failed_count)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_mission_results.rpc_id(pid, missions_passed_count, missions_failed_count)


@rpc("any_peer", "reliable")
func relay_mission_results(passed_count: int, failed_count: int) -> void:
	missions_passed_count = maxi(0, int(passed_count))
	missions_failed_count = maxi(0, int(failed_count))
	mission_results_updated.emit(missions_passed_count, missions_failed_count)


@rpc("any_peer", "reliable")
func request_mission_results_snapshot(for_peer_id: int = 0) -> void:
	if not multiplayer.is_server():
		return
	var requester: int = _resolve_rpc_peer_id(for_peer_id)
	if requester == 0:
		return
	relay_mission_results.rpc_id(requester, missions_passed_count, missions_failed_count)


func _full_game_round_activity_history_snapshot_for_network() -> Array:
	var out: Array = []
	for entry in full_game_round_activity_history:
		if entry is Dictionary:
			var ids: Array = []
			var raw_ids: Variant = entry.get("active_peer_ids", [])
			if raw_ids is Array:
				for x in raw_ids:
					ids.append(int(x))
			ids.sort()
			out.append({
				"passed": bool(entry.get("passed", false)),
				"active_peer_ids": ids
			})
	return out


func _apply_full_game_round_activity_history_from_network(entries: Array) -> void:
	full_game_round_activity_history.clear()
	for e in entries:
		if e is Dictionary:
			var ids: Array = []
			var raw: Variant = e.get("active_peer_ids", [])
			if raw is Array:
				for x in raw:
					ids.append(int(x))
			full_game_round_activity_history.append({
				"passed": bool(e.get("passed", false)),
				"active_peer_ids": ids
			})
	full_game_round_activity_history_updated.emit()


func _broadcast_full_game_round_activity_history() -> void:
	if not multiplayer.is_server():
		return
	var snap: Array = _full_game_round_activity_history_snapshot_for_network()
	full_game_round_activity_history_updated.emit()
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_round_activity_history.rpc_id(pid, snap)


@rpc("any_peer", "reliable")
func relay_full_game_round_activity_history(entries: Array) -> void:
	_apply_full_game_round_activity_history_from_network(entries)


@rpc("any_peer", "reliable")
func request_full_game_round_activity_history_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_full_game_round_activity_history.rpc_id(requester, _full_game_round_activity_history_snapshot_for_network())


func _set_full_game_consecutive_vote_failures(count: int) -> void:
	full_game_consecutive_vote_failures = maxi(0, int(count))
	full_game_consecutive_vote_failures_updated.emit()
	if multiplayer.multiplayer_peer != null and multiplayer.is_server():
		relay_full_game_consecutive_vote_failures.rpc(full_game_consecutive_vote_failures)


@rpc("any_peer", "reliable")
func relay_full_game_consecutive_vote_failures(count: int) -> void:
	full_game_consecutive_vote_failures = maxi(0, int(count))
	full_game_consecutive_vote_failures_updated.emit()


@rpc("any_peer", "reliable")
func request_full_game_consecutive_vote_failures_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_full_game_consecutive_vote_failures.rpc_id(requester, full_game_consecutive_vote_failures)


func submit_full_game_vote_for_peer(peer_id: int, vote_choice: String) -> void:
	if not multiplayer.is_server():
		return
	var pid: int = int(peer_id)
	if not players.has(pid):
		return
	if is_full_game_vote_disabled(pid):
		return
	var nc_fp: int = int(full_game_no_confidence_first_pick_peer_id)
	if nc_fp != 0 and players.has(nc_fp) and pid != nc_fp:
		if not bool(full_game_vote_submitted_by_peer.get(nc_fp, false)):
			return
	var choice_normalized: String = "Reject" if vote_choice == "Reject" else "Approve"
	full_game_vote_choice_by_peer[pid] = choice_normalized
	full_game_vote_submitted_by_peer[pid] = true
	if nc_fp != 0 and pid == nc_fp and str(full_game_no_confidence_revealed_vote_choice).strip_edges().is_empty():
		full_game_no_confidence_revealed_vote_choice = choice_normalized
		_broadcast_full_game_no_confidence_state()
	_broadcast_full_game_vote_submissions()
	_try_finalize_full_game_vote_round()


@rpc("any_peer", "reliable")
func request_submit_full_game_vote(vote_choice: String) -> void:
	if not multiplayer.is_server():
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if sender == 0:
		return
	submit_full_game_vote_for_peer(sender, vote_choice)


func undo_full_game_vote_for_peer(peer_id: int) -> bool:
	if not multiplayer.is_server():
		return false
	if full_game_vote_results_transitioned:
		return false
	var pid: int = int(peer_id)
	if not players.has(pid):
		return false
	if is_full_game_vote_disabled(pid):
		return false
	if not bool(full_game_vote_submitted_by_peer.get(pid, false)):
		return false
	if _all_full_game_votes_submitted():
		return false
	full_game_vote_submitted_by_peer[pid] = false
	var nc_fp: int = int(full_game_no_confidence_first_pick_peer_id)
	if nc_fp != 0 and pid == nc_fp and not str(full_game_no_confidence_revealed_vote_choice).strip_edges().is_empty():
		full_game_no_confidence_revealed_vote_choice = ""
		_broadcast_full_game_no_confidence_state()
	_broadcast_full_game_vote_submissions()
	return true


@rpc("any_peer", "reliable")
func request_undo_full_game_vote() -> void:
	if not multiplayer.is_server():
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if sender == 0:
		return
	undo_full_game_vote_for_peer(sender)


@rpc("any_peer", "reliable")
func request_set_full_game_mission_state(peer_id: int, mission_state_name: String) -> void:
	if not multiplayer.is_server():
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if sender != captain_peer_id:
		return
	set_full_game_mission_state_for_peer(int(peer_id), mission_state_name)


func is_captain_peer(peer_id: int) -> bool:
	return captain_peer_id != 0 and int(peer_id) == captain_peer_id


func get_full_game_round_title() -> String:
	var round_num := full_game_rounds_completed + 1
	var title := "Round %d" % round_num
	var local_pid := 0
	if multiplayer.multiplayer_peer != null:
		local_pid = multiplayer.get_unique_id()
	if local_pid != 0 and is_captain_peer(local_pid):
		return "%s - You are Captain" % title
	return title


func get_full_game_captain_history_summary() -> String:
	if full_game_captain_history.is_empty():
		return "Captains so far: none yet."
	var parts: Array[String] = []
	for pid_v in full_game_captain_history:
		var pid: int = int(pid_v)
		parts.append(_player_display_name_for_order(pid))
	return "Captains so far: %s" % " → ".join(parts)


func _append_full_game_captain_milestone(peer_id: int) -> void:
	if not multiplayer.is_server() or is_single_mission_like():
		return
	var p: int = int(peer_id)
	if p == 0 or not players.has(p):
		return
	if not full_game_captain_history.is_empty() and int(full_game_captain_history[-1]) == p:
		return
	full_game_captain_history.append(p)
	if get_session_participant_count() == 4:
		full_game_captain_term_served[p] = true
	_broadcast_full_game_captain_history()


func _broadcast_full_game_captain_history() -> void:
	if not multiplayer.is_server():
		return
	var snap: Array = full_game_captain_history.duplicate()
	relay_full_game_captain_history(snap)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_captain_history.rpc_id(pid, snap)


@rpc("any_peer", "reliable")
func relay_full_game_captain_history(entries: Array) -> void:
	full_game_captain_history.clear()
	for e in entries:
		full_game_captain_history.append(int(e))
	full_game_captain_history_updated.emit()


@rpc("any_peer", "reliable")
func request_full_game_captain_history_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_full_game_captain_history.rpc_id(requester, full_game_captain_history.duplicate())


func _get_four_player_successor_eligible_strict() -> Array[int]:
	var out: Array[int] = []
	var cur: int = int(captain_peer_id)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == cur:
			continue
		if not bool(full_game_captain_term_served.get(pid, false)):
			out.append(pid)
	out.sort()
	return out


func get_four_player_next_captain_choices() -> Array[int]:
	var strict: Array[int] = _get_four_player_successor_eligible_strict()
	if not strict.is_empty():
		return strict
	var out: Array[int] = []
	var cur: int = int(captain_peer_id)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid != cur:
			out.append(pid)
	out.sort()
	return out


func is_valid_four_player_captain_successor(successor_peer_id: int) -> bool:
	if is_single_mission_like() or get_session_participant_count() != 4:
		return false
	var s: int = int(successor_peer_id)
	if s == 0 or not players.has(s):
		return false
	if s == int(captain_peer_id):
		return false
	return get_four_player_next_captain_choices().has(s)


func try_apply_four_player_captain_successor(successor_peer_id: int) -> bool:
	if not multiplayer.is_server() or is_single_mission_like() or get_session_participant_count() != 4:
		return false
	var successor: int = int(successor_peer_id)
	if not is_valid_four_player_captain_successor(successor):
		return false
	var strict: Array[int] = _get_four_player_successor_eligible_strict()
	if strict.is_empty():
		full_game_captain_term_served.clear()
	captain_peer_id = successor
	_append_full_game_captain_milestone(successor)
	_broadcast_captain_assignment()
	return true


## Four-player: after two failed rounds with no mission passed yet, if the first two captains were both Hybrids, Humans win (early end).
func should_four_player_two_failures_two_hybrid_captains_humans_win() -> bool:
	if is_single_mission_like() or get_session_participant_count() != 4:
		return false
	if missions_failed_count != 2 or missions_passed_count != 0:
		return false
	if full_game_captain_history.size() < 2:
		return false
	var c1: int = int(full_game_captain_history[0])
	var c2: int = int(full_game_captain_history[1])
	return is_hybrid_primary_state(get_primary_state_for_peer(c1)) and is_hybrid_primary_state(
		get_primary_state_for_peer(c2)
	)


## Four-player full game: after the second mission failure, go to Last Chance unless the early Humans-win rule applies.
func should_four_player_last_chance_after_two_failures() -> bool:
	if is_single_mission_like() or get_session_participant_count() != 4:
		return false
	if missions_failed_count != 2:
		return false
	if should_four_player_two_failures_two_hybrid_captains_humans_win():
		return false
	return true


func reset_full_game_last_chance_progress() -> void:
	if not multiplayer.is_server():
		return
	full_game_last_chance_submitted_by_peer.clear()
	full_game_last_chance_hybrid_picks_by_peer.clear()
	full_game_last_chance_sealed = false
	full_game_last_chance_session_active = true
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		full_game_last_chance_submitted_by_peer[pid] = false
	_broadcast_full_game_last_chance_submissions()


func ensure_full_game_last_chance_progress_if_needed() -> void:
	if not multiplayer.is_server() or not full_game_last_chance_session_active or full_game_last_chance_sealed:
		return
	var changed: bool = false
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if not full_game_last_chance_submitted_by_peer.has(pid):
			full_game_last_chance_submitted_by_peer[pid] = false
			changed = true
	if changed:
		_broadcast_full_game_last_chance_submissions()


func is_full_game_last_chance_submitted(peer_id: int) -> bool:
	return bool(full_game_last_chance_submitted_by_peer.get(int(peer_id), false))


func get_full_game_last_chance_hybrid_picks_for_peer(peer_id: int) -> Array:
	var pid: int = int(peer_id)
	var arr: Variant = full_game_last_chance_hybrid_picks_by_peer.get(pid, null)
	if arr is Array and (arr as Array).size() == 2:
		return [int((arr as Array)[0]), int((arr as Array)[1])]
	return []


func _is_valid_last_chance_hybrid_pair(hybrid_a: int, hybrid_b: int) -> bool:
	var a: int = int(hybrid_a)
	var b: int = int(hybrid_b)
	if a == b or a <= 0 or b <= 0:
		return false
	if not players.has(a) or not players.has(b):
		return false
	return true


func get_full_game_last_chance_submitted_count() -> int:
	var count: int = 0
	for pid_v in players.keys():
		if is_full_game_last_chance_submitted(int(pid_v)):
			count += 1
	return count


func _all_full_game_last_chance_submitted() -> bool:
	if players.is_empty():
		return false
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if not bool(full_game_last_chance_submitted_by_peer.get(pid, false)):
			return false
	return true


## Four-player Last Chance: Humans win if both Human players each named exactly the two Hybrid players; otherwise Hybrids win.
func _last_chance_vote_results_in_humans_win() -> bool:
	if is_single_mission_like() or get_session_participant_count() != 4:
		return false
	var hybrid_peers: Array = []
	var human_peers: Array = []
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		var st: String = get_primary_state_for_peer(pid)
		if is_hybrid_primary_state(st):
			hybrid_peers.append(pid)
		else:
			human_peers.append(pid)
	human_peers.sort()
	hybrid_peers.sort()
	if human_peers.size() != 2 or hybrid_peers.size() != 2:
		return false
	var exp_lo: int = int(hybrid_peers[0])
	var exp_hi: int = int(hybrid_peers[1])
	for hp_v in human_peers:
		var hp: int = int(hp_v)
		var picks: Array = get_full_game_last_chance_hybrid_picks_for_peer(hp)
		if picks.size() != 2:
			return false
		if int(picks[0]) != exp_lo or int(picks[1]) != exp_hi:
			return false
	return true


func _try_finish_full_game_last_chance_if_complete() -> void:
	if not multiplayer.is_server():
		return
	if not full_game_last_chance_session_active or full_game_last_chance_sealed:
		return
	if not _all_full_game_last_chance_submitted():
		return
	full_game_last_chance_sealed = true
	full_game_last_chance_session_active = false
	reveal_primary_states_for_results()
	if _last_chance_vote_results_in_humans_win():
		load_game.rpc("res://humans_win_lobby.tscn")
	else:
		load_game.rpc("res://final_results_lobby.tscn")


func submit_full_game_last_chance_vote_for_peer(peer_id: int, hybrid_a: int, hybrid_b: int) -> void:
	if not multiplayer.is_server():
		return
	if not full_game_last_chance_session_active or full_game_last_chance_sealed:
		return
	var pid: int = int(peer_id)
	if not players.has(pid):
		return
	if not _is_valid_last_chance_hybrid_pair(hybrid_a, hybrid_b):
		return
	var a: int = int(hybrid_a)
	var b: int = int(hybrid_b)
	if a > b:
		var t: int = a
		a = b
		b = t
	full_game_last_chance_hybrid_picks_by_peer[pid] = [a, b]
	full_game_last_chance_submitted_by_peer[pid] = true
	_broadcast_full_game_last_chance_submissions()
	_try_finish_full_game_last_chance_if_complete()


func _player_display_name_for_order(peer_id: int) -> String:
	var info: Variant = players.get(peer_id, null)
	if info is Dictionary:
		var raw_name: String = str((info as Dictionary).get("name", "")).strip_edges()
		if not raw_name.is_empty():
			return raw_name
	return "Player %d" % peer_id


func get_lobby_player_display_name(peer_id: int) -> String:
	return _player_display_name_for_order(peer_id)


func get_lobby_player_skill_level(peer_id: int) -> String:
	var info: Variant = players.get(peer_id, null)
	if info is Dictionary:
		return normalize_lobby_skill_level(str((info as Dictionary).get("skill_level", "")))
	return LOBBY_SKILL_LEVEL_DEFAULT


func get_lobby_player_color(peer_id: int) -> Color:
	var info: Variant = players.get(peer_id, null)
	if info is Dictionary:
		var color_name: String = str((info as Dictionary).get("color", "Cyan"))
		return LOBBY_PLAYER_COLORS.get(color_name, Color(0.2, 0.6, 0.9))
	return Color(0.2, 0.6, 0.9)


## Full game 4 players: Suppressor / Blackmail / Cloak / Mysterious Device (repeatable).
## 5–6 players: base list only. 7–10: base plus Lab Test / Interrogation / Confide.
func get_after_mission_item_pool_for_player_count(player_count: int) -> PackedStringArray:
	if player_count == 4:
		return AFTER_MISSION_LOBBY_ITEMS_FOUR_PLAYER.duplicate()
	var pool := AFTER_MISSION_LOBBY_ITEMS_BASE.duplicate()
	if player_count >= 7:
		pool.append_array(AFTER_MISSION_LOBBY_ITEMS_SEVEN_PLUS)
	var filtered: PackedStringArray = []
	for item in pool:
		if item not in full_game_used_after_mission_items:
			filtered.append(item)
	return filtered


func full_game_uses_after_mission_lobby(rounds_completed: int = full_game_rounds_completed) -> bool:
	if is_single_mission_like():
		return false
	var n: int = get_session_participant_count()
	var r: int = int(rounds_completed)
	return n >= 4 and n <= 10 and r >= 1 and r <= 4


func get_after_mission_lobby_continue_scene_path() -> String:
	if get_session_participant_count() == 4:
		return "res://captain_chooses_lobby.tscn"
	return "res://full_game_lobby.tscn"


func _clear_after_mission_envelope_lobby_transient() -> void:
	after_mission_lobby_envelope_effective_by_peer.clear()
	after_mission_lobby_envelope_tie_peer_ids.clear()
	after_mission_lobby_envelope_winner_peer_id = 0


func _clear_after_mission_lab_test_transient() -> void:
	after_mission_lab_test_phase = 0
	after_mission_lab_test_first_peer_id = 0
	after_mission_lab_test_second_peer_id = 0
	after_mission_lab_test_reveal_message_local = ""


func _clear_after_mission_interrogation_transient() -> void:
	after_mission_interrogation_phase = 0
	after_mission_interrogation_first_peer_id = 0
	after_mission_interrogation_second_peer_id = 0
	after_mission_interrogation_option_a_peer_id = 0
	after_mission_interrogation_option_b_peer_id = 0
	after_mission_interrogation_reveal_message_local = ""


func _clear_after_mission_confide_transient() -> void:
	after_mission_confide_phase = 0
	after_mission_confide_first_peer_id = 0
	after_mission_confide_reveal_message_local = ""


func _clear_after_mission_suppressor_transient() -> void:
	after_mission_suppressor_phase = 0
	after_mission_suppressor_first_peer_id = 0


func _clear_after_mission_blackmail_transient() -> void:
	after_mission_blackmail_private_info_local = ""


## Called on every peer after `continue_to_after_mission_lobby` applies envelope + selected item.
func reset_after_mission_blackmail_for_current_lobby() -> void:
	_clear_after_mission_blackmail_transient()
	if is_single_mission_like():
		after_mission_blackmail_updated.emit()
		return
	if str(after_mission_lobby_selected_item).strip_edges() == "Blackmail" and after_mission_lobby_envelope_winner_peer_id != 0:
		full_game_blackmail_holder_peer_id = int(after_mission_lobby_envelope_winner_peer_id)
		full_game_blackmail_unused = true
	if multiplayer.is_server():
		_send_after_mission_blackmail_private_info_if_active()
	after_mission_blackmail_updated.emit()


func _blackmail_after_mission_private_message() -> String:
	return (
		"Blackmail: You may become Captain before a mission starts. "
		+ "You may only use this ability once."
	)


func _send_after_mission_blackmail_private_info_if_active() -> void:
	if not multiplayer.is_server():
		return
	if is_single_mission_like():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Blackmail":
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0 or not players.has(w):
		return
	var msg: String = _blackmail_after_mission_private_message()
	if w == 1:
		relay_after_mission_blackmail_private_info(msg)
	else:
		relay_after_mission_blackmail_private_info.rpc_id(w, msg)


## Server: captain resolved an envelope tie while the selected after-mission item is Blackmail — sync holder to clients.
func _try_activate_blackmail_after_envelope_winner_resolved() -> void:
	if not multiplayer.is_server() or is_single_mission_like():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Blackmail":
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0 or not players.has(w):
		return
	full_game_blackmail_holder_peer_id = w
	full_game_blackmail_unused = true
	_broadcast_full_game_blackmail_state()
	_send_after_mission_blackmail_private_info_if_active()


@rpc("any_peer", "reliable")
func relay_after_mission_blackmail_private_info(message: String) -> void:
	after_mission_blackmail_private_info_local = str(message)
	after_mission_blackmail_updated.emit()


@rpc("any_peer", "reliable")
func relay_full_game_blackmail_state(holder_peer_id: int, unused: bool) -> void:
	full_game_blackmail_holder_peer_id = int(holder_peer_id)
	full_game_blackmail_unused = bool(unused)
	full_game_blackmail_state_updated.emit()


func _broadcast_full_game_blackmail_state() -> void:
	if not multiplayer.is_server():
		return
	var h: int = full_game_blackmail_holder_peer_id
	var u: bool = full_game_blackmail_unused
	relay_full_game_blackmail_state(h, u)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_blackmail_state.rpc_id(pid, h, u)


func _sync_after_mission_blackmail_state_to_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var target: int = int(peer_id)
	var h: int = full_game_blackmail_holder_peer_id
	var u: bool = full_game_blackmail_unused
	if target == 1:
		relay_full_game_blackmail_state(h, u)
	else:
		relay_full_game_blackmail_state.rpc_id(target, h, u)
	if str(after_mission_lobby_selected_item).strip_edges() != "Blackmail":
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0 or int(target) != w:
		return
	var msg: String = _blackmail_after_mission_private_message()
	if target == 1:
		relay_after_mission_blackmail_private_info(msg)
	else:
		relay_after_mission_blackmail_private_info.rpc_id(target, msg)


func _apply_blackmail_take_captain_title_as_server(holder_peer_id: int) -> void:
	if not multiplayer.is_server() or is_single_mission_like():
		return
	if get_session_participant_count() < 4:
		return
	var h: int = int(holder_peer_id)
	if h == 0 or not players.has(h):
		return
	if int(full_game_blackmail_holder_peer_id) != h:
		return
	if not full_game_blackmail_unused:
		return
	captain_peer_id = h
	_append_full_game_captain_milestone(h)
	_broadcast_captain_assignment()
	full_game_blackmail_unused = false
	_broadcast_full_game_blackmail_state()


@rpc("any_peer", "reliable")
func request_blackmail_take_captain_title() -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	_apply_blackmail_take_captain_title_as_server(sender_id)


func server_submit_blackmail_take_captain_title_from_holder() -> void:
	if not multiplayer.is_server():
		return
	_apply_blackmail_take_captain_title_as_server(multiplayer.get_unique_id())


func _clear_after_mission_recount_transient() -> void:
	after_mission_recount_private_info_local = ""


## Called on every peer after `continue_to_after_mission_lobby` applies envelope + selected item.
func reset_after_mission_recount_for_current_lobby() -> void:
	_clear_after_mission_recount_transient()
	if is_single_mission_like():
		after_mission_recount_updated.emit()
		return
	if str(after_mission_lobby_selected_item).strip_edges() == "Recount" and after_mission_lobby_envelope_winner_peer_id != 0:
		_grant_full_game_recount_overturn_if_available(int(after_mission_lobby_envelope_winner_peer_id))
	if multiplayer.is_server():
		_send_after_mission_recount_private_info_if_active()
	after_mission_recount_updated.emit()


func full_game_recount_overturn_available_for_peer(peer_id: int) -> bool:
	if is_single_mission_like() or get_session_participant_count() < 5:
		return false
	if full_game_recount_overturn_used:
		return false
	if not full_game_recount_unused:
		return false
	var pid: int = int(peer_id)
	return pid != 0 and int(full_game_recount_holder_peer_id) == pid and players.has(pid)


func _grant_full_game_recount_overturn_if_available(holder_peer_id: int) -> void:
	if full_game_recount_overturn_used:
		return
	var h: int = int(holder_peer_id)
	if h == 0 or not players.has(h):
		return
	full_game_recount_holder_peer_id = h
	full_game_recount_unused = true
	if multiplayer.is_server():
		_broadcast_full_game_recount_state()


func _recount_after_mission_private_message() -> String:
	if full_game_recount_overturn_used:
		return "You have already used your one-time ability to overturn a successful vote."
	return "You gain a one-time ability to overturn a successful vote."


func _send_after_mission_recount_private_info_if_active() -> void:
	if not multiplayer.is_server():
		return
	if is_single_mission_like():
		return
	var w: int = int(full_game_recount_holder_peer_id)
	if w == 0 or not players.has(w):
		if str(after_mission_lobby_selected_item).strip_edges() != "Recount":
			return
		w = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0 or not players.has(w):
		return
	var item_active: bool = str(after_mission_lobby_selected_item).strip_edges() == "Recount"
	if not item_active and not full_game_recount_overturn_used:
		return
	var msg: String = _recount_after_mission_private_message()
	if w == 1:
		relay_after_mission_recount_private_info(msg)
	else:
		relay_after_mission_recount_private_info.rpc_id(w, msg)


func _try_activate_recount_after_envelope_winner_resolved() -> void:
	if not multiplayer.is_server() or is_single_mission_like():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Recount":
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0 or not players.has(w):
		return
	_grant_full_game_recount_overturn_if_available(w)
	_send_after_mission_recount_private_info_if_active()


@rpc("any_peer", "reliable")
func relay_after_mission_recount_private_info(message: String) -> void:
	after_mission_recount_private_info_local = str(message)
	after_mission_recount_updated.emit()


@rpc("any_peer", "reliable")
func relay_full_game_recount_state(holder_peer_id: int, unused: bool, overturn_used: bool = false) -> void:
	full_game_recount_holder_peer_id = int(holder_peer_id)
	full_game_recount_overturn_used = bool(overturn_used)
	full_game_recount_unused = bool(unused) and not full_game_recount_overturn_used
	full_game_recount_state_updated.emit()


func _broadcast_full_game_recount_state() -> void:
	if not multiplayer.is_server():
		return
	var h: int = full_game_recount_holder_peer_id
	var spent: bool = full_game_recount_overturn_used
	var u: bool = full_game_recount_unused and not spent
	relay_full_game_recount_state(h, u, spent)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_recount_state.rpc_id(pid, h, u, spent)


func _sync_after_mission_recount_state_to_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var target: int = int(peer_id)
	var h: int = full_game_recount_holder_peer_id
	var spent: bool = full_game_recount_overturn_used
	var u: bool = full_game_recount_unused and not spent
	if target == 1:
		relay_full_game_recount_state(h, u, spent)
	else:
		relay_full_game_recount_state.rpc_id(target, h, u, spent)
	var w: int = int(full_game_recount_holder_peer_id)
	if w == 0 or not players.has(w):
		if str(after_mission_lobby_selected_item).strip_edges() != "Recount":
			return
		w = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0 or int(target) != w:
		return
	var item_active: bool = str(after_mission_lobby_selected_item).strip_edges() == "Recount"
	if not item_active and not full_game_recount_overturn_used:
		return
	var msg: String = _recount_after_mission_private_message()
	if target == 1:
		relay_after_mission_recount_private_info(msg)
	else:
		relay_after_mission_recount_private_info.rpc_id(target, msg)


func _current_full_game_vote_passed_on_server() -> bool:
	var voting_peer_ids: Array = _get_full_game_voting_peer_ids()
	if voting_peer_ids.is_empty():
		return true
	var tally: Dictionary = _count_full_game_vote_tally()
	return int(tally.get("approve", 0)) > int(tally.get("reject", 0))


func mark_vote_results_consumed_for_mission_start() -> void:
	if not multiplayer.is_server():
		return
	full_game_vote_results_transitioned = false


func _apply_recount_overturn_vote_as_server(holder_peer_id: int) -> void:
	if not multiplayer.is_server() or is_single_mission_like():
		return
	if get_session_participant_count() < 5:
		return
	var h: int = int(holder_peer_id)
	if h == 0 or not players.has(h):
		return
	if int(full_game_recount_holder_peer_id) != h:
		return
	if full_game_recount_overturn_used or not full_game_recount_unused:
		return
	if not full_game_vote_results_transitioned:
		return
	if not _current_full_game_vote_passed_on_server():
		return
	# Consume immediately so a second request in the same frame cannot apply twice.
	full_game_recount_overturn_used = true
	full_game_recount_unused = false
	_broadcast_full_game_recount_state()
	_send_after_mission_recount_private_info_if_active()
	_set_full_game_consecutive_vote_failures(full_game_consecutive_vote_failures + 1)
	full_game_vote_results_transitioned = false
	if full_game_consecutive_vote_failures >= 5:
		_reveal_primary_states_for_final_results()
		load_game.rpc("res://final_results_lobby.tscn")
		return
	if get_session_participant_count() != 4:
		advance_full_game_captain_rotation()
	load_game.rpc("res://full_game_lobby.tscn")


@rpc("any_peer", "reliable")
func request_recount_overturn_vote() -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	_apply_recount_overturn_vote_as_server(sender_id)


func server_submit_recount_overturn_vote_from_holder() -> void:
	if not multiplayer.is_server():
		return
	_apply_recount_overturn_vote_as_server(multiplayer.get_unique_id())


## Called on every peer after `continue_to_after_mission_lobby` applies envelope + selected item.
func reset_after_mission_lab_test_for_current_lobby() -> void:
	_clear_after_mission_lab_test_transient()
	if str(after_mission_lobby_selected_item).strip_edges() == "Lab Test" and after_mission_lobby_envelope_winner_peer_id != 0:
		after_mission_lab_test_phase = 1
	after_mission_lab_test_updated.emit()


## Called on every peer after `continue_to_after_mission_lobby` applies envelope + selected item.
func reset_after_mission_interrogation_for_current_lobby() -> void:
	_clear_after_mission_interrogation_transient()
	if str(after_mission_lobby_selected_item).strip_edges() == "Interrogation" and after_mission_lobby_envelope_winner_peer_id != 0:
		after_mission_interrogation_phase = 1
	after_mission_interrogation_updated.emit()


## Called on every peer after `continue_to_after_mission_lobby` applies envelope + selected item.
func reset_after_mission_confide_for_current_lobby() -> void:
	_clear_after_mission_confide_transient()
	if str(after_mission_lobby_selected_item).strip_edges() == "Confide" and after_mission_lobby_envelope_winner_peer_id != 0:
		after_mission_confide_phase = 1
	after_mission_confide_updated.emit()


## Called on every peer after `continue_to_after_mission_lobby` applies envelope + selected item.
func reset_after_mission_suppressor_for_current_lobby() -> void:
	after_mission_suppressor_phase = 0
	after_mission_suppressor_first_peer_id = 0
	if str(after_mission_lobby_selected_item).strip_edges() == "Suppressor" and after_mission_lobby_envelope_winner_peer_id != 0:
		full_game_suppressor_first_pick_peer_id = 0
		after_mission_suppressor_phase = 1
	after_mission_suppressor_updated.emit()


## Called on every peer after `continue_to_after_mission_lobby` applies envelope + selected item.
func reset_after_mission_no_confidence_for_current_lobby() -> void:
	_clear_after_mission_no_confidence_transient()
	if is_single_mission_like():
		after_mission_no_confidence_updated.emit()
		return
	if str(after_mission_lobby_selected_item).strip_edges() == "No Confidence" and after_mission_lobby_envelope_winner_peer_id != 0:
		after_mission_no_confidence_phase = 1
	after_mission_no_confidence_updated.emit()


func _clear_after_mission_no_confidence_transient() -> void:
	after_mission_no_confidence_phase = 0
	after_mission_no_confidence_first_peer_id = 0


func _clear_after_mission_mysterious_device_transient() -> void:
	after_mission_mysterious_device_phase = 0
	after_mission_mysterious_device_first_peer_id = 0
	after_mission_mysterious_device_outcome_dir = -1
	after_mission_mysterious_device_private_info_local = ""


func _clear_after_mission_cloak_transient() -> void:
	after_mission_cloak_phase = 0
	after_mission_cloak_first_peer_id = 0
	after_mission_cloak_private_info_local = ""


func after_mission_no_confidence_chain_complete_for_captain() -> bool:
	if str(after_mission_lobby_selected_item).strip_edges() != "No Confidence":
		return true
	if after_mission_lobby_envelope_winner_peer_id == 0:
		return true
	return after_mission_no_confidence_phase >= 2


func _broadcast_after_mission_no_confidence_public_state() -> void:
	if not multiplayer.is_server():
		return
	var ph: int = after_mission_no_confidence_phase
	var f: int = after_mission_no_confidence_first_peer_id
	relay_after_mission_no_confidence_public_state(ph, f)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_after_mission_no_confidence_public_state.rpc_id(pid, ph, f)


@rpc("any_peer", "reliable")
func relay_after_mission_no_confidence_public_state(phase: int, first_peer_id: int) -> void:
	after_mission_no_confidence_phase = int(phase)
	after_mission_no_confidence_first_peer_id = int(first_peer_id)
	if int(phase) >= 2 and int(first_peer_id) != 0:
		full_game_no_confidence_first_pick_peer_id = int(first_peer_id)
	after_mission_no_confidence_updated.emit()


func _no_confidence_try_first_pick_as_server(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "No Confidence":
		return
	if after_mission_no_confidence_phase != 1:
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0:
		return
	var c: int = int(chosen_peer_id)
	if not _lab_test_is_valid_pick_target(c, w):
		return
	after_mission_no_confidence_first_peer_id = c
	after_mission_no_confidence_phase = 2
	full_game_no_confidence_first_pick_peer_id = c
	full_game_no_confidence_revealed_vote_choice = ""
	_broadcast_after_mission_no_confidence_public_state()
	_broadcast_full_game_no_confidence_state()


func server_submit_after_mission_no_confidence_first_pick_from_envelope_winner(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_unique_id() != after_mission_lobby_envelope_winner_peer_id:
		return
	_no_confidence_try_first_pick_as_server(int(chosen_peer_id))


@rpc("any_peer", "reliable")
func request_after_mission_no_confidence_first_pick(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	if sender_id != after_mission_lobby_envelope_winner_peer_id:
		return
	_no_confidence_try_first_pick_as_server(int(chosen_peer_id))


func _sync_after_mission_no_confidence_state_to_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "No Confidence":
		return
	var ph: int = after_mission_no_confidence_phase
	if ph == 0:
		return
	var f: int = after_mission_no_confidence_first_peer_id
	if int(peer_id) == 1:
		relay_after_mission_no_confidence_public_state(ph, f)
	else:
		relay_after_mission_no_confidence_public_state.rpc_id(int(peer_id), ph, f)


func _try_begin_after_mission_no_confidence_after_envelope_winner_resolved() -> void:
	if not multiplayer.is_server() or is_single_mission_like():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "No Confidence":
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0:
		return
	if after_mission_no_confidence_phase >= 1:
		return
	after_mission_no_confidence_phase = 1
	_broadcast_after_mission_no_confidence_public_state()


func _broadcast_full_game_no_confidence_state() -> void:
	if not multiplayer.is_server():
		return
	var fp: int = full_game_no_confidence_first_pick_peer_id
	var rev: String = str(full_game_no_confidence_revealed_vote_choice)
	relay_full_game_no_confidence_state(fp, rev)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_no_confidence_state.rpc_id(pid, fp, rev)


@rpc("any_peer", "reliable")
func relay_full_game_no_confidence_state(first_pick_peer_id: int, revealed_vote_choice: String) -> void:
	full_game_no_confidence_first_pick_peer_id = int(first_pick_peer_id)
	full_game_no_confidence_revealed_vote_choice = str(revealed_vote_choice)
	full_game_no_confidence_state_updated.emit()


func get_full_game_vote_choice_ui(choice: String) -> String:
	var c: String = str(choice).strip_edges()
	return "Reject" if c == "Reject" else "Accept"


func get_after_mission_item_overview_text(item_name: String) -> String:
	var key: String = str(item_name).strip_edges()
	if AFTER_MISSION_ITEM_OVERVIEW_TEXTS.has(key):
		return str(AFTER_MISSION_ITEM_OVERVIEW_TEXTS[key])
	return ""


func get_after_mission_selected_item_overview_text() -> String:
	var overview: String = get_after_mission_item_overview_text(after_mission_lobby_selected_item)
	if overview.is_empty():
		return ""
	var winner_id: int = int(after_mission_lobby_envelope_winner_peer_id)
	if winner_id == 0:
		return overview
	var winner_name: String = get_lobby_player_display_name(winner_id)
	return overview.replace("The Artifact Winner", winner_name).replace("Artifact Winner", winner_name)


func get_after_mission_no_confidence_overview_text() -> String:
	return get_after_mission_item_overview_text("No Confidence")


func get_full_game_no_confidence_first_vote_reveal_line() -> String:
	var fp: int = int(full_game_no_confidence_first_pick_peer_id)
	var rev: String = str(full_game_no_confidence_revealed_vote_choice).strip_edges()
	if fp == 0 or rev.is_empty():
		return ""
	var nm: String = get_lobby_player_display_name(fp)
	return "No Confidence — %s voted %s." % [nm, get_full_game_vote_choice_ui(rev)]


## Called on every peer after `continue_to_after_mission_lobby` applies envelope + selected item.
func reset_after_mission_mysterious_device_for_current_lobby() -> void:
	_clear_after_mission_mysterious_device_transient()
	if is_single_mission_like():
		after_mission_mysterious_device_updated.emit()
		return
	if str(after_mission_lobby_selected_item).strip_edges() == "Mysterious Device" and after_mission_lobby_envelope_winner_peer_id != 0:
		after_mission_mysterious_device_phase = 1
	after_mission_mysterious_device_updated.emit()
	if multiplayer.is_server():
		_send_after_mission_mysterious_device_private_info_if_active()


func _mysterious_device_after_mission_private_message() -> String:
	return (
		"Choose another player to receive an increase or decrease to their movement speed "
		+ "by 15% for the rest of the game."
	)


func _send_after_mission_mysterious_device_private_info_if_active() -> void:
	if not multiplayer.is_server():
		return
	if is_single_mission_like():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Mysterious Device":
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0 or not players.has(w):
		return
	var msg: String = _mysterious_device_after_mission_private_message()
	if w == 1:
		relay_after_mission_mysterious_device_private_info(msg)
	else:
		relay_after_mission_mysterious_device_private_info.rpc_id(w, msg)


@rpc("any_peer", "reliable")
func relay_after_mission_mysterious_device_private_info(message: String) -> void:
	after_mission_mysterious_device_private_info_local = str(message)
	after_mission_mysterious_device_updated.emit()


func get_full_game_mysterious_device_move_mult_for_peer(peer_id: int) -> float:
	var pid: int = int(peer_id)
	if not full_game_mysterious_device_move_mult_by_peer.has(pid):
		return 1.0
	return float(full_game_mysterious_device_move_mult_by_peer[pid])


func _relay_full_game_mysterious_device_move_mults_to_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var pids: Array = []
	var mults: Array = []
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		pids.append(pid)
		mults.append(get_full_game_mysterious_device_move_mult_for_peer(pid))
	if int(peer_id) == 1:
		relay_full_game_mysterious_device_move_mults(pids, mults)
	else:
		relay_full_game_mysterious_device_move_mults.rpc_id(int(peer_id), pids, mults)


func _broadcast_full_game_mysterious_device_move_mults() -> void:
	if not multiplayer.is_server():
		return
	var pids: Array = []
	var mults: Array = []
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		pids.append(pid)
		mults.append(get_full_game_mysterious_device_move_mult_for_peer(pid))
	relay_full_game_mysterious_device_move_mults(pids, mults)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_mysterious_device_move_mults.rpc_id(pid, pids, mults)


@rpc("any_peer", "reliable")
func relay_full_game_mysterious_device_move_mults(peer_ids: Array, mults_in: Array) -> void:
	full_game_mysterious_device_move_mult_by_peer.clear()
	var n: int = mini(peer_ids.size(), mults_in.size())
	for i in n:
		var k: int = int(peer_ids[i])
		full_game_mysterious_device_move_mult_by_peer[k] = float(mults_in[i])


func after_mission_mysterious_device_chain_complete_for_captain() -> bool:
	if str(after_mission_lobby_selected_item).strip_edges() != "Mysterious Device":
		return true
	if after_mission_lobby_envelope_winner_peer_id == 0:
		return true
	return after_mission_mysterious_device_phase >= 3


func _broadcast_after_mission_mysterious_device_public_state() -> void:
	if not multiplayer.is_server():
		return
	var ph: int = after_mission_mysterious_device_phase
	var f: int = after_mission_mysterious_device_first_peer_id
	var od: int = after_mission_mysterious_device_outcome_dir
	relay_after_mission_mysterious_device_public_state(ph, f, od)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_after_mission_mysterious_device_public_state.rpc_id(pid, ph, f, od)


@rpc("any_peer", "reliable")
func relay_after_mission_mysterious_device_public_state(phase: int, first_peer_id: int, outcome_dir: int) -> void:
	after_mission_mysterious_device_phase = int(phase)
	after_mission_mysterious_device_first_peer_id = int(first_peer_id)
	after_mission_mysterious_device_outcome_dir = int(outcome_dir)
	after_mission_mysterious_device_updated.emit()


func _mysterious_device_try_first_pick_as_server(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Mysterious Device":
		return
	if after_mission_mysterious_device_phase != 1:
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0:
		return
	var c: int = int(chosen_peer_id)
	if not _lab_test_is_valid_pick_target(c, w):
		return
	after_mission_mysterious_device_first_peer_id = c
	after_mission_mysterious_device_outcome_dir = -1
	after_mission_mysterious_device_phase = 2
	_broadcast_after_mission_mysterious_device_public_state()


func _mysterious_device_try_direction_as_server(is_increase: bool) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Mysterious Device":
		return
	if after_mission_mysterious_device_phase != 2:
		return
	var fp: int = int(after_mission_mysterious_device_first_peer_id)
	if fp == 0 or not players.has(fp):
		return
	var cur: float = get_full_game_mysterious_device_move_mult_for_peer(fp)
	var fac: float = MYSTERIOUS_DEVICE_SPEED_MULT_UP if is_increase else MYSTERIOUS_DEVICE_SPEED_MULT_DOWN
	full_game_mysterious_device_move_mult_by_peer[fp] = cur * fac
	after_mission_mysterious_device_outcome_dir = 1 if is_increase else 0
	after_mission_mysterious_device_phase = 3
	_broadcast_after_mission_mysterious_device_public_state()
	_broadcast_full_game_mysterious_device_move_mults()


func server_submit_after_mission_mysterious_device_first_pick_from_envelope_winner(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_unique_id() != after_mission_lobby_envelope_winner_peer_id:
		return
	_mysterious_device_try_first_pick_as_server(int(chosen_peer_id))


@rpc("any_peer", "reliable")
func request_after_mission_mysterious_device_first_pick(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	if sender_id != after_mission_lobby_envelope_winner_peer_id:
		return
	_mysterious_device_try_first_pick_as_server(int(chosen_peer_id))


func server_submit_after_mission_mysterious_device_direction_from_envelope_winner(is_increase: bool) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_unique_id() != after_mission_lobby_envelope_winner_peer_id:
		return
	_mysterious_device_try_direction_as_server(is_increase)


@rpc("any_peer", "reliable")
func request_after_mission_mysterious_device_direction(is_increase: bool) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	if sender_id != after_mission_lobby_envelope_winner_peer_id:
		return
	_mysterious_device_try_direction_as_server(is_increase)


func _sync_after_mission_mysterious_device_state_to_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Mysterious Device":
		return
	var ph: int = after_mission_mysterious_device_phase
	if ph == 0:
		return
	var f: int = after_mission_mysterious_device_first_peer_id
	var od: int = after_mission_mysterious_device_outcome_dir
	var target: int = int(peer_id)
	if target == 1:
		relay_after_mission_mysterious_device_public_state(ph, f, od)
	else:
		relay_after_mission_mysterious_device_public_state.rpc_id(target, ph, f, od)
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0 or int(target) != w:
		return
	var msg: String = _mysterious_device_after_mission_private_message()
	if target == 1:
		relay_after_mission_mysterious_device_private_info(msg)
	else:
		relay_after_mission_mysterious_device_private_info.rpc_id(target, msg)


func _try_begin_after_mission_mysterious_device_after_envelope_winner_resolved() -> void:
	if not multiplayer.is_server() or is_single_mission_like():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Mysterious Device":
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0:
		return
	if after_mission_mysterious_device_phase >= 1:
		return
	after_mission_mysterious_device_phase = 1
	_broadcast_after_mission_mysterious_device_public_state()
	_send_after_mission_mysterious_device_private_info_if_active()


## After-mission Cloak: envelope winner assigns First Pick; holder may use K once per assignment in missions.
func reset_after_mission_cloak_for_current_lobby() -> void:
	_clear_after_mission_cloak_transient()
	if is_single_mission_like():
		after_mission_cloak_updated.emit()
		return
	if str(after_mission_lobby_selected_item).strip_edges() == "Cloak" and after_mission_lobby_envelope_winner_peer_id != 0:
		full_game_cloak_first_pick_peer_id = 0
		full_game_cloak_reduce_strike_unused = false
		after_mission_cloak_phase = 1
	after_mission_cloak_updated.emit()
	if multiplayer.is_server():
		_send_after_mission_cloak_private_info_if_active()


func _cloak_after_mission_private_message() -> String:
	return "Choose another player to receive the Cloak."


func _send_after_mission_cloak_private_info_if_active() -> void:
	if not multiplayer.is_server():
		return
	if is_single_mission_like():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Cloak":
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0 or not players.has(w):
		return
	var msg: String = _cloak_after_mission_private_message()
	if w == 1:
		relay_after_mission_cloak_private_info(msg)
	else:
		relay_after_mission_cloak_private_info.rpc_id(w, msg)


@rpc("any_peer", "reliable")
func relay_after_mission_cloak_private_info(message: String) -> void:
	after_mission_cloak_private_info_local = str(message)
	after_mission_cloak_updated.emit()


func _broadcast_full_game_cloak_state() -> void:
	if not multiplayer.is_server():
		return
	var fp: int = int(full_game_cloak_first_pick_peer_id)
	var u: bool = bool(full_game_cloak_reduce_strike_unused)
	relay_full_game_cloak_state(fp, u)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_cloak_state.rpc_id(pid, fp, u)


@rpc("any_peer", "reliable")
func relay_full_game_cloak_state(first_pick_peer_id: int, reduce_strike_unused: bool) -> void:
	full_game_cloak_first_pick_peer_id = int(first_pick_peer_id)
	full_game_cloak_reduce_strike_unused = bool(reduce_strike_unused)


func mark_full_game_cloak_reduce_strike_used_as_server() -> void:
	if not multiplayer.is_server():
		return
	if not full_game_cloak_reduce_strike_unused:
		return
	full_game_cloak_reduce_strike_unused = false
	_broadcast_full_game_cloak_state()


func after_mission_cloak_chain_complete_for_captain() -> bool:
	if str(after_mission_lobby_selected_item).strip_edges() != "Cloak":
		return true
	if after_mission_lobby_envelope_winner_peer_id == 0:
		return true
	return after_mission_cloak_phase >= 2


func _broadcast_after_mission_cloak_public_state() -> void:
	if not multiplayer.is_server():
		return
	var ph: int = after_mission_cloak_phase
	var f: int = after_mission_cloak_first_peer_id
	relay_after_mission_cloak_public_state(ph, f)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_after_mission_cloak_public_state.rpc_id(pid, ph, f)


@rpc("any_peer", "reliable")
func relay_after_mission_cloak_public_state(phase: int, first_peer_id: int) -> void:
	after_mission_cloak_phase = int(phase)
	after_mission_cloak_first_peer_id = int(first_peer_id)
	if int(phase) >= 2 and int(first_peer_id) != 0:
		full_game_cloak_first_pick_peer_id = int(first_peer_id)
		full_game_cloak_reduce_strike_unused = true
	after_mission_cloak_updated.emit()


func _cloak_try_first_pick_as_server(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Cloak":
		return
	if after_mission_cloak_phase != 1:
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0:
		return
	var c: int = int(chosen_peer_id)
	if not _lab_test_is_valid_pick_target(c, w):
		return
	after_mission_cloak_first_peer_id = c
	after_mission_cloak_phase = 2
	_broadcast_after_mission_cloak_public_state()


func server_submit_after_mission_cloak_first_pick_from_envelope_winner(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_unique_id() != after_mission_lobby_envelope_winner_peer_id:
		return
	_cloak_try_first_pick_as_server(int(chosen_peer_id))


@rpc("any_peer", "reliable")
func request_after_mission_cloak_first_pick(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	if sender_id != after_mission_lobby_envelope_winner_peer_id:
		return
	_cloak_try_first_pick_as_server(int(chosen_peer_id))


func _sync_after_mission_cloak_state_to_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Cloak":
		return
	var ph: int = after_mission_cloak_phase
	if ph == 0:
		return
	var f: int = after_mission_cloak_first_peer_id
	var target: int = int(peer_id)
	if target == 1:
		relay_after_mission_cloak_public_state(ph, f)
	else:
		relay_after_mission_cloak_public_state.rpc_id(target, ph, f)
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0 or int(target) != w:
		return
	var msg: String = _cloak_after_mission_private_message()
	if target == 1:
		relay_after_mission_cloak_private_info(msg)
	else:
		relay_after_mission_cloak_private_info.rpc_id(target, msg)


func _try_begin_after_mission_cloak_after_envelope_winner_resolved() -> void:
	if not multiplayer.is_server() or is_single_mission_like():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Cloak":
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0:
		return
	if after_mission_cloak_phase >= 1:
		return
	after_mission_cloak_phase = 1
	_broadcast_after_mission_cloak_public_state()
	_send_after_mission_cloak_private_info_if_active()


func _lab_test_is_valid_pick_target(chosen_peer_id: int, picker_peer_id: int) -> bool:
	var c: int = int(chosen_peer_id)
	var p: int = int(picker_peer_id)
	if c == 0 or p == 0 or c == p:
		return false
	return players.has(c)


func _lab_test_build_reveal_line_for_subject(subject_peer_id: int) -> String:
	var nm: String = get_lobby_player_display_name(int(subject_peer_id))
	var st: String = get_primary_state_for_peer(int(subject_peer_id))
	var kind: String = "Hybrid" if is_hybrid_primary_state(st) else "Human"
	return "Lab result: %s is a %s." % [nm, kind]


func _broadcast_after_mission_lab_test_public_state() -> void:
	if not multiplayer.is_server():
		return
	var ph: int = after_mission_lab_test_phase
	var f: int = after_mission_lab_test_first_peer_id
	var s: int = after_mission_lab_test_second_peer_id
	relay_after_mission_lab_test_public_state(ph, f, s)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_after_mission_lab_test_public_state.rpc_id(pid, ph, f, s)


func _lab_test_try_first_pick_as_server(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Lab Test":
		return
	if after_mission_lab_test_phase != 1:
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0:
		return
	var c: int = int(chosen_peer_id)
	if not _lab_test_is_valid_pick_target(c, w):
		return
	after_mission_lab_test_first_peer_id = c
	after_mission_lab_test_phase = 2
	_broadcast_after_mission_lab_test_public_state()


func _lab_test_try_second_pick_as_server(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if after_mission_lab_test_phase != 2:
		return
	var p1: int = int(after_mission_lab_test_first_peer_id)
	if p1 == 0:
		return
	var c: int = int(chosen_peer_id)
	if not _lab_test_is_valid_pick_target(c, p1):
		return
	after_mission_lab_test_second_peer_id = c
	after_mission_lab_test_phase = 3
	_broadcast_after_mission_lab_test_public_state()
	var msg: String = _lab_test_build_reveal_line_for_subject(p1)
	var p2: int = int(c)
	if p2 != 0 and players.has(p2):
		if p2 == 1:
			relay_after_mission_lab_test_private_reveal(msg)
		else:
			relay_after_mission_lab_test_private_reveal.rpc_id(p2, msg)


func after_mission_lab_test_chain_complete_for_captain() -> bool:
	if str(after_mission_lobby_selected_item).strip_edges() != "Lab Test":
		return true
	if after_mission_lobby_envelope_winner_peer_id == 0:
		return true
	return after_mission_lab_test_phase >= 3


func _sync_after_mission_lab_test_state_to_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Lab Test":
		return
	var ph: int = after_mission_lab_test_phase
	var f: int = after_mission_lab_test_first_peer_id
	var s: int = after_mission_lab_test_second_peer_id
	if ph == 0:
		return
	if int(peer_id) == 1:
		relay_after_mission_lab_test_public_state(ph, f, s)
	else:
		relay_after_mission_lab_test_public_state.rpc_id(int(peer_id), ph, f, s)
	if ph >= 3 and int(peer_id) == int(s) and int(f) != 0:
		var msg: String = _lab_test_build_reveal_line_for_subject(int(f))
		if int(peer_id) == 1:
			relay_after_mission_lab_test_private_reveal(msg)
		else:
			relay_after_mission_lab_test_private_reveal.rpc_id(int(peer_id), msg)


func _interrogation_assign_two_distinct_options_excluding(first_peer_id: int) -> bool:
	after_mission_interrogation_option_a_peer_id = 0
	after_mission_interrogation_option_b_peer_id = 0
	var ordered: Array = get_full_game_ordered_peer_ids()
	var count: int = ordered.size()
	if count < 3:
		return false
	var index: int = -1
	for i in count:
		if int(ordered[i]) == int(first_peer_id):
			index = i
			break
	if index < 0:
		return false
	var prev_index: int = (index - 1 + count) % count
	var next_index: int = (index + 1) % count
	after_mission_interrogation_option_a_peer_id = int(ordered[prev_index])
	after_mission_interrogation_option_b_peer_id = int(ordered[next_index])
	return after_mission_interrogation_option_a_peer_id != after_mission_interrogation_option_b_peer_id


func _interrogation_build_reveal_line_for_subject(subject_peer_id: int) -> String:
	var nm: String = get_lobby_player_display_name(int(subject_peer_id))
	var st: String = get_primary_state_for_peer(int(subject_peer_id))
	var kind: String = "Hybrid" if is_hybrid_primary_state(st) else "Human"
	return "Interrogation result: %s is a %s." % [nm, kind]


func _broadcast_after_mission_interrogation_public_state() -> void:
	if not multiplayer.is_server():
		return
	var ph: int = after_mission_interrogation_phase
	var f: int = after_mission_interrogation_first_peer_id
	var s: int = after_mission_interrogation_second_peer_id
	var oa: int = after_mission_interrogation_option_a_peer_id
	var ob: int = after_mission_interrogation_option_b_peer_id
	relay_after_mission_interrogation_public_state(ph, f, s, oa, ob)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_after_mission_interrogation_public_state.rpc_id(pid, ph, f, s, oa, ob)


func _interrogation_try_first_pick_as_server(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Interrogation":
		return
	if after_mission_interrogation_phase != 1:
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0:
		return
	var c: int = int(chosen_peer_id)
	if not _lab_test_is_valid_pick_target(c, w):
		return
	if not _interrogation_assign_two_distinct_options_excluding(c):
		return
	after_mission_interrogation_first_peer_id = c
	after_mission_interrogation_phase = 2
	_broadcast_after_mission_interrogation_public_state()


func _interrogation_try_second_pick_as_server(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if after_mission_interrogation_phase != 2:
		return
	var p1: int = int(after_mission_interrogation_first_peer_id)
	if p1 == 0:
		return
	var c: int = int(chosen_peer_id)
	if c != after_mission_interrogation_option_a_peer_id and c != after_mission_interrogation_option_b_peer_id:
		return
	if not players.has(c):
		return
	after_mission_interrogation_second_peer_id = c
	after_mission_interrogation_phase = 3
	_broadcast_after_mission_interrogation_public_state()
	var msg: String = _interrogation_build_reveal_line_for_subject(c)
	if p1 == 1:
		relay_after_mission_interrogation_private_reveal(msg)
	else:
		relay_after_mission_interrogation_private_reveal.rpc_id(p1, msg)


func after_mission_interrogation_chain_complete_for_captain() -> bool:
	if str(after_mission_lobby_selected_item).strip_edges() != "Interrogation":
		return true
	if after_mission_lobby_envelope_winner_peer_id == 0:
		return true
	return after_mission_interrogation_phase >= 3


func _sync_after_mission_interrogation_state_to_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Interrogation":
		return
	var ph: int = after_mission_interrogation_phase
	if ph == 0:
		return
	var f: int = after_mission_interrogation_first_peer_id
	var s: int = after_mission_interrogation_second_peer_id
	var oa: int = after_mission_interrogation_option_a_peer_id
	var ob: int = after_mission_interrogation_option_b_peer_id
	if int(peer_id) == 1:
		relay_after_mission_interrogation_public_state(ph, f, s, oa, ob)
	else:
		relay_after_mission_interrogation_public_state.rpc_id(int(peer_id), ph, f, s, oa, ob)
	if ph >= 3 and int(peer_id) == int(f) and int(s) != 0:
		var msg: String = _interrogation_build_reveal_line_for_subject(int(s))
		if int(peer_id) == 1:
			relay_after_mission_interrogation_private_reveal(msg)
		else:
			relay_after_mission_interrogation_private_reveal.rpc_id(int(peer_id), msg)


func _confide_build_reveal_line_for_envelope_winner() -> String:
	var wid: int = int(after_mission_lobby_envelope_winner_peer_id)
	var nm: String = get_lobby_player_display_name(wid)
	var st: String = get_primary_state_for_peer(wid)
	var kind: String = "Hybrid" if is_hybrid_primary_state(st) else "Human"
	return "Confide: %s is a %s." % [nm, kind]


func _broadcast_after_mission_confide_public_state() -> void:
	if not multiplayer.is_server():
		return
	var ph: int = after_mission_confide_phase
	var f: int = after_mission_confide_first_peer_id
	relay_after_mission_confide_public_state(ph, f)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_after_mission_confide_public_state.rpc_id(pid, ph, f)


func _confide_try_first_pick_as_server(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Confide":
		return
	if after_mission_confide_phase != 1:
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0:
		return
	var c: int = int(chosen_peer_id)
	if not _lab_test_is_valid_pick_target(c, w):
		return
	after_mission_confide_first_peer_id = c
	after_mission_confide_phase = 2
	_broadcast_after_mission_confide_public_state()
	var msg: String = _confide_build_reveal_line_for_envelope_winner()
	if c == 1:
		relay_after_mission_confide_private_reveal(msg)
	else:
		relay_after_mission_confide_private_reveal.rpc_id(c, msg)


func after_mission_confide_chain_complete_for_captain() -> bool:
	if str(after_mission_lobby_selected_item).strip_edges() != "Confide":
		return true
	if after_mission_lobby_envelope_winner_peer_id == 0:
		return true
	return after_mission_confide_phase >= 2


func _sync_after_mission_confide_state_to_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Confide":
		return
	var ph: int = after_mission_confide_phase
	if ph == 0:
		return
	var f: int = after_mission_confide_first_peer_id
	if int(peer_id) == 1:
		relay_after_mission_confide_public_state(ph, f)
	else:
		relay_after_mission_confide_public_state.rpc_id(int(peer_id), ph, f)
	if ph >= 2 and int(peer_id) == int(f):
		var msg: String = _confide_build_reveal_line_for_envelope_winner()
		if int(peer_id) == 1:
			relay_after_mission_confide_private_reveal(msg)
		else:
			relay_after_mission_confide_private_reveal.rpc_id(int(peer_id), msg)


func _broadcast_after_mission_suppressor_public_state() -> void:
	if not multiplayer.is_server():
		return
	var ph: int = after_mission_suppressor_phase
	var f: int = after_mission_suppressor_first_peer_id
	relay_after_mission_suppressor_public_state(ph, f)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_after_mission_suppressor_public_state.rpc_id(pid, ph, f)


func _suppressor_try_first_pick_as_server(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Suppressor":
		return
	if after_mission_suppressor_phase != 1:
		return
	var w: int = int(after_mission_lobby_envelope_winner_peer_id)
	if w == 0:
		return
	var c: int = int(chosen_peer_id)
	if not _lab_test_is_valid_pick_target(c, w):
		return
	after_mission_suppressor_first_peer_id = c
	after_mission_suppressor_phase = 2
	_broadcast_after_mission_suppressor_public_state()


func after_mission_suppressor_chain_complete_for_captain() -> bool:
	if str(after_mission_lobby_selected_item).strip_edges() != "Suppressor":
		return true
	if after_mission_lobby_envelope_winner_peer_id == 0:
		return true
	return after_mission_suppressor_phase >= 2


func _sync_after_mission_suppressor_state_to_peer(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if str(after_mission_lobby_selected_item).strip_edges() != "Suppressor":
		return
	var ph: int = after_mission_suppressor_phase
	if ph == 0:
		return
	var f: int = after_mission_suppressor_first_peer_id
	if int(peer_id) == 1:
		relay_after_mission_suppressor_public_state(ph, f)
	else:
		relay_after_mission_suppressor_public_state.rpc_id(int(peer_id), ph, f)


func apply_after_mission_envelope_lobby_arrays(
	envelope_peer_ids: Array,
	envelope_counts: Array,
	tie_peer_ids_in: Variant,
	winner_peer_id_in: int
) -> void:
	_clear_after_mission_envelope_lobby_transient()
	var n: int = mini(envelope_peer_ids.size(), envelope_counts.size())
	for i in n:
		after_mission_lobby_envelope_effective_by_peer[int(envelope_peer_ids[i])] = int(envelope_counts[i])
	if tie_peer_ids_in is Array:
		for v in tie_peer_ids_in as Array:
			after_mission_lobby_envelope_tie_peer_ids.append(int(v))
	elif typeof(tie_peer_ids_in) == TYPE_PACKED_INT32_ARRAY or typeof(tie_peer_ids_in) == TYPE_PACKED_INT64_ARRAY:
		for v in tie_peer_ids_in:
			after_mission_lobby_envelope_tie_peer_ids.append(int(v))
	after_mission_lobby_envelope_winner_peer_id = int(winner_peer_id_in)
	after_mission_envelope_lobby_updated.emit()


func apply_after_mission_envelope_lobby_snapshot(effective_by_peer_in: Variant, tie_peer_ids_in: Variant, winner_peer_id_in: int) -> void:
	var pids: Array = []
	var cnts: Array = []
	if effective_by_peer_in is Dictionary:
		for k in (effective_by_peer_in as Dictionary).keys():
			pids.append(int(k))
			cnts.append(int((effective_by_peer_in as Dictionary)[k]))
	apply_after_mission_envelope_lobby_arrays(pids, cnts, tie_peer_ids_in, winner_peer_id_in)


func after_mission_envelope_tie_needs_captain_pick() -> bool:
	return after_mission_lobby_envelope_tie_peer_ids.size() > 1 and after_mission_lobby_envelope_winner_peer_id == 0


## End-of-mission summary / envelope tie-break only (not After Mission lobby event chains).
func after_mission_envelope_can_captain_continue() -> bool:
	if after_mission_lobby_envelope_effective_by_peer.is_empty():
		return true
	if after_mission_envelope_tie_needs_captain_pick():
		return false
	return after_mission_lobby_envelope_winner_peer_id != 0


const AFTER_MISSION_IDENTITY_VIEWER_CONTINUE_ITEMS: Array = [
	"Lab Test", "Interrogation", "Confide",
]


func after_mission_lobby_uses_identity_viewer_continue() -> bool:
	return str(after_mission_lobby_selected_item).strip_edges() in AFTER_MISSION_IDENTITY_VIEWER_CONTINUE_ITEMS


## Peer who may press Continue in the after-mission lobby (identity viewer or Captain).
func after_mission_lobby_continue_peer_id() -> int:
	var item: String = str(after_mission_lobby_selected_item).strip_edges()
	match item:
		"Lab Test":
			if after_mission_lobby_envelope_winner_peer_id != 0 and after_mission_lab_test_phase >= 3:
				return int(after_mission_lab_test_second_peer_id)
			return 0
		"Interrogation":
			if after_mission_lobby_envelope_winner_peer_id != 0 and after_mission_interrogation_phase >= 3:
				return int(after_mission_interrogation_first_peer_id)
			return 0
		"Confide":
			if after_mission_lobby_envelope_winner_peer_id != 0 and after_mission_confide_phase >= 2:
				return int(after_mission_confide_first_peer_id)
			return 0
	if not after_mission_envelope_can_captain_continue():
		return 0
	if captain_peer_id > 0 and is_captain_peer(int(captain_peer_id)):
		return int(captain_peer_id)
	return 0


## After Mission lobby: Continue requires envelope readiness plus random event flows when active.
func after_mission_lobby_captain_can_continue() -> bool:
	if not after_mission_envelope_can_captain_continue():
		return false
	if not after_mission_lab_test_chain_complete_for_captain():
		return false
	if not after_mission_interrogation_chain_complete_for_captain():
		return false
	if not after_mission_confide_chain_complete_for_captain():
		return false
	if not after_mission_suppressor_chain_complete_for_captain():
		return false
	if not after_mission_no_confidence_chain_complete_for_captain():
		return false
	if not after_mission_mysterious_device_chain_complete_for_captain():
		return false
	if not after_mission_cloak_chain_complete_for_captain():
		return false
	return true


func _submit_after_mission_envelope_winner_as_server(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if after_mission_lobby_envelope_tie_peer_ids.size() < 2:
		return
	var ok := false
	for v in after_mission_lobby_envelope_tie_peer_ids:
		if int(v) == int(chosen_peer_id):
			ok = true
			break
	if not ok:
		return
	after_mission_skip_envelope_recap = true
	after_mission_lobby_envelope_winner_peer_id = int(chosen_peer_id)
	_broadcast_after_mission_envelope_winner_pick()
	_try_activate_blackmail_after_envelope_winner_resolved()
	_try_activate_recount_after_envelope_winner_resolved()
	_try_begin_after_mission_no_confidence_after_envelope_winner_resolved()
	_try_begin_after_mission_mysterious_device_after_envelope_winner_resolved()
	_try_begin_after_mission_cloak_after_envelope_winner_resolved()


func _broadcast_after_mission_envelope_winner_pick() -> void:
	if not multiplayer.is_server():
		return
	var w: int = after_mission_lobby_envelope_winner_peer_id
	relay_after_mission_envelope_winner_pick(w)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_after_mission_envelope_winner_pick.rpc_id(pid, w)


@rpc("any_peer", "reliable")
func relay_after_mission_envelope_winner_pick(winner_peer_id: int) -> void:
	after_mission_lobby_envelope_winner_peer_id = int(winner_peer_id)
	after_mission_envelope_lobby_updated.emit()


@rpc("any_peer", "reliable")
func request_submit_after_mission_envelope_winner(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	if not is_captain_peer(sender_id):
		return
	_submit_after_mission_envelope_winner_as_server(int(chosen_peer_id))


## Listen-server captain (peer 1): call directly — `request_submit` RPC may not attribute a remote sender to the host.
func server_submit_after_mission_envelope_winner_from_local_captain(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if not is_captain_peer(multiplayer.get_unique_id()):
		return
	_submit_after_mission_envelope_winner_as_server(int(chosen_peer_id))


@rpc("any_peer", "reliable")
func request_after_mission_envelope_lobby_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	var pids: Array = []
	var cnts: Array = []
	for k in after_mission_lobby_envelope_effective_by_peer.keys():
		pids.append(int(k))
		cnts.append(int(after_mission_lobby_envelope_effective_by_peer[k]))
	relay_after_mission_envelope_lobby_state.rpc_id(
		requester,
		pids,
		cnts,
		after_mission_lobby_envelope_tie_peer_ids.duplicate(true),
		after_mission_lobby_envelope_winner_peer_id
	)
	_sync_after_mission_lab_test_state_to_peer(requester)
	_sync_after_mission_interrogation_state_to_peer(requester)
	_sync_after_mission_confide_state_to_peer(requester)
	_sync_after_mission_suppressor_state_to_peer(requester)
	_sync_after_mission_blackmail_state_to_peer(requester)
	_sync_after_mission_recount_state_to_peer(requester)
	_sync_after_mission_no_confidence_state_to_peer(requester)
	_sync_after_mission_mysterious_device_state_to_peer(requester)
	_sync_after_mission_cloak_state_to_peer(requester)


@rpc("any_peer", "reliable")
func relay_after_mission_envelope_lobby_state(
	envelope_peer_ids: Array,
	envelope_counts: Array,
	tie_peer_ids_in: Array,
	winner_peer_id_in: int
) -> void:
	apply_after_mission_envelope_lobby_arrays(envelope_peer_ids, envelope_counts, tie_peer_ids_in, winner_peer_id_in)


@rpc("any_peer", "reliable")
func relay_after_mission_lab_test_public_state(phase: int, first_id: int, second_id: int) -> void:
	after_mission_lab_test_phase = int(phase)
	after_mission_lab_test_first_peer_id = int(first_id)
	after_mission_lab_test_second_peer_id = int(second_id)
	if int(phase) < 3:
		after_mission_lab_test_reveal_message_local = ""
	after_mission_lab_test_updated.emit()


@rpc("any_peer", "reliable")
func relay_after_mission_lab_test_private_reveal(message: String) -> void:
	after_mission_lab_test_reveal_message_local = str(message)
	after_mission_lab_test_updated.emit()


## Listen-server: envelope winner is the host; `request_*` may not attribute a remote sender to the host.
func server_submit_after_mission_lab_test_first_pick_from_envelope_winner(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_unique_id() != after_mission_lobby_envelope_winner_peer_id:
		return
	_lab_test_try_first_pick_as_server(int(chosen_peer_id))


@rpc("any_peer", "reliable")
func request_after_mission_lab_test_first_pick(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	if sender_id != after_mission_lobby_envelope_winner_peer_id:
		return
	_lab_test_try_first_pick_as_server(int(chosen_peer_id))


func server_submit_after_mission_lab_test_second_pick_from_first_selected(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_unique_id() != after_mission_lab_test_first_peer_id:
		return
	_lab_test_try_second_pick_as_server(int(chosen_peer_id))


@rpc("any_peer", "reliable")
func request_after_mission_lab_test_second_pick(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	if sender_id != after_mission_lab_test_first_peer_id:
		return
	_lab_test_try_second_pick_as_server(int(chosen_peer_id))


@rpc("any_peer", "reliable")
func relay_after_mission_interrogation_public_state(
	phase: int,
	first_id: int,
	second_id: int,
	option_a_peer_id: int,
	option_b_peer_id: int
) -> void:
	after_mission_interrogation_phase = int(phase)
	after_mission_interrogation_first_peer_id = int(first_id)
	after_mission_interrogation_second_peer_id = int(second_id)
	after_mission_interrogation_option_a_peer_id = int(option_a_peer_id)
	after_mission_interrogation_option_b_peer_id = int(option_b_peer_id)
	if int(phase) < 3:
		after_mission_interrogation_reveal_message_local = ""
	after_mission_interrogation_updated.emit()


@rpc("any_peer", "reliable")
func relay_after_mission_interrogation_private_reveal(message: String) -> void:
	after_mission_interrogation_reveal_message_local = str(message)
	after_mission_interrogation_updated.emit()


func server_submit_after_mission_interrogation_first_pick_from_envelope_winner(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_unique_id() != after_mission_lobby_envelope_winner_peer_id:
		return
	_interrogation_try_first_pick_as_server(int(chosen_peer_id))


@rpc("any_peer", "reliable")
func request_after_mission_interrogation_first_pick(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	if sender_id != after_mission_lobby_envelope_winner_peer_id:
		return
	_interrogation_try_first_pick_as_server(int(chosen_peer_id))


func server_submit_after_mission_interrogation_second_pick_from_first_selected(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_unique_id() != after_mission_interrogation_first_peer_id:
		return
	_interrogation_try_second_pick_as_server(int(chosen_peer_id))


@rpc("any_peer", "reliable")
func request_after_mission_interrogation_second_pick(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	if sender_id != after_mission_interrogation_first_peer_id:
		return
	_interrogation_try_second_pick_as_server(int(chosen_peer_id))


@rpc("any_peer", "reliable")
func relay_after_mission_confide_public_state(phase: int, first_peer_id: int) -> void:
	after_mission_confide_phase = int(phase)
	after_mission_confide_first_peer_id = int(first_peer_id)
	if int(phase) < 2:
		after_mission_confide_reveal_message_local = ""
	after_mission_confide_updated.emit()


@rpc("any_peer", "reliable")
func relay_after_mission_confide_private_reveal(message: String) -> void:
	after_mission_confide_reveal_message_local = str(message)
	after_mission_confide_updated.emit()


func server_submit_after_mission_confide_first_pick_from_envelope_winner(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_unique_id() != after_mission_lobby_envelope_winner_peer_id:
		return
	_confide_try_first_pick_as_server(int(chosen_peer_id))


@rpc("any_peer", "reliable")
func request_after_mission_confide_first_pick(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	if sender_id != after_mission_lobby_envelope_winner_peer_id:
		return
	_confide_try_first_pick_as_server(int(chosen_peer_id))


@rpc("any_peer", "reliable")
func relay_after_mission_suppressor_public_state(phase: int, first_peer_id: int) -> void:
	after_mission_suppressor_phase = int(phase)
	after_mission_suppressor_first_peer_id = int(first_peer_id)
	if int(phase) >= 2 and int(first_peer_id) != 0:
		full_game_suppressor_first_pick_peer_id = int(first_peer_id)
	after_mission_suppressor_updated.emit()


func server_submit_after_mission_suppressor_first_pick_from_envelope_winner(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_unique_id() != after_mission_lobby_envelope_winner_peer_id:
		return
	_suppressor_try_first_pick_as_server(int(chosen_peer_id))


@rpc("any_peer", "reliable")
func request_after_mission_suppressor_first_pick(chosen_peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	if sender_id != after_mission_lobby_envelope_winner_peer_id:
		return
	_suppressor_try_first_pick_as_server(int(chosen_peer_id))


@rpc("call_local", "reliable")
func rpc_finalize_after_mission_envelope_lobby(last_mission_envelope_winner_peer_id: int) -> void:
	full_game_last_mission_envelope_winner_peer_id = int(last_mission_envelope_winner_peer_id)
	after_mission_skip_envelope_recap = false
	_clear_after_mission_envelope_lobby_transient()
	_clear_after_mission_lab_test_transient()
	_clear_after_mission_interrogation_transient()
	_clear_after_mission_confide_transient()
	_clear_after_mission_suppressor_transient()
	_clear_after_mission_blackmail_transient()
	_clear_after_mission_recount_transient()
	_clear_after_mission_no_confidence_transient()
	_clear_after_mission_mysterious_device_transient()
	_clear_after_mission_cloak_transient()


func can_captain_reorder_full_game_player_order() -> bool:
	return (
		is_full_game_mode()
		and full_game_rounds_completed == 0
		and full_game_consecutive_vote_failures < 1
	)


func reorder_full_game_player_order(from_index: int, to_index: int) -> void:
	if not multiplayer.is_server():
		return
	if not can_captain_reorder_full_game_player_order():
		return
	var ordered: Array = get_full_game_ordered_peer_ids()
	var count: int = ordered.size()
	if count < 2:
		return
	var from_idx: int = int(from_index)
	var to_idx: int = int(to_index)
	if from_idx < 0 or from_idx >= count or to_idx < 0 or to_idx >= count:
		return
	if from_idx == to_idx:
		return
	var moved_peer: int = int(ordered[from_idx])
	ordered.remove_at(from_idx)
	ordered.insert(to_idx, moved_peer)
	full_game_player_order.clear()
	for pid_v in ordered:
		full_game_player_order.append(int(pid_v))
	_broadcast_full_game_player_order()


@rpc("any_peer", "reliable")
func request_reorder_full_game_player_order(from_index: int, to_index: int) -> void:
	if not multiplayer.is_server():
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if sender != captain_peer_id:
		return
	reorder_full_game_player_order(int(from_index), int(to_index))


func get_full_game_ordered_peer_ids() -> Array:
	var ordered: Array = []
	for pid_v in full_game_player_order:
		var pid: int = int(pid_v)
		if is_session_participant(pid):
			ordered.append(pid)
	var missing: Array = []
	for pid_v in get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		if not ordered.has(pid):
			missing.append(pid)
	missing.sort_custom(func(a, b):
		var name_a: String = _player_display_name_for_order(int(a)).to_lower()
		var name_b: String = _player_display_name_for_order(int(b)).to_lower()
		if name_a == name_b:
			return int(a) < int(b)
		return name_a < name_b
	)
	for pid in missing:
		ordered.append(int(pid))
	return ordered


func _broadcast_full_game_player_order() -> void:
	if not multiplayer.is_server():
		return
	relay_full_game_player_order(full_game_player_order.duplicate())
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_player_order.rpc_id(pid, full_game_player_order.duplicate())


func _broadcast_captain_assignment() -> void:
	if not multiplayer.is_server():
		return
	relay_captain_assignment(captain_peer_id)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_captain_assignment.rpc_id(pid, captain_peer_id)


func _broadcast_briefcase_carrier() -> void:
	if not multiplayer.is_server():
		return
	relay_briefcase_carrier(briefcase_carrier_peer_id)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_briefcase_carrier.rpc_id(pid, briefcase_carrier_peer_id)


func _full_game_mission_states_snapshot_for_network() -> Array:
	var out: Array = []
	for pid_v in full_game_mission_states_by_peer.keys():
		var pid: int = int(pid_v)
		out.append({
			"peer_id": pid,
			"mission_state": get_full_game_mission_state_for_peer(pid)
		})
	out.sort_custom(func(a, b): return int(a["peer_id"]) < int(b["peer_id"]))
	return out


func _broadcast_full_game_mission_states() -> void:
	if not multiplayer.is_server():
		return
	var snap: Array = _full_game_mission_states_snapshot_for_network()
	relay_full_game_mission_states(snap)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_mission_states.rpc_id(pid, snap)


func _full_game_vote_submissions_snapshot_for_network() -> Array:
	var out: Array = []
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		out.append({
			"peer_id": pid,
			"vote_choice": get_full_game_vote_choice(pid),
			"submitted": is_full_game_vote_submitted(pid)
		})
	out.sort_custom(func(a, b): return int(a["peer_id"]) < int(b["peer_id"]))
	return out


func _broadcast_full_game_vote_submissions() -> void:
	if not multiplayer.is_server():
		return
	var snap: Array = _full_game_vote_submissions_snapshot_for_network()
	relay_full_game_vote_submissions(snap)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_vote_submissions.rpc_id(pid, snap)


func _broadcast_full_game_vote_disabled() -> void:
	if not multiplayer.is_server():
		return
	var snap: Array = full_game_vote_disabled_peer_ids.duplicate()
	relay_full_game_vote_disabled(snap)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_vote_disabled.rpc_id(pid, snap)


@rpc("any_peer", "reliable")
func relay_full_game_player_order(peer_ids: Array) -> void:
	full_game_player_order.clear()
	for pid_v in peer_ids:
		full_game_player_order.append(int(pid_v))
	full_game_player_order_updated.emit()


@rpc("any_peer", "reliable")
func request_full_game_player_order_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_full_game_player_order.rpc_id(requester, full_game_player_order.duplicate())


@rpc("any_peer", "reliable")
func relay_captain_assignment(peer_id: int) -> void:
	captain_peer_id = int(peer_id)
	captain_assignment_updated.emit()


@rpc("any_peer", "reliable")
func request_captain_assignment_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_captain_assignment.rpc_id(requester, captain_peer_id)


@rpc("any_peer", "reliable")
func relay_briefcase_carrier(peer_id: int) -> void:
	briefcase_carrier_peer_id = int(peer_id)
	briefcase_carrier_updated.emit()


func _broadcast_full_game_suppressed_player() -> void:
	if not multiplayer.is_server():
		return
	relay_full_game_suppressed_player(full_game_suppressed_peer_id)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_suppressed_player.rpc_id(pid, full_game_suppressed_peer_id)


@rpc("any_peer", "reliable")
func relay_full_game_suppressed_player(peer_id: int) -> void:
	full_game_suppressed_peer_id = int(peer_id)
	full_game_suppressed_player_updated.emit()


@rpc("any_peer", "reliable")
func request_briefcase_carrier_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_briefcase_carrier.rpc_id(requester, briefcase_carrier_peer_id)


@rpc("any_peer", "reliable")
func request_full_game_suppressed_player_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_full_game_suppressed_player.rpc_id(requester, full_game_suppressed_peer_id)


@rpc("any_peer", "reliable")
func relay_full_game_mission_states(entries: Array) -> void:
	full_game_mission_states_by_peer.clear()
	for e in entries:
		if e is Dictionary and e.has("peer_id") and e.has("mission_state"):
			var pid: int = int(e["peer_id"])
			_set_full_game_mission_state_for_peer(pid, str(e["mission_state"]))
	full_game_mission_states_updated.emit()


@rpc("any_peer", "reliable")
func request_full_game_mission_states_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_full_game_mission_states.rpc_id(requester, _full_game_mission_states_snapshot_for_network())


@rpc("any_peer", "reliable")
func relay_full_game_vote_submissions(entries: Array) -> void:
	full_game_vote_choice_by_peer.clear()
	full_game_vote_submitted_by_peer.clear()
	for e in entries:
		if e is Dictionary and e.has("peer_id"):
			var pid: int = int(e["peer_id"])
			full_game_vote_choice_by_peer[pid] = "Reject" if str(e.get("vote_choice", "Approve")) == "Reject" else "Approve"
			full_game_vote_submitted_by_peer[pid] = bool(e.get("submitted", false))
	full_game_vote_submissions_updated.emit()


@rpc("any_peer", "reliable")
func relay_full_game_vote_disabled(disabled_peer_ids: Array) -> void:
	full_game_vote_disabled_peer_ids.clear()
	for pid_v in disabled_peer_ids:
		full_game_vote_disabled_peer_ids.append(int(pid_v))
	full_game_vote_disabled_updated.emit()


@rpc("any_peer", "reliable")
func request_full_game_vote_disabled_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_full_game_vote_disabled.rpc_id(requester, full_game_vote_disabled_peer_ids.duplicate())


@rpc("any_peer", "reliable")
func request_full_game_vote_submissions_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_full_game_vote_submissions.rpc_id(requester, _full_game_vote_submissions_snapshot_for_network())
	relay_full_game_no_confidence_state.rpc_id(
		requester, full_game_no_confidence_first_pick_peer_id, full_game_no_confidence_revealed_vote_choice
	)


func _full_game_last_chance_snapshot_for_network() -> Array:
	var out: Array = []
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		var picks: Array = get_full_game_last_chance_hybrid_picks_for_peer(pid)
		var ha: int = 0
		var hb: int = 0
		if picks.size() >= 2:
			ha = int(picks[0])
			hb = int(picks[1])
		out.append({"peer_id": pid, "submitted": is_full_game_last_chance_submitted(pid), "hybrid_pick_a": ha, "hybrid_pick_b": hb})
	out.sort_custom(func(a, b): return int(a["peer_id"]) < int(b["peer_id"]))
	return out


func _broadcast_full_game_last_chance_submissions() -> void:
	if not multiplayer.is_server():
		return
	var snap: Array = _full_game_last_chance_snapshot_for_network()
	relay_full_game_last_chance_submissions(snap)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_full_game_last_chance_submissions.rpc_id(pid, snap)


@rpc("any_peer", "reliable")
func relay_full_game_last_chance_submissions(entries: Array) -> void:
	full_game_last_chance_submitted_by_peer.clear()
	full_game_last_chance_hybrid_picks_by_peer.clear()
	for e in entries:
		if e is Dictionary and e.has("peer_id"):
			var pid: int = int(e["peer_id"])
			full_game_last_chance_submitted_by_peer[pid] = bool(e.get("submitted", false))
			var ha: int = int(e.get("hybrid_pick_a", 0))
			var hb: int = int(e.get("hybrid_pick_b", 0))
			if ha != 0 and hb != 0:
				var a: int = ha
				var b: int = hb
				if a > b:
					var t: int = a
					a = b
					b = t
				full_game_last_chance_hybrid_picks_by_peer[pid] = [a, b]
	full_game_last_chance_submissions_updated.emit()


@rpc("any_peer", "reliable")
func request_full_game_last_chance_submissions_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_full_game_last_chance_submissions.rpc_id(requester, _full_game_last_chance_snapshot_for_network())


@rpc("any_peer", "reliable")
func request_submit_full_game_last_chance_vote(hybrid_a: int, hybrid_b: int) -> void:
	if not multiplayer.is_server():
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if sender == 0:
		return
	submit_full_game_last_chance_vote_for_peer(sender, hybrid_a, hybrid_b)


func _send_primary_state_to_peer(peer_id: int) -> void:
	if is_party_host_peer(peer_id):
		return
	var state_name: String = get_primary_state_for_peer(peer_id)
	if peer_id == 1:
		relay_primary_state(state_name)
		return
	relay_primary_state.rpc_id(peer_id, state_name)


@rpc("any_peer", "reliable")
func relay_primary_state(state_name: String) -> void:
	var incoming: String = str(state_name).strip_edges()
	local_primary_state = incoming if _is_valid_primary_state(incoming) else PRIMARY_STATE_HUMAN
	primary_state_updated.emit(local_primary_state)


@rpc("any_peer", "reliable")
func relay_hybrid_team_roster(lines: PackedStringArray) -> void:
	hybrid_team_roster_lines_local.clear()
	for line in lines:
		hybrid_team_roster_lines_local.append(str(line))
	hybrid_team_roster_updated.emit()


@rpc("any_peer", "reliable")
func relay_other_hybrid_roster(lines: PackedStringArray) -> void:
	_apply_local_other_hybrid_roster(Array(lines))


@rpc("any_peer", "reliable")
func request_primary_state_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	_send_primary_state_to_peer(requester)
	_send_hybrid_team_roster_to_peer(requester)


@rpc("any_peer", "reliable")
func request_hybrid_team_roster_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	_send_hybrid_team_roster_to_peer(requester)


@rpc("any_peer", "reliable")
func relay_party_lobby_mode(enabled: bool) -> void:
	party_lobby_mode = enabled
	if enabled and multiplayer.multiplayer_peer != null and not multiplayer.is_server():
		MusicManager.stop_all()
	if not enabled:
		party_first_client_peer_id = 0
	lobby_players_updated.emit()


@rpc("any_peer", "reliable")
func relay_party_first_client_peer_id(peer_id: int) -> void:
	party_first_client_peer_id = int(peer_id)
	lobby_players_updated.emit()


@rpc("any_peer", "reliable")
func relay_game_mode(mode_id: int) -> void:
	game_mode = clampi(int(mode_id), GAME_MODE_FULL_GAME, GAME_MODE_COOP)
	game_mode_updated.emit(game_mode)


@rpc("any_peer", "reliable")
func relay_coop_session_state(snapshot: Dictionary) -> void:
	coop_level = maxi(1, int(snapshot.get("level", 1)))
	coop_artifact_counts_by_peer.clear()
	var artifacts_v: Variant = snapshot.get("artifacts", {})
	if artifacts_v is Dictionary:
		for pid_v in (artifacts_v as Dictionary).keys():
			coop_artifact_counts_by_peer[int(pid_v)] = int((artifacts_v as Dictionary)[pid_v])
	coop_guard_bonus_seed = int(snapshot.get("seed", 0))
	coop_session_quell_charges = clampi(int(snapshot.get("quell", 0)), 0, get_coop_quell_max_charges())
	coop_mission_quell_charges = clampi(int(snapshot.get("mission_quell", 0)), 0, get_coop_quell_max_charges())
	_apply_coop_peer_int_dict_snapshot(coop_pending_bombs_by_peer, snapshot.get("pending_bombs", {}))
	_apply_coop_peer_int_dict_snapshot(coop_pending_extra_hits_by_peer, snapshot.get("pending_extra_hits", {}))
	_apply_coop_peer_int_dict_snapshot(coop_mission_bombs_by_peer, snapshot.get("mission_bombs", {}))
	_apply_coop_peer_int_dict_snapshot(coop_mission_extra_hits_by_peer, snapshot.get("mission_extra_hits", {}))
	coop_fail_count = clampi(int(snapshot.get("fail_count", 0)), 0, COOP_FAIL_COUNT_MAX)
	coop_victory_points_to_win = normalize_coop_victory_points_to_win(
		int(snapshot.get("victory_points_to_win", COOP_VICTORY_POINTS_TO_WIN_DEFAULT))
	)
	_apply_coop_peer_int_dict_snapshot(
		coop_victory_points_by_peer, snapshot.get("victory_points", {})
	)
	coop_session_updated.emit()


func _coop_peer_int_dict_snapshot(src: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for pid_v in src.keys():
		out[int(pid_v)] = int(src[pid_v])
	return out


func _apply_coop_peer_int_dict_snapshot(target: Dictionary, src_v: Variant) -> void:
	target.clear()
	if src_v is Dictionary:
		for pid_v in (src_v as Dictionary).keys():
			target[int(pid_v)] = int((src_v as Dictionary)[pid_v])


func _coop_session_snapshot_for_network() -> Dictionary:
	var artifacts: Dictionary = {}
	for pid_v in coop_artifact_counts_by_peer.keys():
		artifacts[int(pid_v)] = int(coop_artifact_counts_by_peer[pid_v])
	return {
		"level": coop_level,
		"artifacts": artifacts,
		"seed": coop_guard_bonus_seed,
		"quell": coop_session_quell_charges,
		"mission_quell": coop_mission_quell_charges,
		"pending_bombs": _coop_peer_int_dict_snapshot(coop_pending_bombs_by_peer),
		"pending_extra_hits": _coop_peer_int_dict_snapshot(coop_pending_extra_hits_by_peer),
		"mission_bombs": _coop_peer_int_dict_snapshot(coop_mission_bombs_by_peer),
		"mission_extra_hits": _coop_peer_int_dict_snapshot(coop_mission_extra_hits_by_peer),
		"fail_count": coop_fail_count,
		"victory_points_to_win": coop_victory_points_to_win,
		"victory_points": _coop_peer_int_dict_snapshot(coop_victory_points_by_peer),
	}


@rpc("any_peer", "reliable")
func request_coop_session_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester: int = multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_coop_session_state.rpc_id(requester, _coop_session_snapshot_for_network())


func _broadcast_coop_session_state() -> void:
	if not multiplayer.is_server():
		return
	_clamp_coop_quell_to_participant_cap()
	var snap: Dictionary = _coop_session_snapshot_for_network()
	relay_coop_session_state(snap)
	for pid_v in players.keys():
		var pid: int = int(pid_v)
		if pid == 1:
			continue
		relay_coop_session_state.rpc_id(pid, snap)


@rpc("any_peer", "reliable")
func relay_single_mission_mode(enabled: bool) -> void:
	relay_game_mode(GAME_MODE_SINGLE_MISSION if enabled else GAME_MODE_FULL_GAME)


@rpc("any_peer", "reliable")
func request_game_mode_snapshot(for_peer_id: int = 0) -> void:
	if not multiplayer.is_server():
		return
	var requester: int = _resolve_rpc_peer_id(for_peer_id)
	if requester == 0:
		return
	relay_game_mode.rpc_id(requester, game_mode)
	relay_coop_session_state.rpc_id(requester, _coop_session_snapshot_for_network())
	relay_party_lobby_mode.rpc_id(requester, party_lobby_mode)
	relay_party_first_client_peer_id.rpc_id(requester, party_first_client_peer_id)


@rpc("any_peer", "reliable")
func relay_selected_mission(mission_id: int) -> void:
	selected_mission = clampi(mission_id, 1, 4)
	mission_selection_updated.emit(selected_mission)


@rpc("any_peer", "reliable")
func request_selected_mission_snapshot(for_peer_id: int = 0) -> void:
	if not multiplayer.is_server():
		return
	var requester: int = _resolve_rpc_peer_id(for_peer_id)
	if requester == 0:
		return
	relay_selected_mission.rpc_id(requester, selected_mission)


func normalize_coop_starting_level(level: int) -> int:
	return clampi(int(level), COOP_STARTING_LEVEL_MIN, COOP_STARTING_LEVEL_MAX)


func set_coop_starting_level(level: int) -> void:
	if not multiplayer.is_server():
		return
	var clamped: int = normalize_coop_starting_level(level)
	if coop_starting_level == clamped:
		return
	coop_starting_level = clamped
	coop_starting_level_updated.emit(coop_starting_level)
	relay_coop_starting_level.rpc(coop_starting_level)


@rpc("any_peer", "reliable")
func relay_coop_starting_level(level: int) -> void:
	coop_starting_level = normalize_coop_starting_level(level)
	coop_starting_level_updated.emit(coop_starting_level)


@rpc("any_peer", "reliable")
func request_coop_starting_level_snapshot(for_peer_id: int = 0) -> void:
	if not multiplayer.is_server():
		return
	var requester: int = for_peer_id if for_peer_id != 0 else multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_coop_starting_level.rpc_id(requester, coop_starting_level)


func normalize_coop_victory_points_to_win(points: int) -> int:
	match clampi(int(points), 3, 5):
		3, 4, 5:
			return clampi(int(points), 3, 5)
		_:
			return COOP_VICTORY_POINTS_TO_WIN_DEFAULT


func set_coop_victory_points_to_win(points: int) -> void:
	if not multiplayer.is_server():
		return
	var clamped: int = normalize_coop_victory_points_to_win(points)
	if coop_victory_points_to_win == clamped:
		return
	coop_victory_points_to_win = clamped
	coop_victory_points_to_win_updated.emit(coop_victory_points_to_win)
	relay_coop_victory_points_to_win.rpc(coop_victory_points_to_win)


@rpc("any_peer", "reliable")
func relay_coop_victory_points_to_win(points: int) -> void:
	coop_victory_points_to_win = normalize_coop_victory_points_to_win(points)
	coop_victory_points_to_win_updated.emit(coop_victory_points_to_win)


@rpc("any_peer", "reliable")
func request_coop_victory_points_to_win_snapshot(for_peer_id: int = 0) -> void:
	if not multiplayer.is_server():
		return
	var requester: int = for_peer_id if for_peer_id != 0 else multiplayer.get_remote_sender_id()
	if requester == 0:
		return
	relay_coop_victory_points_to_win.rpc_id(requester, coop_victory_points_to_win)


func normalize_lobby_difficulty(difficulty_name: String) -> String:
	var d: String = str(difficulty_name).strip_edges()
	if d in LOBBY_DIFFICULTY_OPTIONS:
		return d
	return LOBBY_DIFFICULTY_DEFAULT


func normalize_lobby_skill_level(skill_name: String) -> String:
	var s: String = str(skill_name).strip_edges()
	if s in LOBBY_SKILL_LEVEL_OPTIONS:
		return s
	return LOBBY_SKILL_LEVEL_DEFAULT


func normalize_control_scheme(scheme_name: String) -> String:
	var s: String = str(scheme_name).strip_edges().to_lower()
	if s == CONTROL_SCHEME_MOBILE or s == "joystick":
		return CONTROL_SCHEME_MOBILE
	return CONTROL_SCHEME_KEYBOARD


func get_control_scheme_for_peer(peer_id: int) -> String:
	if multiplayer.multiplayer_peer != null and int(peer_id) == multiplayer.get_unique_id():
		return normalize_control_scheme(str(player_info.get("control_scheme", "")))
	if players.has(peer_id) and players[peer_id] is Dictionary:
		return normalize_control_scheme(str((players[peer_id] as Dictionary).get("control_scheme", "")))
	return CONTROL_SCHEME_DEFAULT


func get_local_control_scheme() -> String:
	return normalize_control_scheme(str(player_info.get("control_scheme", "")))


func sync_local_control_scheme_to_players() -> void:
	var scheme := get_local_control_scheme()
	player_info["control_scheme"] = scheme
	if multiplayer.multiplayer_peer == null:
		return
	var pid: int = multiplayer.get_unique_id()
	if players.has(pid) and players[pid] is Dictionary:
		(players[pid] as Dictionary)["control_scheme"] = scheme


func control_scheme_display_name(scheme: String) -> String:
	if normalize_control_scheme(scheme) == CONTROL_SCHEME_MOBILE:
		return "Mobile"
	return "Keyboard"


func get_elimination_strike_threshold_for_skill_level(skill_name: String) -> int:
	match normalize_lobby_skill_level(skill_name):
		"Grandma":
			return 8
		"Beginner":
			return 5
		"Average":
			return 3
		"Skilled":
			return 2
		_:
			return 3


func set_lobby_difficulty(difficulty_name: String) -> void:
	if not multiplayer.is_server():
		return
	var normalized: String = normalize_lobby_difficulty(difficulty_name)
	if lobby_difficulty == normalized:
		return
	lobby_difficulty = normalized
	lobby_difficulty_updated.emit(lobby_difficulty)
	relay_lobby_difficulty.rpc(lobby_difficulty)


@rpc("any_peer", "reliable")
func relay_lobby_difficulty(difficulty_name: String) -> void:
	lobby_difficulty = normalize_lobby_difficulty(difficulty_name)
	lobby_difficulty_updated.emit(lobby_difficulty)


@rpc("any_peer", "reliable")
func request_lobby_difficulty_snapshot(for_peer_id: int = 0) -> void:
	if not multiplayer.is_server():
		return
	var requester: int = _resolve_rpc_peer_id(for_peer_id)
	if requester == 0:
		return
	relay_lobby_difficulty.rpc_id(requester, lobby_difficulty)


func is_full_game_mode() -> bool:
	return game_mode == GAME_MODE_FULL_GAME


func is_coop_mode() -> bool:
	return game_mode == GAME_MODE_COOP


func is_game_mode_allowed_for_participant_count(mode_id: int, player_count: int = -1) -> bool:
	var count: int = player_count if player_count >= 0 else get_session_participant_count()
	match mode_id:
		GAME_MODE_COOP:
			return count >= 1 and count <= 4
		GAME_MODE_FULL_GAME:
			return count >= 1 and count <= 10
		GAME_MODE_SINGLE_MISSION:
			return true
		_:
			return false


func clamp_game_mode_for_participant_count(mode_id: int, player_count: int = -1) -> int:
	if is_game_mode_allowed_for_participant_count(mode_id, player_count):
		return mode_id
	var count: int = player_count if player_count >= 0 else get_session_participant_count()
	if mode_id == GAME_MODE_FULL_GAME and is_game_mode_allowed_for_participant_count(GAME_MODE_COOP, count):
		return GAME_MODE_COOP
	if mode_id == GAME_MODE_COOP and is_game_mode_allowed_for_participant_count(GAME_MODE_FULL_GAME, count):
		return GAME_MODE_FULL_GAME
	return GAME_MODE_SINGLE_MISSION


func sync_game_mode_to_participant_count() -> void:
	if not multiplayer.is_server():
		return
	var clamped: int = clamp_game_mode_for_participant_count(game_mode)
	if clamped != game_mode:
		set_game_mode(clamped)


func is_single_mission_like() -> bool:
	return game_mode == GAME_MODE_SINGLE_MISSION or game_mode == GAME_MODE_COOP


func is_pure_single_mission_mode() -> bool:
	return game_mode == GAME_MODE_SINGLE_MISSION


func is_local_coop_mission_starter() -> bool:
	return is_local_post_game_exit_chooser()


func _reset_coop_session_progress() -> void:
	coop_level = 1
	coop_artifact_counts_by_peer.clear()
	coop_pending_mission_artifacts.clear()
	coop_session_quell_charges = 0
	coop_mission_quell_charges = 0
	coop_pending_bombs_by_peer.clear()
	coop_pending_extra_hits_by_peer.clear()
	coop_mission_bombs_by_peer.clear()
	coop_mission_extra_hits_by_peer.clear()
	coop_fail_count = 0
	coop_victory_points_by_peer.clear()
	_coop_mission_loadout_applied = false
	coop_guard_bonus_seed = randi()
	_grant_coop_starting_artifacts_for_all_participants()


func _grant_coop_starting_artifacts_for_all_participants() -> void:
	if not multiplayer.is_server() or not is_coop_mode():
		return
	for pid_v in get_session_participant_peer_ids():
		coop_artifact_counts_by_peer[int(pid_v)] = COOP_STARTING_ARTIFACTS


func _grant_coop_starting_artifacts_if_run_fresh() -> void:
	if not multiplayer.is_server() or not is_coop_mode():
		return
	if coop_level != 1:
		return
	var banked_total: int = 0
	for pid_v in get_session_participant_peer_ids():
		banked_total += get_coop_artifact_count_for_peer(int(pid_v))
	if banked_total > 0:
		return
	_grant_coop_starting_artifacts_for_all_participants()
	_broadcast_coop_session_state()


func ensure_coop_artifact_bank_for_peer(peer_id: int) -> void:
	if not multiplayer.is_server() or not is_coop_mode():
		return
	var pid: int = int(peer_id)
	if not is_session_participant(pid):
		return
	if coop_artifact_counts_by_peer.has(pid):
		return
	coop_artifact_counts_by_peer[pid] = COOP_STARTING_ARTIFACTS if coop_level == 1 else 0
	_broadcast_coop_session_state()


func stash_coop_pending_mission_artifacts(artifact_counts_by_peer: Dictionary) -> void:
	if not multiplayer.is_server():
		return
	coop_pending_mission_artifacts.clear()
	for pid_v in artifact_counts_by_peer.keys():
		coop_pending_mission_artifacts[int(pid_v)] = int(artifact_counts_by_peer[pid_v])


func apply_coop_mission_artifact_totals(artifact_counts_by_peer: Dictionary) -> void:
	if not multiplayer.is_server():
		return
	for pid_v in get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		var gained: int = int(artifact_counts_by_peer.get(pid, artifact_counts_by_peer.get(str(pid), 0)))
		if gained <= 0:
			continue
		var banked: int = int(coop_artifact_counts_by_peer.get(pid, 0))
		coop_artifact_counts_by_peer[pid] = banked + gained
	_broadcast_coop_session_state()


func advance_coop_level_after_mission() -> void:
	if not multiplayer.is_server():
		return
	coop_level = maxi(1, coop_level + 1)
	_broadcast_coop_session_state()


func get_coop_artifact_count_for_peer(peer_id: int) -> int:
	return int(coop_artifact_counts_by_peer.get(int(peer_id), 0))


func get_coop_artifact_counts_by_peer() -> Dictionary:
	var out := {}
	for pid_v in get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		out[pid] = get_coop_artifact_count_for_peer(pid)
	return out


func get_coop_artifacts_display_text() -> String:
	var lines: PackedStringArray = []
	for pid_v in get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		var count: int = get_coop_artifact_count_for_peer(pid)
		lines.append("%s: %d" % [get_lobby_player_display_name(pid), count])
	if lines.is_empty():
		return "Artifacts: (none yet)"
	return "Artifacts — %s" % ", ".join(lines)


func get_coop_quell_max_charges() -> int:
	return clampi(get_session_participant_count(), 1, 4)


func _clamp_coop_quell_to_participant_cap() -> void:
	if not is_coop_mode():
		return
	var max_charges: int = get_coop_quell_max_charges()
	coop_session_quell_charges = clampi(coop_session_quell_charges, 0, max_charges)
	coop_mission_quell_charges = clampi(coop_mission_quell_charges, 0, max_charges)


func get_coop_quell_display_text() -> String:
	return "Quell: %d/%d" % [coop_session_quell_charges, get_coop_quell_max_charges()]


func get_coop_fail_count_display_text() -> String:
	return "Fails: %d/%d" % [coop_fail_count, COOP_FAIL_COUNT_MAX]


func get_coop_level_display_text() -> String:
	return "Level %d" % maxi(1, coop_level)


func get_coop_victory_points_for_peer(peer_id: int) -> int:
	return int(coop_victory_points_by_peer.get(int(peer_id), 0))


func get_coop_victory_points_target() -> int:
	return normalize_coop_victory_points_to_win(coop_victory_points_to_win)


func get_coop_victory_point_winner_peer_id() -> int:
	if not is_coop_mode():
		return 0
	var target: int = get_coop_victory_points_target()
	for pid_v in get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		if get_coop_victory_points_for_peer(pid) >= target:
			return pid
	return 0


func get_coop_victory_points_display_text() -> String:
	var target: int = get_coop_victory_points_target()
	var lines: PackedStringArray = PackedStringArray(["Victory Points:"])
	for pid_v in get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		var pts: int = get_coop_victory_points_for_peer(pid)
		lines.append("  %s: %d/%d" % [get_lobby_player_display_name(pid), pts, target])
	if lines.size() == 1:
		lines.append("  (none yet)")
	return "\n".join(lines)


func award_coop_victory_point(peer_id: int) -> void:
	if not multiplayer.is_server() or not is_coop_mode():
		return
	var pid: int = int(peer_id)
	if not is_session_participant(pid):
		return
	coop_victory_points_by_peer[pid] = get_coop_victory_points_for_peer(pid) + 1
	_broadcast_coop_session_state()


func is_coop_run_ended() -> bool:
	if not is_coop_mode():
		return false
	if coop_fail_count >= COOP_FAIL_COUNT_MAX:
		return true
	return coop_run_won_by_victory_points()


func coop_run_won_by_victory_points() -> bool:
	return is_coop_mode() and get_coop_victory_point_winner_peer_id() != 0


func record_coop_mission_failure() -> void:
	if not multiplayer.is_server() or not is_coop_mode():
		return
	if coop_fail_count >= COOP_FAIL_COUNT_MAX:
		return
	coop_fail_count += 1
	_broadcast_coop_session_state()


func server_coop_return_to_game_mode_select() -> void:
	if not multiplayer.is_server() or not is_coop_mode():
		return
	prepare_same_group_rematch()
	game_mode = GAME_MODE_FULL_GAME
	relay_game_mode.rpc(game_mode)
	return_to_start_lobby_for_same_group.rpc()


func get_coop_pending_bombs_for_peer(peer_id: int) -> int:
	return int(coop_pending_bombs_by_peer.get(int(peer_id), 0))


func get_coop_pending_extra_hits_for_peer(peer_id: int) -> int:
	return int(coop_pending_extra_hits_by_peer.get(int(peer_id), 0))


func get_coop_mission_bombs_for_peer(peer_id: int) -> int:
	return int(coop_mission_bombs_by_peer.get(int(peer_id), 0))


func get_coop_mission_extra_hits_for_peer(peer_id: int) -> int:
	return int(coop_mission_extra_hits_by_peer.get(int(peer_id), 0))


func get_coop_mission_quell_charges() -> int:
	return clampi(coop_mission_quell_charges, 0, get_coop_quell_max_charges())


func get_coop_quell_charges_for_sabotage() -> int:
	if _coop_mission_loadout_applied:
		return get_coop_mission_quell_charges()
	return clampi(coop_session_quell_charges, 0, get_coop_quell_max_charges())


func ensure_coop_mission_loadout_for_game_start() -> void:
	if not multiplayer.is_server() or not is_coop_mode():
		return
	if _coop_mission_loadout_applied:
		return
	prepare_coop_mission_start_from_lobby()


func get_coop_quell_sabotage_chance(quell_charges: int) -> float:
	var max_charges: int = get_coop_quell_max_charges()
	var charges: int = clampi(quell_charges, 0, max_charges)
	if charges >= max_charges:
		return 0.0
	match max_charges:
		1:
			return 0.33
		2:
			match charges:
				0:
					return 0.40
				1:
					return 0.20
				_:
					return 0.0
		3:
			match charges:
				0:
					return 0.50
				1:
					return 0.25
				2:
					return 0.10
				_:
					return 0.0
		4:
			match charges:
				0:
					return 0.60
				1:
					return 0.45
				2:
					return 0.30
				3:
					return 0.15
				_:
					return 0.0
		_:
			return 0.0


func _coop_spend_artifacts_for_peer(peer_id: int, cost: int) -> bool:
	if not multiplayer.is_server():
		return false
	var pid: int = int(peer_id)
	if not is_session_participant(pid):
		return false
	var available: int = get_coop_artifact_count_for_peer(pid)
	if available < cost:
		return false
	coop_artifact_counts_by_peer[pid] = available - cost
	return true


func try_coop_purchase_bomb_for_peer(peer_id: int) -> bool:
	if not multiplayer.is_server() or not is_coop_mode():
		return false
	if not _coop_spend_artifacts_for_peer(peer_id, COOP_ARTIFACT_SPEND_COST):
		return false
	var pid: int = int(peer_id)
	coop_pending_bombs_by_peer[pid] = get_coop_pending_bombs_for_peer(pid) + 1
	_broadcast_coop_session_state()
	return true


func try_coop_purchase_extra_hit_for_peer(peer_id: int) -> bool:
	if not multiplayer.is_server() or not is_coop_mode():
		return false
	if not _coop_spend_artifacts_for_peer(peer_id, COOP_ARTIFACT_SPEND_COST):
		return false
	var pid: int = int(peer_id)
	coop_pending_extra_hits_by_peer[pid] = get_coop_pending_extra_hits_for_peer(pid) + 1
	_broadcast_coop_session_state()
	return true


func try_coop_purchase_quell_for_peer(peer_id: int) -> bool:
	if not multiplayer.is_server() or not is_coop_mode():
		return false
	if coop_session_quell_charges >= get_coop_quell_max_charges():
		return false
	if not _coop_spend_artifacts_for_peer(peer_id, COOP_ARTIFACT_SPEND_COST):
		return false
	coop_session_quell_charges += 1
	_broadcast_coop_session_state()
	return true


func prepare_coop_mission_start_from_lobby() -> void:
	if not multiplayer.is_server() or not is_coop_mode():
		return
	_coop_mission_loadout_applied = true
	coop_mission_quell_charges = coop_session_quell_charges
	coop_session_quell_charges = 0
	coop_mission_bombs_by_peer.clear()
	coop_mission_extra_hits_by_peer.clear()
	for pid_v in coop_pending_bombs_by_peer.keys():
		coop_mission_bombs_by_peer[int(pid_v)] = int(coop_pending_bombs_by_peer[pid_v])
	for pid_v in coop_pending_extra_hits_by_peer.keys():
		coop_mission_extra_hits_by_peer[int(pid_v)] = int(coop_pending_extra_hits_by_peer[pid_v])
	coop_pending_bombs_by_peer.clear()
	coop_pending_extra_hits_by_peer.clear()
	_broadcast_coop_session_state()


func use_coop_mission_bomb_as_server(peer_id: int) -> bool:
	if not multiplayer.is_server() or not is_coop_mode():
		return false
	var pid: int = int(peer_id)
	var remaining: int = get_coop_mission_bombs_for_peer(pid)
	if remaining <= 0:
		return false
	coop_mission_bombs_by_peer[pid] = remaining - 1
	_broadcast_coop_session_state()
	return true


func server_coop_next_level_from_mission(artifact_counts_by_peer: Dictionary) -> void:
	if not multiplayer.is_server() or not is_coop_mode():
		return
	if is_coop_run_ended():
		return
	var counts: Dictionary = artifact_counts_by_peer
	if counts.is_empty():
		counts = coop_pending_mission_artifacts
	apply_coop_mission_artifact_totals(counts)
	coop_pending_mission_artifacts.clear()
	coop_mission_quell_charges = 0
	coop_mission_bombs_by_peer.clear()
	coop_mission_extra_hits_by_peer.clear()
	_coop_mission_loadout_applied = false
	advance_coop_level_after_mission()
	load_game.rpc("res://coop_lobby.tscn")


func start_coop_mission_from_lobby() -> void:
	if not multiplayer.is_server() or not is_coop_mode():
		return
	prepare_coop_mission_start_from_lobby()
	load_game.rpc("res://game.tscn")


@rpc("any_peer", "reliable")
func request_coop_purchase_bomb() -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	try_coop_purchase_bomb_for_peer(sender_id)


@rpc("any_peer", "reliable")
func request_coop_purchase_extra_hit() -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	try_coop_purchase_extra_hit_for_peer(sender_id)


@rpc("any_peer", "reliable")
func request_coop_purchase_quell() -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	try_coop_purchase_quell_for_peer(sender_id)


@rpc("any_peer", "reliable")
func request_coop_start_mission() -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		return
	if party_lobby_mode:
		if sender_id != party_first_client_peer_id:
			return
	elif sender_id != 1:
		return
	start_coop_mission_from_lobby()


@rpc("any_peer", "reliable")
func request_party_coop_same_group_rematch() -> void:
	if not multiplayer.is_server():
		return
	if not party_lobby_mode or int(multiplayer.get_remote_sender_id()) != party_first_client_peer_id:
		return
	server_coop_return_to_game_mode_select()


@rpc("any_peer", "reliable")
func request_party_coop_next_level() -> void:
	if not multiplayer.is_server():
		return
	if not party_lobby_mode or int(multiplayer.get_remote_sender_id()) != party_first_client_peer_id:
		return
	server_coop_next_level_from_mission({})


func set_game_mode(mode_id: int) -> void:
	if not multiplayer.is_server():
		return
	var clamped: int = clampi(mode_id, GAME_MODE_FULL_GAME, GAME_MODE_COOP)
	clamped = clamp_game_mode_for_participant_count(clamped)
	if game_mode == clamped:
		return
	var was_coop: bool = is_coop_mode()
	game_mode = clamped
	if is_coop_mode() and not was_coop:
		_reset_coop_session_progress()
		if selected_mission != 1:
			selected_mission = 1
			mission_selection_updated.emit(selected_mission)
			relay_selected_mission.rpc(1)
	game_mode_updated.emit(game_mode)
	relay_game_mode.rpc(game_mode)
	if is_coop_mode():
		_broadcast_coop_session_state()


func set_single_mission_mode(enabled: bool) -> void:
	set_game_mode(GAME_MODE_SINGLE_MISSION if enabled else GAME_MODE_FULL_GAME)


func set_party_lobby_mode(enabled: bool) -> void:
	if not multiplayer.is_server():
		return
	if party_lobby_mode == enabled:
		return
	party_lobby_mode = enabled
	if enabled:
		_clear_party_host_color()
		_purge_party_host_from_session_rosters()
		_ensure_party_first_client_on_host()
	else:
		party_first_client_peer_id = 0
		relay_party_first_client_peer_id.rpc(0)
	relay_party_lobby_mode.rpc(enabled)
	lobby_players_updated.emit()
	if enabled:
		_broadcast_lobby_to_remote_peers()


func is_sidescroll_mission_id(mission_id: int = -1) -> bool:
	var m: int = selected_mission if mission_id < 0 else mission_id
	return int(m) == 4


func uses_manhole_sidescroll(mission_id: int = -1) -> bool:
	# Manhole portals and the traverse sidescroll realm are disabled for now.
	return false


func mission_id_uses_briefcase(mission_id: int) -> bool:
	var m: int = clampi(int(mission_id), 1, 4)
	return m == 2 or m == 3


func selected_mission_uses_briefcase() -> bool:
	return mission_id_uses_briefcase(selected_mission)


func set_selected_mission(mission_id: int) -> void:
	if not multiplayer.is_server():
		return
	if is_coop_mode():
		mission_id = 1
	var max_id := 3 if is_pure_single_mission_mode() else 4
	var clamped: int = clampi(mission_id, 1, max_id)
	if selected_mission == clamped:
		return
	selected_mission = clamped
	mission_selection_updated.emit(selected_mission)
	relay_selected_mission.rpc(selected_mission)


func advance_full_game_round(mission_passed: bool = true) -> void:
	if not multiplayer.is_server():
		return
	if is_single_mission_like():
		return
	var active_peer_ids: Array = []
	for pid_v in get_session_participant_peer_ids():
		var pid: int = int(pid_v)
		if get_full_game_mission_state_for_peer(pid) == FULL_GAME_MISSION_STATE_MISSION:
			active_peer_ids.append(pid)
	active_peer_ids.sort()
	full_game_round_activity_history.append({
		"passed": mission_passed,
		"active_peer_ids": active_peer_ids.duplicate()
	})
	_broadcast_full_game_round_activity_history()
	if full_game_rounds_completed == 0:
		_clear_hybrid_team_rosters_for_all_peers()
	full_game_rounds_completed += 1
	if get_session_participant_count() != 4:
		advance_full_game_captain_rotation()
	if mission_passed:
		set_selected_mission((selected_mission % 4) + 1)
	_set_full_game_consecutive_vote_failures(0)
	reset_full_game_vote_progress()
