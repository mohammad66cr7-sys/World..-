extends Node3D

@onready var mission_director: Node = $MissionDirector
@onready var hud: CanvasLayer = $HUD
@onready var extraction_zone: Area3D = $ExtractionZone
@onready var player: CharacterBody3D = $Player

var autosave_elapsed := 0.0
const AUTOSAVE_INTERVAL := 12.0

func _ready() -> void:
	mission_director.objective_changed.connect(hud.set_objective)
	mission_director.mission_completed.connect(_on_mission_completed)
	extraction_zone.body_entered.connect(_on_extraction_zone_body_entered)
	hud.connect("character_selected", Callable(player, "apply_character"))
	hud.connect("training_pulse_requested", Callable(player, "use_training_pulse"))
	player.shield_changed.connect(hud.set_shield)
	player.pulse_feedback.connect(hud.set_feedback)

	if GameProgress.has_progress:
		player.global_position = GameProgress.checkpoint_position
		player.rotation = GameProgress.checkpoint_rotation
		GameSettings.selected_character = GameProgress.selected_character
		GameSettings.difficulty = GameProgress.difficulty

	player.apply_character(GameSettings.selected_character)
	player.apply_difficulty(GameSettings.difficulty)
	hud.set_selected_profile(GameSettings.selected_character)
	hud.set_shield(player.shield)

	if GameProgress.has_progress:
		mission_director.restore_completed(GameProgress.objective_completed)
	else:
		_save_progress()

	var sun := get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun:
		sun.shadow_enabled = GameSettings.graphics_quality == "high"

func _process(delta: float) -> void:
	autosave_elapsed += delta
	if autosave_elapsed >= AUTOSAVE_INTERVAL and not get_tree().paused:
		autosave_elapsed = 0.0
		_save_progress()

func _on_extraction_zone_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		mission_director.complete_first_objective()
		_save_progress()

func _on_mission_completed(_summary: String) -> void:
	_save_progress()

func _save_progress() -> void:
	if is_instance_valid(player) and is_instance_valid(mission_director):
		GameProgress.save_progress(player.global_position, player.rotation, mission_director.completed, player.selected_character, GameSettings.difficulty)

func save_before_leaving() -> void:
	_save_progress()
