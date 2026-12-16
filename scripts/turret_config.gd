class_name TurretConfig
extends Resource

## Turret behaviour. A turret owns exactly one projectile config.
## Angles are relative to the hull, in degrees.

const ProjectileConfigScript := preload("res://scripts/projectile_config.gd")

@export var rotation_speed: float = 4.0
@export var fire_interval: float = 1.0
@export var attack_range: float = 300.0
@export var min_range: float = 0.0
@export var angle_limited: bool = false
@export var min_angle_deg: float = -180.0
@export var max_angle_deg: float = 180.0
@export var projectile: ProjectileConfigScript
@export var warmup_time: float = 0.15
@export var show_range: bool = true
@export var can_attack_air: bool = false
@export var can_attack_land: bool = true
@export var can_attack_water: bool = false

@export_group("Recoil")
## Maximum backward sprite offset in pixels.
@export var recoil_max_distance: float = 8.0
## How fast the turret kicks backward, in pixels per second.
@export var recoil_back_speed: float = 80.0
## How fast the turret returns to its mount, in pixels per second.
@export var recoil_recover_speed: float = 50.0