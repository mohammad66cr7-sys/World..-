extends Node3D

var player: Node3D
var companions: Array[Dictionary] = []
var follow_enabled := true

const COMPANION_PROFILES := {
	"vanguard": [
		{"id":"nova","name":"NOVA","color":Color(0.18,0.48,0.62),"offset":Vector3(-1.7,0.0,2.4)},
		{"id":"rook","name":"ROOK","color":Color(0.27,0.48,0.32),"offset":Vector3(1.7,0.0,2.8)}
	],
	"recon": [
		{"id":"kai","name":"KAI","color":Color(0.20,0.27,0.34),"offset":Vector3(-1.7,0.0,2.4)},
		{"id":"rook","name":"ROOK","color":Color(0.27,0.48,0.32),"offset":Vector3(1.7,0.0,2.8)}
	],
	"support": [
		{"id":"kai","name":"KAI","color":Color(0.20,0.27,0.34),"offset":Vector3(-1.7,0.0,2.4)},
		{"id":"nova","name":"NOVA","color":Color(0.18,0.48,0.62),"offset":Vector3(1.7,0.0,2.8)}
	]
}

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node3D

func setup_for_operator(profile_id: String) -> void:
	for record in companions:
		var old_node: Node3D = record["node"]
		if is_instance_valid(old_node):
			old_node.queue_free()
	companions.clear()
	var entries: Array = COMPANION_PROFILES.get(profile_id, COMPANION_PROFILES["vanguard"])
	for entry in entries:
		var actor := _create_companion(entry)
		companions.append({"node":actor,"offset":entry["offset"]})

func _physics_process(delta: float) -> void:
	if not follow_enabled:
		return
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node3D
	if not is_instance_valid(player):
		return
	for record in companions:
		var actor: Node3D = record["node"]
		if not is_instance_valid(actor):
			continue
		var local_offset: Vector3 = record["offset"]
		var target := player.global_position + player.global_basis * local_offset
		target.y = player.global_position.y
		var distance := actor.global_position.distance_to(target)
		if distance > 14.0:
			actor.global_position = target
		else:
			actor.global_position = actor.global_position.lerp(target, minf(delta * 3.2, 1.0))
		var look_target := Vector3(player.global_position.x, actor.global_position.y, player.global_position.z)
		if actor.global_position.distance_to(look_target) > 0.1:
			actor.look_at(look_target, Vector3.UP)

func _create_companion(data: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "Companion_" + str(data["id"])
	add_child(root)
	var suit := StandardMaterial3D.new()
	suit.albedo_color = data["color"]
	suit.roughness = 0.86
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.68, 0.52, 0.42)
	var accent := StandardMaterial3D.new()
	accent.albedo_color = Color(0.78, 0.78, 0.72)
	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.34
	torso_mesh.height = 1.25
	torso.mesh = torso_mesh
	torso.position.y = 0.95
	torso.material_override = suit
	root.add_child(torso)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.48
	head.mesh = head_mesh
	head.position.y = 1.72
	head.material_override = skin
	root.add_child(head)
	var shoulder_mark := MeshInstance3D.new()
	var mark_mesh := BoxMesh.new()
	mark_mesh.size = Vector3(0.48, 0.12, 0.08)
	shoulder_mark.mesh = mark_mesh
	shoulder_mark.position = Vector3(0.0, 1.27, -0.29)
	shoulder_mark.material_override = accent
	root.add_child(shoulder_mark)
	var label := Label3D.new()
	label.text = str(data["name"])
	label.position.y = 2.2
	label.font_size = 22
	label.modulate = Color(0.9, 0.95, 1.0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(label)
	return root
