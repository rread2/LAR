# Multiplayer Godot Template

A Godot 4 multiplayer game template with lobby hosting/joining, synced WASD movement, and an RPC "light up" demo.

## Features

- **Lobby**: Host a game or join via IP (default: 127.0.0.1)
- **Synced movement**: Players move with WASD; position is synchronized across all clients via RPC (avoids MultiplayerSynchronizer path bug in Godot 4)
- **Light-up RPC**: Press **Space** to trigger a "light up then fade" effect on your player that is visible to all clients

## How to Test

1. Open the project in Godot 4.2+ (e.g. Godot 4.4)
2. Run the project
3. Click **Host Game** to start hosting
4. Click **Start Game** to enter the game (host alone) OR run a second instance and have a client **Join Game** first, then host clicks **Start Game**
5. Use **WASD** to move, **Space** to light up

## Project Structure

- `Lobby.gd` - Autoload handling hosting, joining, and player registration
- `main.tscn` / `main.gd` - Lobby UI
- `game.tscn` / `game.gd` - Game world with `MultiplayerSpawner`
- `player.tscn` / `player.gd` - Player with RPC-based position sync and `light_up` RPC

## Port

Default port: **7000** (configurable in `Lobby.gd`).
