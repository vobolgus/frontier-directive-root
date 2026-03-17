extends Camera2D
class_name TopDownCamera

@export var pan_speed: float = 520.0
@export var drag_pan_button: MouseButton = MOUSE_BUTTON_MIDDLE
@export var zoom_step: float = 0.1
@export var min_zoom_value: float = 0.8
@export var max_zoom_value: float = 1.8
@export var world_root_path: NodePath = NodePath("../World")

var is_drag_panning: bool = false
var world_rect: Rect2 = Rect2(0.0, 0.0, 1280.0, 720.0)

func _ready() -> void:
    position_smoothing_enabled = false
    make_current()
    _refresh_world_rect()
    position = world_rect.get_center()
    _clamp_camera_position()

func _process(delta: float) -> void:
    var input_vector := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if input_vector != Vector2.ZERO:
        global_position += input_vector * pan_speed * delta * zoom.x
        _clamp_camera_position()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton:
        var mouse_event := event as InputEventMouseButton
        if mouse_event.button_index == drag_pan_button:
            is_drag_panning = mouse_event.pressed
        elif mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP:
            _apply_zoom(-zoom_step)
        elif mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            _apply_zoom(zoom_step)

    if event is InputEventMouseMotion and is_drag_panning:
        var motion_event := event as InputEventMouseMotion
        global_position -= motion_event.relative * zoom.x
        _clamp_camera_position()

func _apply_zoom(delta_zoom: float) -> void:
    var next_zoom := clampf(zoom.x + delta_zoom, min_zoom_value, max_zoom_value)
    zoom = Vector2.ONE * next_zoom
    _clamp_camera_position()

func _refresh_world_rect() -> void:
    var world_root := get_node_or_null(world_root_path)
    if world_root == null:
        return

    if world_root.has_method("get_world_rect"):
        world_rect = world_root.get_world_rect()

func _clamp_camera_position() -> void:
    var viewport_size := get_viewport_rect().size
    if viewport_size == Vector2.ZERO:
        return

    var half_view := viewport_size * 0.5 * zoom
    var min_x := world_rect.position.x + half_view.x
    var max_x := world_rect.end.x - half_view.x
    var min_y := world_rect.position.y + half_view.y
    var max_y := world_rect.end.y - half_view.y

    if min_x > max_x:
        global_position.x = world_rect.get_center().x
    else:
        global_position.x = clampf(global_position.x, min_x, max_x)

    if min_y > max_y:
        global_position.y = world_rect.get_center().y
    else:
        global_position.y = clampf(global_position.y, min_y, max_y)
