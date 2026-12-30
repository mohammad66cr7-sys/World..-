extends Node

signal prompt_changed(message: String, available: bool)
signal terminal_read(title: String)

const INTERACTION_DISTANCE := 2.35
var player: Node3D
var terminals: Array[Area3D] = []
var nearby_terminal: Area3D
var visited_ids: Array[String] = []

func _ready() -> void:
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player") as Node3D
	for node in get_tree().get_nodes_in_group("interior_terminals"):
		if node is Area3D:
			terminals.append(node as Area3D)

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node3D
	if not is_instance_valid(player):
		return
	var closest: Area3D
	var best_distance := INTERACTION_DISTANCE
	for terminal in terminals:
		if not is_instance_valid(terminal):
			continue
		var distance := player.global_position.distance_to(terminal.global_position)
		if distance < best_distance:
			best_distance = distance
			closest = terminal
	if closest != nearby_terminal:
		nearby_terminal = closest
		if is_instance_valid(nearby_terminal):
			prompt_changed.emit("READ " + str(nearby_terminal.get_meta("display_name", "CITY INFORMATION")), true)
		else:
			prompt_changed.emit("", false)

func has_nearby_terminal() -> bool:
	return is_instance_valid(nearby_terminal)

func interact() -> void:
	if not has_nearby_terminal():
		return
	var title := str(nearby_terminal.get_meta("display_name", "CITY INFORMATION"))
	var terminal_id := str(nearby_terminal.get_path())
	if not visited_ids.has(terminal_id):
		visited_ids.append(terminal_id)
	terminal_read.emit(title)
