class_name HighScores
extends RefCounted

const SAVE_PATH := "user://high_scores.cfg"
const SECTION := "high_scores"


static func get_difficulty_key(scale: float) -> String:
	if is_equal_approx(scale, 1.0):
		return "easy"
	if is_equal_approx(scale, 1.5):
		return "normal"
	if is_equal_approx(scale, 2.0):
		return "hard"
	if is_equal_approx(scale, 2.5):
		return "impossible"
	return "easy"


static func get_difficulty_label_key(scale: float) -> String:
	match get_difficulty_key(scale):
		"easy":
			return "DIFF_EASY"
		"normal":
			return "DIFF_NORMAL"
		"hard":
			return "DIFF_HARD"
		"impossible":
			return "DIFF_IMPOSSIBLE"
	return "DIFF_EASY"


static func get_high_score(scale: float) -> int:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return 0
	var key := get_difficulty_key(scale)
	return int(cfg.get_value(SECTION, key, 0))


static func record_wave(scale: float, wave: int) -> bool:
	if wave <= 0:
		return false
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	var key := get_difficulty_key(scale)
	var current := int(cfg.get_value(SECTION, key, 0))
	if wave > current:
		cfg.set_value(SECTION, key, wave)
		cfg.save(SAVE_PATH)
		return true
	return false
