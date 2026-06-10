extends Node2D

## Finish goal: blue wall vent with horizontal bar slats.

@export var vent_half_size := Vector2(100.0, 75.0)
@export var bar_count := 8
@export var frame_width := 8.0

const FRAME_COLOR := Color(0.1, 0.24, 0.38, 0.96)
const RECESS_COLOR := Color(0.06, 0.14, 0.24, 0.92)
const BAR_COLOR := Color(0.18, 0.42, 0.62, 0.95)
const BAR_HIGHLIGHT := Color(0.32, 0.58, 0.82, 0.7)
const BAR_SHADOW := Color(0.05, 0.1, 0.16, 0.85)


func _ready() -> void:
	z_index = 5
	queue_redraw()


func _draw() -> void:
	var hw := vent_half_size.x
	var hh := vent_half_size.y
	var fw := frame_width
	draw_rect(Rect2(-hw, -hh, hw * 2.0, hh * 2.0), FRAME_COLOR)
	var inner := Rect2(-hw + fw, -hh + fw, hw * 2.0 - fw * 2.0, hh * 2.0 - fw * 2.0)
	draw_rect(inner, RECESS_COLOR)
	if bar_count < 1:
		return
	var pad := 5.0
	var bar_left := inner.position.x + pad
	var bar_w := inner.size.x - pad * 2.0
	var slot_h := inner.size.y / float(bar_count)
	var bar_h := maxf(2.0, slot_h * 0.38)
	for i in bar_count:
		var slot_top := inner.position.y + slot_h * float(i)
		var bar_y := slot_top + (slot_h - bar_h) * 0.5
		draw_rect(Rect2(bar_left, bar_y, bar_w, bar_h), BAR_COLOR)
		draw_line(
			Vector2(bar_left, bar_y + bar_h),
			Vector2(bar_left + bar_w, bar_y + bar_h),
			BAR_SHADOW,
			1.2
		)
		draw_line(
			Vector2(bar_left, bar_y),
			Vector2(bar_left + bar_w, bar_y),
			BAR_HIGHLIGHT,
			1.0
		)
