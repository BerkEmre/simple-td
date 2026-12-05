class_name Projectile
extends Node2D

var target: Node2D = null
var last_known_pos := Vector2.ZERO
var speed := 520.0
var damage := 20.0
var slow_factor := 0.0
var slow_duration := 0.0
var splash_radius := 0.0
var color := Color("#38BDF8")
var source_tower: Node2D = null

var exploded := false
var explode_timer := 0.0
const EXPLODE_DURATION := 0.18


func setup(p_target: Node2D, p_damage: float, p_speed: float, p_color: Color, p_slow_factor := 0.0, p_slow_duration := 0.0, p_splash_radius := 0.0, p_source_tower: Node2D = null) -> void:
	target = p_target
	damage = p_damage
	speed = p_speed
	color = p_color
	slow_factor = p_slow_factor
	slow_duration = p_slow_duration
	splash_radius = p_splash_radius
	source_tower = p_source_tower
	if is_instance_valid(target):
		last_known_pos = target.global_position


func _process(delta: float) -> void:
	if exploded:
		explode_timer += delta
		queue_redraw()
		if explode_timer >= EXPLODE_DURATION:
			queue_free()
		return

	if is_instance_valid(target):
		last_known_pos = target.global_position
	elif splash_radius <= 0.0:
		queue_free()
		return

	var to_target := last_known_pos - global_position
	var dist := to_target.length()
	var step := speed * delta

	if dist <= step + 8.0:
		global_position = last_known_pos
		_hit_target()
	else:
		global_position += to_target.normalized() * step
		rotation = to_target.angle()


func _hit_target() -> void:
	if splash_radius > 0.0:
		var radius_sq := splash_radius * splash_radius
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(enemy) and global_position.distance_squared_to(enemy.global_position) <= radius_sq:
				if enemy.has_method("take_damage"):
					enemy.take_damage(damage, slow_factor, slow_duration, source_tower)
		exploded = true
		explode_timer = 0.0
		queue_redraw()
	else:
		if is_instance_valid(target) and target.has_method("take_damage"):
			target.take_damage(damage, slow_factor, slow_duration, source_tower)
		queue_free()


func _draw() -> void:
	if exploded:
		var t := clampf(explode_timer / EXPLODE_DURATION, 0.0, 1.0)
		var current_r := lerpf(12.0, splash_radius, t)
		var alpha := 1.0 - t
		draw_circle(Vector2.ZERO, current_r, Color(color, alpha * 0.22))
		draw_arc(Vector2.ZERO, current_r, 0.0, TAU, 32, Color(color, alpha * 0.9), 2.5)
		return

	var r := 8.0 if splash_radius > 0.0 else 6.0
	draw_circle(Vector2.ZERO, r, color)
	draw_circle(Vector2.ZERO, r * 0.5, Color.WHITE)
