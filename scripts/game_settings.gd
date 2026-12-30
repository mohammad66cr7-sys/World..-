extends Node

const SAVE_PATH := "user://iron_shadow_settings.cfg"
var selected_character := "vanguard"
var difficulty := "normal"
var graphics_quality := "medium"
var master_volume := 0.8

func _ready() -> void:
	load_settings()
	_apply_volume()

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("game", "selected_character", selected_character)
	config.set_value("game", "difficulty", difficulty)
	config.set_value("game", "graphics_quality", graphics_quality)
	config.set_value("game", "master_volume", master_volume)
	config.save(SAVE_PATH)

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	selected_character = str(config.get_value("game", "selected_character", "vanguard"))
	difficulty = str(config.get_value("game", "difficulty", "normal"))
	graphics_quality = str(config.get_value("game", "graphics_quality", "medium"))
	master_volume = float(config.get_value("game", "master_volume", 0.8))

func get_mission_time_multiplier() -> float:
	match difficulty:
		"easy": return 1.25
		"hard": return 0.85
		_: return 1.0

func get_mission_reward_multiplier() -> float:
	match difficulty:
		"easy": return 0.9
		"hard": return 1.2
		_: return 1.0

func get_time_challenge_bonus() -> int:
	match difficulty:
		"easy": return 50
		"hard": return 110
		_: return 75

func get_difficulty_name() -> String:
	return {"easy": "EASY", "normal": "NORMAL", "hard": "HARD"}.get(difficulty, "NORMAL")

func set_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	_apply_volume()
	save_settings()

func _apply_volume() -> void:
	var bus := AudioServer.get_bus_index("Master")
	if bus >= 0:
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(master_volume, 0.001)))
