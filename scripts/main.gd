extends Node3D

@onready var mission_director: Node = $MissionDirector
@onready var hud: CanvasLayer = $HUD
@onready var extraction_zone: Area3D = $ExtractionZone
@onready var player: CharacterBody3D = $Player

func _ready() -> void:
	mission_director.objective_changed.connect(hud.set_objective)
	mission_director.mission_completed.connect(hud.show_completion)
	extraction_zone.body_entered.connect(_on_extraction_zone_body_entered)
	hud.connect("character_selected", Callable(player, "apply_character"))
	player.apply_character(GameSettings.selected_character)\n\tplayer.apply_difficulty(GameSettings.difficulty)\n\thud.set_selected_profile(GameSettings.selected_character)\n\tvar sun := get_node_or_null("DirectionalLight3D") as DirectionalLight3D\n\tif sun:\n\t\tsun.shadow_enabled = GameSettings.graphics_quality != "low"

func _on_extraction_zone_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		mission_director.complete_first_objective()
