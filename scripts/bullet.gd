extends Area2D

## Projectile: flies independently toward its target point and only triggers
## its end behavior when it reaches that point. It does not interact with other
## units or buildings along the way, so an ordered target behind another unit
## is still the one that gets hit.

const ProjectileConfigScript := preload("res://scripts/projectile_config.gd")

const ARRIVAL_RADIUS := 10.0

@onready var flame: Sprite2D = $Flame
@onready var tail: Sprite2D = $Tail
@onready var glow: Sprite2D = $Glow
@onready var sprite: Sprite2D = $Sprite2D

var _config: ProjectileConfigScript
var _source: Node2D
var _target: Node2D
var _team: int = 0
var _velocity := Vector2.ZERO
var _destination := Vector2.ZERO
var _life_left := 0.0
var _done := false
var _trail_time := 0.0
var _flame_base_scale := Vector2.ONE
var _tail_base_scale := Vector2.ONE


func _ready() -> void:
	# Projectiles are visual/data objects, not physics colliders.
	monitoring = false
	monitorable = false
	_flame_base_scale = flame.scale
	_tail_base_scale = tail.scale


func setup(config: ProjectileConfigScript, source: Node2D, target: Node2D) -> void:
	_config = config
	_source = source
	_target = target

	if source != null:
		var source_team = source.get("team")
		if source_team != null:
			_team = int(source_team)

	if config == null:
		queue_free()
		return

	if config.image != null:
		sprite.texture = config.image
		sprite.scale = config.image_scale

	_life_left = config.lifetime
	_destination = global_position + Vector2.RIGHT * 1000.0

	var direction := Vector2.RIGHT
	if target != null and is_instance_valid(target):
		_destination = target.global_position
		var to_target := _destination - global_position
		if to_target.length_squared() > 0.01:
			direction = to_target.normalized()

	_velocity = direction * config.flight_speed
	rotation = _velocity.angle()
	_trail_time = 0.0


func _physics_process(delta: float) -> void:
	if _done or _config == null:
		return

	_update_trail(delta)
	_life_left -= delta
	if _life_left <= 0.0:
		_expire()
		return

	if _config.homing and _target != null and is_instance_valid(_target):
		if _target.has_method("is_alive") and _target.is_alive():
			_destination = _target.global_position
			var to_target := _destination - global_position
			if to_target.length_squared() > 0.01:
				_velocity = to_target.normalized() * _config.flight_speed

	var step := _velocity * delta
	var to_destination := _destination - global_position
	if to_destination.length() <= maxf(ARRIVAL_RADIUS, step.length()):
		global_position = _destination
		rotation = _velocity.angle()
		_detonate()
		return

	global_position += step
	rotation = _velocity.angle()


func _update_trail(delta: float) -> void:
	_trail_time += delta
	var frequency := maxf(_config.trail_frequency, 0.0)
	var wave := 0.0
	if frequency > 0.0:
		wave = sin(_trail_time * TAU * frequency)

	flame.scale = _flame_base_scale * (0.9 + 0.15 * wave)
	var flame_color := flame.modulate
	flame_color.a = 0.55 + 0.2 * wave
	flame.modulate = flame_color

	tail.scale = _tail_base_scale * (0.85 + 0.2 * wave)
	var tail_color := tail.modulate
	tail_color.a = 0.4 + 0.25 * wave
	tail.modulate = tail_color

	var glow_color := glow.modulate
	glow_color.a = 0.45 + 0.1 * wave
	glow.modulate = glow_color


## End behavior: direct damage to the ordered target (if it is still at the
## arrival point) plus optional area damage. Nothing happens to units the
## projectile flew past on the way.
func _detonate() -> void:
	if _done:
		return
	_done = true

	var direct_damage := _config.direct_damage
	if direct_damage <= 0.0:
		direct_damage = _config.damage

	if direct_damage > 0.0 and _target != null and is_instance_valid(_target):
		if _target.has_method("is_alive") and _target.is_alive():
			var target_team = _target.get("team")
			if target_team != null and int(target_team) != _team:
				if _target.global_position.distance_to(global_position) <= 48.0:
					_target.take_damage(direct_damage, _team)

	var exclude: Node = null
	if is_instance_valid(_target):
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

	for unit in get_tree().get_nodes_in_group("units"):
		if unit == exclude:
			continue
		if not is_instance_valid(unit) or not unit.has_method("is_alive") or not unit.is_alive():
			continue
		var unit_team = unit.get("team")
		if unit_team == null or int(unit_team) == _team:
			continue
		if unit.global_position.distance_to(origin) <= _config.area_radius:
			unit.take_damage(_config.area_damage, _team)
