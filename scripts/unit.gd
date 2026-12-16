extends CharacterBody2D

## Player-controlled RTS unit with a small combat state machine:
##   enemy in range -> stop and fire
##   no enemy       -> follow the player's move order
## Pathfinding, enemy AI and combat targeting beyond nearest-in-range are later.

const MapDataScript := preload("res://scripts/map_data.gd")
const ProjectileConfigScript := preload("res://scripts/projectile_config.gd")
const TurretConfigScript := preload("res://scripts/turret_config.gd")
const BulletScript := preload("res://scripts/bullet.gd")
const BulletScene := preload("res://Bullet.tscn")
const SfxScript := preload("res://scripts/sfx.gd")
const PathfinderScript := preload("res://scripts/pathfinder.gd")

enum State { IDLE, MOVING, ATTACKING, BUILDING, DEAD }

signal died(unit: Node)
signal construction_finished(building: Node)
signal production_completed(building: Node, unit_id: String)
signal conversion_completed(unit: Node, target_unit_id: String)

const TAG_NAMES := ["陆军", "空军", "海军"]
const WAYPOINT_REACHED := 12.0
const STUCK_CHECK_INTERVAL := 0.45
const STUCK_MIN_PROGRESS := 4.0
const REVERSE_DURATION := 0.3
const PUSH_SPEED := 80.0

@export_group("Unit")
@export var display_name: String = "坦克"
@export var display_description: String = ""
@export var max_hp: float = 100.0
@export var armour: float = 0.0
@export var armour_min_damage: float = 1.0
@export var max_shield: float = 0.0
@export var shield_regen: float = 0.0
@export var start_shield_at_zero: bool = false
@export var regen_rate: float = 0.0
@export var show_on_minimap: bool = true
@export var is_unselectable: bool = false
@export var can_attack_land: bool = true
@export var can_attack_air: bool = false
@export var can_attack_water: bool = false
@export var attack_damage: float = 10.0
@export var attack_range: float = 300.0
@export var attack_cooldown: float = 1.0
@export var max_speed: float = 160.0
@export var acceleration: float = 600.0
@export var deceleration: float = 800.0
@export var turn_speed: float = 6.0
@export var stop_distance: float = 6.0
@export var mass: float = 100.0
@export var health_bar_offset_y: float = 34.0
@export var display_radius: float = 30.0
@export_enum("陆军", "空军", "海军") var unit_tag: int = 0
@export var team: int = 0
@export var player_controlled: bool = true
@export var ai_enabled: bool = false

@export_group("Economy")
@export var unit_id: String = ""
@export var is_building: bool = false
@export var is_builder: bool = false
@export var footprint: int = 1
@export var footprint_cells: Array = [0, 0, 0, 0]
@export var construction_footprint_cells: Array = [0, 0, 0, 0]
@export var display_footprint_cells: Array = [0, 0, 0, 0]
@export var can_attack: bool = true
@export var can_build: bool = false
@export var build_options: Array = []
@export var build_range: float = 300.0
@export var can_produce_units: bool = false
@export var production_unit_id: String = ""
var production_options: Array = []
@export var production_interval: float = 2.0
@export var production_cost: int = 100
@export var can_generate_credits: bool = false
@export var generation_credits: int = 0
@export var generation_interval: float = 1.0
@export var price: int = 0
@export var build_rate: float = 0.35
@export var build_contact_range: float = 80.0
@export var repair_rate: float = 40.0

@export_group("Combat")
@export var turret_config: TurretConfigScript

var sprite: Sprite2D
var turret: Sprite2D
var muzzle: Marker2D
var build_beam: Line2D

var current_hp: float = 0.0
var current_shield: float = 0.0
var _custom_tags: Array = []

# General resource / energy configuration from INI.
var generation_resources: Dictionary = {}
var generation_active_expr: String = ""
var borrow_resources_alive: Dictionary = {}
var borrow_resources_built: Dictionary = {}
var _borrow_alive_applied: Dictionary = {}
var _borrow_built_applied: Dictionary = {}
var ui_target_radius: float = 30.0
var building_selection_offset: float = 0.0
var building_footprint_offset: Vector2 = Vector2(10.0, 10.0)
var energy_max: float = 0.0
var current_energy: float = 0.0
var energy_regen: float = 0.0
var energy_regen_when_recharging: float = 0.0
var energy_start_pct: float = 1.0
var energy_needs_full: bool = false
var energy_display_name: String = "能量"
var _energy_depleted: bool = false
var energy_usage: float = 0.0
var resource_usage: Dictionary = {}

var _state: State = State.IDLE
var _selected := false
var _show_range := false
var _target := Vector2.ZERO
var _display_target := Vector2.ZERO
var _has_display_target := false
var _has_target := false
var _move_order := false
var _map_bounds := Rect2()
var _map_data: MapDataScript
var _pathfinder: PathfinderScript
var _path := PackedVector2Array()
var _path_index := 0
var _final_target := Vector2.ZERO
var _stuck_timer := 0.0
var _progress_position := Vector2.ZERO
var _reversing := false
var _reverse_time_left := 0.0
var _reverse_direction := Vector2.ZERO
var _turret_base_position := Vector2.ZERO
var _recoil_distance := 0.0
var _recoil_back := false
var _fire_cooldown := 0.0
var _warmup_left := 0.0
var _current_enemy: Node2D = null
var _forced_enemy: Node2D = null
var _track_time := 0.0
var _anim_start := 0
var _anim_end := 0
var _anim_speed := 8.0
var _fire_audio: AudioStreamPlayer2D
var _income_timer := 0.0
var _build_target: Node = null
var _repair_target: Node = null
var build_queue: Array[Node] = []

var is_constructed := true
var construction_paid := false
var construction_progress := 1.0
var production_queue: Array[String] = []
var production_active := false
var production_progress := 0.0
var production_unit_in_progress := ""
var has_rally := false
var rally_point := Vector2.ZERO

var _conversion_target := ""
var _conversion_duration := 0.0
var _conversion_elapsed := 0.0
var _conversion_bonus: Dictionary = {}


func _ready() -> void:
	add_to_group("units")
	_apply_unit_data()
	_build_visuals()
	current_hp = max_hp
	current_shield = 0.0 if start_shield_at_zero else max_shield
	current_energy = energy_max * clampf(energy_start_pct, 0.0, 1.0)
	refresh_resource_borrow()

	if player_controlled:
		add_to_group("player_units")
	if is_building and can_produce_units:
		add_to_group("production_buildings")

	if can_attack and not is_building:
		_ensure_combat_config()
		if turret != null:
			_turret_base_position = turret.position

		_fire_audio = AudioStreamPlayer2D.new()
		var turret_data: Dictionary = UnitDB.get_turret(unit_id)
		var sound_path := str(turret_data.get("shoot_sound", ""))
		var stream: AudioStream = SfxScript.shot()
		if not sound_path.is_empty():
			var loaded := UnitDB.get_audio(sound_path)
			if loaded != null:
				stream = loaded
		_fire_audio.stream = stream
		_fire_audio.max_distance = 1400.0
		_fire_audio.volume_db = -6.0
		add_child(_fire_audio)

	queue_redraw()


func _apply_unit_data() -> void:
	if unit_id.is_empty():
		return

	var data := UnitDB.get_data(unit_id)
	if data.is_empty():
		return

	display_name = str(data.get("display_name", display_name))
	display_description = str(data.get("description", display_description))
	price = int(data.get("price", price))
	max_hp = float(data.get("maxHp", max_hp))
	mass = float(data.get("mass", mass))
	armour = float(data.get("armour", armour))
	armour_min_damage = float(data.get("armour_min_damage", armour_min_damage))
	max_shield = float(data.get("max_shield", max_shield))
	shield_regen = float(data.get("shield_regen", shield_regen))
	start_shield_at_zero = _as_bool(data.get("start_shield_at_zero", start_shield_at_zero))
	regen_rate = float(data.get("regen_rate", regen_rate))
	show_on_minimap = _as_bool(data.get("show_on_minimap", show_on_minimap))
	is_unselectable = _as_bool(data.get("is_unselectable", is_unselectable))
	can_attack_land = _as_bool(data.get("can_attack_land", can_attack_land))
	can_attack_air = _as_bool(data.get("can_attack_air", can_attack_air))
	can_attack_water = _as_bool(data.get("can_attack_water", can_attack_water))
	is_building = _as_bool(data.get("isBuilding", is_building))
	is_builder = _as_bool(data.get("isBuilder", is_builder))
	footprint = int(data.get("footprint", footprint))
	footprint_cells = _normalize_footprint_cells(data.get("footprint_cells", [0, 0, 0, 0]))
	construction_footprint_cells = _normalize_footprint_cells(
		data.get("construction_footprint_cells", footprint_cells)
	)
	display_footprint_cells = _normalize_footprint_cells(
		data.get("display_footprint_cells", construction_footprint_cells)
	)
	var fp_dims := UnitDB.cell_rect_size(footprint_cells)
	if fp_dims != Vector2i.ZERO:
		footprint = maxi(maxi(fp_dims.x, fp_dims.y), 1)
	can_attack = _as_bool(data.get("canAttack", can_attack))
	build_range = float(data.get("buildRange", build_range))
	build_rate = float(data.get("buildRate", build_rate))
	build_contact_range = float(data.get("buildContactRange", build_contact_range))
	repair_rate = float(data.get("repairRate", repair_rate))
	can_produce_units = _as_bool(data.get("canProduction", can_produce_units))
	production_options = UnitDB.get_production_options(unit_id)
	production_unit_id = str(production_options[0]) if not production_options.is_empty() else ""
	if not production_options.is_empty():
		can_produce_units = true
	production_cost = int(data.get("productionCost", production_cost))
	production_interval = float(data.get("productionInterval", production_interval))
	can_generate_credits = _as_bool(data.get("canGenerateCredits", can_generate_credits))
	generation_credits = int(data.get("generation_credits", generation_credits))
	generation_interval = float(data.get("generation_delay", generation_interval))
	var generated_value = data.get("generation_resources", {})
	if generated_value is Dictionary:
		generation_resources = generated_value.duplicate()
	else:
		generation_resources = {}
	generation_active_expr = str(data.get("generation_active_expr", ""))
	var borrow_alive = data.get("borrow_resources_alive", {})
	borrow_resources_alive = borrow_alive.duplicate() if borrow_alive is Dictionary else {}
	var borrow_built = data.get("borrow_resources_built", {})
	borrow_resources_built = borrow_built.duplicate() if borrow_built is Dictionary else {}

	energy_max = float(data.get("energy_max", energy_max))
	energy_regen = float(data.get("energy_regen", energy_regen))
	energy_regen_when_recharging = float(data.get(
		"energy_regen_when_recharging", energy_regen_when_recharging
	))
	energy_start_pct = float(data.get("energy_start_pct", energy_start_pct))
	energy_needs_full = _as_bool(data.get("energy_needs_full", energy_needs_full))
	energy_display_name = str(data.get("energy_display_name", energy_display_name))
	health_bar_offset_y = float(data.get("health_bar_offset_y", health_bar_offset_y))
	display_radius = float(data.get("display_radius", display_radius))
	ui_target_radius = float(data.get("ui_target_radius", display_radius))
	building_selection_offset = float(data.get("building_selection_offset", building_selection_offset))
	var b_offset = data.get("building_to_footprint_offset", building_footprint_offset)
	if b_offset is Vector2:
		building_footprint_offset = b_offset
	attack_range = float(data.get("attack_range", attack_range))
	attack_cooldown = float(data.get("attack_cooldown", attack_cooldown))
	attack_damage = float(data.get("attack_damage", attack_damage))
	unit_tag = int(data.get("unit_tag", unit_tag))

	var movement := UnitDB.get_movement(unit_id)
	max_speed = float(movement.get("max_speed", max_speed))
	acceleration = float(movement.get("acceleration", acceleration))
	deceleration = float(movement.get("deceleration", deceleration))
	turn_speed = float(movement.get("turn_speed", turn_speed))
	stop_distance = float(movement.get("stop_distance", stop_distance))

	_custom_tags = data.get("tags", []).duplicate()
	build_options = UnitDB.get_build_options(unit_id)
	can_build = not build_options.is_empty()


func _as_bool(value) -> bool:
	if value is bool:
		return value
	return str(value).strip_edges().to_lower() in ["true", "1", "yes"]


func _normalize_footprint_cells(value) -> Array:
	if value is Array and value.size() >= 4:
		return [int(value[0]), int(value[1]), int(value[2]), int(value[3])]
	return [0, 0, 0, 0]


## Builds sprites, turret, muzzle, build beam and collision shape from the INI.
func _build_visuals() -> void:
	var graphics := UnitDB.get_graphics(unit_id)
	if graphics.is_empty():
		return

	sprite = _ensure_sprite("Sprite2D")
	sprite.texture = UnitDB.get_texture(str(graphics.get("image", "")))
	sprite.hframes = maxi(int(graphics.get("frames", 1)), 1)
	sprite.frame = clampi(int(graphics.get("frame", 0)), 0, sprite.hframes - 1)
	_anim_start = clampi(int(graphics.get("anim_start", 0)), 0, sprite.hframes - 1)
	_anim_end = clampi(
		int(graphics.get("anim_end", sprite.hframes - 1)), _anim_start, sprite.hframes - 1
	)
	_anim_speed = maxf(0.1, float(graphics.get("anim_speed", 8.0)))
	sprite.scale = Vector2.ONE * float(graphics.get("image_scale", 1.0))
	sprite.offset = graphics.get("offset", Vector2.ZERO)

	var top_path := str(graphics.get("image_top", ""))
	if not top_path.is_empty():
		var top := _ensure_sprite("Top")
		top.texture = UnitDB.get_texture(top_path)
		top.scale = Vector2.ONE * float(graphics.get("top_scale", 1.0))
		top.offset = graphics.get("top_offset", Vector2.ZERO)

	var turret_path := str(graphics.get("image_turret", ""))
	if not turret_path.is_empty():
		turret = _ensure_sprite("Turret")
		turret.texture = UnitDB.get_texture(turret_path)
		turret.scale = Vector2.ONE * float(graphics.get("turret_scale", 1.0))
		turret.position = graphics.get("turret_offset", Vector2.ZERO)

		var existing_muzzle = turret.get_node_or_null("Muzzle")
		if existing_muzzle is Marker2D:
			muzzle = existing_muzzle
		else:
			muzzle = Marker2D.new()
			muzzle.name = "Muzzle"
			turret.add_child(muzzle)
		muzzle.position = graphics.get("muzzle_offset", Vector2(0.0, -20.0))

	var beam_path := str(graphics.get("build_beam", ""))
	if is_builder:
		build_beam = _ensure_line("BuildBeam")
		if not beam_path.is_empty():
			build_beam.texture = UnitDB.get_texture(beam_path)
			build_beam.texture_mode = Line2D.LINE_TEXTURE_TILE
		else:
			build_beam.texture = null
		build_beam.width = float(graphics.get("build_beam_width", 3.5))
		build_beam.default_color = graphics.get(
			"build_beam_color", Color(0.35, 1.0, 0.65, 0.9)
		)
		build_beam.z_index = 1
		build_beam.antialiased = true
		build_beam.visible = false

	var collision := _ensure_collision()
	if is_building:
		# The collision box uses the asymmetric footprint offsets that are
		# relative to the anchor cell centre; inverted/empty footprints mean
		# the building does not block units at all.
		var local_rect := UnitDB.footprint_local_rect(footprint_cells)
		if local_rect.size.x <= 0.0 or local_rect.size.y <= 0.0:
			collision.shape = null
			collision.position = Vector2.ZERO
			collision.disabled = true
		else:
			var rectangle := RectangleShape2D.new()
			rectangle.size = local_rect.size
			collision.shape = rectangle
			collision.position = local_rect.position + local_rect.size * 0.5
			collision.disabled = false
	else:
		var circle := CircleShape2D.new()
		circle.radius = maxf(6.0, float(graphics.get("radius", 18.0)))
		collision.shape = circle
		collision.position = Vector2.ZERO
		collision.disabled = false


func _ensure_sprite(node_name: String) -> Sprite2D:
	var existing := get_node_or_null(node_name)
	if existing is Sprite2D:
		return existing
	var created := Sprite2D.new()
	created.name = node_name
	created.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(created)
	return created


func _ensure_line(node_name: String) -> Line2D:
	var existing := get_node_or_null(node_name)
	if existing is Line2D:
		return existing
	var created := Line2D.new()
	created.name = node_name
	add_child(created)
	return created


func _ensure_collision() -> CollisionShape2D:
	var existing := get_node_or_null("CollisionShape2D")
	if existing is CollisionShape2D:
		return existing
	var created := CollisionShape2D.new()
	created.name = "CollisionShape2D"
	add_child(created)
	return created


func _ensure_combat_config() -> void:
	var turret_data := UnitDB.get_turret(unit_id)
	if turret_data.is_empty():
		if turret_config == null:
			turret_config = TurretConfigScript.new()
			turret_config.attack_range = attack_range
			turret_config.fire_interval = attack_cooldown
		if turret_config.projectile == null:
			var fallback := ProjectileConfigScript.new()
			fallback.damage = attack_damage
			fallback.direct_damage = attack_damage
			turret_config.projectile = fallback
		return

	turret_config = TurretConfigScript.new()
	turret_config.rotation_speed = float(turret_data.get("rotation_speed", 4.0))
	turret_config.fire_interval = float(turret_data.get("fire_interval", attack_cooldown))
	turret_config.attack_range = float(turret_data.get("attack_range", attack_range))
	turret_config.angle_limited = _as_bool(turret_data.get("angle_limited", false))
	turret_config.min_angle_deg = float(turret_data.get("min_angle_deg", -180.0))
	turret_config.max_angle_deg = float(turret_data.get("max_angle_deg", 180.0))
	turret_config.warmup_time = float(turret_data.get("warmup_time", 0.15))
	turret_config.recoil_max_distance = float(turret_data.get("recoil_max_distance", 0.0))
	turret_config.recoil_back_speed = float(turret_data.get("recoil_back_speed", 80.0))
	turret_config.recoil_recover_speed = float(turret_data.get("recoil_recover_speed", 50.0))

	var projectile_data: Dictionary = turret_data.get("projectile", {})
	var projectile := ProjectileConfigScript.new()
	projectile.flight_speed = float(projectile_data.get("flight_speed", 900.0))
	projectile.damage = float(projectile_data.get("damage", attack_damage))
	projectile.lifetime = float(projectile_data.get("lifetime", 2.0))
	projectile.explode_on_expire = _as_bool(projectile_data.get("explode_on_expire", false))
	projectile.direct_damage = float(projectile_data.get("direct_damage", attack_damage))
	projectile.area_damage = float(projectile_data.get("area_damage", 0.0))
	projectile.area_radius = float(projectile_data.get("area_radius", 0.0))
	projectile.homing = _as_bool(projectile_data.get("homing", true))
	projectile.trail_frequency = float(projectile_data.get("trail_frequency", 18.0))
	projectile.image = UnitDB.get_texture(str(projectile_data.get("image", "")))
	projectile.image_scale = Vector2.ONE * float(projectile_data.get("image_scale", 1.0))
	turret_config.projectile = projectile

	energy_usage = float(turret_data.get("energy_usage", 0.0))
	var usage_value = turret_data.get("resource_usage", {})
	if usage_value is Dictionary:
		resource_usage = usage_value.duplicate()
	else:
		resource_usage = {}

	# HUD fallbacks / legacy fields stay in sync with the INI.
	attack_range = turret_config.attack_range
	attack_cooldown = turret_config.fire_interval


# --- public API -------------------------------------------------------------

func set_selected(value: bool) -> void:
	if _selected == value:
		return
	_selected = value
	queue_redraw()


func is_selected() -> bool:
	return _selected


func is_alive() -> bool:
	return _state != State.DEAD


func get_display_world_rect() -> Rect2:
	if not is_building:
		var r := maxf(maxf(display_radius, ui_target_radius), 8.0)
		return Rect2(global_position - Vector2(r, r), Vector2(r * 2.0, r * 2.0))
	var rect := UnitDB.footprint_world_rect(display_footprint_cells, global_position)
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		var fallback := maxf(display_radius, 8.0)
		rect = Rect2(global_position - Vector2(fallback, fallback), Vector2(fallback * 2.0, fallback * 2.0))
	if not is_zero_approx(building_selection_offset):
		rect = rect.grow(building_selection_offset)
	return rect


func get_footprint_world_cells(kind: String = "collision") -> Array:
	if _map_data == null:
		return []
	var cells: Array = footprint_cells
	if kind == "construction":
		cells = construction_footprint_cells
	elif kind == "display":
		cells = display_footprint_cells
	return UnitDB.footprint_world_cells(cells, _map_data.world_to_cell(global_position))


## Applies/releases borrowResourcesWhileAlive and borrowResourcesWhileBuilt.
## A borrow value v removes v from the pool while active and returns it later;
## negative values therefore grant resources while the unit/building exists.
func refresh_resource_borrow() -> void:
	if team != 0:
		release_resource_borrows()
		return
	_borrow_alive_applied = _update_borrow_slot(_borrow_alive_applied, borrow_resources_alive)
	var desired_built: Dictionary = {}
	if is_building and is_constructed:
		desired_built = borrow_resources_built
	_borrow_built_applied = _update_borrow_slot(_borrow_built_applied, desired_built)


func release_resource_borrows() -> void:
	if not _borrow_alive_applied.is_empty():
		GameState.add_resources(_borrow_alive_applied, true)
		_borrow_alive_applied = {}
	if not _borrow_built_applied.is_empty():
		GameState.add_resources(_borrow_built_applied, true)
		_borrow_built_applied = {}


func _update_borrow_slot(current: Dictionary, desired: Dictionary) -> Dictionary:
	if _borrow_dicts_equal(current, desired):
		return current
	if not current.is_empty():
		GameState.add_resources(current, true)
	if desired.is_empty():
		return {}
	var delta: Dictionary = {}
	for resource_id in desired.keys():
		delta[resource_id] = -float(desired[resource_id])
	GameState.add_resources(delta, true)
	return desired.duplicate()


func _borrow_dicts_equal(a: Dictionary, b: Dictionary) -> bool:
	if a.size() != b.size():
		return false
	for key in a.keys():
		if not b.has(key) or not is_equal_approx(float(a[key]), float(b[key])):
			return false
	return true


func is_attacking() -> bool:
	return _current_enemy != null or _forced_enemy != null or _state == State.ATTACKING


func is_moving() -> bool:
	return _state == State.MOVING and velocity.length() > 1.0


func is_underwater() -> bool:
	if unit_id.to_lower().contains("underwater"):
		return true
	for tag in _custom_tags:
		var text := str(tag).to_lower()
		if text.contains("underwater") or text.contains("水下"):
			return true
	return false


func is_flying() -> bool:
	if unit_tag == 1:
		return true
	for tag in _custom_tags:
		var text := str(tag).to_upper()
		if text == "AIR" or text == "AIRFORCE":
			return true
	return false


func is_over_water() -> bool:
	if _map_data == null:
		return false
	var cell := _map_data.world_to_cell(global_position)
	if not _map_data.in_bounds(cell.x, cell.y):
		return false
	return not _map_data.is_walkable(cell.x, cell.y)


func set_show_range(value: bool) -> void:
	if _show_range == value:
		return
	_show_range = value
	queue_redraw()


func get_health_ratio() -> float:
	if max_hp <= 0.0:
		return 0.0
	return clampf(current_hp / max_hp, 0.0, 1.0)


func get_effective_attack_damage() -> float:
	if is_building or not can_attack:
		return 0.0
	if turret_config != null and turret_config.projectile != null:
		var projectile = turret_config.projectile
		if projectile.direct_damage > 0.0:
			return projectile.direct_damage
		return projectile.damage
	return attack_damage


func get_effective_attack_range() -> float:
	if is_building or not can_attack:
		return 0.0
	return _attack_range()


func get_attack_interval() -> float:
	return _fire_interval()


func get_attack_cooldown_left() -> float:
	return maxf(_fire_cooldown, 0.0)


func get_current_speed() -> float:
	return velocity.length()


func get_tag_name() -> String:
	if is_building:
		return "建筑"
	if is_builder:
		return "工程"
	return TAG_NAMES[clampi(unit_tag, 0, TAG_NAMES.size() - 1)]


func get_tags() -> Array:
	return _custom_tags.duplicate()


func _can_target_tags(node) -> bool:
	var tags: Array = []
	if node.has_method("get_tags"):
		tags = node.call("get_tags")
	var is_air := false
	var is_water := false
	for tag in tags:
		match str(tag).to_upper():
			"AIR", "AIRFORCE":
				is_air = true
			"WATER", "SEA", "NAVY":
				is_water = true

	if is_air:
		return can_attack_air
	if is_water:
		return can_attack_water
	return can_attack_land


func get_state_name() -> String:
	if not _conversion_target.is_empty():
		return "升级中" if is_building else "转换中"
	if is_building:
		if not is_constructed:
			return "建造中"
		if production_active:
			return "生产中"
		return "建筑"
	match _state:
		State.IDLE:
			return "待命"
		State.MOVING:
			return "移动"
		State.ATTACKING:
			return "攻击"
		State.BUILDING:
			return "建造"
		State.DEAD:
			return "阵亡"
	return "未知"


func start_conversion(target_unit_id: String, duration: float, bonus: Dictionary = {}) -> bool:
	if not _conversion_target.is_empty() or _state == State.DEAD or target_unit_id.is_empty():
		return false
	if duration <= 0.0:
		return false
	_conversion_target = target_unit_id
	_conversion_duration = maxf(duration, 0.01)
	_conversion_elapsed = 0.0
	_conversion_bonus = bonus.duplicate()
	queue_redraw()
	return true


func is_converting() -> bool:
	return not _conversion_target.is_empty()


func get_conversion_target() -> String:
	return _conversion_target


func get_conversion_progress() -> float:
	if _conversion_target.is_empty():
		return 0.0
	return clampf(_conversion_elapsed / maxf(_conversion_duration, 0.01), 0.0, 1.0)


func get_conversion_bonus() -> Dictionary:
	return _conversion_bonus.duplicate()


func set_map_bounds(bounds: Rect2) -> void:
	_map_bounds = bounds


func set_map_data(data: MapDataScript) -> void:
	_map_data = data


func set_pathfinder(pathfinder: PathfinderScript) -> void:
	_pathfinder = pathfinder


func move_to(target: Vector2) -> void:
	_move_to_internal(target)
	_display_target = target
	_has_display_target = true


## Used for group move orders: the unit paths to its own destination, but the
## green order indicator points at the single point the player clicked.
func move_to_with_display(target: Vector2, display_target: Vector2) -> void:
	_move_to_internal(target)
	_display_target = display_target
	_has_display_target = true


func _move_to_internal(target: Vector2) -> void:
	if is_building:
		return
	_build_target = null
	_repair_target = null
	build_queue.clear()
	_hide_build_beam()
	_forced_enemy = null
	_move_order = true
	_final_target = target
	_target = target
	_path.clear()
	_path_index = 0
	_reset_stuck_tracking()

	if _pathfinder == null:
		_path.append(target)
		_has_target = true
		return

	_path = _pathfinder.find_path_world(
		global_position, target, _build_avoid_cells(), _build_blocking_cells()
	)
	if _path.is_empty():
		_has_target = false
		return

	_target = _path[_path.size() - 1]
	_has_target = true


func attack_target(enemy: Node2D) -> void:
	if is_building or not can_attack:
		return
	if not _is_valid_enemy(enemy):
		return
	_forced_enemy = enemy
	_move_order = false
	_has_target = false
	_has_display_target = false
	_current_enemy = null
	_warmup_left = 0.0
	_path.clear()
	_path_index = 0
	_reset_stuck_tracking()

	if _pathfinder != null:
		_path = _pathfinder.find_path_world(
			global_position,
			enemy.global_position,
			_build_avoid_cells(),
			_build_blocking_cells()
		)


func _reset_stuck_tracking() -> void:
	_stuck_timer = 0.0
	_progress_position = global_position
	_reversing = false
	_reverse_time_left = 0.0


func _build_avoid_cells() -> Array:
	var cells: Array = []
	if _map_data == null:
		return cells

	for other in get_tree().get_nodes_in_group("units"):
		if other == self or not is_instance_valid(other):
			continue
		if not other.has_method("is_alive") or not other.is_alive():
			continue
		cells.append(_map_data.world_to_cell(other.global_position))

	return cells


## Buildings are hard pathfinding obstacles (but start/goal are always allowed).
func _build_blocking_cells() -> Array:
	var cells: Array = []
	if _map_data == null:
		return cells

	for other in get_tree().get_nodes_in_group("units"):
		if other == self or not is_instance_valid(other):
			continue
		if not other.has_method("is_alive") or not other.is_alive():
			continue
		if not bool(other.get("is_building")):
			continue

		var center := _map_data.world_to_cell(other.global_position)
		var other_cells = other.get("footprint_cells")
		if other_cells is Array and other_cells.size() >= 4:
			for cell in UnitDB.footprint_world_cells(other_cells, center):
				cells.append(cell)
		else:
			cells.append(center)

	return cells


func heal(amount: float) -> void:
	if amount <= 0.0 or _state == State.DEAD:
		return
	current_hp = minf(max_hp, current_hp + amount)
	queue_redraw()


func take_damage(amount: float, from_team: int = -1) -> void:
	if _state == State.DEAD:
		return
	if from_team == team:
		return

	var applied := amount
	if amount > 0.0 and armour > 0.0:
		applied = maxf(armour_min_damage, amount - armour)
	if applied > 0.0 and current_shield > 0.0:
		var absorbed := minf(current_shield, applied)
		current_shield -= absorbed
		applied -= absorbed

	current_hp = maxf(0.0, current_hp - applied)
	queue_redraw()
	if current_hp <= 0.0:
		_die()


func aim_at(world_target: Vector2, delta: float = 1.0) -> void:
	if turret == null:
		return
	var direction := world_target - global_position
	if direction.length_squared() < 1.0:
		return

	var target_rotation := direction.angle() + PI * 0.5
	if turret_config != null and turret_config.angle_limited:
		target_rotation = _clamp_turret_angle(target_rotation)
	_rotate_node_toward(turret, target_rotation, _turret_rotation_speed(), delta)


# --- state machine ----------------------------------------------------------

func _physics_process(delta: float) -> void:
	if _state == State.DEAD:
		return

	if _selected:
		queue_redraw()

	_update_recoil(delta)

	if regen_rate > 0.0 and current_hp > 0.0 and current_hp < max_hp:
		current_hp = minf(max_hp, current_hp + regen_rate * delta)
		queue_redraw()
	if shield_regen > 0.0 and max_shield > 0.0 and current_shield < max_shield:
		current_shield = minf(max_shield, current_shield + shield_regen * delta)
		queue_redraw()
	if energy_max > 0.0 and current_energy < energy_max:
		var regen := energy_regen
		if _energy_depleted and energy_regen_when_recharging > 0.0:
			regen = energy_regen_when_recharging
		if not is_zero_approx(regen):
			var before := current_energy
			current_energy = clampf(current_energy + regen * delta, 0.0, energy_max)
			if not is_equal_approx(before, current_energy):
				queue_redraw()
		if _energy_depleted and current_energy >= energy_max - 0.0001:
			_energy_depleted = false

	if not _conversion_target.is_empty():
		_conversion_elapsed += delta
		queue_redraw()
		if _conversion_elapsed >= _conversion_duration:
			var conversion_id := _conversion_target
			_conversion_target = ""
			_conversion_elapsed = 0.0
			conversion_completed.emit(self, conversion_id)
			return

	if is_building:
		_process_building(delta)
		return

	if _reversing:
		_process_reverse(delta)
		return

	if not player_controlled and not ai_enabled:
		velocity = Vector2.ZERO
		return

	_fire_cooldown = maxf(0.0, _fire_cooldown - delta)
	if _fire_cooldown > 0.0 and can_attack and not is_building and _fire_interval() > 3.0:
		queue_redraw()

	if _forced_enemy != null and not _is_valid_enemy(_forced_enemy):
		_forced_enemy = null
		_path.clear()
		_path_index = 0

	if _forced_enemy != null:
		var forced_distance := global_position.distance_to(_forced_enemy.global_position)
		if forced_distance <= _attack_range():
			_engage(_forced_enemy, delta)
		else:
			_current_enemy = null
			_warmup_left = 0.0
			_state = State.MOVING
			# The target may have moved away from the previous path endpoint.
			if _path.is_empty() and _pathfinder != null:
				_path = _pathfinder.find_path_world(
					global_position,
					_forced_enemy.global_position,
					_build_avoid_cells(),
					_build_blocking_cells()
				)
				_path_index = 0
			_check_stuck(delta)
			if _reversing:
				return
			_follow_path(delta)
		return

	if _build_target != null:
		if not is_instance_valid(_build_target) or bool(_build_target.get("is_constructed")):
			_build_target = null
			_hide_build_beam()
			_state = State.IDLE
			_start_next_build()
			if _build_target != null:
				return
		else:
			_process_build_target(delta)
			return

	if _repair_target != null:
		_process_repair_target(delta)
		if _repair_target != null:
			return

	# A player move order has priority over automatic target acquisition.
	if _move_order:
		if _has_target:
			_state = State.MOVING
			_check_stuck(delta)
			if _reversing:
				return
			_process_move(delta)
		else:
			_move_order = false
			_state = State.IDLE
			_process_idle(delta)
		return

	var enemy := _find_enemy_in_range()
	if enemy != null:
		_engage(enemy, delta)
	else:
		_current_enemy = null
		_warmup_left = 0.0
		if _has_target:
			_state = State.MOVING
			_check_stuck(delta)
			if _reversing:
				return
			_process_move(delta)
		else:
			_state = State.IDLE
			_process_idle(delta)


func _engage(enemy: Node2D, delta: float) -> void:
	if _current_enemy != enemy:
		_current_enemy = enemy
		_warmup_left = _warmup_time()
	_state = State.ATTACKING
	_process_attack(enemy, delta)


func _is_valid_enemy(node: Node2D) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	if not node.has_method("is_alive") or not node.call("is_alive"):
		return false
	var other_team = node.get("team")
	if other_team == null or int(other_team) == team:
		return false
	return _can_target_tags(node)


func _find_enemy_in_range() -> Node2D:
	if not can_attack:
		return null

	var best: Node2D = null
	var best_distance := INF
	var range_limit := _attack_range()

	for node in get_tree().get_nodes_in_group("units"):
		if node == self or not is_instance_valid(node):
			continue
		if not node.has_method("is_alive") or not node.is_alive():
			continue
		var other_team = node.get("team")
		if other_team == null or int(other_team) == team:
			continue
		if not _can_target_tags(node):
			continue
		var distance := global_position.distance_to(node.global_position)
		if distance <= range_limit and distance < best_distance:
			best = node
			best_distance = distance

	return best


func _process_attack(enemy: Node2D, delta: float) -> void:
	_stop_body(delta)
	sprite.frame = 0

	if not _aim_turret_at(enemy.global_position, delta):
		return
	if _warmup_left > 0.0:
		_warmup_left = maxf(0.0, _warmup_left - delta)
		return
	if _fire_cooldown <= 0.0:
		_fire(enemy)
		_fire_cooldown = _fire_interval()


func _aim_turret_at(world_target: Vector2, delta: float) -> bool:
	if turret == null:
		return false
	var desired_angle := (world_target - global_position).angle() + PI * 0.5
	var rotation_target := desired_angle

	if turret_config != null and turret_config.angle_limited:
		var relative := wrapf(desired_angle - sprite.rotation, -PI, PI)
		var min_angle := deg_to_rad(turret_config.min_angle_deg)
		var max_angle := deg_to_rad(turret_config.max_angle_deg)
		if relative < min_angle or relative > max_angle:
			rotation_target = sprite.rotation + clampf(relative, min_angle, max_angle)
			_rotate_node_toward(turret, rotation_target, _turret_rotation_speed(), delta)
			return false

	_rotate_node_toward(turret, rotation_target, _turret_rotation_speed(), delta)
	var error := absf(wrapf(turret.rotation - desired_angle, -PI, PI))
	return error <= deg_to_rad(6.0)


func _fire(enemy: Node2D) -> void:
	if muzzle == null:
		return
	if not _is_valid_enemy(enemy):
		return
	if turret_config == null or turret_config.projectile == null:
		return

	var bullet: BulletScript = BulletScene.instantiate()
	var container := get_tree().get_first_node_in_group("projectile_container")
	if container == null:
		container = get_tree().current_scene
	if container == null:
		return
	if not _can_pay_shot_cost():
		return

	_pay_shot_cost()
	container.add_child(bullet)
	bullet.global_position = muzzle.global_position
	bullet.setup(turret_config.projectile, self, enemy)

	if _fire_audio != null:
		_fire_audio.play()

	_start_recoil()


func _shot_energy_cost() -> float:
	var cost := energy_usage
	if resource_usage.has("energy"):
		cost += float(resource_usage["energy"])
	return cost


func _can_pay_shot_cost() -> bool:
	var energy_cost := _shot_energy_cost()
	if energy_cost > 0.0:
		if energy_max <= 0.0 or _energy_depleted:
			return false
		if current_energy + 0.0001 < energy_cost:
			return false

	for resource_id in resource_usage.keys():
		var key := str(resource_id)
		if key == "energy":
			continue
		var amount := float(resource_usage[resource_id])
		if amount <= 0.0:
			continue
		match key:
			"credits":
				if team == 0 and not GameState.can_afford_resources({"credits": amount}):
					return false
			"hp":
				if current_hp <= amount + 0.0001:
					return false
			"shield":
				if current_shield + 0.0001 < amount:
					return false
	return true


func _pay_shot_cost() -> void:
	var energy_cost := _shot_energy_cost()
	if energy_cost > 0.0 and energy_max > 0.0:
		current_energy = maxf(0.0, current_energy - energy_cost)
		if current_energy <= 0.0001:
			current_energy = 0.0
			if energy_needs_full:
				_energy_depleted = true

	for resource_id in resource_usage.keys():
		var key := str(resource_id)
		if key == "energy":
			continue
		var amount := float(resource_usage[resource_id])
		if amount <= 0.0:
			continue
		match key:
			"credits":
				if team == 0:
					GameState.spend_resources({"credits": amount})
			"hp":
				current_hp = maxf(0.0, current_hp - amount)
			"shield":
				current_shield = maxf(0.0, current_shield - amount)
	queue_redraw()


func _start_recoil() -> void:
	if turret_config == null or turret_config.recoil_max_distance <= 0.0:
		return
	_recoil_distance = 0.0
	_recoil_back = true


func _update_recoil(delta: float) -> void:
	if turret == null or turret_config == null:
		return

	var max_distance := turret_config.recoil_max_distance
	if max_distance <= 0.0:
		_recoil_distance = 0.0
		turret.position = _turret_base_position
		return

	if _recoil_back:
		var back_speed := maxf(turret_config.recoil_back_speed, 1.0)
		_recoil_distance = minf(_recoil_distance + back_speed * delta, max_distance)
		if _recoil_distance >= max_distance:
			_recoil_back = false
	else:
		var recover_speed := maxf(turret_config.recoil_recover_speed, 1.0)
		_recoil_distance = maxf(_recoil_distance - recover_speed * delta, 0.0)

	var recoil_offset := -Vector2.UP.rotated(turret.rotation) * _recoil_distance
	turret.position = _turret_base_position + recoil_offset


func _process_move(delta: float) -> void:
	_follow_path(delta)


func _follow_path(delta: float) -> void:
	if _path.is_empty() or _path_index >= _path.size():
		_path.clear()
		_path_index = 0
		_has_target = false
		_process_idle(delta)
		return

	var waypoint := _path[_path_index]
	if global_position.distance_to(waypoint) <= WAYPOINT_REACHED:
		_path_index += 1
		if _path_index >= _path.size():
			_path.clear()
			_path_index = 0
			_has_target = false
			_process_idle(delta)
			return
		waypoint = _path[_path_index]

	_move_toward_point(waypoint, delta, stop_distance)


func _check_stuck(delta: float) -> void:
	if _reversing or _path.is_empty():
		return

	_stuck_timer += delta
	if _stuck_timer < STUCK_CHECK_INTERVAL:
		return

	if global_position.distance_to(_progress_position) < STUCK_MIN_PROGRESS:
		_begin_reverse()
		return

	_progress_position = global_position
	_stuck_timer = 0.0


func _begin_reverse() -> void:
	if _reversing:
		return

	var forward := _current_forward_direction()
	if forward.length_squared() < 0.001:
		forward = Vector2.RIGHT

	_reverse_direction = forward.normalized()
	_reverse_time_left = REVERSE_DURATION
	_reversing = true
	_stuck_timer = 0.0
	velocity = Vector2.ZERO


func _process_reverse(delta: float) -> void:
	_reverse_time_left -= delta

	var back := -_reverse_direction
	if back.length_squared() < 0.001:
		_reverse_time_left = 0.0
	else:
		var can_reverse := true
		if _map_data != null:
			var lookahead := global_position + back * MapDataScript.TILE_SIZE * 0.6
			can_reverse = _map_data.is_walkable_world(
				lookahead, MapDataScript.LAVA_EDGE_MARGIN
			)

		if can_reverse:
			var previous_position := global_position
			velocity = velocity.move_toward(back * max_speed * 0.5, acceleration * delta)
			move_and_slide()
			_push_collided_units(delta)
			_clamp_to_map()
			if _map_data != null and not _map_data.is_walkable_world(
				global_position, MapDataScript.LAVA_EDGE_MARGIN
			):
				global_position = previous_position
				velocity = Vector2.ZERO
			_animate_tracks(delta)
		else:
			_reverse_time_left = 0.0

	if _reverse_time_left <= 0.0:
		_reversing = false
		velocity = Vector2.ZERO
		_repath_current_goal()


func _current_forward_direction() -> Vector2:
	if not _path.is_empty() and _path_index < _path.size():
		return (_path[_path_index] - global_position).normalized()
	if _forced_enemy != null and _is_valid_enemy(_forced_enemy):
		return (_forced_enemy.global_position - global_position).normalized()
	if _has_target:
		return (_final_target - global_position).normalized()
	return velocity.normalized()


func _repath_current_goal() -> void:
	if _pathfinder == null:
		return

	var attacking := _forced_enemy != null and _is_valid_enemy(_forced_enemy)
	var pursuing_structure := false
	var destination := Vector2.ZERO
	if attacking:
		destination = _forced_enemy.global_position
	elif _build_target != null and is_instance_valid(_build_target) \
		and not bool(_build_target.get("is_constructed")):
		destination = _build_target.global_position
		pursuing_structure = true
	elif _repair_target != null and is_instance_valid(_repair_target) \
		and float(_repair_target.get("current_hp")) < float(_repair_target.get("max_hp")):
		destination = _repair_target.global_position
		pursuing_structure = true
	elif _has_target:
		destination = _final_target
	else:
		return

	_path = _pathfinder.find_path_world(
		global_position, destination, _build_avoid_cells(), _build_blocking_cells()
	)
	_path_index = 0
	_progress_position = global_position
	_stuck_timer = 0.0

	if _path.is_empty():
		if not attacking and not pursuing_structure:
			_has_target = false
		return

	if not attacking and not pursuing_structure:
		_target = _path[_path.size() - 1]


## Immediate build order: clears any queued pre-builds and targets this one.
func begin_build(building: Node) -> void:
	if is_building or not can_build:
		return
	if not is_instance_valid(building):
		return
	if bool(building.get("is_constructed")):
		return

	build_queue.clear()
	_start_build_target(building)


## Adds a pre-build to the end of this builder's construction queue.
func enqueue_build(building: Node) -> void:
	if is_building or not can_build:
		return
	if not is_instance_valid(building):
		return
	if bool(building.get("is_constructed")):
		return

	build_queue.append(building)
	_start_next_build()


func _start_next_build() -> void:
	if _build_target != null:
		return

	while not build_queue.is_empty():
		var next: Node = build_queue.pop_front()
		if is_instance_valid(next) and not bool(next.get("is_constructed")):
			_start_build_target(next)
			return


func _start_build_target(building: Node) -> void:
	_build_target = building
	_repair_target = null
	_forced_enemy = null
	_move_order = false
	_has_target = false
	_path.clear()
	_path_index = 0
	_reset_stuck_tracking()

	if _pathfinder != null:
		_path = _pathfinder.find_path_world(
			global_position,
			building.global_position,
			_build_avoid_cells(),
			_build_blocking_cells()
		)

	_state = State.MOVING


func begin_repair(building: Node) -> void:
	if is_building or not can_build:
		return
	if not is_instance_valid(building):
		return
	if not bool(building.get("is_building")) or not bool(building.get("is_constructed")):
		return
	if float(building.get("current_hp")) >= float(building.get("max_hp")):
		return

	_repair_target = building
	_build_target = null
	build_queue.clear()
	_hide_build_beam()
	_forced_enemy = null
	_move_order = false
	_has_target = false
	_path.clear()
	_path_index = 0
	_reset_stuck_tracking()

	if _pathfinder != null:
		_path = _pathfinder.find_path_world(
			global_position,
			building.global_position,
			_build_avoid_cells(),
			_build_blocking_cells()
		)

	_state = State.MOVING


func _process_repair_target(delta: float) -> void:
	if _repair_target == null:
		return
	if not is_instance_valid(_repair_target):
		_repair_target = null
		_hide_build_beam()
		if _state == State.BUILDING:
			_state = State.IDLE
		return
	if float(_repair_target.get("current_hp")) >= float(_repair_target.get("max_hp")):
		_repair_target = null
		_hide_build_beam()
		if _state == State.BUILDING:
			_state = State.IDLE
		return

	var distance := global_position.distance_to(_repair_target.global_position)
	if distance > build_contact_range:
		_state = State.MOVING
		if _path.is_empty() and _pathfinder != null:
			_path = _pathfinder.find_path_world(
				global_position,
				_repair_target.global_position,
				_build_avoid_cells(),
				_build_blocking_cells()
			)
			_path_index = 0
		_hide_build_beam()
		_check_stuck(delta)
		if _reversing:
			return
		_follow_path(delta)
	else:
		_state = State.BUILDING
		velocity = Vector2.ZERO
		sprite.frame = 0
		_face_body((_repair_target.global_position - global_position).normalized(), delta)
		_repair_target.heal(repair_rate * delta)
		_show_build_beam(_repair_target)


func _process_build_target(delta: float) -> void:
	if _build_target == null:
		_start_next_build()
		return
	if not is_instance_valid(_build_target) or bool(_build_target.get("is_constructed")):
		_build_target = null
		_hide_build_beam()
		if _state == State.BUILDING:
			_state = State.IDLE
		_start_next_build()
		return

	var distance := global_position.distance_to(_build_target.global_position)
	if distance > build_contact_range:
		_state = State.MOVING
		if _path.is_empty() and _pathfinder != null:
			_path = _pathfinder.find_path_world(
				global_position,
				_build_target.global_position,
				_build_avoid_cells(),
				_build_blocking_cells()
			)
			_path_index = 0
		_hide_build_beam()
		_check_stuck(delta)
		if _reversing:
			return
		_follow_path(delta)
	else:
		_state = State.BUILDING
		velocity = Vector2.ZERO
		sprite.frame = 0
		_face_body((_build_target.global_position - global_position).normalized(), delta)
		if not _ensure_construction_paid():
			_hide_build_beam()
			return
		_build_target.add_construction_progress(build_rate * delta)
		_show_build_beam(_build_target)


## Pre-builds are free to place. The cost is charged once, when a builder
## actually starts working on the site. If resources are insufficient the
## builder waits at the site and retries.
func _ensure_construction_paid() -> bool:
	if _build_target == null or not is_instance_valid(_build_target):
		return false
	if bool(_build_target.get("construction_paid")):
		return true

	if team != 0:
		_build_target.set("construction_paid", true)
		return true

	var cost := UnitDB.get_cost_resources(str(_build_target.get("unit_id")))
	if not cost.is_empty():
		if not GameState.can_afford_resources(cost):
			return false
		if not GameState.spend_resources(cost):
			return false

	_build_target.set("construction_paid", true)
	return true


func _show_build_beam(target: Node) -> void:
	if build_beam == null:
		return
	build_beam.visible = true
	build_beam.points = PackedVector2Array([Vector2.ZERO, to_local(target.global_position)])
	var color := build_beam.default_color
	color.a = 0.6 + 0.2 * sin(Time.get_ticks_msec() * 0.02)
	build_beam.default_color = color


func _hide_build_beam() -> void:
	if build_beam != null:
		build_beam.visible = false


func add_construction_progress(amount: float) -> void:
	if is_constructed or amount <= 0.0:
		return

	construction_progress = clampf(construction_progress + amount, 0.0, 1.0)
	# Pre-build sites stay faintly visible while they wait in the queue.
	set_construction_alpha(maxf(construction_progress, 0.22))
	if construction_progress >= 1.0:
		is_constructed = true
		set_construction_alpha(1.0)
		refresh_resource_borrow()
		construction_finished.emit(self)
	queue_redraw()


func set_construction_alpha(alpha: float) -> void:
	var value := clampf(alpha, 0.0, 1.0)
	if sprite != null:
		var body_color := sprite.modulate
		body_color.a = value
		sprite.modulate = body_color

	var top := get_node_or_null("Top")
	if top is Sprite2D:
		var top_color: Color = top.modulate
		top_color.a = value
		top.modulate = top_color


## Appends one unit to the production queue. Only the head of the queue is
## built at a time; the next entry starts automatically when it finishes.
func enqueue_production(unit_id: String) -> bool:
	if not is_constructed or not can_produce_units or unit_id.is_empty():
		return false
	production_queue.append(unit_id)
	_start_next_production()
	queue_redraw()
	return true


func start_production(unit_id: String) -> bool:
	return enqueue_production(unit_id)


func _start_next_production() -> void:
	if production_active or production_queue.is_empty():
		return
	production_unit_in_progress = production_queue.pop_front()
	production_active = true
	production_progress = 0.0


func get_production_queue_size() -> int:
	return production_queue.size() + (1 if production_active else 0)


func get_queued_count(unit_id: String) -> int:
	var count := production_queue.count(unit_id)
	if production_active and production_unit_in_progress == unit_id:
		count += 1
	return count


func has_active_build_order() -> bool:
	return _build_target != null or _repair_target != null or not build_queue.is_empty()


func get_current_build_target() -> Node:
	return _build_target


func has_attack_order() -> bool:
	return _forced_enemy != null and _is_valid_enemy(_forced_enemy)


func get_attack_target() -> Node:
	if has_attack_order():
		return _forced_enemy
	return null


func set_rally(point: Vector2) -> void:
	has_rally = true
	rally_point = point
	queue_redraw()


func _move_toward_point(point: Vector2, delta: float, stop_at: float) -> void:
	var to_target := point - global_position
	if to_target.length() <= stop_at:
		_stop_body(delta)
		return

	var direction := to_target.normalized()
	if _map_data != null:
		direction = _terrain_safe_direction(direction)
		if direction == Vector2.ZERO:
			velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
			return

	var speed := max_speed
	if _map_data != null:
		var current_cell := _map_data.world_to_cell(global_position)
		speed *= _map_data.get_speed_multiplier(current_cell.x, current_cell.y)

	var previous_position := global_position
	var desired_velocity := direction * speed
	velocity = velocity.move_toward(desired_velocity, acceleration * delta)
	move_and_slide()
	_push_collided_units(delta)
	_clamp_to_map()

	# Terrain is data, not a physics body: reject a step that would carry the
	# unit into blocking terrain. Lava keeps a small overlap margin.
	if _map_data != null and not _map_data.is_walkable_world(
		global_position, MapDataScript.LAVA_EDGE_MARGIN
	):
		global_position = previous_position
		velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)

	_face_body(velocity, delta)
	_animate_tracks(delta)
	aim_at(point, delta)


## Returns the requested direction, or a single-axis fallback when the full
## direction runs into blocking terrain. This lets units slide along coastlines
## and lava/cliff borders instead of freezing against them.
func _terrain_safe_direction(direction: Vector2) -> Vector2:
	var lookahead := MapDataScript.TILE_SIZE * 0.7
	if _map_data.is_walkable_world(
		global_position + direction * lookahead, MapDataScript.LAVA_EDGE_MARGIN
	):
		return direction

	if absf(direction.x) > 0.01:
		var x_dir := Vector2(signf(direction.x), 0.0)
		if _map_data.is_walkable_world(
			global_position + x_dir * lookahead, MapDataScript.LAVA_EDGE_MARGIN
		):
			return x_dir

	if absf(direction.y) > 0.01:
		var y_dir := Vector2(0.0, signf(direction.y))
		if _map_data.is_walkable_world(
			global_position + y_dir * lookahead, MapDataScript.LAVA_EDGE_MARGIN
		):
			return y_dir

	return Vector2.ZERO


func _process_building(delta: float) -> void:
	velocity = Vector2.ZERO

	if not is_constructed:
		return

	if production_active:
		production_progress += delta / maxf(production_interval, 0.1)
		queue_redraw()
		if production_progress >= 1.0:
			production_progress = 1.0
			production_active = false
			var produced_id := production_unit_in_progress
			production_unit_in_progress = ""
			production_completed.emit(self, produced_id)
			_start_next_production()
			queue_redraw()

	if team != 0:
		return
	if generation_resources.is_empty() and can_generate_credits and generation_credits != 0:
		generation_resources = {"credits": float(generation_credits)}
	if generation_resources.is_empty():
		return
	if not UnitDB.evaluate_logic(self, generation_active_expr, true):
		_income_timer = 0.0
		return

	var interval := maxf(generation_interval, 0.1)
	_income_timer += delta
	while _income_timer >= interval:
		_income_timer -= interval
		GameState.add_resources(generation_resources)


func _process_idle(delta: float) -> void:
	_stop_body(delta)
	sprite.frame = 0


func _stop_body(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
	move_and_slide()
	_push_collided_units(delta)
	_clamp_to_map()
	if velocity.length_squared() < 1.0:
		velocity = Vector2.ZERO


func receive_push(direction: Vector2, amount: float) -> void:
	if _state == State.DEAD or is_building:
		return

	var push := direction.normalized() * amount
	if push.length_squared() < 0.000001:
		return

	if _map_data != null:
		var lookahead := global_position + push * 2.0
		var cell := _map_data.world_to_cell(lookahead)
		if not _map_data.is_walkable(cell.x, cell.y):
			return

	global_position += push
	_clamp_to_map()
	queue_redraw()


func _push_collided_units(delta: float) -> void:
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var other := collision.get_collider()
		if other == null or other == self or not is_instance_valid(other):
			continue
		if not other.has_method("receive_push"):
			continue
		if bool(other.get("is_building")):
			continue

		var other_mass_value = other.get("mass")
		if other_mass_value == null:
			continue

		var ratio := mass / maxf(float(other_mass_value), 0.01)
		if ratio < 0.25:
			continue

		var push_amount := PUSH_SPEED * clampf(ratio, 0.0, 3.0) * delta
		other.receive_push(-collision.get_normal(), push_amount)


# --- helpers ----------------------------------------------------------------

func _face_body(current_velocity: Vector2, delta: float) -> void:
	if current_velocity.length_squared() < 4.0:
		return
	var target_rotation := current_velocity.angle() + PI * 0.5
	_rotate_node_toward(sprite, target_rotation, turn_speed, delta)


func _rotate_node_toward(node: Node2D, target_angle: float, speed: float, delta: float) -> void:
	var difference := wrapf(target_angle - node.rotation, -PI, PI)
	node.rotation += clampf(difference, -speed * delta, speed * delta)


func _clamp_turret_angle(desired_angle: float) -> float:
	var relative := wrapf(desired_angle - sprite.rotation, -PI, PI)
	var min_angle := deg_to_rad(turret_config.min_angle_deg)
	var max_angle := deg_to_rad(turret_config.max_angle_deg)
	return sprite.rotation + clampf(relative, min_angle, max_angle)


func _attack_range() -> float:
	if turret_config != null and turret_config.attack_range > 0.0:
		return turret_config.attack_range
	return attack_range


func _fire_interval() -> float:
	if turret_config != null and turret_config.fire_interval > 0.0:
		return turret_config.fire_interval
	return attack_cooldown


func _warmup_time() -> float:
	if turret_config != null:
		return turret_config.warmup_time
	return 0.0


func _turret_rotation_speed() -> float:
	if turret_config != null and turret_config.rotation_speed > 0.0:
		return turret_config.rotation_speed
	return 4.0


func _animate_tracks(delta: float) -> void:
	_track_time += delta
	var span := _anim_end - _anim_start + 1
	if span <= 1:
		sprite.frame = _anim_start
		return
	sprite.frame = _anim_start + (int(_track_time * _anim_speed) % span)


func _clamp_to_map() -> void:
	if _map_bounds.size == Vector2.ZERO:
		return
	global_position.x = clampf(
		global_position.x,
		_map_bounds.position.x + 24.0,
		_map_bounds.end.x - 24.0
	)
	global_position.y = clampf(
		global_position.y,
		_map_bounds.position.y + 30.0,
		_map_bounds.end.y - 30.0
	)


func _die() -> void:
	if _state == State.DEAD:
		return

	_state = State.DEAD
	release_resource_borrows()
	_selected = false
	_has_target = false
	velocity = Vector2.ZERO
	remove_from_group("units")
	remove_from_group("player_units")
	remove_from_group("production_buildings")
	died.emit(self)
	_play_death_sound()
	queue_free()


func _play_death_sound() -> void:
	var player := AudioStreamPlayer2D.new()
	player.stream = SfxScript.explosion()
	player.max_distance = 1600.0
	player.volume_db = -3.0

	var scene := get_tree().current_scene
	if scene == null:
		scene = get_parent()
	scene.add_child(player)
	player.global_position = global_position
	player.finished.connect(player.queue_free)
	player.play()


func _indicator_target() -> Variant:
	if _forced_enemy != null and _is_valid_enemy(_forced_enemy):
		return _forced_enemy.global_position
	if _state == State.ATTACKING and _is_valid_enemy(_current_enemy):
		return _current_enemy.global_position
	if _has_target:
		if _has_display_target:
			return _display_target
		return _target
	return null


## Draws every applicable status bar below the unit. Multiple bars stack
## downward instead of replacing each other:
##   health, shield/energy, construction progress, production progress, reload.
func _draw_status_bars() -> void:
	var bars: Array = []

	if _state != State.DEAD and current_hp < max_hp:
		var health_color := (
			Color(0.25, 1.0, 0.35, 0.8) if team == 0
			else Color(1.0, 0.22, 0.18, 0.8)
		)
		bars.append({"ratio": get_health_ratio(), "color": health_color})

	if max_shield > 0.0 and current_shield < max_shield:
		bars.append({
			"ratio": clampf(current_shield / max_shield, 0.0, 1.0),
			"color": Color(0.3, 0.8, 1.0, 0.9),
		})

	if energy_max > 0.0 and current_energy < energy_max:
		bars.append({
			"ratio": clampf(current_energy / energy_max, 0.0, 1.0),
			"color": Color(1.0, 0.78, 0.25, 0.92),
		})

	if not _conversion_target.is_empty():
		bars.append({
			"ratio": get_conversion_progress(),
			"color": Color(0.72, 0.55, 1.0, 0.92),
		})

	if is_building and not is_constructed:
		bars.append({
			"ratio": construction_progress,
			"color": Color(0.3, 0.75, 1.0, 0.85),
		})

	if is_building and production_active:
		bars.append({
			"ratio": production_progress,
			"color": Color(1.0, 0.65, 0.2, 0.85),
		})

	var fire_interval := _fire_interval()
	if can_attack and not is_building and fire_interval > 3.0 and _fire_cooldown > 0.0:
		bars.append({
			"ratio": clampf(1.0 - _fire_cooldown / maxf(fire_interval, 0.001), 0.0, 1.0),
			"color": Color(1.0, 0.9, 0.4, 0.9),
		})

	if bars.is_empty():
		return

	var width := 38.0
	var height := 5.0
	var gap := 3.0
	var y := health_bar_offset_y
	for bar in bars:
		var origin := Vector2(-width * 0.5, y)
		var ratio := clampf(float(bar["ratio"]), 0.0, 1.0)
		var fill_color: Color = bar["color"]
		draw_rect(Rect2(origin, Vector2(width, height)), Color(0.0, 0.0, 0.0, 0.5), true)
		draw_rect(
			Rect2(origin + Vector2(1.0, 1.0), Vector2((width - 2.0) * ratio, height - 2.0)),
			fill_color,
			true
		)
		y += height + gap


func _draw() -> void:
	_draw_status_bars()

	if not _selected:
		return

	var indicator_color := Color(0.25, 1.0, 0.45, 0.8)
	if is_building:
		# Visible selection frame uses displayFootprint (defaults to the
		# occupancy footprint), entirely separate from collision footprint.
		var frame := UnitDB.footprint_local_rect(display_footprint_cells)
		if not is_zero_approx(building_selection_offset):
			frame = frame.grow(building_selection_offset)
		if frame.size.x > 0.0 and frame.size.y > 0.0:
			draw_rect(frame, Color(0.25, 1.0, 0.45, 0.08), true)
			draw_rect(frame, indicator_color, false, 2.0)
	else:
		draw_arc(Vector2.ZERO, maxf(12.0, display_radius), 0.0, TAU, 48, indicator_color, 2.0)
		draw_circle(Vector2.ZERO, 2.0, indicator_color)

	if is_building and has_rally:
		var rally_local := to_local(rally_point)
		# Dark underlay keeps the rally line readable on any terrain; no dot
		# is drawn at the rally point.
		draw_line(Vector2.ZERO, rally_local, Color(0.08, 0.06, 0.02, 0.85), 5.0)
		draw_line(Vector2.ZERO, rally_local, Color(1.0, 0.9, 0.35, 0.95), 2.5)

	if _show_range:
		draw_arc(
			Vector2.ZERO,
			_attack_range(),
			0.0,
			TAU,
			96,
			Color(0.3, 1.0, 0.5, 0.22),
			1.5
		)

	var target = _indicator_target()
	if target == null:
		return

	var attack_order := _forced_enemy != null and _is_valid_enemy(_forced_enemy)
	var engaging := _state == State.ATTACKING and _is_valid_enemy(_current_enemy)
	var attacking := attack_order or engaging
	var line_color := Color(1.0, 0.25, 0.2, 0.65) if attacking else Color(0.3, 1.0, 0.5, 0.6)

	var local_target: Vector2 = to_local(target)
	draw_line(Vector2.ZERO, local_target, line_color, 2.0)
	draw_circle(local_target, 4.0, line_color)