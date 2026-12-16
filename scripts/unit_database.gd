extends Node

## Loads per-unit INI definitions from the mod packages enabled in ModManager.
##
## Each unit/building is a standalone INI with [core], [graphics], [attack],
## [turret_1], [projectile_1] and [movement] sections. No per-unit .tscn is
## required: UnitDB creates the runtime CharacterBody2D and unit.gd builds the
## sprites, turret, muzzle, beam and collision shape from the INI.
##
## Resource definitions use a [global_resource] (or [resource]) section and
## configure the HUD name, colour and visibility.

const MODS_ROOT := "res://mods"
const UNIT_SCENE_PATH := "res://Unit.tscn"
const CELL_SIZE := 40.0

var _units: Dictionary = {}
var _resources: Dictionary = {}
var _overrides: Dictionary = {}
var _texture_cache: Dictionary = {}
var _preview_cache: Dictionary = {}
var _turret_cache: Dictionary = {}


func _ready() -> void:
	# ModManager may be listed before or after UnitDB in project autoloads.
	if get_node_or_null("/root/ModManager") != null:
		reload()
	else:
		call_deferred("reload")


func reload() -> void:
	_units.clear()
	_resources.clear()
	_overrides.clear()
	_texture_cache.clear()
	_preview_cache.clear()
	_turret_cache.clear()

	var roots: Array = []
	var mod_manager := get_node_or_null("/root/ModManager")
	if mod_manager != null and mod_manager.has_method("get_enabled_package_paths"):
		roots = mod_manager.get_enabled_package_paths()
	else:
		roots = [MODS_ROOT]

	for path in roots:
		var root_path := str(path)
		_scan_dir(root_path, root_path)

	if _units.is_empty():
		push_error("UnitDB: no unit INI files found in enabled mod packages")


# --- scanning ---------------------------------------------------------------

func _scan_dir(path: String, package_root: String) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		return

	dir.list_dir_begin()
	var entry := dir.get_next()
	while not entry.is_empty():
		if entry.begins_with("."):
			entry = dir.get_next()
			continue
		var full_path := path.path_join(entry)
		if dir.current_is_dir():
			_scan_dir(full_path, package_root)
		else:
			var ext := entry.get_extension().to_lower()
			if ext == "ini" or ext == "template":
				_load_ini(full_path, package_root)
		entry = dir.get_next()
	dir.list_dir_end()


func _load_ini(path: String, package_root: String) -> void:
	var sections := _parse_ini(path)
	if sections.is_empty():
		return

	# Named global resources such as [global_resource_population].
	for section_name in sections.keys():
		if str(section_name).begins_with("global_resource_"):
			var resource_id := str(section_name).substr("global_resource_".length())
			_register_resource(sections[section_name], path, resource_id)

	var has_unit := sections.has("core")
	if sections.has("global_resource"):
		_register_resource(sections["global_resource"], path)
		if not has_unit:
			return
	if sections.has("resource"):
		_register_resource(sections["resource"], path)
		if not has_unit:
			return
	if not has_unit:
		return

	# dont_load marks templates / test definitions that must not register.
	if _as_bool(sections["core"].get("dont_load", false)):
		return

	sections = _resolve_copy_from(sections, path, package_root, [path])

	var core: Dictionary = sections.get("core", {})
	if _as_bool(core.get("dont_load", false)):
		return

	var unit_id := str(core.get("name", path.get_file().get_basename())).strip_edges()
	if unit_id.is_empty():
		unit_id = path.get_file().get_basename()
	if _units.has(unit_id):
		push_warning("UnitDB: duplicate unit '%s' at %s" % [unit_id, path])

	var unit_record := _build_unit_record(unit_id, sections, path)
	unit_record["ini_name"] = unit_id
	_units[unit_id] = unit_record

	# overrideAndReplace: make this definition take over one or more existing
	# unit/building IDs (e.g. "overrideAndReplace: builder, combatEngineer").
	# The original IDs keep being used by the map, production lists and build
	# lists, so they now resolve to the overriding unit's data.
	var override_targets := _split_copy_from(core.get("overrideAndReplace", ""))
	for target_id in override_targets:
		var target := str(target_id)
		if target.is_empty() or target == unit_id:
			continue
		var override_record := unit_record.duplicate(true)
		override_record["id"] = target
		override_record["name"] = target
		override_record["ini_name"] = unit_id
		override_record["overridden_by"] = unit_id
		_units[target] = override_record
		_overrides[target] = unit_id


# --- copyFrom / templates ---------------------------------------------------

func _resolve_copy_from(
	sections: Dictionary,
	path: String,
	package_root: String,
	stack: Array
) -> Dictionary:
	var result := _copy_sections(sections)
	if not result.has("core"):
		return result

	var core: Dictionary = result["core"]

	# File-level copyFrom in [core] (e.g. copyFrom: smallSubSea_common.ini).
	if core.has("copyFrom"):
		for token in _split_copy_from(core["copyFrom"]):
			var source_path := _find_copy_file(token, path, package_root)
			if source_path.is_empty() or stack.has(source_path):
				continue
			var source_sections := _parse_ini(source_path)
			if source_sections.is_empty():
				continue
			source_sections = _resolve_copy_from(
				source_sections, source_path, package_root, stack + [source_path]
			)
			_merge_sections(result, source_sections)
		result["core"].erase("copyFrom")

	# Section-level copyFrom (e.g. [turret_2] copyFrom: 1, [projectile_2] copyFrom: sweep).
	for section_name in result.keys():
		if section_name == "core":
			continue
		var section = result[section_name]
		if not (section is Dictionary) or not section.has("copyFrom"):
			continue

		var token := str(section["copyFrom"]).strip_edges()
		section.erase("copyFrom")
		if token.is_empty() or token.to_upper() == "NONE":
			continue

		var prefix := ""
		var split_index := str(section_name).find("_")
		if split_index > 0:
			prefix = str(section_name).substr(0, split_index + 1)

		var candidates: Array = []
		if not prefix.is_empty():
			candidates.append(prefix + token)
		candidates.append(token)
		for candidate in candidates:
			if candidate == section_name or not result.has(candidate):
				continue
			if result[candidate] is Dictionary:
				_merge_section_defaults(section, result[candidate])
				break

	return result


func _split_copy_from(value) -> Array:
	var text := str(value).strip_edges()
	if text.begins_with("\"\"\"") and text.ends_with("\"\"\""):
		text = text.substr(3, text.length() - 6)
	var result: Array = []
	for part in text.replace("\n", ",").split(",", false):
		var token := part.strip_edges()
		if token.is_empty():
			continue
		if token.to_upper().begins_with("ROOT:"):
			token = token.substr(5).strip_edges()
		if token.to_upper() == "NONE":
			continue
		result.append(token)
	return result


func _find_copy_file(token: String, current_path: String, package_root: String) -> String:
	var normalized := token.replace("\\", "/")
	if FileAccess.file_exists(normalized):
		return normalized

	var dir := current_path.get_base_dir()
	for _i in range(16):
		var candidate := dir.path_join(normalized)
		if FileAccess.file_exists(candidate):
			return candidate
		if dir == package_root:
			break
		var parent := dir.get_base_dir()
		if parent == dir:
			break
		dir = parent

	var root_candidate := package_root.path_join(normalized)
	if FileAccess.file_exists(root_candidate):
		return root_candidate
	return ""


func _copy_sections(sections: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for section_name in sections.keys():
		var source = sections[section_name]
		if source is Dictionary:
			result[section_name] = source.duplicate()
	return result


func _merge_sections(target: Dictionary, source: Dictionary) -> void:
	for section_name in source.keys():
		var source_section = source[section_name]
		if not (source_section is Dictionary):
			continue
		if not target.has(section_name) or not (target[section_name] is Dictionary):
			var copy_section: Dictionary = {}
			for key in source_section.keys():
				if section_name == "core" and str(key).to_lower() in ["copyfrom", "dont_load", "overrideandreplace"]:
					continue
				copy_section[key] = source_section[key]
			target[section_name] = copy_section
			continue
		var target_section: Dictionary = target[section_name]
		for key in source_section.keys():
			if section_name == "core" and str(key).to_lower() in ["copyfrom", "dont_load", "overrideandreplace"]:
				continue
			if not target_section.has(key):
				target_section[key] = source_section[key]


func _merge_section_defaults(target: Dictionary, source: Dictionary) -> void:
	for key in source.keys():
		if str(key).to_lower() == "copyfrom":
			continue
		if not target.has(key):
			target[key] = source[key]


func _parse_ini(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("UnitDB: cannot open %s" % path)
		return {}

	var sections: Dictionary = {}
	var current := ""
	while not file.eof_reached():
		var line := file.get_line().strip_edges()
		if line.is_empty() or line.begins_with("#") or line.begins_with(";"):
			continue
		if line.begins_with("[") and line.ends_with("]"):
			current = line.substr(1, line.length() - 2).strip_edges()
			if not sections.has(current):
				sections[current] = {}
			continue
		if current.is_empty():
			continue

		var colon := line.find(":")
		var equals := line.find("=")
		var split := -1
		if colon >= 0 and (equals < 0 or colon < equals):
			split = colon
		elif equals >= 0:
			split = equals
		if split <= 0:
			continue

		var key := line.substr(0, split).strip_edges()
		var value := line.substr(split + 1).strip_edges()
		if value.length() >= 2 and value.begins_with("\"") and value.ends_with("\""):
			value = value.substr(1, value.length() - 2)
		sections[current][key] = value

	return sections


func _build_unit_record(unit_id: String, sections: Dictionary, path: String) -> Dictionary:
	var core: Dictionary = sections.get("core", {})
	var graphics: Dictionary = sections.get("graphics", {})
	var movement: Dictionary = sections.get("movement", {})
	var attack: Dictionary = sections.get("attack", {})
	var dir := path.get_base_dir()

	var data: Dictionary = {}
	for key in core.keys():
		data[key] = core[key]

	data["id"] = unit_id
	data["name"] = unit_id
	var display_name_value := str(core.get("displayName", ""))
	if display_name_value.is_empty():
		display_name_value = str(core.get("displayText_zh", ""))
	if display_name_value.is_empty():
		display_name_value = str(core.get("displayText", core.get("display_name", unit_id)))
	data["display_name"] = display_name_value

	var description_value := str(core.get("displayDescription_zh", ""))
	if description_value.is_empty():
		description_value = str(core.get("displayDescription", core.get("description", "")))
	data["description"] = description_value

	var cost_resources := _parse_resource_amounts(core.get("price", 0))
	data["cost_resources"] = cost_resources
	data["price"] = int(cost_resources.get("credits", 0.0))

	data["energy_max"] = _as_float(core.get("energyMax", 0.0))
	# Original energyRegen is per logic frame; convert to per second for this game.
	data["energy_regen"] = _as_float(core.get("energyRegen", 0.0)) * 60.0
	data["energy_regen_when_recharging"] = _as_float(core.get("energyRegenWhenRecharging", 0.0)) * 60.0
	data["energy_start_pct"] = _as_float(core.get("energyStartingPercentage", 1.0))
	data["energy_needs_full"] = _as_bool(core.get("energyNeedsToRechargeToFull", false))
	data["energy_display_name"] = str(core.get("energyDisplayName", "能量"))
	data["maxHp"] = _as_float(core.get("maxHp", 100.0))
	data["mass"] = _as_float(core.get("mass", 100.0))
	data["armour"] = _as_float(core.get("armour", 0.0))
	data["armour_min_damage"] = _as_float(core.get("armourMinDamageToKeep", 1.0))
	data["max_shield"] = _as_float(core.get("maxShield", 0.0))
	data["shield_regen"] = _as_float(core.get("shieldRegen", 0.0))
	data["start_shield_at_zero"] = _as_bool(core.get("startShieldAtZero", false))
	data["regen_rate"] = _as_float(core.get("regenRate", core.get("selfRegenRate", 0.0)))
	data["show_on_minimap"] = _as_bool(core.get("showOnMinimap", true))
	data["is_unselectable"] = _as_bool(core.get("isUnselectable", false))
	data["is_locked"] = _as_bool(core.get("isLocked", false))
	var speed_value := _as_float(movement.get("maxSpeed", 0.0))
	if speed_value <= 0.0 and movement.has("moveSpeed"):
		speed_value = _as_float(movement.get("moveSpeed")) * 60.0
	if speed_value <= 0.0:
		speed_value = _as_float(core.get("speed", 0.0))
	data["speed"] = speed_value
	data["isBuilding"] = _as_bool(core.get("isBuilding", false))
	data["isBuilder"] = _as_bool(core.get("isBuilder", false))
	data["canAttack"] = _as_bool(core.get("canAttack", attack.get("canAttack", false)))
	data["can_attack_land"] = _as_bool(attack.get("canAttackLandUnits", true))
	data["can_attack_air"] = _as_bool(attack.get("canAttackFlyingUnits", false))
	data["can_attack_water"] = _as_bool(attack.get("canAttackUnderwaterUnits", false))
	data["canBuild"] = str(core.get("canBuild", ""))
	var build_entries: Array = []
	var build_order := 0
	var raw_can_build := _split_list(core.get("canBuild", ""))
	if not raw_can_build.is_empty():
		for option in raw_can_build:
			build_entries.append(_make_option_entry(str(option), build_order, {}))
			build_order += 1
	else:
		for section_name in sections.keys():
			if not str(section_name).begins_with("canBuild_"):
				continue
			var build_section = sections[section_name]
			if not (build_section is Dictionary):
				continue
			for option in _split_list(build_section.get("name", "")):
				build_entries.append(_make_option_entry(
					str(option), build_order, build_section, str(section_name)
				))
				build_order += 1
	build_entries.sort_custom(func(a, b):
		var pa := float(a.get("pos", 0.0))
		var pb := float(b.get("pos", 0.0))
		if not is_equal_approx(pa, pb):
			return pa < pb
		return int(a.get("order", 0)) < int(b.get("order", 0))
	)
	data["build_entries"] = build_entries
	var derived_build: Array = []
	for entry in build_entries:
		var option_id := str(entry.get("id", ""))
		if not option_id.is_empty() and not derived_build.has(option_id):
			derived_build.append(option_id)
	data["builder_can_build"] = derived_build
	data["build_speed"] = _parse_duration(core.get("buildSpeed", ""))
	# Three different building areas from the original code table:
	#   footprint             -> collision with units / path blocking
	#   constructionFootprint -> occupancy space that blocks other buildings
	#   displayFootprint      -> visible selection / placement frame
	var footprint_cells := _parse_cell_rect(core.get("footprint", "0,0,0,0"), [0, 0, 0, 0])
	var construction_cells: Array
	if core.has("constructionFootprint"):
		construction_cells = _parse_cell_rect(core.get("constructionFootprint"), footprint_cells)
	elif _cell_rect_is_empty(footprint_cells):
		construction_cells = [0, 0, 0, 0]
	else:
		construction_cells = footprint_cells.duplicate()
	var display_cells: Array
	if core.has("displayFootprint"):
		display_cells = _parse_cell_rect(core.get("displayFootprint"), construction_cells)
	else:
		display_cells = construction_cells.duplicate()
	data["footprint_cells"] = footprint_cells
	data["construction_footprint_cells"] = construction_cells
	data["display_footprint_cells"] = display_cells
	var fp_dims := cell_rect_size(footprint_cells)
	data["footprint"] = maxi(maxi(fp_dims.x, fp_dims.y), 1)
	data["buildRange"] = _as_float(core.get("buildRange", 300.0))
	data["buildRate"] = _as_float(core.get("buildRate", 0.35))
	data["buildContactRange"] = _as_float(core.get("buildContactRange", 80.0))
	data["repairRate"] = _as_float(core.get("repairRate", 40.0))
	data["canProduction"] = _as_bool(core.get("canProduction", false))
	data["producesUnit"] = str(core.get("producesUnit", ""))
	data["productionCost"] = _as_int(core.get("productionCost", 0))
	data["productionInterval"] = _as_float(core.get("productionInterval", 2.0))
	data["canGenerateCredits"] = _as_bool(core.get("canGenerateCredits", false))
	data["generation_credits"] = _as_int(core.get("generation_credits", 0))
	data["generation_delay"] = _as_float(core.get("generation_delay", 1.0))

	var generated := _parse_resource_amounts(core.get("generation_resources", ""))
	if generated.is_empty() and int(data["generation_credits"]) != 0:
		generated["credits"] = float(data["generation_credits"])
	if generated.has("credits"):
		data["generation_credits"] = int(round(float(generated["credits"])))
	if not generated.is_empty():
		data["canGenerateCredits"] = true
		# Original generation_resources ticks every 40 frames by default.
		if not core.has("generation_delay"):
			data["generation_delay"] = 40.0 / 60.0
	data["generation_resources"] = generated
	data["generation_active_expr"] = str(core.get("generation_active", "")).strip_edges()
	# borrowResourcesWhileAlive / WhileBuilt: borrow resources from the global
	# pool while the unit exists (or once a building is finished), returning
	# them on destruction. A borrow value of -1 grants +1 (e.g. beeHomeCount),
	# +1 consumes 1 (e.g. an aircraft taking one plant slot).
	data["borrow_resources_alive"] = _parse_resource_amounts(
		core.get("borrowResourcesWhileAlive", "")
	)
	data["borrow_resources_built"] = _parse_resource_amounts(
		core.get("borrowResourcesWhileBuilt", "")
	)
	data["health_bar_offset_y"] = _as_float(graphics.get("healthBarOffsetY", core.get("healthBarOffsetY", 34.0)))
	data["radius"] = _as_float(core.get("radius", 18.0))
	data["display_radius"] = _as_float(core.get("displayRadius", data["radius"] + 8.0))
	data["ui_target_radius"] = _as_float(
		core.get("uiTargetRadius", data["display_radius"])
	)
	data["building_selection_offset"] = _as_float(core.get("buildingSelectionOffset", 0.0))
	data["building_to_footprint_offset"] = Vector2(
		_as_float(core.get("buildingToFootprintOffsetX", 10.0)),
		_as_float(core.get("buildingToFootprintOffsetY", 10.0))
	)
	data["tags"] = _split_list(core.get("tags", ""))
	data["aliases"] = _split_list(core.get("aliases", core.get("alias", "")))
	data["builtBy"] = _split_list(core.get("builtBy", ""))

	data["attack_range"] = _as_float(attack.get(
		"attackRange", attack.get("maxAttackRange", 300.0)
	))
	data["attack_cooldown"] = _as_float(attack.get(
		"attackCooldown", _as_float(attack.get("shootDelay", 60.0)) / 60.0
	))
	data["attack_damage"] = _as_float(attack.get("attackDamage", 10.0))

	var acceleration_value := _as_float(movement.get("acceleration", -1.0))
	if acceleration_value < 0.0:
		acceleration_value = _as_float(movement.get("moveAccelerationSpeed", 0.16)) * 3600.0
	var deceleration_value := _as_float(movement.get("deceleration", -1.0))
	if deceleration_value < 0.0:
		deceleration_value = _as_float(movement.get("moveDecelerationSpeed", 0.22)) * 3600.0
	var turn_value := _as_float(movement.get("turnSpeed", -1.0))
	if turn_value < 0.0:
		turn_value = _as_float(movement.get("maxTurnSpeed", 0.1)) * 60.0
	data["acceleration"] = acceleration_value
	data["deceleration"] = deceleration_value
	data["turn_speed"] = turn_value
	data["stop_distance"] = _as_float(movement.get("stopDistance", 6.0))

	data["movement_type"] = str(movement.get("movementType", "")).strip_edges().to_upper()
	data["unit_tag"] = _tag_index(data["tags"])
	if int(data["unit_tag"]) == 0:
		if data["movement_type"].contains("WATER"):
			data["unit_tag"] = 2
		elif data["movement_type"].contains("AIR"):
			data["unit_tag"] = 1

	var actions: Array = []
	var action_order := 0
	for section_name in sections.keys():
		if not str(section_name).begins_with("action_"):
			continue
		var action_section = sections[section_name]
		if not (action_section is Dictionary):
			continue
		var convert_to := str(action_section.get("convertTo", "")).strip_edges()
		if convert_to.to_upper() == "NONE":
			convert_to = ""
		var action_text := _localized_value(action_section, "text")
		if action_text.is_empty():
			action_text = str(section_name)
		actions.append({
			"key": str(section_name),
			"text": action_text,
			"description": _normalize_description(_localized_value(action_section, "description")),
			"display_type": str(action_section.get("displayType", "none")).strip_edges().to_lower(),
			"convert_to": convert_to,
			"cost_resources": _parse_resource_amounts(action_section.get("price", "")),
			"build_speed": _parse_duration(action_section.get("buildSpeed", "")),
			"pos": _as_float(action_section.get("pos", 0.0)),
			"order": action_order,
			"is_locked": _parse_action_locked(action_section),
			"is_locked_expr": str(action_section.get("isLocked", "")).strip_edges(),
			"is_locked_message": _localized_value(action_section, "isLockedMessage"),
			"is_locked_alt_expr": str(action_section.get("isLockedAlt", "")).strip_edges(),
			"is_locked_alt_message": _localized_value(action_section, "isLockedAltMessage"),
			"is_locked_alt2_expr": str(action_section.get("isLockedAlt2", "")).strip_edges(),
			"is_locked_alt2_message": _localized_value(action_section, "isLockedAlt2Message"),
			"is_active_expr": str(action_section.get("isActive", "")).strip_edges(),
			"is_visible_expr": str(action_section.get("isVisible", "")).strip_edges(),
			"auto_trigger": str(action_section.get("autoTrigger", "")).strip_edges(),
			"add_resources": _parse_resource_amounts(action_section.get("addResources", "")),
			"add_energy": _as_float(action_section.get("addEnergy", 0.0)),
			"set_resources_logic": str(action_section.get("setResourcesWithLogic", "")).strip_edges(),
			"spawn_units": _split_list(action_section.get("spawnUnits", "")),
			"fire_turret_ground": str(action_section.get("fireTurretXAtGround", "")).strip_edges(),
			"fire_turret_count": _as_int(action_section.get("fireTurretXAtGround_count", 1)),
			"delete_self": _as_bool(action_section.get("deleteSelf", false)),
			"only_one_unit_at_a_time": _as_bool(action_section.get("onlyOneUnitAtATime", false)),
			"always_single_press": _as_bool(action_section.get("alwaysSinglePress", false)),
			"allow_multiple_in_queue": (
				not action_section.has("allowMultipleInQueue")
				or _as_bool(action_section.get("allowMultipleInQueue", true))
			),
			"can_player_cancel": _as_bool(action_section.get("canPlayerCancel", false)),
			"when_building_cannot_move": _as_bool(action_section.get("whenBuilding_cannotMove", false)),
			"gui_build_unit": str(action_section.get("guiBuildUnit", "")).strip_edges(),
			"unit_shown_in_ui": str(action_section.get("unitShownInUI", "")).strip_edges(),
			"ai_disabled": _as_bool(action_section.get("ai_isDisabled", false)),
		})
		action_order += 1
	actions.sort_custom(func(a, b):
		var pa := float(a.get("pos", 0.0))
		var pb := float(b.get("pos", 0.0))
		if not is_equal_approx(pa, pb):
			return pa < pb
		return int(a.get("order", 0)) < int(b.get("order", 0))
	)
	data["actions"] = actions

	var local_resources: Dictionary = {}
	for section_name in sections.keys():
		if str(section_name).begins_with("resource_"):
			var local_id := str(section_name).substr("resource_".length())
			if sections[section_name] is Dictionary:
				local_resources[local_id] = sections[section_name].duplicate()
	data["local_resources"] = local_resources

	data["__sections"] = sections
	data["__dir"] = dir
	return data


func _tag_index(tags: Array) -> int:
	for tag in tags:
		match str(tag).to_upper():
			"AIR", "AIRFORCE":
				return 1
			"WATER", "SEA", "NAVY":
				return 2
	return 0


func _make_option_entry(
	option_id: String,
	order_index: int,
	section: Dictionary,
	section_name: String = ""
) -> Dictionary:
	var pos := _as_float(section.get("pos", 0.0))
	var cost := _parse_resource_amounts(section.get("price", ""))
	return {
		"id": option_id,
		"order": order_index,
		"pos": pos,
		"tech": _as_int(section.get("tech", 1)),
		"force_nano": _as_bool(section.get("forceNano", false)),
		"section": section_name,
		"is_locked_expr": str(section.get("isLocked", "")).strip_edges(),
		"is_locked_message": _localized_value(section, "isLockedMessage"),
		"is_locked_alt_expr": str(section.get("isLockedAlt", "")).strip_edges(),
		"is_locked_alt_message": _localized_value(section, "isLockedAltMessage"),
		"is_locked_alt2_expr": str(section.get("isLockedAlt2", "")).strip_edges(),
		"is_locked_alt2_message": _localized_value(section, "isLockedAlt2Message"),
		"is_visible_expr": str(section.get("isVisible", "")).strip_edges(),
		"cost_resources": cost,
		"add_resources": _parse_resource_amounts(section.get("addResources", "")),
	}


func _localized_value(section: Dictionary, key: String) -> String:
	var result := str(section.get(key, "")).strip_edges()
	var zh := str(section.get(key + "_zh", "")).strip_edges()
	if not zh.is_empty():
		result = zh
	return result


func _normalize_description(text: String) -> String:
	return text.replace("\\n", "\n")


func _register_resource(section: Dictionary, path: String, id_override: String = "") -> void:
	var resource_id := id_override.strip_edges()
	if resource_id.is_empty():
		resource_id = str(section.get("name", path.get_file().get_basename())).strip_edges()
	if resource_id.is_empty():
		resource_id = path.get_file().get_basename()

	var new_priority := _as_float(section.get("priority", 0.0))
	if _resources.has(resource_id):
		var existing_priority := float(_resources[resource_id].get("priority", 0.0))
		if new_priority < existing_priority:
			return

	_resources[resource_id] = {
		"id": resource_id,
		"display_name": str(section.get("displayName", resource_id)),
		"display_name_short": str(section.get("displayNameShort", section.get("displayName", resource_id))),
		"display_color": _parse_color(section.get("displayColor", "#59F2B8"), Color(0.35, 0.95, 0.72)),
		"hidden": _as_bool(section.get("hidden", false)),
		"display_when_zero": _as_bool(section.get("displayWhenZero", false)),
		"display_rounded_down": _as_bool(section.get("displayRoundedDown", false)),
		"priority": _as_float(section.get("priority", 0.0)),
	}


# --- unit getters -----------------------------------------------------------

func get_unit_ids() -> Array:
	return _units.keys()


func get_overrides() -> Dictionary:
	return _overrides.duplicate()


func has_unit(unit_id: String) -> bool:
	return _units.has(unit_id)


func get_data(unit_id: String) -> Dictionary:
	return _units.get(unit_id, {}).duplicate(true)


func get_price(unit_id: String) -> int:
	return int(get_data(unit_id).get("price", 0))


func get_cost_resources(unit_id: String) -> Dictionary:
	var data: Dictionary = _units.get(unit_id, {})
	var cost = data.get("cost_resources", {})
	if cost is Dictionary and not cost.is_empty():
		return cost.duplicate()
	var price := int(data.get("price", 0))
	return {"credits": float(price)} if price > 0 else {}


func get_generation_resources(unit_id: String) -> Dictionary:
	var data: Dictionary = _units.get(unit_id, {})
	var generated = data.get("generation_resources", {})
	return generated.duplicate() if generated is Dictionary else {}


func get_display_name(unit_id: String) -> String:
	var data: Dictionary = _units.get(unit_id, {})
	return str(data.get("display_name", unit_id))


func get_tags(unit_id: String) -> Array:
	return get_data(unit_id).get("tags", []).duplicate()


func get_aliases(unit_id: String) -> Array:
	return get_data(unit_id).get("aliases", []).duplicate()


func get_build_entries(unit_id: String) -> Array:
	var data: Dictionary = _units.get(unit_id, {})
	var raw_entries = data.get("build_entries", [])
	var result: Array = []
	if raw_entries is Array:
		for entry in raw_entries:
			if not (entry is Dictionary):
				continue
			var option_id := str(entry.get("id", ""))
			if option_id.is_empty() or not _units.has(option_id):
				continue
			result.append(entry.duplicate(true))
	return result


func get_build_options(unit_id: String) -> Array:
	var result: Array = []
	for entry in get_build_entries(unit_id):
		var option_id := str(entry.get("id", ""))
		if is_locked(option_id):
			continue
		if not evaluate_logic(null, entry.get("is_visible_expr", ""), true):
			continue
		if evaluate_logic(null, entry.get("is_locked_expr", ""), false):
			continue
		if not result.has(option_id):
			result.append(option_id)
	return result


func is_locked(unit_id: String) -> bool:
	return bool(_units.get(unit_id, {}).get("is_locked", false))


func get_production_entries(unit_id: String) -> Array:
	var data: Dictionary = _units.get(unit_id, {})
	var raw_entries: Array = []
	var raw = data.get("producesUnit", "")
	var listed: Array = []
	if raw is Array:
		for value in raw:
			var text := str(value).strip_edges()
			if not text.is_empty() and not listed.has(text):
				listed.append(text)
	else:
		for part in str(raw).split(",", false):
			var trimmed := part.strip_edges()
			if not trimmed.is_empty() and not listed.has(trimmed):
				listed.append(trimmed)

	if not listed.is_empty():
		var order := 0
		for option in listed:
			raw_entries.append(_make_option_entry(str(option), order, {}))
			order += 1
	else:
		# Original factories/bases define what they produce through [canBuild_*]
		# sections instead of producesUnit. Use those as production options too.
		if bool(data.get("isBuilding", false)) and not bool(data.get("isBuilder", false)):
			var build_entries = data.get("build_entries", [])
			if build_entries is Array:
				for entry in build_entries:
					if entry is Dictionary:
						raw_entries.append(entry.duplicate(true))

	var result: Array = []
	for entry in raw_entries:
		if not (entry is Dictionary):
			continue
		var option_id := str(entry.get("id", ""))
		if option_id.is_empty() or not _units.has(option_id):
			continue
		result.append(entry)
	return result


func get_production_options(unit_id: String) -> Array:
	var filtered: Array = []
	for entry in get_production_entries(unit_id):
		var option_id := str(entry.get("id", ""))
		if is_locked(option_id):
			continue
		if not evaluate_logic(null, entry.get("is_visible_expr", ""), true):
			continue
		if evaluate_logic(null, entry.get("is_locked_expr", ""), false):
			continue
		if not filtered.has(option_id):
			filtered.append(option_id)
	return filtered


func get_actions(unit_id: String) -> Array:
	var data: Dictionary = _units.get(unit_id, {})
	var actions = data.get("actions", [])
	return actions.duplicate(true) if actions is Array else []


func get_action(unit_id: String, action_key: String) -> Dictionary:
	for action in get_actions(unit_id):
		if action is Dictionary and str(action.get("key", "")) == action_key:
			return action
	return {}


# --- action / build availability -------------------------------------------

func evaluate_build_entry(entry: Dictionary, unit) -> Dictionary:
	var result := {
		"visible": true, "usable": false, "locked": false, "reason": ""
	}
	if entry.is_empty():
		result.visible = false
		result.reason = "无效选项"
		return result
	var target_id := str(entry.get("id", ""))
	result.visible = evaluate_logic(unit, entry.get("is_visible_expr", ""), true)
	if not result.visible:
		result.reason = "当前不可见"
		return result

	var locked := evaluate_logic(unit, entry.get("is_locked_expr", ""), false)
	var reason := ""
	if locked:
		reason = str(entry.get("is_locked_message", "")).strip_edges()
		if reason.is_empty():
			reason = "条件未满足"
	else:
		var alt_locked := evaluate_logic(unit, entry.get("is_locked_alt_expr", ""), false)
		if alt_locked:
			locked = true
			reason = str(entry.get("is_locked_alt_message", "")).strip_edges()
			if reason.is_empty():
				reason = "条件未满足"
		else:
			var alt2_locked := evaluate_logic(unit, entry.get("is_locked_alt2_expr", ""), false)
			if alt2_locked:
				locked = true
				reason = str(entry.get("is_locked_alt2_message", "")).strip_edges()
				if reason.is_empty():
					reason = "条件未满足"
	if not locked and is_locked(target_id):
		locked = true
		reason = "该单位已被锁定"

	result.locked = locked
	result.usable = result.visible and not locked
	if not result.usable and reason.is_empty():
		reason = "无法建造"
	result.reason = reason
	return result


func evaluate_action(action: Dictionary, unit) -> Dictionary:
	var result := {
		"visible": true, "usable": false, "locked": false, "active": true,
		"supported": true, "reason": ""
	}
	if action.is_empty():
		result.visible = false
		result.reason = "无效行为"
		return result

	var auto_trigger := str(action.get("auto_trigger", "")).strip_edges()
	if not auto_trigger.is_empty():
		# Auto triggers are background rules, not manual UI actions.
		result.visible = false
		result.reason = "自动触发"
		return result

	result.visible = evaluate_logic(unit, action.get("is_visible_expr", ""), true)
	if not result.visible:
		result.reason = str(action.get("is_locked_message", "")).strip_edges()
		if result.reason.is_empty():
			result.reason = "当前不可见"
		return result

	var locked := evaluate_logic(unit, action.get("is_locked_expr", ""), false)
	var reason := ""
	if locked:
		reason = str(action.get("is_locked_message", "")).strip_edges()
		if reason.is_empty():
			reason = "条件未满足"
	else:
		var alt_locked := evaluate_logic(unit, action.get("is_locked_alt_expr", ""), false)
		if alt_locked:
			locked = true
			reason = str(action.get("is_locked_alt_message", "")).strip_edges()
			if reason.is_empty():
				reason = "条件未满足"
		else:
			var alt2_locked := evaluate_logic(unit, action.get("is_locked_alt2_expr", ""), false)
			if alt2_locked:
				locked = true
				reason = str(action.get("is_locked_alt2_message", "")).strip_edges()
				if reason.is_empty():
					reason = "条件未满足"

	var active := evaluate_logic(unit, action.get("is_active_expr", ""), true)
	if not active and reason.is_empty():
		reason = "当前不可用"

	var convert_to := str(action.get("convert_to", "")).strip_edges()
	var add_res = action.get("add_resources", {})
	var has_rewards: bool = (
		(add_res is Dictionary and not (add_res as Dictionary).is_empty())
		or not is_zero_approx(float(action.get("add_energy", 0.0)))
	)
	var supported := true
	if not convert_to.is_empty():
		if has_unit(convert_to):
			supported = true
		else:
			supported = false
			if reason.is_empty():
				reason = "目标单位不存在"
	else:
		if has_rewards:
			supported = true
		elif not str(action.get("fire_turret_ground", "")).is_empty():
			supported = false
			if reason.is_empty():
				reason = "该行为需要指定目标，当前版本暂未支持"
		elif action.get("spawn_units", []) is Array and not action["spawn_units"].is_empty():
			supported = false
			if reason.is_empty():
				reason = "该行为会生成单位，当前版本暂未支持"
		elif not str(action.get("set_resources_logic", "")).is_empty():
			supported = false
			if reason.is_empty():
				reason = "该行为效果当前版本暂未支持"
		else:
			supported = false
			if reason.is_empty():
				reason = "该行为效果当前版本暂未支持"

	result.locked = locked or not active
	result.active = active
	result.supported = supported
	result.usable = result.visible and not locked and active and supported
	if result.usable:
		reason = ""
	elif reason.is_empty():
		reason = "无法执行"
	result.reason = reason
	return result


## Evaluates simple INI logic strings such as `if self.resource(type="grade") < 2`
## or `if self.energy < 20`. Unknown expressions return `default_result`.
func evaluate_logic(unit, raw_value, default_result: bool) -> bool:
	if raw_value == null:
		return default_result
	if raw_value is bool:
		return raw_value
	var text := str(raw_value).strip_edges()
	if text.is_empty():
		return default_result
	var lower := text.to_lower()
	if lower in ["true", "1", "yes", "on"]:
		return true
	if lower in ["false", "0", "no", "off", "none"]:
		return false
	if lower.begins_with("if "):
		text = text.substr(3).strip_edges()
	elif lower.begins_with("if("):
		text = text.substr(2).strip_edges()

	text = _transform_logic_expression(text, unit)
	if text.is_empty() or text.contains("self."):
		return default_result
	var expression := Expression.new()
	if expression.parse(text) != OK:
		return default_result
	var value = expression.execute([], null, false)
	if expression.has_execute_failed():
		return default_result
	if value is bool:
		return value
	if value is int or value is float:
		return not is_zero_approx(float(value))
	return default_result


func _transform_logic_expression(text: String, unit) -> String:
	var result := text

	var resource_call := RegEx.new()
	resource_call.compile("self\\.resource\\(([^()]*)\\)")
	for _i in range(32):
		var m := resource_call.search(result)
		if m == null:
			break
		var replacement := _eval_resource_condition(unit, m.get_string(1))
		result = result.substr(0, m.get_start()) + replacement + result.substr(m.get_end())

	var resource_prop := RegEx.new()
	resource_prop.compile("self\\.resource\\.([A-Za-z_][A-Za-z0-9_]*)")
	for _i in range(32):
		var m := resource_prop.search(result)
		if m == null:
			break
		var type_name := m.get_string(1)
		var value := _unit_resource_value(unit, type_name)
		result = result.substr(0, m.get_start()) + _format_number_expr(value) + result.substr(m.get_end())

	var value_call := RegEx.new()
	value_call.compile("self\\.(energy|shield|hp|transportingCount)\\(([^()]*)\\)")
	for _i in range(32):
		var m := value_call.search(result)
		if m == null:
			break
		var name := m.get_string(1).to_lower()
		var args := _parse_call_args(m.get_string(2))
		var value := _unit_value_by_name(unit, name)
		var replacement := _eval_value_condition(value, args)
		result = result.substr(0, m.get_start()) + replacement + result.substr(m.get_end())

	var bare_value := RegEx.new()
	bare_value.compile("self\\.(energy|shield|hp)\\b")
	for _i in range(32):
		var m := bare_value.search(result)
		if m == null:
			break
		var name := m.get_string(1).to_lower()
		var value := _unit_value_by_name(unit, name)
		result = result.substr(0, m.get_start()) + _format_number_expr(value) + result.substr(m.get_end())

	var predicate_call := RegEx.new()
	predicate_call.compile("self\\.([A-Za-z_][A-Za-z0-9_]*)\\(([^()]*)\\)")
	for _i in range(32):
		var m := predicate_call.search(result)
		if m == null:
			break
		var pred := m.get_string(1)
		var args := _parse_call_args(m.get_string(2))
		var replacement := "false"
		match pred.to_lower():
			"isattacking":
				replacement = "true" if _unit_predicate(unit, "isattacking") else "false"
			"isunderwater":
				replacement = "true" if _unit_predicate(unit, "isunderwater") else "false"
			"isoverwater":
				replacement = "true" if _unit_predicate(unit, "isoverwater") else "false"
			"isflying":
				replacement = "true" if _unit_predicate(unit, "isflying") else "false"
			"ismoving":
				replacement = "true" if _unit_predicate(unit, "ismoving") else "false"
			"isenergyfull":
				replacement = "true" if _unit_predicate(unit, "isenergyfull") else "false"
			"isenergyempty":
				replacement = "true" if _unit_predicate(unit, "isenergyempty") else "false"
			"isshieldfull":
				replacement = "true" if _unit_predicate(unit, "isshieldfull") else "false"
			"isshieldempty":
				replacement = "true" if _unit_predicate(unit, "isshieldempty") else "false"
			"isatgroundheight", "ground":
				replacement = "true"
			"hasflag":
				replacement = "false"
			"transportingcount":
				replacement = _eval_value_condition(0.0, args)
			_:
				return ""
		result = result.substr(0, m.get_start()) + replacement + result.substr(m.get_end())

	return result


func _eval_resource_condition(unit, raw_args: String) -> String:
	var args := _parse_call_args(raw_args)
	var type_name := _unquote(str(args.get("type", "")))
	if type_name.is_empty():
		return "0"
	var value := _unit_resource_value(unit, type_name)
	return _eval_value_condition(value, args)


func _eval_value_condition(value: float, args: Dictionary) -> String:
	if args.has("lessthan"):
		return "true" if value < _arg_number(args["lessthan"]) else "false"
	if args.has("greaterthan"):
		return "true" if value > _arg_number(args["greaterthan"]) else "false"
	if args.has("equalto"):
		return "true" if is_equal_approx(value, _arg_number(args["equalto"])) else "false"
	if args.has("empty"):
		var want_empty := _as_bool(_unquote(str(args["empty"])))
		var is_empty := is_zero_approx(value)
		return "true" if is_empty == want_empty else "false"
	if args.has("full"):
		var want_full := _as_bool(_unquote(str(args["full"])))
		var is_full := value > 0.0001
		return "true" if is_full == want_full else "false"
	return _format_number_expr(value)


func _parse_call_args(raw_args: String) -> Dictionary:
	var result: Dictionary = {}
	var parts: Array = []
	var current := ""
	var quote := ""
	for i in range(raw_args.length()):
		var ch := raw_args.substr(i, 1)
		if not quote.is_empty():
			current += ch
			if ch == quote:
				quote = ""
			continue
		if ch == "\"" or ch == "'":
			quote = ch
			current += ch
		elif ch == ",":
			parts.append(current)
			current = ""
		else:
			current += ch
	if not current.strip_edges().is_empty():
		parts.append(current)
	for part in parts:
		var text := str(part).strip_edges()
		var split := text.find("=")
		if split <= 0:
			continue
		var key := text.substr(0, split).strip_edges().to_lower()
		var value := _unquote(text.substr(split + 1).strip_edges())
		if not key.is_empty():
			result[key] = value
	return result


func _unquote(text: String) -> String:
	var value := text.strip_edges()
	if value.length() >= 2:
		var first := value.substr(0, 1)
		var last := value.substr(value.length() - 1, 1)
		if (first == "\"" and last == "\"") or (first == "'" and last == "'"):
			return value.substr(1, value.length() - 2).strip_edges()
	return value


func _arg_number(value) -> float:
	return _as_float(_unquote(str(value)))


func _format_number_expr(value: float) -> String:
	if absf(value - roundf(value)) < 0.0001:
		return str(roundi(value))
	return "%.4f" % value


func _unit_resource_value(unit, resource_type: String) -> float:
	var key := resource_type.strip_edges().to_lower()
	if unit != null and is_instance_valid(unit):
		match key:
			"hp":
				return float(unit.get("current_hp"))
			"shield":
				return float(unit.get("current_shield"))
			"energy":
				return float(unit.get("current_energy"))
			"maxhp":
				return float(unit.get("max_hp"))
			"maxshield":
				return float(unit.get("max_shield"))
			"maxenergy":
				return float(unit.get("energy_max"))
		if int(unit.get("team")) != 0:
			return 0.0
	var resources: Dictionary = GameState.resources
	for resource_id in resources.keys():
		if str(resource_id).to_lower() == key:
			return float(resources[resource_id])
	return 0.0


func _unit_value_by_name(unit, name: String) -> float:
	match name:
		"energy":
			return float(unit.get("current_energy")) if unit != null and is_instance_valid(unit) else 0.0
		"shield":
			return float(unit.get("current_shield")) if unit != null and is_instance_valid(unit) else 0.0
		"hp":
			return float(unit.get("current_hp")) if unit != null and is_instance_valid(unit) else 0.0
	return 0.0


func _unit_predicate(unit, name: String) -> bool:
	if unit == null or not is_instance_valid(unit):
		return false
	match name:
		"isattacking":
			if unit.has_method("is_attacking"):
				return bool(unit.call("is_attacking"))
			return false
		"ismoving":
			if unit.has_method("is_moving"):
				return bool(unit.call("is_moving"))
			return false
		"isunderwater":
			if unit.has_method("is_underwater"):
				return bool(unit.call("is_underwater"))
			return false
		"isoverwater":
			if unit.has_method("is_over_water"):
				return bool(unit.call("is_over_water"))
			return false
		"isflying":
			if unit.has_method("is_flying"):
				return bool(unit.call("is_flying"))
			return false
		"isenergyfull":
			var emax := float(unit.get("energy_max"))
			return emax > 0.0 and float(unit.get("current_energy")) >= emax - 0.001
		"isenergyempty":
			return float(unit.get("current_energy")) <= 0.001
		"isshieldfull":
			var smax := float(unit.get("max_shield"))
			return smax > 0.0 and float(unit.get("current_shield")) >= smax - 0.001
		"isshieldempty":
			return float(unit.get("current_shield")) <= 0.001
	return false


func get_production_unit(unit_id: String) -> String:
	var options := get_production_options(unit_id)
	return str(options[0]) if not options.is_empty() else ""


func get_movement(unit_id: String) -> Dictionary:
	var data: Dictionary = _units.get(unit_id, {})
	if data.is_empty():
		return {}
	return {
		"max_speed": float(data.get("speed", 0.0)),
		"acceleration": float(data.get("acceleration", 600.0)),
		"deceleration": float(data.get("deceleration", 800.0)),
		"turn_speed": float(data.get("turn_speed", 6.0)),
		"stop_distance": float(data.get("stop_distance", 6.0)),
	}


func get_graphics(unit_id: String) -> Dictionary:
	var data: Dictionary = _units.get(unit_id, {})
	if data.is_empty():
		return {}
	var sections: Dictionary = data.get("__sections", {})
	var graphics: Dictionary = sections.get("graphics", {})
	var dir := str(data.get("__dir", ""))
	var image_path := _resolve_path(dir, graphics.get("image", ""))
	var frames := _as_int(graphics.get("total_frames", graphics.get("totalFrames", 1)))
	if graphics.has("frame_width"):
		var pre_tex := get_texture(image_path)
		var frame_w := _as_float(graphics.get("frame_width"))
		if pre_tex != null and frame_w > 0.0:
			frames = maxi(1, int(float(pre_tex.get_width()) / frame_w))
	frames = maxi(frames, 1)

	var image_scale := _as_float(graphics.get("imageScale", 1.0))
	var scale_to := _as_float(graphics.get("scaleImagesTo", 0.0))
	if scale_to > 0.0:
		var body_tex := get_texture(image_path)
		if body_tex != null:
			var frame_width_px := float(body_tex.get_width()) / float(frames)
			if frame_width_px > 0.0:
				image_scale = (scale_to / frame_width_px) * image_scale

	var default_frame := _as_int(graphics.get("default_frame", graphics.get("frame", 0)))
	var idle_start := _as_int(graphics.get("animation_idle_start", 0))
	var idle_end := _as_int(graphics.get("animation_idle_end", 0))
	var idle_speed := _as_float(graphics.get("animation_idle_speed", 8.0))
	var idle_pingpong := _as_bool(graphics.get("animation_idle_pingpong", false))
	var moving_start := _as_int(graphics.get("animation_moving_start", 0))
	var moving_end := _as_int(graphics.get(
		"animation_moving_end", maxi(frames - 1, 0)
	))
	var moving_speed := _as_float(graphics.get("animation_moving_speed", 8.0))
	var shadow_raw := str(graphics.get("image_shadow", "")).strip_edges()
	var shadow_path := ""
	if not shadow_raw.is_empty() and shadow_raw.to_upper() != "NONE" and shadow_raw.to_upper() != "AUTO":
		shadow_path = _resolve_path(dir, shadow_raw)
	var shadow_mode := "none"
	if shadow_raw.to_upper() == "AUTO":
		shadow_mode = "auto"
	elif not shadow_path.is_empty():
		shadow_mode = "image"

	var default_turret_path := _resolve_path(
		dir, graphics.get("image_turret", graphics.get("imageTurret", ""))
	)
	var turret_target_width := _as_float(graphics.get("scaleTurretImagesTo", 0.0))
	var turret_scale_multiplier := _as_float(graphics.get("turretImageScale", 1.0))
	var turret_default_scale := _compute_turret_scale(
		default_turret_path, turret_target_width, turret_scale_multiplier
	)
	var legacy_turret: Dictionary = sections.get("turret_1", sections.get("turret", {}))
	var legacy_muzzle_x := _as_float(graphics.get("muzzleOffsetX", legacy_turret.get("muzzleOffsetX", 0.0)))
	var legacy_muzzle_y := _as_float(graphics.get("muzzleOffsetY", legacy_turret.get("muzzleOffsetY", -20.0)))

	return {
		"image": image_path,
		"image_back": _resolve_path(dir, graphics.get("image_back", "")),
		"image_wreak": _resolve_path(dir, graphics.get("image_wreak", graphics.get("imageWreck", ""))),
		"image_scale": image_scale,
		"frames": frames,
		"frame": clampi(default_frame, 0, frames - 1),
		"idle_start": clampi(idle_start, 0, frames - 1),
		"idle_end": clampi(idle_end, 0, frames - 1),
		"idle_speed": idle_speed,
		"idle_pingpong": idle_pingpong,
		"anim_start": clampi(moving_start, 0, frames - 1),
		"anim_end": clampi(moving_end, 0, frames - 1),
		"anim_speed": moving_speed,
		"offset": Vector2(
			_as_float(graphics.get("image_offsetX", graphics.get("offsetX", 0.0))),
			_as_float(graphics.get("image_offsetY", graphics.get("offsetY", 0.0)))
		),
		"shadow_mode": shadow_mode,
		"shadow_image": shadow_path,
		"shadow_offset": Vector2(
			_as_float(graphics.get("shadowOffsetX", 0.0)),
			_as_float(graphics.get("shadowOffsetY", 0.0))
		),
		"image_top": _resolve_path(dir, graphics.get("image_top", graphics.get("imageTop", ""))),
		"top_scale": _as_float(graphics.get("topImageScale", 1.0)),
		"top_offset": Vector2(
			_as_float(graphics.get("topOffsetX", 0.0)),
			_as_float(graphics.get("topOffsetY", 0.0))
		),
		"image_turret": default_turret_path,
		"turret_scale": turret_default_scale,
		"turret_offset": Vector2(
			_as_float(graphics.get("turretOffsetX", legacy_turret.get("x", 0.0))),
			_as_float(graphics.get("turretOffsetY", legacy_turret.get("y", 0.0)))
		),
		"muzzle_offset": Vector2(legacy_muzzle_x, legacy_muzzle_y),
		"radius": float(data.get("radius", 18.0)),
		"health_bar_offset_y": float(data.get("health_bar_offset_y", 34.0)),
		"build_beam": _resolve_path(dir, graphics.get("buildBeam", "")),
		"build_beam_color": _parse_color(graphics.get("buildBeamColor", "#66FFCCCC"), Color(0.4, 1.0, 0.8, 0.8)),
		"build_beam_width": _as_float(graphics.get("buildBeamWidth", 6.0)),
	}


func _compute_turret_scale(path: String, target_width: float, multiplier: float) -> float:
	if target_width <= 0.0 or path.is_empty():
		return multiplier
	var tex := get_texture(path)
	if tex == null or tex.get_width() <= 0:
		return multiplier
	return (target_width / float(tex.get_width())) * multiplier


func get_turrets(unit_id: String) -> Array:
	if _turret_cache.has(unit_id):
		return _turret_cache[unit_id].duplicate(true)
	var data: Dictionary = _units.get(unit_id, {})
	if data.is_empty():
		return []
	var sections: Dictionary = data.get("__sections", {})
	var attack: Dictionary = sections.get("attack", {})
	var graphics: Dictionary = sections.get("graphics", {})
	var dir := str(data.get("__dir", ""))
	var graphics_info := get_graphics(unit_id)

	var default_turret_image := str(graphics_info.get("image_turret", ""))
	var turret_target_width := _as_float(graphics.get("scaleTurretImagesTo", 0.0))
	var turret_scale_multiplier := _as_float(graphics.get("turretImageScale", 1.0))
	var default_turret_scale := float(graphics_info.get("turret_scale", 1.0))

	var projectile_keys: Array = []
	for k in sections.keys():
		if str(k) == "projectile" or str(k).begins_with("projectile_"):
			projectile_keys.append(str(k))

	var turret_keys: Array = []
	for k in sections.keys():
		var ks := str(k)
		if ks == "turret" or ks.begins_with("turret_"):
			turret_keys.append(ks)

	var result: Array = []
	for key in turret_keys:
		var sec: Dictionary = sections[key]
		if not (sec is Dictionary):
			continue
		var img_raw := str(sec.get("image", "")).strip_edges()
		var image_path := default_turret_image
		if sec.has("image") and not img_raw.is_empty() and img_raw.to_upper() != "NONE":
			image_path = _resolve_path(dir, img_raw)
		var image_scale := default_turret_scale
		if sec.has("image") and image_path != default_turret_image:
			image_scale = _compute_turret_scale(
				image_path, turret_target_width, turret_scale_multiplier
			)
		if not sec.has("image") and not default_turret_image.is_empty():
			image_scale = default_turret_scale

		var can_shoot := true
		if sec.has("canShoot"):
			can_shoot = _as_bool(sec.get("canShoot"))
		elif sec.has("canAttack"):
			can_shoot = _as_bool(sec.get("canAttack"))
		if not sec.has("canShoot") and not sec.has("canAttack") and sec.has("isMainNanoTurret") \
			and _as_bool(sec.get("isMainNanoTurret")):
			can_shoot = false

		var rotation_speed := 4.0
		if sec.has("rotationSpeed"):
			rotation_speed = _as_float(sec.get("rotationSpeed"))
		elif sec.has("turnSpeed"):
			rotation_speed = deg_to_rad(_as_float(sec.get("turnSpeed")) * 60.0)
		elif attack.has("turretTurnSpeed"):
			rotation_speed = deg_to_rad(_as_float(attack.get("turretTurnSpeed")) * 60.0)

		var fire_interval := float(data.get("attack_cooldown", 1.0))
		if sec.has("fireInterval"):
			fire_interval = _as_float(sec.get("fireInterval"))
		elif sec.has("delay"):
			fire_interval = _as_float(sec.get("delay")) / 60.0
		elif attack.has("attackCooldown"):
			fire_interval = _as_float(attack.get("attackCooldown"))
		elif attack.has("shootDelay"):
			fire_interval = _as_float(attack.get("shootDelay")) / 60.0
		fire_interval = maxf(fire_interval, 0.01)

		var base_range := float(data.get("attack_range", 300.0))
		if attack.has("attackRange") or attack.has("maxAttackRange"):
			base_range = _as_float(attack.get("attackRange", attack.get("maxAttackRange", base_range)))
		if sec.has("attackRange"):
			base_range = _as_float(sec.get("attackRange"))
		var limit_range := _as_float(sec.get("limitingRange", 0.0))
		if limit_range > 0.0:
			if base_range <= 0.0 or limit_range < base_range:
				base_range = limit_range
		var min_range := _as_float(sec.get("limitingMinRange", 0.0))

		var angle_limited := _as_bool(sec.get("angleLimited", false))
		var min_angle := _as_float(sec.get("minAngle", -180.0))
		var max_angle := _as_float(sec.get("maxAngle", 180.0))
		if sec.has("limitingAngle"):
			angle_limited = true
			var limit_angle := absf(_as_float(sec.get("limitingAngle")))
			min_angle = -limit_angle
			max_angle = limit_angle

		var warmup_time := 0.15
		if sec.has("warmupTime"):
			warmup_time = _as_float(sec.get("warmupTime"))
		elif sec.has("warmup"):
			warmup_time = _parse_seconds_or_frames(sec.get("warmup"), 0.15)

		var recoil_max := _as_float(sec.get("recoilMaxDistance", 0.0))
		var recoil_back_speed := _as_float(sec.get("recoilBackSpeed", 0.0))
		var recoil_recover_speed := _as_float(sec.get("recoilRecoverSpeed", 0.0))
		if recoil_max <= 0.0 and sec.has("recoilOffset"):
			recoil_max = absf(_as_float(sec.get("recoilOffset")))
			var out_time := maxf(_as_float(sec.get("recoilOutTime", 5.0)) / 60.0, 0.01)
			var return_time := maxf(_as_float(sec.get("recoilReturnTime", 10.0)) / 60.0, 0.01)
			recoil_back_speed = recoil_max / out_time
			recoil_recover_speed = recoil_max / return_time
		if recoil_max > 0.0 and recoil_back_speed <= 0.0:
			recoil_back_speed = 80.0
		if recoil_max > 0.0 and recoil_recover_speed <= 0.0:
			recoil_recover_speed = 50.0

		var muzzle_pos: Vector2 = graphics_info.get("muzzle_offset", Vector2(0.0, -20.0))
		if sec.has("barrelX") or sec.has("barrelY") or sec.has("size"):
			var bx := _as_float(sec.get("barrelX", 0.0))
			var by := _as_float(sec.get("barrelY", sec.get("size", 20.0)))
			muzzle_pos = Vector2(bx, -by)

		var proj_raw := str(sec.get("projectile", "")).strip_edges()
		var projectile_key := _resolve_projectile_key(proj_raw, projectile_keys)
		var projectile_section: Dictionary = {}
		if not projectile_key.is_empty():
			projectile_section = sections.get(projectile_key, {})
		var projectile_data := _build_projectile_config(
			projectile_section, attack, data, dir, projectile_key
		)

		var attack_air := _as_bool(sec.get(
			"canAttackFlyingUnits", attack.get("canAttackFlyingUnits", data.get("can_attack_air", false))
		))
		var attack_land := _as_bool(sec.get(
			"canAttackLandUnits", attack.get("canAttackLandUnits", data.get("can_attack_land", true))
		))
		var attack_water := _as_bool(sec.get(
			"canAttackUnderwaterUnits", attack.get(
				"canAttackUnderwaterUnits", data.get("can_attack_water", false)
			)
		))
		var invisible := _as_bool(sec.get("invisible", false))
		if sec.has("canShoot") and not _as_bool(sec.get("canShoot")):
			invisible = invisible or not sec.has("image")

		result.append({
			"id": key,
			"x": _as_float(sec.get("x", graphics_info.get("turret_offset", Vector2.ZERO).x)),
			"y": _as_float(sec.get("y", graphics_info.get("turret_offset", Vector2.ZERO).y)),
			"can_shoot": can_shoot,
			"invisible": invisible,
			"slave": _as_bool(sec.get("slave", false)),
			"attached_to": str(sec.get("attachedTo", "")).strip_edges(),
			"image": image_path,
			"image_scale": image_scale,
			"image_offset": Vector2(
				_as_float(sec.get("image_drawOffsetX", 0.0)),
				_as_float(sec.get("image_drawOffsetY", 0.0))
			),
			"muzzle_offset": muzzle_pos,
			"rotation_speed": rotation_speed,
			"fire_interval": fire_interval,
			"attack_range": base_range,
			"min_range": min_range,
			"angle_limited": angle_limited,
			"min_angle_deg": min_angle,
			"max_angle_deg": max_angle,
			"warmup_time": warmup_time,
			"recoil_max_distance": recoil_max,
			"recoil_back_speed": recoil_back_speed,
			"recoil_recover_speed": recoil_recover_speed,
			"shoot_sound": str(sec.get("shootSound", sec.get("shoot_sound", ""))).strip_edges(),
			"shoot_sound_vol": _as_float(sec.get("shoot_sound_vol", 0.0)),
			"energy_usage": _as_float(sec.get("energyUsage", attack.get("energyUsage", 0.0))),
			"resource_usage": _parse_resource_amounts(
				sec.get("resourceUsage", attack.get("resourceUsage", ""))
			),
			"attack_air": attack_air,
			"attack_land": attack_land,
			"attack_water": attack_water,
			"show_range": _as_bool(sec.get("showRangeUIGuide", true)),
			"projectile": projectile_data,
		})
	_turret_cache[unit_id] = result.duplicate(true)
	return result


func _resolve_projectile_key(raw: String, projectile_keys: Array) -> String:
	if projectile_keys.is_empty():
		return ""
	if raw.is_empty():
		return str(projectile_keys[0])
	var candidate := raw
	if candidate == "projectile" or candidate.begins_with("projectile_"):
		if candidate in projectile_keys:
			return candidate
	var prefixed := "projectile_" + raw
	if prefixed in projectile_keys:
		return prefixed
	for key in projectile_keys:
		var ks := str(key)
		if ks == raw or ks.substr("projectile_".length()) == raw:
			return ks
	return str(projectile_keys[0])


func _build_projectile_config(
	projectile: Dictionary,
	attack: Dictionary,
	data: Dictionary,
	dir: String,
	projectile_key: String = ""
) -> Dictionary:
	var attack_damage := _as_float(attack.get("attackDamage", data.get("attack_damage", 10.0)))
	var direct_damage := _as_float(projectile.get("directDamage", projectile.get("damage", attack_damage)))
	var damage_value := _as_float(projectile.get("damage", direct_damage))
	var flight_speed := _as_float(projectile.get("flightSpeed", 0.0))
	if flight_speed <= 0.0:
		flight_speed = _as_float(projectile.get("speed", 15.0)) * 60.0
	var target_speed := _as_float(projectile.get("targetSpeed", 0.0)) * 60.0
	var target_accel := _as_float(projectile.get("targetSpeedAcceleration", 0.0)) * 60.0
	var lifetime := _as_float(projectile.get("lifetime", -1.0))
	if lifetime < 0.0:
		if projectile.has("life"):
			lifetime = maxf(_as_float(projectile.get("life")) / 60.0, 0.05)
		else:
			lifetime = 2.0
	var target_ground := _as_bool(projectile.get("targetGround", false))
	var explode_on_expire := _as_bool(projectile.get(
		"explodeOnExpire", projectile.get("explodeOnEndOfLife", false)
	))
	var homing_value := true
	if projectile.has("homing"):
		homing_value = _as_bool(projectile.get("homing"))
	if target_ground:
		homing_value = false
	var image_scale := 1.0
	if projectile.has("imageScale"):
		image_scale = _as_float(projectile.get("imageScale", 1.0))
	elif projectile.has("drawSize"):
		image_scale = _as_float(projectile.get("drawSize", 1.0))
	var trail_enabled := false
	if projectile.has("trailEffect"):
		var trail_raw := str(projectile.get("trailEffect")).strip_edges().to_lower()
		trail_enabled = not (trail_raw in ["false", "none", "0", ""])
	elif projectile.has("trailFrequency"):
		trail_enabled = true
	var trail_frequency := _as_float(projectile.get(
		"trailFrequency", projectile.get("trailEffectRate", 18.0)
	))
	if trail_frequency <= 0.0:
		trail_frequency = 18.0

	var mutators: Array = []
	for k in projectile.keys():
		var ks := str(k)
		var kl := ks.to_lower()
		var require_tags := true
		var prefix := ""
		if kl.ends_with("_ifunitwithtags"):
			prefix = ks.substr(0, ks.length() - "_ifunitwithtags".length())
			require_tags = true
		elif kl.ends_with("_ifunitwithouttags"):
			prefix = ks.substr(0, ks.length() - "_ifunitwithouttags".length())
			require_tags = false
		else:
			continue
		var direct_mult := 1.0
		var area_mult := 1.0
		for k2 in projectile.keys():
			var k2l := str(k2).to_lower()
			if k2l == (prefix + "_directDamageMultiplier").to_lower():
				direct_mult = _as_float(projectile[k2])
			elif k2l == (prefix + "_areaDamageMultiplier").to_lower():
				area_mult = _as_float(projectile[k2])
		mutators.append({
			"tags": _split_list(projectile[k]),
			"require_tags": require_tags,
			"direct_multiplier": direct_mult,
			"area_multiplier": area_mult,
		})

	return {
		"key": projectile_key,
		"flight_speed": maxf(flight_speed, 1.0),
		"target_speed": target_speed,
		"target_speed_acceleration": maxf(target_accel, 0.0),
		"damage": damage_value,
		"direct_damage": direct_damage,
		"lifetime": maxf(lifetime, 0.05),
		"explode_on_expire": explode_on_expire,
		"area_damage": _as_float(projectile.get("areaDamage", 0.0)),
		"area_radius": _as_float(projectile.get("areaRadius", 0.0)),
		"area_damage_no_falloff": _as_bool(projectile.get("areaDamageNoFalloff", false)),
		"area_radius_from_edge": _as_bool(projectile.get("areaRadiusFromEdge", false)),
		"area_ignore_units_closer_than": _as_float(projectile.get("areaIgnoreUnitsCloserThan", 0.0)),
		"homing": homing_value,
		"target_ground": target_ground,
		"instant": _as_bool(projectile.get("instant", false)),
		"trail_enabled": trail_enabled,
		"trail_frequency": trail_frequency,
		"color": _parse_color(projectile.get("color", ""), Color(1.0, 0.85, 0.55, 1.0)),
		"light_color": _parse_color(projectile.get("lightColor", ""), Color(1.0, 0.8, 0.4, 1.0)),
		"light_size": _as_float(projectile.get("lightSize", 0.0)),
		"draw_size": _as_float(projectile.get("drawSize", 1.0)),
		"invisible": _as_bool(projectile.get("invisible", false)),
		"image": _resolve_path(dir, projectile.get("image", "")),
		"image_scale": image_scale,
		"building_damage_multiplier": _as_float(projectile.get("buildingDamageMultiplier", 1.0)),
		"shield_damage_multiplier": _as_float(projectile.get("shieldDamageMultiplier", 1.0)),
		"shield_deflection_multiplier": _as_float(projectile.get("shieldDefectionMultiplier", 1.0)),
		"hull_damage_multiplier": _as_float(projectile.get("hullDamageMultiplier", 1.0)),
		"armour_ignore_amount": _as_float(projectile.get("armourIgnoreAmount", 0.0)),
		"friendly_fire": str(projectile.get("friendlyFire", "false")).strip_edges().to_lower(),
		"push_force": _as_float(projectile.get("pushForce", 0.0)),
		"push_velocity": _as_float(projectile.get("pushVelocity", 0.0)),
		"target_ground_spread": _as_float(projectile.get("targetGroundSpread", 0.0)),
		"speed_spread": _as_float(projectile.get("speedSpread", 0.0)),
		"turn_speed": _as_float(projectile.get("turnSpeed", 0.0)),
		"mutators": mutators,
	}


func _parse_seconds_or_frames(value, default_value: float = 0.0) -> float:
	var text := str(value).strip_edges().to_lower()
	if text.is_empty():
		return default_value
	if text.ends_with("s"):
		return _as_float(text.substr(0, text.length() - 1))
	return _as_float(text) / 60.0


func get_turret(unit_id: String) -> Dictionary:
	var turrets := get_turrets(unit_id)
	if turrets.is_empty():
		return {}
	for turret in turrets:
		if bool(turret.get("can_shoot", true)) and not bool(turret.get("invisible", false)):
			return turret
	return turrets[0]


func get_projectile_image(unit_id: String) -> Texture2D:
	var turret := get_turret(unit_id)
	var projectile: Dictionary = turret.get("projectile", {})
	return get_texture(str(projectile.get("image", "")))


func get_texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _texture_cache.has(path):
		return _texture_cache[path]

	var texture: Texture2D = null
	if path.begins_with("res://") and ResourceLoader.exists(path):
		texture = load(path) as Texture2D
	else:
		var full_path := path
		if path.begins_with("res://") or path.begins_with("user://"):
			full_path = ProjectSettings.globalize_path(path)
		var image := Image.load_from_file(full_path)
		if image != null:
			texture = ImageTexture.create_from_image(image)

	if texture == null:
		push_error("UnitDB: missing texture %s" % path)
	_texture_cache[path] = texture
	return texture


func get_audio(path: String) -> AudioStream:
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var stream := load(path)
		if stream is AudioStream:
			return stream
		return null

	var full_path := path
	if path.begins_with("res://") or path.begins_with("user://"):
		full_path = ProjectSettings.globalize_path(path)

	match path.get_extension().to_lower():
		"ogg":
			return AudioStreamOggVorbis.load_from_file(full_path)
		"wav":
			return AudioStreamWAV.load_from_file(full_path)
	return null


func get_preview_texture(unit_id: String) -> Texture2D:
	if _preview_cache.has(unit_id):
		return _preview_cache[unit_id]

	var graphics := get_graphics(unit_id)
	var texture := get_texture(str(graphics.get("image", "")))
	if texture == null:
		return null
	var frames := maxi(int(graphics.get("frames", 1)), 1)
	if frames > 1:
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(
			0.0,
			0.0,
			float(texture.get_width()) / float(frames),
			float(texture.get_height())
		)
		texture = atlas
	_preview_cache[unit_id] = texture
	return texture


func get_preview_visual(unit_id: String) -> Dictionary:
	var graphics := get_graphics(unit_id)
	if graphics.is_empty():
		return {}
	return {
		"texture": get_texture(str(graphics.get("image", ""))),
		"hframes": maxi(int(graphics.get("frames", 1)), 1),
		"frame": int(graphics.get("frame", 0)),
		"scale": Vector2.ONE * float(graphics.get("image_scale", 1.0)),
		"offset": graphics.get("offset", Vector2.ZERO),
		"top_texture": get_texture(str(graphics.get("image_top", ""))),
		"top_scale": Vector2.ONE * float(graphics.get("top_scale", 1.0)),
		"top_offset": graphics.get("top_offset", Vector2.ZERO),
	}


# --- resources --------------------------------------------------------------

func get_resource_ids() -> Array:
	return _resources.keys()


func get_resource(resource_id: String) -> Dictionary:
	if _resources.has(resource_id):
		return _resources[resource_id].duplicate()
	var lower := resource_id.to_lower()
	for key in _resources.keys():
		if str(key).to_lower() == lower:
			return _resources[key].duplicate()
	return {}


# --- runtime construction ---------------------------------------------------

## Creates the bare runtime node for a unit. unit.gd builds all child visuals
## and the collision shape from the INI when the node enters the tree.
func create_unit_node(unit_id: String) -> CharacterBody2D:
	if not _units.has(unit_id):
		push_error("UnitDB: unknown unit '%s'" % unit_id)
		return null

	# Every unit and building shares the single generic Unit.tscn template.
	# Its INI supplies all visuals, collision and behaviour at runtime.
	var node: CharacterBody2D = null
	var scene := load(UNIT_SCENE_PATH) as PackedScene
	if scene != null:
		node = scene.instantiate() as CharacterBody2D

	if node == null:
		var script := load("res://scripts/unit.gd") as Script
		if script == null:
			push_error("UnitDB: cannot load %s or unit.gd" % UNIT_SCENE_PATH)
			return null
		node = CharacterBody2D.new()
		node.set_script(script)

	node.set("unit_id", unit_id)
	node.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	node.collision_layer = 2
	node.collision_mask = 2
	return node


# --- helpers ----------------------------------------------------------------

## Parses a footprint value. Four comma values are cell offsets relative to
## the anchor cell (left, top, right, bottom); an inverted rectangle (right <
## left or bottom < top) is a valid empty footprint. A single integer is a
## centred square with that side length in cells.
func _parse_cell_rect(value, default_rect: Array = [0, 0, 0, 0]) -> Array:
	var text := str(value).strip_edges()
	if text.is_empty() or text.to_lower() == "none":
		return default_rect.duplicate()
	var parts: Array = []
	for part in text.split(",", false):
		var trimmed := part.strip_edges()
		if not trimmed.is_empty():
			parts.append(trimmed)
	if parts.size() >= 4:
		return [int(parts[0]), int(parts[1]), int(parts[2]), int(parts[3])]
	if parts.size() == 1:
		var side := maxi(1, int(float(parts[0])))
		var half := int((side - 1) / 2)
		var left := -half
		var top := -half
		return [left, top, left + side - 1, top + side - 1]
	return default_rect.duplicate()


func _cell_rect_is_empty(cells) -> bool:
	if not (cells is Array) or cells.size() < 4:
		return true
	return int(cells[2]) < int(cells[0]) or int(cells[3]) < int(cells[1])


func cell_rect_is_empty(cells) -> bool:
	return _cell_rect_is_empty(cells)


func cell_rect_size(cells) -> Vector2i:
	if not (cells is Array) or cells.size() < 4:
		return Vector2i.ZERO
	if _cell_rect_is_empty(cells):
		return Vector2i.ZERO
	return Vector2i(
		int(cells[2]) - int(cells[0]) + 1,
		int(cells[3]) - int(cells[1]) + 1
	)


func cell_rect_text(cells) -> String:
	var dims := cell_rect_size(cells)
	if dims == Vector2i.ZERO:
		return "无"
	return "%d×%d" % [dims.x, dims.y]


## Converts a cell-offset footprint to a local pixel rect relative to the
## anchor cell's centre. Cell offset 0 spans [-20, 20] with a 40px grid.
func footprint_local_rect(cells, offset_px: Vector2 = Vector2.ZERO) -> Rect2:
	if _cell_rect_is_empty(cells):
		return Rect2()
	var left := (float(int(cells[0])) - 0.5) * CELL_SIZE
	var top := (float(int(cells[1])) - 0.5) * CELL_SIZE
	var right := (float(int(cells[2])) + 0.5) * CELL_SIZE
	var bottom := (float(int(cells[3])) + 0.5) * CELL_SIZE
	return Rect2(Vector2(left, top) + offset_px, Vector2(right - left, bottom - top))


func footprint_world_rect(cells, anchor_world: Vector2, offset_px: Vector2 = Vector2.ZERO) -> Rect2:
	var local := footprint_local_rect(cells, offset_px)
	if local.size.x <= 0.0 or local.size.y <= 0.0:
		return Rect2()
	return Rect2(anchor_world + local.position, local.size)


func footprint_world_cells(cells, anchor_cell: Vector2i) -> Array:
	var result: Array = []
	if _cell_rect_is_empty(cells):
		return result
	for y in range(int(cells[1]), int(cells[3]) + 1):
		for x in range(int(cells[0]), int(cells[2]) + 1):
			result.append(anchor_cell + Vector2i(x, y))
	return result


func footprint_contains_cell(cells, anchor_cell: Vector2i, world_cell: Vector2i) -> bool:
	if _cell_rect_is_empty(cells):
		return false
	var delta := world_cell - anchor_cell
	return (
		delta.x >= int(cells[0]) and delta.x <= int(cells[2])
		and delta.y >= int(cells[1]) and delta.y <= int(cells[3])
	)


func _split_list(value) -> Array:
	var result: Array = []
	for part in str(value).split(",", false):
		var trimmed := part.strip_edges()
		if not trimmed.is_empty():
			result.append(trimmed)
	return result


## Parses "credits=3, gold=20" style resource amounts.
func _parse_resource_amounts(value) -> Dictionary:
	var result: Dictionary = {}
	var text_value := str(value).strip_edges()
	if text_value.is_empty():
		return result
	for part in text_value.split(",", false):
		var text := part.strip_edges()
		if text.is_empty():
			continue
		var split := text.find("=")
		if split <= 0:
			# Bare number is the default credits amount.
			if text.is_valid_float():
				result["credits"] = float(text)
			continue
		var key := text.substr(0, split).strip_edges().to_lower()
		var amount := text.substr(split + 1).strip_edges()
		if key.is_empty() or not amount.is_valid_float():
			continue
		result[key] = float(amount)
	return result


func _parse_duration(value) -> float:
	var text := str(value).strip_edges().to_lower()
	if text.is_empty():
		return 0.0
	if text.ends_with("s"):
		text = text.substr(0, text.length() - 1).strip_edges()
		return float(text) if text.is_valid_float() else 0.0
	if text.is_valid_float():
		var number := float(text)
		if number > 0.0 and number < 1.0:
			# Legacy per-frame build speed -> seconds.
			return 1.0 / (60.0 * number)
		return number
	return 0.0


func _parse_action_locked(section: Dictionary) -> bool:
	if not section.has("isLocked"):
		return false
	var text := str(section.get("isLocked", "")).strip_edges().to_lower()
	if text in ["true", "1", "yes"]:
		return true
	# Complex "if ..." conditions are not evaluated; treat as unlocked.
	return false


func _parse_price(value) -> int:
	if value is int:
		return value
	if value is float:
		return int(value)
	var text := str(value).strip_edges()
	if text.is_empty():
		return 0
	for part in text.split(",", false):
		var item := part.strip_edges()
		if item.is_empty():
			continue
		var equals := item.find("=")
		if equals > 0:
			var key := item.substr(0, equals).strip_edges().to_lower()
			var amount := item.substr(equals + 1).strip_edges()
			if key == "credits" and amount.is_valid_float():
				return int(float(amount))
			continue
		if item.is_valid_float():
			return int(float(item))
	return 0


func _as_bool(value) -> bool:
	if value is bool:
		return value
	return str(value).strip_edges().to_lower() in ["true", "1", "yes", "on"]


func _as_int(value) -> int:
	if value is int:
		return value
	if value is float:
		return int(value)
	var text := str(value).strip_edges()
	if text.is_valid_float():
		return int(float(text))
	return 0


func _as_float(value) -> float:
	if value is float:
		return value
	if value is int:
		return float(value)
	var text := str(value).strip_edges()
	if text.is_valid_float():
		return float(text)
	return 0.0


func _parse_color(value, fallback: Color) -> Color:
	var text := str(value).strip_edges()
	if text.is_empty():
		return fallback
	var lower := text.to_lower()
	match lower:
		"red":
			return Color(1.0, 0.15, 0.1, 1.0)
		"yellow":
			return Color(1.0, 0.9, 0.2, 1.0)
		"orange":
			return Color(1.0, 0.55, 0.15, 1.0)
		"white":
			return Color(1.0, 1.0, 1.0, 1.0)
		"green":
			return Color(0.2, 1.0, 0.3, 1.0)
		"blue":
			return Color(0.2, 0.5, 1.0, 1.0)
		"black":
			return Color(0.05, 0.05, 0.05, 1.0)
	if text.begins_with("#"):
		text = text.substr(1)
	if text.is_valid_hex_number():
		return Color.from_string(text, fallback)
	return fallback


func _resolve_path(base_dir: String, value) -> String:
	var text := str(value).strip_edges()
	if text.is_empty() or text.to_upper() == "NONE":
		return ""
	var upper := text.to_upper()
	if upper.begins_with("CUSTOM:"):
		return ""
	if upper.begins_with("SHARED:"):
		var shared_name := text.substr("SHARED:".length()).strip_edges()
		var shared_path := "res://assets/units/shared/" + shared_name
		if FileAccess.file_exists(shared_path):
			return shared_path
		var local_shared := base_dir.path_join(shared_name)
		if FileAccess.file_exists(local_shared):
			return local_shared
		return shared_path
	if text.begins_with("res://") or text.begins_with("user://"):
		return text
	if text.is_absolute_path():
		return text
	return base_dir.path_join(text)