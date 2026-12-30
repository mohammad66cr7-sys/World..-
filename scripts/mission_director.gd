extends Node

signal objective_changed(title: String, description: String)
signal mission_completed(summary: String)

var current_objective := "Reach the extraction marker"
var objective_description := "Move through the test area and reach the marked zone."
var completed := false

func _ready() -> void:
	_emit_current_objective()

func _emit_current_objective() -> void:
	if completed:
		objective_changed.emit("Area secured", "Training objective complete. The campaign framework is ready for the next mission.")
	else:
		objective_changed.emit(current_objective, objective_description)

func restore_completed(value: bool) -> void:
	completed = value
	_emit_current_objective()
	if completed:
		mission_completed.emit("Training sector cleared")

func complete_first_objective() -> void:
	if completed:
		return
	completed = true
	current_objective = "Area secured"
	objective_description = "Training objective complete. The campaign framework is ready for the next mission."
	objective_changed.emit(current_objective, objective_description)
	mission_completed.emit("Training sector cleared")
