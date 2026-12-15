extends Camera2D

## RTS camera:
## - wheel zoom (toward cursor)
## - right-button drag to pan
## - a right click without dragging emits right_click_world for move orders

signal right_click_world(world_position: Vector2)

@export var zoom_step: float = 1.15
@export var min_zoom: float = 0.6
@export var max_zoom: float = 2.5
@export var drag_threshold: float = 6.0

var map_bounds := Rect2(0.0, 0.0, 1280.0, 720.0)

var _right_pressed := false
var _right_dragging := false
var _right_start_mouse := Vector2.ZERO
var _right_start_position := Vector2.ZERO


func _ready() -> void:
	_clamp_position()


func set_map_bounds(bounds: Rect2) -> void:
	map_bounds = bounds
	_clamp_position()


func focus_on(world_position: Vector2) -> void:
	position = world_position
	_clamp_position()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_handle_mouse_button(event)
	elif event is InputEventMouseMotion and _right_pressed:
		_handle_right_drag(event)


func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
		_zoom_by(zoom_step, event.position)
		get_viewport().set_input_as_handled()
		return
	if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_zoom_by(1.0 / zoom_step, event.position)
		get_viewport().set_input_as_handled()
		return
	if event.button_index != MOUSE_BUTTON_RIGHT:
		return

	if event.pressed:
		_right_pressed = true
		_right_dragging = false
		_right_start_mouse = event.position
		_right_start_position = position
	else:
		if _right_pressed and not _right_dragging:
			right_click_world.emit(screen_to_world(event.position))
		_right_pressed = false
		_right_dragging = false
		get_viewport().set_input_as_handled()


func _handle_right_drag(event: InputEventMouseMotion) -> void:
	if not _right_dragging and event.position.distance_to(_right_start_mouse) >= drag_threshold:
		_right_dragging = true
	if not _right_dragging:
		return

	position = _right_start_position + (_right_start_mouse - event.position) / zoom.x
	_clamp_position()
	get_viewport().set_input_as_handled()


func _zoom_by(factor: float, focus_screen: Vector2) -> void:
	var before := screen_to_world(focus_screen)
	zoom = Vector2.ONE * clampf(zoom.x * factor, min_zoom, max_zoom)
	var after := screen_to_world(focus_screen)
	position += before - after
	_clamp_position()


func screen_to_world(screen_position: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * screen_position


func _clamp_position() -> void:
	var half_view := get_viewport_rect().size / (2.0 * zoom)
	var min_x := map_bounds.position.x + half_view.x
	var max_x := map_bounds.end.x - half_view.x
	var min_y := map_bounds.position.y + half_view.y
	var max_y := map_bounds.end.y - half_view.y

	if min_x > max_x:
		position.x = map_bounds.get_center().x
	else:
		position.x = clampf(position.x, min_x, max_x)

	if min_y > max_y:
		position.y = map_bounds.get_center().y
	else:
		position.y = clampf(position.y, min_y, max_y)