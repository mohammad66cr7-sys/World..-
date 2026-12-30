extends Node3D

signal prompt_changed(text: String, available: bool)
signal dialogue_shown(speaker: String, message: String)

var player: Node3D
var npc_records: Array[Dictionary] = []
var nearby_index := -1
var scan_elapsed := 0.0

const NPC_DATA := {
	"training_sector": [
		{"id":"trainer","name":"FIELD TRAINER","position":Vector3(-2.5, 0.0, -6.0),"color":Color(0.18,0.55,0.72),"lines":["Welcome to Greybridge. This is a controlled exercise; take a moment to learn the district layout.","The team is waiting near the marked route. Keep communication clear and follow the objective marker."]},
		{"id":"teammate","name":"ROOK","position":Vector3(3.0, 0.0, -15.0),"color":Color(0.32,0.62,0.42),"lines":["I checked the practice area. The route is clear for the next part of the exercise.","If you need a reminder, the extraction marker is shown on your HUD."]}
	],
	"drone_sweep": [
		{"id":"analyst","name":"ELIAS","position":Vector3(-3.0, 0.0, -17.0),"color":Color(0.68,0.48,0.22),"lines":["The signal issue is limited to the training network. There is no reason to assume anything beyond the data we have.","I have logged the readings. Once the practice units are checked, head to the marked exit."]},
		{"id":"teammate","name":"NOVA","position":Vector3(3.0, 0.0, -24.0),"color":Color(0.28,0.62,0.72),"lines":["Good observation. A clear report helps the whole team understand what happened.","I will keep the status board updated while you finish the exercise."]}
	],
	"evac_route": [
		{"id":"volunteer","name":"MARA","position":Vector3(0.0, 0.0, -10.0),"color":Color(0.72,0.58,0.38),"lines":["Thank you for checking on us. A few people are still waiting near the community sign.","We can follow the green guide lights. Please let the team know our group is ready to move."]},
		{"id":"guide","name":"COMMUNITY GUIDE","position":Vector3(-3.0, 0.0, -18.0),"color":Color(0.30,0.66,0.48),"lines":["The meeting point is just ahead. The signs are visible even with the street lights out.","Everyone here has the directions. We appreciate the calm updates."]}
	],
	"power_grid": [
		{"id":"engineer","name":"GRID ENGINEER","position":Vector3(-3.0, 0.0, -16.0),"color":Color(0.72,0.62,0.28),"lines":["The municipal status board is responding again. Please confirm the district report at the marked control point.","The public lighting check is complete. Thank you for keeping the update accurate."]},
		{"id":"analyst","name":"ELIAS","position":Vector3(3.0, 0.0, -23.0),"color":Color(0.38,0.58,0.72),"lines":["The readings are stable. We should report only what the status board confirms.","I have saved the service check for the municipal team."]}
	],
	"safe_passage": [
		{"id":"coordinator","name":"GROUP COORDINATOR","position":Vector3(0.0, 0.0, -9.0),"color":Color(0.72,0.55,0.38),"lines":["Our group is ready. Please show us the marked pedestrian route to the meeting point.","Everyone understands the directions. We will stay together and follow the guide lights."]},
		{"id":"guide","name":"ROUTE GUIDE","position":Vector3(-3.0, 0.0, -21.0),"color":Color(0.30,0.66,0.48),"lines":["The safe meeting point is ahead, beside the green route markers.","Thank you for helping everyone reach the meeting point calmly."]}
	]
}

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node3D
	var entries: Array = NPC_DATA.get(Campaign.selected_mission, NPC_DATA["training_sector"])
	for entry in entries:
		_create_npc(entry)

func _process(delta: float) -> void:
	scan_elapsed += delta
	if scan_elapsed < 0.20:
		return
	scan_elapsed = 0.0
	_update_nearest_npc()

func _create_npc(data: Dictionary) -> void:
	var root := Node3D.new()
	root.name = "NPC_" + str(data["id"])
	root.position = data["position"]
	add_child(root)
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.38
	body_mesh.height = 1.45
	body.mesh = body_mesh
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = data["color"]
	body_material.roughness = 0.82
	body.material_override = body_material
	body.position.y = 0.85
	root.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.25
	head_mesh.height = 0.5
	head.mesh = head_mesh
	var head_material := StandardMaterial3D.new()
	head_material.albedo_color = Color(0.72, 0.58, 0.46)
	head.material_override = head_material
	head.position.y = 1.72
	root.add_child(head)
	var marker := MeshInstance3D.new()
	var marker_mesh := SphereMesh.new()
	marker_mesh.radius = 0.09
	marker_mesh.height = 0.18
	marker.mesh = marker_mesh
	var marker_material := StandardMaterial3D.new()
	marker_material.albedo_color = Color(0.95, 0.82, 0.35)
	marker_material.emission_enabled = true
	marker_material.emission = Color(0.7, 0.48, 0.12)
	marker_material.emission_energy_multiplier = 1.2
	marker.material_override = marker_material
	marker.position.y = 2.15
	root.add_child(marker)
	var label := Label3D.new()
	label.text = str(data["name"])
	label.position.y = 2.55
	label.font_size = 24
	label.modulate = Color(0.92, 0.96, 1.0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(label)
	npc_records.append({"node":root,"data":data,"dialogue_index":0})

func _update_nearest_npc() -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node3D
	if not is_instance_valid(player):
		return
	var best_index := -1
	var best_distance := 3.2
	for index in range(npc_records.size()):
		var record: Dictionary = npc_records[index]
		var npc: Node3D = record["node"]
		var distance := player.global_position.distance_to(npc.global_position)
		if distance < best_distance:
			best_distance = distance
			best_index = index
	if best_index != nearby_index:
		nearby_index = best_index
		if nearby_index >= 0:
			var data: Dictionary = npc_records[nearby_index]["data"]
			prompt_changed.emit("TALK • " + str(data["name"]), true)
		else:
			prompt_changed.emit("", false)
	elif nearby_index >= 0:
		var current_data: Dictionary = npc_records[nearby_index]["data"]
		prompt_changed.emit("TALK • " + str(current_data["name"]), true)

func has_nearby_npc() -> bool:
	return nearby_index >= 0 and nearby_index < npc_records.size()

func interact() -> void:
	if nearby_index < 0 or nearby_index >= npc_records.size():
		return
	var record: Dictionary = npc_records[nearby_index]
	var data: Dictionary = record["data"]
	var lines: Array = data["lines"]
	var line_index: int = int(record["dialogue_index"]) % lines.size()
	dialogue_shown.emit(str(data["name"]), str(lines[line_index]))
	record["dialogue_index"] = line_index + 1
	npc_records[nearby_index] = record

func get_map_positions() -> Array[Vector3]:
	var positions: Array[Vector3] = []
	for record in npc_records:
		var npc := record["node"] as Node3D
		positions.append(npc.global_position)
	return positions
