# Multiplayer Godot Template (LAR)

A Godot 4.6 multiplayer game with WebRTC peer-to-peer networking over a REST signaling API. Host with a **join code**; clients connect from the browser or Windows without IP addresses or port forwarding.

## Features

- **WebRTC lobby**: Host creates a room and shares a join code
- **Arcadii v1 signaling**: REST + optional WSS push gateway, signal-id dedupe, ICE recovery ladder, connect telemetry
- **Cross-platform**: Web/HTML5 export (built-in WebRTC) and Windows native (via [webrtc-native](https://github.com/godotengine/webrtc-native))
- **Synced gameplay**: Existing `@rpc` multiplayer, lobby, and game flow unchanged
- **TURN/STUN**: ICE servers are provided by the signaling backend on room create/join (refresh-ice on tier-2 recovery)

## Windows WebRTC setup (editor + desktop export)

WebRTC is built into the **Web export**. For **Windows** (editor Play or Desktop export), install the official GDExtension once:

1. Download [`godot-extension-webrtc.zip`](https://github.com/godotengine/webrtc-native/releases/download/1.0.9-stable/godot-extension-webrtc.zip) (v1.0.9-stable).
2. Extract the **`webrtc/`** folder into the project root (you should have `res://webrtc/webrtc.gdextension`).
3. Open the project in Godot 4.6 — confirm no GDExtension errors in the Output panel.
4. Re-export **Windows Desktop** after adding the plugin so the native libraries are bundled.

The plugin is large (~110 MB) and is listed in `.gitignore`; each developer installs it locally using the steps above.

## Signaling API credentials

Edit [`network/webrtc_config.gd`](network/webrtc_config.gd):

- `API_KEY` — replace `YOUR_API_KEY` with a key from [sterlinglong.me/developer](https://www.sterlinglong.me/developer)
- `BASE_URL` — `https://www.sterlinglong.me` (default)
- `GAME_ID` — `lar` (default)

## How to test

### Web export

1. Set a valid `API_KEY` in `network/webrtc_config.gd`.
2. Export to Web (`Export/index.html`) or use **Project → Run** if targeting Web.
3. Serve the export folder with a local static server (required for correct MIME types and CORS), e.g. `npx serve Export`.
4. Open two browser tabs:
   - Tab A: **Host Game** → note the join code
   - Tab B: enter the code → **Join Game**
5. Host clicks **Start Game**; verify movement and RPC sync.

### Windows native

1. Install the webrtc-native plugin (see above).
2. Set a valid `API_KEY`.
3. Run two instances (**Project → Run Multiple Instances**, or one editor + one exported `.exe`).
4. Host on instance A, join with code on instance B.

### Cross-play

A Windows host and a Web client (or the reverse) can use the same join code — the signaling protocol and WebRTC stack are identical.

## Project structure

- [`network/webrtc_config.gd`](network/webrtc_config.gd) — API key, URLs, ICE helpers, test flags (`?relay=1`, `?net=debug`)
- [`network/signaling_client.gd`](network/signaling_client.gd) — REST signaling wrapper (rooms, signals, refresh-ice, telemetry)
- [`network/signal_push_gateway.gd`](network/signal_push_gateway.gd) — WSS push fast path with poll fallback
- [`network/webrtc_connection_recovery.gd`](network/webrtc_connection_recovery.gd) — §4.3 recovery ladder (ICE restart → tier-2 renegotiate)
- [`network/webrtc_session.gd`](network/webrtc_session.gd) — WebRTC host/client orchestration
- [`Lobby.gd`](Lobby.gd) — Autoload: lobby state, player registration, WebRTC session
- [`main.tscn`](main.tscn) / [`main.gd`](main.gd) — Lobby UI (join code host/join)
- [`game.tscn`](game.tscn) / [`game.gd`](game.gd) — Game world with `MultiplayerSpawner`

## Troubleshooting

- **"WebRTC unavailable"** — On Windows, install `webrtc/` from webrtc-native. On Web, use the HTML5 export.
- **Join fails / CORS errors (Web)** — Serve over HTTP(S); the signaling API must allow browser origins.
- **ICE stuck on checking** — Verify the create/join response includes a `turn:` entry in `ice_servers`. For TURN-only testing, append `?relay=1` to the web URL.
- **Connection blip mid-game** — Brief disconnects should recover via ICE restart; only sustained outages trigger disconnect. Enable `?net=debug` for verbose logs.
- **Windows firewall** — Allow the game executable through the firewall if connections never complete.
