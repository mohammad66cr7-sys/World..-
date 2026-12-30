extends Node

## Lightweight mission weather and day/night cycle for mobile.
@export var phase_duration := 48.0
@export var day_cycle_duration := 240.0
@export var transition_speed := 0.8

@onready var world_environment: WorldEnvironment = get_parent().get_node("WorldEnvironment")
@onready var sun: DirectionalLight3D = get_parent().get_node("DirectionalLight3D")

var rain: CPUParticles3D
var phase_elapsed := 0.0
var phase_index := 0
var day_elapsed := 60.0
var phases: Array[String] = ["clear", "cloudy", "rain", "fog"]
var current_fog := 0.006
var current_light := 1.1
var target_fog := 0.006
var target_light := 1.1
var base_ambient := Color(0.55, 0.62, 0.72, 1.0)
var environment_update_elapsed := 0.0
const ENVIRONMENT_UPDATE_INTERVAL := 0.1

func _ready() -> void:
	_create_rain()
	_set_phase_for_mission()
	_apply_phase()
	_apply_day_night(0.0)

func _process(delta: float) -> void:
	environment_update_elapsed += delta
	if environment_update_elapsed < ENVIRONMENT_UPDATE_INTERVAL:
		return

	# Batch environment property updates at 10 Hz instead of every rendered frame.
	var update_delta := environment_update_elapsed
	environment_update_elapsed = 0.0

	phase_elapsed += update_delta
	if phase_elapsed >= phase_duration:
		phase_elapsed = fposmod(phase_elapsed, maxf(phase_duration, 0.01))
		phase_index = (phase_index + 1) % phases.size()
		_apply_phase()

	day_elapsed = fposmod(day_elapsed + update_delta, maxf(day_cycle_duration, 1.0))
	var blend := clampf(update_delta * transition_speed, 0.0, 1.0)
	current_fog = lerpf(current_fog, target_fog, blend)
	current_light = lerpf(current_light, target_light, blend)

	var environment := world_environment.environment
	if environment:
		environment.fog_density = current_fog
		environment.ambient_light_color = base_ambient.lerp(Color(0.36, 0.42, 0.50, 1.0), clampf((current_fog - 0.006) * 55.0, 0.0, 0.65))
	_apply_day_night(update_delta)

func _apply_day_night(_delta: float) -> void:
	var environment := world_environment.environment
	if environment == null:
		return

	var progress := day_elapsed / maxf(day_cycle_duration, 1.0)
	var daylight := 0.0
	var sky_color := Color(0.018, 0.026, 0.065, 1.0)
	var sun_angle := 0.15

	if progress < 0.18:
		var t := smoothstep(0.0, 0.18, progress)
		daylight = t * 0.82
		sky_color = Color(0.025, 0.035, 0.09, 1.0).lerp(Color(0.78, 0.39, 0.22, 1.0), t)
		sun_angle = lerpf(0.18, -0.55, t)
	elif progress < 0.55:
		var t := (progress - 0.18) / 0.37
		daylight = 0.82 + sin(t * PI) * 0.18
		sky_color = Color(0.42, 0.61, 0.82, 1.0).lerp(Color(0.55, 0.66, 0.82, 1.0), t)
		sun_angle = lerpf(-0.55, -1.35, t)
	elif progress < 0.72:
		var t := (progress - 0.55) / 0.17
		daylight = lerpf(0.82, 0.08, t)
		sky_color = Color(0.55, 0.66, 0.82, 1.0).lerp(Color(0.75, 0.28, 0.16, 1.0), t)
		sun_angle = lerpf(-1.35, -0.08, t)
	else:
		var t := (progress - 0.72) / 0.28
		daylight = 0.08 * (1.0 - t)
		sky_color = Color(0.75, 0.28, 0.16, 1.0).lerp(Color(0.018, 0.026, 0.065, 1.0), t)
		sun_angle = lerpf(-0.08, 0.15, t)

	environment.background_mode = Environment.BG_COLOR
	environment.background_color = sky_color
	environment.ambient_light_energy = lerpf(0.16, 0.82, daylight)
	if is_instance_valid(sun):
		sun.rotation.x = sun_angle
		sun.light_energy = current_light * lerpf(0.12, 1.0, daylight)
		sun.light_color = Color(0.52, 0.62, 0.86, 1.0).lerp(Color(1.0, 0.91, 0.78, 1.0), daylight)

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
	rain.amount = 120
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
	AudioManager.set_weather(phase)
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
