extends Node

## Global player economy state.
## Tracks credits plus any custom resources defined by [global_resource*] INIs.

signal credits_changed(credits: int)
signal resources_changed

const STARTING_CREDITS := 500
const EPSILON := 0.0001
const DIFFICULTY_ORDER := ["easy", "normal", "hard", "nightmare"]

# Pre-game match configuration (set in the lobby before starting the map).
var starting_credits: int = STARTING_CREDITS
var difficulty_id: String = "normal"

var credits: int = STARTING_CREDITS
var resources: Dictionary = {"credits": float(STARTING_CREDITS)}


func get_difficulty_name(id: String) -> String:
	match id:
		"easy":
			return "简单"
		"hard":
			return "困难"
		"nightmare":
			return "极难"
		_:
			return "普通"


func get_difficulty_config(id: String = "") -> Dictionary:
	var key := id if not id.is_empty() else difficulty_id
	match key:
		"easy":
			return {
				"id": "easy",
				"name": "简单",
				"description": "敌方初始资金 300 · 经济 ×0.7 · 进攻规模要求高",
				"starting_credits": 300.0,
				"income_multiplier": 0.7,
				"decision_interval": 1.5,
				"builder_target": 1,
				"collector_target": 1,
				"arsenal_target": 1,
				"attack_threshold": 8,
			}
		"hard":
			return {
				"id": "hard",
				"name": "困难",
				"description": "敌方初始资金 1000 · 经济 ×1.35 · 建造与进攻更快",
				"starting_credits": 1000.0,
				"income_multiplier": 1.35,
				"decision_interval": 0.75,
				"builder_target": 2,
				"collector_target": 3,
				"arsenal_target": 2,
				"attack_threshold": 4,
			}
		"nightmare":
			return {
				"id": "nightmare",
				"name": "极难",
				"description": "敌方初始资金 1500 · 经济 ×1.8 · 极速扩张与进攻",
				"starting_credits": 1500.0,
				"income_multiplier": 1.8,
				"decision_interval": 0.5,
				"builder_target": 3,
				"collector_target": 3,
				"arsenal_target": 3,
				"attack_threshold": 3,
			}
		_:
			return {
				"id": "normal",
				"name": "普通",
				"description": "敌方初始资金 600 · 经济 ×1.0 · 标准节奏",
				"starting_credits": 600.0,
				"income_multiplier": 1.0,
				"decision_interval": 1.0,
				"builder_target": 2,
				"collector_target": 2,
				"arsenal_target": 2,
				"attack_threshold": 5,
			}


func _ready() -> void:
	reset_resources(float(STARTING_CREDITS))


func reset_resources(start_credits: float = float(STARTING_CREDITS)) -> void:
	resources.clear()
	resources["credits"] = maxf(0.0, start_credits)
	credits = int(floor(resources["credits"]))
	credits_changed.emit(credits)
	resources_changed.emit()


func reset_credits(amount: int = STARTING_CREDITS) -> void:
	resources["credits"] = float(maxi(0, amount))
	credits = maxi(0, amount)
	credits_changed.emit(credits)
	resources_changed.emit()


func get_resource(resource_id: String) -> float:
	return float(resources.get(resource_id, 0.0))


func add_resource(resource_id: String, amount: float) -> void:
	if resource_id.is_empty() or is_zero_approx(amount):
		return
	resources[resource_id] = maxf(0.0, get_resource(resource_id) + amount)
	_notify_resource_change(resource_id)


func add_resources(amounts: Dictionary) -> void:
	var credits_changed_flag := false
	for resource_id in amounts.keys():
		var key := str(resource_id)
		var amount := float(amounts[resource_id])
		if key.is_empty() or is_zero_approx(amount):
			continue
		resources[key] = maxf(0.0, get_resource(key) + amount)
		if key == "credits":
			credits_changed_flag = true
	if credits_changed_flag:
		credits = int(floor(get_resource("credits")))
		credits_changed.emit(credits)
	resources_changed.emit()


func can_afford_resources(cost: Dictionary) -> bool:
	for resource_id in cost.keys():
		var amount := float(cost[resource_id])
		if amount > 0.0 and get_resource(str(resource_id)) + EPSILON < amount:
			return false
	return true


func spend_resources(cost: Dictionary) -> bool:
	if not can_afford_resources(cost):
		return false

	var credits_changed_flag := false
	for resource_id in cost.keys():
		var key := str(resource_id)
		var amount := float(cost[resource_id])
		if amount <= 0.0:
			continue
		resources[key] = maxf(0.0, get_resource(key) - amount)
		if key == "credits":
			credits_changed_flag = true

	if credits_changed_flag:
		credits = int(floor(get_resource("credits")))
		credits_changed.emit(credits)
	resources_changed.emit()
	return true


func scale_cost(cost: Dictionary, multiplier: float) -> Dictionary:
	var result: Dictionary = {}
	for resource_id in cost.keys():
		result[str(resource_id)] = float(cost[resource_id]) * multiplier
	return result


## How many times a per-round cost can be paid with current resources.
func affordable_rounds(cost_per_round: Dictionary, max_rounds: int) -> int:
	if cost_per_round.is_empty():
		return max_rounds
	var rounds := max_rounds
	for resource_id in cost_per_round.keys():
		var amount := float(cost_per_round[resource_id])
		if amount <= 0.0:
			continue
		var available := get_resource(str(resource_id))
		rounds = mini(rounds, int(floor((available + EPSILON) / amount)))
	return maxi(rounds, 0)


func add_credits(amount: int) -> void:
	add_resource("credits", float(amount))


func spend_credits(amount: int) -> bool:
	return spend_resources({"credits": float(amount)})


func can_afford(amount: int) -> bool:
	return get_resource("credits") + EPSILON >= float(amount)


func _notify_resource_change(resource_id: String) -> void:
	if resource_id == "credits":
		credits = int(floor(get_resource("credits")))
		credits_changed.emit(credits)
	resources_changed.emit()