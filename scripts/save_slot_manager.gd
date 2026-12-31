extends Node

const SLOT_DIR := "user://iron_shadow_slots"
const MANUAL_SLOT_COUNT := 3
const AUTO_SLOT_ID := 4
const CONFIG_PATHS := {
	"campaign": "user://iron_shadow_campaign.cfg",
	"progression": "user://iron_shadow_progression.cfg",
	"cosmetics": "user://iron_shadow_cosmetics.cfg",
	"achievements": "user://iron_shadow_achievements.cfg",
	"story": "user://iron_shadow_story.cfg",
	"collectibles": "user://iron_shadow_collectibles.cfg",
	"activities": "user://iron_shadow_side_activities.cfg"
}

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SLOT_DIR))

func _slot_path(slot_id: int) -> String:
	return SLOT_DIR + "/slot_%d.cfg" % slot_id

func has_slot(slot_id: int) -> bool:
	var config := ConfigFile.new()
	return config.load(_slot_path(slot_id)) == OK and bool(config.get_value("slot", "valid", false))

func get_slot_info(slot_id: int) -> Dictionary:
	var config := ConfigFile.new()
	if config.load(_slot_path(slot_id)) != OK or not bool(config.get_value("slot", "valid", false)):
		return {"exists": false, "slot_id": slot_id}
	return {
		"exists": true,
		"slot_id": slot_id,
		"timestamp": int(config.get_value("slot", "timestamp", 0)),
		"mission_id": str(config.get_value("slot", "mission_id", "training_sector")),
		"character_id": str(config.get_value("slot", "character_id", "vanguard")),
		"difficulty": str(config.get_value("slot", "difficulty", "normal"))
	}

func save_slot(slot_id: int) -> bool:
	if slot_id < 1 or slot_id > AUTO_SLOT_ID or not GameProgress.has_progress:
		return false
	var config := ConfigFile.new()
	config.set_value("slot", "valid", true)
	config.set_value("slot", "timestamp", int(Time.get_unix_time_from_system()))
	config.set_value("slot", "mission_id", GameProgress.active_mission_id)
	config.set_value("slot", "character_id", GameProgress.selected_character)
	config.set_value("slot", "difficulty", GameProgress.difficulty)
	config.set_value("progress", "position", GameProgress.checkpoint_position)
	config.set_value("progress", "rotation", GameProgress.checkpoint_rotation)
	config.set_value("progress", "objective_completed", GameProgress.objective_completed)
	config.set_value("progress", "mission_state", GameProgress.mission_state.duplicate(true))
	config.set_value("campaign", "unlocked_count", Campaign.unlocked_count)
	config.set_value("campaign", "completed_ids", Campaign.completed_ids)
	config.set_value("campaign", "selected_mission", Campaign.selected_mission)
	config.set_value("career", "experience", Progression.experience)
	config.set_value("career", "level", Progression.level)
	config.set_value("career", "upgrade_points", Progression.upgrade_points)
	config.set_value("career", "upgrades", Progression.upgrades.duplicate(true))
	config.set_value("cosmetics", "selected_outfits", Cosmetics.selected_outfits.duplicate(true))
	config.set_value("achievements", "unlocked_ids", AchievementManager.unlocked_ids.duplicate())
	config.set_value("achievements", "collectible_keys", AchievementManager.collectible_keys.duplicate())
	config.set_value("achievements", "activity_keys", AchievementManager.activity_keys.duplicate())
	config.set_value("story", "selected_responses", StoryManager.selected_responses.duplicate(true))
	for key in CONFIG_PATHS:
		var path: String = CONFIG_PATHS[key]
		config.set_value("files", key, FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else "")
	var target_path := _slot_path(slot_id)
	var temp_path := target_path + ".tmp"
	var backup_path := target_path + ".bak"
	var save_result := config.save(temp_path)
	if save_result != OK:
		push_error("Could not write save slot %d: %s" % [slot_id, error_string(save_result)])
		return false
	var target_absolute := ProjectSettings.globalize_path(target_path)
	var temp_absolute := ProjectSettings.globalize_path(temp_path)
	var backup_absolute := ProjectSettings.globalize_path(backup_path)
	if FileAccess.file_exists(backup_path):
		DirAccess.remove_absolute(backup_absolute)
	var had_previous := FileAccess.file_exists(target_path)
	if had_previous and DirAccess.rename_absolute(target_absolute, backup_absolute) != OK:
		DirAccess.remove_absolute(temp_absolute)
		push_error("Could not protect previous save slot %d" % slot_id)
		return false
	if DirAccess.rename_absolute(temp_absolute, target_absolute) != OK:
		if had_previous:
			DirAccess.rename_absolute(backup_absolute, target_absolute)
		push_error("Could not commit save slot %d" % slot_id)
		return false
	if had_previous and FileAccess.file_exists(backup_path):
		DirAccess.remove_absolute(backup_absolute)
	return true

func load_slot(slot_id: int) -> bool:
	var config := ConfigFile.new()
	if config.load(_slot_path(slot_id)) != OK or not bool(config.get_value("slot", "valid", false)):
		return false
	for key in CONFIG_PATHS:
		var path: String = CONFIG_PATHS[key]
		var content := str(config.get_value("files", key, ""))
		if content.is_empty():
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		else:
			var file := FileAccess.open(path, FileAccess.WRITE)
			if file == null:
				return false
			file.store_string(content)
	GameProgress.checkpoint_position = config.get_value("progress", "position", Vector3(0, 1, 5))
	GameProgress.checkpoint_rotation = config.get_value("progress", "rotation", Vector3.ZERO)
	GameProgress.objective_completed = bool(config.get_value("progress", "objective_completed", false))
	var stored_state: Variant = config.get_value("progress", "mission_state", {})
	GameProgress.mission_state = stored_state if stored_state is Dictionary else {}
	GameProgress.selected_character = str(config.get_value("slot", "character_id", "vanguard"))
	GameProgress.difficulty = str(config.get_value("slot", "difficulty", "normal"))
	GameProgress.active_mission_id = str(config.get_value("slot", "mission_id", "training_sector"))
	GameProgress.has_progress = true
	GameProgress.save_progress(GameProgress.checkpoint_position, GameProgress.checkpoint_rotation, GameProgress.objective_completed, GameProgress.selected_character, GameProgress.difficulty, GameProgress.active_mission_id, GameProgress.mission_state)
	Campaign.load_data()
	Progression.load_data()
	Cosmetics.load_data()
	AchievementManager.unlocked_ids.clear()
	AchievementManager.collectible_keys.clear()
	AchievementManager.activity_keys.clear()
	AchievementManager.load_data()
	StoryManager.load_data()
	return true

func delete_slot(slot_id: int) -> bool:
	if slot_id < 1 or slot_id > AUTO_SLOT_ID:
		return false
	var path := _slot_path(slot_id)
	if not FileAccess.file_exists(path):
		return true
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(path)) == OK
