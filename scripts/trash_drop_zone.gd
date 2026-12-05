class_name TrashDropZone
extends Control

var is_hovered := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func set_hovered(hovered: bool) -> void:
	if is_hovered == hovered:
		return
	is_hovered = hovered
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 0.0 or h <= 0.0:
		return

	var bg := Color("#7F1D1D", 0.92) if is_hovered else Color("#1E293B", 0.95)
	var border := Color("#EF4444") if is_hovered else Color("#F87171", 0.65)
	var icon_col := Color("#FCA5A5") if is_hovered else Color("#F87171")

	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, bg, true)
	draw_rect(rect, border, false, 3.0 if is_hovered else 2.0)

	# Trash can icon centered horizontally, slightly above text
	var center := Vector2(w * 0.5, h * 0.42)
	var s := 1.15 if is_hovered else 1.0

	draw_circle(center, 26.0 * s, Color("#020617", 0.55))
	draw_arc(center, 26.0 * s, 0.0, TAU, 32, border, 1.8)

	# Lid & handle
	draw_rect(Rect2(center.x - 5.0 * s, center.y - 14.0 * s, 10.0 * s, 3.0 * s), icon_col, true)
	draw_rect(Rect2(center.x - 12.0 * s, center.y - 10.5 * s, 24.0 * s, 3.5 * s), icon_col, true)

	# Bin body (trapezoid)
	var bin := PackedVector2Array([
		center + Vector2(-9.5, -5.5) * s,
		center + Vector2(9.5, -5.5) * s,
		center + Vector2(7.5, 13.0) * s,
		center + Vector2(-7.5, 13.0) * s,
	])
	draw_colored_polygon(bin, icon_col)

	# Bin vertical ribs
	var rib_col := bg
	draw_line(center + Vector2(-3.5, -2.5) * s, center + Vector2(-2.8, 10.0) * s, rib_col, 2.0)
	draw_line(center + Vector2(0.0, -2.5) * s, center + Vector2(0.0, 10.0) * s, rib_col, 2.0)
	draw_line(center + Vector2(3.5, -2.5) * s, center + Vector2(2.8, 10.0) * s, rib_col, 2.0)

	# Label below icon
	var font := get_theme_font("font")
	var label_text := tr("TRASH_CANCEL")
	var text_col := Color.WHITE if is_hovered else Color("#CBD5E1")
	draw_string(font, Vector2(0.0, h - 18.0), label_text, HORIZONTAL_ALIGNMENT_CENTER, w, 18, text_col)
