extends Node3D

# Harmless, cosmetic environment responses. No physics debris or damage simulation.
var _activated := {}

func _ready() -> void:
	_create_response_props()

func _create_response_props() -> void:
	for index in range(4):
		var z_position := -20.0 + float(index) * 12.0
		var x_position := -5.8 if index % 2 == 0 else 5.8
		var prop := Node3D.new()
		prop.name = "ReactiveStreetFixture_%d" % index
		prop.position = Vector3(x_position, 0.0, z_position)
		add_child(prop)

		var base := MeshInstance3D.new()
		var base_mesh := CylinderMesh.new()
		base_mesh.top_radius = 0.24
		base_mesh.bottom_radius = 0.30
		base_mesh.height = 0.18
		base.mesh = base_mesh
		base.position.y = 0.09
		base.material_override = _make_material(Color(0.13, 0.18, 0.22))
		prop.add_child(base)

		var beacon := MeshInstance3D.new()
		var beacon_mesh := BoxMesh.new()
		beacon_mesh.size = Vector3(0.32, 0.78, 0.32)
		beacon.mesh = beacon_mesh
		beacon.position.y = 0.55
		beacon.material_override = _make_material(Color(0.12, 0.68, 0.84), 1.5)
		prop.add_child(beacon)

		var sensor := Area3D.new()
		sensor.name = "ResponseSensor"
		sensor.position.y = 0.8
		var collision := CollisionShape3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = 2.4
		collision.shape = sphere
		sensor.add_child(collision)
		sensor.body_entered.connect(_on_sensor_entered.bind(index, beacon))
		prop.add_child(sensor)

func _on_sensor_entered(body: Node3D, index: int, beacon: MeshInstance3D) -> void:
	if not body.is_in_group("player") or _activated.has(index):
		return
	_activated[index] = true
	var material := beacon.material_override as StandardMaterial3D
	if material:
		material.albedo_color = Color(0.28, 0.82, 0.55)
		material.emission = Color(0.12, 0.65, 0.32)
		material.emission_energy_multiplier = 1.0
	var tween := create_tween()
	tween.tween_property(beacon, "scale", Vector3(1.18, 1.18, 1.18), 0.18)
	tween.tween_property(beacon, "scale", Vector3.ONE, 0.22)

func _make_material(color: Color, glow: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	if glow > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = glow
	return material
