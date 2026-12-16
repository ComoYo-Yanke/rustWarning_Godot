extends Node

## Strategic enemy commander.
##
## Handles the enemy economy, construction, unit production and attack waves.
## Individual units still use unit.gd's combat state machine plus enemy_ai.gd;
## this node decides what the enemy should build, produce and attack.

const MapDataScript := preload("res://scripts/map_data.gd")

@export var starting_credits := 600.0
@export var income_multiplier := 1.0
@export var decision_interval := 1.0
@export var builder_target := 2
@export var collector_target := 2
@export var arsenal_target := 2
@export var attack_threshold := 5
@export var defense_radius := 620.0
@export var engagement_radius := 340.0

var game_map: Node
var _map: MapDataScript
var _team := 1
var _credits := 0.0
var _income_timer := 0.0
var _think_timer := 0.0
var _rally_point := Vector2.ZERO
var _wave_active := false


func setup(map_node: Node, difficulty: String = "normal") -> void:
	game_map = map_node
	_map = game_map.map
	var config: Dictionary = GameState.get_difficulty_config(difficulty)
	starting_credits = float(config.get("starting_credits", starting_credits))
	income_multiplier = float(config.get("income_multiplier", income_multiplier))
	decision_interval = float(config.get("decision_interval", decision_interval))
	builder_target = int(config.get("builder_target", builder_target))
	collector_target = int(config.get("collector_target", collector_target))
	arsenal_target = int(config.get("arsenal_target", arsenal_target))
	attack_threshold = int(config.get("attack_threshold", attack_threshold))
	_credits = starting_credits
	_rally_point = _find_rally_point()
	_update_rallies()

	# Initial defenders gather at the rally point instead of standing scattered.
	for unit in _combat_units():
		if not unit.has_attack_order():
			unit.move_to(_rally_point)


func _process(delta: float) -> void:
	if game_map == null or bool(game_map.get("_game_over")):
		return

	_income_timer += delta
	while _income_timer >= 1.0:
		_income_timer -= 1.0
		_credits += _income_per_second()

	_think_timer += delta
	if _think_timer >= decision_interval:
		_think_timer = 0.0
		_think()


func _think() -> void:
	_update_rallies()
	_reassign_builders()
	_manage_construction()
	_manage_production()
	if not _manage_defense():
		_manage_attack()


# --- economy ----------------------------------------------------------------

func _income_per_second() -> float:
	var total := 0.0
	for unit in _friendly_entities():
		if not bool(unit.get("is_building")) or not bool(unit.get("is_constructed")):
			continue
		var interval := float(unit.get("generation_interval"))
		if interval <= 0.0:
			interval = 1.0
		var generated = unit.get("generation_resources")
		if generated is Dictionary and generated.has("credits"):
			total += float(generated["credits"]) / interval
		elif bool(unit.get("can_generate_credits")):
			total += float(unit.get("generation_credits")) / interval
	return total * income_multiplier


func _spend(amount: int) -> bool:
	if _credits < float(amount):
		return false
	_credits -= float(amount)
	return true


# --- building ---------------------------------------------------------------

func _manage_construction() -> void:
	var builder = _find_idle_builder()
	if builder == null:
		return

	var built_collectors := _count_buildings("extractor", true)
	var collector_sites := _count_buildings("extractor", false)
	if built_collectors + collector_sites < collector_target and collector_sites == 0:
		var collector_price := UnitDB.get_price("extractor")
		if _credits >= float(collector_price) and _start_site("extractor", builder):
			return

	var built_arsenals := _count_buildings("landFactory", true)
	var arsenal_sites := _count_buildings("landFactory", false)
	if built_arsenals + arsenal_sites < arsenal_target and arsenal_sites == 0:
		var arsenal_price := UnitDB.get_price("landFactory")
		if _credits >= float(arsenal_price):
			_start_site("landFactory", builder)


func _start_site(building_id: String, builder: Node) -> bool:
	var cell := _find_build_cell(building_id)
	if cell.x < 0:
		return false
	if not _spend(UnitDB.get_price(building_id)):
		return false

	var site = game_map.create_enemy_construction_site(building_id, cell)
	if site == null:
		_credits += float(UnitDB.get_price(building_id))
		return false

	builder.begin_build(site)
	return true


func _reassign_builders() -> void:
	var builders := _builders()
	for building in _friendly_entities():
		if not bool(building.get("is_building")):
			continue
		if bool(building.get("is_constructed")):
			continue

		var assigned := false
		for builder in builders:
			if builder.get_current_build_target() == building:
				assigned = true
				break
		if assigned:
			continue

		var idle = _find_idle_builder()
		if idle != null:
			idle.begin_build(building)


func _find_build_cell(building_id: String) -> Vector2i:
	var base = _find_base()
	if base == null:
		return Vector2i(-1, -1)

	var base_cell := _map.world_to_cell(base.global_position)
	for radius in range(3, 13):
		for oy in range(-radius, radius + 1):
			for ox in range(-radius, radius + 1):
				if maxi(absi(ox), absi(oy)) != radius:
					continue
				var cell: Vector2i = base_cell + Vector2i(ox, oy)
				if not _map.in_bounds(cell.x, cell.y):
					continue
				if game_map != null and game_map.has_method("is_building_site_valid"):
					if not bool(game_map.call("is_building_site_valid", building_id, cell)):
						continue
				else:
					if not _map.is_buildable(cell.x, cell.y):
						continue
					if _cell_occupied(cell):
						continue
				return cell
	return Vector2i(-1, -1)


func _construction_reserve() -> int:
	var built_collectors := _count_buildings("extractor", true)
	if built_collectors + _count_buildings("extractor", false) < collector_target \
		and _count_buildings("extractor", false) == 0:
		return UnitDB.get_price("extractor")

	var built_arsenals := _count_buildings("landFactory", true)
	if built_arsenals + _count_buildings("landFactory", false) < arsenal_target \
		and _count_buildings("landFactory", false) == 0:
		return UnitDB.get_price("landFactory")

	return 0


# --- production -------------------------------------------------------------

func _manage_production() -> void:
	var builder_count := _builders().size() + _pending_units("builder")
	var reserve := _construction_reserve()

	for building in _production_buildings(true):
		var unit_id := str(building.get("production_unit_id"))
		if unit_id.is_empty():
			continue
		var price := UnitDB.get_price(unit_id)
		var queued: int = int(building.get_production_queue_size())

		if unit_id == "builder":
			if builder_count < builder_target and queued < 2 and _credits >= float(price):
				if _spend(price):
					building.enqueue_production(unit_id)
					builder_count += 1
			continue

		# Combat units: keep enough money for the next planned structure.
		if queued < 4 and _credits >= float(price + reserve):
			if _spend(price):
				building.enqueue_production(unit_id)


func _pending_units(unit_id: String) -> int:
	var total := 0
	for building in _production_buildings(true):
		if str(building.get("production_unit_id")) != unit_id:
			continue
		total += int(building.get_production_queue_size())
	return total


# --- army -------------------------------------------------------------------

func _manage_defense() -> bool:
	var base = _find_base()
	if base == null:
		return false

	var intruder = _nearest_player_entity(base.global_position, defense_radius)
	if intruder == null:
		return false

	for unit in _combat_units():
		if not unit.has_attack_order():
			unit.attack_target(intruder)
	return true


func _manage_attack() -> void:
	var army := _combat_units()
	if not _wave_active and army.size() >= attack_threshold:
		_wave_active = true
	if not _wave_active:
		return
	if army.size() < 2:
		_wave_active = false
		return

	var strategic_target = _pick_player_target()
	if strategic_target == null:
		_wave_active = false
		return

	for unit in army:
		var threat = _nearest_player_entity(unit.global_position, engagement_radius)
		var current = unit.get_attack_target()

		if threat != null:
			# Prefer a nearby unit over a building order, but do not constantly
			# retarget between two units that are already engaged.
			var current_is_building := (
				current != null and is_instance_valid(current) and bool(current.get("is_building"))
			)
			if current != threat and (current == null or current_is_building):
				unit.attack_target(threat)
		elif not unit.has_attack_order():
			unit.attack_target(strategic_target)


func _pick_player_target() -> Node:
	var player_base: Node = null
	var production: Array = []
	var all: Array = []

	for unit in get_tree().get_nodes_in_group("units"):
		if not is_instance_valid(unit) or not unit.has_method("is_alive") or not unit.is_alive():
			continue
		if int(unit.get("team")) != 0:
			continue
		all.append(unit)
		if bool(unit.get("is_building")) and bool(unit.get("can_produce_units")):
			production.append(unit)
			if str(unit.get("unit_id")) == "commandCenter":
				player_base = unit

	if player_base != null:
		return player_base

	var pool: Array = production if not production.is_empty() else all
	if pool.is_empty():
		return null

	var anchor := _rally_point
	var best: Node = null
	var best_distance := INF
	for unit in pool:
		var distance: float = unit.global_position.distance_to(anchor)
		if distance < best_distance:
			best_distance = distance
			best = unit
	return best


func _nearest_player_entity(point: Vector2, radius: float) -> Node:
	var best: Node = null
	var best_distance := radius
	for unit in get_tree().get_nodes_in_group("units"):
		if not is_instance_valid(unit) or not unit.has_method("is_alive") or not unit.is_alive():
			continue
		if int(unit.get("team")) == _team:
			continue
		var distance: float = unit.global_position.distance_to(point)
		if distance <= best_distance:
			best_distance = distance
			best = unit
	return best


# --- queries ----------------------------------------------------------------

func _friendly_entities() -> Array:
	var result: Array = []
	for unit in get_tree().get_nodes_in_group("units"):
		if not is_instance_valid(unit) or not unit.has_method("is_alive") or not unit.is_alive():
			continue
		if int(unit.get("team")) == _team:
			result.append(unit)
	return result


func _combat_units() -> Array:
	var result: Array = []
	for unit in _friendly_entities():
		if bool(unit.get("is_building")):
			continue
		if bool(unit.get("can_attack")):
			result.append(unit)
	return result


func _builders() -> Array:
	var result: Array = []
	for unit in _friendly_entities():
		if bool(unit.get("is_builder")):
			result.append(unit)
	return result


func _find_idle_builder() -> Node:
	for builder in _builders():
		if not builder.has_active_build_order():
			return builder
	return null


func _production_buildings(constructed_only: bool) -> Array:
	var result: Array = []
	for unit in _friendly_entities():
		if not bool(unit.get("is_building")) or not bool(unit.get("can_produce_units")):
			continue
		if constructed_only and not bool(unit.get("is_constructed")):
			continue
		result.append(unit)
	return result


func _find_base() -> Node:
	for unit in _friendly_entities():
		if not bool(unit.get("is_building")):
			continue
		if str(unit.get("unit_id")) == "commandCenter":
			return unit
	# Fall back to any production building if the base is gone.
	var producers := _production_buildings(true)
	return producers[0] if not producers.is_empty() else null


func _count_buildings(unit_id: String, constructed: bool) -> int:
	var total := 0
	for unit in _friendly_entities():
		if not bool(unit.get("is_building")):
			continue
		if str(unit.get("unit_id")) != unit_id:
			continue
		if bool(unit.get("is_constructed")) == constructed:
			total += 1
	return total


func _cell_occupied(cell: Vector2i) -> bool:
	for unit in get_tree().get_nodes_in_group("units"):
		if not is_instance_valid(unit):
			continue
		if _map.world_to_cell(unit.global_position) == cell:
			return true
	return false


func _find_rally_point() -> Vector2:
	var base = _find_base()
	if base == null:
		return _map.cell_to_world_center(Vector2i(_map.width / 2, _map.height / 2))

	var base_cell := _map.world_to_cell(base.global_position)
	for radius in range(2, 7):
		for oy in range(-radius, radius + 1):
			for ox in range(-radius, radius + 1):
				if maxi(absi(ox), absi(oy)) != radius:
					continue
				var cell: Vector2i = base_cell + Vector2i(ox, oy)
				if not _map.in_bounds(cell.x, cell.y):
					continue
				if not _map.is_walkable(cell.x, cell.y):
					continue
				if _cell_occupied(cell):
					continue
				return _map.cell_to_world_center(cell)
	return base.global_position


func _update_rallies() -> void:
	for building in _production_buildings(false):
		if not bool(building.get("has_rally")):
			building.set_rally(_rally_point)
		elif building.get("rally_point").distance_to(_rally_point) > 1.0:
			building.set_rally(_rally_point)
