extends Node

signal objective_changed(title: String, description: String)
signal mission_completed(summary: String)
signal challenge_status_changed(remaining_seconds: int, time_limit: int, active: bool)
signal challenge_completed(success: bool, reward: int)

const CHALLENGE_LIMITS := {"training_sector": 180, "drone_sweep": 300, "evac_route": 240, "power_grid": 360, "safe_passage": 300}
const CHALLENGE_BONUS_XP := 75

var current_mission_id := "training_sector"
var current_objective := ""
var objective_description := ""
var completed := false
var drones_required := 3
var drones_disabled := 0
var control_panels_required := 3
var control_panels_activated := 0
var extraction_reached := false
var mission_elapsed := 0.0
var challenge_active := true
var challenge_resolved := false

func _ready() -> void:
	start_mission(Campaign.selected_mission)

func _process(delta: float) -> void:
	if completed or not challenge_active or challenge_resolved:
		return
	mission_elapsed += delta
	var limit := _get_time_limit()
	challenge_status_changed.emit(maxi(0, limit - int(mission_elapsed)), limit, true)
	if mission_elapsed >= float(limit):
		challenge_active = false
		challenge_status_changed.emit(0, limit, false)

func start_mission(mission_id: String) -> void:
	current_mission_id = mission_id
	completed = false
	mission_elapsed = 0.0
	challenge_active = true
	challenge_resolved = false
	drones_disabled = 0
	control_panels_activated = 0
	extraction_reached = false
	match mission_id:
		"drone_sweep":
			current_objective = "Deactivate training drones"
			objective_description = "Use the training pulse on all three drones, then reach extraction."
		"evac_route":
			current_objective = "Reach the evacuation marker"
			objective_description = "Cross the city block and reach the final evacuation marker."
		"power_grid":
			current_objective = "Verify municipal control panels"
			objective_description = "Inspect all three marked control panels, then return to the extraction marker."
		"safe_passage":
			current_objective = "Guide the group to the safe meeting point"
			objective_description = "Stay on the marked community route and reach the designated safe meeting point."
		_:
			current_objective = "Reach the extraction marker"
			objective_description = "Move through the test area and reach the marked zone."
	_emit_current_objective()

func get_progress_snapshot() -> Dictionary:
	return {
		"mission_id": current_mission_id,
		"completed": completed,
		"drones_disabled": drones_disabled,
		"control_panels_activated": control_panels_activated,
		"extraction_reached": extraction_reached,
		"mission_elapsed": mission_elapsed,
		"challenge_active": challenge_active,
		"challenge_resolved": challenge_resolved
	}

func restore_progress(snapshot: Dictionary) -> void:
	if str(snapshot.get("mission_id", "")) != current_mission_id:
		return
	completed = bool(snapshot.get("completed", false))
	drones_disabled = clampi(int(snapshot.get("drones_disabled", 0)), 0, drones_required)
	control_panels_activated = clampi(int(snapshot.get("control_panels_activated", 0)), 0, control_panels_required)
	extraction_reached = bool(snapshot.get("extraction_reached", false))
	mission_elapsed = maxf(0.0, float(snapshot.get("mission_elapsed", 0.0)))
	challenge_resolved = bool(snapshot.get("challenge_resolved", completed))
	challenge_active = bool(snapshot.get("challenge_active", true)) and not completed and not challenge_resolved
	_refresh_objective_from_progress()
	_emit_current_objective()
	var limit := _get_time_limit()
	challenge_status_changed.emit(maxi(0, limit - int(mission_elapsed)), limit, challenge_active)

func _refresh_objective_from_progress() -> void:
	match current_mission_id:
		"drone_sweep":
			if drones_disabled >= drones_required:
				current_objective = "Reach the extraction marker"
				objective_description = "All training drones are disabled. Proceed to the marked extraction zone."
			else:
				current_objective = "Deactivate training drones"
				objective_description = "Training drones: %d/%d. Deactivate all three, then reach extraction." % [drones_disabled, drones_required]
		"power_grid":
			if control_panels_activated >= control_panels_required:
				current_objective = "Return to the extraction marker"
				objective_description = "All municipal control panels are verified. Return to the marked extraction zone."
			else:
				current_objective = "Verify municipal control panels"
				objective_description = "Control panels: %d/%d. Inspect all three, then return to extraction." % [control_panels_activated, control_panels_required]
		_:
			if current_mission_id == "evac_route":
				current_objective = "Reach the evacuation marker"
				objective_description = "Cross the city block and reach the final evacuation marker."
			elif current_mission_id == "safe_passage":
				current_objective = "Guide the group to the safe meeting point"
				objective_description = "Stay on the marked community route and reach the designated safe meeting point."
			else:
				current_objective = "Reach the extraction marker"
				objective_description = "Move through the test area and reach the marked zone."

func _emit_current_objective() -> void:
	if completed:
		objective_changed.emit("MISSION COMPLETE", "Operation secured. Return to the mission board for the next assignment.")
	else:
		objective_changed.emit(current_objective, objective_description)

func register_drone_disabled() -> void:
	if completed or current_mission_id != "drone_sweep":
		return
	drones_disabled = mini(drones_disabled + 1, drones_required)
	objective_changed.emit("Training drones: %d/%d" % [drones_disabled, drones_required], "Deactivate all three training drones, then reach extraction.")
	if drones_disabled >= drones_required:
		current_objective = "Reach the extraction marker"
		objective_description = "All training drones are disabled. Proceed to the marked extraction zone."
		objective_changed.emit(current_objective, objective_description)

func register_panel_activated(_panel_id: String, _detail: String) -> void:
	if completed or current_mission_id != "power_grid":
		return
	control_panels_activated = mini(control_panels_activated + 1, control_panels_required)
	objective_changed.emit("Control panels: %d/%d" % [control_panels_activated, control_panels_required], "Inspect all three municipal panels, then return to the extraction marker.")
	if control_panels_activated >= control_panels_required:
		current_objective = "Return to the extraction marker"
		objective_description = "All municipal control panels are verified. Return to the marked extraction zone."
		objective_changed.emit(current_objective, objective_description)

func restore_completed(value: bool) -> void:
	completed = value
	challenge_active = not value
	challenge_resolved = value
	_emit_current_objective()
	challenge_status_changed.emit(0, _get_time_limit(), not value)

func complete_at_extraction() -> void:
	if completed:
		return
	if current_mission_id == "drone_sweep" and drones_disabled < drones_required:
		objective_changed.emit("Training drones: %d/%d" % [drones_disabled, drones_required], "Deactivate all three training drones before extraction.")
		return
	if current_mission_id == "power_grid" and control_panels_activated < control_panels_required:
		objective_changed.emit("Control panels: %d/%d" % [control_panels_activated, control_panels_required], "Verify all three municipal control panels before extraction.")
		return
	extraction_reached = true
	var limit := _get_time_limit()
	var challenge_success := challenge_active and not challenge_resolved and mission_elapsed <= float(limit)
	challenge_resolved = true
	challenge_active = false
	completed = true
	challenge_status_changed.emit(maxi(0, limit - int(mission_elapsed)), limit, false)
	challenge_completed.emit(challenge_success, GameSettings.get_time_challenge_bonus() if challenge_success else 0)
	_emit_current_objective()
	mission_completed.emit(Campaign.get_mission(current_mission_id)["title"])

func _get_time_limit() -> int:
	var base_limit := int(CHALLENGE_LIMITS.get(current_mission_id, 240))
	return maxi(60, roundi(float(base_limit) * GameSettings.get_mission_time_multiplier()))
