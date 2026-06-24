extends Node2D

const SIZE := 10.0
const BRIEFCASE_COLOR := Color(0.05, 0.05, 0.05)


func _draw() -> void:
	draw_rect(Rect2(-SIZE, -SIZE * 0.6, SIZE * 2, SIZE * 1.2), BRIEFCASE_COLOR)
