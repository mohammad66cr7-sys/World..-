extends Node

const SAVE_PATH := "user://iron_shadow_campaign.cfg"
const MISSIONS := [
	{"id":"training_sector","title":"TRAINING SECTOR","brief":"Reach the marked extraction zone and secure the training area.","reward":100},
	{"id":"drone_sweep","title":"SIGNAL SWEEP","brief":"Deactivate the three training drones, then reach the extraction marker.","reward":150},
	{"id":"evac_route","title":"EVACUATION ROUTE","brief":"Cross the city block and reach the final evacuation marker.","reward":200},
	{"id":"power_grid","title":"POWER GRID","brief":"Inspect the municipal power district and reach the restored control point.","reward":250},
	{"id":"safe_passage","title":"SAFE PASSAGE","brief":"Guide the community group along the marked route to the safe meeting point.","reward":300}
]

var unlocked_count := 1
var completed_ids: Array[String] = []
var selected_mission := "training_sector"
signal campaign_changed

func _ready() -> void:
	load_data()

func get_mission(mission_id: String) -> Dictionary:
	for mission in MISSIONS:
		if mission["id"] == mission_id:
			return mission.duplicate()
	return MISSIONS[0].duplicate()

func is_unlocked(mission_id: String) -> bool:
	for index in range(mini(unlocked_count, MISSIONS.size())):
		if MISSIONS[index]["id"] == mission_id:
			return true
	return false

func complete_mission(mission_id: String) -> int:
	if completed_ids.has(mission_id):
		return 0
	completed_ids.append(mission_id)
	var index := _mission_index(mission_id)
	unlocked_count = maxi(unlocked_count, mini(index + 2, MISSIONS.size()))
	var reward := int(get_mission(mission_id)["reward"])
	save_data()
	campaign_changed.emit()
	return reward

func select_mission(mission_id: String) -> bool:
	if not is_unlocked(mission_id):
		return false
	selected_mission = mission_id
	save_data()
	campaign_changed.emit()
	return true

func _mission_index(mission_id: String) -> int:
	for index in range(MISSIONS.size()):
		if MISSIONS[index]["id"] == mission_id:
			return index
	return 0

func save_data() -> void:
	var config := ConfigFile.new()
	config.set_value("campaign", "unlocked_count", unlocked_count)
	config.set_value("campaign", "completed_ids", completed_ids)
	config.set_value("campaign", "selected_mission", selected_mission)
	var save_result := config.save(SAVE_PATH)
	if save_result != OK:
		push_error("Could not save campaign progress: " + error_string(save_result))

func load_data() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	unlocked_count = clampi(int(config.get_value("campaign", "unlocked_count", 1)), 1, MISSIONS.size())
	var stored: Array = config.get_value("campaign", "completed_ids", [])
	completed_ids.clear()
	for item in stored:
		if item is String and MISSIONS.any(func(m): return m["id"] == item):
			completed_ids.append(item)
	# Migrate older saves so newly added chapters unlock after prior completions.
	for completed_id in completed_ids:
		unlocked_count = maxi(unlocked_count, mini(_mission_index(completed_id) + 2, MISSIONS.size()))
	var candidate := str(config.get_value("campaign", "selected_mission", "training_sector"))
	selected_mission = candidate if is_unlocked(candidate) else "training_sector"

func reset_data() -> void:
	unlocked_count = 1
	completed_ids.clear()
	selected_mission = "training_sector"
	save_data()
	campaign_changed.emit()
