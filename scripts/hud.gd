extends CanvasLayer

@onready var objective_title: Label = $Panel/Margin/VBox/ObjectiveTitle
@onready var objective_text: Label = $Panel/Margin/VBox/ObjectiveText
@onready var status_text: Label = $Panel/Margin/VBox/StatusText

func _ready() -> void:
    status_text.text = "MISSION 01  •  TRAINING SECTOR"

func set_objective(title: String, description: String) -> void:
    objective_title.text = title
    objective_text.text = description

func show_completion(summary: String) -> void:
    status_text.text = "OBJECTIVE COMPLETE  •  " + summary
