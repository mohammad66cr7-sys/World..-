extends Control

signal movement_changed(value: Vector2)
signal look_changed(delta: Vector2)
signal jump_requested
signal camera_toggle_requested

const JOYSTICK_RADIUS := 76.0
const BUTTON_RADIUS := 46.0
const LOOK_SENSITIVITY := 0.006

var joystick_center := Vector2.ZERO
var joystick_value := Vector2.ZERO
var joystick_touch := -1
var look_touch := -1
var button_touches: Dictionary = {}
var jump_center := Vector2.ZERO
var camera_center := Vector2.ZERO

func _ready() -> void:
    add_to_group("mobile_controls")
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    visible = OS.has_feature("mobile")
    mouse_filter = Control.MOUSE_FILTER_STOP
    z_index = 20
    queue_redraw()

func _notification(what: int) -> void:
    if what == NOTIFICATION_RESIZED:
        _update_layout()
        queue_redraw()

func _update_layout() -> void:
    if size.x < 520.0:
        joystick_center = Vector2(clampf(size.x * 0.24, 82.0, 100.0), size.y - 118.0)
        camera_center = Vector2(size.x - 76.0, size.y - 218.0)
        jump_center = Vector2(size.x - 76.0, size.y - 106.0)
    else:
        joystick_center = Vector2(118.0, size.y - 126.0)
        jump_center = Vector2(size.x - 104.0, size.y - 112.0)
        camera_center = Vector2(size.x - 218.0, size.y - 112.0)

func _draw() -> void:
    if size == Vector2.ZERO:
        return
    _update_layout()
    draw_circle(joystick_center, JOYSTICK_RADIUS, Color(0.04, 0.07, 0.10, 0.34))
    draw_arc(joystick_center, JOYSTICK_RADIUS, 0.0, TAU, 48, Color(0.72, 0.82, 0.9, 0.72), 2.0)
    var knob_position := joystick_center + joystick_value * JOYSTICK_RADIUS
    draw_circle(knob_position, 31.0, Color(0.65, 0.76, 0.84, 0.48))
    draw_arc(knob_position, 31.0, 0.0, TAU, 32, Color(0.9, 0.95, 1.0, 0.85), 2.0)
    _draw_button(jump_center, "JUMP", Color(0.10, 0.55, 0.75, 0.62))
    _draw_button(camera_center, "CAM", Color(0.16, 0.22, 0.30, 0.72))

func _draw_button(center: Vector2, caption: String, tint: Color) -> void:
    draw_circle(center, BUTTON_RADIUS, tint)
    draw_arc(center, BUTTON_RADIUS, 0.0, TAU, 40, Color(0.86, 0.93, 1.0, 0.88), 2.0)
    var font := ThemeDB.fallback_font
    var font_size := 17
    var text_width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size).x
    draw_string(font, center + Vector2(-text_width * 0.5, 6.0), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            _begin_touch(event.index, event.position)
        else:
            _end_touch(event.index)
    elif event is InputEventScreenDrag:
        _move_touch(event.index, event.position, event.relative)

func _begin_touch(index: int, position: Vector2) -> void:
    if position.distance_to(joystick_center) <= JOYSTICK_RADIUS * 1.65 and joystick_touch == -1:
        joystick_touch = index
        _set_joystick(position)
    elif position.distance_to(jump_center) <= BUTTON_RADIUS * 1.35:
        button_touches[index] = "jump"
        jump_requested.emit()
    elif position.distance_to(camera_center) <= BUTTON_RADIUS * 1.35:
        button_touches[index] = "camera"
        camera_toggle_requested.emit()
    elif position.x > size.x * 0.42 and look_touch == -1:
        look_touch = index

func _move_touch(index: int, position: Vector2, relative: Vector2) -> void:
    if index == joystick_touch:
        _set_joystick(position)
    elif index == look_touch:
        look_changed.emit(relative * LOOK_SENSITIVITY)

func _end_touch(index: int) -> void:
    if index == joystick_touch:
        joystick_touch = -1
        joystick_value = Vector2.ZERO
        movement_changed.emit(Vector2.ZERO)
        queue_redraw()
    if index == look_touch:
        look_touch = -1
    button_touches.erase(index)

func _set_joystick(position: Vector2) -> void:
    var offset := position - joystick_center
    joystick_value = offset.limit_length(JOYSTICK_RADIUS) / JOYSTICK_RADIUS
    movement_changed.emit(joystick_value)
    queue_redraw()
