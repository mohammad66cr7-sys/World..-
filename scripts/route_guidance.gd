extends Node3D

const MARKER_COUNT := 5
const UPDATE_INTERVAL := 0.25
const ROUTE_COLOR := Color(0.18, 0.78, 1.0)

var markers: Array[MeshInstance3D] = []
var elapsed := 0.0
var route_start := Vector3.ZERO
var route_end := Vector3(0, 0, -8)

func _ready() -> void:
	for index in range(MARKER_COUNT):
		var marker := MeshInstance3D.new()
		marker.name = "RouteBeacon_%02d" % (index + 1)
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.24
		mesh.bottom_radius = 0.24
		mesh.height = 0.07
		marker.mesh = mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = ROUTE_COLOR
		material.emission_enabled = true
		material.emission = ROUTE_COLOR
		material.emission_energy_multiplier = 1.3
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color.a = 0.82
		marker.material_override = material
		add_child(marker)
		markers.append(marker)

func set_route(start_position: Vector3, destination: Vector3) -> void:
	route_start = start_position
	route_end = destination
	_update_markers()

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= UPDATE_INTERVAL:
		elapsed = 0.0
		_update_markers()

func _update_markers() -> void:
	var distance := route_start.distance_to(route_end)
	for index in range(markers.size()):
		var fraction := float(index + 1) / float(markers.size() + 1)
		var point := route_start.lerp(route_end, fraction)
		point.y = 0.10
		markers[index].global_position = point
		markers[index].visible = distance > 3.0
