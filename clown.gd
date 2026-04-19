extends Node2D

## Friendly NPC by the start line — boosts morale when you stand nearby.

const AFFIRMATIONS: Array[String] = [
	"You showed up. That already takes guts.",
	"You're sharper than you think — trust your instincts.",
	"Every step forward counts, even the wobbly ones.",
	"You deserve patience, especially from yourself.",
	"The way you keep trying? That's real strength.",
	"You're allowed to be proud of small wins. They add up.",
	"Someone's going to be glad you didn't quit today.",
	"You bring more to the table than you notice.",
	"It's okay to go at your own pace — you're still moving.",
	"You've handled hard moments before. You can do the next one too.",
]

@onready var _chat_range: Area2D = $ChatRange


func _ready() -> void:
	z_index = 25
	_chat_range.body_entered.connect(_on_chat_body_entered)
	_chat_range.body_exited.connect(_on_chat_body_exited)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1, -1))
	var suit := Color(0.2, 0.45, 0.92)
	var frill := Color(0.95, 0.25, 0.35)
	var face := Color(0.98, 0.88, 0.78)
	var nose := Color(0.95, 0.18, 0.22)
	var shoe := Color(0.92, 0.2, 0.75)
	var hair := Color(0.15, 0.15, 0.18)

	# Big shoes
	draw_rect(Rect2(-9.0, 9.0, 7.5, 4.5), shoe)
	draw_rect(Rect2(1.5, 9.0, 7.5, 4.5), shoe)
	# Legs / baggy pants
	draw_rect(Rect2(-5.5, 4.5, 4.0, 6.0), suit)
	draw_rect(Rect2(1.5, 4.5, 4.0, 6.0), suit)
	# Ruffled collar
	var collar := PackedVector2Array([
		Vector2(-7.0, -0.5), Vector2(-4.0, 2.5), Vector2(0.0, 0.5), Vector2(4.0, 2.5), Vector2(7.0, -0.5),
		Vector2(5.0, -2.0), Vector2(0.0, -1.0), Vector2(-5.0, -2.0),
	])
	draw_colored_polygon(collar, frill)
	# Torso
	var torso := PackedVector2Array([
		Vector2(-5.5, -2.0), Vector2(5.5, -2.0), Vector2(6.0, 4.5), Vector2(-6.0, 4.5),
	])
	draw_colored_polygon(torso, suit)
	# Arms
	draw_rect(Rect2(-9.5, -1.5, 3.5, 7.0), suit)
	draw_rect(Rect2(6.0, -1.5, 3.5, 7.0), suit)
	# Hands (white gloves)
	draw_circle(Vector2(-8.0, 6.5), 2.2, Color(0.96, 0.96, 0.98))
	draw_circle(Vector2(8.0, 6.5), 2.2, Color(0.96, 0.96, 0.98))
	# Head
	draw_circle(Vector2(0.0, -7.0), 5.2, face)
	# Wild hair tufts
	draw_circle(Vector2(-4.5, -11.0), 2.8, hair)
	draw_circle(Vector2(4.5, -11.0), 2.8, hair)
	draw_circle(Vector2(0.0, -12.5), 2.5, hair)
	# Simple happy eyes
	draw_circle(Vector2(-2.2, -7.8), 0.9, hair)
	draw_circle(Vector2(2.2, -7.8), 0.9, hair)
	# Smile
	draw_arc(Vector2(0.0, -5.5), 2.4, 0.15 * TAU, 0.85 * TAU, 12, hair, 1.1, true)
	# Nose
	draw_circle(Vector2(0.0, -6.2), 1.35, nose)


func _is_local_player(body: Node) -> bool:
	if not body is CharacterBody2D:
		return false
	if not body.is_multiplayer_authority():
		return false
	var scr: Script = body.get_script() as Script
	return scr != null and String(scr.resource_path).ends_with("player.gd")


func _clown_message_label() -> Label:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	return scene.get_node_or_null("GameUI/ClownMessage") as Label


func _show_clown_message(text: String) -> void:
	var lbl := _clown_message_label()
	if lbl:
		lbl.text = text
		lbl.visible = text != ""


func _on_chat_body_entered(body: Node) -> void:
	if not _is_local_player(body):
		return
	var pick := AFFIRMATIONS[randi() % AFFIRMATIONS.size()]
	_show_clown_message("Hey, you made it! " + pick)


func _on_chat_body_exited(body: Node) -> void:
	if not _is_local_player(body):
		return
	_show_clown_message("")
