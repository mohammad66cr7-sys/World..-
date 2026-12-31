extends Node3D

signal prompt_changed(message: String, available: bool)
signal feedback(message: String)

@onready var player: CharacterBody3D = get_parent().get_node("Player")

var vehicle: CharacterBody3D
var vehicle_camera: Camera3D
var driving := false
var nearby := false
var speed := 0.0
var prompt_state := ""
var saved_player_layer := 1
var saved_player_mask := 1
var mobile_controls: Control
var mobile_input := Vector2.ZERO
var smoothed_steering := 0.0
var vehicle_style := 0
const VEHICLE_STYLES := ["FIELD TRANSPORT", "RECON RUNNER", "TECH RESPONSE"]

const MAX_SPEED := 10.0
const REVERSE_SPEED := 4.0
const ACCELERATION := 4.8
const COAST_DECELERATION := 5.2
const TURN_SPEED := 1.05
const INPUT_DEADZONE := 0.10

func _ready() -> void:
	_create_vehicle()
	await get_tree().process_frame
	mobile_controls = get_tree().get_first_node_in_group("mobile_controls") as Control
	if is_instance_valid(mobile_controls) and mobile_controls.has_signal("movement_changed"):
		mobile_controls.movement_changed.connect(_on_mobile_movement)
	_update_prompt("ENTER VEHICLE  [G]", false)

func _process(_delta: float) -> void:
	if driving:
		return
	var is_nearby := player.global_position.distance_to(vehicle.global_position) <= 4.0
	if is_nearby != nearby:
		nearby = is_nearby
		_update_prompt("ENTER VEHICLE  [G]", nearby)

func _physics_process(delta: float) -> void:
	if not driving:
		return
	var throttle := Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
	var steering := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	if mobile_input.length() > 0.10:
		throttle = -mobile_input.y
		steering = mobile_input.x
	if absf(throttle) < INPUT_DEADZONE:
		throttle = 0.0
	if absf(steering) < INPUT_DEADZONE:
		steering = 0.0
	smoothed_steering = move_toward(smoothed_steering, steering, delta * 3.8)
	if throttle != 0.0:
		var limit := REVERSE_SPEED if throttle < 0.0 else MAX_SPEED
		speed = move_toward(speed, throttle * limit, ACCELERATION * delta)
	else:
		speed = move_toward(speed, 0.0, COAST_DECELERATION * delta)
	if absf(speed) > 0.25 and absf(smoothed_steering) > 0.01:
		vehicle.rotate_y(smoothed_steering * TURN_SPEED * delta * clampf(absf(speed) / MAX_SPEED, 0.18, 1.0) * signf(speed))
	var forward := -vehicle.global_transform.basis.z
	vehicle.velocity.x = forward.x * speed
	vehicle.velocity.z = forward.z * speed
	if vehicle.is_on_floor():
		vehicle.velocity.y = 0.0
	else:
		vehicle.velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
	vehicle.move_and_slide()
	if vehicle.get_slide_collision_count() > 0:
		speed *= 0.94
	for wheel in vehicle.get_children():
		if wheel.is_in_group("vehicle_wheels"):
			wheel.rotate_object_local(Vector3.RIGHT, speed * delta / 0.39)

func _update_prompt(message: String, available: bool) -> void:
	var state := message + "|" + str(available)
	if state == prompt_state:
		return
	prompt_state = state
	prompt_changed.emit(message, available)

func toggle_vehicle() -> void:
	if driving:
		_exit_vehicle()
	elif nearby:
		_enter_vehicle()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_G:
			toggle_vehicle()
		elif event.keycode == KEY_V and not driving:
			_cycle_vehicle_style()

func _enter_vehicle() -> void:
	driving = true
	speed = 0.0
	smoothed_steering = 0.0
	saved_player_layer = player.collision_layer
	saved_player_mask = player.collision_mask
	player.collision_layer = 0
	player.collision_mask = 0
	player.visible = false
	player.set_physics_process(false)
	player.velocity = Vector3.ZERO
	player.get_node("CameraPivot/SpringArm3D/Camera3D").current = false
	vehicle_camera.current = true
	_update_prompt("EXIT VEHICLE  [G]", true)
	feedback.emit("VEHICLE READY • W/A/S/D OR MOBILE JOYSTICK • V: STYLE")

func _exit_vehicle() -> void:
	driving = false
	speed = 0.0
	smoothed_steering = 0.0
	mobile_input = Vector2.ZERO
	player.global_position = vehicle.global_position + vehicle.global_transform.basis.x * 2.0 + Vector3.UP * 0.2
	player.collision_layer = saved_player_layer
	player.collision_mask = saved_player_mask
	player.visible = true
	player.set_physics_process(true)
	vehicle_camera.current = false
	player.get_node("CameraPivot/SpringArm3D/Camera3D").current = true
	nearby = true
	_update_prompt("ENTER VEHICLE  [G]", true)
	feedback.emit("ON FOOT")

func _create_vehicle() -> void:
	vehicle = CharacterBody3D.new()
	vehicle.name = "UtilityTransport"
	vehicle.position = Vector3(3.0, 0.9, 8.0)
	vehicle.collision_layer = 1
	vehicle.collision_mask = 1
	vehicle.safe_margin = 0.02
	vehicle.floor_snap_length = 0.28
	vehicle.floor_stop_on_slope = true
	vehicle.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	add_child(vehicle)

	var body_mat := _material(Color(0.12, 0.20, 0.25), 0.58, 0.34)
	var armor_mat := _material(Color(0.24, 0.34, 0.39), 0.42, 0.4)
	var glass_mat := _material(Color(0.055, 0.19, 0.25), 0.32, 0.18)
	var rubber_mat := _material(Color(0.018, 0.024, 0.03), 0.0, 0.94)
	var metal_mat := _material(Color(0.48, 0.57, 0.61), 0.82, 0.28)
	var lamp_mat := _material(Color(0.45, 0.85, 1.0), 0.1, 0.24, Color(0.22, 0.72, 1.0), 2.0)
	var rear_lamp_mat := _material(Color(1.0, 0.22, 0.12), 0.0, 0.3, Color(1.0, 0.08, 0.035), 1.5)

	vehicle.add_child(_box("LowerChassis", Vector3(0.0, 0.45, 0.0), Vector3(1.92, 0.42, 3.45), rubber_mat))
	vehicle.add_child(_box("ArmoredBody", Vector3(0.0, 0.72, 0.0), Vector3(2.0, 0.82, 3.65), body_mat))
	vehicle.add_child(_box("FrontBonnet", Vector3(0.0, 1.20, -1.22), Vector3(1.88, 0.18, 1.10), armor_mat))
	vehicle.add_child(_box("CabinRoof", Vector3(0.0, 1.78, 0.05), Vector3(1.78, 0.16, 1.88), armor_mat))
	vehicle.add_child(_box("FrontWindshield", Vector3(0.0, 1.49, -0.88), Vector3(1.55, 0.52, 0.055), glass_mat))
	vehicle.add_child(_box("RearWindow", Vector3(0.0, 1.49, 0.98), Vector3(1.48, 0.48, 0.055), glass_mat))
	for side in [-1.0, 1.0]:
		vehicle.add_child(_box("SideWindow", Vector3(side * 0.91, 1.48, 0.05), Vector3(0.045, 0.48, 1.55), glass_mat))
		vehicle.add_child(_box("DoorArmor", Vector3(side * 1.015, 0.82, 0.05), Vector3(0.07, 0.48, 1.25), armor_mat))
		vehicle.add_child(_box("SideStep", Vector3(side * 1.08, 0.43, 0.0), Vector3(0.18, 0.12, 1.75), metal_mat))
		for axle in [-1.18, 1.18]:
			_add_wheel(side, axle, rubber_mat, metal_mat)
	vehicle.add_child(_box("FrontBumper", Vector3(0.0, 0.52, -1.91), Vector3(2.08, 0.22, 0.18), metal_mat))
	vehicle.add_child(_box("RearBumper", Vector3(0.0, 0.52, 1.91), Vector3(2.08, 0.22, 0.18), metal_mat))
	for side in [-1.0, 1.0]:
		vehicle.add_child(_box("Headlamp", Vector3(side * 0.68, 1.03, -1.86), Vector3(0.42, 0.18, 0.06), lamp_mat))
		vehicle.add_child(_box("TailLamp", Vector3(side * 0.72, 0.96, 1.86), Vector3(0.30, 0.20, 0.06), rear_lamp_mat))
		vehicle.add_child(_box("RoofRail", Vector3(side * 0.73, 1.91, 0.05), Vector3(0.07, 0.08, 1.95), metal_mat))
	vehicle.add_child(_box("RoofEquipmentCase", Vector3(0.0, 1.94, 0.12), Vector3(0.82, 0.12, 0.72), body_mat))
	vehicle.add_child(_box("FrontGrille", Vector3(0.0, 0.92, -1.86), Vector3(0.72, 0.22, 0.055), rubber_mat))
	vehicle.add_child(_box("FrontAccent", Vector3(0.0, 1.33, -1.80), Vector3(0.75, 0.045, 0.06), lamp_mat))
	vehicle.add_child(_box("LeftEnergyStrip", Vector3(-1.025, 0.62, 0.0), Vector3(0.035, 0.07, 1.55), lamp_mat))
	vehicle.add_child(_box("RightEnergyStrip", Vector3(1.025, 0.62, 0.0), Vector3(0.035, 0.07, 1.55), lamp_mat))
	vehicle.add_child(_box("RoofBeacon", Vector3(0.0, 2.04, -0.10), Vector3(0.42, 0.08, 0.18), lamp_mat))
	var recon_array := _box("ReconSensorArray", Vector3(0.0, 2.05, 0.28), Vector3(0.34, 0.18, 0.48), metal_mat)
	recon_array.visible = false
	vehicle.add_child(recon_array)
	var cargo_pod := _box("TechCargoPod", Vector3(0.0, 2.08, 0.16), Vector3(0.92, 0.22, 0.82), armor_mat)
	cargo_pod.visible = false
	vehicle.add_child(cargo_pod)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 1.7, 3.6)
	collision.shape = shape
	collision.position.y = 0.85
	vehicle.add_child(collision)

	var pivot := Node3D.new()
	pivot.position = Vector3(0.0, 2.25, 4.7)
	vehicle.add_child(pivot)
	vehicle_camera = Camera3D.new()
	vehicle_camera.name = "VehicleCamera"
	vehicle_camera.position = Vector3(0.0, 1.0, 0.0)
	vehicle_camera.rotation.x = deg_to_rad(-12.0)
	vehicle_camera.current = false
	pivot.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	pivot.add_child(vehicle_camera)

func _add_wheel(side: float, axle: float, rubber: Material, hub: Material) -> void:
	var wheel := MeshInstance3D.new()
	wheel.name = "AllTerrainWheel"
	var wheel_mesh := CylinderMesh.new()
	wheel_mesh.top_radius = 0.39
	wheel_mesh.bottom_radius = 0.39
	wheel_mesh.height = 0.30
	wheel.mesh = wheel_mesh
	wheel.material_override = rubber
	wheel.position = Vector3(side * 1.02, 0.48, axle)
	wheel.rotation.z = PI * 0.5
	wheel.add_to_group("vehicle_wheels")
	vehicle.add_child(wheel)

	var hub_node := MeshInstance3D.new()
	hub_node.name = "MetalWheelHub"
	var hub_mesh := CylinderMesh.new()
	hub_mesh.top_radius = 0.17
	hub_mesh.bottom_radius = 0.17
	hub_mesh.height = 0.32
	hub_node.mesh = hub_mesh
	hub_node.material_override = hub
	hub_node.position = wheel.position
	hub_node.rotation.z = PI * 0.5
	vehicle.add_child(hub_node)

func _on_mobile_movement(value: Vector2) -> void:
	mobile_input = value

func _cycle_vehicle_style() -> void:
	vehicle_style = (vehicle_style + 1) % VEHICLE_STYLES.size()
	var body := vehicle.get_node_or_null("ArmoredBody") as MeshInstance3D
	var bonnet := vehicle.get_node_or_null("FrontBonnet") as MeshInstance3D
	var roof := vehicle.get_node_or_null("CabinRoof") as MeshInstance3D
	var recon_array := vehicle.get_node_or_null("ReconSensorArray") as MeshInstance3D
	var cargo_pod := vehicle.get_node_or_null("TechCargoPod") as MeshInstance3D
	var body_colors := [Color(0.12, 0.20, 0.25), Color(0.16, 0.24, 0.19), Color(0.18, 0.16, 0.27)]
	var armor_colors := [Color(0.24, 0.34, 0.39), Color(0.34, 0.39, 0.27), Color(0.35, 0.27, 0.48)]
	if is_instance_valid(body):
		body.material_override = _material(body_colors[vehicle_style], 0.58, 0.34)
	if is_instance_valid(bonnet):
		bonnet.material_override = _material(armor_colors[vehicle_style], 0.42, 0.4)
	if is_instance_valid(roof):
		roof.material_override = _material(armor_colors[vehicle_style], 0.42, 0.4)
	if is_instance_valid(recon_array):
		recon_array.visible = vehicle_style == 1
	if is_instance_valid(cargo_pod):
		cargo_pod.visible = vehicle_style == 2
	feedback.emit("VEHICLE CONFIG • " + VEHICLE_STYLES[vehicle_style])

func _material(color: Color, metallic: float, roughness: float, emission_color: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission_color
		material.emission_energy_multiplier = emission_energy
	return material

func _box(node_name: String, box_position: Vector3, box_size: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = box_size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = box_position
	return instance
