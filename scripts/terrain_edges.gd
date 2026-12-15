extends Node2D

## Soft procedural transition bands between different terrain cells.
## Each side bleeds a little of its neighbour's color across the boundary.
## This is an asset-free approximation; true ridge/flat autotiling can replace it later.

const MapDataScript := preload("res://scripts/map_data.gd")

var _map: MapDataScript


func setup(map_data: MapDataScript) -> void:
	if _map != null and _map.terrain_changed.is_connected(_on_terrain_changed):
		_map.terrain_changed.disconnect(_on_terrain_changed)

	_map = map_data
	if _map != null:
		_map.terrain_changed.connect(_on_terrain_changed)

	queue_redraw()


func _on_terrain_changed(_x: int, _y: int) -> void:
	queue_redraw()


func _draw() -> void:
	if _map == null:
		return

	var tile := float(MapDataScript.TILE_SIZE)
	for y in _map.height:
		for x in _map.width:
			var terrain := _map.get_terrain(x, y)
			var color := _map.get_terrain_color(terrain)

			if x + 1 < _map.width:
				var right_terrain := _map.get_terrain(x + 1, y)
				if right_terrain != terrain:
					_draw_vertical_edge(
						Vector2((x + 1) * tile, y * tile),
						tile,
						color,
						_map.get_terrain_color(right_terrain)
					)

			if y + 1 < _map.height:
				var bottom_terrain := _map.get_terrain(x, y + 1)
				if bottom_terrain != terrain:
					_draw_horizontal_edge(
						Vector2(x * tile, (y + 1) * tile),
						tile,
						color,
						_map.get_terrain_color(bottom_terrain)
					)


func _draw_vertical_edge(top: Vector2, length: float, color_a: Color, color_b: Color) -> void:
	# A side (left): neighbour B bleeds inward.
	_strip(Rect2(top.x - 4.0, top.y, 2.0, length), color_b, 0.07)
	_strip(Rect2(top.x - 2.0, top.y, 2.0, length), color_b, 0.16)
	# B side (right): A bleeds inward.
	_strip(Rect2(top.x, top.y, 2.0, length), color_a, 0.16)
	_strip(Rect2(top.x + 2.0, top.y, 2.0, length), color_a, 0.07)


func _draw_horizontal_edge(left: Vector2, length: float, color_a: Color, color_b: Color) -> void:
	# A side (above): neighbour B bleeds inward.
	_strip(Rect2(left.x, left.y - 4.0, length, 2.0), color_b, 0.07)
	_strip(Rect2(left.x, left.y - 2.0, length, 2.0), color_b, 0.16)
	# B side (below): A bleeds inward.
	_strip(Rect2(left.x, left.y, length, 2.0), color_a, 0.16)
	_strip(Rect2(left.x, left.y + 2.0, length, 2.0), color_a, 0.07)


func _strip(rect: Rect2, color: Color, alpha: float) -> void:
	draw_rect(rect, Color(color.r, color.g, color.b, alpha), true)