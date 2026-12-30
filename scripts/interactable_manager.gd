extends Node3D

signal prompt_changed(message: String, available: bool)
signal panel_activated(panel_id: String, panel_title: String)

var player: Node3D
var panels: Array[Dictionary] = []
var nearby_index := -1
var scan_elapsed := 0.0

const PANEL_DATA := [
	{"id":"north_relay","title":"NORTH RELAY","position":Vector3(-3.0, 0.0, -11.0),"detail":"North district service status verified."},
	{"id":"central_board","title":"CENTRAL STATUS","position":Vector3(3.0, 0.0, -17.0),"detail":"Central public lighting status verified."},
	{"id":"south_control","title":"SOUTH CONTROL","position":Vector3(0.0, 0.0, -24.0),"detail":"South district control status verified."}
]

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node3D
	if Campaign.selected_mission == "power_grid":
		for data in PANEL_DATA:
			_create_panel(data)

func _process(delta: float) -> void:
	scan_elapsed += delta
	if scan_elapsed < 0.12:
		return
	scan_elapsed = 0.0
	_update_nearest_panel()

func _create_panel(data: Dictionary) -> void:
	var root := Node3D.new()
	root.name = "ControlPanel_" + str(data["id"])
	root.position = data["position"]
	add_child(root)

	var stand := MeshInstance3D.new()
	var stand_mesh := BoxMesh.new()
	stand_mesh.size = Vector3(0.72, 1.15, 0.42)
	stand.mesh = stand_mesh
	stand.position.y = 0.58
	var stand_material := StandardMaterial3D.new()
	stand_material.albedo_color = Color(0.10, 0.16, 0.21)
	stand_material.metallic = 0.55
	stand_material.roughness = 0.42
	stand.material_override = stand_material
	root.add_child(stand)

	var screen := MeshInstance3D.new()
	var screen_mesh := BoxMesh.new()
	screen_mesh.size = Vector3(0.52, 0.38, 0.035)
	screen.mesh = screen_mesh
	screen.position = Vector3(0, 0.88, -0.23)
	var screen_material := StandardMaterial3D.new()
	screen_material.albedo_color = Color(0.08, 0.55, 0.68)
	screen_material.emission_enabled = true
	screen_material.emission = Color(0.04, 0.35, 0.52)
	screen_material.emission_energy_multiplier = 0.8
	screen.material_override = screen_material
	root.add_child(screen)

	var status := MeshInstance3D.new()
	var status_mesh := SphereMesh.new()
	status_mesh.radius = 0.07
	status_mesh.height = 0.14
	status.mesh = status_mesh
	status.position = Vector3(0, 1.2, 0)
	var status_material := StandardMaterial3D.new()
	status_material.albedo_color = Color(0.95, 0.68, 0.20)
	status_material.emission_enabled = true
	status_material.emission = Color(0.8, 0.38, 0.06)
	status_material.emission_energy_multiplier = 1.0
	status.material_override = status_material
	root.add_child(status)

	var label := Label3D.new()
	label.text = str(data["title"])
	label.position = Vector3(0, 1.55, 0)
	label.font_size = 22
	label.modulate = Color(0.88, 0.96, 1.0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(label)

	panels.append({"node":root,"data":data,"activated":false,"screen":screen,"status":status})

func _update_nearest_panel() -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node3D
	if not is_instance_valid(player):
		return
	var best_index := -1
	var best_distance := 3.25
	for index in range(panels.size()):
		var record: Dictionary = panels[index]
		if bool(record["activated"]):
			continue
		var panel_node: Node3D = record["node"]
		var distance := player.global_position.distance_to(panel_node.global_position)
		if distance < best_distance:
			best_distance = distance
			best_index = index
	if best_index != nearby_index:
		nearby_index = best_index
		if nearby_index >= 0:
			var data: Dictionary = panels[nearby_index]["data"]
			prompt_changed.emit("USE PANEL • " + str(data["title"]), true)
		else:
			prompt_changed.emit("", false)

func has_nearby_panel() -> bool:
	return nearby_index >= 0 and nearby_index < panels.size()

func interact() -> void:
	if not has_nearby_panel():
		return
	var record: Dictionary = panels[nearby_index]
	if bool(record["activated"]):
		return
	record["activated"] = true
	var screen := record["screen"] as MeshInstance3D
	var screen_material := StandardMaterial3D.new()
	screen_material.albedo_color = Color(0.16, 0.78, 0.38)
	screen_material.emission_enabled = true
	screen_material.emission = Color(0.08, 0.55, 0.20)
	screen_material.emission_energy_multiplier = 1.0
	screen.material_override = screen_material
	var status := record["status"] as MeshInstance3D
	var status_material := StandardMaterial3D.new()
	status_material.albedo_color = Color(0.20, 0.95, 0.42)
	status_material.emission_enabled = true
	status_material.emission = Color(0.08, 0.72, 0.22)
	status_material.emission_energy_multiplier = 1.2
	status.material_override = status_material
	var data: Dictionary = record["data"]
	panel_activated.emit(str(data["id"]), str(data["detail"]))
	panels[nearby_index] = record
	nearby_index = -1
	prompt_changed.emit("", false)

func get_activated_count() -> int:
	var total := 0
	for record in panels:
		if bool(record["activated"]):
			total += 1
	return total

func get_map_positions() -> Array[Vector3]:
	var positions: Array[Vector3] = []
	for record in panels:
		if not bool(record["activated"]):
			var panel := record["node"] as Node3D
			positions.append(panel.global_position)
	return positions
