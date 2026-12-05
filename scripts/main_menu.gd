extends Control

const GAME_SCENE := "res://scenes/main.tscn"
const TUTORIAL_SCENE := "res://scenes/tutorial.tscn"
const DIFFICULTY_OVERLAY_SCENE := preload("res://scenes/difficulty_overlay.tscn")
const TOWERS_OVERLAY_SCENE := preload("res://scenes/towers_overlay.tscn")

@onready var center_container: CenterContainer = $CenterContainer
@onready var menu_vbox: VBoxContainer = $CenterContainer/MenuVBox
@onready var subtitle_label: Label = $CenterContainer/MenuVBox/TitleBox/SubtitleLabel
@onready var new_game_btn: Button = $CenterContainer/MenuVBox/ButtonsBox/NewGameButton
@onready var towers_btn: Button = $CenterContainer/MenuVBox/ButtonsBox/TowersButton
@onready var tutorial_btn: Button = $CenterContainer/MenuVBox/ButtonsBox/TutorialButton
@onready var language_btn: Button = $CenterContainer/MenuVBox/ButtonsBox/LanguageButton
@onready var high_scores_panel: PanelContainer = $CenterContainer/MenuVBox/HighScoresPanel
@onready var high_scores_title_label: Label = $CenterContainer/MenuVBox/HighScoresPanel/Margin/VBox/TitleLabel
@onready var easy_score_label: Label = $CenterContainer/MenuVBox/HighScoresPanel/Margin/VBox/ScoresGrid/EasyScoreLabel
@onready var normal_score_label: Label = $CenterContainer/MenuVBox/HighScoresPanel/Margin/VBox/ScoresGrid/NormalScoreLabel
@onready var hard_score_label: Label = $CenterContainer/MenuVBox/HighScoresPanel/Margin/VBox/ScoresGrid/HardScoreLabel
@onready var impossible_score_label: Label = $CenterContainer/MenuVBox/HighScoresPanel/Margin/VBox/ScoresGrid/ImpossibleScoreLabel

var _pulse_time := 0.0
var _difficulty_overlay: DifficultyOverlay = null
var _towers_overlay: TowersOverlay = null


func _ready() -> void:
	Engine.time_scale = 1.0
	_style_buttons()
	new_game_btn.pressed.connect(_on_new_game_pressed)
	towers_btn.pressed.connect(_on_towers_pressed)
	tutorial_btn.pressed.connect(_on_tutorial_pressed)
	language_btn.pressed.connect(_on_language_pressed)

	_difficulty_overlay = DIFFICULTY_OVERLAY_SCENE.instantiate() as DifficultyOverlay
	add_child(_difficulty_overlay)
	_difficulty_overlay.difficulty_selected.connect(_on_difficulty_selected)

	_towers_overlay = TOWERS_OVERLAY_SCENE.instantiate() as TowersOverlay
	add_child(_towers_overlay)

	_update_safe_area()
	get_viewport().size_changed.connect(_update_safe_area)

	Localization.locale_changed.connect(_on_locale_changed)
	_apply_translations()


func _process(delta: float) -> void:
	_pulse_time += delta
	queue_redraw()


func _draw() -> void:
	var vp_size := size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return

	# Subtle tactical grid
	var step := 64.0
	var grid_color := Color(0.117647, 0.160784, 0.231373, 0.28)
	var x := fmod(vp_size.x * 0.5, step)
	while x < vp_size.x:
		draw_line(Vector2(x, 0.0), Vector2(x, vp_size.y), grid_color, 1.0)
		x += step
	var y := fmod(vp_size.y * 0.5, step)
	while y < vp_size.y:
		draw_line(Vector2(0.0, y), Vector2(vp_size.x, y), grid_color, 1.0)
		y += step

	# Subtle pulsing radar rings behind the logo
	var center := Vector2(vp_size.x * 0.5, vp_size.y * 0.36)
	var pulse := 0.5 + 0.5 * sin(_pulse_time * 1.6)
	draw_arc(center, 180.0 + pulse * 14.0, 0.0, TAU, 64, Color(0.219608, 0.741176, 0.972549, 0.12), 2.0)
	draw_arc(center, 250.0 - pulse * 10.0, 0.0, TAU, 64, Color(0.752941, 0.517647, 0.988235, 0.08), 1.5)


func _style_buttons() -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#0F172A")
	normal.border_color = Color("#38BDF8")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(12)

	var hover := normal.duplicate()
	hover.bg_color = Color("#1E293B")
	hover.border_color = Color("#7DD3FC")

	var pressed := normal.duplicate()
	pressed.bg_color = Color("#0284C7")
	pressed.border_color = Color("#E0F2FE")

	new_game_btn.add_theme_stylebox_override("normal", normal)
	new_game_btn.add_theme_stylebox_override("hover", hover)
	new_game_btn.add_theme_stylebox_override("pressed", pressed)
	new_game_btn.add_theme_stylebox_override("focus", hover)
	new_game_btn.add_theme_color_override("font_color", Color("#F8FAFC"))
	new_game_btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	new_game_btn.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))

	var towers_normal := normal.duplicate()
	towers_normal.border_color = Color("#818CF8")
	var towers_hover := hover.duplicate()
	towers_hover.border_color = Color("#A5B4FC")
	towers_btn.add_theme_stylebox_override("normal", towers_normal)
	towers_btn.add_theme_stylebox_override("hover", towers_hover)
	towers_btn.add_theme_stylebox_override("pressed", pressed)
	towers_btn.add_theme_stylebox_override("focus", towers_hover)
	towers_btn.add_theme_color_override("font_color", Color("#F8FAFC"))
	towers_btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	towers_btn.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))

	var tut_normal := normal.duplicate()
	tut_normal.border_color = Color("#2DD4BF")
	var tut_hover := hover.duplicate()
	tut_hover.border_color = Color("#5EEAD4")
	tutorial_btn.add_theme_stylebox_override("normal", tut_normal)
	tutorial_btn.add_theme_stylebox_override("hover", tut_hover)
	tutorial_btn.add_theme_stylebox_override("pressed", pressed)
	tutorial_btn.add_theme_stylebox_override("focus", tut_hover)
	tutorial_btn.add_theme_color_override("font_color", Color("#F8FAFC"))
	tutorial_btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	tutorial_btn.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))

	var lang_normal := normal.duplicate()
	lang_normal.border_color = Color("#475569")
	var lang_hover := hover.duplicate()
	lang_hover.border_color = Color("#94A3B8")
	language_btn.add_theme_stylebox_override("normal", lang_normal)
	language_btn.add_theme_stylebox_override("hover", lang_hover)
	language_btn.add_theme_stylebox_override("pressed", pressed)
	language_btn.add_theme_stylebox_override("focus", lang_hover)
	language_btn.add_theme_color_override("font_color", Color("#CBD5E1"))
	language_btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	language_btn.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))

	var hs_style := StyleBoxFlat.new()
	hs_style.bg_color = Color("#0F172A", 0.9)
	hs_style.border_color = Color("#334155")
	hs_style.set_border_width_all(2)
	hs_style.set_corner_radius_all(12)
	high_scores_panel.add_theme_stylebox_override("panel", hs_style)


func _update_safe_area() -> void:
	var vp_size := get_viewport().get_visible_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return

	var top_inset := 24.0
	var bottom_inset := 24.0
	var win_size := Vector2(DisplayServer.window_get_size())
	if win_size.x > 0.0 and win_size.y > 0.0:
		var safe := DisplayServer.get_display_safe_area()
		if safe.size.x > 0 and safe.size.y > 0:
			var scale_y := vp_size.y / win_size.y
			top_inset = maxf(top_inset, float(safe.position.y) * scale_y + 16.0)
			var safe_bottom := float(win_size.y - safe.end.y)
			bottom_inset = maxf(bottom_inset, safe_bottom * scale_y + 16.0)

	center_container.offset_top = top_inset
	center_container.offset_bottom = -bottom_inset


func _on_new_game_pressed() -> void:
	_difficulty_overlay.open()


func _on_towers_pressed() -> void:
	_towers_overlay.open()


func _on_difficulty_selected(multiplier: float) -> void:
	new_game_btn.disabled = true
	towers_btn.disabled = true
	tutorial_btn.disabled = true
	get_tree().set_meta("difficulty_scale", multiplier)
	get_tree().change_scene_to_file(GAME_SCENE)


func _on_tutorial_pressed() -> void:
	new_game_btn.disabled = true
	towers_btn.disabled = true
	tutorial_btn.disabled = true
	get_tree().change_scene_to_file(TUTORIAL_SCENE)


func _on_language_pressed() -> void:
	Localization.toggle_locale()


func _on_locale_changed(_new_locale: String) -> void:
	_apply_translations()


func _apply_translations() -> void:
	subtitle_label.text = tr("MENU_SUBTITLE")
	new_game_btn.text = tr("MENU_NEW_GAME")
	towers_btn.text = tr("MENU_TOWERS")
	tutorial_btn.text = tr("MENU_TUTORIAL")
	language_btn.text = tr("MENU_LANGUAGE")
	_refresh_high_scores()


func _refresh_high_scores() -> void:
	high_scores_title_label.text = tr("HIGH_SCORES_TITLE")
	easy_score_label.text = tr("HIGH_SCORE_ENTRY") % [tr("DIFF_EASY"), HighScores.get_high_score(1.0)]
	normal_score_label.text = tr("HIGH_SCORE_ENTRY") % [tr("DIFF_NORMAL"), HighScores.get_high_score(1.5)]
	hard_score_label.text = tr("HIGH_SCORE_ENTRY") % [tr("DIFF_HARD"), HighScores.get_high_score(2.0)]
	impossible_score_label.text = tr("HIGH_SCORE_ENTRY") % [tr("DIFF_IMPOSSIBLE"), HighScores.get_high_score(2.5)]
