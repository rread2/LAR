extends Node2D

const SHARD_HIGHLIGHT := Color(0.94, 0.96, 1.0, 1.0)
const SHARD_FACE := Color(0.68, 0.72, 0.78, 1.0)
const SHARD_SHADOW := Color(0.32, 0.35, 0.4, 1.0)
const SHARD_EDGE := Color(0.45, 0.48, 0.54, 1.0)
const SHARD_GLINT := Color(0.88, 0.9, 0.95, 0.85)


func _shard_outline() -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(-4.0, 9.0),
		Vector2(5.0, 7.0),
		Vector2(8.0, -1.0),
		Vector2(3.0, -9.0),
		Vector2(-6.0, -5.0),
		Vector2(-9.0, 5.0),
	])


func _draw() -> void:
	var outline := _shard_outline()
	draw_colored_polygon(outline, SHARD_FACE)
	var shadow_facet := PackedVector2Array([
		outline[0], outline[1], outline[2], Vector2(0.0, 2.0), Vector2(-6.0, 4.0),
	])
	draw_colored_polygon(shadow_facet, SHARD_SHADOW)
	var highlight_facet := PackedVector2Array([
		outline[2], outline[3], outline[4], Vector2(1.0, -1.0),
	])
	draw_colored_polygon(highlight_facet, SHARD_HIGHLIGHT)
	draw_line(outline[2], outline[3], SHARD_GLINT, 1.75, true)
	draw_line(outline[3], outline[4], SHARD_EDGE, 1.25, true)
	for i in outline.size():
		var a: Vector2 = outline[i]
		var b: Vector2 = outline[(i + 1) % outline.size()]
		draw_line(a, b, SHARD_EDGE, 1.0, true)
