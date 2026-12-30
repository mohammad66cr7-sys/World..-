extends Node3D

var player: Node3D
var companions: Array[Dictionary] = []
var follow_enabled := true
var animation_clock := 0.0
var attention_timer := 0.0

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
		var actor_data := _create_companion(entry)
		companions.append({
			"node": actor_data["root"],
			"visual": actor_data["visual"],
			"head": actor_data["head"],
			"arms": actor_data["arms"],
			"legs": actor_data["legs"],
			"offset": entry["offset"],
			"phase": randf_range(0.0, TAU),
			"walk_amount": 0.0,
			"run_amount": 0.0
		})

func on_dialogue_shown(_speaker: String, _message: String) -> void:
	attention_timer = 2.4

func _physics_process(delta: float) -> void:
	animation_clock += delta
	attention_timer = maxf(0.0, attention_timer - delta)
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node3D
	if not is_instance_valid(player):
		return

	for index in range(companions.size()):
		var record: Dictionary = companions[index]
		var actor: Node3D = record["node"]
		if not is_instance_valid(actor):
			continue

		var previous_position := actor.global_position
		var local_offset: Vector3 = record["offset"]
		var target := player.global_position + player.global_basis * local_offset
		target.y = player.global_position.y
		var distance := actor.global_position.distance_to(target)
		var is_attending := attention_timer > 0.0

		if distance > 14.0:
			actor.global_position = target
		elif not is_attending:
			actor.global_position = actor.global_position.lerp(target, minf(delta * 3.2, 1.0))

		var moved_distance := actor.global_position.distance_to(previous_position)
		var movement_speed := moved_distance / maxf(delta, 0.001)
		var moving := movement_speed > 0.32 and not is_attending
		var running := movement_speed > 3.2
		var target_walk := 1.0 if moving else 0.0
		var target_run := 1.0 if moving and running else 0.0
		record["walk_amount"] = lerpf(float(record["walk_amount"]), target_walk, minf(delta * 5.0, 1.0))
		record["run_amount"] = lerpf(float(record["run_amount"]), target_run, minf(delta * 4.0, 1.0))

		var to_player := player.global_position - actor.global_position
		to_player.y = 0.0
		if to_player.length() > 0.1:
			var target_yaw := atan2(-to_player.x, -to_player.z)
			actor.global_rotation.y = lerp_angle(actor.global_rotation.y, target_yaw, minf(delta * 5.5, 1.0))

		_animate_companion(record, delta, is_attending)
		companions[index] = record

func _animate_companion(record: Dictionary, delta: float, is_attending: bool) -> void:
	var phase: float = float(record["phase"])
	var walk_amount: float = float(record["walk_amount"])
	var run_amount: float = float(record["run_amount"])
	var gait_speed := 7.0 + run_amount * 2.5
	var gait := sin(animation_clock * gait_speed + phase) * walk_amount
	var idle_sway := sin(animation_clock * 1.35 + phase) * 0.025 * (1.0 - walk_amount)
	var visual: Node3D = record["visual"]
	var head: Node3D = record["head"]
	visual.position.y = lerpf(visual.position.y, idle_sway + absf(gait) * 0.045, minf(delta * 8.0, 1.0))
	head.rotation.x = lerpf(head.rotation.x, -0.10 if is_attending else 0.0, minf(delta * 5.0, 1.0))

	var arms: Array = record["arms"]
	for arm_index in range(arms.size()):
		var arm: Node3D = arms[arm_index]
		var side := -1.0 if arm_index == 0 else 1.0
		var swing := gait * 0.62 * side
		arm.rotation.x = lerpf(arm.rotation.x, swing, minf(delta * 10.0, 1.0))
		arm.rotation.z = lerpf(arm.rotation.z, side * (0.06 if is_attending else 0.0), minf(delta * 5.0, 1.0))

	var legs: Array = record["legs"]
	for leg_index in range(legs.size()):
		var leg: Node3D = legs[leg_index]
		var side := -1.0 if leg_index == 0 else 1.0
		leg.rotation.x = lerpf(leg.rotation.x, -gait * 0.72 * side, minf(delta * 10.0, 1.0))

func _create_companion(data: Dictionary) -> Dictionary:
	var root := Node3D.new()
	root.name = "Companion_" + str(data["id"])
	add_child(root)

	var visual := Node3D.new()
	visual.name = "AnimatedVisual"
	root.add_child(visual)

	var suit := StandardMaterial3D.new()
	suit.albedo_color = data["color"]
	suit.roughness = 0.86
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.68, 0.52, 0.42)
	var accent := StandardMaterial3D.new()
	accent.albedo_color = Color(0.78, 0.78, 0.72)

	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	var companion_id := str(data["id"])
	torso_mesh.radius = 0.29 if companion_id == "nova" else (0.38 if companion_id == "rook" else 0.35)
	torso_mesh.height = 1.15 if companion_id == "nova" else (1.32 if companion_id == "rook" else 1.25)
	torso.mesh = torso_mesh
	torso.position.y = 0.95
	torso.material_override = suit
	visual.add_child(torso)

	var head := Node3D.new()
	head.name = "HeadPivot"
	head.position.y = 1.58
	visual.add_child(head)
	var head_mesh_instance := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.48
	head_mesh_instance.mesh = head_mesh
	head_mesh_instance.position.y = 0.14
	head_mesh_instance.material_override = skin
	head.add_child(head_mesh_instance)

	var shoulder_mark := MeshInstance3D.new()
	var mark_mesh := BoxMesh.new()
	mark_mesh.size = Vector3(0.48, 0.12, 0.08)
	shoulder_mark.mesh = mark_mesh
	shoulder_mark.position = Vector3(0.0, 1.27, -0.29)
	shoulder_mark.material_override = accent
	visual.add_child(shoulder_mark)
	if companion_id == "nova":
		var visor := MeshInstance3D.new()
		var visor_mesh := BoxMesh.new()
		visor_mesh.size = Vector3(0.34, 0.09, 0.07)
		visor.mesh = visor_mesh
		visor.position = Vector3(0.0, 1.75, -0.20)
		visor.material_override = accent
		visual.add_child(visor)
	elif companion_id == "rook":
		var support_pack := MeshInstance3D.new()
		var pack_mesh := BoxMesh.new()
		pack_mesh.size = Vector3(0.44, 0.58, 0.20)
		support_pack.mesh = pack_mesh
		support_pack.position = Vector3(0.0, 1.05, 0.29)
		support_pack.material_override = accent
		visual.add_child(support_pack)
	else:
		var shoulder_pad := MeshInstance3D.new()
		var pad_mesh := BoxMesh.new()
		pad_mesh.size = Vector3(0.58, 0.18, 0.28)
		shoulder_pad.mesh = pad_mesh
		shoulder_pad.position = Vector3(0.0, 1.48, 0.0)
		shoulder_pad.material_override = accent
		visual.add_child(shoulder_pad)

	var arms: Array[Node3D] = []
	for side in [-1.0, 1.0]:
		var arm := _create_limb("Arm", Vector3(0.19, 0.68, 0.19), Vector3(side * 0.39, 1.25, 0.0), suit)
		visual.add_child(arm)
		arms.append(arm)

	var legs: Array[Node3D] = []
	for side in [-1.0, 1.0]:
		var leg := _create_limb("Leg", Vector3(0.22, 0.72, 0.23), Vector3(side * 0.18, 0.48, 0.0), suit)
		visual.add_child(leg)
		legs.append(leg)

	var label := Label3D.new()
	label.text = str(data["name"])
	label.position.y = 2.2
	label.font_size = 22
	label.modulate = Color(0.9, 0.95, 1.0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	visual.add_child(label)

	return {"root":root, "visual":visual, "head":head, "arms":arms, "legs":legs}

func _create_limb(limb_name: String, mesh_size: Vector3, pivot_position: Vector3, material: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = limb_name + "Pivot"
	pivot.position = pivot_position
	var mesh_instance := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = mesh_size.x * 0.5
	capsule.height = mesh_size.y
	mesh_instance.mesh = capsule
	mesh_instance.position.y = -mesh_size.y * 0.34
	mesh_instance.material_override = material
	pivot.add_child(mesh_instance)
	return pivot
