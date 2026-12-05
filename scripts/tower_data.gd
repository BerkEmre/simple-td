class_name TowerData
extends RefCounted

enum Type { PULSE, SNIPER, FROST, MINER, SMASH, VOLT, CRYO, TITAN, LASER, GATLING }

const MAX_LOADOUT := 5
const LOADOUT_SAVE_PATH := "user://tower_loadout.cfg"
const LOADOUT_SECTION := "loadout"
const LOADOUT_KEY := "selected_types"
const DEFAULT_LOADOUT: Array[Type] = [
	Type.PULSE,
	Type.SNIPER,
	Type.FROST,
	Type.MINER,
	Type.SMASH,
]

const CONFIGS := {
	Type.PULSE: {
		"name": "Pulse",
		"cost": 25,
		"range": 165.0,
		"fire_rate": 1.1,
		"damage": 20.0,
		"slow_factor": 0.0,
		"slow_duration": 0.0,
		"splash_radius": 0.0,
		"gold_per_wave": 0,
		"projectile_speed": 520.0,
		"color": Color("#38BDF8"),
		"shape": "square",
		"shoot_sound": "res://assets/audio/pulse_shoot.wav",
		"desc": "DESC_PULSE"
	},
	Type.SNIPER: {
		"name": "Rail",
		"cost": 50,
		"range": 300.0,
		"fire_rate": 0.48,
		"damage": 65.0,
		"slow_factor": 0.0,
		"slow_duration": 0.0,
		"splash_radius": 0.0,
		"gold_per_wave": 0,
		"projectile_speed": 820.0,
		"color": Color("#C084FC"),
		"shape": "triangle",
		"shoot_sound": "res://assets/audio/sniper_shoot.wav",
		"desc": "DESC_SNIPER"
	},
	Type.FROST: {
		"name": "Frost",
		"cost": 40,
		"range": 150.0,
		"fire_rate": 0.9,
		"damage": 10.0,
		"slow_factor": 0.45,
		"slow_duration": 2.2,
		"splash_radius": 0.0,
		"gold_per_wave": 0,
		"projectile_speed": 460.0,
		"color": Color("#2DD4BF"),
		"shape": "hexagon",
		"shoot_sound": "res://assets/audio/frost_shoot.wav",
		"desc": "DESC_FROST"
	},
	Type.MINER: {
		"name": "Miner",
		"cost": 45,
		"range": 0.0,
		"fire_rate": 0.0,
		"damage": 0.0,
		"slow_factor": 0.0,
		"slow_duration": 0.0,
		"splash_radius": 0.0,
		"gold_per_wave": 15,
		"projectile_speed": 0.0,
		"color": Color("#FACC15"),
		"shape": "diamond",
		"shoot_sound": "",
		"desc": "DESC_MINER"
	},
	Type.SMASH: {
		"name": "Smash",
		"cost": 60,
		"range": 145.0,
		"fire_rate": 0.55,
		"damage": 35.0,
		"slow_factor": 0.0,
		"slow_duration": 0.0,
		"splash_radius": 85.0,
		"gold_per_wave": 0,
		"projectile_speed": 440.0,
		"color": Color("#FB923C"),
		"shape": "octagon",
		"shoot_sound": "res://assets/audio/smash_shoot.wav",
		"desc": "DESC_SMASH"
	},
	Type.VOLT: {
		"name": "Volt",
		"cost": 55,
		"range": 175.0,
		"fire_rate": 0.95,
		"damage": 22.0,
		"slow_factor": 0.0,
		"slow_duration": 0.0,
		"splash_radius": 0.0,
		"chain_count": 3,
		"chain_damage_ratio": 0.45,
		"chain_radius": 145.0,
		"gold_per_wave": 0,
		"projectile_speed": 0.0,
		"color": Color("#818CF8"),
		"shape": "spark",
		"shoot_sound": "res://assets/audio/pulse_shoot.wav",
		"desc": "DESC_VOLT"
	},
	Type.CRYO: {
		"name": "Cryo",
		"cost": 55,
		"range": 155.0,
		"fire_rate": 0.65,
		"damage": 14.0,
		"slow_factor": 0.35,
		"slow_duration": 2.4,
		"splash_radius": 75.0,
		"gold_per_wave": 0,
		"projectile_speed": 430.0,
		"color": Color("#67E8F9"),
		"shape": "crystal",
		"shoot_sound": "res://assets/audio/frost_shoot.wav",
		"desc": "DESC_CRYO"
	},
	Type.TITAN: {
		"name": "Titan",
		"cost": 110,
		"range": 340.0,
		"fire_rate": 0.28,
		"damage": 175.0,
		"slow_factor": 0.0,
		"slow_duration": 0.0,
		"splash_radius": 0.0,
		"footprint": 2,
		"gold_per_wave": 0,
		"projectile_speed": 680.0,
		"color": Color("#F43F5E"),
		"shape": "titan",
		"shoot_sound": "res://assets/audio/smash_shoot.wav",
		"desc": "DESC_TITAN"
	},
	Type.LASER: {
		"name": "Laser",
		"cost": 65,
		"range": 260.0,
		"fire_rate": 0.8,
		"damage": 28.0,
		"slow_factor": 0.0,
		"slow_duration": 0.0,
		"splash_radius": 0.0,
		"pierce_laser": true,
		"gold_per_wave": 0,
		"projectile_speed": 0.0,
		"color": Color("#34D399"),
		"shape": "laser",
		"shoot_sound": "res://assets/audio/sniper_shoot.wav",
		"desc": "DESC_LASER"
	},
	Type.GATLING: {
		"name": "Gatling",
		"cost": 45,
		"range": 115.0,
		"fire_rate": 5.0,
		"damage": 7.0,
		"slow_factor": 0.0,
		"slow_duration": 0.0,
		"splash_radius": 0.0,
		"gold_per_wave": 0,
		"projectile_speed": 760.0,
		"color": Color("#F59E0B"),
		"shape": "gatling",
		"shoot_sound": "res://assets/audio/pulse_shoot.wav",
		"desc": "DESC_GATLING"
	}
}


static func get_config(tower_type: Type) -> Dictionary:
	return CONFIGS[tower_type]


static func get_all_types() -> Array[Type]:
	return [
		Type.PULSE,
		Type.SNIPER,
		Type.FROST,
		Type.MINER,
		Type.SMASH,
		Type.VOLT,
		Type.CRYO,
		Type.TITAN,
		Type.LASER,
		Type.GATLING,
	]


static func get_selected_loadout() -> Array[Type]:
	var cfg := ConfigFile.new()
	if cfg.load(LOADOUT_SAVE_PATH) != OK:
		return DEFAULT_LOADOUT.duplicate()

	var raw = cfg.get_value(LOADOUT_SECTION, LOADOUT_KEY, [])
	if not (raw is Array):
		return DEFAULT_LOADOUT.duplicate()

	var result: Array[Type] = []
	for item in raw:
		var t_int := int(item)
		if CONFIGS.has(t_int):
			var t := t_int as Type
			if not result.has(t):
				result.append(t)
				if result.size() >= MAX_LOADOUT:
					break

	if result.is_empty():
		return DEFAULT_LOADOUT.duplicate()
	return result


static func save_selected_loadout(loadout: Array[Type]) -> void:
	var to_save: Array[int] = []
	for t in loadout:
		if CONFIGS.has(t) and not to_save.has(int(t)):
			to_save.append(int(t))
			if to_save.size() >= MAX_LOADOUT:
				break
	if to_save.is_empty():
		return
	var cfg := ConfigFile.new()
	cfg.load(LOADOUT_SAVE_PATH)
	cfg.set_value(LOADOUT_SECTION, LOADOUT_KEY, to_save)
	cfg.save(LOADOUT_SAVE_PATH)
