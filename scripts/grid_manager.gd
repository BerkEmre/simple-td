class_name GridManager
extends Node2D

signal path_updated
signal invalid_placement(cell: Vector2i)

const COLS := 9
const ROWS := 13
const CELL_SIZE := 72
const SPAWN_CELL := Vector2i(4, 0)
const GOAL_CELL := Vector2i(4, 12)

var astar := AStarGrid2D.new()
var occupied_cells: Dictionary = {} # Vector2i -> Tower node
var obstacle_cells: Dictionary = {} # Vector2i -> bool
var preview_path: PackedVector2Array = PackedVector2Array()
var blocked_flash_cell := Vector2i(-1, -1)
var blocked_flash_timer := 0.0
var selected_obstacle_cell := Vector2i(-1, -1)


func _ready() -> void:
	_setup_astar()
	_generate_random_obstacles(10, 14)
	_recalculate_preview_path()


func _process(delta: float) -> void:
	if blocked_flash_timer > 0.0:
		blocked_flash_timer -= delta
		if blocked_flash_timer <= 0.0:
			blocked_flash_cell = Vector2i(-1, -1)
		queue_redraw()


func _setup_astar() -> void:
	astar.region = Rect2i(0, 0, COLS, ROWS)
	astar.cell_size = Vector2(CELL_SIZE, CELL_SIZE)
	astar.offset = Vector2(CELL_SIZE * 0.5, CELL_SIZE * 0.5)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()


func is_in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < COLS and cell.y >= 0 and cell.y < ROWS


func local_to_cell(local_pos: Vector2) -> Vector2i:
	return Vector2i(floori(local_pos.x / CELL_SIZE), floori(local_pos.y / CELL_SIZE))


func world_to_cell(world_pos: Vector2) -> Vector2i:
	return local_to_cell(to_local(world_pos))


func cell_to_local_center(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * CELL_SIZE + CELL_SIZE * 0.5, cell.y * CELL_SIZE + CELL_SIZE * 0.5)


func cell_to_world_center(cell: Vector2i) -> Vector2:
	return to_global(cell_to_local_center(cell))


func get_footprint_cells(origin_cell: Vector2i, footprint: int = 1) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for dx in range(footprint):
		for dy in range(footprint):
			cells.append(origin_cell + Vector2i(dx, dy))
	return cells


func get_footprint_local_center(origin_cell: Vector2i, footprint: int = 1) -> Vector2:
	return Vector2((origin_cell.x + footprint * 0.5) * CELL_SIZE, (origin_cell.y + footprint * 0.5) * CELL_SIZE)


func get_footprint_world_center(origin_cell: Vector2i, footprint: int = 1) -> Vector2:
	return to_global(get_footprint_local_center(origin_cell, footprint))


func has_tower(cell: Vector2i) -> bool:
	return occupied_cells.has(cell)


func has_obstacle(cell: Vector2i) -> bool:
	return obstacle_cells.has(cell)


func set_selected_obstacle(cell: Vector2i) -> void:
	if selected_obstacle_cell == cell:
		return
	selected_obstacle_cell = cell
	queue_redraw()


func get_tower(cell: Vector2i) -> Node2D:
	return occupied_cells.get(cell, null)


func can_place_tower(cell: Vector2i, active_enemies: Array, footprint: int = 1) -> bool:
	var cells := get_footprint_cells(cell, footprint)
	for c in cells:
		if not is_in_bounds(c):
			return false
		if c == SPAWN_CELL or c == GOAL_CELL:
			return false
		if obstacle_cells.has(c) or occupied_cells.has(c):
			return false

	# Temporarily block cells to test if spawn -> goal and all active enemies still have a path
	for c in cells:
		astar.set_point_solid(c, true)
	var main_path := astar.get_id_path(SPAWN_CELL, GOAL_CELL)
	var valid := not main_path.is_empty()

	if valid:
		for enemy in active_enemies:
			if is_instance_valid(enemy):
				var enemy_cell := world_to_cell(enemy.global_position)
				if cells.has(enemy_cell):
					valid = false
					break
				if is_in_bounds(enemy_cell) and astar.get_id_path(enemy_cell, GOAL_CELL).is_empty():
					valid = false
					break

	for c in cells:
		astar.set_point_solid(c, false)
	return valid


func flash_invalid(cell: Vector2i) -> void:
	blocked_flash_cell = cell
	blocked_flash_timer = 0.35
	invalid_placement.emit(cell)
	queue_redraw()


func place_tower(cell: Vector2i, tower_node: Node2D, footprint: int = 1) -> void:
	for c in get_footprint_cells(cell, footprint):
		occupied_cells[c] = tower_node
		astar.set_point_solid(c, true)
	_recalculate_preview_path()
	path_updated.emit()
	queue_redraw()


func remove_tower(cell: Vector2i, footprint: int = 1) -> void:
	for c in get_footprint_cells(cell, footprint):
		occupied_cells.erase(c)
		astar.set_point_solid(c, false)
	_recalculate_preview_path()
	path_updated.emit()
	queue_redraw()


func remove_obstacle(cell: Vector2i) -> void:
	if not obstacle_cells.has(cell):
		return
	obstacle_cells.erase(cell)
	if selected_obstacle_cell == cell:
		selected_obstacle_cell = Vector2i(-1, -1)
	astar.set_point_solid(cell, false)
	_recalculate_preview_path()
	path_updated.emit()
	queue_redraw()


func get_world_path(from_cell: Vector2i) -> PackedVector2Array:
	var clamped := Vector2i(clampi(from_cell.x, 0, COLS - 1), clampi(from_cell.y, 0, ROWS - 1))
	var id_path := astar.get_id_path(clamped, GOAL_CELL)
	var world_points := PackedVector2Array()
	for pt in id_path:
		world_points.append(cell_to_world_center(pt))
	return world_points


func _generate_random_obstacles(min_count: int, max_count: int) -> void:
	obstacle_cells.clear()
	var candidates: Array[Vector2i] = []
	for x in range(COLS):
		for y in range(ROWS):
			var cell := Vector2i(x, y)
			if cell == SPAWN_CELL or cell == GOAL_CELL:
				continue
			# Keep immediate spawn and goal surroundings open
			if absi(x - SPAWN_CELL.x) <= 1 and y <= 1:
				continue
			if absi(x - GOAL_CELL.x) <= 1 and y >= ROWS - 2:
				continue
			candidates.append(cell)

	candidates.shuffle()
	var target_count := randi_range(min_count, max_count)

	for cell in candidates:
		if obstacle_cells.size() >= target_count:
			break
		astar.set_point_solid(cell, true)
		if astar.get_id_path(SPAWN_CELL, GOAL_CELL).is_empty():
			astar.set_point_solid(cell, false)
		else:
			obstacle_cells[cell] = true


func _recalculate_preview_path() -> void:
	var id_path := astar.get_id_path(SPAWN_CELL, GOAL_CELL)
	preview_path.clear()
	for pt in id_path:
		preview_path.append(cell_to_local_center(pt))


func _draw() -> void:
	var grid_w := COLS * CELL_SIZE
	var grid_h := ROWS * CELL_SIZE

	# Background board
	draw_rect(Rect2(Vector2.ZERO, Vector2(grid_w, grid_h)), Color("#0F172A"))

	# Subtle cell fills and borders
	for x in range(COLS):
		for y in range(ROWS):
			var rect := Rect2(x * CELL_SIZE + 2, y * CELL_SIZE + 2, CELL_SIZE - 4, CELL_SIZE - 4)
			var cell := Vector2i(x, y)
			var fill := Color("#1E293B", 0.55)
			if cell == SPAWN_CELL:
				fill = Color("#EF4444", 0.25)
			elif cell == GOAL_CELL:
				fill = Color("#10B981", 0.25)
			elif obstacle_cells.has(cell):
				fill = Color("#334155", 0.95)
			elif cell == blocked_flash_cell:
				fill = Color("#EF4444", 0.65)
			draw_rect(rect, fill, true)
			draw_rect(rect, Color("#334155", 0.5), false, 1.0)
			if obstacle_cells.has(cell):
				var inner := rect.grow(-10.0)
				draw_rect(inner, Color("#475569"), true)
				draw_rect(inner, Color("#64748B"), false, 1.5)
				if cell == selected_obstacle_cell:
					draw_rect(rect.grow(-2.0), Color("#FACC15"), false, 2.5)

	# Draw shortest path preview
	if preview_path.size() >= 2:
		draw_polyline(preview_path, Color("#38BDF8", 0.28), 6.0, true)

	# Spawn & Goal markers
	var spawn_center := cell_to_local_center(SPAWN_CELL)
	draw_circle(spawn_center, 16.0, Color("#EF4444", 0.85))
	draw_circle(spawn_center, 8.0, Color("#0F172A"))

	var goal_center := cell_to_local_center(GOAL_CELL)
	draw_circle(goal_center, 18.0, Color("#10B981", 0.85))
	draw_circle(goal_center, 9.0, Color("#ECFDF5"))

	# Outer border
	draw_rect(Rect2(Vector2.ZERO, Vector2(grid_w, grid_h)), Color("#475569"), false, 2.0)
