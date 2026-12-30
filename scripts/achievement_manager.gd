extends Node

signal achievement_unlocked(achievement_id: String, title: String)

const SAVE_PATH := "user://iron_shadow_achievements.cfg"
const DEFINITIONS := [
	{"id":"first_mission","title":"FIRST STEPS","description":"Complete your first campaign mission."},
	{"id":"campaign_complete","title":"GREYBRIDGE SECURED","description":"Complete all five campaign missions."},
	{"id":"secret_hunter","title":"SECRET HUNTER","description":"Discover all 15 hidden collectibles."},
	{"id":"side_helper","title":"COMMUNITY HELPER","description":"Complete 10 optional activities."},
	{"id":"speed_runner","title":"RIGHT ON TIME","description":"Complete a mission time challenge."},
	{"id":"s_rank","title":"PERFECT OPERATION","description":"Earn an S rank in a mission."},
	{"id":"all_rounder","title":"ALL-ROUNDER","description":"Unlock every other achievement."}
]

var unlocked_ids: Array[String] = []
var collectible_keys: Array[String] = []
var activity_keys: Array[String] = []

func _ready() -> void:
	load_data()
	_import_legacy_progress()
	_check_achievements()

func record_collectible(mission_id: String, item_id: String) -> void:
	_add_unique(collectible_keys, mission_id + ":" + item_id)
	_check_achievements()

func record_activity(mission_id: String, activity_id: String) -> void:
	_add_unique(activity_keys, mission_id + ":" + activity_id)
	_check_achievements()

func record_time_challenge(success: bool) -> void:
	if success:
		unlock("speed_runner")
	_check_achievements()

func record_mission_completed() -> void:
	_check_achievements()

func record_s_rank(rank: String) -> void:
	if rank == "S":
		unlock("s_rank")
	_check_achievements()

func _import_legacy_progress() -> void:
	var collectible_config := ConfigFile.new()
	if collectible_config.load("user://iron_shadow_collectibles.cfg") == OK:
		for mission in Campaign.MISSIONS:
			var mission_id := str(mission["id"])
			for item_id in collectible_config.get_value(mission_id, "completed", []):
				if item_id is String:
					_add_unique(collectible_keys, mission_id + ":" + item_id)
	var activity_config := ConfigFile.new()
	if activity_config.load("user://iron_shadow_side_activities.cfg") == OK:
		for mission in Campaign.MISSIONS:
			var mission_id := str(mission["id"])
			for activity_id in activity_config.get_value(mission_id, "completed", []):
				if activity_id is String:
					_add_unique(activity_keys, mission_id + ":" + activity_id)

func _check_achievements() -> void:
	if Campaign.completed_ids.size() >= 1:
		unlock("first_mission")
	if Campaign.completed_ids.size() >= Campaign.MISSIONS.size():
		unlock("campaign_complete")
	if collectible_keys.size() >= 15:
		unlock("secret_hunter")
	if activity_keys.size() >= 10:
		unlock("side_helper")
	var core_ids := ["first_mission", "campaign_complete", "secret_hunter", "side_helper", "speed_runner", "s_rank"]
	var all_core := true
	for achievement_id in core_ids:
		if not unlocked_ids.has(achievement_id):
			all_core = false
			break
	if all_core:
		unlock("all_rounder")

func unlock(achievement_id: String) -> void:
	if unlocked_ids.has(achievement_id):
		return
	if not _definition_exists(achievement_id):
		return
	unlocked_ids.append(achievement_id)
	save_data()
	achievement_unlocked.emit(achievement_id, get_title(achievement_id))

func is_unlocked(achievement_id: String) -> bool:
	return unlocked_ids.has(achievement_id)

func get_title(achievement_id: String) -> String:
	for item in DEFINITIONS:
		if item["id"] == achievement_id:
			return str(item["title"])
	return achievement_id.to_upper()

func get_description(achievement_id: String) -> String:
	for item in DEFINITIONS:
		if item["id"] == achievement_id:
			return str(item["description"])
	return ""

func get_definitions() -> Array:
	return DEFINITIONS.duplicate(true)

func _definition_exists(achievement_id: String) -> bool:
	for item in DEFINITIONS:
		if item["id"] == achievement_id:
			return true
	return false

func _add_unique(target: Array[String], value: String) -> void:
	if not target.has(value):
		target.append(value)
		save_data()

func save_data() -> void:
	var config := ConfigFile.new()
	config.set_value("achievements", "unlocked_ids", unlocked_ids)
	config.set_value("achievements", "collectible_keys", collectible_keys)
	config.set_value("achievements", "activity_keys", activity_keys)
	config.save(SAVE_PATH)

func load_data() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	for value in config.get_value("achievements", "unlocked_ids", []):
		if value is String and _definition_exists(value) and not unlocked_ids.has(value):
			unlocked_ids.append(value)
	for value in config.get_value("achievements", "collectible_keys", []):
		if value is String and not collectible_keys.has(value):
			collectible_keys.append(value)
	for value in config.get_value("achievements", "activity_keys", []):
		if value is String and not activity_keys.has(value):
			activity_keys.append(value)
	_check_achievements()
