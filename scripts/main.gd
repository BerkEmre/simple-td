extends Node2D

const TOWER_SCENE := preload("res://scenes/tower.tscn")
const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const PLACEMENT_PREVIEW_SCRIPT := preload("res://scripts/placement_preview.gd")
const TRASH_DROP_ZONE_SCRIPT := preload("res://scripts/trash_drop_zone.gd")
const AUTO_WAVE_DELAY := 2.0
const BOSS_WAVE_INTERVAL := 10
const OBSTACLE_CLEAR_COST := 30

@onready var grid_manager: GridManager = $GridManager
@onready var towers_container: Node2D = $Entities/Towers
@onready var enemies_container: Node2D = $Entities/Enemies
@onready var projectiles_container: Node2D = $Entities/Projectiles

@onready var top_bar: VBoxContainer = $UI/TopBar
@onready var lives_label: Label = $UI/TopBar/StatsRow/LivesLabel
@onready var gold_label: Label = $UI/TopBar/StatsRow/GoldLabel
@onready var wave_label: Label = $UI/TopBar/StatsRow/WaveLabel
@onready var status_label: Label = $UI/TopBar/StatusLabel
@onready var start_wave_btn: Button = $UI/TopBar/ControlsRow/StartWaveButton
@onready var auto_wave_btn: Button = $UI/TopBar/ControlsRow/AutoWaveButton
@onready var speed_btn: Button = $UI/TopBar/ControlsRow/SpeedButton
@onready var lang_btn: Button = $UI/TopBar/ControlsRow/LangButton
@onready var pause_btn: Button = $UI/TopBar/ControlsRow/PauseButton

@onready var bottom_bar: Control = $UI/BottomBar
@onready var build_bar: ScrollContainer = $UI/BottomBar/BuildBar
@onready var pulse_btn: TowerButton = $UI/BottomBar/BuildBar/Buttons/PulseButton
@onready var sniper_btn: TowerButton = $UI/BottomBar/BuildBar/Buttons/SniperButton
@onready var frost_btn: TowerButton = $UI/BottomBar/BuildBar/Buttons/FrostButton
@onready var miner_btn: TowerButton = $UI/BottomBar/BuildBar/Buttons/MinerButton
@onready var smash_btn: TowerButton = $UI/BottomBar/BuildBar/Buttons/SmashButton
@onready var volt_btn: TowerButton = $UI/BottomBar/BuildBar/Buttons/VoltButton
@onready var cryo_btn: TowerButton = $UI/BottomBar/BuildBar/Buttons/CryoButton
@onready var titan_btn: TowerButton = $UI/BottomBar/BuildBar/Buttons/TitanButton
@onready var laser_btn: TowerButton = $UI/BottomBar/BuildBar/Buttons/LaserButton
@onready var gatling_btn: TowerButton = $UI/BottomBar/BuildBar/Buttons/GatlingButton

@onready var inspect_bar: HBoxContainer = $UI/BottomBar/InspectBar
@onready var inspect_info_card: TowerInfoCard = $UI/BottomBar/InspectBar/InfoCard
@onready var target_btn: ActionButton = $UI/BottomBar/InspectBar/TargetButton
@onready var upgrade_btn: ActionButton = $UI/BottomBar/InspectBar/UpgradeButton
@onready var sell_btn: ActionButton = $UI/BottomBar/InspectBar/SellButton
@onready var close_inspect_btn: ActionButton = $UI/BottomBar/InspectBar/CloseButton

@onready var game_over_panel: PanelContainer = $UI/GameOverPanel
@onready var game_over_title_label: Label = $UI/GameOverPanel/VBox/TitleLabel
@onready var game_over_label: Label = $UI/GameOverPanel/VBox/SummaryLabel
@onready var continue_ad_btn: Button = $UI/GameOverPanel/VBox/ContinueAdButton
@onready var restart_btn: Button = $UI/GameOverPanel/VBox/RestartButton
@onready var game_over_main_menu_btn: Button = $UI/GameOverPanel/VBox/MainMenuButton

@onready var pause_overlay: Control = $UI/PauseOverlay
@onready var pause_panel: PanelContainer = $UI/PauseOverlay/CenterContainer/Panel
@onready var pause_title_label: Label = $UI/PauseOverlay/CenterContainer/Panel/Margin/VBox/TitleLabel
@onready var pause_high_score_label: Label = $UI/PauseOverlay/CenterContainer/Panel/Margin/VBox/HighScoreLabel
@onready var pause_resume_btn: Button = $UI/PauseOverlay/CenterContainer/Panel/Margin/VBox/ResumeButton
@onready var pause_restart_btn: Button = $UI/PauseOverlay/CenterContainer/Panel/Margin/VBox/RestartButton
@onready var pause_main_menu_btn: Button = $UI/PauseOverlay/CenterContainer/Panel/Margin/VBox/MainMenuButton

@onready var confirm_overlay: Control = $UI/ConfirmOverlay
@onready var confirm_panel: PanelContainer = $UI/ConfirmOverlay/CenterContainer/Panel
@onready var confirm_title_label: Label = $UI/ConfirmOverlay/CenterContainer/Panel/Margin/VBox/TitleLabel
@onready var confirm_message_label: Label = $UI/ConfirmOverlay/CenterContainer/Panel/Margin/VBox/MessageLabel
@onready var confirm_cancel_btn: Button = $UI/ConfirmOverlay/CenterContainer/Panel/Margin/VBox/ButtonsRow/CancelButton
@onready var confirm_yes_btn: Button = $UI/ConfirmOverlay/CenterContainer/Panel/Margin/VBox/ButtonsRow/YesButton

var gold := 100
var lives := 20
var wave := 0
var game_speed := 1.0
var difficulty_scale := 1.0
var is_game_over := false
var has_used_continue_ad := false

enum ConfirmAction { NONE, SELL, RESTART, MAIN_MENU }

var selected_build_type := TowerData.Type.PULSE
var build_buttons: Dictionary = {}
var selected_tower: Tower = null
var _pending_confirm_action := ConfirmAction.NONE
var _was_paused_before_confirm := false

var spawn_queue: Array[Enemy.Kind] = []
var spawn_timer := 0.0
var wave_active := false
var auto_wave := false
var auto_wave_timer := 0.0
var status_clear_timer := 0.0

var placement_preview: PlacementPreview = null
var trash_drop_zone: TrashDropZone = null
var _pointer_down := false
var _active_touch_idx := -1
var _is_placing_drag := false
var _pending_tap_cell := Vector2i(-1, -1)
var _drag_cell := Vector2i(-1, -1)


func _ready() -> void:
	Engine.time_scale = 1.0
	difficulty_scale = float(get_tree().get_meta("difficulty_scale", 1.0))
	grid_manager.path_updated.connect(_on_path_updated)

	placement_preview = PLACEMENT_PREVIEW_SCRIPT.new() as PlacementPreview
	placement_preview.z_index = 10
	placement_preview.visible = false
	add_child(placement_preview)

	trash_drop_zone = TRASH_DROP_ZONE_SCRIPT.new() as TrashDropZone
	trash_drop_zone.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bottom_bar.add_child(trash_drop_zone)

	start_wave_btn.pressed.connect(_on_start_wave_pressed)
	auto_wave_btn.toggled.connect(_on_auto_wave_toggled)
	speed_btn.pressed.connect(_on_speed_pressed)
	lang_btn.pressed.connect(func(): Localization.toggle_locale())
	pause_btn.pressed.connect(_on_pause_pressed)
	Localization.locale_changed.connect(_on_locale_changed)

	var loadout := TowerData.get_selected_loadout()
	build_buttons = {
		TowerData.Type.PULSE: pulse_btn,
		TowerData.Type.SNIPER: sniper_btn,
		TowerData.Type.FROST: frost_btn,
		TowerData.Type.MINER: miner_btn,
		TowerData.Type.SMASH: smash_btn,
		TowerData.Type.VOLT: volt_btn,
		TowerData.Type.CRYO: cryo_btn,
		TowerData.Type.TITAN: titan_btn,
		TowerData.Type.LASER: laser_btn,
		TowerData.Type.GATLING: gatling_btn,
	}
	for t_type in build_buttons:
		var btn: TowerButton = build_buttons[t_type]
		btn.setup(t_type)
		btn.visible = loadout.has(t_type)
		btn.pressed.connect(func(): _select_build_type(t_type))

	target_btn.setup(ActionButton.Kind.TARGET)
	upgrade_btn.setup(ActionButton.Kind.UPGRADE)
	sell_btn.setup(ActionButton.Kind.SELL)
	close_inspect_btn.setup(ActionButton.Kind.CLOSE)

	target_btn.pressed.connect(_on_target_mode_pressed)
	upgrade_btn.pressed.connect(_on_upgrade_pressed)
	sell_btn.pressed.connect(_on_sell_pressed)
	close_inspect_btn.pressed.connect(_deselect_tower)
	continue_ad_btn.pressed.connect(_on_continue_ad_pressed)
	restart_btn.pressed.connect(_on_restart_pressed)
	game_over_main_menu_btn.pressed.connect(_on_game_over_main_menu_pressed)
	AdManager.rewarded_ready_changed.connect(_on_rewarded_ready_changed)
	pause_resume_btn.pressed.connect(_on_pause_resume_pressed)
	pause_restart_btn.pressed.connect(_on_pause_restart_pressed)
	pause_main_menu_btn.pressed.connect(_on_pause_main_menu_pressed)
	confirm_cancel_btn.pressed.connect(_on_confirm_cancel_pressed)
	confirm_yes_btn.pressed.connect(_on_confirm_yes_pressed)

	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	confirm_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	_style_pause_menu()
	_style_confirm_menu()

	game_over_panel.visible = false
	pause_overlay.visible = false
	confirm_overlay.visible = false
	inspect_bar.visible = false
	_select_build_type(loadout[0])
	_refresh_hud()
	_update_responsive_layout()
	_update_responsive_layout.call_deferred()
	get_viewport().size_changed.connect(_update_responsive_layout)


func _update_responsive_layout() -> void:
	var vp_size := get_viewport().get_visible_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return

	var left_inset := 24.0
	var right_inset := 24.0
	var top_inset := 14.0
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
			top_inset = maxf(top_inset, float(safe.position.y) * scale_y + 8.0)
			var safe_bottom := float(win_size.y - safe.end.y)
			bottom_inset = maxf(bottom_inset, safe_bottom * scale_y + 12.0)

	var top_bar_height := maxf(132.0, top_bar.get_combined_minimum_size().y)
	const BOTTOM_BAR_HEIGHT := 136.0
	top_bar.offset_left = left_inset
	top_bar.offset_right = -right_inset
	top_bar.offset_top = top_inset
	top_bar.offset_bottom = top_inset + top_bar_height
	bottom_bar.offset_left = left_inset
	bottom_bar.offset_right = -right_inset
	bottom_bar.offset_bottom = -bottom_inset
	bottom_bar.offset_top = -(bottom_inset + BOTTOM_BAR_HEIGHT)

	var avail_top := top_inset + top_bar_height + 10.0
	var avail_bottom := vp_size.y - bottom_inset - BOTTOM_BAR_HEIGHT - 10.0
	var avail_h := maxf(100.0, avail_bottom - avail_top)
	var grid_w := float(GridManager.COLS * GridManager.CELL_SIZE)
	var grid_h := float(GridManager.ROWS * GridManager.CELL_SIZE)
	var new_grid_pos := Vector2(
		(vp_size.x - grid_w) * 0.5,
		avail_top + maxf(0.0, (avail_h - grid_h) * 0.5)
	)
	var delta_pos := new_grid_pos - grid_manager.position
	if not delta_pos.is_zero_approx():
		grid_manager.position = new_grid_pos
		for container in [towers_container, enemies_container, projectiles_container]:
			for child in container.get_children():
				if child is Node2D:
					child.position += delta_pos
		if enemies_container.get_child_count() > 0:
			_on_path_updated()


func _exit_tree() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if not is_game_over and not get_tree().paused and is_inside_tree():
			_on_pause_pressed()


func _process(delta: float) -> void:
	if is_game_over:
		return

	if status_clear_timer > 0.0:
		status_clear_timer -= delta / maxf(Engine.time_scale, 0.1)
		if status_clear_timer <= 0.0:
			status_label.text = ""

	if wave_active:
		if not spawn_queue.is_empty():
			spawn_timer -= delta
			if spawn_timer <= 0.0:
				var next_kind: Enemy.Kind = spawn_queue.pop_front()
				_spawn_enemy(next_kind)
				spawn_timer = maxf(0.28, 0.72 - wave * 0.025)
		elif enemies_container.get_child_count() == 0:
			_on_wave_cleared()
	elif auto_wave and auto_wave_timer > 0.0:
		var prev_sec := ceili(auto_wave_timer)
		auto_wave_timer -= delta
		if auto_wave_timer <= 0.0:
			_start_next_wave()
		elif ceili(auto_wave_timer) != prev_sec:
			_refresh_start_wave_button()

	if _is_placing_drag and not trash_drop_zone.is_hovered:
		_refresh_placement_preview()


func _unhandled_input(event: InputEvent) -> void:
	if is_game_over or get_tree().paused or _pointer_down:
		return

	var pos := Vector2.ZERO
	var touch_idx := 0
	var pressed := false

	if event is InputEventScreenTouch and event.pressed:
		pos = event.position
		touch_idx = event.index
		pressed = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pos = event.position
		pressed = true

	if not pressed:
		return

	var cell := grid_manager.world_to_cell(pos)
	if not grid_manager.is_in_bounds(cell):
		return

	_pointer_down = true
	_active_touch_idx = touch_idx
	get_viewport().set_input_as_handled()

	if selected_tower != null or grid_manager.has_tower(cell) or grid_manager.has_obstacle(cell):
		_pending_tap_cell = cell
		_is_placing_drag = false
	else:
		_pending_tap_cell = Vector2i(-1, -1)
		_start_placement_drag(pos)


func _input(event: InputEvent) -> void:
	if not _pointer_down:
		return
	if is_game_over or get_tree().paused:
		_cancel_placement_drag()
		return

	var is_drag := false
	var is_release := false
	var pos := Vector2.ZERO

	if event is InputEventScreenDrag and event.index == _active_touch_idx:
		is_drag = true
		pos = event.position
	elif event is InputEventScreenTouch and not event.pressed and event.index == _active_touch_idx:
		is_release = true
		pos = event.position
	elif event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		is_drag = true
		pos = event.position
	elif event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		is_release = true
		pos = event.position

	if is_drag:
		get_viewport().set_input_as_handled()
		if not _is_placing_drag:
			if selected_tower == null:
				var moved_cell := grid_manager.world_to_cell(pos)
				if moved_cell != _pending_tap_cell:
					_pending_tap_cell = Vector2i(-1, -1)
					_start_placement_drag(pos)
		else:
			_update_placement_drag(pos)
	elif is_release:
		get_viewport().set_input_as_handled()
		_pointer_down = false
		_active_touch_idx = -1
		if _is_placing_drag:
			_finish_placement_drag(pos)
		elif _pending_tap_cell != Vector2i(-1, -1):
			var tapped := _pending_tap_cell
			_pending_tap_cell = Vector2i(-1, -1)
			_on_cell_tapped(tapped)


func _pointer_to_placement_cell(screen_pos: Vector2) -> Vector2i:
	var cfg := TowerData.get_config(selected_build_type)
	var footprint: int = cfg.get("footprint", 1)
	var local_pos := grid_manager.to_local(screen_pos)
	if footprint > 1:
		var offset := GridManager.CELL_SIZE * (footprint - 1) * 0.5
		local_pos -= Vector2(offset, offset)
	return grid_manager.local_to_cell(local_pos)


func _is_over_trash(screen_pos: Vector2) -> bool:
	return trash_drop_zone.get_global_rect().grow(8.0).has_point(screen_pos)


func _start_placement_drag(screen_pos: Vector2) -> void:
	_is_placing_drag = true
	grid_manager.set_selected_obstacle(Vector2i(-1, -1))
	build_bar.visible = false
	trash_drop_zone.visible = true
	trash_drop_zone.set_hovered(false)
	_update_placement_drag(screen_pos)


func _update_placement_drag(screen_pos: Vector2) -> void:
	var over_trash := _is_over_trash(screen_pos)
	trash_drop_zone.set_hovered(over_trash)
	if over_trash:
		placement_preview.hide_preview()
		return
	_drag_cell = _pointer_to_placement_cell(screen_pos)
	_refresh_placement_preview()


func _refresh_placement_preview() -> void:
	if not _is_placing_drag or trash_drop_zone.is_hovered:
		return
	var cfg := TowerData.get_config(selected_build_type)
	var cost: int = cfg["cost"]
	var footprint: int = cfg.get("footprint", 1)
	var valid := gold >= cost and grid_manager.can_place_tower(_drag_cell, enemies_container.get_children(), footprint)
	var world_center := grid_manager.get_footprint_world_center(_drag_cell, footprint)
	placement_preview.show_preview(world_center, selected_build_type, valid, footprint)


func _finish_placement_drag(screen_pos: Vector2) -> void:
	var over_trash := _is_over_trash(screen_pos)
	var target_cell := _drag_cell if over_trash else _pointer_to_placement_cell(screen_pos)
	_cancel_placement_drag()
	if over_trash:
		return
	_try_place_tower(target_cell)


func _cancel_placement_drag() -> void:
	_pointer_down = false
	_active_touch_idx = -1
	_is_placing_drag = false
	_pending_tap_cell = Vector2i(-1, -1)
	if is_instance_valid(placement_preview):
		placement_preview.hide_preview()
	if is_instance_valid(trash_drop_zone):
		trash_drop_zone.set_hovered(false)
		trash_drop_zone.visible = false
	if selected_tower == null and is_instance_valid(build_bar):
		build_bar.visible = true


func _select_build_type(tower_type: TowerData.Type) -> void:
	selected_build_type = tower_type
	_deselect_tower()
	grid_manager.set_selected_obstacle(Vector2i(-1, -1))
	for t_type in build_buttons:
		var btn: TowerButton = build_buttons[t_type]
		btn.button_pressed = (tower_type == t_type)


func _on_cell_tapped(cell: Vector2i) -> void:
	if is_game_over:
		return

	if grid_manager.has_obstacle(cell):
		if selected_tower != null:
			_deselect_tower()
		_on_obstacle_tapped(cell)
		return

	grid_manager.set_selected_obstacle(Vector2i(-1, -1))

	if grid_manager.has_tower(cell):
		var tapped_tower := grid_manager.get_tower(cell) as Tower
		if tapped_tower == selected_tower:
			_deselect_tower()
		else:
			_select_tower(tapped_tower)
		return

	if selected_tower != null:
		_deselect_tower()
		return

	_try_place_tower(cell)


func _on_obstacle_tapped(cell: Vector2i) -> void:
	if grid_manager.selected_obstacle_cell != cell:
		grid_manager.set_selected_obstacle(cell)
		_show_status(tr("STATUS_CLEAR_CONFIRM") % OBSTACLE_CLEAR_COST)
		return

	if gold < OBSTACLE_CLEAR_COST:
		grid_manager.flash_invalid(cell)
		_show_status(tr("STATUS_CLEAR_NEED_GOLD") % OBSTACLE_CLEAR_COST)
		return

	gold -= OBSTACLE_CLEAR_COST
	grid_manager.remove_obstacle(cell)
	_show_status(tr("STATUS_CLEARED") % OBSTACLE_CLEAR_COST)
	_refresh_hud()


func _try_place_tower(cell: Vector2i) -> void:
	var cfg := TowerData.get_config(selected_build_type)
	var cost: int = cfg["cost"]
	var footprint: int = cfg.get("footprint", 1)
	if gold < cost:
		_show_status(tr("STATUS_NOT_ENOUGH_GOLD") % cost)
		return

	var active_enemies := enemies_container.get_children()
	if not grid_manager.can_place_tower(cell, active_enemies, footprint):
		for c in grid_manager.get_footprint_cells(cell, footprint):
			if grid_manager.is_in_bounds(c):
				grid_manager.flash_invalid(c)
				break
		_show_status(tr("STATUS_PATH_BLOCKED"))
		return

	gold -= cost
	var tower := TOWER_SCENE.instantiate() as Tower
	towers_container.add_child(tower)
	tower.global_position = grid_manager.get_footprint_world_center(cell, footprint)
	tower.setup(cell, selected_build_type, projectiles_container)
	grid_manager.place_tower(cell, tower, footprint)
	_refresh_hud()


func _select_tower(tower: Tower) -> void:
	if is_instance_valid(selected_tower):
		selected_tower.set_selected(false)
	selected_tower = tower
	selected_tower.set_selected(true)
	build_bar.visible = false
	inspect_bar.visible = true
	_refresh_inspect_bar()


func _deselect_tower() -> void:
	if is_instance_valid(selected_tower):
		selected_tower.set_selected(false)
	selected_tower = null
	inspect_bar.visible = false
	build_bar.visible = true


func _on_target_mode_pressed() -> void:
	if not is_instance_valid(selected_tower) or not selected_tower.can_target():
		return
	selected_tower.cycle_target_mode()
	_refresh_inspect_bar()


func _on_upgrade_pressed() -> void:
	if not is_instance_valid(selected_tower) or not selected_tower.can_upgrade():
		return
	var cost := selected_tower.get_upgrade_cost()
	if gold < cost:
		_show_status(tr("STATUS_UPGRADE_NEED_GOLD") % cost)
		return
	gold -= cost
	selected_tower.upgrade()
	_refresh_hud()
	_refresh_inspect_bar()


func _on_sell_pressed() -> void:
	if not is_instance_valid(selected_tower):
		return
	var refund := selected_tower.get_sell_refund()
	_open_confirm(ConfirmAction.SELL, tr("CONFIRM_SELL_TITLE"), tr("CONFIRM_SELL_MSG") % refund)


func _execute_sell_tower() -> void:
	if not is_instance_valid(selected_tower):
		return
	var refund := selected_tower.get_sell_refund()
	var cell := selected_tower.cell
	var footprint := selected_tower.footprint
	gold += refund
	selected_tower.queue_free()
	selected_tower = null
	grid_manager.remove_tower(cell, footprint)
	inspect_bar.visible = false
	build_bar.visible = true
	_refresh_hud()


func _on_path_updated() -> void:
	for enemy in enemies_container.get_children():
		if is_instance_valid(enemy) and enemy.has_method("recalculate_path"):
			enemy.recalculate_path()


func _on_start_wave_pressed() -> void:
	_start_next_wave()


func _start_next_wave() -> void:
	if wave_active or is_game_over:
		return
	auto_wave_timer = 0.0
	wave += 1
	HighScores.record_wave(difficulty_scale, wave)
	wave_active = true
	spawn_queue = _build_wave_queue(wave)
	spawn_timer = 0.1
	if wave % BOSS_WAVE_INTERVAL == 0:
		_show_status(tr("STATUS_BOSS_INCOMING") % wave)
	elif wave >= 10 and (wave - 10) % 3 == 0:
		_show_status(tr("STATUS_BOMBER_INCOMING") % wave)
	_refresh_hud()


func _on_auto_wave_toggled(enabled: bool) -> void:
	auto_wave = enabled
	if auto_wave and not wave_active and not is_game_over:
		auto_wave_timer = AUTO_WAVE_DELAY
	elif not auto_wave:
		auto_wave_timer = 0.0
	_refresh_hud()


func _build_wave_queue(wave_num: int) -> Array[Enemy.Kind]:
	var queue: Array[Enemy.Kind] = []
	var count := 6 + wave_num * 3
	for i in range(count):
		if wave_num >= 3 and i % 5 == 4:
			queue.append(Enemy.Kind.TANK)
		elif wave_num >= 2 and i % 3 == 1:
			queue.append(Enemy.Kind.FAST)
		else:
			queue.append(Enemy.Kind.NORMAL)
	if wave_num > 0 and wave_num % BOSS_WAVE_INTERVAL == 0:
		queue.append(Enemy.Kind.BOSS)
	if wave_num >= 10 and (wave_num - 10) % 3 == 0:
		queue.append(Enemy.Kind.BOMBER)
	return queue


func _spawn_enemy(kind: Enemy.Kind) -> void:
	var enemy := ENEMY_SCENE.instantiate() as Enemy
	enemies_container.add_child(enemy)
	enemy.global_position = grid_manager.cell_to_world_center(GridManager.SPAWN_CELL)
	var wave_scale := (1.0 + (wave - 1) * 0.50) * difficulty_scale
	enemy.setup(kind, wave_scale, grid_manager)
	enemy.died.connect(_on_enemy_died)
	enemy.reached_goal.connect(_on_enemy_reached_goal)
	enemy.exploded_on_death.connect(_on_enemy_exploded_on_death)


func _on_enemy_died(reward: int) -> void:
	gold += reward
	_refresh_hud()


func _on_enemy_exploded_on_death(pos: Vector2, killer_tower: Node2D) -> void:
	var death_fx := ExplosionFx.new()
	projectiles_container.add_child(death_fx)
	death_fx.setup(pos, 60.0, Color("#EC4899"))

	if is_instance_valid(killer_tower) and killer_tower is Tower:
		var tower := killer_tower as Tower
		var tower_fx := ExplosionFx.new()
		projectiles_container.add_child(tower_fx)
		tower_fx.setup(tower.global_position, 52.0, Color("#F43F5E"))

		if selected_tower == tower:
			if _pending_confirm_action == ConfirmAction.SELL:
				_on_confirm_cancel_pressed()
			_deselect_tower()

		var cell := tower.cell
		var footprint := tower.footprint
		tower.queue_free()
		grid_manager.remove_tower(cell, footprint)
		_show_status(tr("STATUS_TOWER_DESTROYED"))
		_refresh_hud()


func _on_enemy_reached_goal() -> void:
	if is_game_over:
		return
	lives = maxi(0, lives - 1)
	_refresh_hud()
	if lives <= 0:
		_trigger_game_over()


func _on_wave_cleared() -> void:
	wave_active = false
	var bonus := 15 + wave * 3
	var miner_gold := 0
	for t in towers_container.get_children():
		if t is Tower and t.gold_per_wave > 0:
			miner_gold += t.gold_per_wave

	gold += bonus + miner_gold
	if miner_gold > 0:
		_show_status(tr("STATUS_WAVE_CLEARED_MINER") % [wave, bonus, miner_gold])
	else:
		_show_status(tr("STATUS_WAVE_CLEARED") % [wave, bonus])
	if auto_wave and not is_game_over:
		auto_wave_timer = AUTO_WAVE_DELAY
	_refresh_hud()


func _on_speed_pressed() -> void:
	game_speed = 2.0 if is_equal_approx(game_speed, 1.0) else 1.0
	Engine.time_scale = game_speed
	speed_btn.text = "%dx" % int(game_speed)


func _trigger_game_over() -> void:
	is_game_over = true
	_cancel_placement_drag()
	auto_wave_timer = 0.0
	HighScores.record_wave(difficulty_scale, wave)
	confirm_overlay.visible = false
	pause_overlay.visible = false
	get_tree().paused = false
	Engine.time_scale = 1.0
	game_over_title_label.text = tr("GAME_OVER")
	game_over_label.text = tr("GAME_OVER_WAVE") % wave
	continue_ad_btn.text = tr("CONTINUE_WATCH_AD")
	continue_ad_btn.visible = not has_used_continue_ad
	continue_ad_btn.disabled = not AdManager.is_rewarded_ready()
	restart_btn.text = tr("PLAY_AGAIN")
	restart_btn.disabled = false
	game_over_main_menu_btn.text = tr("PAUSE_MAIN_MENU")
	game_over_main_menu_btn.disabled = false
	game_over_panel.visible = true
	_refresh_hud()


func _on_rewarded_ready_changed(is_ready: bool) -> void:
	if is_game_over and not has_used_continue_ad:
		continue_ad_btn.disabled = not is_ready


func _on_continue_ad_pressed() -> void:
	if has_used_continue_ad:
		return
	continue_ad_btn.disabled = true
	restart_btn.disabled = true
	game_over_main_menu_btn.disabled = true
	AdManager.show_rewarded(_on_continue_reward_earned, _on_continue_ad_cancelled)


func _on_continue_reward_earned() -> void:
	has_used_continue_ad = true
	is_game_over = false
	lives = 20
	wave_active = false
	spawn_queue.clear()
	for enemy in enemies_container.get_children():
		enemy.queue_free()
	if auto_wave:
		auto_wave_timer = AUTO_WAVE_DELAY
	game_over_panel.visible = false
	_show_status(tr("STATUS_REVIVED"))
	_refresh_hud()


func _on_continue_ad_cancelled() -> void:
	restart_btn.disabled = false
	game_over_main_menu_btn.disabled = false
	continue_ad_btn.disabled = not AdManager.is_rewarded_ready()


func _on_restart_pressed() -> void:
	continue_ad_btn.disabled = true
	restart_btn.disabled = true
	game_over_main_menu_btn.disabled = true
	AdManager.show_interstitial(func() -> void:
		if not is_inside_tree():
			return
		get_tree().paused = false
		Engine.time_scale = 1.0
		get_tree().reload_current_scene()
	)


func _on_game_over_main_menu_pressed() -> void:
	continue_ad_btn.disabled = true
	restart_btn.disabled = true
	game_over_main_menu_btn.disabled = true
	AdManager.show_interstitial(func() -> void:
		if not is_inside_tree():
			return
		get_tree().paused = false
		Engine.time_scale = 1.0
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	)


func _on_pause_pressed() -> void:
	if is_game_over:
		return
	_cancel_placement_drag()
	_refresh_pause_menu()
	pause_overlay.visible = true
	get_tree().paused = true


func _on_pause_resume_pressed() -> void:
	pause_overlay.visible = false
	get_tree().paused = false


func _on_pause_restart_pressed() -> void:
	_open_confirm(ConfirmAction.RESTART, tr("CONFIRM_RESTART_TITLE"), tr("CONFIRM_RESTART_MSG") % wave)


func _on_pause_main_menu_pressed() -> void:
	_open_confirm(ConfirmAction.MAIN_MENU, tr("CONFIRM_MENU_TITLE"), tr("CONFIRM_MENU_MSG") % wave)


func _open_confirm(action: ConfirmAction, title: String, message: String) -> void:
	_pending_confirm_action = action
	_was_paused_before_confirm = get_tree().paused
	get_tree().paused = true
	confirm_title_label.text = title
	confirm_message_label.text = message
	confirm_cancel_btn.text = tr("CONFIRM_CANCEL")
	confirm_yes_btn.text = tr("CONFIRM_YES")
	confirm_overlay.visible = true


func _on_confirm_cancel_pressed() -> void:
	_pending_confirm_action = ConfirmAction.NONE
	confirm_overlay.visible = false
	get_tree().paused = _was_paused_before_confirm


func _on_confirm_yes_pressed() -> void:
	var action := _pending_confirm_action
	_pending_confirm_action = ConfirmAction.NONE
	confirm_overlay.visible = false
	match action:
		ConfirmAction.SELL:
			get_tree().paused = _was_paused_before_confirm
			_execute_sell_tower()
		ConfirmAction.RESTART:
			get_tree().paused = false
			Engine.time_scale = 1.0
			get_tree().reload_current_scene()
		ConfirmAction.MAIN_MENU:
			get_tree().paused = false
			Engine.time_scale = 1.0
			get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _style_confirm_menu() -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#0F172A")
	panel_style.border_color = Color("#F59E0B")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(16)
	confirm_panel.add_theme_stylebox_override("panel", panel_style)

	_style_pause_button(confirm_cancel_btn, Color("#475569"), Color("#94A3B8"), Color("#334155"))
	_style_pause_button(confirm_yes_btn, Color("#F43F5E"), Color("#FB7185"), Color("#E11D48"))


func _refresh_pause_menu() -> void:
	pause_title_label.text = tr("PAUSE_TITLE")
	var diff_name := tr(HighScores.get_difficulty_label_key(difficulty_scale))
	var best_wave := HighScores.get_high_score(difficulty_scale)
	pause_high_score_label.text = tr("PAUSE_HIGH_SCORE") % [diff_name, best_wave]
	pause_resume_btn.text = tr("PAUSE_RESUME")
	pause_restart_btn.text = tr("PAUSE_RESTART")
	pause_main_menu_btn.text = tr("PAUSE_MAIN_MENU")


func _style_pause_menu() -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#0F172A")
	panel_style.border_color = Color("#38BDF8")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(16)
	pause_panel.add_theme_stylebox_override("panel", panel_style)

	_style_pause_button(pause_resume_btn, Color("#2DD4BF"), Color("#5EEAD4"), Color("#0D9488"))
	_style_pause_button(pause_restart_btn, Color("#38BDF8"), Color("#7DD3FC"), Color("#0284C7"))
	_style_pause_button(pause_main_menu_btn, Color("#F43F5E"), Color("#FB7185"), Color("#E11D48"))


func _style_pause_button(btn: Button, border: Color, hover_border: Color, pressed_bg: Color) -> void:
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


func _show_status(msg: String) -> void:
	status_label.text = msg
	status_clear_timer = 2.0


func _on_locale_changed(_new_locale: String) -> void:
	_refresh_hud()
	_refresh_pause_menu()
	game_over_title_label.text = tr("GAME_OVER")
	continue_ad_btn.text = tr("CONTINUE_WATCH_AD")
	restart_btn.text = tr("PLAY_AGAIN")
	game_over_main_menu_btn.text = tr("PAUSE_MAIN_MENU")
	if is_game_over:
		game_over_label.text = tr("GAME_OVER_WAVE") % wave
	for btn in build_buttons.values():
		btn.queue_redraw()


func _refresh_hud() -> void:
	lives_label.text = tr("HUD_LIVES") % lives
	gold_label.text = tr("HUD_GOLD") % gold
	wave_label.text = tr("HUD_WAVE") % wave
	lang_btn.text = tr("LANG_SHORT")

	_refresh_start_wave_button()
	auto_wave_btn.disabled = is_game_over
	auto_wave_btn.text = tr("HUD_AUTO_ON") if auto_wave else tr("HUD_AUTO_OFF")
	pause_btn.disabled = is_game_over

	for t_type in build_buttons:
		var btn: TowerButton = build_buttons[t_type]
		btn.set_affordable(gold >= TowerData.get_config(t_type)["cost"])

	if is_instance_valid(selected_tower):
		_refresh_inspect_bar()


func _refresh_start_wave_button() -> void:
	start_wave_btn.disabled = wave_active or is_game_over
	if wave_active:
		start_wave_btn.text = tr("HUD_WAVE_ACTIVE")
	elif auto_wave and auto_wave_timer > 0.0:
		start_wave_btn.text = tr("HUD_NEXT_WAVE") % ceili(auto_wave_timer)
	else:
		start_wave_btn.text = tr("HUD_START_WAVE")


func _refresh_inspect_bar() -> void:
	if not is_instance_valid(selected_tower):
		return
	inspect_info_card.set_tower(selected_tower)
	target_btn.visible = selected_tower.can_target()
	if target_btn.visible:
		target_btn.set_labels(tr("BTN_TARGET"), tr(selected_tower.get_target_mode_key()))
	if selected_tower.can_upgrade():
		var up_cost := selected_tower.get_upgrade_cost()
		upgrade_btn.disabled = gold < up_cost
		upgrade_btn.set_labels(tr("BTN_UPGRADE"), "%dg" % up_cost)
	else:
		upgrade_btn.disabled = true
		upgrade_btn.set_labels(tr("BTN_MAX"), tr("LVL_SHORT") % selected_tower.level)
	sell_btn.set_labels(tr("BTN_SELL"), "+%dg" % selected_tower.get_sell_refund())
