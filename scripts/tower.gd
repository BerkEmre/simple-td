class_name Tower
extends Node2D

const PROJECTILE_SCENE := preload("res://scenes/projectile.tscn")
const LIGHTNING_FX_SCRIPT := preload("res://scripts/lightning_fx.gd")
const LASER_FX_SCRIPT := preload("res://scripts/laser_fx.gd")
const MAX_LEVEL := 5

enum TargetMode { FIRST, LAST, CLOSEST, WEAKEST }

var cell := Vector2i.ZERO
var tower_type := TowerData.Type.PULSE
var level := 1
var total_invested := 0
var target_mode := TargetMode.FIRST

var attack_range := 165.0
var fire_rate := 1.0
var damage := 20.0
var slow_factor := 0.0
var slow_duration := 0.0
var splash_radius := 0.0
var chain_count := 0
var chain_damage_ratio := 0.0
var chain_radius := 0.0
var pierce_laser := false
var footprint := 1
var gold_per_wave := 0
var projectile_speed := 520.0
var base_color := Color("#38BDF8")
var shape_kind := "square"

var cooldown := 0.0
var turret_angle := -PI * 0.5
var is_selected := false
var projectile_parent: Node = null

@onready var shoot_player: AudioStreamPlayer = $ShootPlayer


func setup(p_cell: Vector2i, p_type: TowerData.Type, p_projectile_parent: Node) -> void:
	cell = p_cell
	tower_type = p_type
	projectile_parent = p_projectile_parent

	var cfg := TowerData.get_config(tower_type)
	total_invested = cfg["cost"]
	attack_range = cfg["range"]
	fire_rate = cfg["fire_rate"]
	damage = cfg["damage"]
	slow_factor = cfg["slow_factor"]
	slow_duration = cfg["slow_duration"]
	splash_radius = cfg["splash_radius"]
	chain_count = cfg.get("chain_count", 0)
	chain_damage_ratio = cfg.get("chain_damage_ratio", 0.0)
	chain_radius = cfg.get("chain_radius", 0.0)
	pierce_laser = cfg.get("pierce_laser", false)
	footprint = cfg.get("footprint", 1)
	gold_per_wave = cfg["gold_per_wave"]
	projectile_speed = cfg["projectile_speed"]
	base_color = cfg["color"]
	shape_kind = cfg["shape"]
	var sound_path: String = cfg.get("shoot_sound", "")
	if is_instance_valid(shoot_player):
		if not sound_path.is_empty() and ResourceLoader.exists(sound_path):
			shoot_player.stream = load(sound_path) as AudioStream
		else:
			shoot_player.stream = null
	queue_redraw()


func set_selected(selected: bool) -> void:
	is_selected = selected
	queue_redraw()


func can_upgrade() -> bool:
	return level < MAX_LEVEL


func get_upgrade_cost() -> int:
	if not can_upgrade():
		return 0
	var base_cost: int = TowerData.get_config(tower_type)["cost"]
	var lv3_cost := roundi(base_cost * 1.5)
	match level:
		1:
			return roundi(base_cost * 0.75)
		2:
			return lv3_cost
		3:
			return lv3_cost * 5
		4:
			return lv3_cost * 25
	return 0


func upgrade() -> void:
	if not can_upgrade():
		return
	var cost := get_upgrade_cost()
	total_invested += cost
	level += 1
	if gold_per_wave > 0:
		gold_per_wave = roundi(gold_per_wave * 1.55)
	else:
		damage *= 1.45
		attack_range *= 1.1
		fire_rate *= 1.12
		if splash_radius > 0.0:
			splash_radius *= 1.1
		if slow_factor > 0.0:
			slow_factor = minf(0.65, slow_factor + 0.08)
		if chain_count > 0:
			chain_radius *= 1.08
	queue_redraw()


func get_sell_refund() -> int:
	return roundi(total_invested * 0.7)


func can_target() -> bool:
	return fire_rate > 0.0 and attack_range > 0.0


func cycle_target_mode() -> void:
	target_mode = ((target_mode + 1) % 4) as TargetMode


func get_target_mode_key() -> String:
	match target_mode:
		TargetMode.FIRST:
			return "TARGET_FIRST"
		TargetMode.LAST:
			return "TARGET_LAST"
		TargetMode.CLOSEST:
			return "TARGET_CLOSEST"
		TargetMode.WEAKEST:
			return "TARGET_WEAKEST"
	return "TARGET_FIRST"


func _process(delta: float) -> void:
	if fire_rate <= 0.0 or attack_range <= 0.0:
		return

	if cooldown > 0.0:
		cooldown -= delta

	var target := _find_best_target()
	if is_instance_valid(target):
		var dir := target.global_position - global_position
		var next_angle := lerp_angle(turret_angle, dir.angle(), minf(1.0, delta * 14.0))
		if absf(angle_difference(turret_angle, next_angle)) > 0.002:
			turret_angle = next_angle
			queue_redraw()
		if cooldown <= 0.0:
			_fire_at(target)
			cooldown = 1.0 / fire_rate


func _find_best_target() -> Node2D:
	var best: Node2D = null
	var best_score := INF
	var best_tie_remaining := INF
	var range_sq := attack_range * attack_range

	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node):
			continue
		var dist_sq := global_position.distance_squared_to(node.global_position)
		if dist_sq > range_sq:
			continue

		var remaining: float = node.get_progress_remaining()
		var score := 0.0
		match target_mode:
			TargetMode.FIRST:
				score = remaining
			TargetMode.LAST:
				score = -remaining
			TargetMode.CLOSEST:
				score = dist_sq
			TargetMode.WEAKEST:
				score = node.hp

		if score < best_score or (is_equal_approx(score, best_score) and remaining < best_tie_remaining):
			best_score = score
			best_tie_remaining = remaining
			best = node
	return best


func _fire_at(target: Node2D) -> void:
	if chain_count > 0:
		_fire_chain_lightning(target)
		return
	if pierce_laser:
		_fire_pierce_laser(target)
		return

	var proj := PROJECTILE_SCENE.instantiate() as Projectile
	if is_instance_valid(projectile_parent):
		projectile_parent.add_child(proj)
	else:
		get_parent().add_child(proj)
	proj.global_position = global_position
	proj.setup(target, damage, projectile_speed, base_color, slow_factor, slow_duration, splash_radius, self)
	if is_instance_valid(shoot_player) and shoot_player.stream != null:
		if fire_rate >= 3.5:
			shoot_player.volume_db = -6.0
			shoot_player.pitch_scale = randf_range(1.2, 1.35)
		elif footprint > 1:
			shoot_player.volume_db = 0.0
			shoot_player.pitch_scale = randf_range(0.72, 0.82)
		else:
			shoot_player.volume_db = 0.0
			shoot_player.pitch_scale = randf_range(0.95, 1.05)
		shoot_player.play()


func _fire_chain_lightning(primary_target: Node2D) -> void:
	var primary_pos := primary_target.global_position
	var radius_sq := chain_radius * chain_radius
	var candidates: Array[Dictionary] = []

	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or node == primary_target:
			continue
		var dist_sq := primary_pos.distance_squared_to(node.global_position)
		if dist_sq <= radius_sq:
			candidates.append({"enemy": node, "dist_sq": dist_sq})

	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a["dist_sq"] < b["dist_sq"]
	)

	var segments: Array[PackedVector2Array] = [
		PackedVector2Array([global_position, primary_pos])
	]
	if primary_target.has_method("take_damage"):
		primary_target.take_damage(damage, slow_factor, slow_duration, self)

	var chain_dmg := damage * chain_damage_ratio
	var hits := mini(chain_count, candidates.size())
	for i in range(hits):
		var chained: Node2D = candidates[i]["enemy"]
		if not is_instance_valid(chained):
			continue
		segments.append(PackedVector2Array([primary_pos, chained.global_position]))
		if chained.has_method("take_damage"):
			chained.take_damage(chain_dmg, slow_factor, slow_duration, self)

	var fx := LIGHTNING_FX_SCRIPT.new() as LightningFx
	if is_instance_valid(projectile_parent):
		projectile_parent.add_child(fx)
	else:
		get_parent().add_child(fx)
	fx.setup(segments, base_color)

	if is_instance_valid(shoot_player) and shoot_player.stream != null:
		shoot_player.pitch_scale = randf_range(1.18, 1.32)
		shoot_player.play()


func _fire_pierce_laser(primary_target: Node2D) -> void:
	var dir := primary_target.global_position - global_position
	if dir.length_squared() <= 0.001:
		dir = Vector2.from_angle(turret_angle)
	else:
		dir = dir.normalized()

	var beam_start := global_position
	var beam_end := beam_start + dir * (attack_range * 1.05)

	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not node.has_method("take_damage"):
			continue
		var closest := Geometry2D.get_closest_point_to_segment(node.global_position, beam_start, beam_end)
		var hit_r: float = node.radius + 10.0
		if node.global_position.distance_squared_to(closest) <= hit_r * hit_r:
			node.take_damage(damage, slow_factor, slow_duration, self)

	var fx := LASER_FX_SCRIPT.new() as LaserFx
	if is_instance_valid(projectile_parent):
		projectile_parent.add_child(fx)
	else:
		get_parent().add_child(fx)
	fx.setup(beam_start, beam_end, base_color)

	if is_instance_valid(shoot_player) and shoot_player.stream != null:
		shoot_player.pitch_scale = randf_range(1.25, 1.38)
		shoot_player.play()


func _draw() -> void:
	if is_selected and attack_range > 0.0:
		draw_circle(Vector2.ZERO, attack_range, Color(base_color, 0.12))
		draw_arc(Vector2.ZERO, attack_range, 0.0, TAU, 48, Color(base_color, 0.65), 2.0)

	# Base pad
	var pad_half := 28.0 if footprint == 1 else 64.0
	draw_rect(Rect2(-pad_half, -pad_half, pad_half * 2.0, pad_half * 2.0), Color("#1E293B"), true)
	draw_rect(Rect2(-pad_half, -pad_half, pad_half * 2.0, pad_half * 2.0), base_color.darkened(0.35), false, 2.0)

	# Rotating geometric turret (Miner stays upright)
	var angle := 0.0 if shape_kind == "diamond" else turret_angle
	draw_turret_shape(self, shape_kind, base_color, Color.WHITE, angle)

	# Level pips at bottom of pad
	var pip_y := 21.0 if footprint == 1 else 54.0
	var pip_spacing := 9.0 if footprint == 1 else 12.0
	var start_x := -0.5 * (level - 1) * pip_spacing
	var pip_r := 2.8 if footprint == 1 else 3.5
	for i in range(level):
		var px := start_x + i * pip_spacing
		draw_circle(Vector2(px, pip_y), pip_r, Color("#FACC15"))


static func draw_turret_shape(canvas: CanvasItem, p_shape: String, body_color: Color, detail_color: Color, angle: float = -PI * 0.5) -> void:
	var dark_detail := Color("#0F172A", detail_color.a)
	var effective_angle := 0.0 if p_shape == "diamond" else angle
	canvas.draw_set_transform(Vector2.ZERO, effective_angle, Vector2.ONE)
	match p_shape:
		"square":
			canvas.draw_rect(Rect2(-14, -14, 28, 28), body_color, true)
			canvas.draw_rect(Rect2(6, -4, 14, 8), detail_color, true)
		"triangle":
			var tri := PackedVector2Array([
				Vector2(20, 0),
				Vector2(-14, -13),
				Vector2(-14, 13)
			])
			canvas.draw_colored_polygon(tri, body_color)
			canvas.draw_line(Vector2(0, 0), Vector2(22, 0), detail_color, 3.0)
		"hexagon":
			var hex := PackedVector2Array()
			for i in range(6):
				var a := deg_to_rad(i * 60.0)
				hex.append(Vector2(cos(a), sin(a)) * 16.0)
			canvas.draw_colored_polygon(hex, body_color)
			canvas.draw_circle(Vector2.ZERO, 6.0, detail_color)
		"diamond":
			var dia := PackedVector2Array([
				Vector2(0, -17),
				Vector2(17, 0),
				Vector2(0, 17),
				Vector2(-17, 0)
			])
			canvas.draw_colored_polygon(dia, body_color)
			canvas.draw_circle(Vector2.ZERO, 6.0, dark_detail)
			canvas.draw_circle(Vector2.ZERO, 3.5, detail_color)
		"octagon":
			var oct := PackedVector2Array()
			for i in range(8):
				var a := deg_to_rad(i * 45.0 + 22.5)
				oct.append(Vector2(cos(a), sin(a)) * 17.0)
			canvas.draw_colored_polygon(oct, body_color)
			canvas.draw_rect(Rect2(4, -5, 16, 10), detail_color, true)
		"spark":
			var star := PackedVector2Array()
			for i in range(8):
				var a := deg_to_rad(i * 45.0)
				var r := 19.0 if i % 2 == 0 else 8.0
				star.append(Vector2(cos(a), sin(a)) * r)
			canvas.draw_colored_polygon(star, body_color)
			canvas.draw_circle(Vector2.ZERO, 6.0, detail_color)
		"crystal":
			var pent := PackedVector2Array()
			for i in range(5):
				var a := deg_to_rad(i * 72.0)
				pent.append(Vector2(cos(a), sin(a)) * 17.0)
			canvas.draw_colored_polygon(pent, body_color)
			canvas.draw_arc(Vector2.ZERO, 8.5, 0.0, TAU, 24, detail_color, 2.2)
			canvas.draw_circle(Vector2.ZERO, 3.5, detail_color)
		"titan":
			var body := PackedVector2Array()
			for i in range(8):
				var a := deg_to_rad(i * 45.0 + 22.5)
				body.append(Vector2(cos(a), sin(a)) * 34.0)
			canvas.draw_colored_polygon(body, body_color)
			canvas.draw_rect(Rect2(6, -12, 36, 8), detail_color, true)
			canvas.draw_rect(Rect2(6, 4, 36, 8), detail_color, true)
			canvas.draw_circle(Vector2.ZERO, 14.0, dark_detail)
			canvas.draw_circle(Vector2.ZERO, 7.0, detail_color)
		"laser":
			var prism := PackedVector2Array([
				Vector2(21, 0),
				Vector2(-13, -14),
				Vector2(-7, 0),
				Vector2(-13, 14)
			])
			canvas.draw_colored_polygon(prism, body_color)
			canvas.draw_line(Vector2(-4, 0), Vector2(22, 0), detail_color, 3.5)
			canvas.draw_circle(Vector2(-2, 0), 4.5, detail_color)
		"gatling":
			canvas.draw_circle(Vector2.ZERO, 14.0, body_color)
			canvas.draw_rect(Rect2(4, -9, 17, 4), detail_color, true)
			canvas.draw_rect(Rect2(4, -2, 19, 4), detail_color, true)
			canvas.draw_rect(Rect2(4, 5, 17, 4), detail_color, true)
			canvas.draw_circle(Vector2.ZERO, 5.5, dark_detail)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
