extends Node3D

signal collectible_completed(item_id: String, title: String, reward: int)

const SAVE_PATH := "user://iron_shadow_collectibles.cfg"
const REWARD_XP := 25
const INTERACTION_RANGE := 2.8
const ITEM_SETS := {
	"training_sector": [
		{"id":"training_badge","title":"FIELD BADGE","position":Vector3(-7.0,0.0,-5.0),"color":Color(0.25,0.78,0.95)},
		{"id":"training_log","title":"TRAINING LOG","position":Vector3(7.0,0.0,-15.0),"color":Color(0.82,0.68,0.30)},
		{"id":"training_beacon","title":"SIGNAL BEACON","position":Vector3(-6.0,0.0,-25.0),"color":Color(0.45,0.85,0.62)}
	],
	"drone_sweep": [
		{"id":"signal_fragment","title":"SIGNAL FRAGMENT","position":Vector3(-7.0,0.0,-7.0),"color":Color(0.25,0.78,0.95)},
		{"id":"relay_note","title":"RELAY NOTE","position":Vector3(7.0,0.0,-17.0),"color":Color(0.82,0.68,0.30)},
		{"id":"survey_token","title":"SURVEY TOKEN","position":Vector3(-6.0,0.0,-29.0),"color":Color(0.45,0.85,0.62)}
	],
	"evac_route": [
		{"id":"route_pin","title":"ROUTE PIN","position":Vector3(-7.0,0.0,-6.0),"color":Color(0.25,0.78,0.95)},
		{"id":"community_note","title":"COMMUNITY NOTE","position":Vector3(7.0,0.0,-19.0),"color":Color(0.82,0.68,0.30)},
		{"id":"safe_marker","title":"SAFE MARKER","position":Vector3(-6.0,0.0,-31.0),"color":Color(0.45,0.85,0.62)}
	],
	"power_grid": [
		{"id":"grid_chip","title":"GRID CHIP","position":Vector3(-7.0,0.0,-8.0),"color":Color(0.25,0.78,0.95)},
		{"id":"service_tag","title":"SERVICE TAG","position":Vector3(7.0,0.0,-20.0),"color":Color(0.82,0.68,0.30)},
		{"id":"backup_note","title":"BACKUP NOTE","position":Vector3(-6.0,0.0,-32.0),"color":Color(0.45,0.85,0.62)}
	],
	"safe_passage": [
		{"id":"family_token","title":"FAMILY TOKEN","position":Vector3(-7.0,0.0,-8.0),"color":Color(0.25,0.78,0.95)},
		{"id":"supply_card","title":"SUPPLY CARD","position":Vector3(7.0,0.0,-20.0),"color":Color(0.82,0.68,0.30)},
		{"id":"welcome_note","title":"WELCOME NOTE","position":Vector3(-6.0,0.0,-32.0),"color":Color(0.45,0.85,0.62)}
	]
}

var player: Node3D
var items: Array[Dictionary] = []
var nearby_index := -1
var completed_ids: Array[String] = []
var scan_elapsed := 0.0

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node3D
	_load_completed()
	_create_items()

func _process(delta: float) -> void:
	scan_elapsed += delta
	if scan_elapsed < 0.15:
		return
	scan_elapsed = 0.0
	_update_nearest_item()

func _create_items() -> void:
	var definitions: Array = ITEM_SETS.get(Campaign.selected_mission, ITEM_SETS["training_sector"])
	for data in definitions:
		var item_id := str(data["id"])
		var done := completed_ids.has(item_id)
		var root := Node3D.new()
		root.name = "Hidden_" + item_id
		root.position = data["position"]
		add_child(root)

		var body := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.34, 0.22, 0.34)
		body.mesh = mesh
		body.position.y = 0.32
		body.rotation.y = 0.45
		var material := StandardMaterial3D.new()
		material.albedo_color = data["color"]
		material.emission_enabled = true
		material.emission = data["color"]
		material.emission_energy_multiplier = 0.7 if not done else 0.1
		body.material_override = material
		root.add_child(body)

		var ring := MeshInstance3D.new()
		var ring_mesh := TorusMesh.new()
		ring_mesh.inner_radius = 0.38
		ring_mesh.outer_radius = 0.43
		ring.mesh = ring_mesh
		ring.position.y = 0.08
		var ring_material := StandardMaterial3D.new()
		ring_material.albedo_color = Color(0.95,0.78,0.32) if not done else Color(0.25,0.85,0.42)
		ring_material.emission_enabled = true
		ring_material.emission = ring_material.albedo_color
		ring_material.emission_energy_multiplier = 0.65
		ring.material_override = ring_material
		root.add_child(ring)

		var label := Label3D.new()
		label.text = "FOUND" if done else "HIDDEN ITEM"
		label.position.y = 0.85
		label.font_size = 18
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color(0.88,0.96,1.0)
		root.add_child(label)
		items.append({"node":root,"data":data,"completed":done,"body":body,"ring":ring,"label":label})

func _update_nearest_item() -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node3D
	if not is_instance_valid(player):
		return
	var best := -1
	var best_distance := INTERACTION_RANGE
	for index in range(items.size()):
		var record: Dictionary = items[index]
		if bool(record["completed"]):
			continue
		var target := record["node"] as Node3D
		var distance := player.global_position.distance_to(target.global_position)
		if distance < best_distance:
			best_distance = distance
			best = index
	nearby_index = best

func has_nearby_item() -> bool:
	return nearby_index >= 0 and nearby_index < items.size()

func get_nearby_title() -> String:
	if not has_nearby_item():
		return ""
	var data: Dictionary = items[nearby_index]["data"]
	return str(data["title"])

func interact() -> void:
	if not has_nearby_item():
		return
	var record: Dictionary = items[nearby_index]
	if bool(record["completed"]):
		return
	record["completed"] = true
	var body := record["body"] as MeshInstance3D
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color(0.25,0.85,0.42)
	body.material_override = body_material
	var ring := record["ring"] as MeshInstance3D
	var ring_material := StandardMaterial3D.new()
	ring_material.albedo_color = Color(0.25,0.85,0.42)
	ring.material_override = ring_material
	(record["label"] as Label3D).text = "FOUND"
	items[nearby_index] = record
	var data: Dictionary = record["data"]
	var item_id := str(data["id"])
	if not completed_ids.has(item_id):
		completed_ids.append(item_id)
		_save_completed()
		collectible_completed.emit(item_id, str(data["title"]), REWARD_XP)
	nearby_index = -1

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

func get_map_positions() -> Array[Vector3]:
	var positions: Array[Vector3] = []
	for record in items:
		if not bool(record["completed"]):
			var item := record["node"] as Node3D
			positions.append(item.global_position)
	return positions
