class_name TowersOverlay
extends Control

signal loadout_saved

const LOADOUT_BUTTON_SCRIPT := preload("res://scripts/loadout_tower_button.gd")

@onready var panel: PanelContainer = $CenterContainer/Panel
@onready var title_label: Label = $CenterContainer/Panel/Margin/VBox/TitleLabel
@onready var subtitle_label: Label = $CenterContainer/Panel/Margin/VBox/SubtitleLabel
@onready var hint_label: Label = $CenterContainer/Panel/Margin/VBox/HintLabel
@onready var grid: GridContainer = $CenterContainer/Panel/Margin/VBox/TowersGrid
@onready var default_btn: Button = $CenterContainer/Panel/Margin/VBox/ButtonsRow/DefaultButton
@onready var done_btn: Button = $CenterContainer/Panel/Margin/VBox/ButtonsRow/DoneButton

var _selected: Array[TowerData.Type] = []
var _cards: Dictionary = {}


func _ready() -> void:
	_style_ui()
	_build_cards()
	default_btn.pressed.connect(_on_default_pressed)
	done_btn.pressed.connect(_on_done_pressed)
	Localization.locale_changed.connect(_on_locale_changed)
	_apply_translations()
	visible = false


func open() -> void:
	_selected = TowerData.get_selected_loadout()
	hint_label.text = ""
	_refresh_cards()
	_apply_translations()
	visible = true


func _build_cards() -> void:
	for t_type in TowerData.get_all_types():
		var card := LOADOUT_BUTTON_SCRIPT.new() as LoadoutTowerButton
		card.custom_minimum_size = Vector2(268, 84)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.flat = true
		grid.add_child(card)
		card.setup(t_type)
		card.pressed.connect(func(): _on_card_pressed(t_type))
		_cards[t_type] = card


func _on_card_pressed(t_type: TowerData.Type) -> void:
	hint_label.text = ""
	if _selected.has(t_type):
		if _selected.size() <= 1:
			hint_label.text = tr("TOWERS_MIN_ONE")
			return
		_selected.erase(t_type)
	else:
		if _selected.size() >= TowerData.MAX_LOADOUT:
			hint_label.text = tr("TOWERS_MAX_REACHED")
			return
		_selected.append(t_type)

	_refresh_cards()
	_apply_translations()


func _on_default_pressed() -> void:
	_selected = TowerData.DEFAULT_LOADOUT.duplicate()
	hint_label.text = ""
	_refresh_cards()
	_apply_translations()


func _on_done_pressed() -> void:
	TowerData.save_selected_loadout(_selected)
	visible = false
	loadout_saved.emit()


func _refresh_cards() -> void:
	var at_limit := _selected.size() >= TowerData.MAX_LOADOUT
	for t_type in _cards:
		var card: LoadoutTowerButton = _cards[t_type]
		card.set_picked(_selected.has(t_type), at_limit)


func _on_locale_changed(_new_locale: String) -> void:
	_apply_translations()
	for card in _cards.values():
		card.queue_redraw()


func _apply_translations() -> void:
	title_label.text = tr("TOWERS_TITLE")
	subtitle_label.text = tr("TOWERS_SUBTITLE") % [_selected.size(), TowerData.MAX_LOADOUT]
	default_btn.text = tr("TOWERS_DEFAULT")
	done_btn.text = tr("TOWERS_DONE")


func _style_ui() -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#0F172A")
	panel_style.border_color = Color("#38BDF8")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(16)
	panel.add_theme_stylebox_override("panel", panel_style)

	_style_button(default_btn, Color("#475569"), Color("#94A3B8"), Color("#334155"))
	_style_button(done_btn, Color("#2DD4BF"), Color("#5EEAD4"), Color("#0D9488"))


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
