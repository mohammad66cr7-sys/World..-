extends CharacterBody3D

@export var move_speed: float = 5.2
@export var run_speed: float = 7.0
@export var acceleration: float = 14.0
@export var jump_velocity: float = 4.5
@export var look_sensitivity: float = 0.0025

@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var body_mesh: Node3D = $CharacterVisual

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var first_person := false
var look_pitch := 0.0
var mobile_move := Vector2.ZERO
var mobile_controls: Control
var selected_character := "vanguard"

func _ready() -> void:
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_apply_camera_mode()
	mobile_controls = get_tree().get_first_node_in_group("mobile_controls") as Control
	if mobile_controls:
		mobile_controls.movement_changed.connect(_on_mobile_movement)
		mobile_controls.look_changed.connect(_on_mobile_look)
		mobile_controls.jump_requested.connect(_on_mobile_jump)
		mobile_controls.camera_toggle_requested.connect(_on_camera_toggle)

func apply_character(profile_id: String) -> void:
	selected_character = profile_id
	body_mesh.apply_profile(profile_id)

func apply_difficulty(level: String) -> void:
	match level:
		"easy":
			move_speed = 5.8
			run_speed = 7.6
		"hard":
			move_speed = 4.8
			run_speed = 6.5
		_:
			move_speed = 5.2
			run_speed = 7.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look_by(event.relative * look_sensitivity)
	elif event.is_action_pressed("camera_toggle"):
		_on_camera_toggle()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_1:
			apply_character("vanguard")
		elif event.keycode == KEY_2:
			apply_character("recon")
		elif event.keycode == KEY_3:
			apply_character("support")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if mobile_move.length() > 0.08:
		input_vector = mobile_move
	var wants_run := Input.is_action_pressed("sprint")
	var current_speed := run_speed if wants_run else move_speed
	var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()

	if direction.length() > 0.01:
		velocity.x = move_toward(velocity.x, direction.x * current_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * current_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

	move_and_slide()
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	body_mesh.set_motion(horizontal_speed / run_speed, not is_on_floor(), delta)

func _on_mobile_movement(value: Vector2) -> void:
	mobile_move = value

func _on_mobile_look(delta: Vector2) -> void:
	_look_by(delta)

func _look_by(delta: Vector2) -> void:
	rotate_y(-delta.x)
	look_pitch = clampf(look_pitch - delta.y, -1.1, 1.1)
	camera_pivot.rotation.x = look_pitch

func _on_mobile_jump() -> void:
	if is_on_floor():
		velocity.y = jump_velocity

func _on_camera_toggle() -> void:
	first_person = not first_person
	_apply_camera_mode()

func _apply_camera_mode() -> void:
	spring_arm.spring_length = 0.05 if first_person else 4.0
	body_mesh.visible = not first_person
	camera.position = Vector3.ZERO
