extends Area2D

## Generic data-driven projectile: one scene for every [projectile_NAME] INI
## definition. It flies independently toward its target point and only applies
## its end behavior when it reaches that point.

const ProjectileConfigScript := preload("res://scripts/projectile_config.gd")

const ARRIVAL_RADIUS := 10.0

var _config: ProjectileConfigScript
var _source: Node2D
var _target: Node2D
var _team: int = 0
var _velocity := Vector2.ZERO
var _speed := 0.0
var _destination := Vector2.ZERO
var _has_destination := false
var _life_left := 0.0
var _done := false
var _trail_time := 0.0
var _sprite: Sprite2D
var _started := false


func _ready() -> void:
	monitoring = false
	monitorable = false


func setup(config: ProjectileConfigScript, source: Node2D, target: Node2D) -> void:
	_config = config
	_source = source
	_target = target

	if source != null and is_instance_valid(source):
		var source_team = source.get("team")
		if source_team != null:
			_team = int(source_team)

	if config == null:
		queue_free()
		return

	_build_visuals()
	_life_left = config.lifetime
	_speed = maxf(config.flight_speed, 1.0)

	var target_pos := global_position + Vector2.RIGHT * 1000.0
	if target != null and is_instance_valid(target):
		target_pos = target.global_position
	if config.target_ground and config.target_ground_spread > 0.0:
		var spread := config.target_ground_spread
		target_pos += Vector2(randf_range(-spread, spread), randf_range(-spread, spread))
	_destination = target_pos
	_has_destination = true

	var direction := Vector2.RIGHT
	if target != null and is_instance_valid(target) and not config.target_ground:
		var to_target := _destination - global_position
		if to_target.length_squared() > 0.01:
			direction = to_target.normalized()
	_velocity = direction * _speed
	rotation = _velocity.angle()
	_trail_time = 0.0


func _build_visuals() -> void:
	if _config.invisible:
		return
	if _config.image != null:
		_sprite = Sprite2D.new()
		_sprite.name = "Sprite2D"
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.texture = _config.image
		_sprite.scale = _config.image_scale
		if _config.image.get_height() > _config.image.get_width():
			_sprite.rotation = PI * 0.5
		add_child(_sprite)


func _physics_process(delta: float) -> void:
	if _done or _config == null:
		return

	_trail_time += delta
	_life_left -= delta
	if _life_left <= 0.0:
		_expire()
		return

	if _config.instant and not _started:
		_started = true
		_detonate()
		return
	_started = true

	if _config.target_speed > 0.0 and _config.target_speed_acceleration > 0.0:
		_speed = move_toward(_speed, _config.target_speed, _config.target_speed_acceleration * delta)
		if _speed <= 0.01:
			_speed = _config.flight_speed

	if _config.homing and not _config.target_ground and _target != null and is_instance_valid(_target):
		if _target.has_method("is_alive") and _target.is_alive():
			_destination = _target.global_position
			_has_destination = true

	if not _has_destination:
		_velocity = Vector2.RIGHT * _speed
	else:
		var to_destination := _destination - global_position
		if to_destination.length_squared() > 0.01:
			var desired_dir := to_destination.normalized()
			if _config.turn_speed > 0.0 and _velocity.length_squared() > 0.01:
				var current_dir := _velocity.normalized()
				var max_step := deg_to_rad(_config.turn_speed * 60.0) * delta
				var angle_diff := wrapf(desired_dir.angle() - current_dir.angle(), -PI, PI)
				desired_dir = current_dir.rotated(clampf(angle_diff, -max_step, max_step))
			_velocity = desired_dir * _speed

	var step := _velocity * delta
	if _has_destination:
		var to_destination := _destination - global_position
		if to_destination.length() <= maxf(ARRIVAL_RADIUS, step.length()):
			global_position = _destination
			rotation = _velocity.angle()
			_detonate()
			return

	global_position += step
	if _velocity.length_squared() > 0.01:
		rotation = _velocity.angle()
	_draw_fallback()


func _draw_fallback() -> void:
	if _config == null or _config.invisible:
		return
	if _sprite == null:
		queue_redraw()


func _draw() -> void:
	if _config == null or _config.invisible or _sprite != null:
		return
	var size := maxf(1.5, 4.0 * maxf(_config.draw_size, 0.1))
	if _config.trail_enabled:
		var back := -_velocity.normalized() * (size * 4.0)
		var trail_color := _config.color
		trail_color.a *= 0.45
		draw_line(back, Vector2.ZERO, trail_color, size * 0.75)
	draw_circle(Vector2.ZERO, size, _config.color)
	draw_circle(Vector2.ZERO, size * 0.5, _config.light_color)


func _unit_takes_mutator(unit, mutator: Dictionary) -> bool:
	var tags: Array = []
	if unit.has_method("get_tags"):
		tags = unit.call("get_tags")
	var lower_tags: Array = []
	for t in tags:
		lower_tags.append(str(t).to_lower())
	var required: Array = mutator.get("tags", [])
	var require_tags := bool(mutator.get("require_tags", true))
	var matched := false
	for r in required:
		if lower_tags.has(str(r).to_lower()):
			matched = true
			break
	return matched if require_tags else not matched


func _mutator_multiplier(unit, area: bool) -> float:
	var mult := 1.0
	for mutator in _config.mutators:
		if not (mutator is Dictionary):
			continue
		if _unit_takes_mutator(unit, mutator):
			mult *= float(mutator.get("area_multiplier" if area else "direct_multiplier", 1.0))
	return mult


func _damage_options(unit, base_damage: float, area: bool) -> Dictionary:
	var damage := base_damage * _mutator_multiplier(unit, area)
	if unit != null and bool(unit.get("is_building")):
		damage *= _config.building_damage_multiplier
	return {
		"damage": damage,
		"shield_multiplier": _config.shield_damage_multiplier,
		"shield_block_multiplier": _config.shield_deflection_multiplier,
		"hull_multiplier": _config.hull_damage_multiplier,
		"armour_ignore": _config.armour_ignore_amount,
	}


func _apply_to_unit(unit, base_damage: float, area: bool) -> void:
	if unit == null or not is_instance_valid(unit):
		return
	if not unit.has_method("is_alive") or not unit.is_alive():
		return
	var opts := _damage_options(unit, base_damage, area)
	var damage := float(opts.get("damage", 0.0))
	if is_zero_approx(damage):
		return
	if damage > 0.0:
		unit.take_damage(damage, _team, opts)
	else:
		if unit.has_method("heal"):
			unit.heal(-damage)
	if (_config.push_velocity > 0.0 or _config.push_force > 0.0) and unit.has_method("receive_push"):
		if not bool(unit.get("is_building")):
			var dir: Vector2 = unit.global_position - global_position
			if dir.length_squared() > 0.01:
				var push := _config.push_velocity
				if push <= 0.0:
					push = _config.push_force * 8.0
				unit.receive_push(dir, push)


func _detonate() -> void:
	if _done:
		return
	_done = true

	if not _config.target_ground:
		var direct_damage := _config.direct_damage
		if direct_damage <= 0.0:
			direct_damage = _config.damage
		if direct_damage > 0.0 and _target != null and is_instance_valid(_target):
			if _target.has_method("is_alive") and _target.is_alive():
				var target_team = _target.get("team")
				if target_team != null and int(target_team) != _team:
					if _target.global_position.distance_to(global_position) <= 48.0:
						_apply_to_unit(_target, direct_damage, false)

	var exclude: Node = null
	if not _config.target_ground and is_instance_valid(_target):
		exclude = _target
	_apply_area_damage(global_position, exclude)
	queue_free()


func _expire() -> void:
	if _done:
		return
	_done = true
	if _config.explode_on_expire:
		_apply_area_damage(global_position)
	queue_free()


func _apply_area_damage(origin: Vector2, exclude: Node = null) -> void:
	if _config == null or _config.area_damage <= 0.0 or _config.area_radius <= 0.0:
		return

	var friendly_fire := _config.friendly_fire == "true"
	for unit in get_tree().get_nodes_in_group("units"):
		if unit == exclude:
			continue
		if unit == _source:
			continue
		if not is_instance_valid(unit) or not unit.has_method("is_alive") or not unit.is_alive():
			continue
		var unit_team = unit.get("team")
		if unit_team == null:
			continue
		if not friendly_fire and int(unit_team) == _team:
			continue
		var dist: float = unit.global_position.distance_to(origin)
		var effective_dist: float = dist
		if _config.area_radius_from_edge:
			effective_dist = maxf(0.0, dist - float(unit.get("display_radius")))
		if effective_dist > _config.area_radius:
			continue
		if effective_dist < _config.area_ignore_units_closer_than:
			continue
		var damage := _config.area_damage
		if not _config.area_damage_no_falloff and _config.area_radius > 0.0:
			damage *= clampf(1.0 - dist / _config.area_radius, 0.0, 1.0)
		_apply_to_unit(unit, damage, true)