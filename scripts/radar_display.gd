extends Control

const RADAR_RADIUS := 66.0
const WORLD_RANGE := 42.0
const BACKGROUND_COLOR := Color(0.025, 0.055, 0.075, 0.88)
const GRID_COLOR := Color(0.20, 0.34, 0.39, 0.72)

var player_position := Vector3.ZERO
var target_position := Vector3(0, 0, -8)
var npc_positions: Array[Vector3] = []
var collectible_positions: Array[Vector3] = []
var panel_positions: Array[Vector3] = []

func _ready() -> void:
	custom_minimum_size = Vector2(150, 150)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func update_map(player_pos: Vector3, target_pos: Vector3, npcs: Array[Vector3], collectibles: Array[Vector3], panels: Array[Vector3]) -> void:
	player_position = player_pos
	target_position = target_pos
	npc_positions = npcs
	collectible_positions = collectibles
	panel_positions = panels
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, RADAR_RADIUS + 5.0, Color(0.01, 0.025, 0.035, 0.72))
	draw_circle(center, RADAR_RADIUS, BACKGROUND_COLOR)
	draw_arc(center, RADAR_RADIUS, 0.0, TAU, 64, Color(0.30, 0.53, 0.58, 0.9), 2.0, true)
	draw_arc(center, RADAR_RADIUS * 0.66, 0.0, TAU, 48, GRID_COLOR, 1.0, true)
	draw_arc(center, RADAR_RADIUS * 0.33, 0.0, TAU, 48, GRID_COLOR, 1.0, true)
	draw_line(center + Vector2(-RADAR_RADIUS, 0), center + Vector2(RADAR_RADIUS, 0), GRID_COLOR, 1.0)
	draw_line(center + Vector2(0, -RADAR_RADIUS), center + Vector2(0, RADAR_RADIUS), GRID_COLOR, 1.0)
	draw_string(ThemeDB.fallback_font, center + Vector2(-4, -RADAR_RADIUS + 12), "N", HORIZONTAL_ALIGNMENT_CENTER, -1, 10, Color(0.68,0.84,0.88))
	_draw_marker(center, target_position, Color(0.20,0.75,1.0), 5.0, true)
	for position in panel_positions:
		_draw_marker(center, position, Color(0.28,0.92,0.55), 4.0, false)
	for position in npc_positions:
		_draw_marker(center, position, Color(1.0,0.72,0.30), 3.5, false)
	for position in collectible_positions:
		_draw_marker(center, position, Color(0.48,0.85,1.0), 3.0, false)
	draw_circle(center, 5.0, Color(0.95,0.98,1.0))
	draw_colored_polygon(PackedVector2Array([center + Vector2(0,-9), center + Vector2(-5,5), center + Vector2(5,5)]), Color(0.95,0.98,1.0))

func _draw_marker(center: Vector2, world_position: Vector3, color: Color, marker_size: float, diamond: bool) -> void:
	var offset := Vector2(world_position.x - player_position.x, world_position.z - player_position.z)
	offset *= RADAR_RADIUS / WORLD_RANGE
	if offset.length() > RADAR_RADIUS - 7.0:
		offset = offset.normalized() * (RADAR_RADIUS - 7.0)
	var point := center + offset
	if diamond:
		draw_colored_polygon(PackedVector2Array([point + Vector2(0,-marker_size), point + Vector2(marker_size,0), point + Vector2(0,marker_size), point + Vector2(-marker_size,0)]), color)
	else:
		draw_circle(point, marker_size, color)
