class_name LightningFx
extends Node2D

const DURATION := 0.18

var _elapsed := 0.0
var _color := Color("#818CF8")
var _segments: Array[PackedVector2Array] = []


func setup(p_segments: Array[PackedVector2Array], p_color := Color("#818CF8")) -> void:
	_color = p_color
	_segments.clear()
	for seg in p_segments:
		if seg.size() >= 2:
			_segments.append(_build_jagged_line(seg[0], seg[1]))
	queue_redraw()


func _build_jagged_line(from_pos: Vector2, to_pos: Vector2) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.append(from_pos)
	var delta := to_pos - from_pos
	var dist := delta.length()
	if dist > 20.0:
		var steps := clampi(int(dist / 26.0), 2, 6)
		var perp := Vector2(-delta.y, delta.x).normalized()
		for i in range(1, steps):
			var t := float(i) / float(steps)
			var jitter := randf_range(-9.0, 9.0)
			pts.append(from_pos.lerp(to_pos, t) + perp * jitter)
	pts.append(to_pos)
	return pts


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= DURATION:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := clampf(_elapsed / DURATION, 0.0, 1.0)
	var alpha := 1.0 - t
	for pts in _segments:
		draw_polyline(pts, Color(_color, alpha * 0.65), 5.0)
		draw_polyline(pts, Color(Color.WHITE, alpha * 0.95), 2.0)
