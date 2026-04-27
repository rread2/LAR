extends Node2D

const WIDTH := 14.0
const HEIGHT := 10.0
const BODY_COLOR := Color(0.98, 0.95, 0.82)
const STROKE_COLOR := Color(0.7, 0.62, 0.45)


func _draw() -> void:
	draw_rect(Rect2(-WIDTH * 0.5, -HEIGHT * 0.5, WIDTH, HEIGHT), BODY_COLOR, true)
	draw_rect(Rect2(-WIDTH * 0.5, -HEIGHT * 0.5, WIDTH, HEIGHT), STROKE_COLOR, false, 1.5)
	draw_line(Vector2(-WIDTH * 0.5, -HEIGHT * 0.5), Vector2(0.0, 0.5), STROKE_COLOR, 1.5)
	draw_line(Vector2(WIDTH * 0.5, -HEIGHT * 0.5), Vector2(0.0, 0.5), STROKE_COLOR, 1.5)
