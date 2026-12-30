extends CanvasLayer

signal character_selected(profile_id: String)
signal training_pulse_requested
signal interact_requested
signal vehicle_toggle_requested

const MAIN_MENU_SCENE := "res://scenes/main_menu.tscn"
@onready var objective_title: Label = $Panel/Margin/VBox/ObjectiveTitle
@onready var objective_text: Label = $Panel/Margin/VBox/ObjectiveText
@onready var status_text: Label = $Panel/Margin/VBox/StatusText

var selected_profile := "vanguard"
var selection_buttons: Dictionary = {}
var operator_label: Label
var shield_label: Label
var feedback_label: Label
var progression_label: Label
var challenge_label: Label
var report_overlay: PanelContainer
var report_title: Label
var report_details: Label
var report_rank_label: Label
var interaction_button: Button
var vehicle_button: Button
var radar_widget: Control
var city_map_widget: Control
var pause_overlay: Control
var pause_panel: PanelContainer
var pause_summary_label: Label
var pause_volume_label: Label
var mobile_controls: Control
var mission_panel: Control
var character_selector_panel: Control
var pause_button: Button
var training_status_panel: Control
var city_map_button: Button
var graphics_option: OptionButton
var volume_slider: HSlider
var is_paused := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mobile_controls = get_node_or_null("MobileControls") as Control
	status_text.text = "MISSION 01  •  TRAINING SECTOR"
	_build_character_selector()
	_build_pause_button()
	_build_pause_overlay()
	_build_combat_hud()
	_build_radar()
	_build_city_map()
	_refresh_operator_label()
	_apply_hud_theme()
	_apply_responsive_layout()
	get_viewport().size_changed.connect(_apply_responsive_layout)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		_toggle_city_map()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		toggle_pause()
		get_viewport().set_input_as_handled()

func _build_character_selector() -> void:
	var panel := PanelContainer.new()
	panel.name = "CharacterSelector"
	character_selector_panel = panel
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -430.0
	panel.offset_top = 24.0
	panel.offset_right = -24.0
	panel.offset_bottom = 92.0
	add_child(panel)
	_style_panel(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)
	for profile_id in ["vanguard", "recon", "support"]:
		var profile := CharacterRoster.get_profile(profile_id)
		var button := Button.new()
		button.text = str(profile["display_name"])
		button.custom_minimum_size = Vector2(122, 42)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_button(button, false)
		button.pressed.connect(_select_character.bind(profile_id))
		row.add_child(button)
		selection_buttons[profile_id] = button
	_update_selection_style()

func _build_pause_button() -> void:
	var button := Button.new()
	button.name = "PauseButton"
	pause_button = button
	button.text = "Ⅱ  PAUSE"
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.offset_left = -132.0
	button.offset_top = 108.0
	button.offset_right = -24.0
	button.offset_bottom = 152.0
	_style_button(button, false)
	button.pressed.connect(toggle_pause)
	add_child(button)

func _build_combat_hud() -> void:
	var panel := PanelContainer.new()
	panel.name = "TrainingStatus"
	training_status_panel = panel
	panel.anchor_left = 0.0
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 24.0
	panel.offset_top = -140.0
	panel.offset_right = 280.0
	panel.offset_bottom = -24.0
	add_child(panel)
	mission_panel = get_node_or_null("Panel") as Control
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	panel.add_child(column)
	shield_label = Label.new()
	shield_label.text = "SHIELD  100%"
	column.add_child(shield_label)
	progression_label = Label.new()
	progression_label.text = "LEVEL 1  •  XP 0/100"
	column.add_child(progression_label)
	challenge_label = Label.new()
	challenge_label.text = "TIME CHALLENGE  03:00"
	column.add_child(challenge_label)
	feedback_label = Label.new()
	feedback_label.text = "TRAINING SYSTEM READY"
	column.add_child(feedback_label)
	interaction_button = Button.new()
	interaction_button.text = "TALK / INTERACT  [E]"
	interaction_button.custom_minimum_size.y = 42
	interaction_button.visible = false
	interaction_button.pressed.connect(func(): interact_requested.emit())
	_style_button(interaction_button, true)
	column.add_child(interaction_button)
	vehicle_button = Button.new()
	vehicle_button.text = "ENTER VEHICLE  [G]"
	vehicle_button.custom_minimum_size.y = 42
	vehicle_button.visible = false
	vehicle_button.pressed.connect(func(): vehicle_toggle_requested.emit())
	_style_button(vehicle_button, true)
	column.add_child(vehicle_button)
	var pulse_button := Button.new()
	pulse_button.text = "TRAINING PULSE  [F]"
	pulse_button.custom_minimum_size.y = 42
	pulse_button.pressed.connect(func(): training_pulse_requested.emit())
	_style_button(pulse_button, false)
	column.add_child(pulse_button)

func _build_radar() -> void:
	radar_widget = Control.new()
	radar_widget.name = "MissionRadar"
	radar_widget.set_script(load("res://scripts/radar_display.gd"))
	radar_widget.anchor_left = 0.0
	radar_widget.anchor_top = 0.0
	radar_widget.anchor_right = 0.0
	radar_widget.anchor_bottom = 0.0
	radar_widget.offset_left = 18.0
	radar_widget.offset_top = 18.0
	radar_widget.offset_right = 168.0
	radar_widget.offset_bottom = 168.0
	add_child(radar_widget)

func update_radar(player_pos: Vector3, target_pos: Vector3, npcs: Array[Vector3], collectibles: Array[Vector3], panels: Array[Vector3]) -> void:
	if is_instance_valid(radar_widget) and radar_widget.has_method("update_map"):
		radar_widget.update_map(player_pos, target_pos, npcs, collectibles, panels)

func _build_city_map() -> void:
	city_map_widget = Control.new()
	city_map_widget.name = "FullCityMap"
	city_map_widget.set_script(load("res://scripts/map_display.gd"))
	city_map_widget.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	city_map_widget.visible = false
	add_child(city_map_widget)
	var button := Button.new()
	button.name = "CityMapButton"
	city_map_button = button
	button.text = "CITY MAP  [M]"
	button.anchor_left = 0.0
	button.anchor_top = 0.0
	button.offset_left = 18.0
	button.offset_top = 178.0
	button.offset_right = 148.0
	button.offset_bottom = 218.0
	button.pressed.connect(_toggle_city_map)
	_style_button(button, false)
	add_child(button)
	city_map_button = button

func _toggle_city_map() -> void:
	if is_instance_valid(city_map_widget):
		city_map_widget.visible = not city_map_widget.visible
		if city_map_widget.visible:
			city_map_widget.queue_redraw()

func update_city_map(player_pos: Vector3, target_pos: Vector3, npcs: Array[Vector3], collectibles: Array[Vector3], panels: Array[Vector3]) -> void:
	if is_instance_valid(city_map_widget) and city_map_widget.has_method("update_map"):
		city_map_widget.update_map(player_pos, target_pos, npcs, collectibles, panels)

func set_shield(value: float) -> void:
	if is_instance_valid(shield_label):
		shield_label.text = "SHIELD  " + str(roundi(value)) + "%"

func set_challenge_status(remaining_seconds: int, time_limit: int, active: bool) -> void:
	if not is_instance_valid(challenge_label):
		return
	var minutes := int(remaining_seconds / 60)
	var seconds := remaining_seconds % 60
	var status := "ACTIVE" if active else "ENDED"
	challenge_label.text = "TIME CHALLENGE  %02d:%02d  •  %s" % [minutes, seconds, status]

func set_progression(level: int, xp: int, required: int, points: int) -> void:
	if is_instance_valid(progression_label):
		progression_label.text = "LEVEL %d  •  XP %d/%d  •  POINTS %d" % [level, xp, required, points]

func set_interaction_prompt(message: String, available: bool) -> void:
	if is_instance_valid(interaction_button):
		interaction_button.visible = available
		if available:
			interaction_button.text = message + "  [E]"

func set_vehicle_prompt(message: String, available: bool) -> void:
	if is_instance_valid(vehicle_button):
		vehicle_button.visible = available
		if available:
			vehicle_button.text = message

func show_npc_dialogue(speaker: String, message: String) -> void:
	set_feedback(speaker + ": " + message)

func show_mission_report(title: String, details: String) -> void:
	if not is_instance_valid(report_overlay):
		_build_mission_report()
	report_title.text = title
	var detail_lines := details.split("\n")
	var rank := "B"
	var visible_lines: Array[String] = []
	for line in detail_lines:
		if line.begins_with("FINAL RANK"):
			var parts := line.split("  ", false)
			if not parts.is_empty():
				rank = parts[parts.size() - 1].strip_edges()
		elif line.strip_edges() != "":
			visible_lines.append(line)
	report_rank_label.text = "FINAL RANK  •  " + rank
	report_details.text = "\n".join(visible_lines)
	report_overlay.visible = true
	get_tree().paused = true

func _build_mission_report() -> void:
	report_overlay = Control.new()
	report_overlay.name = "MissionReport"
	report_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	report_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	report_overlay.visible = false
	add_child(report_overlay)

	var shade := ColorRect.new()
	shade.color = Color(0.012, 0.022, 0.038, 0.92)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	report_overlay.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	report_overlay.add_child(center)

	var scroll := ScrollContainer.new()
	scroll.name = "MissionReportScroll"
	scroll.custom_minimum_size = Vector2(minf(480.0, get_viewport_rect().size.x - 28.0), minf(610.0, get_viewport_rect().size.y - 28.0))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	center.add_child(scroll)

	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = minf(456.0, get_viewport_rect().size.x - 36.0)
	_style_panel(panel)
	scroll.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 13)
	panel.add_child(column)

	var eyebrow := Label.new()
	eyebrow.text = "MISSION DEBRIEF"
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_font_size_override("font_size", 11)
	eyebrow.add_theme_color_override("font_color", Color(0.30, 0.78, 0.90))
	column.add_child(eyebrow)

	report_title = Label.new()
	report_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	report_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	report_title.add_theme_font_size_override("font_size", 23)
	column.add_child(report_title)

	var divider := HSeparator.new()
	column.add_child(divider)

	report_rank_label = Label.new()
	report_rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	report_rank_label.add_theme_font_size_override("font_size", 22)
	report_rank_label.add_theme_color_override("font_color", Color(0.35, 0.86, 0.98))
	column.add_child(report_rank_label)

	var rank_hint := Label.new()
	rank_hint.text = "PERFORMANCE SUMMARY"
	rank_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank_hint.add_theme_font_size_override("font_size", 11)
	rank_hint.add_theme_color_override("font_color", Color(0.58, 0.70, 0.78))
	column.add_child(rank_hint)

	report_details = Label.new()
	report_details.name = "MissionReportDetails"
	report_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	report_details.add_theme_font_size_override("font_size", 14)
	column.add_child(report_details)

	var continue_button := Button.new()
	continue_button.text = "RETURN TO MISSION BOARD"
	continue_button.custom_minimum_size.y = 50
	_style_button(continue_button, true)
	continue_button.pressed.connect(_return_to_menu)
	column.add_child(continue_button)

func _return_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func set_feedback(message: String) -> void:
	if is_instance_valid(feedback_label):
		feedback_label.text = message
		feedback_label.modulate = Color(0.72, 0.94, 1.0)
		var pulse := create_tween()
		pulse.tween_property(feedback_label, "modulate", Color.WHITE, 0.35)

func _build_pause_overlay() -> void:
	pause_overlay = Control.new()
	pause_overlay.name = "PauseOverlay"
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pause_overlay)

	var shade := ColorRect.new()
	shade.color = Color(0.012, 0.022, 0.038, 0.90)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(center)

	var scroll := ScrollContainer.new()
	scroll.name = "PauseMenuScroll"
	scroll.custom_minimum_size = Vector2(minf(460.0, get_viewport_rect().size.x - 32.0), minf(620.0, get_viewport_rect().size.y - 32.0))
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	center.add_child(scroll)

	pause_panel = PanelContainer.new()
	pause_panel.custom_minimum_size.x = minf(440.0, get_viewport_rect().size.x - 40.0)
	_style_panel(pause_panel)
	scroll.add_child(pause_panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 11)
	pause_panel.add_child(column)

	var eyebrow := Label.new()
	eyebrow.text = "OPERATION CONTROL"
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_font_size_override("font_size", 11)
	eyebrow.add_theme_color_override("font_color", Color(0.30, 0.78, 0.90))
	column.add_child(eyebrow)

	var title := Label.new()
	title.text = "OPERATION PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 25)
	column.add_child(title)

	var divider := HSeparator.new()
	column.add_child(divider)

	var mission_heading := Label.new()
	mission_heading.text = "CURRENT MISSION"
	mission_heading.add_theme_font_size_override("font_size", 12)
	mission_heading.add_theme_color_override("font_color", Color(0.30, 0.78, 0.90))
	column.add_child(mission_heading)

	pause_summary_label = Label.new()
	pause_summary_label.name = "PauseMissionSummary"
	pause_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pause_summary_label.text = "OPERATOR  •  " + selected_profile.to_upper()
	column.add_child(pause_summary_label)

	var resume := Button.new()
	resume.text = "RESUME OPERATION"
	resume.custom_minimum_size.y = 50
	_style_button(resume, true)
	resume.pressed.connect(resume_game)
	column.add_child(resume)

	var settings_heading := Label.new()
	settings_heading.text = "QUICK SETTINGS"
	settings_heading.add_theme_font_size_override("font_size", 12)
	settings_heading.add_theme_color_override("font_color", Color(0.30, 0.78, 0.90))
	column.add_child(settings_heading)

	var graphics_label := Label.new()
	graphics_label.text = "GRAPHICS QUALITY"
	column.add_child(graphics_label)

	graphics_option = OptionButton.new()
	graphics_option.add_item("Low", 0)
	graphics_option.add_item("Medium", 1)
	graphics_option.add_item("High", 2)
	graphics_option.select(_graphics_index(GameSettings.graphics_quality))
	graphics_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	graphics_option.item_selected.connect(_on_graphics_changed)
	column.add_child(graphics_option)

	var volume_label := Label.new()
	volume_label.text = "MASTER VOLUME"
	column.add_child(volume_label)

	pause_volume_label = Label.new()
	pause_volume_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	column.add_child(pause_volume_label)

	volume_slider = HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.05
	volume_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	volume_slider.value = GameSettings.master_volume
	volume_slider.value_changed.connect(_on_volume_changed)
	column.add_child(volume_slider)
	_refresh_pause_volume_label()

	var menu_button := Button.new()
	menu_button.text = "SAVE & RETURN TO MAIN MENU"
	menu_button.custom_minimum_size.y = 46
	_style_button(menu_button, false)
	menu_button.pressed.connect(_return_to_main_menu)
	column.add_child(menu_button)

	var hint := Label.new()
	hint.text = "Progress is saved before leaving the operation."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.58, 0.70, 0.78))
	column.add_child(hint)

func _refresh_pause_summary() -> void:
	if not is_instance_valid(pause_summary_label):
		return
	var operator_name := selected_profile.to_upper()
	var objective_name := objective_title.text if is_instance_valid(objective_title) else "MISSION IN PROGRESS"
	var objective_detail := objective_text.text if is_instance_valid(objective_text) else ""
	pause_summary_label.text = "OPERATOR  •  %s\n%s\n%s" % [operator_name, objective_name, objective_detail]

func _refresh_pause_volume_label() -> void:
	if is_instance_valid(pause_volume_label):
		pause_volume_label.text = "%d%%" % roundi(GameSettings.master_volume * 100.0)

func set_selected_profile(profile_id: String) -> void:
	selected_profile = profile_id
	_update_selection_style()
	_refresh_operator_label()

func _select_character(profile_id: String) -> void:
	selected_profile = profile_id
	_update_selection_style()
	_refresh_operator_label()
	character_selected.emit(profile_id)

func _update_selection_style() -> void:
	for profile_id in selection_buttons:
		var button: Button = selection_buttons[profile_id]
		button.disabled = profile_id == selected_profile

func _refresh_operator_label() -> void:
	if not is_instance_valid(operator_label):
		operator_label = Label.new()
		operator_label.name = "OperatorLabel"
		operator_label.anchor_left = 1.0
		operator_label.anchor_right = 1.0
		operator_label.offset_left = -300.0
		operator_label.offset_top = 164.0
		operator_label.offset_right = -24.0
		operator_label.offset_bottom = 192.0
		operator_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		add_child(operator_label)
		operator_label.add_theme_color_override("font_color", Color(0.82, 0.92, 1.0))
		operator_label.add_theme_font_size_override("font_size", 14)
	var profile := CharacterRoster.get_profile(selected_profile)
	operator_label.text = "OPERATOR  •  " + str(profile["display_name"]) + " / " + str(profile["callsign"])

func toggle_pause() -> void:
	AudioManager.play_ui()
	if is_paused:
		resume_game()
	else:
		pause_game()

func pause_game() -> void:
	if is_paused:
		return
	is_paused = true
	get_tree().paused = true
	pause_overlay.visible = true
	_refresh_pause_summary()
	_refresh_pause_volume_label()
	if is_instance_valid(mobile_controls):
		mobile_controls.visible = false

func resume_game() -> void:
	is_paused = false
	pause_overlay.visible = false
	get_tree().paused = false
	if is_instance_valid(mobile_controls):
		mobile_controls.visible = OS.has_feature("mobile")

func _return_to_main_menu() -> void:
	var main_scene := get_tree().current_scene
	if main_scene.has_method("save_before_leaving"):
		main_scene.save_before_leaving()
	get_tree().paused = false
	is_paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func _on_graphics_changed(index: int) -> void:
	GameSettings.graphics_quality = ["low", "medium", "high"][index]
	GameSettings.save_settings()
	var sun := get_tree().current_scene.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun:
		sun.shadow_enabled = GameSettings.graphics_quality == "high"

func _on_volume_changed(value: float) -> void:
	GameSettings.set_volume(value)
	_refresh_pause_volume_label()

func _graphics_index(value: String) -> int:
	return {"low": 0, "medium": 1, "high": 2}.get(value, 2)

func set_objective(title: String, description: String) -> void:
	objective_title.text = title
	objective_text.text = description

func show_completion(summary: String) -> void:
	status_text.text = "OBJECTIVE COMPLETE  •  " + summary


func _apply_hud_theme() -> void:
	add_theme_color_override("font_color", Color(0.88, 0.93, 0.98))
	add_theme_color_override("font_hover_color", Color.WHITE)
	add_theme_color_override("font_pressed_color", Color.WHITE)
	add_theme_color_override("font_focus_color", Color.WHITE)
	add_theme_color_override("font_disabled_color", Color(0.42, 0.50, 0.58))
	if is_instance_valid(mission_panel):
		_style_panel(mission_panel)
	if is_instance_valid(training_status_panel):
		_style_panel(training_status_panel)
	for label in [objective_title, objective_text, status_text, shield_label, progression_label, challenge_label, feedback_label]:
		if is_instance_valid(label):
			label.add_theme_color_override("font_color", Color(0.88, 0.93, 0.98))
	if is_instance_valid(objective_title):
		objective_title.add_theme_font_size_override("font_size", 18)
	if is_instance_valid(feedback_label):
		feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _style_panel(control: Control) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.055, 0.085, 0.90)
	style.border_color = Color(0.16, 0.62, 0.78, 0.72)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 9.0
	style.content_margin_bottom = 9.0
	control.add_theme_stylebox_override("panel", style)

func _style_button(button: Button, accent: bool) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.04, 0.18, 0.25, 0.96) if accent else Color(0.06, 0.10, 0.15, 0.94)
	normal.border_color = Color(0.20, 0.76, 0.92, 0.95) if accent else Color(0.28, 0.42, 0.53, 0.82)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(8)
	normal.content_margin_left = 10.0
	normal.content_margin_right = 10.0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.08, 0.28, 0.36, 1.0)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.10, 0.36, 0.44, 1.0)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_color_override("font_color", Color(0.90, 0.96, 1.0))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_font_size_override("font_size", 13)

func _apply_responsive_layout() -> void:
	var viewport_size := get_viewport_rect().size
	var width := viewport_size.x
	var compact := width < 760.0
	if is_instance_valid(mission_panel):
		mission_panel.offset_left = 12.0 if compact else 24.0
		mission_panel.offset_top = 12.0 if compact else 24.0
		mission_panel.offset_right = width - 12.0 if compact else 440.0
		mission_panel.offset_bottom = 154.0 if compact else 166.0
	if is_instance_valid(character_selector_panel):
		if compact:
			character_selector_panel.anchor_left = 0.0
			character_selector_panel.anchor_right = 1.0
			character_selector_panel.offset_left = 12.0
			character_selector_panel.offset_right = -12.0
			character_selector_panel.offset_top = 166.0
			character_selector_panel.offset_bottom = 222.0
			for button in selection_buttons.values():
				button.custom_minimum_size.x = 0.0
				button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			for button in selection_buttons.values():
				button.custom_minimum_size.x = 122.0
			character_selector_panel.anchor_left = 1.0
			character_selector_panel.anchor_right = 1.0
			character_selector_panel.offset_left = -430.0
			character_selector_panel.offset_right = -24.0
			character_selector_panel.offset_top = 24.0
			character_selector_panel.offset_bottom = 92.0
	if is_instance_valid(pause_button):
		pause_button.offset_left = -120.0
		pause_button.offset_right = -12.0 if compact else -24.0
		pause_button.offset_top = 232.0 if compact else 108.0
		pause_button.offset_bottom = pause_button.offset_top + 42.0
	if is_instance_valid(radar_widget):
		if compact:
			radar_widget.offset_left = 12.0
			radar_widget.offset_top = 232.0
			radar_widget.offset_right = 124.0
			radar_widget.offset_bottom = 344.0
		else:
			radar_widget.offset_left = 18.0
			radar_widget.offset_top = 178.0
			radar_widget.offset_right = 150.0
			radar_widget.offset_bottom = 310.0
	if is_instance_valid(city_map_button):
		city_map_button.offset_left = 132.0 if compact else 18.0
		city_map_button.offset_top = 252.0 if compact else 320.0
		city_map_button.offset_right = 260.0 if compact else 148.0
		city_map_button.offset_bottom = city_map_button.offset_top + 40.0
	if is_instance_valid(training_status_panel):
		training_status_panel.offset_left = 12.0 if compact else 24.0
		training_status_panel.offset_right = width - 12.0 if compact else 280.0
		training_status_panel.offset_top = -166.0 if compact else -140.0
		training_status_panel.offset_bottom = -12.0 if compact else -24.0
	if is_instance_valid(operator_label):
		operator_label.offset_left = -width + 12.0 if compact else -300.0
		operator_label.offset_right = -12.0 if compact else -24.0
		operator_label.visible = not compact
		operator_label.offset_top = 164.0
		operator_label.offset_bottom = 192.0
