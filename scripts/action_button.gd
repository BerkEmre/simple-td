class_name ActionButton
extends Button

enum Kind { UPGRADE, SELL, CLOSE, TARGET }

var kind := Kind.UPGRADE
var title_text := ""
var sub_text := ""


func setup(p_kind: Kind) -> void:
	kind = p_kind
	text = ""
	queue_redraw()


func set_labels(p_title: String, p_sub: String) -> void:
	title_text = p_title
	sub_text = p_sub
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y

	var accent := Color("#22C55E")
	if kind == Kind.SELL:
		accent = Color("#FACC15")
	elif kind == Kind.CLOSE:
		accent = Color("#F87171")
	elif kind == Kind.TARGET:
		accent = Color("#38BDF8")
	if disabled:
		accent = Color("#64748B")

	var bg := Color("#1E293B") if not disabled else Color("#0F172A")
	draw_rect(Rect2(Vector2.ZERO, size), bg, true)
	draw_rect(Rect2(Vector2.ZERO, size), accent.darkened(0.25), false, 2.0)

	if kind == Kind.CLOSE:
		_draw_icon(Vector2(w * 0.5, h * 0.5), accent)
		return

	var icon_center := Vector2(28.0, h * 0.5)
	_draw_icon(icon_center, accent)

	var font := get_theme_font("font")
	var title_color := Color.WHITE if not disabled else Color("#64748B")
	var sub_color := accent if not disabled else Color("#64748B")

	draw_string(font, Vector2(52.0, h * 0.5 - 8.0), title_text, HORIZONTAL_ALIGNMENT_LEFT, w - 60.0, 19, title_color)
	if not sub_text.is_empty():
		draw_string(font, Vector2(52.0, h * 0.5 + 22.0), sub_text, HORIZONTAL_ALIGNMENT_LEFT, w - 60.0, 17, sub_color)


func _draw_icon(center: Vector2, color: Color) -> void:
	draw_circle(center, 16.0, Color("#020617", 0.65))
	draw_arc(center, 16.0, 0.0, TAU, 24, color.darkened(0.2), 1.5)

	match kind:
		Kind.UPGRADE:
			# Upward arrow
			var pts := PackedVector2Array([
				center + Vector2(0, -10),
				center + Vector2(9, 0),
				center + Vector2(3.5, 0),
				center + Vector2(3.5, 9),
				center + Vector2(-3.5, 9),
				center + Vector2(-3.5, 0),
				center + Vector2(-9, 0)
			])
			draw_colored_polygon(pts, color)
		Kind.SELL:
			# Coin icon
			draw_circle(center, 9.5, color)
			draw_circle(center, 6.0, Color("#0F172A", 0.45))
			draw_rect(Rect2(center - Vector2(2.0, 5.0), Vector2(4.0, 10.0)), color, true)
		Kind.CLOSE:
			# Crisp geometric X inside badge
			draw_line(center + Vector2(-7, -7), center + Vector2(7, 7), color, 2.5, true)
			draw_line(center + Vector2(7, -7), center + Vector2(-7, 7), color, 2.5, true)
		Kind.TARGET:
			# Crosshair reticle
			draw_arc(center, 8.5, 0.0, TAU, 24, color, 2.0, true)
			draw_line(center + Vector2(0, -12), center + Vector2(0, -5.5), color, 2.0, true)
			draw_line(center + Vector2(0, 5.5), center + Vector2(0, 12), color, 2.0, true)
			draw_line(center + Vector2(-12, 0), center + Vector2(-5.5, 0), color, 2.0, true)
			draw_line(center + Vector2(5.5, 0), center + Vector2(12, 0), color, 2.0, true)
			draw_circle(center, 2.5, color)
