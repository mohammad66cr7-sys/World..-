extends Node3D

signal prompt_changed(message: String, available: bool)
signal feedback(message: String)

@onready var player: CharacterBody3D = get_parent().get_node("Player")

var vehicle: CharacterBody3D
var vehicle_camera: Camera3D
var driving := false
var nearby := false
var speed := 0.0
const MAX_SPEED := 10.0
const REVERSE_SPEED := 4.0
const ACCELERATION := 7.0
const TURN_SPEED := 1.65

func _ready() -> void:
	_create_vehicle()
	prompt_changed.emit("ENTER VEHICLE  [G]", false)

func _process(_delta: float) -> void:
	if driving:
		prompt_changed.emit("EXIT VEHICLE  [G]", true)
		return
	nearby = player.global_position.distance_to(vehicle.global_position) <= 4.0
	prompt_changed.emit("ENTER VEHICLE  [G]", nearby)

func _physics_process(delta: float) -> void:
	if not driving:
		return
	var throttle := Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	var steering := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	if absf(throttle) > 0.01:
		var limit := REVERSE_SPEED if throttle > 0.0 else MAX_SPEED
		speed = move_toward(speed, throttle * limit, ACCELERATION * delta)
	else:
		speed = move_toward(speed, 0.0, ACCELERATION * 0.65 * delta)
	if absf(speed) > 0.15:
		vehicle.rotate_y(steering * TURN_SPEED * delta * signf(speed))
	var forward := -vehicle.global_transform.basis.z
	vehicle.velocity.x = forward.x * speed
	vehicle.velocity.z = forward.z * speed
	vehicle.velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
	vehicle.move_and_slide()

func toggle_vehicle() -> void:
	if driving:
		_exit_vehicle()
	elif nearby:
		_enter_vehicle()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_G:
		toggle_vehicle()

func _enter_vehicle() -> void:
	driving = true
	speed = 0.0
	player.visible = false
	player.set_physics_process(false)
	player.velocity = Vector3.ZERO
	player.get_node("CameraPivot/SpringArm3D/Camera3D").current = false
	vehicle_camera.current = true
	feedback.emit("VEHICLE READY • W/A/S/D TO DRIVE")

func _exit_vehicle() -> void:
	driving = false
	speed = 0.0
	player.global_position = vehicle.global_position + vehicle.global_transform.basis.x * 2.0 + Vector3.UP * 0.2
	player.visible = true
	player.set_physics_process(true)
	vehicle_camera.current = false
	player.get_node("CameraPivot/SpringArm3D/Camera3D").current = true
	feedback.emit("ON FOOT")

func _create_vehicle() -> void:
	vehicle = CharacterBody3D.new()
	vehicle.name = "UtilityTransport"
	vehicle.position = Vector3(3.0, 0.9, 8.0)
	vehicle.collision_layer = 1
	vehicle.collision_mask = 1
	add_child(vehicle)
	vehicle.add_child(_box("VehicleBody", Vector3(0.0, 0.65, 0.0), Vector3(2.0, 1.1, 3.6), Color(0.16, 0.25, 0.29)))
	vehicle.add_child(_box("VehicleCabin", Vector3(0.0, 1.48, -0.22), Vector3(1.75, 0.85, 1.75), Color(0.23, 0.34, 0.38)))
	vehicle.add_child(_box("FrontGlass", Vector3(0.0, 1.52, -1.12), Vector3(1.48, 0.55, 0.04), Color(0.12, 0.22, 0.28)))
	for side in [-1.0, 1.0]:
		for axle in [-1.15, 1.15]:
			vehicle.add_child(_box("Wheel", Vector3(side * 1.02, 0.42, axle), Vector3(0.28, 0.72, 0.72), Color(0.035, 0.04, 0.045)))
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
	pivot.add_child(vehicle_camera)

func _box(node_name: String, box_position: Vector3, box_size: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = box_size
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	instance.material_override = material
	instance.position = box_position
	return instance
