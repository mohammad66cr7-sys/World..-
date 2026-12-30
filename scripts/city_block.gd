extends Node3D

const BUILDING_WIDTH := 7.0
const BUILDING_DEPTH := 9.0
const BUILDING_SPACING := 16.0

var mission_id := "training_sector"
var concrete_material: StandardMaterial3D
var dark_material: StandardMaterial3D
var window_material: StandardMaterial3D
var road_material: StandardMaterial3D
var sidewalk_material: StandardMaterial3D
var accent_material: StandardMaterial3D

func _ready() -> void:
	mission_id = Campaign.selected_mission
	_create_materials()
	_create_road()
	_create_buildings()
	_create_street_details()
	_create_mission_landmarks()

func _create_materials() -> void:
	var palette := {
		"training_sector": [Color(0.34, 0.38, 0.40), Color(0.14, 0.19, 0.23), Color(0.10, 0.34, 0.43), Color(0.16, 0.18, 0.20), Color(0.42, 0.43, 0.40), Color(0.18, 0.62, 0.78)],
		"drone_sweep": [Color(0.31, 0.34, 0.35), Color(0.12, 0.15, 0.17), Color(0.26, 0.35, 0.39), Color(0.12, 0.13, 0.14), Color(0.36, 0.37, 0.35), Color(0.80, 0.52, 0.20)],
		"evac_route": [Color(0.40, 0.35, 0.31), Color(0.18, 0.15, 0.14), Color(0.34, 0.28, 0.20), Color(0.13, 0.12, 0.11), Color(0.48, 0.43, 0.36), Color(0.28, 0.68, 0.48)]
	}
	var colors: Array = palette.get(mission_id, palette["training_sector"])
	concrete_material = _material(colors[0])
	dark_material = _material(colors[1])
	window_material = _material(colors[2], 0.15)
	road_material = _material(colors[3])
	sidewalk_material = _material(colors[4])
	accent_material = _material(colors[5], 1.1)

func _material(color: Color, emission_energy: float = 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	if emission_energy > 0.0:
		result.emission_enabled = true
		result.emission = color
		result.emission_energy_multiplier = emission_energy
	return result

func _create_road() -> void:
	_add_box_visual("MainRoad", Vector3(0, 0.025, 0), Vector3(11.0, 0.05, 66.0), road_material)
	_add_box_visual("LeftSidewalk", Vector3(-6.1, 0.08, 0), Vector3(1.1, 0.16, 66.0), sidewalk_material)
	_add_box_visual("RightSidewalk", Vector3(6.1, 0.08, 0), Vector3(1.1, 0.16, 66.0), sidewalk_material)
	for index in range(11):
		var z_position := -29.0 + float(index) * 5.8
		_add_box_visual("RoadDash", Vector3(0, 0.061, z_position), Vector3(0.13, 0.025, 2.4), accent_material)

func _create_buildings() -> void:
	var heights := [8.0, 11.0, 9.0, 13.0]
	if mission_id == "drone_sweep":
		heights = [12.0, 7.0, 14.0, 9.0]
	elif mission_id == "evac_route":
		heights = [6.0, 9.0, 7.0, 10.0]
	for side in [-1.0, 1.0]:
		for index in range(4):
			var height: float = heights[index]
			var z_position := -23.0 + float(index) * BUILDING_SPACING
			var x_position := side * (13.0 if mission_id != "drone_sweep" else 14.0)
			var building := StaticBody3D.new()
			building.name = "DistrictBuilding_%s_%d" % [str(side), index + 1]
			building.position = Vector3(x_position, height * 0.5, z_position)
			add_child(building)
			var mesh_instance := MeshInstance3D.new()
			var mesh := BoxMesh.new()
			mesh.size = Vector3(BUILDING_WIDTH, height, BUILDING_DEPTH)
			mesh_instance.mesh = mesh
			mesh_instance.material_override = concrete_material if index % 2 == 0 else dark_material
			building.add_child(mesh_instance)
			var collision := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			shape.size = mesh.size
			collision.shape = shape
			building.add_child(collision)
			_add_windows(building, height)

func _add_windows(building: StaticBody3D, height: float) -> void:
	var floors := int(height / 2.8)
	for floor_index in range(floors):
		for window_index in range(2):
			var window := MeshInstance3D.new()
			var pane := BoxMesh.new()
			pane.size = Vector3(1.15, 0.85, 0.07)
			window.mesh = pane
			window.material_override = window_material
			window.position = Vector3(-1.7 + float(window_index) * 3.4, -height * 0.5 + 1.8 + float(floor_index) * 2.5, BUILDING_DEPTH * 0.5 + 0.045)
			building.add_child(window)

func _create_street_details() -> void:
	var count := 8 if mission_id == "training_sector" else (5 if mission_id == "drone_sweep" else 10)
	for index in range(count):
		var side := -1.0 if index % 2 == 0 else 1.0
		var z_position := -25.0 + float(index) * 7.0
		var rubble_size := Vector3(0.8 + float(index % 3) * 0.35, 0.45, 0.7)
		var rubble := _add_box_visual("StreetDebris_%d" % index, Vector3(side * 7.0, 0.3, z_position), rubble_size, dark_material)
		rubble.rotation.y = float(index) * 0.37

func _create_mission_landmarks() -> void:
	match mission_id:
		"training_sector":
			_add_box_visual("TrainingGateLeft", Vector3(-3.8, 1.5, -10.5), Vector3(0.35, 3.0, 0.35), accent_material)
			_add_box_visual("TrainingGateRight", Vector3(3.8, 1.5, -10.5), Vector3(0.35, 3.0, 0.35), accent_material)
			_add_box_visual("TrainingGateTop", Vector3(0, 3.0, -10.5), Vector3(8.0, 0.35, 0.35), accent_material)
			_add_sign("TRAINING ZONE", Vector3(0, 3.7, -10.5))
		"drone_sweep":
			for index in range(3):
				var z_position := -5.0 - float(index) * 8.0
				_add_box_visual("SignalRelay_%d" % index, Vector3(-4.0 if index % 2 == 0 else 4.0, 1.8, z_position), Vector3(0.7, 3.6, 0.7), accent_material)
			_add_sign("SIGNAL TEST BLOCK", Vector3(0, 4.2, -17.0))
			_add_box_visual("ServiceCanopy", Vector3(0, 2.6, -25.0), Vector3(8.0, 0.35, 4.0), dark_material)
		"evac_route":
			_add_box_visual("MeetingPointArchLeft", Vector3(-4.0, 1.7, -12.0), Vector3(0.4, 3.4, 0.4), accent_material)
			_add_box_visual("MeetingPointArchRight", Vector3(4.0, 1.7, -12.0), Vector3(0.4, 3.4, 0.4), accent_material)
			_add_box_visual("MeetingPointArchTop", Vector3(0, 3.4, -12.0), Vector3(8.4, 0.4, 0.4), accent_material)
			_add_sign("COMMUNITY MEETING POINT", Vector3(0, 4.0, -12.0))
			for index in range(4):
				_add_box_visual("GuideLight_%d" % index, Vector3(-4.5 + float(index) * 3.0, 0.35, -19.0), Vector3(0.35, 0.7, 0.35), accent_material)

func _add_sign(text_value: String, sign_position: Vector3) -> void:
	var sign := Label3D.new()
	sign.text = text_value
	sign.position = sign_position
	sign.font_size = 30
	sign.modulate = Color(0.88, 0.94, 1.0)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(sign)

func _add_box_visual(node_name: String, world_position: Vector3, box_size: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = box_size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = world_position
	add_child(instance)
	return instance
