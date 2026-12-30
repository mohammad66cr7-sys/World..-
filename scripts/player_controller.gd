extends CharacterBody3D

@export var move_speed: float = 5.2
@export var acceleration: float = 14.0
@export var jump_velocity: float = 4.5
@export var look_sensitivity: float = 0.0025

@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var body_mesh: MeshInstance3D = $BodyMesh

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var first_person := false
var look_pitch := 0.0

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    _apply_camera_mode()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * look_sensitivity)
        look_pitch = clampf(look_pitch - event.relative.y * look_sensitivity, -1.1, 1.1)
        camera_pivot.rotation.x = look_pitch
    elif event.is_action_pressed("camera_toggle"):
        first_person = not first_person
        _apply_camera_mode()
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity

    var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()

    if direction.length() > 0.01:
        velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

    move_and_slide()

func _apply_camera_mode() -> void:
    spring_arm.spring_length = 0.05 if first_person else 4.0
    body_mesh.visible = not first_person
    camera.position = Vector3(0, 0, 0)
