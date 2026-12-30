extends Node3D

signal activity_prompt_changed(message: String, available: bool)
signal activity_completed(activity_id: String, title: String, reward: int)

const SAVE_PATH := "user://iron_shadow_side_activities.cfg"
const REWARD_XP := 35
const ACTIVITY_POOL := [
	{"id":"supply_check","title":"CHECK COMMUNITY SUPPLIES","detail":"Community supply crate checked and its inventory note recorded.","position":Vector3(-4.2, 0.0, -6.0),"color":Color(0.35,0.68,0.48)},
	{"id":"notice_board","title":"READ DISTRICT NOTICE","detail":"The local notice board has been reviewed and the public update logged.","position":Vector3(4.2, 0.0, -18.0),"color":Color(0.35,0.62,0.82)},
	{"id":"street_report","title":"REPORT STREET LIGHT","detail":"A street-light service report has been sent to the municipal team.","position":Vector3(-4.2, 0.0, -28.0),"color":Color(0.82,0.64,0.30)},
	{"id":"first_aid_station","title":"CHECK HELP POINT","detail":"The community help point has been checked and marked available.","position":Vector3(4.2, 0.0, -8.0),"color":Color(0.72,0.42,0.38)},
	{"id":"route_marker","title":"VERIFY ROUTE MARKER","detail":"A public route marker has been checked and its status recorded.","position":Vector3(-4.2, 0.0, -21.0),"color":Color(0.42,0.72,0.55)}
]

var player: Node3D
var activities: Array[Dictionary] = []
var nearby_index := -1
var scan_elapsed := 0.0
var completed_ids: Array[String] = []

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node3D
	_load_completed()
	_create_activities()

func _process(delta: float) -> void:
	scan_elapsed += delta
	if scan_elapsed < 0.15:
		return
	scan_elapsed = 0.0
	_update_nearest_activity()

func _create_activities() -> void:
	var pool: Array = ACTIVITY_POOL.duplicate(true)
	var seed_value := abs(Campaign.selected_mission.hash())
	pool.shuffle()
	var selected: Array = []
	for index in range(3):
		selected.append(pool[index])
	for data in selected:
		var activity_id := str(data["id"])
		var already_done := completed_ids.has(activity_id)
		var root := Node3D.new()
		root.name = "SideActivity_" + activity_id
		root.position = data["position"]
		add_child(root)
		var crate := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.9, 0.75, 0.75)
		crate.mesh = mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = data["color"]
		material.roughness = 0.72
		crate.material_override = material
		crate.position.y = 0.4
		root.add_child(crate)
		var marker := MeshInstance3D.new()
		var marker_mesh := SphereMesh.new()
		marker_mesh.radius = 0.11
		marker_mesh.height = 0.22
		marker.mesh = marker_mesh
		var marker_material := StandardMaterial3D.new()
		marker_material.albedo_color = Color(0.95, 0.78, 0.30) if not already_done else Color(0.25, 0.85, 0.42)
		marker_material.emission_enabled = true
		marker_material.emission = marker_material.albedo_color
		marker_material.emission_energy_multiplier = 1.1
		marker.material_override = marker_material
		marker.position.y = 1.15
		root.add_child(marker)
		var label := Label3D.new()
		label.text = "COMPLETED" if already_done else "OPTIONAL"
		label.position.y = 1.55
		label.font_size = 20
		label.modulate = Color(0.88, 0.96, 1.0)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		root.add_child(label)
		activities.append({"node":root,"data":data,"completed":already_done,"marker":marker,"label":label})

func _update_nearest_activity() -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node3D
	if not is_instance_valid(player):
		return
	var best_index := -1
	var best_distance := 3.0
	for index in range(activities.size()):
		var record: Dictionary = activities[index]
		if bool(record["completed"]):
			continue
		var activity_node := record["node"] as Node3D
		var distance := player.global_position.distance_to(activity_node.global_position)
		if distance < best_distance:
			best_distance = distance
			best_index = index
	if best_index != nearby_index:
		nearby_index = best_index
		if nearby_index >= 0:
			var data: Dictionary = activities[nearby_index]["data"]
			activity_prompt_changed.emit("OPTIONAL • " + str(data["title"]), true)
		else:
			activity_prompt_changed.emit("", false)

func has_nearby_activity() -> bool:
	return nearby_index >= 0 and nearby_index < activities.size()

func interact() -> void:
	if not has_nearby_activity():
		return
	var record: Dictionary = activities[nearby_index]
	if bool(record["completed"]):
		return
	record["completed"] = true
	var data: Dictionary = record["data"]
	var marker := record["marker"] as MeshInstance3D
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.20, 0.90, 0.42)
	material.emission_enabled = true
	material.emission = Color(0.08, 0.68, 0.22)
	material.emission_energy_multiplier = 1.2
	marker.material_override = material
	var label := record["label"] as Label3D
	label.text = "COMPLETED"
	activities[nearby_index] = record
	var activity_id := str(data["id"])
	if not completed_ids.has(activity_id):
		completed_ids.append(activity_id)
		_save_completed()
		activity_completed.emit(activity_id, str(data["title"]), REWARD_XP)
	nearby_index = -1
	activity_prompt_changed.emit("", false)

func _load_completed() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	var stored: Array = config.get_value(Campaign.selected_mission, "completed", [])
	for item in stored:
		if item is String:
			completed_ids.append(item)

func _save_completed() -> void:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value(Campaign.selected_mission, "completed", completed_ids)
	config.save(SAVE_PATH)
