extends Node

const SAVE_PATH := "user://iron_shadow_progress.cfg"
var has_progress := false
var checkpoint_position := Vector3(0, 1, 5)
var checkpoint_rotation := Vector3.ZERO
var objective_completed := false
var selected_character := "vanguard"
var difficulty := "normal"
var active_mission_id := "training_sector"
var mission_state: Dictionary = {}

func _ready() -> void:
	load_progress()

func load_progress() -> bool:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		has_progress = false
		return false
	has_progress = bool(config.get_value("progress", "has_progress", false))
	if not has_progress:
		return false
	checkpoint_position = config.get_value("progress", "checkpoint_position", Vector3(0, 1, 5))
	checkpoint_rotation = config.get_value("progress", "checkpoint_rotation", Vector3.ZERO)
	objective_completed = bool(config.get_value("progress", "objective_completed", false))
	selected_character = str(config.get_value("progress", "selected_character", "vanguard"))
	difficulty = str(config.get_value("progress", "difficulty", "normal"))
	active_mission_id = str(config.get_value("progress", "active_mission_id", "training_sector"))
	var stored_state: Variant = config.get_value("progress", "mission_state", {})
	mission_state = stored_state if stored_state is Dictionary else {}
	return true

func save_progress(position: Vector3, rotation: Vector3, completed: bool, character_id: String, difficulty_id: String, mission_id: String = "training_sector", state: Dictionary = {}) -> void:
	checkpoint_position = position
	checkpoint_rotation = rotation
	objective_completed = completed
	selected_character = character_id
	difficulty = difficulty_id
	active_mission_id = mission_id
	mission_state = state.duplicate(true)
	has_progress = true
	var config := ConfigFile.new()
	config.set_value("progress", "has_progress", true)
	config.set_value("progress", "checkpoint_position", checkpoint_position)
	config.set_value("progress", "checkpoint_rotation", checkpoint_rotation)
	config.set_value("progress", "objective_completed", objective_completed)
	config.set_value("progress", "selected_character", selected_character)
	config.set_value("progress", "difficulty", difficulty)
	config.set_value("progress", "active_mission_id", active_mission_id)
	config.set_value("progress", "mission_state", mission_state)
	var save_result := config.save(SAVE_PATH)
	if save_result != OK:
		push_error("Could not save game progress: " + error_string(save_result))

func clear_progress() -> void:
	has_progress = false
	objective_completed = false
	mission_state.clear()
	var absolute_path := ProjectSettings.globalize_path(SAVE_PATH)
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(absolute_path)
