extends CanvasLayer

signal character_selected(profile_id: String)

@onready var objective_title: Label = $Panel/Margin/VBox/ObjectiveTitle
@onready var objective_text: Label = $Panel/Margin/VBox/ObjectiveText
@onready var status_text: Label = $Panel/Margin/VBox/StatusText

var selected_profile := "vanguard"
var selection_buttons: Dictionary = {}

func _ready() -> void:
	status_text.text = "MISSION 01  •  TRAINING SECTOR"
	_build_character_selector()

func _build_character_selector() -> void:
	var panel := PanelContainer.new()
	panel.name = "CharacterSelector"
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -430.0
	panel.offset_top = 24.0
	panel.offset_right = -24.0
	panel.offset_bottom = 92.0
	add_child(panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)

	for profile_id in ["vanguard", "recon", "support"]:
		var profile := CharacterRoster.get_profile(profile_id)
		var button := Button.new()
		button.text = str(profile["display_name"])
		button.custom_minimum_size = Vector2(122, 42)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_select_character.bind(profile_id))
		row.add_child(button)
		selection_buttons[profile_id] = button
	_update_selection_style()

func set_selected_profile(profile_id: String) -> void:\n\tselected_profile = profile_id\n\t_update_selection_style()\n\nfunc _select_character(profile_id: String) -> void:
	selected_profile = profile_id
	_update_selection_style()
	character_selected.emit(profile_id)

func _update_selection_style() -> void:
	for profile_id in selection_buttons:
		var button: Button = selection_buttons[profile_id]
		button.disabled = profile_id == selected_profile

func set_objective(title: String, description: String) -> void:
	objective_title.text = title
	objective_text.text = description

func show_completion(summary: String) -> void:
	status_text.text = "OBJECTIVE COMPLETE  •  " + summary
