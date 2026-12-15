extends Control

## Tactical minimap: terrain colors, unit dots and the camera view rectangle.
## Clicking or dragging inside the map moves the main camera.

const MapDataScript := preload("res://scripts/map_data.gd")
const CameraControllerScript := preload("res://scripts/camera_controller.gd")

var world_bounds := Rect2(0.0, 0.0, 1280.0, 720.0)
var map_data: MapDataScript
var camera: CameraControllerScript

var _dragging := false
var _terrain_image: Image
var _terrain_texture: ImageTexture


func setup(bounds: Rect2, data: MapDataScript, camera_node: CameraControllerScript) -> void:
	if map_data != null and map_data.terrain_changed.is_connected(_on_terrain_changed):
		map_data.terrain_changed.disconnect(_on_terrain_changed)

	world_bounds = bounds
	map_data = data
	camera = camera_node
	_rebuild_terrain_texture()

	if map_data != null:
		map_data.terrain_changed.connect(_on_terrain_changed)

	queue_redraw()


func _rebuild_terrain_texture() -> void:
	_terrain_image = null
	_terrain_texture = null
	if map_data == null:
		return

	_terrain_image = Image.create(map_data.width, map_data.height, false, Image.FORMAT_RGBA8)
	for y in map_data.height:
		for x in map_data.width:
			_terrain_image.set_pixel(x, y, map_data.get_terrain_color(map_data.get_terrain(x, y)))
	_terrain_texture = ImageTexture.create_from_image(_terrain_image)


func _on_terrain_changed(x: int, y: int) -> void:
	if _terrain_image == null or _terrain_texture == null or map_data == null:
		return
	_terrain_image.set_pixel(x, y, map_data.get_terrain_color(map_data.get_terrain(x, y)))
	_terrain_texture.update(_terrain_image)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.015, 0.025, 0.035, 0.6), true)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.25, 0.55, 0.5, 0.5), false, 1.0)

	var map_rect := _compute_map_rect()
	if _terrain_texture != null:
		draw_texture_rect(_terrain_texture, map_rect, false)

	draw_rect(map_rect, Color(0.3, 0.8, 0.7, 0.6), false, 1.0)

	for unit in get_tree().get_nodes_in_group("player_units"):
		if is_instance_valid(unit) and unit.get("show_on_minimap") != false:
			draw_circle(_world_to_minimap(unit.global_position), 2.5, Color(0.3, 1.0, 0.45, 1.0))

	for unit in get_tree().get_nodes_in_group("units"):
		if not is_instance_valid(unit) or unit.is_in_group("player_units"):
			continue
		if unit.get("show_on_minimap") == false:
			continue
		draw_circle(_world_to_minimap(unit.global_position), 2.5, Color(1.0, 0.25, 0.2))

	if camera == null:
		return

	var view_size := get_viewport_rect().size / camera.zoom
	var center := camera.get_screen_center_position()
	var world_rect := Rect2(center - view_size * 0.5, view_size).intersection(world_bounds)
	if world_rect.size.x > 0.0 and world_rect.size.y > 0.0:
		var top_left := _world_to_minimap(world_rect.position)
		var bottom_right := _world_to_minimap(world_rect.end)
		draw_rect(Rect2(top_left, bottom_right - top_left), Color(1.0, 1.0, 1.0, 0.9), false, 1.5)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging = true
			_jump_to(event.position)
			accept_event()
		else:
			_dragging = false
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_jump_to(event.position)
		accept_event()


func _jump_to(local_position: Vector2) -> void:
	if camera == null or map_data == null:
		return

	var map_rect := _compute_map_rect()
	var clamped := Vector2(
		clampf(local_position.x, map_rect.position.x, map_rect.end.x),
		clampf(local_position.y, map_rect.position.y, map_rect.end.y)
	)
	var uv := (clamped - map_rect.position) / map_rect.size
	var world := world_bounds.position + Vector2(
		uv.x * world_bounds.size.x,
		uv.y * world_bounds.size.y
	)
	camera.focus_on(world)


func _compute_map_rect() -> Rect2:
	var padding := 6.0
	var inner := Rect2(
		Vector2(padding, padding),
		Vector2(maxf(size.x - padding * 2.0, 1.0), maxf(size.y - padding * 2.0, 1.0))
	)
	if map_data == null or world_bounds.size.x <= 0.0 or world_bounds.size.y <= 0.0:
		return inner

	var world_aspect := world_bounds.size.x / world_bounds.size.y
	var inner_aspect := inner.size.x / inner.size.y
	if world_aspect > inner_aspect:
		var height := inner.size.x / world_aspect
		inner.position.y += (inner.size.y - height) * 0.5
		inner.size.y = height
	else:
		var width := inner.size.y * world_aspect
		inner.position.x += (inner.size.x - width) * 0.5
		inner.size.x = width
	return inner


func _world_to_minimap(world_position: Vector2) -> Vector2:
	var map_rect := _compute_map_rect()
	var uv := (world_position - world_bounds.position) / world_bounds.size
	return map_rect.position + Vector2(uv.x * map_rect.size.x, uv.y * map_rect.size.y)