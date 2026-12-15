class_name ProjectileConfig
extends Resource

## Everything a projectile needs. Config lives on the turret that fires it.
## If direct_damage is <= 0, Bullet falls back to `damage`.

@export var flight_speed: float = 900.0
@export var damage: float = 10.0
@export var lifetime: float = 2.0
@export var explode_on_expire: bool = false
@export var direct_damage: float = 10.0
@export var area_damage: float = 0.0
@export var area_radius: float = 0.0
@export var homing: bool = true

@export_group("Trail")
## Flicker frequency of the exhaust/trail sprites, in Hz. 0 disables flicker.
@export var trail_frequency: float = 18.0

@export_group("Visuals")
## Optional projectile sprite; loaded from the unit INI's [projectile_1].
@export var image: Texture2D
@export var image_scale: Vector2 = Vector2.ONE