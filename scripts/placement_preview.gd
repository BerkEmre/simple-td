class_name PlacementPreview
extends Node2D

var tower_type := TowerData.Type.PULSE
var is_valid := true
var footprint := 1


func show_preview(world_center: Vector2, p_type: TowerData.Type, p_valid: bool, p_footprint: int) -> void:
	global_position = world_center
	tower_type = p_type
	is_valid = p_valid
	footprint = p_footprint
	visible = true
	queue_redraw()


func hide_preview() -> void:
	if visible:
		visible = false


func _draw() -> void:
	if not visible:
		return

	var cfg := TowerData.get_config(tower_type)
	var base_color: Color = cfg["color"]
	var attack_range: float = cfg["range"]
	var shape_kind: String = cfg["shape"]

	var accent := base_color if is_valid else Color("#EF4444")

	# Footprint highlight
	var half_span := footprint * GridManager.CELL_SIZE * 0.5
	var cell_rect := Rect2(-half_span + 2.0, -half_span + 2.0, footprint * GridManager.CELL_SIZE - 4.0, footprint * GridManager.CELL_SIZE - 4.0)
	draw_rect(cell_rect, Color(accent, 0.22 if is_valid else 0.35), true)
	draw_rect(cell_rect, Color(accent, 0.9), false, 2.5)

	# Range circle
	if attack_range > 0.0:
		draw_circle(Vector2.ZERO, attack_range, Color(accent, 0.10))
		draw_arc(Vector2.ZERO, attack_range, 0.0, TAU, 48, Color(accent, 0.55), 2.0)

	# Base pad silhouette
	var pad_half := 28.0 if footprint == 1 else 64.0
	var pad_bg := Color("#1E293B", 0.72) if is_valid else Color("#450A0A", 0.78)
	draw_rect(Rect2(-pad_half, -pad_half, pad_half * 2.0, pad_half * 2.0), pad_bg, true)
	draw_rect(Rect2(-pad_half, -pad_half, pad_half * 2.0, pad_half * 2.0), Color(accent.darkened(0.2), 0.85), false, 2.0)

	# Turret silhouette
	var body_col := Color(base_color, 0.75) if is_valid else Color("#EF4444", 0.78)
	var detail_col := Color(Color.WHITE, 0.8) if is_valid else Color("#FCA5A5", 0.85)
	Tower.draw_turret_shape(self, shape_kind, body_col, detail_col, -PI * 0.5)
