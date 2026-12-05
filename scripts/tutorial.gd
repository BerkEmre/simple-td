extends Control

const MENU_SCENE := "res://scenes/main_menu.tscn"
const GAME_SCENE := "res://scenes/main.tscn"
const DIFFICULTY_OVERLAY_SCENE := preload("res://scenes/difficulty_overlay.tscn")
const TOTAL_PAGES := 6

@onready var root_vbox: VBoxContainer = $RootVBox
@onready var menu_btn: Button = $RootVBox/HeaderRow/MenuButton
@onready var header_title: Label = $RootVBox/HeaderRow/HeaderTitle
@onready var page_label: Label = $RootVBox/HeaderRow/PageLabel
@onready var card_panel: PanelContainer = $RootVBox/CardPanel
@onready var title_label: Label = $RootVBox/CardPanel/CardMargin/CardVBox/TitleLabel
@onready var diagram_ctrl: Control = $RootVBox/CardPanel/CardMargin/CardVBox/DiagramControl
@onready var body_label: Label = $RootVBox/CardPanel/CardMargin/CardVBox/BodyLabel
@onready var dots_ctrl: Control = $RootVBox/DotsControl
@onready var back_btn: Button = $RootVBox/NavRow/BackButton
@onready var next_btn: Button = $RootVBox/NavRow/NextButton

var current_page := 0
var _anim_time := 0.0
var _difficulty_overlay: DifficultyOverlay = null


func _ready() -> void:
	Engine.time_scale = 1.0
	_style_ui()
	menu_btn.pressed.connect(_on_menu_pressed)
	back_btn.pressed.connect(_on_back_pressed)
	next_btn.pressed.connect(_on_next_pressed)
	diagram_ctrl.draw.connect(_on_diagram_draw)
	dots_ctrl.draw.connect(_on_dots_draw)
	Localization.locale_changed.connect(_on_locale_changed)

	_update_page()
	_update_safe_area()
	get_viewport().size_changed.connect(_update_safe_area)

	_difficulty_overlay = DIFFICULTY_OVERLAY_SCENE.instantiate() as DifficultyOverlay
	add_child(_difficulty_overlay)
	_difficulty_overlay.difficulty_selected.connect(_on_difficulty_selected)


func _process(delta: float) -> void:
	_anim_time += delta
	queue_redraw()
	diagram_ctrl.queue_redraw()


func _draw() -> void:
	var vp_size := size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return

	var step := 64.0
	var grid_color := Color(0.117647, 0.160784, 0.231373, 0.22)
	var x := fmod(vp_size.x * 0.5, step)
	while x < vp_size.x:
		draw_line(Vector2(x, 0.0), Vector2(x, vp_size.y), grid_color, 1.0)
		x += step
	var y := fmod(vp_size.y * 0.5, step)
	while y < vp_size.y:
		draw_line(Vector2(0.0, y), Vector2(vp_size.x, y), grid_color, 1.0)
		y += step


func _style_ui() -> void:
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color("#0F172A")
	card_style.border_color = Color("#1E293B")
	card_style.set_border_width_all(2)
	card_style.set_corner_radius_all(16)
	card_panel.add_theme_stylebox_override("panel", card_style)

	var primary_normal := StyleBoxFlat.new()
	primary_normal.bg_color = Color("#0F172A")
	primary_normal.border_color = Color("#38BDF8")
	primary_normal.set_border_width_all(2)
	primary_normal.set_corner_radius_all(12)

	var primary_hover := primary_normal.duplicate()
	primary_hover.bg_color = Color("#1E293B")
	primary_hover.border_color = Color("#7DD3FC")

	var primary_pressed := primary_normal.duplicate()
	primary_pressed.bg_color = Color("#0284C7")
	primary_pressed.border_color = Color("#E0F2FE")

	next_btn.add_theme_stylebox_override("normal", primary_normal)
	next_btn.add_theme_stylebox_override("hover", primary_hover)
	next_btn.add_theme_stylebox_override("pressed", primary_pressed)
	next_btn.add_theme_stylebox_override("focus", primary_hover)
	next_btn.add_theme_color_override("font_color", Color("#F8FAFC"))
	next_btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	next_btn.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))

	var secondary_normal := primary_normal.duplicate()
	secondary_normal.border_color = Color("#475569")
	var secondary_hover := primary_hover.duplicate()
	secondary_hover.border_color = Color("#94A3B8")
	var secondary_disabled := secondary_normal.duplicate()
	secondary_disabled.bg_color = Color("#090E1A")
	secondary_disabled.border_color = Color("#1E293B")

	for btn: Button in [back_btn, menu_btn]:
		btn.add_theme_stylebox_override("normal", secondary_normal)
		btn.add_theme_stylebox_override("hover", secondary_hover)
		btn.add_theme_stylebox_override("pressed", primary_pressed)
		btn.add_theme_stylebox_override("focus", secondary_hover)
		btn.add_theme_stylebox_override("disabled", secondary_disabled)
		btn.add_theme_color_override("font_color", Color("#CBD5E1"))
		btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
		btn.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))
		btn.add_theme_color_override("font_disabled_color", Color("#475569"))


func _update_safe_area() -> void:
	var vp_size := get_viewport().get_visible_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return

	var left_inset := 24.0
	var right_inset := 24.0
	var top_inset := 20.0
	var bottom_inset := 24.0
	var win_size := Vector2(DisplayServer.window_get_size())
	if win_size.x > 0.0 and win_size.y > 0.0:
		var safe := DisplayServer.get_display_safe_area()
		if safe.size.x > 0 and safe.size.y > 0:
			var scale_x := vp_size.x / win_size.x
			var scale_y := vp_size.y / win_size.y
			left_inset = maxf(left_inset, float(safe.position.x) * scale_x + 12.0)
			var safe_right := float(win_size.x - safe.end.x)
			right_inset = maxf(right_inset, safe_right * scale_x + 12.0)
			top_inset = maxf(top_inset, float(safe.position.y) * scale_y + 12.0)
			var safe_bottom := float(win_size.y - safe.end.y)
			bottom_inset = maxf(bottom_inset, safe_bottom * scale_y + 12.0)

	root_vbox.offset_left = left_inset
	root_vbox.offset_right = -right_inset
	root_vbox.offset_top = top_inset
	root_vbox.offset_bottom = -bottom_inset


func _on_locale_changed(_new_locale: String) -> void:
	_update_page()


func _update_page() -> void:
	header_title.text = tr("TUT_HEADER")
	menu_btn.text = tr("TUT_MENU")
	page_label.text = "%d / %d" % [current_page + 1, TOTAL_PAGES]

	var page_num := current_page + 1
	title_label.text = tr("TUT_P%d_TITLE" % page_num)
	body_label.text = tr("TUT_P%d_BODY" % page_num)

	back_btn.text = tr("TUT_BACK")
	back_btn.disabled = (current_page == 0)
	next_btn.text = tr("TUT_START") if current_page == TOTAL_PAGES - 1 else tr("TUT_NEXT")

	diagram_ctrl.queue_redraw()
	dots_ctrl.queue_redraw()


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file(MENU_SCENE)


func _on_back_pressed() -> void:
	if current_page > 0:
		current_page -= 1
		_update_page()


func _on_next_pressed() -> void:
	if current_page < TOTAL_PAGES - 1:
		current_page += 1
		_update_page()
	else:
		_difficulty_overlay.open()


func _on_difficulty_selected(multiplier: float) -> void:
	get_tree().set_meta("difficulty_scale", multiplier)
	get_tree().change_scene_to_file(GAME_SCENE)


func _on_dots_draw() -> void:
	var s := dots_ctrl.size
	var spacing := 22.0
	var start_x := s.x * 0.5 - (TOTAL_PAGES - 1) * spacing * 0.5
	var y := s.y * 0.5
	for i in range(TOTAL_PAGES):
		var pos := Vector2(start_x + i * spacing, y)
		if i == current_page:
			dots_ctrl.draw_circle(pos, 6.0, Color("#38BDF8"))
		else:
			dots_ctrl.draw_circle(pos, 4.0, Color("#334155"))


func _on_diagram_draw() -> void:
	var s := diagram_ctrl.size
	if s.x <= 10.0 or s.y <= 10.0:
		return

	match current_page:
		0:
			_draw_placing_diagram(s)
		1:
			_draw_path_diagram(s)
		2:
			_draw_obstacle_diagram(s)
		3:
			_draw_towers_diagram(s)
		4:
			_draw_waves_diagram(s)
		5:
			_draw_features_diagram(s)


func _draw_mini_grid(origin: Vector2, cols: int, rows: int, cell_sz: float) -> void:
	var grid_rect := Rect2(origin, Vector2(cols * cell_sz, rows * cell_sz))
	diagram_ctrl.draw_rect(grid_rect, Color("#020617"), true)
	for c in range(cols + 1):
		var x := origin.x + c * cell_sz
		diagram_ctrl.draw_line(Vector2(x, origin.y), Vector2(x, origin.y + rows * cell_sz), Color("#1E293B"), 1.5)
	for r in range(rows + 1):
		var y := origin.y + r * cell_sz
		diagram_ctrl.draw_line(Vector2(origin.x, y), Vector2(origin.x + cols * cell_sz, y), Color("#1E293B"), 1.5)
	diagram_ctrl.draw_rect(grid_rect, Color("#334155"), false, 2.0)


func _draw_placing_diagram(s: Vector2) -> void:
	var font := get_theme_font("font")
	var cols := 5
	var rows := 3
	var cell_sz := minf((s.x - 40.0) / cols, (s.y - 105.0) / rows)
	cell_sz = clampf(cell_sz, 44.0, 74.0)
	var grid_w := cols * cell_sz
	var grid_h := rows * cell_sz
	var origin := Vector2((s.x - grid_w) * 0.5, 16.0)

	_draw_mini_grid(origin, cols, rows, cell_sz)

	var target_cell := Vector2(origin.x + 2.5 * cell_sz, origin.y + 1.5 * cell_sz)
	var pulse := 0.5 + 0.5 * sin(_anim_time * 3.0)
	var phase := fmod(_anim_time, 3.2)

	# Range circle & placed tower
	if phase > 1.1:
		diagram_ctrl.draw_circle(target_cell, cell_sz * 1.45, Color(0.219608, 0.741176, 0.972549, 0.08))
		diagram_ctrl.draw_arc(target_cell, cell_sz * 1.45, 0.0, TAU, 48, Color("#38BDF8", 0.45), 1.5)
		TowerButton.draw_symbol(diagram_ctrl, target_cell, "square", Color("#38BDF8"), cell_sz / 48.0)
	else:
		# Tap ripple on empty cell
		var tap_r := 10.0 + pulse * 14.0
		diagram_ctrl.draw_arc(target_cell, tap_r, 0.0, TAU, 32, Color("#38BDF8", 0.8), 2.0)
		diagram_ctrl.draw_string(font, target_cell + Vector2(-40.0, -cell_sz * 0.55), tr("TUT_TAP"), HORIZONTAL_ALIGNMENT_CENTER, 80.0, 14, Color("#7DD3FC"))

	# Mini build bar below grid
	var bar_y := origin.y + grid_h + 22.0
	var card_w := 68.0
	var card_h := 56.0
	var gap := 12.0
	var types := [TowerData.Type.PULSE, TowerData.Type.SNIPER, TowerData.Type.FROST]
	var total_bar_w := types.size() * card_w + (types.size() - 1) * gap
	var bar_x := (s.x - total_bar_w) * 0.5

	for i in range(types.size()):
		var cfg := TowerData.get_config(types[i])
		var rect := Rect2(bar_x + i * (card_w + gap), bar_y, card_w, card_h)
		var is_sel := (i == 0)
		diagram_ctrl.draw_rect(rect, Color("#1E293B") if is_sel else Color("#090E1A"), true)
		diagram_ctrl.draw_rect(rect, cfg["color"] if is_sel else Color("#334155"), false, 2.5 if is_sel else 1.5)
		TowerButton.draw_symbol(diagram_ctrl, rect.get_center(), cfg["shape"], cfg["color"], 0.72)


func _draw_path_diagram(s: Vector2) -> void:
	var font := get_theme_font("font")
	var cols := 6
	var rows := 4
	var cell_sz := minf((s.x - 40.0) / cols, (s.y - 32.0) / rows)
	cell_sz = clampf(cell_sz, 44.0, 68.0)
	var origin := Vector2((s.x - cols * cell_sz) * 0.5, (s.y - rows * cell_sz) * 0.5)

	_draw_mini_grid(origin, cols, rows, cell_sz)

	var spawn_pos := origin + Vector2(0.5 * cell_sz, 0.5 * cell_sz)
	var goal_pos := origin + Vector2(5.5 * cell_sz, 3.5 * cell_sz)

	# Spawn & Goal markers
	diagram_ctrl.draw_rect(Rect2(origin, Vector2(cell_sz, cell_sz)), Color("#10B981", 0.25), true)
	diagram_ctrl.draw_rect(Rect2(origin + Vector2(5 * cell_sz, 3 * cell_sz), Vector2(cell_sz, cell_sz)), Color("#EF4444", 0.25), true)
	diagram_ctrl.draw_string(font, spawn_pos + Vector2(-42.0, 5.0), tr("TUT_SPAWN"), HORIZONTAL_ALIGNMENT_CENTER, 84.0, 11, Color("#34D399"))
	diagram_ctrl.draw_string(font, goal_pos + Vector2(-42.0, 5.0), tr("TUT_GOAL"), HORIZONTAL_ALIGNMENT_CENTER, 84.0, 11, Color("#F87171"))

	# Maze towers forcing a winding path
	var tower_cells := [
		Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2),
		Vector2i(3, 1), Vector2i(3, 2), Vector2i(3, 3),
	]
	for tc: Vector2i in tower_cells:
		var center := origin + Vector2((tc.x + 0.5) * cell_sz, (tc.y + 0.5) * cell_sz)
		TowerButton.draw_symbol(diagram_ctrl, center, "square", Color("#38BDF8"), cell_sz / 52.0)

	# Winding path points
	var waypoints := [
		Vector2(0.5, 0.5), Vector2(0.5, 3.5), Vector2(2.5, 3.5),
		Vector2(2.5, 0.5), Vector2(4.5, 0.5), Vector2(4.5, 3.5), Vector2(5.5, 3.5)
	]
	var pts := PackedVector2Array()
	for wp: Vector2 in waypoints:
		pts.append(origin + wp * cell_sz)

	for i in range(pts.size() - 1):
		diagram_ctrl.draw_dashed_line(pts[i], pts[i + 1], Color("#38BDF8", 0.75), 3.0, 7.0)

	# Moving enemy dot along path
	var total_segs := pts.size() - 1
	var t := fmod(_anim_time * 0.85, float(total_segs))
	var seg_idx := mini(int(t), total_segs - 1)
	var frac := t - float(seg_idx)
	var enemy_pos := pts[seg_idx].lerp(pts[seg_idx + 1], frac)
	diagram_ctrl.draw_circle(enemy_pos, cell_sz * 0.22, Color("#F43F5E"))
	diagram_ctrl.draw_arc(enemy_pos, cell_sz * 0.22, 0.0, TAU, 24, Color.WHITE, 1.5)


func _draw_obstacle_diagram(s: Vector2) -> void:
	var font := get_theme_font("font")
	var cols := 5
	var rows := 3
	var cell_sz := minf((s.x - 40.0) / cols, (s.y - 60.0) / rows)
	cell_sz = clampf(cell_sz, 48.0, 74.0)
	var origin := Vector2((s.x - cols * cell_sz) * 0.5, (s.y - rows * cell_sz) * 0.5 + 10.0)

	_draw_mini_grid(origin, cols, rows, cell_sz)

	var phase := fmod(_anim_time, 3.6)
	var rock_cells := [Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1)]
	for rc: Vector2i in rock_cells:
		var top_left := origin + Vector2(rc.x * cell_sz, rc.y * cell_sz)
		var center := top_left + Vector2(cell_sz * 0.5, cell_sz * 0.5)
		var is_target := (rc == Vector2i(2, 1))

		if is_target and phase >= 2.2:
			# Cleared!
			diagram_ctrl.draw_rect(Rect2(top_left + Vector2(4, 4), Vector2(cell_sz - 8, cell_sz - 8)), Color("#10B981", 0.18), true)
			diagram_ctrl.draw_string(font, center + Vector2(-46.0, 5.0), tr("TUT_CLEARED"), HORIZONTAL_ALIGNMENT_CENTER, 92.0, 14, Color("#34D399"))
		else:
			var pad := cell_sz * 0.14
			var rock_rect := Rect2(top_left + Vector2(pad, pad), Vector2(cell_sz - pad * 2.0, cell_sz - pad * 2.0))
			diagram_ctrl.draw_rect(rock_rect, Color("#334155"), true)
			diagram_ctrl.draw_rect(rock_rect, Color("#64748B"), false, 2.0)
			if is_target and phase >= 0.9:
				var pulse := 0.5 + 0.5 * sin(_anim_time * 6.0)
				diagram_ctrl.draw_rect(Rect2(top_left + Vector2(2, 2), Vector2(cell_sz - 4, cell_sz - 4)), Color("#FACC15", 0.5 + 0.4 * pulse), false, 3.0)
				diagram_ctrl.draw_string(font, top_left + Vector2(-36.0, -10.0), tr("TUT_TAP_TWICE"), HORIZONTAL_ALIGNMENT_CENTER, cell_sz + 72.0, 15, Color("#FACC15"))


func _draw_towers_diagram(s: Vector2) -> void:
	var font := get_theme_font("font")
	var items := [
		{"type": TowerData.Type.PULSE, "key": "TUT_TOWER_PULSE"},
		{"type": TowerData.Type.SNIPER, "key": "TUT_TOWER_RAIL"},
		{"type": TowerData.Type.FROST, "key": "TUT_TOWER_FROST"},
		{"type": TowerData.Type.MINER, "key": "TUT_TOWER_MINER"},
		{"type": TowerData.Type.SMASH, "key": "TUT_TOWER_SMASH"},
		{"type": TowerData.Type.VOLT, "key": "TUT_TOWER_VOLT"},
		{"type": TowerData.Type.CRYO, "key": "TUT_TOWER_CRYO"},
		{"type": TowerData.Type.TITAN, "key": "TUT_TOWER_TITAN"},
		{"type": TowerData.Type.LASER, "key": "TUT_TOWER_LASER"},
		{"type": TowerData.Type.GATLING, "key": "TUT_TOWER_GATLING"},
	]

	var row_h := clampf((s.y - 16.0) / items.size(), 34.0, 74.0)
	var total_h := row_h * items.size()
	var start_y := (s.y - total_h) * 0.5
	var margin_x := 10.0
	var row_w := s.x - margin_x * 2.0

	for i in range(items.size()):
		var cfg := TowerData.get_config(items[i]["type"])
		var ry := start_y + i * row_h
		var row_rect := Rect2(margin_x, ry + 4.0, row_w, row_h - 8.0)

		diagram_ctrl.draw_rect(row_rect, Color("#090E1A"), true)
		diagram_ctrl.draw_rect(row_rect, Color("#1E293B"), false, 1.5)

		var icon_center := Vector2(margin_x + 32.0, ry + row_h * 0.5)
		TowerButton.draw_symbol(diagram_ctrl, icon_center, cfg["shape"], cfg["color"], 0.85)

		var text_x := margin_x + 68.0
		diagram_ctrl.draw_string(font, Vector2(text_x, ry + row_h * 0.44), cfg["name"], HORIZONTAL_ALIGNMENT_LEFT, row_w - 80.0, 18, cfg["color"])
		diagram_ctrl.draw_string(font, Vector2(text_x, ry + row_h * 0.76), tr(items[i]["key"]), HORIZONTAL_ALIGNMENT_LEFT, row_w - 80.0, 15, Color("#CBD5E1"))


func _draw_waves_diagram(s: Vector2) -> void:
	var font := get_theme_font("font")

	# Top mock control pills
	var pill_w := minf(140.0, (s.x - 48.0) / 3.0)
	var pill_h := 44.0
	var gap := 12.0
	var total_w := pill_w * 3.0 + gap * 2.0
	var start_x := (s.x - total_w) * 0.5
	var pill_y := s.y * 0.22

	var pills := [
		{"text": tr("HUD_START_WAVE"), "color": Color("#38BDF8")},
		{"text": tr("HUD_AUTO_ON"), "color": Color("#2DD4BF")},
		{"text": "2x", "color": Color("#C084FC")},
	]
	for i in range(pills.size()):
		var rect := Rect2(start_x + i * (pill_w + gap), pill_y, pill_w, pill_h)
		diagram_ctrl.draw_rect(rect, Color("#090E1A"), true)
		diagram_ctrl.draw_rect(rect, pills[i]["color"], false, 2.0)
		diagram_ctrl.draw_string(font, Vector2(rect.position.x + 4.0, rect.position.y + 28.0), pills[i]["text"], HORIZONTAL_ALIGNMENT_CENTER, pill_w - 8.0, 14, Color("#F8FAFC"))

	# Enemy showcase row below
	var enemy_y := s.y * 0.68
	var enemies := [
		{"label": "Normal", "color": Color("#F43F5E"), "r": 14.0},
		{"label": "Fast", "color": Color("#FACC15"), "r": 12.0},
		{"label": "Tank", "color": Color("#FB923C"), "r": 19.0},
		{"label": "BOSS", "color": Color("#A855F7"), "r": 25.0},
	]
	var step_x := (s.x - 60.0) / enemies.size()
	for i in range(enemies.size()):
		var cx := 30.0 + step_x * (i + 0.5)
		var pos := Vector2(cx, enemy_y)
		var r: float = enemies[i]["r"]
		var col: Color = enemies[i]["color"]
		diagram_ctrl.draw_circle(pos, r, col)
		diagram_ctrl.draw_arc(pos, r, 0.0, TAU, 32, Color.WHITE, 1.5)
		diagram_ctrl.draw_string(font, Vector2(cx - 40.0, enemy_y + r + 24.0), enemies[i]["label"], HORIZONTAL_ALIGNMENT_CENTER, 80.0, 14, Color("#CBD5E1"))


func _draw_features_diagram(s: Vector2) -> void:
	var font := get_theme_font("font")

	# Top row: Tower targeting modes (animated highlight)
	var target_keys := ["TARGET_FIRST", "TARGET_LAST", "TARGET_CLOSEST", "TARGET_WEAKEST"]
	var active_idx := int(floor(_anim_time / 1.1)) % target_keys.size()
	var pill_w := minf(116.0, (s.x - 60.0) / 4.0)
	var pill_h := 42.0
	var gap := 10.0
	var total_w := pill_w * 4.0 + gap * 3.0
	var start_x := (s.x - total_w) * 0.5
	var top_y := s.y * 0.24

	diagram_ctrl.draw_string(font, Vector2(0.0, top_y - 14.0), tr("BTN_TARGET"), HORIZONTAL_ALIGNMENT_CENTER, s.x, 15, Color("#38BDF8"))
	for i in range(target_keys.size()):
		var rect := Rect2(start_x + i * (pill_w + gap), top_y, pill_w, pill_h)
		var is_active := (i == active_idx)
		diagram_ctrl.draw_rect(rect, Color("#1E293B") if is_active else Color("#090E1A"), true)
		diagram_ctrl.draw_rect(rect, Color("#38BDF8") if is_active else Color("#334155"), false, 2.0)
		var text_col := Color.WHITE if is_active else Color("#94A3B8")
		diagram_ctrl.draw_string(font, Vector2(rect.position.x + 4.0, rect.position.y + 27.0), tr(target_keys[i]), HORIZONTAL_ALIGNMENT_CENTER, pill_w - 8.0, 14, text_col)

	# Bottom row: Difficulty tiers + Pause button
	var diffs := [
		{"text": "1x", "color": Color("#2DD4BF")},
		{"text": "1.5x", "color": Color("#38BDF8")},
		{"text": "2x", "color": Color("#F43F5E")},
		{"text": "2.5x", "color": Color("#A855F7")},
		{"text": "||", "color": Color("#FACC15")},
	]
	var badge_w := minf(84.0, (s.x - 72.0) / 5.0)
	var badge_h := 44.0
	var b_gap := 10.0
	var b_total_w := badge_w * 5.0 + b_gap * 4.0
	var b_start_x := (s.x - b_total_w) * 0.5
	var bot_y := s.y * 0.64

	for i in range(diffs.size()):
		var rect := Rect2(b_start_x + i * (badge_w + b_gap), bot_y, badge_w, badge_h)
		diagram_ctrl.draw_rect(rect, Color("#090E1A"), true)
		diagram_ctrl.draw_rect(rect, diffs[i]["color"], false, 2.0)
		diagram_ctrl.draw_string(font, Vector2(rect.position.x + 4.0, rect.position.y + 28.0), diffs[i]["text"], HORIZONTAL_ALIGNMENT_CENTER, badge_w - 8.0, 16, Color("#F8FAFC"))
