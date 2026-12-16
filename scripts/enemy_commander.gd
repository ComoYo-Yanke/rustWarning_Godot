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

func _is_builder_type(unit_id: String) -> bool:
	if unit_id == "builder" or unit_id == "builderM":
		return true
	return bool(UnitDB.get_data(unit_id).get("isBuilder", false))


func _building_role(building_id: String) -> String:
	var data := UnitDB.get_data(building_id)
	if data.is_empty() or not bool(data.get("isBuilding", false)):
		return ""
	var lower := building_id.to_lower()
	var generated = data.get("generation_resources", {})
	var generates: bool = (
		(generated is Dictionary and not (generated as Dictionary).is_empty())
		or bool(data.get("canGenerateCredits", false))
		or bool(data.get("can_generate_credits", false))
	)
	if generates or lower == "extractor" or lower.contains("bank") \
		or lower.contains("materials") or lower.contains("fuel") or lower.contains("oil"):
		return "economy"
	if not UnitDB.get_production_options(building_id).is_empty():
		return "factory"
	if bool(data.get("canAttack", false)):
		return "defense"
	return ""


func _available_building_ids(builder: Node) -> Array:
	var result: Array = []
	if builder == null or not is_instance_valid(builder):
		return result
	var builder_id := str(builder.get("unit_id"))
	for entry in UnitDB.get_build_entries(builder_id):
		var building_id := str(entry.get("id", ""))
		if building_id.is_empty() or result.has(building_id):
			continue
		if not UnitDB.has_unit(building_id):
			continue
		var eval := UnitDB.evaluate_build_entry(entry, builder)
		if not bool(eval.get("usable", false)):
			continue
		if _building_role(building_id).is_empty():
			continue
		result.append(building_id)
	return result


func _count_friendly_role(role: String) -> int:
	var total := 0
	for unit in _friendly_entities():
		if not bool(unit.get("is_building")):
			continue
		if _building_role(str(unit.get("unit_id"))) == role:
			total += 1
	return total


func _count_friendly_building_id(building_id: String) -> int:
	var total := 0
	for unit in _friendly_entities():
		if bool(unit.get("is_building")) and str(unit.get("unit_id")) == building_id:
			total += 1
	return total


func _desired_buildings(builder: Node) -> Array:
	var candidates := _available_building_ids(builder)
	if candidates.is_empty():
		return []
	var economy: Array = []
	var factories: Array = []
	var defenses: Array = []
	for building_id in candidates:
		match _building_role(str(building_id)):
			"economy":
				economy.append(building_id)
			"factory":
				factories.append(building_id)
			"defense":
				defenses.append(building_id)
	economy.sort_custom(func(a, b):
		var ca := _count_friendly_building_id(str(a))
		var cb := _count_friendly_building_id(str(b))
		if ca != cb:
			return ca < cb
		return UnitDB.get_price(str(a)) < UnitDB.get_price(str(b))
	)
	factories.sort_custom(func(a, b):
		var ca := _count_friendly_building_id(str(a))
		var cb := _count_friendly_building_id(str(b))
		if ca != cb:
			return ca < cb
		return UnitDB.get_price(str(a)) < UnitDB.get_price(str(b))
	)
	defenses.sort_custom(func(a, b):
		var ca := _count_friendly_building_id(str(a))
		var cb := _count_friendly_building_id(str(b))
		if ca != cb:
			return ca < cb
		return UnitDB.get_price(str(a)) < UnitDB.get_price(str(b))
	)

	var desired: Array = []
	var economy_count := _count_friendly_role("economy")
	var factory_count := _count_friendly_role("factory")
	var defense_count := _count_friendly_role("defense")
	var factory_goal := maxi(arsenal_target, 2)
	# Variety: with multiple factory types available, build different ones first.
	var factory_goal_with_variety := maxi(factory_goal, mini(factories.size() + 1, 3))
	var defense_goal := 1 if attack_threshold >= 8 else 2

	if economy_count < maxi(collector_target, 1) and not economy.is_empty():
		desired.append(economy[0])
	if factory_count < factory_goal_with_variety and not factories.is_empty():
		desired.append(factories[0])
	if defense_count < defense_goal and not defenses.is_empty():
		desired.append(defenses[0])
	# Extra economy when rich, then more factories/defense up to targets.
	if economy_count < collector_target and not economy.is_empty():
		desired.append(economy[0])
	if factory_count < factory_goal and not factories.is_empty():
		desired.append(factories[0])
	if defense_count < defense_goal + 1 and not defenses.is_empty():
		desired.append(defenses[0])
	var unique: Array = []
	for building_id in desired:
		if not unique.has(building_id):
			unique.append(building_id)
	return unique


func _manage_construction() -> void:
	var builder = _find_idle_builder()
	if builder == null:
		return
	var desired := _desired_buildings(builder)
	for building_id in desired:
		var building_id_text := str(building_id)
		var price := UnitDB.get_price(building_id_text)
		if _credits < float(price):
			continue
		if _start_site(building_id_text, builder):
			return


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
	var builders := _builders()
	if builders.is_empty():
		return 0
	var builder = builders[0]
	var desired := _desired_buildings(builder)
	for building_id in desired:
		var price := UnitDB.get_price(str(building_id))
		if price > 0:
			return price
	return 0


# --- production -------------------------------------------------------------

func _pending_units(unit_id: String) -> int:
	var total := 0
	for building in _production_buildings(true):
		if building.has_method("get_queued_count"):
			total += int(building.call("get_queued_count", unit_id))
		elif str(building.get("production_unit_id")) == unit_id:
			total += int(building.get_production_queue_size())
	return total


func _friendly_unit_count(unit_id: String) -> int:
	var total := 0
	for unit in _friendly_entities():
		if str(unit.get("unit_id")) == unit_id:
			total += 1
	return total


func _player_domain_counts() -> Dictionary:
	var counts := {"air": 0, "water": 0, "land": 0}
	for unit in get_tree().get_nodes_in_group("units"):
		if not is_instance_valid(unit) or not unit.has_method("is_alive") or not unit.is_alive():
			continue
		if int(unit.get("team")) != 0:
			continue
		var domain := str(unit.get("movement_domain"))
		if domain.is_empty():
			var tag = unit.get("unit_tag")
			if tag != null and int(tag) == 1:
				domain = "air"
			elif tag != null and int(tag) == 2:
				domain = "water"
			else:
				domain = "land"
		counts[domain] = int(counts.get(domain, 0)) + 1
	return counts


func _choose_production_option(building: Node, options: Array, reserve: int) -> String:
	var best_id := ""
	var best_score := -INF
	var player_counts := _player_domain_counts()
	for option in options:
		var option_id := str(option)
		if not UnitDB.has_unit(option_id):
			continue
		if _is_builder_type(option_id):
			continue
		var price := UnitDB.get_price(option_id)
		if _credits < float(price + reserve):
			continue
		var data := UnitDB.get_data(option_id)
		var existing := _friendly_unit_count(option_id) + _pending_units(option_id)
		var score := 80.0 - float(existing) * 18.0
		if existing == 0:
			score += 25.0
		score -= float(price) * 0.01
		var can_air := bool(data.get("can_attack_air", false))
		var can_water := bool(data.get("can_attack_water", false))
		var can_land := bool(data.get("can_attack_land", true))
		for state in UnitDB.get_turrets(option_id):
			if bool(state.get("can_shoot", true)):
				can_air = can_air or bool(state.get("attack_air", false))
				can_water = can_water or bool(state.get("attack_water", false))
				can_land = can_land or bool(state.get("attack_land", false))
		if int(player_counts.get("air", 0)) > 0 and can_air:
			score += 22.0
		if int(player_counts.get("water", 0)) > 0 and can_water:
			score += 18.0
		if int(player_counts.get("land", 0)) > 0 and can_land:
			score += 4.0
		# Avoid stacking the same unit type in one building's queue.
		if building.has_method("get_queued_count"):
			var same_queued := int(building.call("get_queued_count", option_id))
			score -= float(same_queued) * 30.0
		if score > best_score:
			best_score = score
			best_id = option_id
	return best_id


func _manage_production() -> void:
	var builder_count := _builders().size()
	# Count pending builders of any builder type.
	for unit_id_candidate in UnitDB.get_unit_ids():
		if _is_builder_type(str(unit_id_candidate)):
			builder_count += _pending_units(str(unit_id_candidate))
	var reserve := _construction_reserve()

	for building in _production_buildings(true):
		var building_id := str(building.get("unit_id"))
		var options: Array = []
		var unit_options = building.get("production_options")
		if unit_options is Array and not unit_options.is_empty():
			options = unit_options
		else:
			options = UnitDB.get_production_options(building_id)
		if options.is_empty():
			continue
		var queued: int = int(building.get_production_queue_size())
		if queued >= 4:
			continue

		var produced := false
		for option in options:
			var option_id := str(option)
			if not UnitDB.has_unit(option_id) or not _is_builder_type(option_id):
				continue
			var builder_price := UnitDB.get_price(option_id)
			if builder_count < builder_target and queued < 2 \
				and _credits >= float(builder_price):
				if _spend(builder_price):
					building.enqueue_production(option_id)
					builder_count += 1
					produced = true
				break
		if produced:
			continue

		var choice := _choose_production_option(building, options, reserve)
		if not choice.is_empty():
			var price := UnitDB.get_price(choice)
			if _spend(price):
				building.enqueue_production(choice)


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
