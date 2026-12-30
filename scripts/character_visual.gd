extends Node3D

@export var body_tint: Color = Color(0.16, 0.19, 0.22, 1.0)
@export var accent_tint: Color = Color(0.72, 0.76, 0.8, 1.0)
@export var helmet_tint: Color = Color(0.10, 0.14, 0.13, 1.0)

var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var torso: MeshInstance3D
var time_passed := 0.0
var gait := 0.0
var airborne := false
var current_profile := "vanguard"

func _ready() -> void:
	_build_model()

func apply_profile(profile_id: String) -> void:
	current_profile = profile_id
	var profile := CharacterRoster.get_profile(profile_id)
	body_tint = profile["body_tint"]
	accent_tint = profile["accent_tint"]
	helmet_tint = profile["helmet_tint"]
	for child in get_children():
		child.queue_free()
	_build_model()

func _build_model() -> void:
	var dark := _material(body_tint)
	var accent := _material(accent_tint)
	var skin := _material(Color(0.48, 0.37, 0.29, 1.0))
	var helmet_mat := _material(helmet_tint)

	torso = _capsule("Torso", Vector3(0, 1.12, 0), Vector3(0.31, 0.68, 0), dark)
	_capsule("Head", Vector3(0, 1.83, 0), Vector3(0.22, 0.46, 0), skin)
	_capsule("Helmet", Vector3(0, 2.03, 0), Vector3(0.24, 0.50, 0), helmet_mat)
	_capsule("Vest", Vector3(0, 1.25, -0.035), Vector3(0.28, 0.58, 0), accent)

	left_arm = _limb("LeftArm", Vector3(-0.34, 1.48, 0), dark, 0.14, 0.52)
	right_arm = _limb("RightArm", Vector3(0.34, 1.48, 0), dark, 0.14, 0.52)
	left_leg = _limb("LeftLeg", Vector3(-0.16, 0.72, 0), dark, 0.17, 0.72)
	right_leg = _limb("RightLeg", Vector3(0.16, 0.72, 0), dark, 0.17, 0.72)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material

func _capsule(label: String, at: Vector3, dimensions: Vector3, material: Material) -> MeshInstance3D:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = label
	var mesh := CapsuleMesh.new()
	mesh.radius = dimensions.x
	mesh.height = dimensions.y
	mesh_node.mesh = mesh
	mesh_node.position = at
	mesh_node.material_override = material
	add_child(mesh_node)
	return mesh_node

func _limb(label: String, at: Vector3, material: Material, radius: float, length: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = label
	pivot.position = at
	add_child(pivot)
	var part := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = length
	part.mesh = mesh
	part.position.y = -length * 0.42
	part.material_override = material
	pivot.add_child(part)
	return pivot

func set_motion(speed_ratio: float, is_airborne: bool, delta: float) -> void:
	time_passed += delta
	gait = move_toward(gait, clampf(speed_ratio, 0.0, 1.0), delta * 5.0)
	airborne = is_airborne
	var swing := sin(time_passed * (7.5 + gait * 5.0)) * gait * 0.72
	left_leg.rotation.x = swing
	right_leg.rotation.x = -swing
	left_arm.rotation.x = -swing * 0.72
	right_arm.rotation.x = swing * 0.72
	if airborne:
		left_arm.rotation.x = -0.85
		right_arm.rotation.x = -0.85
		left_leg.rotation.x = 0.35
		right_leg.rotation.x = -0.35
	torso.position.y = 1.12 + (sin(time_passed * 14.0) * 0.025 * gait if gait > 0.05 else 0.0)
