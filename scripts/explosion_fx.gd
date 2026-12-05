class_name ExplosionFx
extends Node2D

const DURATION := 0.42

var _elapsed := 0.0
var _max_radius := 56.0
var _color := Color("#EC4899")


func setup(p_pos: Vector2, p_radius := 56.0, p_color := Color("#EC4899")) -> void:
	global_position = p_pos
	_max_radius = p_radius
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
	var ease_out := 1.0 - pow(1.0 - t, 2.0)
	var radius := lerpf(10.0, _max_radius, ease_out)
	var alpha := 1.0 - t

	draw_circle(Vector2.ZERO, radius, Color(_color, alpha * 0.28))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color("#FDE047", alpha * 0.95), 3.0)
	draw_arc(Vector2.ZERO, radius * 0.65, 0.0, TAU, 24, Color(_color, alpha * 0.85), 2.0)
