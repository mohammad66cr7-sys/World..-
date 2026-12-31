extends Control

const GAME_SCENE := "res://scenes/main.tscn"
var selected_character := "vanguard"
var difficulty_option: OptionButton
var difficulty_info: Label
var graphics_option: OptionButton
var volume_slider: HSlider
var volume_value_label: Label
var menu_column: VBoxContainer
var menu_shell: PanelContainer
var menu_title: Label
var menu_subtitle: Label
var settings_panel: PanelContainer
var upgrades_panel: PanelContainer
var missions_panel: PanelContainer
var story_panel: PanelContainer
var cosmetics_panel: PanelContainer
var achievements_panel: PanelContainer
var save_slots_panel: PanelContainer
var cosmetics_option: OptionButton
var cosmetics_status: Label
var story_column: VBoxContainer
var story_mission_id := "training_sector"
var character_buttons: Dictionary = {}
var character_status_labels: Dictionary = {}
var upgrade_labels: Dictionary = {}
var mission_buttons: Dictionary = {}
var mission_status_labels: Dictionary = {}
var mission_brief_labels: Dictionary = {}

func _ready() -> void:
	AudioManager.play_menu_music()
	selected_character = GameSettings.selected_character
	_build_interface()
	_apply_menu_theme()
	_apply_menu_layout()
	get_viewport().size_changed.connect(_apply_menu_layout)

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color(0.025, 0.035, 0.05, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var center := ScrollContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	center.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	center.follow_focus = true
	add_child(center)
	var center_content := CenterContainer.new()
	center_content.custom_minimum_size = Vector2(0.0, get_viewport_rect().size.y)
	center_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.add_child(center_content)
	var shell := PanelContainer.new()
	menu_shell = shell
	shell.custom_minimum_size = Vector2(minf(560.0, get_viewport_rect().size.x - 32.0), 0)
	center_content.add_child(shell)
	menu_column = VBoxContainer.new()
	menu_column.add_theme_constant_override("separation", 14)
	shell.add_child(menu_column)
	var title := Label.new()
	menu_title = title
	title.text = "OPERATION: IRON SHADOW"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	menu_column.add_child(title)
	var subtitle := Label.new()
	menu_subtitle = subtitle
	subtitle.text = "OFFLINE CAMPAIGN  •  MAIN MENU"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 13)
	menu_column.add_child(subtitle)
	_add_separator(menu_column)
	_add_label(menu_column, "SELECT YOUR OPERATOR")
	_build_character_select(menu_column)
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
	var story_button := Button.new()
	story_button.text = "STORY DOSSIER"
	story_button.custom_minimum_size.y = 44
	story_button.pressed.connect(_open_selected_story)
	menu_column.add_child(story_button)
	var upgrades_button := Button.new()
	upgrades_button.text = "OPERATOR UPGRADES"
	upgrades_button.custom_minimum_size.y = 44
	upgrades_button.pressed.connect(_show_upgrades)
	menu_column.add_child(upgrades_button)
	var cosmetics_button := Button.new()
	cosmetics_button.text = "OPERATOR APPEARANCE"
	cosmetics_button.custom_minimum_size.y = 44
	cosmetics_button.pressed.connect(_show_cosmetics)
	menu_column.add_child(cosmetics_button)
	var achievements_button := Button.new()
	achievements_button.text = "ACHIEVEMENTS"
	achievements_button.custom_minimum_size.y = 44
	achievements_button.pressed.connect(_show_achievements)
	menu_column.add_child(achievements_button)
	var saves_button := Button.new()
	saves_button.text = "SAVE SLOTS"
	saves_button.custom_minimum_size.y = 44
	saves_button.pressed.connect(_show_save_slots)
	menu_column.add_child(saves_button)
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
	center_content.add_child(settings_panel)
	_build_settings()
	upgrades_panel = PanelContainer.new()
	upgrades_panel.visible = false
	center_content.add_child(upgrades_panel)
	_build_upgrades()
	cosmetics_panel = PanelContainer.new()
	cosmetics_panel.visible = false
	center_content.add_child(cosmetics_panel)
	_build_cosmetics()
	missions_panel = PanelContainer.new()
	missions_panel.visible = false
	center_content.add_child(missions_panel)
	_build_missions()
	story_panel = PanelContainer.new()
	story_panel.visible = false
	center_content.add_child(story_panel)
	_build_story_panel()
	achievements_panel = PanelContainer.new()
	achievements_panel.visible = false
	center_content.add_child(achievements_panel)
	_build_achievements()
	save_slots_panel = PanelContainer.new()
	save_slots_panel.visible = false
	center_content.add_child(save_slots_panel)
	_build_save_slots()
	_apply_menu_theme()



func _build_character_select(parent: VBoxContainer) -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "OperatorCardsScroll"
	scroll.custom_minimum_size = Vector2(0, 154)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(scroll)
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 9)
	scroll.add_child(cards)
	for profile_id in ["vanguard", "recon", "support"]:
		var profile := CharacterRoster.get_profile(profile_id)
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(166, 136)
		card.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		cards.add_child(card)
		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation", 5)
		card.add_child(content)
		var name_label := Label.new()
		name_label.text = str(profile["display_name"])
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.add_theme_font_size_override("font_size", 15)
		content.add_child(name_label)
		var callsign_label := Label.new()
		callsign_label.text = "CALLSIGN  •  " + str(profile["callsign"])
		callsign_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		callsign_label.add_theme_font_size_override("font_size", 11)
		callsign_label.add_theme_color_override("font_color", Color(0.30, 0.78, 0.88))
		content.add_child(callsign_label)
		var description := Label.new()
		description.text = str(profile["description"])
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		description.size_flags_vertical = Control.SIZE_EXPAND_FILL
		content.add_child(description)
		var status := Label.new()
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		status.add_theme_font_size_override("font_size", 11)
		content.add_child(status)
		character_status_labels[profile_id] = status
		var button := Button.new()
		button.text = "SELECT OPERATOR"
		button.custom_minimum_size.y = 34
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_select_character.bind(profile_id))
		content.add_child(button)
		character_buttons[profile_id] = button

func _build_save_slots() -> void:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	save_slots_panel.add_child(column)
	_add_label(column, "CAMPAIGN SAVE SLOTS")
	for slot_id in range(1, SaveSlots.AUTO_SLOT_ID + 1):
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		column.add_child(row)
		var info := Label.new()
		info.name = "SlotInfo_%d" % slot_id
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(info)
		var actions := HBoxContainer.new()
		row.add_child(actions)
		if slot_id <= SaveSlots.MANUAL_SLOT_COUNT:
			var save_button := Button.new()
			save_button.text = "SAVE CURRENT"
			save_button.pressed.connect(_save_slot.bind(slot_id))
			actions.add_child(save_button)
		var load_button := Button.new()
		load_button.text = "LOAD"
		load_button.disabled = not SaveSlots.has_slot(slot_id)
		load_button.pressed.connect(_load_slot.bind(slot_id))
		actions.add_child(load_button)
		var delete_button := Button.new()
		delete_button.text = "DELETE"
		delete_button.disabled = not SaveSlots.has_slot(slot_id)
		delete_button.pressed.connect(_delete_slot.bind(slot_id))
		actions.add_child(delete_button)
	_add_back_button(column)
	_refresh_save_slots()

func _refresh_save_slots() -> void:
	if not is_instance_valid(save_slots_panel):
		return
	var column := save_slots_panel.get_child(0) as VBoxContainer
	for slot_id in range(1, SaveSlots.AUTO_SLOT_ID + 1):
		var row := column.get_child(slot_id) as VBoxContainer
		var info := row.get_node("SlotInfo_%d" % slot_id) as Label
		var data := SaveSlots.get_slot_info(slot_id)
		var action_row := row.get_child(1) as HBoxContainer
		if not bool(data["exists"]):
			info.text = "AUTO SLOT" if slot_id == SaveSlots.AUTO_SLOT_ID else "MANUAL SLOT %d" % slot_id
			for button in action_row.get_children():
				button.disabled = button.text != "SAVE CURRENT"
		else:
			var stamp := Time.get_datetime_string_from_unix_time(int(data["timestamp"]), true)
			var mission := Campaign.get_mission(str(data["mission_id"]))
			info.text = "%s\n%s • %s • %s" % ["AUTO SLOT" if slot_id == SaveSlots.AUTO_SLOT_ID else "MANUAL SLOT %d" % slot_id, stamp, str(mission["title"]), str(data["character_id"]).to_upper()]
			for button in action_row.get_children():
				button.disabled = false

func _show_save_slots() -> void:
	_hide_all_panels()
	save_slots_panel.visible = true
	_refresh_save_slots()

func _save_slot(slot_id: int) -> void:
	if GameProgress.has_progress and SaveSlots.save_slot(slot_id):
		_refresh_save_slots()

func _load_slot(slot_id: int) -> void:
	if SaveSlots.load_slot(slot_id):
		get_tree().change_scene_to_file(GAME_SCENE)

func _delete_slot(slot_id: int) -> void:
	SaveSlots.delete_slot(slot_id)
	_refresh_save_slots()

func _build_achievements() -> void:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 9)
	achievements_panel.add_child(column)
	_add_label(column, "CAMPAIGN ACHIEVEMENTS")
	var summary := Label.new()
	summary.name = "AchievementSummary"
	column.add_child(summary)
	var list := VBoxContainer.new()
	list.name = "AchievementList"
	column.add_child(list)
	_add_back_button(column)
	_refresh_achievements()

func _refresh_achievements() -> void:
	if not is_instance_valid(achievements_panel):
		return
	var column := achievements_panel.get_child(0) as VBoxContainer
	var summary := column.get_node("AchievementSummary") as Label
	var list := column.get_node("AchievementList") as VBoxContainer
	for child in list.get_children():
		child.queue_free()
	var definitions := AchievementManager.get_definitions()
	summary.text = "UNLOCKED  %d / %d" % [AchievementManager.unlocked_ids.size(), definitions.size()]
	for item in definitions:
		var achievement_id := str(item["id"])
		var unlocked := AchievementManager.is_unlocked(achievement_id)
		var label := Label.new()
		label.text = "%s  •  %s\\n%s" % ["UNLOCKED" if unlocked else "LOCKED", str(item["title"]), str(item["description"])]
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		list.add_child(label)

func _show_achievements() -> void:
	_hide_all_panels()
	achievements_panel.visible = true
	_refresh_achievements()

func _build_settings() -> void:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 330)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_panel.add_child(scroll)
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = minf(500.0, get_viewport_rect().size.x - 64.0)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 12)
	scroll.add_child(column)
	_add_label(column, "GAME SETTINGS")
	_add_label(column, "Adjust the campaign experience and device presentation.")
	var difficulty_card := PanelContainer.new()
	column.add_child(difficulty_card)
	var difficulty_content := VBoxContainer.new()
	difficulty_content.add_theme_constant_override("separation", 6)
	difficulty_card.add_child(difficulty_content)
	_add_label(difficulty_content, "DIFFICULTY")
	var difficulty_note := Label.new()
	difficulty_note.text = "Changes challenge duration and mission reward bonuses."
	difficulty_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	difficulty_content.add_child(difficulty_note)
	difficulty_option = OptionButton.new()
	difficulty_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	difficulty_option.add_item("Easy", 0)
	difficulty_option.add_item("Normal", 1)
	difficulty_option.add_item("Hard", 2)
	difficulty_option.select(_difficulty_index(GameSettings.difficulty))
	difficulty_option.item_selected.connect(_on_difficulty_changed)
	difficulty_content.add_child(difficulty_option)
	difficulty_info = Label.new()
	difficulty_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	difficulty_content.add_child(difficulty_info)
	_refresh_difficulty_info()
	var graphics_card := PanelContainer.new()
	column.add_child(graphics_card)
	var graphics_content := VBoxContainer.new()
	graphics_content.add_theme_constant_override("separation", 6)
	graphics_card.add_child(graphics_content)
	_add_label(graphics_content, "GRAPHICS QUALITY")
	var graphics_note := Label.new()
	graphics_note.text = "Lower settings may help performance on less powerful devices."
	graphics_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	graphics_content.add_child(graphics_note)
	graphics_option = OptionButton.new()
	graphics_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	graphics_option.add_item("Low", 0)
	graphics_option.add_item("Medium", 1)
	graphics_option.add_item("High", 2)
	graphics_option.select(_graphics_index(GameSettings.graphics_quality))
	graphics_option.item_selected.connect(_on_graphics_changed)
	graphics_content.add_child(graphics_option)
	var audio_card := PanelContainer.new()
	column.add_child(audio_card)
	var audio_content := VBoxContainer.new()
	audio_content.add_theme_constant_override("separation", 6)
	audio_card.add_child(audio_content)
	_add_label(audio_content, "MASTER VOLUME")
	volume_value_label = Label.new()
	volume_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	audio_content.add_child(volume_value_label)
	volume_slider = HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.05
	volume_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	volume_slider.value = GameSettings.master_volume
	volume_slider.value_changed.connect(_on_volume_changed)
	audio_content.add_child(volume_slider)
	_refresh_volume_label()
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

func _build_cosmetics() -> void:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 11)
	cosmetics_panel.add_child(column)
	_add_label(column, "OPERATOR APPEARANCE")
	var profile_label := Label.new()
	profile_label.text = "SELECTED OPERATOR: " + selected_character.to_upper()
	column.add_child(profile_label)
	_add_label(column, "OUTFIT PRESET")
	cosmetics_option = OptionButton.new()
	cosmetics_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cosmetics_option.item_selected.connect(_on_cosmetic_selected)
	column.add_child(cosmetics_option)
	cosmetics_status = Label.new()
	cosmetics_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(cosmetics_status)
	var note := Label.new()
	note.text = "New colour sets unlock as your operator level increases."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(note)
	_add_back_button(column)
	_refresh_cosmetics()

func _refresh_cosmetics() -> void:
	if not is_instance_valid(cosmetics_option):
		return
	cosmetics_option.clear()
	var selected_id := Cosmetics.get_selected_id(selected_character)
	var selected_index := 0
	var index := 0
	var next_unlock := -1
	for outfit in Cosmetics.get_outfits(selected_character):
		var outfit_id := str(outfit["id"])
		var required_level := int(outfit["level"])
		var unlocked := Cosmetics.is_unlocked(selected_character, outfit_id)
		var entry_text := str(outfit["name"]) if unlocked else "%s  •  LEVEL %d" % [outfit["name"], required_level]
		cosmetics_option.add_item(entry_text)
		cosmetics_option.set_item_disabled(index, not unlocked)
		if outfit_id == selected_id and unlocked:
			selected_index = index
		if not unlocked and next_unlock < 0:
			next_unlock = required_level
		index += 1
	cosmetics_option.select(selected_index)
	if next_unlock > 0:
		cosmetics_status.text = "CURRENT: %s  •  NEXT OUTFIT: LEVEL %d" % [selected_id.to_upper(), next_unlock]
	else:
		cosmetics_status.text = "CURRENT: %s  •  ALL OUTFITS UNLOCKED" % selected_id.to_upper()

func _on_cosmetic_selected(index: int) -> void:
	var outfits := Cosmetics.get_outfits(selected_character)
	if index < 0 or index >= outfits.size():
		return
	var outfit_id := str(outfits[index]["id"])
	if Cosmetics.select_outfit(selected_character, outfit_id):
		_refresh_cosmetics()

func _show_cosmetics() -> void:
	_hide_all_panels()
	cosmetics_panel.visible = true
	_refresh_cosmetics()

func _build_missions() -> void:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	column.custom_minimum_size.x = minf(520.0, get_viewport_rect().size.x - 48.0)
	missions_panel.add_child(column)
	_add_label(column, "CAMPAIGN MISSION BOARD")
	var progress_label := Label.new()
	progress_label.name = "CampaignProgress"
	progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(progress_label)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 300)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	var cards_column := VBoxContainer.new()
	cards_column.add_theme_constant_override("separation", 9)
	cards_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(cards_column)
	for mission in Campaign.MISSIONS:
		var mission_id := str(mission["id"])
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cards_column.add_child(card)
		var card_content := VBoxContainer.new()
		card_content.add_theme_constant_override("separation", 5)
		card.add_child(card_content)
		var heading := Label.new()
		heading.text = str(mission["title"])
		heading.add_theme_font_size_override("font_size", 16)
		heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card_content.add_child(heading)
		var status := Label.new()
		status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card_content.add_child(status)
		mission_status_labels[mission_id] = status
		var brief := Label.new()
		brief.text = str(mission["brief"])
		brief.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card_content.add_child(brief)
		mission_brief_labels[mission_id] = brief
		var action := Button.new()
		action.custom_minimum_size.y = 42
		action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		action.pressed.connect(_launch_mission.bind(mission_id))
		card_content.add_child(action)
		mission_buttons[mission_id] = action
	_add_back_button(column)
	_refresh_missions()


func _build_story_panel() -> void:
	story_column = VBoxContainer.new()
	story_column.custom_minimum_size.x = minf(520.0, get_viewport_rect().size.x - 48.0)
	story_column.add_theme_constant_override("separation", 9)
	story_panel.add_child(story_column)
	_add_label(story_column, "STORY BRIEFING")
	var title := Label.new()
	title.name = "StoryTitle"
	title.add_theme_font_size_override("font_size", 23)
	story_column.add_child(title)
	var chapter := Label.new()
	chapter.name = "StoryChapter"
	story_column.add_child(chapter)
	var location := Label.new()
	location.name = "StoryLocation"
	story_column.add_child(location)
	var summary := Label.new()
	summary.name = "StorySummary"
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.custom_minimum_size.y = 68
	story_column.add_child(summary)
	var cast := Label.new()
	cast.name = "StoryCast"
	cast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_column.add_child(cast)
	_add_separator(story_column)
	var dialogue := Label.new()
	dialogue.name = "StoryDialogue"
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue.custom_minimum_size.y = 105
	story_column.add_child(dialogue)
	_add_label(story_column, "YOUR TEAM'S RESPONSE")
	for choice_id in ["careful", "people", "teamwork", "review", "reassure", "account"]:
		var button := Button.new()
		button.name = "Choice_" + choice_id
		button.pressed.connect(_choose_story_response.bind(choice_id))
		story_column.add_child(button)
	var result := Label.new()
	result.name = "StoryResult"
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.custom_minimum_size.y = 48
	story_column.add_child(result)
	var continue_button := Button.new()
	continue_button.text = "CONTINUE TO MISSION"
	continue_button.custom_minimum_size.y = 46
	continue_button.pressed.connect(_continue_from_story)
	story_column.add_child(continue_button)
	_add_back_button(story_column)

func _open_selected_story() -> void:
	_open_story(Campaign.selected_mission)

func _open_story(mission_id: String) -> void:
	story_mission_id = mission_id
	_hide_all_panels()
	story_panel.visible = true
	_refresh_story()

func _refresh_story() -> void:
	var data := StoryManager.get_story(story_mission_id)
	story_column.get_node("StoryTitle").text = str(data["title"])
	story_column.get_node("StoryChapter").text = str(data["chapter"])
	story_column.get_node("StoryLocation").text = str(data["location"])
	story_column.get_node("StorySummary").text = str(data["summary"])
	story_column.get_node("StoryCast").text = "TEAM: " + str(data["cast"])
	var dialogue_text := ""
	for line in data["dialogue"]:
		dialogue_text += "%s: %s\n" % [line["speaker"], line["line"]]
	story_column.get_node("StoryDialogue").text = dialogue_text
	var visible_ids: Array[String] = []
	for choice in data["choices"]:
		var choice_id := str(choice["id"])
		visible_ids.append(choice_id)
		var button := story_column.get_node("Choice_" + choice_id) as Button
		button.visible = true
		button.text = str(choice["label"])
		button.disabled = str(StoryManager.selected_responses.get(story_mission_id, "")) == choice_id
	for choice_id in ["careful", "people", "teamwork", "review", "reassure", "account"]:
		if not visible_ids.has(choice_id):
			(story_column.get_node("Choice_" + choice_id) as Button).visible = false
	story_column.get_node("StoryResult").text = StoryManager.get_choice_result(story_mission_id)

func _choose_story_response(choice_id: String) -> void:
	StoryManager.choose_response(story_mission_id, choice_id)
	_refresh_story()

func _continue_from_story() -> void:
	Campaign.select_mission(story_mission_id)
	GameProgress.clear_progress()
	GameSettings.selected_character = selected_character
	GameSettings.save_settings()
	AudioManager.play_ui()
	get_tree().change_scene_to_file(GAME_SCENE)

func _refresh_missions() -> void:
	var completed_count := Campaign.completed_ids.size()
	var progress := missions_panel.get_child(0).get_node_or_null("CampaignProgress") as Label
	if progress != null:
		progress.text = "CAMPAIGN PROGRESS  •  %d / %d COMPLETED" % [completed_count, Campaign.MISSIONS.size()]
	for mission in Campaign.MISSIONS:
		var id := str(mission["id"])
		var button := mission_buttons[id] as Button
		var status_label := mission_status_labels[id] as Label
		var unlocked := Campaign.is_unlocked(id)
		var done := Campaign.completed_ids.has(id)
		button.disabled = not unlocked
		var status := "COMPLETED" if done else ("AVAILABLE" if unlocked else "LOCKED")
		status_label.text = "%s  •  REWARD: %d XP" % [status, int(mission["reward"])]
		button.text = "REPLAY MISSION" if done else ("START MISSION" if unlocked else "LOCKED")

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
	cosmetics_panel.visible = false
	missions_panel.visible = false
	story_panel.visible = false
	achievements_panel.visible = false
	save_slots_panel.visible = false

func _hide_panels() -> void:
	settings_panel.visible = false
	upgrades_panel.visible = false
	cosmetics_panel.visible = false
	missions_panel.visible = false
	story_panel.visible = false
	achievements_panel.visible = false
	save_slots_panel.visible = false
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
		var is_selected: bool = profile_id == selected_character
		button.disabled = is_selected
		button.text = "SELECTED" if is_selected else "SELECT OPERATOR"
		var status: Label = character_status_labels[profile_id]
		status.text = "CURRENT OPERATOR" if is_selected else "AVAILABLE"
		status.add_theme_color_override("font_color", Color(0.35, 0.90, 0.72) if is_selected else Color(0.65, 0.75, 0.82))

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
	_open_story(id)

func _on_difficulty_changed(index: int) -> void:
	GameSettings.difficulty = ["easy", "normal", "hard"][index]
	GameSettings.save_settings()
	_refresh_difficulty_info()

func _refresh_difficulty_info() -> void:
	if not is_instance_valid(difficulty_info):
		return
	var time_percent := roundi((GameSettings.get_mission_time_multiplier() - 1.0) * 100.0)
	var reward_percent := roundi((GameSettings.get_mission_reward_multiplier() - 1.0) * 100.0)
	var time_text := "+%d%%" % time_percent if time_percent >= 0 else "%d%%" % time_percent
	var reward_text := "+%d%%" % reward_percent if reward_percent >= 0 else "%d%%" % reward_percent
	difficulty_info.text = "%s: CHALLENGE TIME %s  •  MISSION XP %s  •  TIME BONUS %d XP" % [GameSettings.get_difficulty_name(), time_text, reward_text, GameSettings.get_time_challenge_bonus()]

func _on_graphics_changed(index: int) -> void:
	GameSettings.graphics_quality = ["low", "medium", "high"][index]
	GameSettings.save_settings()

func _on_volume_changed(value: float) -> void:
	GameSettings.set_volume(value)
	_refresh_volume_label()

func _refresh_volume_label() -> void:
	if is_instance_valid(volume_value_label):
		volume_value_label.text = "%d%%" % roundi(GameSettings.master_volume * 100.0)

func _difficulty_index(value: String) -> int:
	return {"easy": 0, "normal": 1, "hard": 2}.get(value, 1)

func _graphics_index(value: String) -> int:
	return {"low": 0, "medium": 1, "high": 2}.get(value, 2)


func _apply_menu_theme() -> void:
	if is_instance_valid(menu_title):
		menu_title.add_theme_color_override("font_color", Color(0.90, 0.96, 1.0))
		menu_title.add_theme_color_override("font_shadow_color", Color(0.0, 0.55, 0.78, 0.55))
		menu_title.add_theme_constant_override("shadow_offset_x", 1)
		menu_title.add_theme_constant_override("shadow_offset_y", 2)
	if is_instance_valid(menu_subtitle):
		menu_subtitle.add_theme_color_override("font_color", Color(0.30, 0.78, 0.88))
	_apply_theme_recursive(self)

func _apply_theme_recursive(node: Node) -> void:
	if node is PanelContainer:
		var panel_style := StyleBoxFlat.new()
		panel_style.bg_color = Color(0.025, 0.055, 0.085, 0.96)
		panel_style.border_color = Color(0.12, 0.54, 0.68, 0.82)
		panel_style.set_border_width_all(1)
		panel_style.set_corner_radius_all(12)
		panel_style.content_margin_left = 18.0
		panel_style.content_margin_right = 18.0
		panel_style.content_margin_top = 16.0
		panel_style.content_margin_bottom = 16.0
		(node as PanelContainer).add_theme_stylebox_override("panel", panel_style)
	elif node is Button:
		_style_menu_button(node as Button)
	elif node is Label:
		var label := node as Label
		if label != menu_title and label != menu_subtitle:
			label.add_theme_color_override("font_color", Color(0.82, 0.89, 0.95))
	for child in node.get_children():
		_apply_theme_recursive(child)

func _style_menu_button(button: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.045, 0.12, 0.17, 0.98)
	normal.border_color = Color(0.14, 0.48, 0.60, 0.85)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(8)
	normal.content_margin_left = 12.0
	normal.content_margin_right = 12.0
	normal.content_margin_top = 7.0
	normal.content_margin_bottom = 7.0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.07, 0.23, 0.30, 1.0)
	hover.border_color = Color(0.28, 0.78, 0.90, 1.0)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.10, 0.31, 0.38, 1.0)
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(0.035, 0.065, 0.085, 0.85)
	disabled.border_color = Color(0.12, 0.20, 0.25, 0.7)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_color_override("font_color", Color(0.88, 0.95, 1.0))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_color_override("font_disabled_color", Color(0.40, 0.50, 0.56))
	button.add_theme_font_size_override("font_size", 14)

func _apply_menu_layout() -> void:
	if not is_instance_valid(menu_shell):
		return
	var viewport_size := get_viewport_rect().size
	var compact := viewport_size.x < 620.0
	menu_shell.custom_minimum_size.x = maxf(280.0, minf(560.0, viewport_size.x - 28.0))
	menu_column.add_theme_constant_override("separation", 10 if compact else 14)
	if is_instance_valid(menu_title):
		menu_title.add_theme_font_size_override("font_size", 22 if compact else 30)
	if is_instance_valid(menu_subtitle):
		menu_subtitle.add_theme_font_size_override("font_size", 11 if compact else 13)
	for child in menu_column.get_children():
		if child is Button:
			(child as Button).custom_minimum_size.y = 42.0 if compact else maxf(44.0, (child as Button).custom_minimum_size.y)
		elif child is HBoxContainer:
			for button in child.get_children():
				if button is Button:
					(button as Button).custom_minimum_size.y = 54.0 if compact else 58.0
