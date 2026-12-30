extends Node3D

const MAP_SCENES := {
	"training_sector": "res://scenes/maps/training_sector.tscn",
	"drone_sweep": "res://scenes/maps/drone_sweep.tscn",
	"evac_route": "res://scenes/maps/evac_route.tscn",
	"power_grid": "res://scenes/maps/power_grid.tscn",
	"safe_passage": "res://scenes/maps/safe_passage.tscn"
}

func _ready() -> void:
	var mission_id := Campaign.selected_mission
	var scene_path: String = MAP_SCENES.get(mission_id, MAP_SCENES["training_sector"])
	var packed_map := load(scene_path) as PackedScene
	if packed_map == null:
		push_error("Mission map could not be loaded: " + scene_path)
		return
	var map_instance := packed_map.instantiate()
	map_instance.name = "ActiveMissionMap"
	add_child(map_instance)
