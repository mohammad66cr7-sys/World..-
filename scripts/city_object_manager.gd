extends Node3D

signal object_used(title: String, message: String)

const INTERACTION_DISTANCE := 2.8
var player: Node3D
var interactables: Array[Dictionary] = []
var nearby_index := -1

func _ready() -> void:
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player") as Node3D
	_build_city_objects()

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node3D
	if not is_instance_valid(player):
		return
	var best_index := -1
	var best_distance := INTERACTION_DISTANCE
	for index in range(interactables.size()):
		var item: Dictionary = interactables[index]
		var anchor := item.get("anchor") as Node3D
		if not is_instance_valid(anchor):
			continue
		var distance := player.global_position.distance_to(anchor.global_position)
		if distance < best_distance:
			best_distance = distance
			best_index = index
	if best_index != nearby_index:
		nearby_index = best_index

func _build_city_objects() -> void:
	var buildings := get_tree().get_nodes_in_group("enterable_buildings")
	var extra_types := ["lights", "display", "elevator", "plaque"]
	for index in range(buildings.size()):
		var building := buildings[index] as Node3D
		if not is_instance_valid(building):
			continue
		_create_door(building, index)
		_create_extra_object(building, index, extra_types[index % extra_types.size()])

func _create_door(building: Node3D, index: int) -> void:
	var street_side := -1.0 if building.position.x < 0.0 else 1.0
	var hinge := Node3D.new()
	hinge.name = "InteractiveDoorHinge_%d" % index
	hinge.position = Vector3(-street_side * 3.5, -building.position.y + 1.2, -0.78)
	building.add_child(hinge)
	var leaf := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.12, 2.2, 1.55)
	leaf.mesh = mesh
	leaf.position = Vector3(0, 0, 0.77)
	leaf.material_override = _make_material(Color(0.18, 0.27, 0.31))
	hinge.add_child(leaf)
	var handle := MeshInstance3D.new()
	var handle_mesh := SphereMesh.new()
	handle_mesh.radius = 0.07
	handle.mesh = handle_mesh
	handle.position = Vector3(-0.09, 0.0, 1.25)
	handle.material_override = _make_material(Color(0.72, 0.78, 0.82), 0.25)
	hinge.add_child(handle)
	interactables.append({
		"kind": "door", "anchor": hinge, "target": hinge,
		"title": "BUILDING DOOR", "open": false
	})
	_add_feedback_halo(hinge, Color(0.20, 0.78, 0.95))

func _create_extra_object(building: Node3D, index: int, kind: String) -> void:
	var anchor := Node3D.new()
	anchor.name = "InteractiveCityObject_%d" % index
	anchor.position = Vector3(1.7, -building.position.y + 1.15, -2.7)
	building.add_child(anchor)
	var panel := MeshInstance3D.new()
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = Vector3(0.12, 0.85, 0.72)
	panel.mesh = panel_mesh
	panel.material_override = _make_material(Color(0.10, 0.48, 0.60), 0.8)
	anchor.add_child(panel)
	var label := Label3D.new()
	label.position = Vector3(-0.10, 0.0, 0.0)
	label.rotation.y = -PI * 0.5
	label.font_size = 16
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(0.82, 0.94, 1.0)
	anchor.add_child(label)
	var item: Dictionary = {"kind": kind, "anchor": anchor, "target": building, "title": ""}
	match kind:
		"lights":
			item["title"] = "ROOM LIGHTS"
			label.text = "LIGHT CONTROL"
			item["enabled"] = true
		"display":
			item["title"] = "CITY DISPLAY"
			label.text = "CITY DISPLAY"
			item["enabled"] = false
			item["label"] = label
		"elevator":
			item["title"] = "ELEVATOR INDICATOR"
			label.text = "LIFT • READY"
			item["enabled"] = false
			item["label"] = label
		"plaque":
			item["title"] = "STORY PLAQUE"
			label.text = "GREYBRIDGE HISTORY"
			item["label"] = label
	interactables.append(item)
	_add_feedback_halo(anchor, Color(0.20, 0.78, 0.95))

func has_nearby_object() -> bool:
	return nearby_index >= 0 and nearby_index < interactables.size()

func get_nearby_prompt() -> String:
	if not has_nearby_object():
		return ""
	var item: Dictionary = interactables[nearby_index]
	match str(item.get("kind", "")):
		"door":
			return "CLOSE DOOR" if bool(item.get("open", false)) else "OPEN DOOR"
		"lights":
			return "TURN LIGHTS OFF" if bool(item.get("enabled", true)) else "TURN LIGHTS ON"
		"display":
			return "ACTIVATE DISPLAY" if not bool(item.get("enabled", false)) else "CLOSE DISPLAY"
		"elevator":
			return "CALL ELEVATOR" if not bool(item.get("enabled", false)) else "RESET ELEVATOR"
		_:
			return "READ STORY PLAQUE"

func interact() -> void:
	if not has_nearby_object():
		return
	var item: Dictionary = interactables[nearby_index]
	var kind := str(item.get("kind", ""))
	var title := str(item.get("title", "CITY OBJECT"))
	var message := ""
	match kind:
		"door":
			var hinge := item["target"] as Node3D
			var is_open := not bool(item.get("open", false))
			item["open"] = is_open
			interactables[nearby_index] = item
			var tween := create_tween()
			tween.tween_property(hinge, "rotation:y", deg_to_rad(82.0 if is_open else 0.0), 0.28)
			message = "The building door is now " + ("open." if is_open else "closed.")
		"lights":
			var enabled := not bool(item.get("enabled", true))
			item["enabled"] = enabled
			interactables[nearby_index] = item
			var building := item["target"] as Node3D
			for light in building.get_children():
				if light is OmniLight3D and String(light.name).begins_with("InteriorCeilingLight"):
					light.visible = enabled
			message = "Interior lights " + ("switched on." if enabled else "switched off.")
		"display":
			var enabled := not bool(item.get("enabled", false))
			item["enabled"] = enabled
			interactables[nearby_index] = item
			var label := item["label"] as Label3D
			label.text = "GREYBRIDGE STATUS\nPUBLIC SERVICES READY" if enabled else "CITY DISPLAY"
			message = "The public information display is " + ("active." if enabled else "standby.")
		"elevator":
			var enabled := not bool(item.get("enabled", false))
			item["enabled"] = enabled
			interactables[nearby_index] = item
			var label := item["label"] as Label3D
			label.text = "LIFT • ARRIVED" if enabled else "LIFT • READY"
			message = "Elevator indicator updated. This is a visual interaction only."
		"plaque":
			message = "GREYBRIDGE ARCHIVE: The district was built around shared public spaces, local services and safe routes for its residents."
	_play_interaction_feedback(interactables[nearby_index])
	object_used.emit(title, message)

func _add_feedback_halo(anchor: Node3D, glow_color: Color) -> void:
	var halo := MeshInstance3D.new()
	halo.name = "InteractionHalo"
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.48
	mesh.bottom_radius = 0.48
	mesh.height = 0.035
	halo.mesh = mesh
	halo.position = Vector3(0, -0.72, 0)
	var material := StandardMaterial3D.new()
	material.albedo_color = glow_color.darkened(0.55)
	material.emission_enabled = true
	material.emission = glow_color
	material.emission_energy_multiplier = 0.45
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color.a = 0.72
	halo.material_override = material
	anchor.add_child(halo)
	var light := OmniLight3D.new()
	light.name = "InteractionGlow"
	light.position = Vector3(0, -0.28, 0)
	light.light_color = glow_color
	light.light_energy = 0.0
	light.omni_range = 2.8
	light.shadow_enabled = false
	anchor.add_child(light)
	anchor.set_meta("feedback_halo", halo)
	anchor.set_meta("feedback_light", light)

func _play_interaction_feedback(item: Dictionary) -> void:
	var anchor := item.get("anchor") as Node3D
	if not is_instance_valid(anchor):
		return
	var halo := anchor.get_meta("feedback_halo") as MeshInstance3D
	var light := anchor.get_meta("feedback_light") as OmniLight3D
	var pulse := create_tween()
	pulse.set_trans(Tween.TRANS_SINE)
	pulse.set_ease(Tween.EASE_OUT)
	pulse.tween_property(anchor, "scale", Vector3(1.10, 1.10, 1.10), 0.12)
	pulse.tween_property(anchor, "scale", Vector3.ONE, 0.20)
	if is_instance_valid(halo) and halo.material_override is StandardMaterial3D:
		var halo_material := halo.material_override as StandardMaterial3D
		var glow := create_tween()
		glow.tween_property(halo_material, "emission_energy_multiplier", 2.2, 0.10)
		glow.tween_property(halo_material, "emission_energy_multiplier", 0.45, 0.38)
	if is_instance_valid(light):
		var light_tween := create_tween()
		light_tween.tween_property(light, "light_energy", 0.85, 0.10)
		light_tween.tween_property(light, "light_energy", 0.0, 0.42)

func _make_material(color: Color, glow: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	if glow > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = glow
	return material
