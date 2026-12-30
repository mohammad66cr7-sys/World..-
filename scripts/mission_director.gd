extends Node

signal objective_changed(title: String, description: String)
signal mission_completed(summary: String)

var current_mission_id := "training_sector"
var current_objective := ""
var objective_description := ""
var completed := false
var drones_required := 3
var drones_disabled := 0
var control_panels_required := 3
var control_panels_activated := 0
var extraction_reached := false

func _ready() -> void:
	start_mission(Campaign.selected_mission)

func start_mission(mission_id: String) -> void:
	current_mission_id = mission_id
	completed = false
	drones_disabled = 0
	control_panels_activated = 0
	extraction_reached = false
	var mission := Campaign.get_mission(mission_id)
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
	_emit_current_objective()

func complete_at_extraction() -> void:
	if completed:
		return
	if current_mission_id == "drone_sweep" and drones_disabled < drones_required:
		objective_changed.emit("Training drones: %d/%d" % [drones_disabled, drones_required], "Deactivate all three training drones before extraction.")
		return
	if current_mission_id == "power_grid" and control_panels_activated < control_panels_required:
		objective_changed.emit("Control panels: %d/%d" % [control_panels_activated, control_panels_required], "Verify all three municipal control panels before extraction.")
		return
	completed = true
	_emit_current_objective()
	mission_completed.emit(Campaign.get_mission(current_mission_id)["title"])
