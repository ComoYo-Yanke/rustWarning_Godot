extends Node2D

## RTS game scene: terrain, camera, economy, buildings, units and combat.
## All screen UI lives in the instanced HUD.tscn.

const MapDataScript := preload("res://scripts/map_data.gd")
const TerrainRendererScript := preload("res://scripts/terrain_renderer.gd")
const GridOverlayScript := preload("res://scripts/grid_overlay.gd")
const CameraControllerScript := preload("res://scripts/camera_controller.gd")
const HudScript := preload("res://scripts/hud.gd")
const UnitScript := preload("res://scripts/unit.gd")
const EnemyAIScript := preload("res://scripts/enemy_ai.gd")
const EnemyCommanderScript := preload("res://scripts/enemy_commander.gd")
const PathfinderScript := preload("res://scripts/pathfinder.gd")
const TerrainEdgesScript := preload("res://scripts/terrain_edges.gd")
const PlacementFootprintScript := preload("res://scripts/placement_footprint.gd")

const PLAYER_BASE_CELL := Vector2i(8, 18)
const PLAYER_FOCUS_CELL := Vector2i(11, 18)
const PLAYER_BUILDER_CELL := Vector2i(11, 18)
const PLAYER_TANK_CELLS := [Vector2i(10, 17), Vector2i(10, 19)]
## Spawns one INI test unit near the base so data loading is visible in game.
const PLAYER_TEST_TANK_CELL := Vector2i(12, 16)

const ENEMY_BASE_CELL := Vector2i(54, 18)
const ENEMY_ARSENAL_CELL := Vector2i(57, 18)
const ENEMY_TANK_CELLS := [Vector2i(52, 17), Vector2i(52, 19), Vector2i(51, 18)]

@onready var terrain: TerrainRendererScript = %Terrain
@onready var terrain_edges: TerrainEdgesScript = %TerrainEdges
@onready var grid: GridOverlayScript = %Grid
@onready var camera: CameraControllerScript = %Camera
@onready var hud: HudScript = %HUD
@onready var units_root: Node2D = %Units
@onready var placement_preview: Node2D = %PlacementPreview
@onready var placement_ghost: Sprite2D = %Ghost
@onready var placement_ghost_top: Sprite2D = %GhostTop
@onready var placement_footprint: PlacementFootprintScript = %PlacementFootprint

var map: MapDataScript
var _world_bounds := Rect2()
var _pathfinder: PathfinderScript
var _selected_units: Array = []

var _selecting := false
var _select_start := Vector2.ZERO
var _select_current := Vector2.ZERO

var _placing_building_id := ""
var _placing_builders: Array = []
var _placing_price := 0
var _placing_cost: Dictionary = {}
var _placement_dragging := false
var _placement_drag_placed_any := false
var _placement_drag_last_world := Vector2.ZERO
var _placement_drag_last_cell := Vector2i(-9999, -9999)
var _placement_planned_count := 0
var _game_over := false

var _last_click_time := 0
var _last_click_unit: Node = null
var _enemy_commander: Node = null


func _ready() -> void:
	GameState.reset_resources(float(GameState.starting_credits))

	map = MapDataScript.create_demo()
	terrain.build(map)
	terrain_edges.setup(map)

	_pathfinder = PathfinderScript.new()
	_pathfinder.build(map)

	var world_size := Vector2(map.width, map.height) * MapDataScript.TILE_SIZE
	_world_bounds = Rect2(Vector2.ZERO, world_size)

	camera.set_map_bounds(_world_bounds)
	camera.focus_on(map.cell_to_world_center(PLAYER_FOCUS_CELL))
	camera.right_click_world.connect(_on_right_click_world)

	grid.grid_size = world_size
	grid.cell_size = float(MapDataScript.TILE_SIZE)
	grid.queue_redraw()

	hud.setup_minimap(_world_bounds, map, camera)
	hud.set_status("等待指令")
	hud.back_pressed.connect(_back_to_lobby)
	hud.build_requested.connect(_on_build_requested)
	hud.produce_requested.connect(_on_produce_requested)
	hud.action_requested.connect(_on_action_requested)
	hud.selection_type_requested.connect(_on_selection_type_requested)

	_spawn_economy()

	_enemy_commander = EnemyCommanderScript.new()
	add_child(_enemy_commander)
	_enemy_commander.setup(self, GameState.difficulty_id)


func _process(_delta: float) -> void:
	if _placement_dragging and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_end_placement_drag(get_viewport().get_mouse_position())
	if _selecting and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_finish_selection(get_viewport().get_mouse_position())

	if not _placing_building_id.is_empty():
		_update_placement_preview(get_viewport().get_mouse_position())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if not _placing_building_id.is_empty():
			_cancel_placement()
		else:
			_back_to_lobby()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if get_viewport().gui_get_hovered_control() != null:
				return
			if not _placing_building_id.is_empty():
				_begin_placement_drag(event.position)
				get_viewport().set_input_as_handled()
				return
			_begin_selection(event.position)
		else:
			if _placement_dragging:
				_end_placement_drag(event.position)
				get_viewport().set_input_as_handled()
				return
			if _selecting:
				_finish_selection(event.position)
	elif event is InputEventMouseMotion:
		if _placement_dragging:
			_update_placement_drag(event.position)
			get_viewport().set_input_as_handled()
		elif _selecting:
			_select_current = event.position
			hud.show_selection_rect(_screen_selection_rect())


# --- economy / world entities ------------------------------------------------

func _spawn_economy() -> void:
	_spawn_building("commandCenter", PLAYER_BASE_CELL, 0, true)
	_spawn_unit_by_id("builder", PLAYER_BUILDER_CELL, 0, true)
	for cell in PLAYER_TANK_CELLS:
		_spawn_unit_by_id("tank", cell, 0, true)
	if UnitDB.has_unit("test_tank"):
		_spawn_unit_by_id("test_tank", PLAYER_TEST_TANK_CELL, 0, true)

	_spawn_building("commandCenter", ENEMY_BASE_CELL, 1, false)
	_spawn_building("landFactory", ENEMY_ARSENAL_CELL, 1, false)
	for cell in ENEMY_TANK_CELLS:
		_spawn_unit_by_id("tank", cell, 1, false)


func _spawn_building(unit_id: String, cell: Vector2i, team: int, controlled: bool) -> Node:
	var building = UnitDB.create_unit_node(unit_id)
	if building == null:
		return null

	building.set("unit_id", unit_id)
	building.set("team", team)
	building.set("player_controlled", controlled)
	units_root.add_child(building)
	building.global_position = map.cell_to_world_center(cell)
	if team != 0:
		building.modulate = Color(1.0, 0.55, 0.55, 1.0)
	_configure_world_entity(building)
	_push_units_out_of_building(building)
	return building


func _spawn_unit_by_id(unit_id: String, cell: Vector2i, team: int, controlled: bool) -> Node:
	var unit = UnitDB.create_unit_node(unit_id)
	if unit == null:
		return null

	unit.set("unit_id", unit_id)
	unit.set("team", team)
	unit.set("player_controlled", controlled)
	if not controlled:
		unit.set("ai_enabled", true)

	units_root.add_child(unit)
	unit.global_position = map.cell_to_world_center(cell)
	if not controlled:
		unit.modulate = Color(1.0, 0.55, 0.55, 1.0)
	_configure_world_entity(unit)

	if not controlled:
		var ai: Node = EnemyAIScript.new()
		unit.add_child(ai)

	return unit


## Creates an unbuilt enemy construction site for the AI commander.
func create_enemy_construction_site(building_id: String, cell: Vector2i) -> Node:
	var building = _spawn_building(building_id, cell, 1, false)
	if building == null:
		return null
	building.is_constructed = false
	building.construction_paid = true
	building.construction_progress = 0.0
	building.set_construction_alpha(0.22)
	if building.has_method("refresh_resource_borrow"):
		building.refresh_resource_borrow()
	return building


func _configure_world_entity(entity) -> void:
	entity.set_map_bounds(_world_bounds)
	entity.set_map_data(map)
	entity.set_pathfinder(_pathfinder)
	if entity.has_signal("died"):
		entity.died.connect(_on_unit_died)
	if entity.has_signal("production_completed"):
		entity.production_completed.connect(_on_production_completed)
	if entity.has_signal("construction_finished"):
		entity.construction_finished.connect(_on_construction_finished)
	if entity.has_signal("conversion_completed"):
		entity.conversion_completed.connect(_on_conversion_completed)


func _on_build_requested(building_id: String) -> void:
	if _game_over:
		return

	var builders := _get_selected_builders()
	if builders.is_empty():
		hud.set_status("请选择建造者")
		return

	var price := UnitDB.get_price(building_id)
	var cost := UnitDB.get_cost_resources(building_id)
	if not GameState.can_afford_resources(cost):
		hud.set_status("资源不足")
		return

	_placing_building_id = building_id
	_placing_builders = builders
	_placing_price = price
	_placing_cost = cost
	_placement_dragging = false
	_placement_drag_placed_any = false
	_placement_planned_count = 0
	_prepare_placement_preview(building_id)
	_update_placement_preview(get_viewport().get_mouse_position())
	hud.set_status("放置 %s：左键/拖拽连续，Shift 保持模式，右键结束" % [
		UnitDB.get_display_name(building_id)
	])


func _begin_placement_drag(screen_position: Vector2) -> void:
	_placement_dragging = true
	_placement_drag_placed_any = false
	_placement_drag_last_world = _screen_to_world(screen_position)
	_placement_drag_last_cell = map.world_to_cell(_placement_drag_last_world)

	if _place_building_at_world(_placement_drag_last_world, false):
		_placement_drag_placed_any = true


func _update_placement_drag(screen_position: Vector2) -> void:
	if not _placement_dragging:
		return

	var world_position := _screen_to_world(screen_position)
	var cell := map.world_to_cell(world_position)

	if get_viewport().gui_get_hovered_control() != null:
		# Skip UI, but keep the last point in sync so coming back to the map
		# does not paint a line across the skipped cells.
		_placement_drag_last_world = world_position
		_placement_drag_last_cell = cell
		return

	if cell == _placement_drag_last_cell:
		return

	var from := _placement_drag_last_world
	var distance := from.distance_to(world_position)
	var steps := maxi(1, int(ceil(distance / (MapDataScript.TILE_SIZE * 0.5))))
	for i in range(1, steps + 1):
		var sample := from.lerp(world_position, float(i) / float(steps))
		if _place_building_at_world(sample, true):
			_placement_drag_placed_any = true

	_placement_drag_last_world = world_position
	_placement_drag_last_cell = cell


func _end_placement_drag(screen_position: Vector2) -> void:
	if _placement_dragging:
		_update_placement_drag(screen_position)
	_placement_dragging = false

	if not Input.is_key_pressed(KEY_SHIFT) and _placement_drag_placed_any:
		_finish_placement_mode()


## Attempts to place one pre-build at a world position. Every successful
## placement is added to all selected builders' construction queues.
func _place_building_at_world(world_position: Vector2, quiet: bool) -> bool:
	if _placing_building_id.is_empty():
		return false

	var builders := _living_valid_builders(_placing_builders)
	if builders.is_empty():
		_cancel_placement()
		return false

	var cell := map.world_to_cell(world_position)
	var check := _check_building_placement(_placing_building_id, cell, builders, true)
	if not bool(check.get("ok", false)):
		if not quiet:
			hud.set_status(str(check.get("reason", "无法在此建造")))
		return false

	var building_id := _placing_building_id
	var building = _spawn_building(building_id, cell, 0, true)
	if building == null:
		if not quiet:
			hud.set_status("建造失败")
		return false

	building.is_constructed = false
	building.construction_paid = false
	building.construction_progress = 0.0
	building.set_construction_alpha(0.22)
	if building.has_method("refresh_resource_borrow"):
		building.refresh_resource_borrow()
	for builder in builders:
		builder.enqueue_build(building)

	_placement_planned_count += 1
	hud.set_status("已安排建造 %s ×%d" % [
		UnitDB.get_display_name(building_id), _placement_planned_count
	])
	return true


func _finish_placement_mode() -> void:
	_placing_building_id = ""
	_placing_cost.clear()
	_placing_price = 0
	_placing_builders.clear()
	_placement_dragging = false
	_placement_drag_placed_any = false
	_placement_drag_last_cell = Vector2i(-9999, -9999)
	placement_preview.visible = false
	_placement_planned_count = 0


func _cancel_placement() -> void:
	var planned := _placement_planned_count
	_finish_placement_mode()
	if planned > 0:
		hud.set_status("已结束放置（共安排 %d 个预建造）" % planned)
	else:
		hud.set_status("已取消建造")


func _get_selected_builders() -> Array:
	var result: Array = []
	for unit in _selected_units:
		if _is_living_builder(unit):
			result.append(unit)
	return result


func _is_living_builder(unit) -> bool:
	return (
		is_instance_valid(unit)
		and unit.has_method("is_alive")
		and bool(unit.call("is_alive"))
		and bool(unit.get("is_builder"))
		and bool(unit.get("can_build"))
	)


func _living_valid_builders(builders: Array) -> Array:
	var result: Array = []
	for builder in builders:
		if _is_living_builder(builder):
			result.append(builder)
	return result


func _has_builder_in_range(builders: Array, point: Vector2) -> bool:
	for builder in builders:
		if builder.global_position.distance_to(point) <= float(builder.get("build_range")):
			return true
	return false


func _prepare_placement_preview(building_id: String) -> void:
	var visual := UnitDB.get_preview_visual(building_id)
	if visual.is_empty():
		placement_preview.visible = false
		return

	placement_ghost.texture = visual.get("texture")
	placement_ghost.hframes = int(visual.get("hframes", 1))
	placement_ghost.frame = int(visual.get("frame", 0))
	placement_ghost.scale = visual.get("scale", Vector2.ONE)
	placement_ghost.offset = visual.get("offset", Vector2.ZERO)
	placement_ghost.position = Vector2.ZERO
	placement_ghost.visible = placement_ghost.texture != null

	var top_texture = visual.get("top_texture")
	if top_texture != null:
		placement_ghost_top.texture = top_texture
		placement_ghost_top.scale = visual.get("top_scale", Vector2.ONE)
		placement_ghost_top.offset = visual.get("top_offset", Vector2.ZERO)
		placement_ghost_top.position = Vector2.ZERO
		placement_ghost_top.visible = true
	else:
		placement_ghost_top.texture = null
		placement_ghost_top.visible = false

	placement_footprint.set_footprint_cells(
		UnitDB.get_data(building_id).get("display_footprint_cells", [0, 0, 0, 0])
	)


func _update_placement_preview(screen_position: Vector2) -> void:
	if _placing_building_id.is_empty():
		placement_preview.visible = false
		return
	if get_viewport().gui_get_hovered_control() != null:
		placement_preview.visible = false
		return
	if not get_viewport_rect().has_point(screen_position):
		placement_preview.visible = false
		return

	var builders := _living_valid_builders(_placing_builders)
	if builders.is_empty():
		placement_preview.visible = false
		return

	var world_position := _screen_to_world(screen_position)
	var cell := map.world_to_cell(world_position)
	if not map.in_bounds(cell.x, cell.y):
		placement_preview.visible = false
		return

	var cell_center := map.cell_to_world_center(cell)
	var check := _check_building_placement(_placing_building_id, cell, builders, true)
	var valid := bool(check.get("ok", false))

	placement_preview.position = cell_center
	placement_preview.visible = true
	var ghost_tint := (
		Color(0.82, 1.0, 0.88, 0.7) if valid
		else Color(1.0, 0.35, 0.3, 0.72)
	)
	placement_ghost.modulate = ghost_tint
	placement_ghost_top.modulate = ghost_tint
	placement_footprint.set_valid(valid)


func _on_produce_requested(unit_id: String, rounds: int) -> void:
	if _game_over:
		return

	rounds = clampi(rounds, 1, 5)
	var producers: Array = []
	for unit in _selected_units:
		if not is_instance_valid(unit) or not unit.is_alive():
			continue
		if not bool(unit.get("is_building")) or not bool(unit.get("can_produce_units")):
			continue
		if not bool(unit.get("is_constructed")):
			continue
		var options := UnitDB.get_production_options(str(unit.get("unit_id")))
		if not options.has(unit_id):
			continue
		producers.append(unit)

	if producers.is_empty():
		hud.set_status("请选择可生产 %s 的建筑" % UnitDB.get_display_name(unit_id))
		return

	var unit_cost := UnitDB.get_cost_resources(unit_id)
	var per_round_cost := GameState.scale_cost(unit_cost, float(producers.size()))
	if not GameState.can_afford_resources(per_round_cost):
		rounds = mini(rounds, GameState.affordable_rounds(per_round_cost, 5))
		if rounds <= 0:
			hud.set_status("资源不足")
			return
	var total_cost := GameState.scale_cost(per_round_cost, float(rounds))
	if not GameState.spend_resources(total_cost):
		hud.set_status("资源不足")
		return

	var queued := 0
	for producer in producers:
		for _round in rounds:
			if producer.enqueue_production(unit_id):
				queued += 1
			else:
				GameState.add_resources(unit_cost)

	if queued == 0:
		hud.set_status("无法开始生产")
		return
	if rounds > 1:
		hud.set_status("%s 已加入生产队列 ×%d（%d 个建筑）" % [
			UnitDB.get_display_name(unit_id), rounds, producers.size()
		])
	elif queued > 1:
		hud.set_status("%s 已加入 %d 个生产队列" % [UnitDB.get_display_name(unit_id), queued])
	else:
		hud.set_status("开始生产 %s" % UnitDB.get_display_name(unit_id))


func _on_action_requested(source_unit_id: String, action_key: String) -> void:
	if _game_over:
		return
	var action := UnitDB.get_action(source_unit_id, action_key)
	if action.is_empty():
		return
	var convert_to := str(action.get("convert_to", "")).strip_edges()
	if not convert_to.is_empty() and not UnitDB.has_unit(convert_to):
		hud.set_status("目标单位不存在")
		return

	var targets: Array = []
	for unit in _selected_units:
		if not is_instance_valid(unit) or not unit.is_alive():
			continue
		if str(unit.get("unit_id")) != source_unit_id:
			continue
		if bool(unit.get("is_building")) and not bool(unit.get("is_constructed")):
			continue
		if unit.has_method("is_converting") and unit.is_converting():
			continue
		targets.append(unit)
	if targets.is_empty():
		return

	var eval := UnitDB.evaluate_action(action, targets[0])
	if not bool(eval.get("usable", false)):
		var reason := str(eval.get("reason", "")).strip_edges()
		hud.set_status(reason if not reason.is_empty() else "无法执行该行动")
		return

	if bool(action.get("only_one_unit_at_a_time", false)):
		targets = [targets[0]]

	var cost_per = action.get("cost_resources", {})
	if not (cost_per is Dictionary):
		cost_per = {}
	var total_cost := GameState.scale_cost(cost_per, float(targets.size()))
	if not GameState.can_afford_resources(total_cost) or not GameState.spend_resources(total_cost):
		hud.set_status("资源不足")
		return

	var bonus := _collect_action_rewards(action)
	var has_convert := not convert_to.is_empty() and UnitDB.has_unit(convert_to)
	var duration := float(action.get("build_speed", 0.0))
	if has_convert and duration > 0.0:
		var started := 0
		for unit in targets:
			if unit.start_conversion(convert_to, duration, bonus):
				started += 1
		var failed_start := targets.size() - started
		if failed_start > 0:
			GameState.add_resources(GameState.scale_cost(cost_per, float(failed_start)))
		if started == 0:
			hud.set_status("无法执行该行动")
			return
		_update_selection_hud()
		hud.set_status("%s 开始升级为 %s（%.1fs）" % [
			UnitDB.get_display_name(source_unit_id),
			UnitDB.get_display_name(convert_to),
			duration
		])
		return

	if has_convert:
		var converted_units: Array = []
		for unit in targets:
			var converted = _convert_unit(unit, convert_to)
			if converted != null:
				_apply_action_rewards(converted, bonus)
				converted_units.append(converted)

		var failed := targets.size() - converted_units.size()
		if failed > 0:
			GameState.add_resources(GameState.scale_cost(cost_per, float(failed)))

		if converted_units.is_empty():
			hud.set_status("无法执行该行动")
			return

		_update_selection_hud()
		if converted_units.size() > 1:
			hud.set_status("%s ×%d → %s" % [
				UnitDB.get_display_name(source_unit_id), converted_units.size(),
				UnitDB.get_display_name(convert_to)
			])
		else:
			hud.set_status("%s → %s" % [
				UnitDB.get_display_name(source_unit_id), UnitDB.get_display_name(convert_to)
			])
		return

	# Non-conversion actions (addResources / addEnergy style effects).
	for unit in targets:
		_apply_action_rewards(unit, bonus)
	_update_selection_hud()
	var action_text := str(action.get("text", "行动"))
	if targets.size() > 1:
		hud.set_status("%s ×%d 执行 %s" % [
			UnitDB.get_display_name(source_unit_id), targets.size(), action_text
		])
	else:
		hud.set_status("%s 执行 %s" % [
			UnitDB.get_display_name(source_unit_id), action_text
		])


func _collect_action_rewards(action: Dictionary) -> Dictionary:
	var rewards: Dictionary = {}
	var add_res = action.get("add_resources", {})
	if add_res is Dictionary:
		for resource_id in add_res.keys():
			var key := str(resource_id).to_lower()
			if key.is_empty():
				continue
			rewards[key] = float(rewards.get(key, 0.0)) + float(add_res[resource_id])
	var add_energy := float(action.get("add_energy", 0.0))
	if not is_zero_approx(add_energy):
		rewards["energy"] = float(rewards.get("energy", 0.0)) + add_energy
	return rewards


func _apply_action_rewards(unit, rewards: Dictionary) -> void:
	if rewards.is_empty() or not is_instance_valid(unit):
		return
	var global_rewards: Dictionary = {}
	for resource_id in rewards.keys():
		var key := str(resource_id).to_lower()
		var amount := float(rewards[resource_id])
		if is_zero_approx(amount):
			continue
		match key:
			"hp":
				unit.current_hp = clampf(float(unit.current_hp) + amount, 0.0, float(unit.max_hp))
			"shield":
				if float(unit.max_shield) > 0.0:
					unit.current_shield = clampf(
						float(unit.current_shield) + amount, 0.0, float(unit.max_shield)
					)
			"energy":
				if float(unit.energy_max) > 0.0:
					unit.current_energy = clampf(
						float(unit.current_energy) + amount, 0.0, float(unit.energy_max)
					)
			_:
				if int(unit.get("team")) == 0:
					global_rewards[key] = float(global_rewards.get(key, 0.0)) + amount
	if not global_rewards.is_empty():
		GameState.add_resources(global_rewards)


func _on_conversion_completed(unit, target_unit_id: String) -> void:
	if _game_over or not is_instance_valid(unit):
		return
	var bonus: Dictionary = {}
	if unit.has_method("get_conversion_bonus"):
		bonus = unit.call("get_conversion_bonus")
	var source_id := str(unit.get("unit_id"))
	var converted = _convert_unit(unit, target_unit_id)
	if converted == null:
		return
	if not bonus.is_empty():
		_apply_action_rewards(converted, bonus)
	_update_selection_hud()
	hud.set_status("%s → %s" % [
		UnitDB.get_display_name(source_id),
		UnitDB.get_display_name(target_unit_id)
	])


## Converts a unit/building in place, preserving team, control, position,
## current health/shield/energy ratios and selection.
func _convert_unit(old_unit, new_unit_id: String) -> Node:
	if not is_instance_valid(old_unit) or not old_unit.is_alive():
		return null

	var team := int(old_unit.get("team"))
	var controlled := bool(old_unit.get("player_controlled"))
	var ai_enabled := bool(old_unit.get("ai_enabled"))
	var old_position: Vector2 = old_unit.global_position
	var old_modulate: Color = old_unit.modulate
	var was_selected := bool(old_unit.get("_selected"))
	var hp_ratio := 1.0
	if float(old_unit.get("max_hp")) > 0.0:
		hp_ratio = clampf(float(old_unit.get("current_hp")) / float(old_unit.get("max_hp")), 0.0, 1.0)
	var shield_ratio := 1.0
	if float(old_unit.get("max_shield")) > 0.0:
		shield_ratio = clampf(
			float(old_unit.get("current_shield")) / float(old_unit.get("max_shield")), 0.0, 1.0
		)
	var energy_ratio := 1.0
	if float(old_unit.get("energy_max")) > 0.0:
		energy_ratio = clampf(
			float(old_unit.get("current_energy")) / float(old_unit.get("energy_max")), 0.0, 1.0
		)
	var was_constructed := bool(old_unit.get("is_constructed"))
	var had_rally := bool(old_unit.get("has_rally"))
	var old_rally_point = old_unit.get("rally_point")

	var new_unit = UnitDB.create_unit_node(new_unit_id)
	if new_unit == null:
		return null
	new_unit.set("unit_id", new_unit_id)
	new_unit.set("team", team)
	new_unit.set("player_controlled", controlled)
	if not controlled:
		new_unit.set("ai_enabled", true)
	units_root.add_child(new_unit)
	new_unit.global_position = old_position
	new_unit.modulate = old_modulate
	_configure_world_entity(new_unit)

	if not controlled:
		var ai: Node = EnemyAIScript.new()
		new_unit.add_child(ai)

	if not was_constructed and bool(new_unit.get("is_building")):
		new_unit.is_constructed = false
		new_unit.construction_progress = 0.0
		new_unit.set_construction_alpha(0.22)
	else:
		new_unit.is_constructed = true
	new_unit.construction_paid = true
	if new_unit.has_method("refresh_resource_borrow"):
		new_unit.refresh_resource_borrow()

	new_unit.current_hp = maxf(1.0, new_unit.max_hp * hp_ratio)
	if new_unit.max_shield > 0.0:
		new_unit.current_shield = new_unit.max_shield * shield_ratio
	if new_unit.energy_max > 0.0:
		new_unit.current_energy = new_unit.energy_max * energy_ratio
	if had_rally and bool(new_unit.get("is_building")):
		new_unit.set_rally(old_rally_point)

	if was_selected:
		new_unit.set_selected(true)

	# Remove the old definition without triggering normal death/game-over logic.
	if old_unit.has_method("release_resource_borrows"):
		old_unit.release_resource_borrows()
	old_unit.set_selected(false)
	for i in range(_selected_units.size()):
		if _selected_units[i] == old_unit:
			_selected_units[i] = new_unit
	old_unit.set("_state", 4)
	old_unit.remove_from_group("units")
	old_unit.remove_from_group("player_units")
	old_unit.remove_from_group("production_buildings")
	old_unit.queue_free()
	return new_unit


func _on_production_completed(building: Node, unit_id: String) -> void:
	if _game_over or not is_instance_valid(building):
		return

	var team := int(building.get("team"))
	var controlled := team == 0

	# Spawn at the bottom edge of the building, then walk out downward unless a
	# rally point has been set for this building.
	var footprint_rect := UnitDB.footprint_local_rect(building.get("footprint_cells"))
	var exit_bottom := footprint_rect.end.y if footprint_rect.size.y > 0.0 else 20.0
	var exit_world: Vector2 = building.global_position + Vector2(0.0, exit_bottom + 6.0)
	var domain := _unit_domain(unit_id)
	var cell := _find_exit_cell(exit_world, domain)
	if cell.x < 0:
		if controlled:
			hud.set_status("%s 生产完成，但没有空位" % UnitDB.get_display_name(unit_id))
		return

	var unit = _spawn_unit_by_id(unit_id, cell, team, controlled)
	if unit != null:
		if bool(building.get("has_rally")):
			unit.move_to(building.get("rally_point"))
		else:
			var down_cell := _find_downward_cell(cell, 4, domain)
			if down_cell != cell:
				unit.move_to(map.cell_to_world_center(down_cell))

	if controlled:
		hud.set_status("%s 已生产" % UnitDB.get_display_name(unit_id))


func _unit_domain(unit_id: String) -> String:
	var data := UnitDB.get_data(unit_id)
	var movement_type := str(data.get("movement_type", "")).to_upper()
	var tag := int(data.get("unit_tag", 0))
	if movement_type.contains("WATER") or tag == 2:
		return "water"
	if movement_type.contains("AIR") or tag == 1:
		return "air"
	return "land"


func _find_exit_cell(world_position: Vector2, domain: String = "land", max_radius: int = 8) -> Vector2i:
	var center := map.world_to_cell(world_position)
	if domain == "land":
		for dy in range(0, 3):
			for dx in [0, -1, 1, -2, 2]:
				var cell: Vector2i = center + Vector2i(dx, dy)
				if not map.in_bounds(cell.x, cell.y):
					continue
				if not map.is_walkable_for_domain(cell.x, cell.y, domain):
					continue
				if _is_cell_occupied(cell):
					continue
				return cell
	return _find_free_cell_near_domain(world_position, max_radius, domain)


func _find_downward_cell(from: Vector2i, depth: int, domain: String = "land") -> Vector2i:
	for dy in range(1, depth + 1):
		var cell: Vector2i = from + Vector2i(0, dy)
		if not map.in_bounds(cell.x, cell.y):
			continue
		if map.is_walkable_for_domain(cell.x, cell.y, domain):
			return cell
	return from


func _on_construction_finished(building: Node) -> void:
	if is_instance_valid(building) and int(building.get("team")) == 0:
		hud.set_status("%s 建造完成" % UnitDB.get_display_name(str(building.get("unit_id"))))




## World-space cells of one of a unit's footprint definitions.
func _unit_footprint_world_cells(unit, field: String) -> Array:
	if unit == null or not is_instance_valid(unit):
		return []
	var cells = unit.get(field)
	if cells is Array and cells.size() >= 4:
		return UnitDB.footprint_world_cells(cells, map.world_to_cell(unit.global_position))
	# Legacy fallback for units created without footprint cell data.
	var side := maxi(1, int(unit.get("footprint")))
	var anchor := map.world_to_cell(unit.global_position)
	var result: Array = []
	var half := int((side - 1) / 2)
	for oy in range(-half, side - half):
		for ox in range(-half, side - half):
			result.append(anchor + Vector2i(ox, oy))
	return result


func _building_area_free(anchor_cell: Vector2i, construction_cells: Array, _collision_cells: Array) -> bool:
	var occupied_cells: Dictionary = {}
	for c in UnitDB.footprint_world_cells(construction_cells, anchor_cell):
		occupied_cells[c] = true
	if occupied_cells.is_empty():
		occupied_cells[anchor_cell] = true

	# Units never block building placement (soft collision); only existing
	# buildings' occupancy footprints block the new building.
	for unit in get_tree().get_nodes_in_group("units"):
		if not is_instance_valid(unit) or not unit.has_method("is_alive") or not unit.is_alive():
			continue
		if not bool(unit.get("is_building")):
			continue
		var existing_cells := _unit_footprint_world_cells(unit, "construction_footprint_cells")
		if existing_cells.is_empty():
			existing_cells = _unit_footprint_world_cells(unit, "footprint_cells")
		for c in existing_cells:
			if occupied_cells.has(c):
				return false
	return true


func _push_units_out_of_building(building) -> void:
	if building == null or not is_instance_valid(building):
		return
	var anchor := map.world_to_cell(building.global_position)
	var fp_cells = building.get("footprint_cells")
	if not (fp_cells is Array) or fp_cells.size() < 4:
		return
	var blocked_cells := UnitDB.footprint_world_cells(fp_cells, anchor)
	if blocked_cells.is_empty():
		return
	for unit in get_tree().get_nodes_in_group("units"):
		if unit == building or not is_instance_valid(unit):
			continue
		if not unit.has_method("is_alive") or not unit.is_alive():
			continue
		if bool(unit.get("is_building")):
			continue
		var unit_cell := map.world_to_cell(unit.global_position)
		var inside := UnitDB.footprint_contains_cell(fp_cells, anchor, unit_cell)
		if not inside:
			var local_rect := UnitDB.footprint_local_rect(fp_cells)
			var world_rect := Rect2(
				building.global_position + local_rect.position, local_rect.size
			)
			inside = world_rect.has_point(unit.global_position)
		if not inside:
			continue
		var dest := _find_nearest_free_cell(unit.global_position, blocked_cells, 8)
		if dest.x >= 0:
			var dest_world := map.cell_to_world_center(dest)
			if unit.has_method("displace_to"):
				unit.call("displace_to", dest_world)
			else:
				unit.global_position = dest_world


func _find_nearest_free_cell(origin_world: Vector2, blocked_cells: Array, max_radius: int) -> Vector2i:
	var origin_cell := map.world_to_cell(origin_world)
	var blocked: Dictionary = {}
	for c in blocked_cells:
		blocked[c] = true
	for r in range(0, max_radius + 1):
		var best := Vector2i(-1, -1)
		var best_distance := INF
		for oy in range(-r, r + 1):
			for ox in range(-r, r + 1):
				if maxi(absi(ox), absi(oy)) != r:
					continue
				var cell := origin_cell + Vector2i(ox, oy)
				if not map.in_bounds(cell.x, cell.y):
					continue
				if not map.is_walkable(cell.x, cell.y):
					continue
				if blocked.has(cell) or _is_cell_occupied(cell):
					continue
				var dist := Vector2(ox, oy).length_squared()
				if dist < best_distance:
					best_distance = dist
					best = cell
		if best.x >= 0:
			return best
	return Vector2i(-1, -1)


## Validates a building placement at an anchor cell. `check_range` is false
## for the enemy commander (which only needs terrain/occupancy validity).
func _check_building_placement(
	building_id: String,
	cell: Vector2i,
	builders: Array,
	check_range: bool = true
) -> Dictionary:
	var data := UnitDB.get_data(building_id)
	if data.is_empty():
		return {"ok": false, "reason": "建造失败"}
	var footprint_cells = data.get("footprint_cells", [0, 0, 0, 0])
	var construction_cells = data.get("construction_footprint_cells", footprint_cells)
	if not (construction_cells is Array) or construction_cells.size() < 4:
		construction_cells = [0, 0, 0, 0]

	var terrain_cells: Dictionary = {}
	# constructionFootprint defines the placement area (terrain + occupancy).
	if construction_cells is Array and construction_cells.size() >= 4:
		for c in UnitDB.footprint_world_cells(construction_cells, cell):
			terrain_cells[c] = true
	if terrain_cells.is_empty() and footprint_cells is Array and footprint_cells.size() >= 4:
		for c in UnitDB.footprint_world_cells(footprint_cells, cell):
			terrain_cells[c] = true
	if terrain_cells.is_empty():
		terrain_cells[cell] = true
	var domain := _unit_domain(building_id)
	for c in terrain_cells.keys():
		if not map.in_bounds(c.x, c.y):
			return {"ok": false, "reason": "无法在此建造"}
		if domain == "water":
			# Naval yards may straddle shoreline water and buildable land.
			if not (map.is_water(c.x, c.y) or map.is_buildable(c.x, c.y)):
				return {"ok": false, "reason": "无法在此建造"}
		elif not map.is_buildable(c.x, c.y):
			return {"ok": false, "reason": "无法在此建造"}

	if check_range and not _has_builder_in_range(builders, map.cell_to_world_center(cell)):
		return {"ok": false, "reason": "超出建造范围"}

	if not _building_area_free(cell, construction_cells, footprint_cells):
		return {"ok": false, "reason": "该位置已被占用"}
	return {"ok": true, "reason": ""}


## Public helper used by the enemy commander to test a full building footprint.
func is_building_site_valid(building_id: String, cell: Vector2i) -> bool:
	var check := _check_building_placement(building_id, cell, [], false)
	return bool(check.get("ok", false))


func _is_cell_occupied(cell: Vector2i) -> bool:
	for unit in get_tree().get_nodes_in_group("units"):
		if not is_instance_valid(unit):
			continue
		if bool(unit.get("is_building")):
			# Only the collision footprint blocks units / spawn cells.
			if _unit_footprint_world_cells(unit, "footprint_cells").has(cell):
				return true
		elif map.world_to_cell(unit.global_position) == cell:
			return true
	return false


func _find_free_cell_near(world_position: Vector2, max_radius: int) -> Vector2i:
	return _find_free_cell_near_domain(world_position, max_radius, "land")


func _find_free_cell_near_domain(
	world_position: Vector2,
	max_radius: int,
	domain: String = "land"
) -> Vector2i:
	var center := map.world_to_cell(world_position)
	for radius in range(1, max_radius + 1):
		var best := Vector2i(-1, -1)
		var best_distance := INF
		for oy in range(-radius, radius + 1):
			for ox in range(-radius, radius + 1):
				if absi(ox) != radius and absi(oy) != radius:
					continue
				var cell := center + Vector2i(ox, oy)
				if not map.in_bounds(cell.x, cell.y):
					continue
				if not map.is_walkable_for_domain(cell.x, cell.y, domain):
					continue
				if _is_cell_occupied(cell):
					continue
				var distance := Vector2(ox, oy).length_squared()
				if distance < best_distance:
					best_distance = distance
					best = cell
		if best.x >= 0:
			return best
	return Vector2i(-1, -1)


func _on_unit_died(unit) -> void:
	if _game_over:
		return
	if not bool(unit.get("can_produce_units")):
		return

	var dead_team := int(unit.get("team"))
	for building in get_tree().get_nodes_in_group("production_buildings"):
		if is_instance_valid(building) and building.is_alive() and int(building.get("team")) == dead_team:
			return

	_game_over = true
	_finish_placement_mode()

	if dead_team == 0:
		hud.set_status("基地被摧毁，游戏结束")
	else:
		hud.set_status("敌方生产建筑已全部摧毁，胜利")


# --- selection ---------------------------------------------------------------

func _begin_selection(screen_position: Vector2) -> void:
	_selecting = true
	_select_start = screen_position
	_select_current = screen_position
	hud.show_selection_rect(Rect2(screen_position, Vector2.ZERO))


func _finish_selection(screen_position: Vector2) -> void:
	if not _selecting:
		return

	_selecting = false
	_select_current = screen_position
	var screen_rect := _screen_selection_rect()
	hud.clear_selection_rect()

	if screen_rect.size.length() >= 4.0:
		_clear_selection()
		var world_rect := _screen_rect_to_world(screen_rect)
		var buildings: Array = []
		var mobile_units: Array = []
		for unit in get_tree().get_nodes_in_group("player_units"):
			if not is_instance_valid(unit) or not unit.is_alive():
				continue
			if bool(unit.get("is_unselectable")):
				continue
			if bool(unit.get("is_building")):
				# Buildings are selected by their visible displayFootprint frame.
				var frame: Rect2 = unit.get_display_world_rect()
				if frame.size.x <= 0.0 or frame.size.y <= 0.0 or not world_rect.intersects(frame):
					continue
				buildings.append(unit)
			else:
				if not world_rect.has_point(unit.global_position):
					continue
				mobile_units.append(unit)

		# A box containing both buildings and units selects only the units.
		# A box containing only buildings keeps normal building selection.
		var chosen: Array = mobile_units if not mobile_units.is_empty() else buildings
		for unit in chosen:
			unit.set_selected(true)
			_selected_units.append(unit)
	else:
		_select_single_at(screen_position)

	_update_selection_hud()


func _select_single_at(screen_position: Vector2) -> void:
	var world_position := _screen_to_world(screen_position)
	var unit := _find_player_unit_at(world_position)
	var now := Time.get_ticks_msec()
	var is_double_click := (
		unit != null
		and is_instance_valid(_last_click_unit)
		and _last_click_unit == unit
		and now - _last_click_time <= 350
	)

	if is_double_click:
		_select_same_type_in_view(unit)
		_last_click_unit = null
		_last_click_time = 0
		return

	_clear_selection()
	if unit != null:
		unit.set_selected(true)
		_selected_units.append(unit)
	_last_click_unit = unit
	_last_click_time = now


## Double-click: select every friendly unit of the same type inside the
## current camera viewport, not the whole map.
func _select_same_type_in_view(unit) -> void:
	var unit_id := str(unit.get("unit_id"))
	var view_rect := _screen_rect_to_world(Rect2(Vector2.ZERO, get_viewport_rect().size))

	_clear_selection()
	for candidate in get_tree().get_nodes_in_group("player_units"):
		if not is_instance_valid(candidate) or not candidate.is_alive():
			continue
		if bool(candidate.get("is_unselectable")):
			continue
		if str(candidate.get("unit_id")) != unit_id:
			continue
		if bool(candidate.get("is_building")):
			var frame: Rect2 = candidate.get_display_world_rect()
			if frame.size.x <= 0.0 or frame.size.y <= 0.0 or not view_rect.intersects(frame):
				continue
		elif not view_rect.has_point(candidate.global_position):
			continue
		candidate.set_selected(true)
		_selected_units.append(candidate)

	hud.set_status("已选中视口内 %d 个 %s" % [
		_selected_units.size(), UnitDB.get_display_name(unit_id)
	])


func _find_unit_at(world_position: Vector2, player_only: bool) -> Node2D:
	# Mobile units first (click on a unit in front of a building selects it).
	var best_mobile: Node2D = null
	var best_mobile_distance := 44.0
	for unit in get_tree().get_nodes_in_group("units"):
		if not is_instance_valid(unit) or not unit.is_alive():
			continue
		if player_only:
			if not unit.is_in_group("player_units"):
				continue
			if bool(unit.get("is_unselectable")):
				continue
		elif unit.is_in_group("player_units"):
			continue
		if bool(unit.get("is_building")):
			continue
		var distance: float = unit.global_position.distance_to(world_position)
		if distance < best_mobile_distance:
			best_mobile = unit
			best_mobile_distance = distance
	if best_mobile != null:
		return best_mobile

	# Buildings are clickable inside their visible displayFootprint frame.
	var best_building: Node2D = null
	var best_building_distance := INF
	for unit in get_tree().get_nodes_in_group("units"):
		if not is_instance_valid(unit) or not unit.is_alive():
			continue
		if player_only:
			if not unit.is_in_group("player_units"):
				continue
			if bool(unit.get("is_unselectable")):
				continue
		elif unit.is_in_group("player_units"):
			continue
		if not bool(unit.get("is_building")):
			continue
		var frame: Rect2 = unit.get_display_world_rect()
		if frame.size.x <= 0.0 or frame.size.y <= 0.0 or not frame.has_point(world_position):
			continue
		var distance: float = unit.global_position.distance_to(world_position)
		if distance < best_building_distance:
			best_building = unit
			best_building_distance = distance
	return best_building


func _find_player_unit_at(world_position: Vector2) -> Node2D:
	return _find_unit_at(world_position, true)


func _find_enemy_unit_at(world_position: Vector2) -> Node2D:
	return _find_unit_at(world_position, false)


func _clear_selection() -> void:
	for unit in get_tree().get_nodes_in_group("player_units"):
		unit.set_selected(false)
	_selected_units.clear()


func _prune_selection() -> void:
	var living: Array = []
	for unit in _selected_units:
		if is_instance_valid(unit) and unit.is_alive():
			living.append(unit)
	_selected_units = living


func _on_selection_type_requested(unit_id: String) -> void:
	var kept: Array = []
	for unit in _selected_units:
		if not is_instance_valid(unit) or not unit.is_alive():
			continue
		if str(unit.get("unit_id")) == unit_id:
			unit.set_selected(true)
			kept.append(unit)
		else:
			unit.set_selected(false)
	_selected_units = kept
	_update_selection_hud()


func _update_selection_hud() -> void:
	_prune_selection()
	hud.set_selected_units(_selected_units)
	_update_unit_indicators()

	if _selected_units.is_empty():
		hud.set_status("未选中单位")
	elif _selected_units.size() == 1:
		hud.set_status("已选中 1 个单位")
	else:
		hud.set_status("已选中 %d 个单位" % _selected_units.size())


func _update_unit_indicators() -> void:
	for unit in get_tree().get_nodes_in_group("player_units"):
		unit.set_show_range(false)
	if _selected_units.size() == 1:
		var unit = _selected_units[0]
		if bool(unit.get("can_attack")):
			unit.set_show_range(true)


func _on_right_click_world(world_position: Vector2) -> void:
	if not _placing_building_id.is_empty():
		_cancel_placement()
		return

	_prune_selection()
	if _selected_units.is_empty():
		_update_selection_hud()
		return

	var incomplete := _find_incomplete_friendly_building_at(world_position)
	if incomplete != null:
		var builders := _get_selected_builders()
		if builders.is_empty():
			hud.set_status("请选择建造者")
			return
		for builder in builders:
			builder.begin_build(incomplete)
		if builders.size() > 1:
			hud.set_status("继续建造 %s（%d 名建造者）" % [
				UnitDB.get_display_name(str(incomplete.get("unit_id"))), builders.size()
			])
		else:
			hud.set_status("继续建造 %s" % UnitDB.get_display_name(str(incomplete.get("unit_id"))))
		return

	var damaged := _find_damaged_friendly_building_at(world_position)
	if damaged != null:
		var repairers := _get_selected_builders()
		if not repairers.is_empty():
			for builder in repairers:
				builder.begin_repair(damaged)
			if repairers.size() > 1:
				hud.set_status("修理 %s（%d 名建造者）" % [
					UnitDB.get_display_name(str(damaged.get("unit_id"))), repairers.size()
				])
			else:
				hud.set_status("修理 %s" % UnitDB.get_display_name(str(damaged.get("unit_id"))))
			return

	var enemy := _find_enemy_unit_at(world_position)
	var attackers: Array = []
	var movers: Array = []
	var producers: Array = []
	for unit in _selected_units:
		if bool(unit.get("is_building")):
			if bool(unit.get("can_produce_units")) and bool(unit.get("is_constructed")):
				producers.append(unit)
			continue
		movers.append(unit)
		if bool(unit.get("can_attack")):
			attackers.append(unit)

	if enemy != null:
		if attackers.is_empty():
			hud.set_status("没有可攻击单位")
			return
		for unit in attackers:
			unit.attack_target(enemy)
		hud.set_status("攻击目标")
		return

	var target := Vector2(
		clampf(world_position.x, _world_bounds.position.x + 24.0, _world_bounds.end.x - 24.0),
		clampf(world_position.y, _world_bounds.position.y + 30.0, _world_bounds.end.y - 30.0)
	)

	for producer in producers:
		producer.set_rally(target)

	var count := movers.size()
	for i in count:
		var offset := Vector2.ZERO
		if count > 1:
			var angle := TAU * float(i) / float(count)
			offset = Vector2(cos(angle), sin(angle)) * 42.0
		if count > 1:
			movers[i].move_to_with_display(target + offset, target)
		else:
			movers[i].move_to(target + offset)

	if not producers.is_empty():
		if count == 0:
			hud.set_status("集结点已设置")
		else:
			hud.set_status("集结点已设置，%d 个单位移动中" % count)
		return

	if count == 0:
		hud.set_status("没有可移动单位")
		return

	hud.set_status("%d 个单位移动中" % count)


func _find_damaged_friendly_building_at(world_position: Vector2) -> Node:
	for unit in get_tree().get_nodes_in_group("player_units"):
		if not is_instance_valid(unit) or not unit.is_alive():
			continue
		if not bool(unit.get("is_building")) or not bool(unit.get("is_constructed")):
			continue
		if float(unit.get("current_hp")) >= float(unit.get("max_hp")):
			continue
		var frame: Rect2 = unit.get_display_world_rect()
		if frame.size.x > 0.0 and frame.size.y > 0.0 and frame.has_point(world_position):
			return unit
	return null


func _find_incomplete_friendly_building_at(world_position: Vector2) -> Node:
	for unit in get_tree().get_nodes_in_group("player_units"):
		if not is_instance_valid(unit) or not unit.is_alive():
			continue
		if not bool(unit.get("is_building")):
			continue
		if bool(unit.get("is_constructed")):
			continue
		var frame: Rect2 = unit.get_display_world_rect()
		if frame.size.x > 0.0 and frame.size.y > 0.0 and frame.has_point(world_position):
			return unit
	return null


func _screen_selection_rect() -> Rect2:
	return Rect2(_select_start, Vector2.ZERO).expand(_select_current)


func _screen_rect_to_world(screen_rect: Rect2) -> Rect2:
	var top_left := _screen_to_world(screen_rect.position)
	var bottom_right := _screen_to_world(screen_rect.end)
	return Rect2(top_left, Vector2.ZERO).expand(bottom_right)


func _screen_to_world(screen_position: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * screen_position


func _back_to_lobby() -> void:
	get_tree().change_scene_to_file("res://Lobby.tscn")
