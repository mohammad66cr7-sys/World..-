extends Control

const GAME_SCENE := "res://scenes/main.tscn"
var selected_character := "vanguard"
var difficulty_option: OptionButton
var graphics_option: OptionButton
var volume_slider: HSlider
var menu_column: VBoxContainer
var settings_panel: PanelContainer
var upgrades_panel: PanelContainer
var missions_panel: PanelContainer
var character_buttons: Dictionary = {}
var upgrade_labels: Dictionary = {}
var mission_buttons: Dictionary = {}

func _ready() -> void:
	selected_character = GameSettings.selected_character
	_build_interface()

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color(0.025, 0.035, 0.05, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var shell := PanelContainer.new()
	shell.custom_minimum_size = Vector2(minf(560.0, get_viewport_rect().size.x - 32.0), 0)
	center.add_child(shell)
	menu_column = VBoxContainer.new()
	menu_column.add_theme_constant_override("separation", 14)
	shell.add_child(menu_column)
	var title := Label.new()
	title.text = "OPERATION: IRON SHADOW"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	menu_column.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "OFFLINE CAMPAIGN  •  MAIN MENU"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 13)
	menu_column.add_child(subtitle)
	_add_separator(menu_column)
	_add_label(menu_column, "SELECT YOUR OPERATOR")
	var character_row := HBoxContainer.new()
	character_row.add_theme_constant_override("separation", 8)
	menu_column.add_child(character_row)
	for profile_id in ["vanguard", "recon", "support"]:
		var profile := CharacterRoster.get_profile(profile_id)
		var button := Button.new()
		button.text = str(profile["display_name"]) + "\n" + str(profile["callsign"])
		button.custom_minimum_size = Vector2(0, 58)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_select_character.bind(profile_id))
		character_row.add_child(button)
		character_buttons[profile_id] = button
	_update_character_buttons()
	var start := Button.new()
	start.text = "NEW OPERATION"
	start.custom_minimum_size.y = 48
	start.pressed.connect(_start_new_game)
	menu_column.add_child(start)
	var continue_button := Button.new()
	continue_button.text = "CONTINUE OPERATION"
	continue_button.custom_minimum_size.y = 48
	continue_button.disabled = not GameProgress.has_progress
	continue_button.pressed.connect(_continue_game)
	menu_column.add_child(continue_button)
	var missions_button := Button.new()
	missions_button.text = "MISSION SELECT"
	missions_button.custom_minimum_size.y = 44
	missions_button.pressed.connect(_show_missions)
	menu_column.add_child(missions_button)
	var upgrades_button := Button.new()
	upgrades_button.text = "OPERATOR UPGRADES"
	upgrades_button.custom_minimum_size.y = 44
	upgrades_button.pressed.connect(_show_upgrades)
	menu_column.add_child(upgrades_button)
	var settings_button := Button.new()
	settings_button.text = "SETTINGS"
	settings_button.custom_minimum_size.y = 44
	settings_button.pressed.connect(_show_settings)
	menu_column.add_child(settings_button)
	var footer := Label.new()
	footer.text = "SINGLE PLAYER  •  NO INTERNET REQUIRED"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 11)
	menu_column.add_child(footer)

	settings_panel = PanelContainer.new()
	settings_panel.visible = false
	center.add_child(settings_panel)
	_build_settings()
	upgrades_panel = PanelContainer.new()
	upgrades_panel.visible = false
	center.add_child(upgrades_panel)
	_build_upgrades()
	missions_panel = PanelContainer.new()
	missions_panel.visible = false
	center.add_child(missions_panel)
	_build_missions()

func _build_settings() -> void:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	settings_panel.add_child(column)
	_add_label(column, "GAME SETTINGS")
	_add_label(column, "DIFFICULTY")
	difficulty_option = OptionButton.new()
	difficulty_option.add_item("Easy", 0)
	difficulty_option.add_item("Normal", 1)
	difficulty_option.add_item("Hard", 2)
	difficulty_option.select(_difficulty_index(GameSettings.difficulty))
	difficulty_option.item_selected.connect(_on_difficulty_changed)
	column.add_child(difficulty_option)
	_add_label(column, "GRAPHICS QUALITY")
	graphics_option = OptionButton.new()
	graphics_option.add_item("Low", 0)
	graphics_option.add_item("Medium", 1)
	graphics_option.add_item("High", 2)
	graphics_option.select(_graphics_index(GameSettings.graphics_quality))
	graphics_option.item_selected.connect(_on_graphics_changed)
	column.add_child(graphics_option)
	_add_label(column, "MASTER VOLUME")
	volume_slider = HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.05
	volume_slider.value = GameSettings.master_volume
	volume_slider.value_changed.connect(_on_volume_changed)
	column.add_child(volume_slider)
	_add_back_button(column)

func _build_upgrades() -> void:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	upgrades_panel.add_child(column)
	_add_label(column, "OPERATOR PROGRESSION")
	var level_label := Label.new()
	level_label.name = "LevelSummary"
	column.add_child(level_label)
	_add_label(column, "SPEND ONE UPGRADE POINT PER LEVEL")
	for id in ["mobility", "shield", "pulse"]:
		var row := HBoxContainer.new()
		column.add_child(row)
		var label := Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		upgrade_labels[id] = label
		var button := Button.new()
		button.text = "UPGRADE"
		button.pressed.connect(_buy_upgrade.bind(id))
		row.add_child(button)
	_add_back_button(column)
	_refresh_upgrades()

func _build_missions() -> void:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	missions_panel.add_child(column)
	_add_label(column, "CAMPAIGN MISSION BOARD")
	for mission in Campaign.MISSIONS:
		var button := Button.new()
		button.custom_minimum_size.y = 52
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_launch_mission.bind(mission["id"]))
		column.add_child(button)
		mission_buttons[mission["id"]] = button
	_add_back_button(column)
	_refresh_missions()

func _refresh_missions() -> void:
	for mission in Campaign.MISSIONS:
		var id: String = mission["id"]
		var button: Button = mission_buttons[id]
		var unlocked := Campaign.is_unlocked(id)
		var done := Campaign.completed_ids.has(id)
		button.disabled = not unlocked
		var status := "COMPLETED" if done else ("AVAILABLE" if unlocked else "LOCKED")
		button.text = "%s  •  %s  •  %d XP" % [mission["title"], status, mission["reward"]]

func _refresh_upgrades() -> void:
	if not is_instance_valid(upgrades_panel):
		return
	var column := upgrades_panel.get_child(0) as VBoxContainer
	var summary := column.get_node("LevelSummary") as Label
	summary.text = "LEVEL %d  •  XP %d / %d  •  POINTS %d" % [Progression.level, Progression.experience, Progression.xp_to_next_level(), Progression.upgrade_points]
	var descriptions := {"mobility": "MOBILITY  •  Move speed +", "shield": "SHIELD  •  Max shield +15", "pulse": "PULSE RANGE  •  Range +1"}
	for id in upgrade_labels:
		upgrade_labels[id].text = "%s  %d/%d" % [descriptions[id], Progression.get_upgrade_level(id), Progression.MAX_UPGRADE_LEVEL]

func _buy_upgrade(id: String) -> void:
	Progression.purchase_upgrade(id)
	_refresh_upgrades()

func _show_missions() -> void:
	_hide_all_panels()
	missions_panel.visible = true
	_refresh_missions()

func _show_upgrades() -> void:
	_hide_all_panels()
	upgrades_panel.visible = true
	_refresh_upgrades()

func _show_settings() -> void:
	_hide_all_panels()
	settings_panel.visible = true

func _hide_all_panels() -> void:
	menu_column.get_parent().visible = false
	settings_panel.visible = false
	upgrades_panel.visible = false
	missions_panel.visible = false

func _hide_panels() -> void:
	settings_panel.visible = false
	upgrades_panel.visible = false
	missions_panel.visible = false
	menu_column.get_parent().visible = true

func _add_back_button(parent: Node) -> void:
	var back := Button.new()
	back.text = "BACK TO MAIN MENU"
	back.custom_minimum_size.y = 44
	back.pressed.connect(_hide_panels)
	parent.add_child(back)

func _add_label(parent: Node, value: String) -> void:
	var label := Label.new()
	label.text = value
	parent.add_child(label)

func _add_separator(parent: Node) -> void:
	parent.add_child(HSeparator.new())

func _select_character(profile_id: String) -> void:
	selected_character = profile_id
	GameSettings.selected_character = profile_id
	GameSettings.save_settings()
	_update_character_buttons()

func _update_character_buttons() -> void:
	for profile_id in character_buttons:
		var button: Button = character_buttons[profile_id]
		button.disabled = profile_id == selected_character

func _start_new_game() -> void:
	GameProgress.clear_progress()
	Campaign.reset_data()
	Progression.reset_data()
	Campaign.select_mission("training_sector")
	GameSettings.selected_character = selected_character
	GameSettings.save_settings()
	get_tree().change_scene_to_file(GAME_SCENE)

func _continue_game() -> void:
	if not GameProgress.load_progress():
		return
	Campaign.select_mission(GameProgress.active_mission_id)
	GameSettings.selected_character = GameProgress.selected_character
	GameSettings.difficulty = GameProgress.difficulty
	GameSettings.save_settings()
	get_tree().change_scene_to_file(GAME_SCENE)

func _launch_mission(id: String) -> void:
	if not Campaign.select_mission(id):
		return
	GameProgress.clear_progress()
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_difficulty_changed(index: int) -> void:
	GameSettings.difficulty = ["easy", "normal", "hard"][index]
	GameSettings.save_settings()

func _on_graphics_changed(index: int) -> void:
	GameSettings.graphics_quality = ["low", "medium", "high"][index]
	GameSettings.save_settings()

func _on_volume_changed(value: float) -> void:
	GameSettings.set_volume(value)

func _difficulty_index(value: String) -> int:
	return {"easy": 0, "normal": 1, "hard": 2}.get(value, 1)

func _graphics_index(value: String) -> int:
	return {"low": 0, "medium": 1, "high": 2}.get(value, 2)
