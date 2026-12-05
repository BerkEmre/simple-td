class_name LoadoutTowerButton
extends Button

var tower_type := TowerData.Type.PULSE
var cfg: Dictionary = {}
var is_picked := false
var is_locked_out := false


func setup(p_type: TowerData.Type) -> void:
	tower_type = p_type
	cfg = TowerData.get_config(tower_type)
	text = ""
	queue_redraw()


func set_picked(picked: bool, locked_out := false) -> void:
	is_picked = picked
	is_locked_out = locked_out and not picked
	queue_redraw()


func _draw() -> void:
	if cfg.is_empty():
		return

	var base_color: Color = cfg["color"]
	var w := size.x
	var h := size.y

	var bg := Color("#1E293B") if is_picked else Color("#090E1A")
	draw_rect(Rect2(Vector2.ZERO, size), bg, true)

	var border_color := base_color if is_picked else Color("#334155")
	if is_locked_out:
		border_color = Color("#1E293B")
	var border_w := 2.5 if is_picked else 1.5
	draw_rect(Rect2(Vector2.ZERO, size), border_color, false, border_w)

	var alpha := 0.45 if is_locked_out else 1.0
	var icon_center := Vector2(30.0, h * 0.5)
	TowerButton.draw_symbol(self, icon_center, cfg["shape"], Color(base_color, alpha), 0.9)

	var font := get_theme_font("font")
	var title_color := Color(Color.WHITE, alpha)
	var cost_color := Color("#FACC15", alpha)
	var desc_color := Color("#94A3B8", alpha)

	var header_x := 58.0
	var header_w := w - 96.0
	draw_string(font, Vector2(header_x, 28.0), cfg["name"], HORIZONTAL_ALIGNMENT_LEFT, header_w, 17, title_color)
	draw_string(font, Vector2(header_x, 47.0), "%dg" % cfg["cost"], HORIZONTAL_ALIGNMENT_LEFT, header_w, 14, cost_color)
	draw_string(font, Vector2(header_x, 68.0), tr(cfg["desc"]), HORIZONTAL_ALIGNMENT_LEFT, w - 66.0, 12, desc_color)

	# Selection indicator badge on top-right
	var badge_center := Vector2(w - 22.0, 22.0)
	if is_picked:
		draw_circle(badge_center, 11.0, base_color)
		draw_line(badge_center + Vector2(-4.5, 0.5), badge_center + Vector2(-1.0, 4.0), Color("#0F172A"), 2.5)
		draw_line(badge_center + Vector2(-1.0, 4.0), badge_center + Vector2(5.0, -3.5), Color("#0F172A"), 2.5)
	else:
		draw_arc(badge_center, 10.0, 0.0, TAU, 24, Color("#475569", alpha), 1.8)
