extends Node

## Minimal enemy AI.
##
## The unit's shared combat state machine already handles:
##   - acquiring the nearest enemy inside attack range
##   - stopping, aiming, warm-up, cooldown and firing
## This component only enables that state machine for non-player units.
## Future AI (patrol, chase, retreat, focus fire) belongs here.

@export var enabled := true


func _ready() -> void:
	var unit := get_parent()
	if unit == null:
		return
	unit.set("player_controlled", false)
	unit.set("ai_enabled", enabled)