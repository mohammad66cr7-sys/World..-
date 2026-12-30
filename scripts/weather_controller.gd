extends Node

## Lightweight mission weather cycle. Uses CPUParticles3D for broad mobile compatibility.
@export var phase_duration := 48.0
@export var transition_speed := 0.8

@onready var world_environment: WorldEnvironment = get_parent().get_node("WorldEnvironment")
@onready var sun: DirectionalLight3D = get_parent().get_node("DirectionalLight3D")

var rain: CPUParticles3D
var phase_elapsed := 0.0
var phase_index := 0
var phases: Array[String] = ["clear", "cloudy", "rain", "fog"]
var current_fog := 0.006
var current_light := 1.1
var target_fog := 0.006
var target_light := 1.1
var base_ambient := Color(0.55, 0.62, 0.72, 1.0)

func _ready() -> void:
	_create_rain()
	_set_phase_for_mission()
	_apply_phase()

func _process(delta: float) -> void:
	phase_elapsed += delta
	if phase_elapsed >= phase_duration:
		phase_elapsed = 0.0
		phase_index = (phase_index + 1) % phases.size()
		_apply_phase()
	current_fog = lerpf(current_fog, target_fog, clampf(delta * transition_speed, 0.0, 1.0))
	current_light = lerpf(current_light, target_light, clampf(delta * transition_speed, 0.0, 1.0))
	var environment := world_environment.environment
	if environment:
		environment.fog_density = current_fog
		environment.ambient_light_color = base_ambient.lerp(Color(0.36, 0.42, 0.50, 1.0), clampf((current_fog - 0.006) * 55.0, 0.0, 0.65))
	if is_instance_valid(sun):
		sun.light_energy = current_light

func _set_phase_for_mission() -> void:
	match Campaign.selected_mission:
		"drone_sweep":
			phase_index = 1
		"evac_route":
			phase_index = 2
		_:
			phase_index = 0

func _create_rain() -> void:
	rain = CPUParticles3D.new()
	rain.name = "RainParticles"
	rain.amount = 240
	rain.lifetime = 1.35
	rain.emitting = false
	rain.local_coords = false
	rain.position = Vector3(0.0, 10.0, 0.0)
	rain.direction = Vector3(0.0, -1.0, 0.0)
	rain.spread = 5.0
	rain.gravity = Vector3(0.0, -18.0, 0.0)
	rain.initial_velocity_min = 13.0
	rain.initial_velocity_max = 17.0
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(12.0, 1.0, 34.0)
	rain.visibility_aabb = AABB(Vector3(-14.0, -14.0, -38.0), Vector3(28.0, 28.0, 76.0))
	var streak := BoxMesh.new()
	streak.size = Vector3(0.018, 0.24, 0.018)
	var rain_material := StandardMaterial3D.new()
	rain_material.albedo_color = Color(0.62, 0.76, 0.9, 0.62)
	rain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	streak.material = rain_material
	rain.mesh = streak
	add_child(rain)

func _apply_phase() -> void:
	var phase := phases[phase_index]
	var environment := world_environment.environment
	if environment:
		environment.fog_enabled = true
		environment.fog_sky_affect = 0.35
	match phase:
		"clear":
			target_fog = 0.004
			target_light = 1.15
			base_ambient = Color(0.62, 0.68, 0.78, 1.0)
			rain.emitting = false
		"cloudy":
			target_fog = 0.009
			target_light = 0.78
			base_ambient = Color(0.48, 0.54, 0.64, 1.0)
			rain.emitting = false
		"rain":
			target_fog = 0.014
			target_light = 0.58
			base_ambient = Color(0.40, 0.47, 0.57, 1.0)
			rain.emitting = true
		"fog":
			target_fog = 0.026
			target_light = 0.68
			base_ambient = Color(0.43, 0.49, 0.57, 1.0)
			rain.emitting = false
	if environment:
		environment.fog_light_color = base_ambient
