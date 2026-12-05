class_name LaserFx
extends Node2D

const DURATION := 0.22

var _elapsed := 0.0
var _color := Color("#34D399")
var _start := Vector2.ZERO
var _end := Vector2.ZERO


func setup(p_start: Vector2, p_end: Vector2, p_color := Color("#34D399")) -> void:
	_start = p_start
	_end = p_end
	_color = p_color
	queue_redraw()


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= DURATION:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := clampf(_elapsed / DURATION, 0.0, 1.0)
	var alpha := 1.0 - t
	var outer_w := lerpf(11.0, 3.0, t)
	var inner_w := lerpf(4.0, 1.0, t)
	draw_line(_start, _end, Color(_color, alpha * 0.55), outer_w)
	draw_line(_start, _end, Color(Color.WHITE, alpha * 0.95), inner_w)
	draw_circle(_start, outer_w * 0.5, Color(_color, alpha * 0.7))
