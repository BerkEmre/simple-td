class_name TowerInfoCard
extends Control

var tower_name := ""
var level := 1
var sub_info := ""
var shape_kind := "square"
var base_color := Color("#38BDF8")


func set_tower(tower: Tower) -> void:
	var cfg := TowerData.get_config(tower.tower_type)
	tower_name = cfg["name"]
	level = tower.level
	shape_kind = cfg["shape"]
	base_color = cfg["color"]

	if tower.gold_per_wave > 0:
		sub_info = tr("STAT_WAVE_GOLD") % tower.gold_per_wave
	elif tower.chain_count > 0:
		sub_info = tr("INFO_DAMAGE_CHAIN") % [int(round(tower.damage)), tower.chain_count]
	elif tower.splash_radius > 0.0 and tower.slow_factor > 0.0:
		sub_info = tr("INFO_SLOW_SPLASH") % [int(round(tower.slow_factor * 100)), int(round(tower.splash_radius))]
	elif tower.splash_radius > 0.0:
		sub_info = tr("INFO_DAMAGE_SPLASH") % [int(round(tower.damage)), int(round(tower.splash_radius))]
	elif tower.pierce_laser:
		sub_info = tr("INFO_DAMAGE_PIERCE") % int(round(tower.damage))
	elif tower.footprint > 1:
		sub_info = tr("INFO_DAMAGE_2X2") % int(round(tower.damage))
	else:
		sub_info = tr("STAT_DAMAGE") % int(round(tower.damage))
	queue_redraw()


func _draw() -> void:
	if tower_name.is_empty():
		return

	var w := size.x
	var h := size.y

	draw_rect(Rect2(Vector2.ZERO, size), Color("#0F172A"), true)
	draw_rect(Rect2(Vector2.ZERO, size), base_color.darkened(0.25), false, 2.0)

	var icon_center := Vector2(28.0, h * 0.5)
	TowerButton.draw_symbol(self, icon_center, shape_kind, base_color)

	var font := get_theme_font("font")
	var level_label := tr("LVL_SHORT") % level
	draw_string(font, Vector2(54.0, h * 0.5 - 8.0), "%s  %s" % [tower_name, level_label], HORIZONTAL_ALIGNMENT_LEFT, w - 60.0, 19, Color.WHITE)
	draw_string(font, Vector2(54.0, h * 0.5 + 22.0), sub_info, HORIZONTAL_ALIGNMENT_LEFT, w - 60.0, 15, Color("#94A3B8"))
