class_name TowerButton
extends Button

var tower_type := TowerData.Type.PULSE
var cfg: Dictionary = {}
var affordable := true


func setup(p_type: TowerData.Type) -> void:
	tower_type = p_type
	cfg = TowerData.get_config(tower_type)
	text = ""
	queue_redraw()


func set_affordable(can_afford: bool) -> void:
	if affordable != can_afford:
		affordable = can_afford
		queue_redraw()


func _draw() -> void:
	if cfg.is_empty():
		return

	var base_color: Color = cfg["color"]
	var w := size.x

	# Card background & selection border
	var bg := Color("#1E293B") if button_pressed else Color("#0F172A")
	draw_rect(Rect2(Vector2.ZERO, size), bg, true)
	var border_color := base_color if button_pressed else Color("#334155")
	var border_w := 3.0 if button_pressed else 1.5
	draw_rect(Rect2(Vector2.ZERO, size), border_color, false, border_w)

	# Geometric tower symbol on top-left
	var icon_center := Vector2(24.0, 28.0)
	draw_symbol(self, icon_center, cfg["shape"], base_color, 0.8)

	var font := get_theme_font("font")
	var title_color := Color.WHITE if affordable else Color("#94A3B8")
	var cost_color := Color("#FACC15") if affordable else Color("#EF4444")

	# Tower name & cost
	draw_string(font, Vector2(46.0, 24.0), cfg["name"], HORIZONTAL_ALIGNMENT_LEFT, w - 52.0, 16, title_color)
	draw_string(font, Vector2(46.0, 42.0), "%dg" % cfg["cost"], HORIZONTAL_ALIGNMENT_LEFT, w - 52.0, 15, cost_color)

	# Divider line
	draw_line(Vector2(8.0, 52.0), Vector2(w - 8.0, 52.0), Color("#334155", 0.8), 1.0)

	# Stats rows
	var stat_color := Color("#CBD5E1")
	var sub_color := Color("#94A3B8")
	var line1 := ""
	var line2 := ""
	var line3 := ""

	if cfg["gold_per_wave"] > 0:
		line1 = tr("STAT_WAVE_GOLD") % cfg["gold_per_wave"]
		line2 = tr("STAT_AUTO")
		line3 = tr("STAT_GOLD")
	elif cfg.get("chain_count", 0) > 0:
		line1 = tr("STAT_DAMAGE") % int(cfg["damage"])
		line2 = tr("STAT_CHAIN") % int(cfg["chain_count"])
		line3 = tr("STAT_RANGE") % int(cfg["range"])
	elif cfg["splash_radius"] > 0.0 and cfg["slow_factor"] > 0.0:
		line1 = tr("STAT_DAMAGE") % int(cfg["damage"])
		line2 = tr("STAT_SLOW") % int(cfg["slow_factor"] * 100)
		line3 = tr("STAT_SPLASH") % int(cfg["splash_radius"])
	elif cfg["splash_radius"] > 0.0:
		line1 = tr("STAT_DAMAGE") % int(cfg["damage"])
		line2 = tr("STAT_SPLASH") % int(cfg["splash_radius"])
		line3 = tr("STAT_RANGE") % int(cfg["range"])
	elif cfg.get("pierce_laser", false):
		line1 = tr("STAT_DAMAGE") % int(cfg["damage"])
		line2 = tr("STAT_PIERCE")
		line3 = tr("STAT_RANGE") % int(cfg["range"])
	elif cfg.get("footprint", 1) > 1:
		line1 = tr("STAT_DAMAGE") % int(cfg["damage"])
		line2 = tr("STAT_SIZE_2X2")
		line3 = tr("STAT_RANGE") % int(cfg["range"])
	elif cfg["slow_factor"] > 0.0:
		line1 = tr("STAT_DAMAGE") % int(cfg["damage"])
		line2 = tr("STAT_SLOW") % int(cfg["slow_factor"] * 100)
		line3 = tr("STAT_RANGE") % int(cfg["range"])
	else:
		line1 = tr("STAT_DAMAGE") % int(cfg["damage"])
		line2 = tr("STAT_RATE") % cfg["fire_rate"]
		line3 = tr("STAT_RANGE") % int(cfg["range"])

	draw_string(font, Vector2(6.0, 74.0), line1, HORIZONTAL_ALIGNMENT_CENTER, w - 12.0, 13, stat_color)
	draw_string(font, Vector2(6.0, 95.0), line2, HORIZONTAL_ALIGNMENT_CENTER, w - 12.0, 13, stat_color)
	draw_string(font, Vector2(6.0, 116.0), line3, HORIZONTAL_ALIGNMENT_CENTER, w - 12.0, 12, sub_color)


static func draw_symbol(canvas: CanvasItem, center: Vector2, shape_kind: String, color: Color, scale_factor := 1.0) -> void:
	var box_half := 18.0 * scale_factor
	canvas.draw_rect(Rect2(center - Vector2(box_half, box_half), Vector2(box_half * 2.0, box_half * 2.0)), Color("#020617", 0.7), true)
	canvas.draw_rect(Rect2(center - Vector2(box_half, box_half), Vector2(box_half * 2.0, box_half * 2.0)), color.darkened(0.35), false, 1.5)

	match shape_kind:
		"square":
			var s := 9.0 * scale_factor
			canvas.draw_rect(Rect2(center - Vector2(s, s), Vector2(s * 2.0, s * 2.0)), color, true)
			canvas.draw_rect(Rect2(center + Vector2(3.0 * scale_factor, -3.0 * scale_factor), Vector2(10.0 * scale_factor, 6.0 * scale_factor)), Color.WHITE, true)
		"triangle":
			var tri := PackedVector2Array([
				center + Vector2(13, 0) * scale_factor,
				center + Vector2(-9, -9) * scale_factor,
				center + Vector2(-9, 9) * scale_factor
			])
			canvas.draw_colored_polygon(tri, color)
			canvas.draw_line(center, center + Vector2(14, 0) * scale_factor, Color.WHITE, 2.5 * scale_factor)
		"hexagon":
			var hex := PackedVector2Array()
			for i in range(6):
				var a := deg_to_rad(i * 60.0)
				hex.append(center + Vector2(cos(a), sin(a)) * 11.0 * scale_factor)
			canvas.draw_colored_polygon(hex, color)
			canvas.draw_circle(center, 4.0 * scale_factor, Color.WHITE)
		"diamond":
			var r := 12.0 * scale_factor
			var dia := PackedVector2Array([
				center + Vector2(0, -r),
				center + Vector2(r, 0),
				center + Vector2(0, r),
				center + Vector2(-r, 0)
			])
			canvas.draw_colored_polygon(dia, color)
			canvas.draw_circle(center, 4.2 * scale_factor, Color("#0F172A"))
			canvas.draw_circle(center, 2.5 * scale_factor, Color.WHITE)
		"octagon":
			var oct := PackedVector2Array()
			for i in range(8):
				var a := deg_to_rad(i * 45.0 + 22.5)
				oct.append(center + Vector2(cos(a), sin(a)) * 11.5 * scale_factor)
			canvas.draw_colored_polygon(oct, color)
			canvas.draw_rect(Rect2(center + Vector2(2.0 * scale_factor, -3.0 * scale_factor), Vector2(10.0 * scale_factor, 6.0 * scale_factor)), Color.WHITE, true)
		"spark":
			var star := PackedVector2Array()
			for i in range(8):
				var a := deg_to_rad(i * 45.0)
				var r := (13.0 if i % 2 == 0 else 5.5) * scale_factor
				star.append(center + Vector2(cos(a), sin(a)) * r)
			canvas.draw_colored_polygon(star, color)
			canvas.draw_circle(center, 4.0 * scale_factor, Color.WHITE)
		"crystal":
			var pent := PackedVector2Array()
			for i in range(5):
				var a := deg_to_rad(i * 72.0)
				pent.append(center + Vector2(cos(a), sin(a)) * 11.5 * scale_factor)
			canvas.draw_colored_polygon(pent, color)
			canvas.draw_arc(center, 5.5 * scale_factor, 0.0, TAU, 24, Color.WHITE, 1.8 * scale_factor)
			canvas.draw_circle(center, 2.5 * scale_factor, Color.WHITE)
		"titan":
			var oct := PackedVector2Array()
			for i in range(8):
				var a := deg_to_rad(i * 45.0 + 22.5)
				oct.append(center + Vector2(cos(a), sin(a)) * 12.5 * scale_factor)
			canvas.draw_colored_polygon(oct, color)
			canvas.draw_rect(Rect2(center + Vector2(2.0, -4.5) * scale_factor, Vector2(11.0, 3.0) * scale_factor), Color.WHITE, true)
			canvas.draw_rect(Rect2(center + Vector2(2.0, 1.5) * scale_factor, Vector2(11.0, 3.0) * scale_factor), Color.WHITE, true)
			canvas.draw_circle(center, 4.0 * scale_factor, Color("#0F172A"))
		"laser":
			var prism := PackedVector2Array([
				center + Vector2(13, 0) * scale_factor,
				center + Vector2(-9, -9) * scale_factor,
				center + Vector2(-4, 0) * scale_factor,
				center + Vector2(-9, 9) * scale_factor
			])
			canvas.draw_colored_polygon(prism, color)
			canvas.draw_line(center + Vector2(-2, 0) * scale_factor, center + Vector2(14, 0) * scale_factor, Color.WHITE, 2.4 * scale_factor)
			canvas.draw_circle(center, 3.0 * scale_factor, Color.WHITE)
		"gatling":
			canvas.draw_circle(center, 9.5 * scale_factor, color)
			canvas.draw_rect(Rect2(center + Vector2(2.0, -6.0) * scale_factor, Vector2(11.0, 2.6) * scale_factor), Color.WHITE, true)
			canvas.draw_rect(Rect2(center + Vector2(2.0, -1.3) * scale_factor, Vector2(12.5, 2.6) * scale_factor), Color.WHITE, true)
			canvas.draw_rect(Rect2(center + Vector2(2.0, 3.4) * scale_factor, Vector2(11.0, 2.6) * scale_factor), Color.WHITE, true)
			canvas.draw_circle(center, 3.8 * scale_factor, Color("#0F172A"))
