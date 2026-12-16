class_name ProjectileConfig
extends Resource

## Everything a projectile needs, loaded from a [projectile_NAME] INI section.
## If direct_damage is <= 0, Bullet falls back to `damage`.

@export_group("Motion")
@export var flight_speed: float = 900.0
@export var target_speed: float = 0.0
@export var target_speed_acceleration: float = 0.0
@export var lifetime: float = 2.0
@export var homing: bool = true
@export var target_ground: bool = false
@export var instant: bool = false
@export var turn_speed: float = 0.0
@export var target_ground_spread: float = 0.0
@export var speed_spread: float = 0.0

@export_group("Damage")
@export var damage: float = 10.0
@export var direct_damage: float = 10.0
@export var area_damage: float = 0.0
@export var area_radius: float = 0.0
@export var explode_on_expire: bool = false
@export var area_damage_no_falloff: bool = false
@export var area_radius_from_edge: bool = false
@export var area_ignore_units_closer_than: float = 0.0
@export var building_damage_multiplier: float = 1.0
@export var shield_damage_multiplier: float = 1.0
@export var shield_deflection_multiplier: float = 1.0
@export var hull_damage_multiplier: float = 1.0
@export var armour_ignore_amount: float = 0.0
@export var friendly_fire: String = "false"
@export var push_force: float = 0.0
@export var push_velocity: float = 0.0
@export var mutators: Array = []

@export_group("Trail")
@export var trail_enabled: bool = false
## Flicker frequency of the exhaust/trail sprites, in Hz.
@export var trail_frequency: float = 18.0

@export_group("Visuals")
@export var color: Color = Color(1.0, 0.85, 0.55, 1.0)
@export var light_color: Color = Color(1.0, 0.8, 0.4, 1.0)
@export var light_size: float = 0.0
@export var draw_size: float = 1.0
@export var invisible: bool = false
## Optional projectile sprite; loaded from the unit INI's [projectile_N].
@export var image: Texture2D
@export var image_scale: Vector2 = Vector2.ONE