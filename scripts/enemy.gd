class_name Enemy
extends Node2D

signal died(reward: int)
signal reached_goal
signal exploded_on_death(pos: Vector2, killer_tower: Node2D)

enum Kind { NORMAL, FAST, TANK, BOSS, BOMBER }

var kind := Kind.NORMAL
var max_hp := 60.0
var hp := 60.0
var base_speed := 95.0
var reward := 8
var radius := 15.0
var body_color := Color("#F43F5E")

var path_points: PackedVector2Array = PackedVector2Array()
var path_index := 0
var slow_factor := 0.0
var slow_timer := 0.0
var is_dead := false
var grid_manager: GridManager = null


func setup(p_kind: Kind, wave_scale: float, p_grid: GridManager) -> void:
	kind = p_kind
	grid_manager = p_grid

	match kind:
		Kind.NORMAL:
			max_hp = 55.0 * wave_scale
			base_speed = 95.0
			reward = 8
			radius = 14.0
			body_color = Color("#F43F5E")
		Kind.FAST:
			max_hp = 34.0 * wave_scale
			base_speed = 155.0
			reward = 7
			radius = 11.0
			body_color = Color("#FACC15")
		Kind.TANK:
			max_hp = 150.0 * wave_scale
			base_speed = 62.0
			reward = 16
			radius = 19.0
			body_color = Color("#FB923C")
		Kind.BOSS:
			max_hp = 650.0 * wave_scale
			base_speed = 48.0
			reward = 80
			radius = 25.0
			body_color = Color("#A855F7")
		Kind.BOMBER:
			max_hp = 90.0 * wave_scale
			base_speed = 80.0
			reward = 22
			radius = 16.0
			body_color = Color("#EC4899")

	hp = max_hp
	recalculate_path(GridManager.SPAWN_CELL)


func recalculate_path(from_cell: Vector2i = Vector2i(-1, -1)) -> void:
	if not is_instance_valid(grid_manager):
		return
	var start_cell := from_cell
	if start_cell == Vector2i(-1, -1):
		start_cell = grid_manager.world_to_cell(global_position)
	path_points = grid_manager.get_world_path(start_cell)
	path_index = 0
	# Skip first waypoint if we are already very close to it
	if path_points.size() > 1 and global_position.distance_to(path_points[0]) < 12.0:
		path_index = 1


func _process(delta: float) -> void:
	if slow_timer > 0.0:
		slow_timer -= delta
		if slow_timer <= 0.0:
			slow_factor = 0.0
			queue_redraw()

	if path_index >= path_points.size():
		reached_goal.emit()
		queue_free()
		return

	var target_pos := path_points[path_index]
	var to_target := target_pos - global_position
	var dist := to_target.length()
	var current_speed := base_speed * (1.0 - slow_factor)
	var step := current_speed * delta

	if dist <= step:
		global_position = target_pos
		path_index += 1
		if path_index >= path_points.size():
			reached_goal.emit()
			queue_free()
			return
	else:
		global_position += to_target.normalized() * step


func take_damage(amount: float, p_slow_factor := 0.0, p_slow_duration := 0.0, killer_tower: Node2D = null) -> void:
	if is_dead:
		return
	hp -= amount
	if p_slow_factor > 0.0 and p_slow_duration > 0.0:
		slow_factor = maxf(slow_factor, p_slow_factor)
		slow_timer = maxf(slow_timer, p_slow_duration)
	queue_redraw()
	if hp <= 0.0:
		is_dead = true
		if kind == Kind.BOMBER:
			exploded_on_death.emit(global_position, killer_tower)
		died.emit(reward)
		queue_free()


func get_progress_remaining() -> float:
	if path_index >= path_points.size():
		return 0.0
	var total := global_position.distance_to(path_points[path_index])
	for i in range(path_index, path_points.size() - 1):
		total += path_points[i].distance_to(path_points[i + 1])
	return total


func _draw() -> void:
	var fill := body_color
	if slow_timer > 0.0:
		fill = fill.lerp(Color("#2DD4BF"), 0.55)

	match kind:
		Kind.NORMAL:
			draw_circle(Vector2.ZERO, radius, fill)
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, Color.WHITE, 1.5)
		Kind.FAST:
			var pts := PackedVector2Array([
				Vector2(0, -radius),
				Vector2(radius, 0),
				Vector2(0, radius),
				Vector2(-radius, 0)
			])
			draw_colored_polygon(pts, fill)
			draw_polyline(pts + PackedVector2Array([pts[0]]), Color.WHITE, 1.5)
		Kind.TANK:
			var hex := PackedVector2Array()
			for i in range(6):
				var angle := deg_to_rad(i * 60.0)
				hex.append(Vector2(cos(angle), sin(angle)) * radius)
			draw_colored_polygon(hex, fill)
			draw_polyline(hex + PackedVector2Array([hex[0]]), Color.WHITE, 2.0)
		Kind.BOSS:
			var oct := PackedVector2Array()
			for i in range(8):
				var angle := deg_to_rad(i * 45.0)
				oct.append(Vector2(cos(angle), sin(angle)) * radius)
			draw_colored_polygon(oct, fill)
			draw_polyline(oct + PackedVector2Array([oct[0]]), Color("#FDE047"), 2.5)
			draw_circle(Vector2.ZERO, radius * 0.42, Color("#FDE047"))
		Kind.BOMBER:
			var star := PackedVector2Array()
			for i in range(12):
				var angle := deg_to_rad(i * 30.0)
				var r := radius * 1.15 if i % 2 == 0 else radius * 0.65
				star.append(Vector2(cos(angle), sin(angle)) * r)
			draw_colored_polygon(star, fill)
			draw_polyline(star + PackedVector2Array([star[0]]), Color("#FDE047"), 1.8)
			draw_circle(Vector2.ZERO, radius * 0.35, Color("#FDE047"))

	# HP bar
	if hp < max_hp or kind == Kind.BOSS:
		var bar_w := radius * 2.2
		var bar_h := 4.0
		var bar_pos := Vector2(-bar_w * 0.5, -radius - 9.0)
		draw_rect(Rect2(bar_pos, Vector2(bar_w, bar_h)), Color("#0F172A", 0.85))
		var ratio := clampf(hp / max_hp, 0.0, 1.0)
		draw_rect(Rect2(bar_pos, Vector2(bar_w * ratio, bar_h)), Color("#22C55E"))
