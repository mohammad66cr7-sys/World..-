extends Node3D

signal event_notice(message: String)

const FIRST_EVENT_DELAY := 22.0
const EVENT_INTERVAL_MIN := 34.0
const EVENT_INTERVAL_MAX := 48.0
const EVENT_DURATION := 11.0

var elapsed := 0.0
var next_event_at := FIRST_EVENT_DELAY
var event_remaining := 0.0
var active_event := ""
var event_beacons: Array[OmniLight3D] = []
var route_markers: Array[MeshInstance3D] = []
var warning_beacon: MeshInstance3D
var warning_light: OmniLight3D
var pulse_elapsed := 0.0
var route_index := 0
var route_pulse_elapsed := 0.0

func _ready() -> void:
	_create_event_props()
	randomize()
	next_event_at += randf_range(0.0, 8.0)

func _process(delta: float) -> void:
	elapsed += delta
	if active_event == "":
		if elapsed >= next_event_at:
			_start_random_event()
		return
	event_remaining -= delta
	if active_event == "power_fluctuation":
		_update_power_event(delta)
	elif active_event == "route_guidance":
		_update_route_event(delta)
	elif active_event == "weather_advisory":
		_update_advisory_event(delta)
	if event_remaining <= 0.0:
		_finish_event()

func _create_event_props() -> void:
	for index in range(4):
		var marker := MeshInstance3D.new()
		marker.name = "DistrictServiceBeacon_%d" % index
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.16
		mesh.bottom_radius = 0.22
		mesh.height = 0.48
		marker.mesh = mesh
		marker.position = Vector3(-4.6 if index % 2 == 0 else 4.6, 0.24, -4.0 - float(index) * 7.0)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.18, 0.72, 0.88)
		material.emission_enabled = true
		material.emission = Color(0.08, 0.48, 0.78)
		material.emission_energy_multiplier = 0.8
		marker.material_override = material
		add_child(marker)
		var light := OmniLight3D.new()
		light.position = marker.position + Vector3(0, 0.55, 0)
		light.light_color = Color(0.20, 0.68, 0.95)
		light.light_energy = 0.65
		light.omni_range = 4.0
		add_child(light)
		event_beacons.append(light)
		route_markers.append(marker)

	warning_beacon = MeshInstance3D.new()
	var warning_mesh := SphereMesh.new()
	warning_mesh.radius = 0.24
	warning_mesh.height = 0.48
	warning_beacon.mesh = warning_mesh
	warning_beacon.position = Vector3(0, 2.2, -2.0)
	var warning_material := StandardMaterial3D.new()
	warning_material.albedo_color = Color(0.95, 0.62, 0.18)
	warning_material.emission_enabled = true
	warning_material.emission = Color(0.85, 0.32, 0.04)
	warning_material.emission_energy_multiplier = 0.0
	warning_beacon.material_override = warning_material
	warning_beacon.visible = false
	add_child(warning_beacon)
	warning_light = OmniLight3D.new()
	warning_light.position = warning_beacon.position
	warning_light.light_color = Color(1.0, 0.48, 0.12)
	warning_light.light_energy = 0.0
	warning_light.omni_range = 7.0
	add_child(warning_light)

func _start_random_event() -> void:
	var choices := ["power_fluctuation", "route_guidance", "weather_advisory"]
	active_event = choices[randi_range(0, choices.size() - 1)]
	event_remaining = EVENT_DURATION
	pulse_elapsed = 0.0
	route_pulse_elapsed = 0.0
	route_index = 0
	match active_event:
		"power_fluctuation":
			event_notice.emit("CITY EVENT • DISTRICT POWER FLUCTUATION")
		"route_guidance":
			event_notice.emit("CITY EVENT • PUBLIC ROUTE GUIDANCE ACTIVE")
		"weather_advisory":
			warning_beacon.visible = true
			event_notice.emit("CITY EVENT • WEATHER ADVISORY")
	next_event_at = elapsed + randf_range(EVENT_INTERVAL_MIN, EVENT_INTERVAL_MAX)

func _update_power_event(delta: float) -> void:
	pulse_elapsed += delta
	if pulse_elapsed >= 0.85:
		pulse_elapsed = 0.0
		for light in event_beacons:
			light.light_energy = 0.12 if light.light_energy > 0.3 else 0.85

func _update_route_event(delta: float) -> void:
	route_pulse_elapsed += delta
	if route_pulse_elapsed >= 1.1:
		route_pulse_elapsed = 0.0
		for index in range(route_markers.size()):
			var marker_material := route_markers[index].material_override as StandardMaterial3D
			if marker_material:
				marker_material.emission_energy_multiplier = 1.5 if index == route_index else 0.25
		route_index = (route_index + 1) % route_markers.size()

func _update_advisory_event(delta: float) -> void:
	pulse_elapsed += delta
	var intensity := 0.35 + (sin(pulse_elapsed * 5.0) + 1.0) * 0.65
	warning_light.light_energy = intensity
	var material := warning_beacon.material_override as StandardMaterial3D
	if material:
		material.emission_energy_multiplier = intensity

func _finish_event() -> void:
	active_event = ""
	warning_beacon.visible = false
	warning_light.light_energy = 0.0
	for light in event_beacons:
		light.light_energy = 0.65
	for marker in route_markers:
		var material := marker.material_override as StandardMaterial3D
		if material:
			material.emission_energy_multiplier = 0.8
	event_notice.emit("CITY EVENT • DISTRICT SYSTEMS NORMAL")
