extends Node

## Autoload: plays ambient music when the game loads, chase when any player presses F, ambient again when the game ends.

const AMBIENT_PATH := "res://Assets/ambient-sneaking.mp3"
const CHASE_PATH := "res://Assets/chase.mp3"

var _ambient_player: AudioStreamPlayer
var _chase_player: AudioStreamPlayer


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS

	_ambient_player = AudioStreamPlayer.new()
	_chase_player = AudioStreamPlayer.new()

	var ambient_stream: AudioStream = load(AMBIENT_PATH) as AudioStream
	var chase_stream: AudioStream = load(CHASE_PATH) as AudioStream
	if ambient_stream:
		if ambient_stream is AudioStreamMP3:
			(ambient_stream as AudioStreamMP3).loop = true
		_ambient_player.stream = ambient_stream
	if chase_stream:
		if chase_stream is AudioStreamMP3:
			(chase_stream as AudioStreamMP3).loop = true
		_chase_player.stream = chase_stream

	add_child(_ambient_player)
	add_child(_chase_player)


func play_ambient() -> void:
	_chase_player.stop()
	if _ambient_player.stream:
		_ambient_player.play()


func play_chase() -> void:
	_ambient_player.stop()
	if _chase_player.stream:
		_chase_player.play()


func stop_ambient() -> void:
	_ambient_player.stop()


func stop_all() -> void:
	_ambient_player.stop()
	_chase_player.stop()
