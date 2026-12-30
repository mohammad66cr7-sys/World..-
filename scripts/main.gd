extends Node3D

@onready var mission_director: Node = $MissionDirector
@onready var hud: CanvasLayer = $HUD
@onready var extraction_zone: Area3D = $ExtractionZone
@onready var player: CharacterBody3D = $Player

@onready var npc_manager: Node = $NPCManager
@onready var companion_manager: Node3D = $CompanionManager
@onready var vehicle_manager: Node3D = $VehicleManager
@onready var interactable_manager: Node = $InteractableManager
@onready var side_activity_manager: Node = $SideActivityManager
@onready var city_event_manager: Node = $CityEventManager
@onready var collectible_manager: Node = $CollectibleManager
@onready var route_guidance: Node3D = $RouteGuidance
@onready var interior_manager: Node = $InteriorManager
@onready var city_object_manager: Node3D = $CityObjectManager

var current_interaction_prompt := ""

var autosave_elapsed := 0.0
var radar_elapsed := 0.0
var mission_report_shown := false
const AUTOSAVE_INTERVAL := 12.0

func _ready() -> void:
	AudioManager.play_gameplay_audio()
	mission_director.objective_changed.connect(hud.set_objective)
	mission_director.mission_completed.connect(_on_mission_completed)
	mission_director.challenge_status_changed.connect(hud.set_challenge_status)
	mission_director.challenge_completed.connect(_on_challenge_completed)
	extraction_zone.body_entered.connect(_on_extraction_zone_body_entered)
	npc_manager.dialogue_shown.connect(hud.show_npc_dialogue)
	npc_manager.dialogue_shown.connect(companion_manager.on_dialogue_shown)
	hud.vehicle_toggle_requested.connect(vehicle_manager.toggle_vehicle)
	vehicle_manager.prompt_changed.connect(hud.set_vehicle_prompt)
	vehicle_manager.feedback.connect(hud.set_feedback)
	interactable_manager.panel_activated.connect(_on_panel_activated)
	side_activity_manager.activity_completed.connect(_on_side_activity_completed)
	collectible_manager.collectible_completed.connect(_on_collectible_completed)
	city_event_manager.event_notice.connect(hud.set_feedback)
	interior_manager.prompt_changed.connect(hud.set_interaction_prompt)
	interior_manager.terminal_read.connect(_on_interior_terminal_read)
	city_object_manager.object_used.connect(_on_city_object_used)
	player.interaction_requested.connect(_on_interaction_requested)
	hud.interact_requested.connect(_on_interaction_requested)
	hud.connect("character_selected", Callable(player, "apply_character"))
	hud.connect("character_selected", Callable(companion_manager, "setup_for_operator"))
	hud.connect("training_pulse_requested", Callable(player, "use_training_pulse"))
	player.shield_changed.connect(hud.set_shield)
	player.pulse_feedback.connect(hud.set_feedback)
	Progression.progression_changed.connect(_refresh_progression_hud)
	for drone in get_tree().get_nodes_in_group("training_drones"):
		var is_drone_mission := Campaign.selected_mission == "drone_sweep"
		drone.visible = is_drone_mission
		drone.set_physics_process(is_drone_mission)
		drone.collision_layer = 1 if is_drone_mission else 0
		drone.collision_mask = 1 if is_drone_mission else 0
		if drone.has_signal("drone_disabled"):
			drone.drone_disabled.connect(_on_drone_disabled)

	if GameProgress.has_progress:
		player.global_position = GameProgress.checkpoint_position
		player.rotation = GameProgress.checkpoint_rotation
		GameSettings.selected_character = GameProgress.selected_character
		GameSettings.difficulty = GameProgress.difficulty
	player.apply_difficulty(GameSettings.difficulty)
	player.apply_upgrades()
	player.apply_character(GameSettings.selected_character)
	companion_manager.setup_for_operator(GameSettings.selected_character)
	hud.set_selected_profile(GameSettings.selected_character)
	hud.set_shield(player.shield)
	_refresh_progression_hud()

	if GameProgress.has_progress and GameProgress.active_mission_id == Campaign.selected_mission:
		mission_director.restore_progress(GameProgress.mission_state)
		if GameProgress.mission_state.is_empty():
			mission_director.restore_completed(GameProgress.objective_completed)
	else:
		mission_director.start_mission(Campaign.selected_mission)
		_save_progress()
	var sun := get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun:
		sun.shadow_enabled = GameSettings.graphics_quality == "high"

func _process(delta: float) -> void:
	_update_interaction_prompt()
	radar_elapsed += delta
	if radar_elapsed >= 0.20:
		radar_elapsed = 0.0
		_update_radar()
	autosave_elapsed += delta
	if autosave_elapsed >= AUTOSAVE_INTERVAL and not get_tree().paused:
		autosave_elapsed = 0.0
		_save_progress()
		SaveSlots.save_slot(SaveSlots.AUTO_SLOT_ID)

func _update_radar() -> void:
	var target := extraction_zone.global_position
	hud.update_radar(player.global_position, target, npc_manager.get_map_positions(), collectible_manager.get_map_positions(), interactable_manager.get_map_positions())
	hud.update_city_map(player.global_position, target, npc_manager.get_map_positions(), collectible_manager.get_map_positions(), interactable_manager.get_map_positions())
	route_guidance.set_route(player.global_position, target)

func _update_interaction_prompt() -> void:
	var prompt := ""
	if interactable_manager.has_nearby_panel():
		prompt = "USE PANEL"
	elif collectible_manager.has_nearby_item():
		prompt = "HIDDEN ITEM • " + collectible_manager.get_nearby_title()
	elif side_activity_manager.has_nearby_activity():
		prompt = "OPTIONAL ACTIVITY"
	elif interior_manager.has_nearby_terminal():
		prompt = "READ CITY INFO"
	elif city_object_manager.has_nearby_object():
		prompt = city_object_manager.get_nearby_prompt()
	elif npc_manager.has_nearby_npc():
		prompt = "TALK"
	if prompt != current_interaction_prompt:
		current_interaction_prompt = prompt
		if prompt == "":
			hud.set_interaction_prompt("", false)
		elif interactable_manager.has_nearby_panel():
			hud.set_interaction_prompt("USE PANEL", true)
		elif collectible_manager.has_nearby_item():
			hud.set_interaction_prompt("COLLECT • " + collectible_manager.get_nearby_title(), true)
		elif side_activity_manager.has_nearby_activity():
			hud.set_interaction_prompt("OPTIONAL ACTIVITY", true)
		elif interior_manager.has_nearby_terminal():
			hud.set_interaction_prompt("READ CITY INFO", true)
		elif city_object_manager.has_nearby_object():
			hud.set_interaction_prompt(city_object_manager.get_nearby_prompt(), true)
		else:
			hud.set_interaction_prompt("TALK", true)

func _on_interaction_requested() -> void:
	if interactable_manager.has_nearby_panel():
		interactable_manager.interact()
		AudioManager.play_interaction()
	elif collectible_manager.has_nearby_item():
		collectible_manager.interact()
		AudioManager.play_interaction()
	elif side_activity_manager.has_nearby_activity():
		side_activity_manager.interact()
		AudioManager.play_interaction()
	elif interior_manager.has_nearby_terminal():
		interior_manager.interact()
		AudioManager.play_interaction()
	elif city_object_manager.has_nearby_object():
		city_object_manager.interact()
		AudioManager.play_interaction()
	else:
		npc_manager.interact()
		AudioManager.play_interaction()

func _on_interior_terminal_read(title: String) -> void:
	hud.set_feedback("CITY RECORD • " + title + " • INFORMATION LOG OPENED")

func _on_city_object_used(title: String, message: String) -> void:
	hud.set_feedback(title + " • " + message)

func _on_side_activity_completed(activity_id: String, title: String, reward: int) -> void:
	AchievementManager.record_activity(Campaign.selected_mission, activity_id)
	Progression.add_experience(reward)
	AudioManager.play_effect("success")
	hud.set_feedback("SIDE ACTIVITY COMPLETE • %s • +%d XP" % [title, reward])

func _on_collectible_completed(item_id: String, title: String, reward: int) -> void:
	AchievementManager.record_collectible(Campaign.selected_mission, item_id)
	Progression.add_experience(reward)
	AudioManager.play_effect("success")
	hud.set_feedback("SECRET FOUND • %s • +%d XP" % [title, reward])

func _on_panel_activated(panel_id: String, detail: String) -> void:
	mission_director.register_panel_activated(panel_id, detail)
	hud.set_feedback("PANEL VERIFIED • " + detail)

func _on_drone_disabled() -> void:
	Progression.add_experience(40)
	mission_director.register_drone_disabled()
	hud.set_feedback("+40 XP • TRAINING DRONE DISABLED")

func _refresh_progression_hud() -> void:
	if hud.has_method("set_progression"):
		hud.set_progression(Progression.level, Progression.experience, Progression.xp_to_next_level(), Progression.upgrade_points)

func _on_extraction_zone_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		mission_director.complete_at_extraction()
		_save_progress()

func _on_challenge_completed(success: bool, reward: int) -> void:
	AchievementManager.record_time_challenge(success)
	if success and reward > 0:
		Progression.add_experience(reward)
		hud.set_feedback("TIME CHALLENGE COMPLETE • BONUS +%d XP" % reward)
	else:
		hud.set_feedback("MISSION COMPLETE • TIME CHALLENGE FINISHED")

func _on_mission_completed(summary: String) -> void:
	var reward := Campaign.complete_mission(Campaign.selected_mission)
	reward = roundi(float(reward) * GameSettings.get_mission_reward_multiplier())
	if reward > 0:
		Progression.add_experience(reward)
	hud.set_feedback("MISSION COMPLETE • +%d XP" % reward)
	AudioManager.play_effect("success")
	AchievementManager.record_mission_completed()
	_save_progress()
	_show_mission_report(summary, reward)

func _show_mission_report(summary: String, mission_reward: int) -> void:
	if mission_report_shown:
		return
	mission_report_shown = true
	var elapsed := int(mission_director.mission_elapsed)
	var minutes := int(elapsed / 60)
	var seconds := elapsed % 60
	var collectibles_found: int = collectible_manager.completed_ids.size()
	var activities_done: int = side_activity_manager.completed_ids.size()
	var challenge_text := "COMPLETED" if mission_director.challenge_resolved and elapsed <= mission_director._get_time_limit() else "NOT COMPLETED"
	var earned_total := mission_reward + (GameSettings.get_time_challenge_bonus() if challenge_text == "COMPLETED" else 0)
	var rating := "S" if collectibles_found >= 3 and activities_done >= 2 and challenge_text == "COMPLETED" else ("A" if challenge_text == "COMPLETED" or collectibles_found + activities_done >= 3 else "B")
	AchievementManager.record_s_rank(rating)
	var details := "MISSION TIME  %02d:%02d\nDIFFICULTY  %s\nMISSION XP  +%d\nHIDDEN ITEMS  %d/3\nOPTIONAL ACTIVITIES  %d\nTIME CHALLENGE  %s\nTOTAL MISSION XP  +%d\n\nFINAL RANK  %s" % [minutes, seconds, GameSettings.get_difficulty_name(), mission_reward, collectibles_found, activities_done, challenge_text, earned_total, rating]
	hud.show_mission_report(summary, details)

func _save_progress() -> void:
	if is_instance_valid(player) and is_instance_valid(mission_director):
		GameProgress.save_progress(player.global_position, player.rotation, mission_director.completed, player.selected_character, GameSettings.difficulty, Campaign.selected_mission, mission_director.get_progress_snapshot())
		SaveSlots.save_slot(SaveSlots.AUTO_SLOT_ID)

func save_before_leaving() -> void:
	_save_progress()
