extends Control

const WORLD_HALF := 40.0
const MAP_MARGIN := 34.0

var player_position := Vector3.ZERO
var target_position := Vector3(0, 0, -8)
var npc_positions: Array[Vector3] = []
var collectible_positions: Array[Vector3] = []
var panel_positions: Array[Vector3] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

func update_map(player_pos: Vector3, target_pos: Vector3, npcs: Array[Vector3], collectibles: Array[Vector3], panels: Array[Vector3]) -> void:
	player_position = player_pos
	target_position = target_pos
	npc_positions = npcs
	collectible_positions = collectibles
	panel_positions = panels
	queue_redraw()

func _world_to_map(world_position: Vector3, map_rect: Rect2) -> Vector2:
	var normalized_x := (world_position.x + WORLD_HALF) / (WORLD_HALF * 2.0)
	var normalized_z := (world_position.z + WORLD_HALF) / (WORLD_HALF * 2.0)
	return Vector2(map_rect.position.x + normalized_x * map_rect.size.x, map_rect.position.y + normalized_z * map_rect.size.y)

func _draw() -> void:
	var viewport_size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, viewport_size), Color(0.012, 0.025, 0.038, 0.94), true)
	var map_size := minf(viewport_size.x - MAP_MARGIN * 2.0, viewport_size.y - 150.0)
	map_size = maxf(180.0, map_size)
	var map_rect := Rect2(Vector2((viewport_size.x - map_size) * 0.5, (viewport_size.y - map_size) * 0.5 + 12.0), Vector2(map_size, map_size))
	draw_rect(map_rect, Color(0.055, 0.105, 0.125, 1.0), true)
	var road_width := map_size * 0.055
	for fraction in [0.25, 0.5, 0.75]:
		var road_x: float = map_rect.position.x + map_rect.size.x * float(fraction)
		var road_z: float = map_rect.position.y + map_rect.size.y * float(fraction)
		draw_rect(Rect2(Vector2(road_x - road_width * 0.5, map_rect.position.y), Vector2(road_width, map_size)), Color(0.16, 0.22, 0.24), true)
		draw_rect(Rect2(Vector2(map_rect.position.x, road_z - road_width * 0.5), Vector2(map_size, road_width)), Color(0.16, 0.22, 0.24), true)
	for x_index in range(4):
		for z_index in range(4):
			var cell := Rect2(
				Vector2(map_rect.position.x + x_index * map_size * 0.25 + road_width * 0.7, map_rect.position.y + z_index * map_size * 0.25 + road_width * 0.7),
				Vector2(map_size * 0.25 - road_width * 1.4, map_size * 0.25 - road_width * 1.4))
			draw_rect(cell, Color(0.09, 0.16, 0.17), true)
			draw_rect(cell, Color(0.22, 0.34, 0.34), false, 1.0)
	for fraction in [0.25, 0.5, 0.75]:
		var line_x: float = map_rect.position.x + map_size * float(fraction)
		var line_z: float = map_rect.position.y + map_size * float(fraction)
		draw_line(Vector2(line_x, map_rect.position.y), Vector2(line_x, map_rect.end.y), Color(0.34, 0.43, 0.42, 0.45), 1.0)
		draw_line(Vector2(map_rect.position.x, line_z), Vector2(map_rect.end.x, line_z), Color(0.34, 0.43, 0.42, 0.45), 1.0)
	var route_start := _world_to_map(player_position, map_rect)
	var route_end := _world_to_map(target_position, map_rect)
	draw_line(route_start, route_end, Color(0.10, 0.55, 0.78, 0.72), 5.0, true)
	var route_direction := (route_end - route_start).normalized()
	for step in range(1, 6):
		var route_point := route_start.lerp(route_end, float(step) / 6.0)
		draw_circle(route_point, 3.0, Color(0.42, 0.88, 1.0))
	_draw_marker(map_rect, target_position, Color(0.20, 0.75, 1.0), 7.0, true)
	for position in panel_positions:
		_draw_marker(map_rect, position, Color(0.28, 0.92, 0.55), 5.0, false)
	for position in npc_positions:
		_draw_marker(map_rect, position, Color(1.0, 0.72, 0.30), 5.0, false)
	for position in collectible_positions:
		_draw_marker(map_rect, position, Color(0.48, 0.85, 1.0), 4.0, false)
	var player_point := _world_to_map(player_position, map_rect)
	draw_circle(player_point, 8.0, Color(0.95, 0.98, 1.0))
	draw_arc(player_point, 12.0, 0.0, TAU, 24, Color(0.95, 0.98, 1.0), 2.0)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(22, 38), "GREYBRIDGE • CITY MAP", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.82, 0.92, 0.94))
	draw_string(font, Vector2(22, viewport_size.y - 92), "YOU", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.95, 0.98, 1.0))
	draw_circle(Vector2(58, viewport_size.y - 96), 5.0, Color(0.95, 0.98, 1.0))
	draw_string(font, Vector2(105, viewport_size.y - 92), "DESTINATION", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.20, 0.75, 1.0))
	draw_colored_polygon(PackedVector2Array([Vector2(91, viewport_size.y - 102), Vector2(97, viewport_size.y - 96), Vector2(91, viewport_size.y - 90), Vector2(85, viewport_size.y - 96)]), Color(0.20, 0.75, 1.0))
	draw_string(font, Vector2(230, viewport_size.y - 92), "NPC", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.72, 0.30))
	draw_circle(Vector2(214, viewport_size.y - 96), 4.0, Color(1.0, 0.72, 0.30))
	draw_string(font, Vector2(22, viewport_size.y - 48), "Press M or tap CITY MAP to close", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.65, 0.78, 0.82))

func _draw_marker(map_rect: Rect2, world_position: Vector3, color: Color, marker_size: float, diamond: bool) -> void:
	var point := _world_to_map(world_position, map_rect)
	if not map_rect.has_point(point):
		return
	if diamond:
		draw_colored_polygon(PackedVector2Array([point + Vector2(0, -marker_size), point + Vector2(marker_size, 0), point + Vector2(0, marker_size), point + Vector2(-marker_size, 0)]), color)
	else:
		draw_circle(point, marker_size, color)
