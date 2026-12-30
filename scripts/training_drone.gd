extends CharacterBody3D

signal drone_disabled

@export var move_speed := 2.2
@export var detection_radius := 13.0
@export var contact_radius := 1.55
@export var tag_points := 3

var player: CharacterBody3D
var disabled := false
var contact_cooldown := 0.0
var visual: MeshInstance3D
var status_label: Label3D

func _ready() -> void:
	add_to_group("training_drones")
	_build_visuals()
	player = get_tree().get_first_node_in_group("player") as CharacterBody3D

func _physics_process(delta: float) -> void:
	if disabled or not is_instance_valid(player):
		return
	contact_cooldown = maxf(0.0, contact_cooldown - delta)
	var offset := player.global_position - global_position
	var distance := offset.length()
	if distance <= detection_radius and distance > contact_radius:
		var direction := Vector3(offset.x, 0.0, offset.z).normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		move_and_slide()
	elif distance <= contact_radius and contact_cooldown <= 0.0:
		contact_cooldown = 1.2
		if player.has_method("receive_training_hit"):
			player.receive_training_hit(8.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 2.0)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * delta * 2.0)
		move_and_slide()

func receive_tag() -> void:
	if disabled:
		return
	tag_points -= 1
	if is_instance_valid(status_label):
		status_label.text = "SIGNAL " + str(tag_points)
	if tag_points <= 0:
		disabled = true
		velocity = Vector3.ZERO
		if is_instance_valid(visual):
			visual.visible = false
		if is_instance_valid(status_label):
			status_label.text = "DRONE DISABLED"
		drone_disabled.emit()
		set_physics_process(false)

func _build_visuals() -> void:
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.55
	shape.shape = sphere
	shape.position.y = 0.7
	add_child(shape)

	visual = MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	visual.mesh = mesh
	visual.position.y = 0.7
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.18, 0.62, 0.82, 1.0)
	material.emission_enabled = true
	material.emission = Color(0.04, 0.3, 0.55, 1.0)
	material.emission_energy_multiplier = 1.2
	visual.material_override = material
	add_child(visual)

	status_label = Label3D.new()
	status_label.text = "TRAINING DRONE"
	status_label.position.y = 1.55
	status_label.font_size = 24
	status_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(status_label)
