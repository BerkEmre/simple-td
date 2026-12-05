class_name DifficultyOverlay
extends Control

signal difficulty_selected(multiplier: float)
signal cancelled

@onready var panel: PanelContainer = $CenterContainer/Panel
@onready var title_label: Label = $CenterContainer/Panel/Margin/VBox/TitleLabel
@onready var subtitle_label: Label = $CenterContainer/Panel/Margin/VBox/SubtitleLabel
@onready var easy_btn: Button = $CenterContainer/Panel/Margin/VBox/EasyButton
@onready var normal_btn: Button = $CenterContainer/Panel/Margin/VBox/NormalButton
@onready var hard_btn: Button = $CenterContainer/Panel/Margin/VBox/HardButton
@onready var impossible_btn: Button = $CenterContainer/Panel/Margin/VBox/ImpossibleButton
@onready var cancel_btn: Button = $CenterContainer/Panel/Margin/VBox/CancelButton


func _ready() -> void:
	_style_ui()
	easy_btn.pressed.connect(func(): _select(1.0))
	normal_btn.pressed.connect(func(): _select(1.5))
	hard_btn.pressed.connect(func(): _select(2.0))
	impossible_btn.pressed.connect(func(): _select(2.5))
	cancel_btn.pressed.connect(_on_cancel_pressed)
	Localization.locale_changed.connect(_on_locale_changed)
	_apply_translations()
	visible = false


func open() -> void:
	_apply_translations()
	visible = true


func _select(multiplier: float) -> void:
	visible = false
	difficulty_selected.emit(multiplier)


func _on_cancel_pressed() -> void:
	visible = false
	cancelled.emit()


func _on_locale_changed(_new_locale: String) -> void:
	_apply_translations()


func _apply_translations() -> void:
	title_label.text = tr("DIFF_TITLE")
	subtitle_label.text = tr("DIFF_SUBTITLE")
	easy_btn.text = tr("DIFF_EASY")
	normal_btn.text = tr("DIFF_NORMAL")
	hard_btn.text = tr("DIFF_HARD")
	impossible_btn.text = tr("DIFF_IMPOSSIBLE")
	cancel_btn.text = tr("DIFF_CANCEL")


func _style_ui() -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#0F172A")
	panel_style.border_color = Color("#38BDF8")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(16)
	panel.add_theme_stylebox_override("panel", panel_style)

	_style_button(easy_btn, Color("#2DD4BF"), Color("#5EEAD4"), Color("#0D9488"))
	_style_button(normal_btn, Color("#38BDF8"), Color("#7DD3FC"), Color("#0284C7"))
	_style_button(hard_btn, Color("#F43F5E"), Color("#FB7185"), Color("#E11D48"))
	_style_button(impossible_btn, Color("#A855F7"), Color("#C084FC"), Color("#7E22CE"))
	_style_button(cancel_btn, Color("#475569"), Color("#94A3B8"), Color("#334155"))


func _style_button(btn: Button, border: Color, hover_border: Color, pressed_bg: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#090E1A")
	normal.border_color = border
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(12)

	var hover := normal.duplicate()
	hover.bg_color = Color("#1E293B")
	hover.border_color = hover_border

	var pressed := normal.duplicate()
	pressed.bg_color = pressed_bg
	pressed.border_color = Color.WHITE

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_color_override("font_color", Color("#F8FAFC"))
	btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	btn.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))
