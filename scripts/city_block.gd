extends Node3D

const BUILDING_WIDTH := 7.0
const BUILDING_DEPTH := 9.0
const BUILDING_SPACING := 16.0

@export var mission_id := "training_sector"
var concrete_material: StandardMaterial3D
var dark_material: StandardMaterial3D
var window_material: StandardMaterial3D
var road_material: StandardMaterial3D
var sidewalk_material: StandardMaterial3D
var accent_material: StandardMaterial3D

func _ready() -> void:
	if mission_id.is_empty():
		mission_id = Campaign.selected_mission
	_create_materials()
	_configure_atmosphere()
	_create_road()
	_create_buildings()
	_create_street_details()
	_create_street_furniture()
	_create_mission_landmarks()
	_create_visual_accents()

func _create_materials() -> void:
	var palette := {
		"training_sector": [Color(0.34, 0.38, 0.40), Color(0.14, 0.19, 0.23), Color(0.10, 0.34, 0.43), Color(0.16, 0.18, 0.20), Color(0.42, 0.43, 0.40), Color(0.18, 0.62, 0.78)],
		"drone_sweep": [Color(0.31, 0.34, 0.35), Color(0.12, 0.15, 0.17), Color(0.26, 0.35, 0.39), Color(0.12, 0.13, 0.14), Color(0.36, 0.37, 0.35), Color(0.80, 0.52, 0.20)],
		"evac_route": [Color(0.40, 0.35, 0.31), Color(0.18, 0.15, 0.14), Color(0.34, 0.28, 0.20), Color(0.13, 0.12, 0.11), Color(0.48, 0.43, 0.36), Color(0.28, 0.68, 0.48)],
		"power_grid": [Color(0.27, 0.34, 0.38), Color(0.09, 0.14, 0.19), Color(0.18, 0.38, 0.48), Color(0.10, 0.12, 0.15), Color(0.35, 0.39, 0.41), Color(0.35, 0.78, 0.92)],
		"safe_passage": [Color(0.38, 0.40, 0.35), Color(0.14, 0.18, 0.16), Color(0.30, 0.40, 0.32), Color(0.12, 0.14, 0.13), Color(0.48, 0.48, 0.40), Color(0.42, 0.78, 0.48)]
	}
	var colors: Array = palette.get(mission_id, palette["training_sector"])
	# Mission palettes stay distinct while sharing a restrained, readable PBR finish.
	concrete_material = _material(colors[0], 0.0, 0.92, 0.0)
	dark_material = _material(colors[1], 0.0, 0.86, 0.08)
	window_material = _material(colors[2], 0.12, 0.24, 0.28)
	road_material = _material(colors[3], 0.0, 0.96, 0.0)
	sidewalk_material = _material(colors[4], 0.0, 0.88, 0.0)
	accent_material = _material(colors[5], 1.15, 0.32, 0.12)

func _material(color: Color, emission_energy: float = 0.0, surface_roughness: float = 0.78, surface_metallic: float = 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = surface_roughness
	result.metallic = surface_metallic
	if emission_energy > 0.0:
		result.emission_enabled = true
		result.emission = color
		result.emission_energy_multiplier = emission_energy
	return result

func _create_road() -> void:
	match mission_id:
		"training_sector":
			_add_box_visual("TrainingLane", Vector3(0, 0.025, -1.0), Vector3(11.0, 0.05, 66.0), road_material)
			_add_box_visual("TrainingSidewalkL", Vector3(-6.1, 0.08, -1.0), Vector3(1.1, 0.16, 66.0), sidewalk_material)
			_add_box_visual("TrainingSidewalkR", Vector3(6.1, 0.08, -1.0), Vector3(1.1, 0.16, 66.0), sidewalk_material)
			for index in range(11):
				_add_box_visual("TrainingDash_%d" % index, Vector3(0, 0.061, -30.0 + float(index) * 5.8), Vector3(0.13, 0.025, 2.4), accent_material)
		"drone_sweep":
			_add_box_visual("IndustrialApron", Vector3(0, 0.025, -8.0), Vector3(28.0, 0.05, 48.0), road_material)
			_add_box_visual("IndustrialWalkwayL", Vector3(-15.0, 0.08, -8.0), Vector3(1.0, 0.16, 48.0), sidewalk_material)
			_add_box_visual("IndustrialWalkwayR", Vector3(15.0, 0.08, -8.0), Vector3(1.0, 0.16, 48.0), sidewalk_material)
			for index in range(7):
				_add_box_visual("IndustrialBayLine_%d" % index, Vector3(-12.0 + float(index) * 4.0, 0.061, -8.0), Vector3(0.10, 0.025, 42.0), accent_material)
		"evac_route":
			_add_box_visual("CommunityPlaza", Vector3(0, 0.025, -10.0), Vector3(34.0, 0.05, 48.0), road_material)
			_add_box_visual("PlazaWalkway", Vector3(0, 0.08, -10.0), Vector3(5.0, 0.16, 50.0), sidewalk_material)
			_add_box_visual("PlazaCrossPath", Vector3(0, 0.09, -12.0), Vector3(32.0, 0.16, 3.0), sidewalk_material)
			for index in range(5):
				_add_box_visual("PlazaGuideStripe_%d" % index, Vector3(-12.0 + float(index) * 6.0, 0.061, -10.0), Vector3(0.14, 0.025, 44.0), accent_material)
		"power_grid":
			_add_box_visual("ServiceYard", Vector3(0, 0.025, -9.0), Vector3(36.0, 0.05, 54.0), road_material)
			_add_box_visual("ServiceLaneL", Vector3(-9.0, 0.08, -9.0), Vector3(4.0, 0.16, 54.0), sidewalk_material)
			_add_box_visual("ServiceLaneR", Vector3(9.0, 0.08, -9.0), Vector3(4.0, 0.16, 54.0), sidewalk_material)
			for index in range(8):
				_add_box_visual("ServiceMark_%d" % index, Vector3(-16.0 + float(index) * 4.5, 0.061, -9.0), Vector3(0.12, 0.025, 49.0), accent_material)
		"safe_passage":
			_add_box_visual("RiversidePromenade", Vector3(0, 0.025, -8.0), Vector3(20.0, 0.05, 58.0), road_material)
			_add_box_visual("PromenadeWalkL", Vector3(-11.0, 0.08, -8.0), Vector3(1.2, 0.16, 58.0), sidewalk_material)
			_add_box_visual("PromenadeWalkR", Vector3(11.0, 0.08, -8.0), Vector3(1.2, 0.16, 58.0), sidewalk_material)
			_add_box_visual("RiverEdge", Vector3(14.5, 0.12, -8.0), Vector3(5.0, 0.24, 58.0), dark_material)
			for index in range(9):
				_add_box_visual("PromenadeMarker_%d" % index, Vector3(-8.0, 0.061, -34.0 + float(index) * 6.5), Vector3(0.12, 0.025, 1.8), accent_material)

func _create_buildings() -> void:
	var heights: Array = [8.0, 11.0, 9.0, 13.0]
	var side_offsets: Array = [13.0, 13.0]
	var depth_positions: Array = [-23.0, -7.0, 9.0, 25.0]
	match mission_id:
		"drone_sweep":
			heights = [12.0, 7.0, 14.0, 9.0]
			side_offsets = [19.0, 19.0]
			depth_positions = [-27.0, -13.0, 1.0, 15.0]
		"evac_route":
			heights = [6.0, 9.0, 7.0, 10.0]
			side_offsets = [19.0, 19.0]
			depth_positions = [-28.0, -12.0, 4.0, 20.0]
		"power_grid":
			heights = [14.0, 12.0, 10.0, 15.0]
			side_offsets = [22.0, 22.0]
			depth_positions = [-28.0, -14.0, 0.0, 14.0]
		"safe_passage":
			heights = [7.0, 8.0, 6.0, 9.0]
			side_offsets = [15.0, 23.0]
			depth_positions = [-29.0, -14.0, 1.0, 16.0]
	for side_index in range(2):
		var side := -1.0 if side_index == 0 else 1.0
		for index in range(4):
			var height: float = heights[index]
			var z_position: float = depth_positions[index]
			var x_position := side * float(side_offsets[side_index])
			var building := Node3D.new()
			building.name = "EnterableBuilding_%s_%d" % [str(side), index + 1]
			building.position = Vector3(x_position, height * 0.5, z_position)
			building.add_to_group("enterable_buildings")
			add_child(building)
			_create_building_shell(building, height, side, concrete_material if index % 2 == 0 else dark_material)
			_add_windows(building, height, side)
			_add_facade_details(building, side, index, height)
			_add_architectural_trim(building, side, index, height)
			_create_interior_furnishing(building, side, index, height)


func _create_building_shell(building: Node3D, height: float, street_side: float, wall_material: Material) -> void:
	var room_height := 3.0
	var wall_thickness := 0.28
	var half_width := BUILDING_WIDTH * 0.5
	var half_depth := BUILDING_DEPTH * 0.5
	_add_room_piece(building, "InteriorFloor", Vector3(0, -height * 0.5 + 0.12, 0), Vector3(BUILDING_WIDTH, 0.24, BUILDING_DEPTH), sidewalk_material)
	_add_room_piece(building, "InteriorCeiling", Vector3(0, -height * 0.5 + room_height, 0), Vector3(BUILDING_WIDTH, 0.18, BUILDING_DEPTH), dark_material)
	_add_room_piece(building, "InteriorBackWall", Vector3(street_side * half_width, -height * 0.5 + room_height * 0.5, 0), Vector3(wall_thickness, room_height, BUILDING_DEPTH), wall_material)
	_add_room_piece(building, "InteriorSideWallA", Vector3(0, -height * 0.5 + room_height * 0.5, -half_depth), Vector3(BUILDING_WIDTH, room_height, wall_thickness), wall_material)
	_add_room_piece(building, "InteriorSideWallB", Vector3(0, -height * 0.5 + room_height * 0.5, half_depth), Vector3(BUILDING_WIDTH, room_height, wall_thickness), wall_material)
	var entrance_x := -street_side * half_width
	_add_room_piece(building, "EntranceWallLeft", Vector3(entrance_x, -height * 0.5 + room_height * 0.5, -2.7), Vector3(wall_thickness, room_height, 3.6), wall_material)
	_add_room_piece(building, "EntranceWallRight", Vector3(entrance_x, -height * 0.5 + room_height * 0.5, 2.7), Vector3(wall_thickness, room_height, 3.6), wall_material)
	_add_room_piece(building, "UpperBuildingVolume", Vector3(0, -height * 0.5 + room_height + maxf((height - room_height) * 0.5, 0.1), 0), Vector3(BUILDING_WIDTH, maxf(height - room_height, 0.2), BUILDING_DEPTH), wall_material)


func _add_architectural_trim(building: Node3D, street_side: float, building_index: int, building_height: float) -> void:
	var facade_x := -street_side * (BUILDING_WIDTH * 0.5 + 0.035)
	var trim_material := accent_material if building_index % 2 == 0 else dark_material
	# Roofline cap and vertical facade ribs give each block a distinct silhouette.
	_add_box_visual_on(building, "RooflineCap", Vector3(0.0, building_height * 0.5 - 0.12, 0.0), Vector3(BUILDING_WIDTH + 0.34, 0.24, BUILDING_DEPTH + 0.34), trim_material)
	for rib_index in range(3):
		var z_offset := -3.0 + float(rib_index) * 3.0
		_add_box_visual_on(building, "FacadeRib_%d" % rib_index, Vector3(facade_x, 0.0, z_offset), Vector3(0.12, building_height - 0.6, 0.16), dark_material)
	var panel_material := _material(Color(0.08, 0.42, 0.58), 0.85, 0.25, 0.55)
	_add_box_visual_on(building, "DistrictLightPanel", Vector3(facade_x - street_side * 0.08, 1.95, -3.15), Vector3(0.06, 0.42, 0.86), panel_material)

func _create_interior_furnishing(building: Node3D, street_side: float, building_index: int, building_height: float) -> void:
	var desk_material := _material(Color(0.20, 0.25, 0.28))
	var wood_material := _material(Color(0.30, 0.22, 0.16))
	var fabric_material := _material(Color(0.24, 0.34, 0.37))
	var terminal_material := _material(Color(0.12, 0.68, 0.78), 1.3)
	var warm_light := Color(0.78, 0.86, 1.0) if building_index % 2 == 0 else Color(1.0, 0.76, 0.52)
	var floor_y := -building_height * 0.5 + 0.24
	var interior_y := -building_height * 0.5 + 1.0

	# A low divider creates a second readable room zone without blocking the entrance.
	_add_room_piece(building, "InteriorDivider", Vector3(1.45, -building_height * 0.5 + 1.05, -1.15), Vector3(0.16, 2.1, 3.2), dark_material)
	_add_box_visual_on(building, "InteriorDesk", Vector3(-0.65, interior_y, 0.65), Vector3(2.0, 0.16, 0.8), desk_material)
	_add_box_visual_on(building, "InteriorDeskLegA", Vector3(-1.35, interior_y - 0.45, 0.65), Vector3(0.12, 0.9, 0.12), dark_material)
	_add_box_visual_on(building, "InteriorDeskLegB", Vector3(0.05, interior_y - 0.45, 0.65), Vector3(0.12, 0.9, 0.12), dark_material)
	_add_box_visual_on(building, "InteriorDisplay", Vector3(-0.65, interior_y + 0.52, 0.30), Vector3(0.95, 0.62, 0.10), terminal_material)

	# Seating, storage and wall shelving vary between buildings.
	_add_box_visual_on(building, "InteriorSeatBase", Vector3(-2.15, floor_y + 0.48, -2.35), Vector3(1.15, 0.18, 0.62), fabric_material)
	_add_box_visual_on(building, "InteriorSeatBack", Vector3(-2.15, floor_y + 0.88, -2.62), Vector3(1.15, 0.72, 0.14), fabric_material)
	_add_box_visual_on(building, "InteriorCabinet", Vector3(2.55, floor_y + 0.95, 2.7), Vector3(0.72, 1.9, 1.0), wood_material)
	_add_box_visual_on(building, "InteriorShelf", Vector3(-2.6, floor_y + 1.65, 2.8), Vector3(1.25, 0.12, 0.55), wood_material)
	for shelf_index in range(3):
		_add_box_visual_on(building, "ArchiveBox_%d" % shelf_index, Vector3(-2.95 + float(shelf_index) * 0.36, floor_y + 1.92, 2.8), Vector3(0.28, 0.38, 0.38), accent_material if shelf_index == building_index % 3 else dark_material)

	# A rug and ceiling fixtures make the room feel inhabited.
	_add_box_visual_on(building, "InteriorRug", Vector3(-0.7, floor_y + 0.025, -2.0), Vector3(2.8, 0.035, 2.0), fabric_material)
	for light_index in range(1):
		var light := OmniLight3D.new()
		light.name = "InteriorCeilingLight_%d" % light_index
		light.position = Vector3(0.0, -building_height * 0.5 + 2.72, -0.3)
		light.light_color = warm_light
		light.light_energy = 0.65
		light.omni_range = 5.5
		light.shadow_enabled = false
		building.add_child(light)
		_add_box_visual_on(building, "CeilingFixture_%d" % light_index, light.position - Vector3(0, 0.12, 0), Vector3(0.72, 0.08, 0.34), terminal_material)

	# Small mission-themed wall panels are decorative information, not combat equipment.
	var notice := Label3D.new()
	notice.text = _interior_notice_text(building_index)
	notice.position = Vector3(-3.15, -building_height * 0.5 + 2.15, -0.15)
	notice.rotation.y = -PI * 0.5
	notice.font_size = 20
	notice.modulate = Color(0.82, 0.90, 0.94)
	building.add_child(notice)

	var terminal := Area3D.new()
	terminal.name = "InteriorTerminal_%d" % building_index
	terminal.position = Vector3(-0.65, -building_height * 0.5 + 1.25, 0.1)
	terminal.add_to_group("interior_terminals")
	var shape_node := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2.0
	shape_node.shape = sphere
	terminal.add_child(shape_node)
	terminal.set_meta("display_name", _interior_terminal_title(building_index))
	building.add_child(terminal)
	var sign := Label3D.new()
	sign.text = _interior_terminal_title(building_index)
	sign.position = Vector3(-0.65, -building_height * 0.5 + 1.8, -1.0)
	sign.font_size = 18
	sign.modulate = Color(0.70, 0.90, 0.96)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	building.add_child(sign)

func _interior_notice_text(index: int) -> String:
	var notices := [
		"GREYBRIDGE PUBLIC RECORDS",
		"INDUSTRIAL SERVICE NOTICE",
		"COMMUNITY SUPPORT DESK",
		"POWER NETWORK STATUS",
		"SAFE ROUTE BULLETIN",
		"FACILITY MAINTENANCE"
	]
	return notices[index % notices.size()]

func _interior_terminal_title(index: int) -> String:
	var titles := ["CITY ARCHIVE", "SERVICE DIRECTORY", "COMMUNITY BULLETIN", "POWER STATUS", "ROUTE INFORMATION", "MAINTENANCE LOG", "WEATHER DESK", "VISITOR REGISTER"]
	return titles[index % titles.size()]

func _add_room_piece(parent: Node3D, node_name: String, local_position: Vector3, box_size: Vector3, material: Material) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = local_position
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = box_size
	visual.mesh = mesh
	visual.material_override = material
	body.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box_size
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)

func _add_box_visual_on(parent: Node3D, node_name: String, local_position: Vector3, box_size: Vector3, material: Material) -> void:
	var visual := MeshInstance3D.new()
	visual.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = box_size
	visual.mesh = mesh
	visual.material_override = material
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.position = local_position
	parent.add_child(visual)

func _add_windows(building: Node3D, height: float, street_side: float) -> void:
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

			var street_window := MeshInstance3D.new()
			var street_pane := BoxMesh.new()
			street_pane.size = Vector3(0.07, 0.85, 1.15)
			street_window.mesh = street_pane
			street_window.material_override = window_material
			street_window.position = Vector3(-street_side * (BUILDING_WIDTH * 0.5 + 0.045), -height * 0.5 + 1.8 + float(floor_index) * 2.5, -2.0 + float(window_index) * 4.0)
			building.add_child(street_window)

			var sill := MeshInstance3D.new()
			var sill_mesh := BoxMesh.new()
			sill_mesh.size = Vector3(0.10, 0.10, 1.35)
			sill.mesh = sill_mesh
			sill.material_override = dark_material
			sill.position = street_window.position + Vector3(-street_side * 0.035, -0.49, 0)
			building.add_child(sill)


func _add_facade_details(building: Node3D, street_side: float, building_index: int, building_height: float) -> void:
	var face_x := -street_side * (BUILDING_WIDTH * 0.5 + 0.08)
	var trim := _material(Color(0.10, 0.16, 0.20), 0.12)
	var neon := _material(Color(0.18, 0.72, 0.92), 1.8 if building_index % 2 == 0 else 1.2)
	_add_box_visual_on(building, "FacadeLowerTrim", Vector3(face_x, -building_height * 0.5 + 0.48, 0), Vector3(0.12, 0.16, BUILDING_DEPTH), trim)
	_add_box_visual_on(building, "FacadeUpperTrim", Vector3(face_x, -building_height * 0.5 + 2.85, 0), Vector3(0.12, 0.12, BUILDING_DEPTH), trim)
	_add_box_visual_on(building, "FacadeNeonPanel", Vector3(face_x - street_side * 0.10, -building_height * 0.5 + 2.35, -1.65), Vector3(0.10, 0.62, 2.55), neon)
	var label := Label3D.new()
	label.text = _interior_terminal_title(building_index)
	label.position = Vector3(face_x - street_side * 0.17, -building_height * 0.5 + 2.35, -1.65)
	label.rotation.y = -street_side * PI * 0.5
	label.font_size = 18
	label.modulate = Color(0.82, 0.96, 1.0)
	label.outline_size = 5
	building.add_child(label)

func _create_visual_accents() -> void:
	var paint := _material(Color(0.82, 0.84, 0.78), 0.05)
	var glow := _material(Color(0.12, 0.65, 0.86), 1.5)
	# Reflective lane studs and short painted curb sections.
	for index in range(12):
		var z_position := -31.0 + float(index) * 5.2
		_add_box_visual("LaneReflector_%d" % index, Vector3(-0.42, 0.085, z_position), Vector3(0.18, 0.035, 0.34), glow)
		_add_box_visual("CurbPaint_%d" % index, Vector3(5.58, 0.17, z_position), Vector3(0.08, 0.035, 1.15), paint)
	# Small planted areas soften the hard street geometry.
	for index in range(4):
		var side: float = -1.0 if index % 2 == 0 else 1.0
		var z_position := -18.0 + float(index) * 12.0
		_add_box_visual("PlanterBase_%d" % index, Vector3(side * 7.0, 0.32, z_position), Vector3(1.25, 0.58, 1.1), dark_material)
		_add_box_visual("PlanterSoil_%d" % index, Vector3(side * 7.0, 0.63, z_position), Vector3(1.08, 0.08, 0.92), road_material)
		for leaf_index in range(3):
			var leaf := _add_box_visual("PlanterLeaf_%d_%d" % [index, leaf_index], Vector3(side * 7.0 + (float(leaf_index) - 1.0) * 0.24, 0.92, z_position), Vector3(0.16, 0.62, 0.16), glow if leaf_index == 0 else accent_material)
			leaf.rotation.z = (float(leaf_index) - 1.0) * 0.28
	# Fine-grain street dressing: drainage grates and low-profile pedestrian bollards.
	var grate_material := _material(Color(0.075, 0.095, 0.11), 0.0, 0.68, 0.42)
	for index in range(4):
		var side: float = -1.0 if index % 2 == 0 else 1.0
		var z_position := -20.0 + float(index) * 13.0
		_add_box_visual("DrainageGrate_%d" % index, Vector3(side * 5.72, 0.19, z_position), Vector3(0.42, 0.035, 0.82), grate_material)
		for slot_index in range(3):
			_add_box_visual("DrainageSlot_%d_%d" % [index, slot_index], Vector3(side * 5.72, 0.211, z_position - 0.25 + float(slot_index) * 0.25), Vector3(0.30, 0.012, 0.045), dark_material)
	for index in range(4):
		var side := -1.0 if index % 2 == 0 else 1.0
		var z_position: float = 12.0 + float(index / 2) * 1.1
		_add_box_visual("WalkwayBollard_%d" % index, Vector3(side * 4.9, 0.48, z_position), Vector3(0.20, 0.88, 0.20), dark_material)
		_add_box_visual("WalkwayBollardBand_%d" % index, Vector3(side * 4.9, 0.66, z_position), Vector3(0.215, 0.12, 0.215), accent_material)
	# Mission district wayfinding plates.
	var district_text: String = str({
		"training_sector": "TRAINING DISTRICT",
		"drone_sweep": "INDUSTRIAL DISTRICT",
		"evac_route": "COMMUNITY DISTRICT",
		"power_grid": "UTILITY DISTRICT",
		"safe_passage": "RIVERSIDE DISTRICT"
	}.get(mission_id, "GREYBRIDGE"))
	_add_sign(district_text, Vector3(0, 4.8, 24.0))

func _create_street_details() -> void:
	var count := 8 if mission_id == "training_sector" else (5 if mission_id == "drone_sweep" else 10)
	for index in range(count):
		var side := -1.0 if index % 2 == 0 else 1.0
		var z_position := -25.0 + float(index) * 7.0
		var rubble_size := Vector3(0.8 + float(index % 3) * 0.35, 0.45, 0.7)
		var rubble := _add_box_visual("StreetDebris_%d" % index, Vector3(side * 7.0, 0.3, z_position), rubble_size, dark_material)
		rubble.rotation.y = float(index) * 0.37

func _configure_atmosphere() -> void:
	var world := get_tree().current_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world and world.environment:
		world.environment.fog_enabled = true
		world.environment.fog_light_color = Color(0.30, 0.36, 0.42)
		world.environment.fog_density = 0.006
		world.environment.fog_sky_affect = 0.35

func _create_street_furniture() -> void:
	for index in range(6):
		var side := -1.0 if index % 2 == 0 else 1.0
		var z_position := -25.0 + float(index) * 10.0
		var x_position := side * 5.65
		_add_box_visual("LampPost_%d" % index, Vector3(x_position, 1.65, z_position), Vector3(0.12, 3.3, 0.12), dark_material)
		_add_box_visual("LampArm_%d" % index, Vector3(x_position - side * 0.28, 3.18, z_position), Vector3(0.58, 0.10, 0.10), dark_material)
		_add_box_visual("LampHead_%d" % index, Vector3(x_position - side * 0.52, 3.10, z_position), Vector3(0.42, 0.14, 0.30), accent_material)
		_add_box_visual("LampBase_%d" % index, Vector3(x_position, 0.28, z_position), Vector3(0.34, 0.48, 0.34), dark_material)
		var street_light := OmniLight3D.new()
		street_light.name = "StreetGlow_%d" % index
		street_light.position = Vector3(x_position - side * 0.52, 3.02, z_position)
		street_light.light_color = Color(0.34, 0.68, 0.92) if mission_id == "power_grid" else Color(0.82, 0.72, 0.52)
		street_light.light_energy = 0.48
		street_light.omni_range = 6.5
		street_light.shadow_enabled = false
		add_child(street_light)

	for index in range(8):
		var z_position := -27.0 + float(index) * 7.2
		_add_box_visual("RoadEdgeMarker_%d" % index, Vector3(-5.35, 0.13, z_position), Vector3(0.12, 0.18, 0.70), accent_material)
		_add_box_visual("RoadEdgeMarkerR_%d" % index, Vector3(5.35, 0.13, z_position), Vector3(0.12, 0.18, 0.70), accent_material)

	for index in range(3):
		var z_position := 15.0 + float(index) * 2.0
		_add_box_visual("CrosswalkStripe_%d" % index, Vector3(0, 0.075, z_position), Vector3(8.5, 0.025, 0.22), sidewalk_material)

	for side in [-1.0, 1.0]:
		var bench_position := Vector3(side * 6.25, 0.48, 9.0)
		_add_box_visual("BenchSeat_%s" % str(side), bench_position, Vector3(1.45, 0.12, 0.42), dark_material)
		_add_box_visual("BenchBack_%s" % str(side), bench_position + Vector3(0, 0.42, 0.18), Vector3(1.45, 0.58, 0.10), concrete_material)
		for leg_side in [-1.0, 1.0]:
			_add_box_visual("BenchLeg_%s_%s" % [str(side), str(leg_side)], bench_position + Vector3(leg_side * 0.55, -0.25, 0), Vector3(0.10, 0.50, 0.10), dark_material)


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
		"power_grid":
			_add_box_visual("PowerStationBase", Vector3(0, 0.6, -23.0), Vector3(8.0, 1.2, 5.0), dark_material)
			_add_box_visual("PowerStationCore", Vector3(0, 2.2, -23.0), Vector3(3.0, 2.0, 2.0), accent_material)
			_add_sign("MUNICIPAL POWER CONTROL", Vector3(0, 4.0, -23.0))
			for index in range(4):
				_add_box_visual("PowerRouteBeacon_%d" % index, Vector3(-4.0 + float(index) * 2.6, 0.55, -8.0 - float(index) * 3.0), Vector3(0.32, 1.1, 0.32), accent_material)
		"safe_passage":
			_add_box_visual("SafeRouteArchLeft", Vector3(-4.0, 1.7, -25.0), Vector3(0.4, 3.4, 0.4), accent_material)
			_add_box_visual("SafeRouteArchRight", Vector3(4.0, 1.7, -25.0), Vector3(0.4, 3.4, 0.4), accent_material)
			_add_box_visual("SafeRouteArchTop", Vector3(0, 3.4, -25.0), Vector3(8.4, 0.4, 0.4), accent_material)
			_add_sign("SAFE COMMUNITY POINT", Vector3(0, 4.0, -25.0))
			for index in range(5):
				_add_box_visual("SafeGuideLight_%d" % index, Vector3(-4.5 + float(index) * 2.2, 0.45, -12.0 - float(index) * 2.5), Vector3(0.38, 0.9, 0.38), accent_material)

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
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.position = world_position
	add_child(instance)
	return instance
