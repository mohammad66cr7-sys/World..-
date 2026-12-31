extends Node3D

@export var body_tint: Color = Color(0.16, 0.19, 0.22, 1.0)
@export var accent_tint: Color = Color(0.72, 0.76, 0.8, 1.0)
@export var helmet_tint: Color = Color(0.10, 0.14, 0.13, 1.0)

var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var torso: MeshInstance3D
var head_mesh: MeshInstance3D
var helmet_mesh: MeshInstance3D
var vest_mesh: MeshInstance3D
var time_passed := 0.0
var gait := 0.0
var airborne_blend := 0.0
var current_profile := "vanguard"
var profile_data: Dictionary = {}

func _ready() -> void:
	apply_profile(current_profile)

func apply_profile(profile_id: String) -> void:
	current_profile = profile_id
	profile_data = CharacterRoster.get_profile(profile_id)
	var palette := Cosmetics.get_palette(profile_id)
	body_tint = palette["body"]
	accent_tint = palette["accent"]
	helmet_tint = palette["helmet"]
	for child in get_children():
		child.free()
	_build_model()

func _build_model() -> void:
	var dark := _material(body_tint, 0.06, 0.84)
	var accent := _material(accent_tint, 0.16, 0.68)
	var skin := _material(Color(0.48, 0.37, 0.29, 1.0), 0.0, 0.92)
	var helmet_mat := _material(helmet_tint, 0.22, 0.56)
	var torso_width := float(profile_data.get("torso_width", 0.31))
	var shoulder_width := float(profile_data.get("shoulder_width", 0.72))
	var leg_width := float(profile_data.get("leg_width", 0.17))
	var helmet_width := float(profile_data.get("helmet_width", 0.24))
	var torso_height := float(profile_data.get("torso_height", 0.68))

	torso = _capsule("Torso", Vector3(0, 1.12, 0), Vector3(torso_width, torso_height, 0), dark)
	head_mesh = _capsule("Head", Vector3(0, 1.83, 0), Vector3(0.22, 0.46, 0), skin)
	helmet_mesh = _capsule("Helmet", Vector3(0, 2.03, 0), Vector3(helmet_width, 0.50, 0), helmet_mat)
	vest_mesh = _capsule("Vest", Vector3(0, 1.25, -0.035), Vector3(torso_width * 0.91, torso_height * 0.85, 0), accent)

	left_arm = _limb("LeftArm", Vector3(-shoulder_width * 0.5, 1.48, 0), dark, 0.14, 0.52)
	right_arm = _limb("RightArm", Vector3(shoulder_width * 0.5, 1.48, 0), dark, 0.14, 0.52)
	left_leg = _limb("LeftLeg", Vector3(-0.16, 0.72, 0), dark, leg_width, 0.72)
	right_leg = _limb("RightLeg", Vector3(0.16, 0.72, 0), dark, leg_width, 0.72)

	_box("LeftShoulderPlate", Vector3(-shoulder_width * 0.5, 1.62, 0), Vector3(0.27, 0.20, 0.30), accent)
	_box("RightShoulderPlate", Vector3(shoulder_width * 0.5, 1.62, 0), Vector3(0.27, 0.20, 0.30), accent)
	var gear_style := str(profile_data.get("gear_style", "balanced"))
	if gear_style == "heavy":
		_box("Backpack", Vector3(0, 1.18, 0.30), Vector3(0.48, 0.62, 0.22), helmet_mat)
		_box("ChestPlate", Vector3(0, 1.34, -0.205), Vector3(0.43, 0.28, 0.10), helmet_mat)
		_box("LeftUtilityPouch", Vector3(-0.20, 1.02, -0.18), Vector3(0.16, 0.20, 0.12), dark)
		_box("RightUtilityPouch", Vector3(0.20, 1.02, -0.18), Vector3(0.16, 0.20, 0.12), dark)
	elif gear_style == "recon":
		_box("ReconVisor", Vector3(0, 1.91, -0.205), Vector3(0.34, 0.10, 0.07), accent)
		_box("CommsUnit", Vector3(0.25, 1.83, 0.02), Vector3(0.12, 0.16, 0.12), helmet_mat)
		_box("LightPack", Vector3(0, 1.20, 0.24), Vector3(0.34, 0.48, 0.16), helmet_mat)
	else:
		_box("SupportPack", Vector3(0, 1.17, 0.31), Vector3(0.42, 0.56, 0.20), helmet_mat)
		_box("LeftToolPouch", Vector3(-0.20, 1.05, -0.18), Vector3(0.15, 0.22, 0.13), accent)
		_box("RightToolPouch", Vector3(0.20, 1.05, -0.18), Vector3(0.15, 0.22, 0.13), accent)
		_box("SupportPatch", Vector3(0.16, 1.42, -0.19), Vector3(0.12, 0.12, 0.06), helmet_mat)

	# Distinctive non-weapon field technology gives each operator a more finished silhouette.
	var display_glow := _material(Color(0.10, 0.78, 0.92, 1.0), 0.28, 0.24)
	display_glow.emission_enabled = true
	display_glow.emission = Color(0.04, 0.55, 0.82, 1.0)
	display_glow.emission_energy_multiplier = 1.35
	_box("ChestStatusPanel", Vector3(0, 1.31, -0.225), Vector3(0.24, 0.16, 0.045), display_glow)
	_box("LeftForearmScanner", Vector3(-shoulder_width * 0.5 - 0.01, 1.18, -0.075), Vector3(0.18, 0.20, 0.22), helmet_mat)
	_box("RightForearmScanner", Vector3(shoulder_width * 0.5 + 0.01, 1.18, -0.075), Vector3(0.18, 0.20, 0.22), helmet_mat)
	_box("ScannerReadoutLeft", Vector3(-shoulder_width * 0.5 - 0.01, 1.18, -0.195), Vector3(0.12, 0.08, 0.025), display_glow)
	_box("ScannerReadoutRight", Vector3(shoulder_width * 0.5 + 0.01, 1.18, -0.195), Vector3(0.12, 0.08, 0.025), display_glow)
	_box("LeftBoot", Vector3(-0.16, 0.12, -0.055), Vector3(0.30, 0.22, 0.40), helmet_mat)
	_box("RightBoot", Vector3(0.16, 0.12, -0.055), Vector3(0.30, 0.22, 0.40), helmet_mat)
	_box("BackSignalStrip", Vector3(0, 1.52, 0.34), Vector3(0.24, 0.055, 0.045), display_glow)

func _material(color: Color, surface_metallic: float = 0.0, surface_roughness: float = 0.82) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = surface_metallic
	material.roughness = surface_roughness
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

func _box(label: String, at: Vector3, dimensions: Vector3, material: Material) -> MeshInstance3D:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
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
	var target_gait := clampf(speed_ratio, 0.0, 1.0)
	gait = move_toward(gait, target_gait, delta * 5.5)
	airborne_blend = move_toward(airborne_blend, 1.0 if is_airborne else 0.0, delta * 7.0)
	var run_factor := smoothstep(0.48, 0.95, gait)
	var cycle_speed := lerpf(7.0, 12.5, run_factor)
	var stride := sin(time_passed * cycle_speed) * gait
	var opposite_stride := sin(time_passed * cycle_speed + PI) * gait
	var idle_breath := sin(time_passed * 1.8) * 0.012 * (1.0 - gait)
	var idle_shift := sin(time_passed * 0.85) * 0.018 * (1.0 - gait)
	var walk_bob := absf(sin(time_passed * cycle_speed * 2.0)) * 0.045 * gait
	var airborne_bob := 0.025 * airborne_blend
	left_leg.rotation.x = lerpf(left_leg.rotation.x, stride * 0.72 + 0.18 * airborne_blend, delta * 10.0)
	right_leg.rotation.x = lerpf(right_leg.rotation.x, opposite_stride * 0.72 - 0.18 * airborne_blend, delta * 10.0)
	left_arm.rotation.x = lerpf(left_arm.rotation.x, -stride * 0.62 - 0.72 * airborne_blend, delta * 9.0)
	right_arm.rotation.x = lerpf(right_arm.rotation.x, -opposite_stride * 0.62 - 0.72 * airborne_blend, delta * 9.0)
	var body_lean := -0.10 * run_factor * gait
	torso.rotation.x = lerpf(torso.rotation.x, body_lean - 0.08 * airborne_blend, delta * 6.0)
	torso.rotation.z = lerpf(torso.rotation.z, sin(time_passed * cycle_speed) * 0.035 * gait + idle_shift, delta * 8.0)
	left_arm.rotation.z = lerpf(left_arm.rotation.z, -0.025 + idle_shift * 0.5, delta * 4.0)
	right_arm.rotation.z = lerpf(right_arm.rotation.z, 0.025 - idle_shift * 0.5, delta * 4.0)
	torso.position.y = lerpf(torso.position.y, 1.12 + idle_breath + walk_bob + airborne_bob, delta * 9.0)
	head_mesh.rotation.x = lerpf(head_mesh.rotation.x, 0.035 * gait + 0.06 * airborne_blend, delta * 6.0)
	helmet_mesh.rotation.x = head_mesh.rotation.x
	vest_mesh.rotation.x = torso.rotation.x * 0.75
