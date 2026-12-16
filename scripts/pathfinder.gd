extends RefCounted

## Grid pathfinding built from MapData.
## Maintains separate grids for land, naval and air movement domains so naval
## units can navigate water while land units remain blocked by it.

const MapDataScript := preload("res://scripts/map_data.gd")

var _map: MapDataScript
var _astars: Dictionary = {}


func build(map: MapDataScript) -> void:
	if _map != null and _map.terrain_changed.is_connected(_on_terrain_changed):
		_map.terrain_changed.disconnect(_on_terrain_changed)

	_map = map
	_astars.clear()
	for domain in ["land", "water", "air"]:
		var astar := AStarGrid2D.new()
		astar.region = Rect2i(0, 0, map.width, map.height)
		astar.cell_size = Vector2(MapDataScript.TILE_SIZE, MapDataScript.TILE_SIZE)
		astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
		astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
		astar.update()
		_astars[domain] = astar

	for y in map.height:
		for x in map.width:
			_apply_cell(x, y)

	map.terrain_changed.connect(_on_terrain_changed)


func _is_solid_for_domain(x: int, y: int, domain: String) -> bool:
	if domain == "air":
		return false
	if domain == "water":
		return not _map.is_water(x, y)
	return not _map.is_walkable(x, y)


func _apply_cell(x: int, y: int) -> void:
	var cell := Vector2i(x, y)
	var weight := _base_weight(cell)
	for domain in _astars.keys():
		var astar: AStarGrid2D = _astars[domain]
		var solid := _is_solid_for_domain(x, y, str(domain))
		astar.set_point_solid(cell, solid)
		astar.set_point_weight_scale(cell, weight)


func _base_weight(cell: Vector2i) -> float:
	var speed := _map.get_speed_multiplier(cell.x, cell.y)
	return 1.0 / maxf(speed, 0.1)


func _on_terrain_changed(x: int, y: int) -> void:
	if _map == null:
		return
	_apply_cell(x, y)


func find_path_world(
	from_world: Vector2,
	to_world: Vector2,
	avoid_cells: Array = [],
	blocking_cells: Array = [],
	domain: String = "land"
) -> PackedVector2Array:
	if _map == null or _astars.is_empty():
		return PackedVector2Array()
	var astar: AStarGrid2D = _astars.get(domain, _astars["land"])

	var start_cell := _clamp_cell(_map.world_to_cell(from_world))
	var goal_cell := _clamp_cell(_map.world_to_cell(to_world))

	if astar.is_point_solid(start_cell):
		start_cell = _nearest_walkable(astar, start_cell, 6)
	if astar.is_point_solid(goal_cell):
		goal_cell = _nearest_walkable(astar, goal_cell, 16)

	if start_cell.x < 0 or goal_cell.x < 0 or start_cell == goal_cell:
		return PackedVector2Array()

	# Buildings are temporary obstacles for pathfinding. Never block the start
	# or goal so a unit can still approach/enter a building construction site.
	var blocked_changed: Array = []
	if domain != "air":
		for cell in blocking_cells:
			if cell.x < 0 or cell.y < 0 or cell.x >= _map.width or cell.y >= _map.height:
				continue
			if cell == start_cell or cell == goal_cell:
				continue
			if astar.is_point_solid(cell):
				continue
			astar.set_point_solid(cell, true)
			blocked_changed.append(cell)

	# Units are soft obstacles: expensive, but a chokepoint can still be used.
	var changed: Array = []
	for cell in avoid_cells:
		if cell.x < 0 or cell.y < 0 or cell.x >= _map.width or cell.y >= _map.height:
			continue
		if astar.is_point_solid(cell):
			continue
		astar.set_point_weight_scale(cell, _base_weight(cell) * 10.0)
		changed.append(cell)

	var cells: Array = astar.get_id_path(start_cell, goal_cell)

	for cell in blocked_changed:
		astar.set_point_solid(cell, false)

	# If buildings fully closed the only route, retry without hard blocking.
	if cells.is_empty() and not blocked_changed.is_empty():
		cells = astar.get_id_path(start_cell, goal_cell)

	for cell in changed:
		astar.set_point_weight_scale(cell, _base_weight(cell))

	if cells.is_empty():
		return PackedVector2Array()

	# Do not smooth the path across occupied cells; otherwise a "straight"
	# shortcut can run through a building or another unit.
	var blocked_lookup: Dictionary = {}
	for cell in avoid_cells:
		blocked_lookup[cell] = true
	if domain != "air":
		for cell in blocking_cells:
			blocked_lookup[cell] = true
	blocked_lookup.erase(start_cell)
	blocked_lookup.erase(goal_cell)

	cells = _smooth_cells(cells, blocked_lookup, domain)

	var points := PackedVector2Array()
	for i in range(1, cells.size()):
		points.append(_map.cell_to_world_center(cells[i]))
	return points


func _clamp_cell(cell: Vector2i) -> Vector2i:
	return Vector2i(
		clampi(cell.x, 0, _map.width - 1),
		clampi(cell.y, 0, _map.height - 1)
	)


func _nearest_walkable(astar: AStarGrid2D, origin: Vector2i, max_radius: int) -> Vector2i:
	if not astar.is_point_solid(origin):
		return origin

	for radius in range(1, max_radius + 1):
		var best := Vector2i(-1, -1)
		var best_distance := INF
		for oy in range(-radius, radius + 1):
			for ox in range(-radius, radius + 1):
				if absi(ox) != radius and absi(oy) != radius:
					continue
				var cell := origin + Vector2i(ox, oy)
				if cell.x < 0 or cell.y < 0 or cell.x >= _map.width or cell.y >= _map.height:
					continue
				if astar.is_point_solid(cell):
					continue
				var distance := Vector2(ox, oy).length_squared()
				if distance < best_distance:
					best_distance = distance
					best = cell
		if best.x >= 0:
			return best

	return Vector2i(-1, -1)


func _smooth_cells(cells: Array, blocked: Dictionary = {}, domain: String = "land") -> Array:
	if cells.size() <= 2:
		return cells

	var result: Array = [cells[0]]
	var anchor := 0

	for i in range(2, cells.size()):
		if not _line_walkable(cells[anchor], cells[i], blocked, domain):
			result.append(cells[i - 1])
			anchor = i - 1

	result.append(cells[cells.size() - 1])
	return result


func _line_walkable(
	a: Vector2i,
	b: Vector2i,
	blocked: Dictionary = {},
	domain: String = "land"
) -> bool:
	var steps := maxi(absi(b.x - a.x), absi(b.y - a.y)) * 4
	steps = maxi(steps, 1)

	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var cell := Vector2i(
			roundi(lerpf(a.x, b.x, t)),
			roundi(lerpf(a.y, b.y, t))
		)
		if blocked.has(cell):
			return false
		if not _map.is_walkable_for_domain(cell.x, cell.y, domain):
			return false
	return true