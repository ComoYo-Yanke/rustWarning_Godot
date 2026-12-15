extends CanvasLayer

## Top-level in-game UI: funds, status, minimap and selected-unit attributes.

signal back_pressed
signal build_requested(building_id: String)
signal produce_requested(unit_id: String, rounds: int)
signal action_requested(unit_id: String, action_key: String)
signal selection_type_requested(unit_id: String)

const SelectionOverlayScript := preload("res://scripts/selection_overlay.gd")
const MinimapScript := preload("res://scripts/minimap.gd")
const SelectionTypeTileScene := preload("res://SelectionTypeTile.tscn")

@onready var selection_overlay: SelectionOverlayScript = %SelectionOverlay
@onready var minimap: MinimapScript = %Minimap
@onready var funds_label: Label = %FundsLabel
@onready var funds_row: Control = %FundsRow
@onready var funds_caption: Label = %FundsCaption
@onready var extra_resources_panel: PanelContainer = %ExtraResourcesPanel
@onready var extra_resources_list: VBoxContainer = %ExtraResourcesList
@onready var status_label: Label = %StatusLabel
@onready var unit_panel: Control = %UnitInfoPanel
@onready var unit_name_label: Label = %UnitNameLabel
@onready var stats_grid: GridContainer = %Stats
@onready var description_label: Label = %DescriptionLabel
@onready var selection_types_panel: VBoxContainer = %SelectionTypesPanel
@onready var selection_types_grid: GridContainer = %SelectionTypesGrid
@onready var back_button: Button = %BackButton
@onready var action_tile_1: Button = %ActionTile1
@onready var action_tile_2: Button = %ActionTile2
@onready var action_tile_3: Button = %ActionTile3

var _selected_units: Array = []
var _refresh_timer := 0.0
var _income_timer := 0.0
var _displayed_credits := -999999
var _displayed_income := -999999
var _action_signature := ""
var _resource_short := "$"
var _resource_hidden := false
var _resource_display_when_zero := true
var _type_signature := ""
var _stats_signature := ""
var _stat_value_labels: Dictionary = {}
var _extra_resource_rows: Dictionary = {}
var _extra_resource_meta: Dictionary = {}
var _extra_resource_signature := ""

# Parallel action slot data: kind/id/price/count for each visible tile.
var _slot_kind: Array = ["", "", ""]
var _slot_id: Array = ["", "", ""]
var _slot_action: Array = ["", "", ""]
var _slot_price: Array = [0, 0, 0]
var _slot_count: Array = [0, 0, 0]
var _slot_cost: Array = [{}, {}, {}]

var _tiles: Array = []


func _ready() -> void:
	_tiles = [action_tile_1, action_tile_2, action_tile_3]
	back_button.pressed.connect(_on_back_pressed)
	action_tile_1.pressed.connect(_on_action1_pressed)
	action_tile_2.pressed.connect(_on_action2_pressed)
	action_tile_3.pressed.connect(_on_action3_pressed)
	unit_panel.visible = false
	_hide_actions()

	_apply_resource_display()
	GameState.credits_changed.connect(_on_credits_changed)
	GameState.resources_changed.connect(_on_resources_changed)
	_on_credits_changed(GameState.credits)


## Applies the credits resource INI (mods/core/resources/credits.ini) to the UI.
func _apply_resource_display() -> void:
	var resource := UnitDB.get_resource("credits")
	if resource.is_empty():
		return

	_resource_short = str(resource.get("display_name_short", "$"))
	_resource_hidden = bool(resource.get("hidden", false))
	_resource_display_when_zero = bool(resource.get("display_when_zero", true))
	funds_caption.text = str(resource.get("display_name", "资金"))
	var color: Color = resource.get("display_color", Color(0.35, 0.95, 0.72))
	funds_label.add_theme_color_override("font_color", color)
	funds_row.visible = not _resource_hidden


func _process(delta: float) -> void:
	_income_timer += delta
	if _income_timer >= 0.25:
		_income_timer = 0.0
		_refresh_funds()

	if _selected_units.is_empty():
		return
	_refresh_timer += delta
	if _refresh_timer < 0.1:
		return
	_refresh_timer = 0.0
	_refresh_unit_panel()


func _on_back_pressed() -> void:
	back_pressed.emit()


func _on_credits_changed(_amount: int) -> void:
	_refresh_funds()


func _on_resources_changed() -> void:
	_refresh_funds()


func _refresh_funds() -> void:
	var incomes := _compute_resource_incomes()
	var income := int(round(float(incomes.get("credits", 0.0))))
	var credits := GameState.credits
	_refresh_extra_resources(incomes)

	var show_row := not _resource_hidden and (
		credits > 0 or income > 0 or _resource_display_when_zero
	)
	if funds_row.visible != show_row:
		funds_row.visible = show_row

	if income != _displayed_income or credits != _displayed_credits:
		_displayed_credits = credits
		_displayed_income = income
		funds_label.text = "%s%d (+%d)" % [_resource_short, credits, income]

	_refresh_affordability()


func _compute_resource_incomes() -> Dictionary:
	var totals: Dictionary = {}
	for unit in get_tree().get_nodes_in_group("player_units"):
		if not is_instance_valid(unit):
			continue
		if unit.has_method("is_alive") and not bool(unit.call("is_alive")):
			continue
		if bool(unit.get("is_building")) and not bool(unit.get("is_constructed")):
			continue
		var interval := float(unit.get("generation_interval"))
		if interval <= 0.0:
			interval = 1.0

		var generated = unit.get("generation_resources")
		if generated is Dictionary and not generated.is_empty():
			for resource_id in generated.keys():
				var key := str(resource_id)
				totals[key] = float(totals.get(key, 0.0)) + float(generated[resource_id]) / interval
			continue

		if bool(unit.get("can_generate_credits")):
			totals["credits"] = float(totals.get("credits", 0.0)) \
				+ float(unit.get("generation_credits")) / interval
	return totals


func _compute_income_per_second() -> int:
	var incomes := _compute_resource_incomes()
	return int(round(float(incomes.get("credits", 0.0))))


func _refresh_extra_resources(incomes: Dictionary) -> void:
	var visible_defs: Array = []
	var signature := ""
	for resource_id in UnitDB.get_resource_ids():
		var id := str(resource_id)
		if id == "credits":
			continue
		var resource := UnitDB.get_resource(id)
		if resource.is_empty():
			continue
		if bool(resource.get("hidden", false)):
			continue
		var amount := GameState.get_resource(id)
		var income := float(incomes.get(id, 0.0))
		if not bool(resource.get("display_when_zero", false)) \
			and is_zero_approx(amount) and is_zero_approx(income):
			continue
		visible_defs.append(resource)
		signature += id + ";"

	if signature != _extra_resource_signature:
		_extra_resource_signature = signature
		_extra_resource_rows.clear()
		_extra_resource_meta.clear()
		for child in extra_resources_list.get_children():
			extra_resources_list.remove_child(child)
			child.queue_free()
		for resource in visible_defs:
			var id := str(resource.get("id", ""))
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			extra_resources_list.add_child(row)
			var color: Color = resource.get("display_color", Color(0.35, 0.95, 0.72))
			var swatch := ColorRect.new()
			swatch.color = color
			swatch.custom_minimum_size = Vector2(8, 8)
			swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(swatch)
			var name_label := Label.new()
			name_label.text = str(resource.get("display_name", id))
			name_label.add_theme_font_size_override("font_size", 12)
			name_label.add_theme_color_override("font_color", Color(0.62, 0.72, 0.74))
			row.add_child(name_label)
			var spacer := Control.new()
			spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(spacer)
			var value_label := Label.new()
			value_label.add_theme_font_size_override("font_size", 12)
			value_label.add_theme_color_override("font_color", color)
			value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			row.add_child(value_label)
			_extra_resource_rows[id] = value_label
			_extra_resource_meta[id] = resource

	extra_resources_panel.visible = not visible_defs.is_empty()
	if extra_resources_panel.visible:
		for resource in visible_defs:
			var id := str(resource.get("id", ""))
			var value_label: Label = _extra_resource_rows.get(id)
			if value_label == null:
				continue
			var rounded := bool(resource.get("display_rounded_down", false))
			var amount_text := _format_resource_number(GameState.get_resource(id), rounded)
			var income := float(incomes.get(id, 0.0))
			var text := amount_text
			if not is_zero_approx(income):
				var sign_text := "+" if income >= 0.0 else ""
				text += " (%s%s)" % [sign_text, _format_resource_number(income, rounded)]
			value_label.text = text
		extra_resources_panel.size = Vector2(
			280.0, maxf(extra_resources_panel.get_combined_minimum_size().y, 1.0)
		)


func _format_resource_number(value: float, rounded: bool) -> String:
	if rounded:
		return str(roundi(value))
	if absf(value - roundf(value)) < 0.05:
		return str(roundi(value))
	if absf(value) < 10.0:
		return "%.2f" % value
	return "%.1f" % value


func _on_action1_pressed() -> void:
	_emit_action(0)


func _on_action2_pressed() -> void:
	_emit_action(1)


func _on_action3_pressed() -> void:
	_emit_action(2)


func _emit_action(slot: int) -> void:
	var kind := str(_slot_kind[slot])
	var id := str(_slot_id[slot])
	if id.is_empty():
		return
	var count := maxi(1, int(_slot_count[slot]))
	var slot_cost: Dictionary = _slot_cost[slot] if _slot_cost[slot] is Dictionary else {}
	var per_round_cost := GameState.scale_cost(slot_cost, float(count))
	if not GameState.can_afford_resources(per_round_cost):
		return
	if kind == "build":
		build_requested.emit(id)
	elif kind == "action":
		action_requested.emit(id, str(_slot_action[slot]))
	elif kind == "produce":
		var rounds := 1
		if Input.is_key_pressed(KEY_SHIFT):
			# Shift-click queues up to five rounds, limited by current resources.
			rounds = clampi(GameState.affordable_rounds(per_round_cost, 5), 1, 5)
		produce_requested.emit(id, rounds)


func set_funds(amount: int) -> void:
	_on_credits_changed(amount)


func set_status(text: String) -> void:
	if status_label.text != text:
		status_label.text = text


func setup_minimap(world_bounds: Rect2, map_data, camera_node) -> void:
	minimap.setup(world_bounds, map_data, camera_node)


func show_selection_rect(rect: Rect2) -> void:
	selection_overlay.show_rect(rect)


func clear_selection_rect() -> void:
	selection_overlay.clear()


func set_selected_units(units: Array) -> void:
	_selected_units = units.duplicate()
	_refresh_timer = 0.0
	_refresh_unit_panel()


func _refresh_unit_panel() -> void:
	var living: Array = []
	for unit in _selected_units:
		if is_instance_valid(unit) and unit.has_method("is_alive") and unit.call("is_alive"):
			living.append(unit)
	_selected_units = living

	if _selected_units.is_empty():
		unit_panel.visible = false
		_hide_actions()
		_hide_selection_types()
		_clear_unit_stats()
		return

	unit_panel.visible = true
	if _selected_units.size() == 1:
		var unit = _selected_units[0]
		_set_label(unit_name_label, _unit_display_name(unit))
		stats_grid.visible = true
		_refresh_unit_stats(unit)
		var description := str(unit.get("display_description"))
		description_label.text = description
		description_label.visible = not description.is_empty()
		_hide_selection_types()
	else:
		_set_label(unit_name_label, "已选中 %d 个单位" % _selected_units.size())
		stats_grid.visible = false
		_clear_unit_stats()
		description_label.visible = false
		_refresh_selection_types()
	_update_actions()


func _set_label(label: Label, text: String) -> void:
	if label.text != text:
		label.text = text


func _clear_unit_stats() -> void:
	_stats_signature = ""
	_stat_value_labels.clear()
	for child in stats_grid.get_children():
		stats_grid.remove_child(child)
		child.queue_free()


func _refresh_unit_stats(unit) -> void:
	var rows := _build_unit_stat_rows(unit)
	var signature := ""
	for row in rows:
		signature += str(row[0]) + "|"

	if signature != _stats_signature:
		_stats_signature = signature
		_stat_value_labels.clear()
		for child in stats_grid.get_children():
			stats_grid.remove_child(child)
			child.queue_free()
		for row in rows:
			var key_label := Label.new()
			key_label.text = str(row[0])
			key_label.add_theme_font_size_override("font_size", 10)
			key_label.add_theme_color_override("font_color", Color(0.5, 0.62, 0.64))
			stats_grid.add_child(key_label)
			var value_label := Label.new()
			value_label.text = str(row[1])
			value_label.custom_minimum_size = Vector2(110, 0)
			value_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			value_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			value_label.add_theme_font_size_override("font_size", 10)
			value_label.add_theme_color_override("font_color", Color(0.84, 0.92, 0.9))
			stats_grid.add_child(value_label)
			_stat_value_labels[str(row[0])] = value_label
	else:
		for row in rows:
			var value_label: Label = _stat_value_labels.get(str(row[0]))
			if value_label != null:
				value_label.text = str(row[1])


func _build_unit_stat_rows(unit) -> Array:
	var rows: Array = []
	var unit_id := str(unit.get("unit_id"))
	var data := UnitDB.get_data(unit_id)
	var graphics := UnitDB.get_graphics(unit_id)
	var is_building := bool(unit.get("is_building"))
	var can_attack := bool(unit.get("can_attack")) and not is_building
	var team := int(unit.get("team"))

	var id_text := unit_id
	var overridden_by := str(data.get("overridden_by", ""))
	if not overridden_by.is_empty():
		id_text = "%s（覆盖自 %s）" % [unit_id, overridden_by]
	rows.append(["阵营 / ID", "%s · %s" % ["玩家" if team == 0 else "敌方", id_text]])

	var state_text := str(unit.get_state_name())
	if is_building and unit.has_method("get_production_queue_size"):
		var queued := int(unit.call("get_production_queue_size"))
		if queued > 0:
			state_text += " ×%d" % queued
	rows.append(["状态", state_text])

	if unit.has_method("is_converting") and unit.is_converting():
		var conversion_target := str(unit.get_conversion_target())
		rows.append(["转换进度", "%d%% (%s)" % [
			roundi(clampf(float(unit.get_conversion_progress()), 0.0, 1.0) * 100.0),
			UnitDB.get_display_name(conversion_target)
		]])

	rows.append(["生命", "%s / %s" % [
		_fmt_number(float(unit.get("current_hp"))),
		_fmt_number(float(unit.get("max_hp")))
	]])

	var max_shield := float(unit.get("max_shield"))
	if max_shield > 0.0:
		var shield_text := "%s / %s" % [
			_fmt_number(float(unit.get("current_shield"))),
			_fmt_number(max_shield)
		]
		var shield_regen := float(unit.get("shield_regen"))
		if shield_regen > 0.0:
			shield_text += "  +%s/s" % _fmt_number(shield_regen)
		rows.append(["护盾", shield_text])

	var energy_max := float(unit.get("energy_max"))
	if energy_max > 0.0:
		var energy_label := str(unit.get("energy_display_name"))
		if energy_label.is_empty():
			energy_label = "能量"
		var energy_text := "%s / %s" % [
			_fmt_number(float(unit.get("current_energy"))),
			_fmt_number(energy_max)
		]
		var energy_regen_value := float(unit.get("energy_regen"))
		if not is_zero_approx(energy_regen_value):
			energy_text += "  %s%s/s" % [
				"+" if energy_regen_value > 0.0 else "", _fmt_number(energy_regen_value)
			]
		rows.append([energy_label, energy_text])

	var armour := float(unit.get("armour"))
	if armour > 0.0:
		rows.append(["护甲", _fmt_number(armour)])

	if can_attack:
		rows.append(["攻击 / 射程", "%s / %s" % [
			_fmt_number(float(unit.get_effective_attack_damage())),
			_fmt_number(float(unit.get_effective_attack_range()))
		]])
		var interval := float(unit.get_attack_interval())
		var cooldown_left := float(unit.get_attack_cooldown_left())
		var reload_text := "就绪" if cooldown_left <= 0.001 \
			else "%s / %ss" % [_fmt_number(cooldown_left), _fmt_number(interval)]
		rows.append(["间隔 / 装填", "%ss / %s" % [_fmt_number(interval), reload_text]])
		var target = unit.get_attack_target()
		if target != null and is_instance_valid(target):
			rows.append(["攻击目标", UnitDB.get_display_name(str(target.get("unit_id")))])
	else:
		rows.append(["攻击", "无"])

	if is_building:
		var footprint := maxi(1, int(data.get("footprint", 1)))
		rows.append(["占地 / 质量", "%d×%d 格 / %s" % [
			footprint, footprint, _fmt_number(float(unit.get("mass")))
		]])
		if not bool(unit.get("is_constructed")):
			rows.append(["建造进度", "%d%%" % roundi(
				clampf(float(unit.get("construction_progress")), 0.0, 1.0) * 100.0
			)])
		if bool(unit.get("production_active")):
			var producing_id := str(unit.get("production_unit_in_progress"))
			rows.append(["生产进度", "%d%% (%s)" % [
				roundi(clampf(float(unit.get("production_progress")), 0.0, 1.0) * 100.0),
				UnitDB.get_display_name(producing_id)
			]])
		if unit.has_method("get_production_queue_size"):
			var queue_size := int(unit.call("get_production_queue_size"))
			if queue_size > 0:
				rows.append(["生产队列", "×%d" % queue_size])
		var production_options = unit.get("production_options")
		if production_options is Array and not production_options.is_empty():
			rows.append(["可生产", "%s（%ss/个）" % [
				_join_unit_names(production_options),
				_fmt_number(float(unit.get("production_interval")))
			]])
	else:
		var radius := float(graphics.get("radius", data.get("radius", 0.0)))
		rows.append(["速度", "当前 %s / 最大 %s" % [
			_fmt_number(float(unit.get_current_speed())),
			_fmt_number(float(unit.get("max_speed")))
		]])
		rows.append(["机动", "加速 %s · 减速 %s · 转向 %s" % [
			_fmt_number(float(unit.get("acceleration"))),
			_fmt_number(float(unit.get("deceleration"))),
			_fmt_number(float(unit.get("turn_speed")))
		]])
		rows.append(["质量 / 半径", "%s / %s" % [
			_fmt_number(float(unit.get("mass"))),
			_fmt_number(radius)
		]])

	if bool(unit.get("is_builder")):
		var build_options = unit.get("build_options")
		if build_options is Array and not build_options.is_empty():
			rows.append(["可建造", _join_unit_names(build_options)])
		rows.append(["建造 / 修理", "距离 %s · 速度 %.2f/s · 修理 %s/s" % [
			_fmt_number(float(unit.get("build_range"))),
			float(unit.get("build_rate")),
			_fmt_number(float(unit.get("repair_rate")))
		]])

	var generated = unit.get("generation_resources")
	if generated is Dictionary and not generated.is_empty():
		rows.append(["资源产出", _format_resource_dict(
			generated, true, float(unit.get("generation_interval"))
		)])

	var tag_parts: Array = []
	var tags: Array = []
	if unit.has_method("get_tags"):
		tags = unit.call("get_tags")
	for tag in tags:
		tag_parts.append(str(tag))
	var tag_text := _join_names(tag_parts, ", ") if not tag_parts.is_empty() else str(unit.get_tag_name())
	var aliases := UnitDB.get_aliases(unit_id)
	if not aliases.is_empty():
		rows.append(["标签 / 别名", "%s · %s" % [tag_text, _join_names(aliases, ", ")]])
	else:
		rows.append(["标签", tag_text])

	var cost := UnitDB.get_cost_resources(unit_id)
	if not cost.is_empty():
		rows.append(["价格", _format_resource_dict(cost)])

	return rows


func _fmt_number(value: float) -> String:
	if absf(value - roundf(value)) < 0.05:
		return str(roundi(value))
	if absf(value) < 10.0:
		return "%.2f" % value
	return "%.1f" % value


func _join_names(names: Array, separator := "、") -> String:
	var text := ""
	for name in names:
		if not text.is_empty():
			text += separator
		text += str(name)
	return text


func _join_unit_names(ids) -> String:
	var names: Array = []
	if ids is Array:
		for id in ids:
			var key := str(id)
			if UnitDB.has_unit(key):
				names.append(UnitDB.get_display_name(key))
			else:
				names.append(key)
	return _join_names(names) if not names.is_empty() else "—"


func _format_resource_dict(amounts: Dictionary, per_second := false, interval := 1.0) -> String:
	var parts: Array = []
	for resource_id in amounts.keys():
		var amount := float(amounts[resource_id])
		if per_second:
			amount /= maxf(interval, 0.1)
		var text := "%s %s" % [_resource_display_name(str(resource_id)), _fmt_number(amount)]
		if per_second:
			text += "/秒"
		parts.append(text)
	return _join_names(parts, "，") if not parts.is_empty() else "—"


func _resource_display_name(resource_id: String) -> String:
	var resource := UnitDB.get_resource(resource_id)
	if not resource.is_empty():
		return str(resource.get("display_name", resource_id))
	return resource_id


func _refresh_selection_types() -> void:
	selection_types_panel.visible = true

	var counts: Dictionary = {}
	var order: Array = []
	for unit in _selected_units:
		if not is_instance_valid(unit):
			continue
		var unit_id := str(unit.get("unit_id"))
		if not counts.has(unit_id):
			counts[unit_id] = 0
			order.append(unit_id)
		counts[unit_id] = int(counts[unit_id]) + 1

	var signature := ""
	for unit_id in order:
		signature += "%s:%d;" % [unit_id, int(counts[unit_id])]
	if signature == _type_signature:
		return

	_type_signature = signature
	for child in selection_types_grid.get_children():
		selection_types_grid.remove_child(child)
		child.queue_free()

	for unit_id in order:
		var tile = SelectionTypeTileScene.instantiate()
		selection_types_grid.add_child(tile)
		tile.setup(
			UnitDB.get_preview_texture(str(unit_id)),
			UnitDB.get_display_name(str(unit_id)),
			int(counts[unit_id])
		)
		tile.pressed.connect(_on_selection_type_pressed.bind(str(unit_id)))


func _hide_selection_types() -> void:
	selection_types_panel.visible = false
	_type_signature = ""
	for child in selection_types_grid.get_children():
		selection_types_grid.remove_child(child)
		child.queue_free()


func _on_selection_type_pressed(unit_id: String) -> void:
	selection_type_requested.emit(unit_id)


## Builds the action slot list shared by single and multi selection.
func _collect_actions() -> Array:
	if _selected_units.is_empty():
		return []
	for unit in _selected_units:
		if unit.has_method("is_converting") and unit.is_converting():
			return []

	# A group made only of builders can cooperate on one construction order.
	var all_builders := true
	for unit in _selected_units:
		if not (bool(unit.get("is_builder")) and bool(unit.get("can_build"))):
			all_builders = false
			break
	if all_builders:
		var options = _selected_units[0].get("build_options")
		var build_result: Array = []
		if options is Array:
			for building_id in options:
				if build_result.size() >= _tiles.size():
					break
				var id := str(building_id)
				build_result.append({
					"kind": "build",
					"id": id,
					"preview_id": id,
					"title": UnitDB.get_display_name(id),
					"price": UnitDB.get_price(id),
					"cost_resources": UnitDB.get_cost_resources(id),
					"count": 1,
				})
		return build_result

	var result: Array = []

	# All selected units of the same type share that type's actions/upgrades.
	var same_type_id := ""
	var all_same_type := true
	for unit in _selected_units:
		var current_id := str(unit.get("unit_id"))
		if same_type_id.is_empty():
			same_type_id = current_id
		elif same_type_id != current_id:
			all_same_type = false
			break

	if all_same_type and not same_type_id.is_empty():
		for action in UnitDB.get_actions(same_type_id):
			if result.size() >= _tiles.size():
				break
			if not (action is Dictionary):
				continue
			var convert_to := str(action.get("convert_to", ""))
			if convert_to.is_empty() or bool(action.get("is_locked", false)):
				continue
			if not UnitDB.has_unit(convert_to):
				continue
			var action_cost = action.get("cost_resources", {})
			if not (action_cost is Dictionary):
				action_cost = {}
			result.append({
				"kind": "action",
				"id": same_type_id,
				"action_key": str(action.get("key", "")),
				"preview_id": convert_to,
				"title": str(action.get("text", "行动")),
				"price": int(round(float(action_cost.get("credits", 0.0)))),
				"cost_resources": action_cost.duplicate(),
				"count": _selected_units.size(),
			})

	# A group of completed production buildings of the same type can all queue.
	var producer_unit_id := ""
	var production_options: Array = []
	var all_producers := true
	for unit in _selected_units:
		if not bool(unit.get("can_produce_units")):
			all_producers = false
			break
		if bool(unit.get("is_building")) and not bool(unit.get("is_constructed")):
			all_producers = false
			break

		var current_unit_id := str(unit.get("unit_id"))
		var current_options := UnitDB.get_production_options(current_unit_id)
		if current_options.is_empty():
			all_producers = false
			break
		if producer_unit_id.is_empty():
			producer_unit_id = current_unit_id
			production_options = current_options
		elif producer_unit_id != current_unit_id:
			all_producers = false
			break

	if all_producers:
		for option in production_options:
			if result.size() >= _tiles.size():
				break
			var production_unit_id := str(option)
			if UnitDB.is_locked(production_unit_id):
				continue
			result.append({
				"kind": "produce",
				"id": production_unit_id,
				"preview_id": production_unit_id,
				"title": UnitDB.get_display_name(production_unit_id),
				"price": UnitDB.get_price(production_unit_id),
				"cost_resources": UnitDB.get_cost_resources(production_unit_id),
				"count": _selected_units.size(),
			})

	return result


func _update_actions() -> void:
	var actions := _collect_actions()
	var signature := ""
	for action in actions:
		signature += "%s|%s|%s|%d|%d;" % [
			str(action["kind"]), str(action["id"]),
			str(action.get("action_key", "")),
			int(action["price"]), int(action["count"])
		]

	if signature != _action_signature:
		_action_signature = signature
		for i in range(_tiles.size()):
			var tile = _tiles[i]
			if i < actions.size():
				var action: Dictionary = actions[i]
				var action_cost = action.get("cost_resources", {})
				if not (action_cost is Dictionary):
					action_cost = {}
				var preview_id := str(action.get("preview_id", action["id"]))
				tile.visible = true
				tile.setup(
					UnitDB.get_preview_texture(preview_id),
					str(action["title"]),
					_cost_text_from(action_cost)
				)
				_slot_kind[i] = str(action["kind"])
				_slot_id[i] = str(action["id"])
				_slot_action[i] = str(action.get("action_key", ""))
				_slot_price[i] = int(action["price"])
				_slot_count[i] = int(action["count"])
				_slot_cost[i] = action_cost.duplicate()
			else:
				tile.visible = false
				_slot_kind[i] = ""
				_slot_id[i] = ""
				_slot_action[i] = ""
				_slot_price[i] = 0
				_slot_count[i] = 0
				_slot_cost[i] = {}

		# Multi-unit orders: show the per-press total next to the unit cost.
		for i in range(actions.size()):
			var action: Dictionary = actions[i]
			if int(action["count"]) > 1:
				var action_cost = action.get("cost_resources", {})
				if not (action_cost is Dictionary):
					action_cost = {}
				_tiles[i].cost_label.text = "%s ×%d" % [
					_cost_text_from(action_cost), int(action["count"])
				]

	_refresh_affordability()
	_refresh_queue_badges()


func _cost_text(unit_id: String) -> String:
	return _cost_text_from(UnitDB.get_cost_resources(unit_id))


func _cost_text_from(cost: Dictionary) -> String:
	if cost.is_empty():
		return "免费"
	var extra_resources := 0
	for resource_id in cost.keys():
		if str(resource_id) != "credits" and float(cost[resource_id]) > 0.0:
			extra_resources += 1

	var text := ""
	if cost.has("credits") or extra_resources == 0:
		text = "$%d" % int(round(float(cost.get("credits", 0.0))))
	else:
		text = "资源"
	if extra_resources > 0 and cost.has("credits"):
		text += "+%d" % extra_resources
	return text


func _refresh_affordability() -> void:
	for i in range(_tiles.size()):
		if str(_slot_id[i]).is_empty():
			continue
		var slot_cost: Dictionary = _slot_cost[i] if _slot_cost[i] is Dictionary else {}
		var cost := GameState.scale_cost(slot_cost, float(maxi(1, int(_slot_count[i]))))
		_tiles[i].set_affordable(GameState.can_afford_resources(cost))


## Shows how many units are queued (including the one in progress) on the
## production tile; a queue of one is still displayed.
func _refresh_queue_badges() -> void:
	for i in range(_tiles.size()):
		var count := 0
		if str(_slot_kind[i]) == "produce":
			var unit_id := str(_slot_id[i])
			for unit in _selected_units:
				if is_instance_valid(unit) and unit.has_method("get_queued_count"):
					count += int(unit.call("get_queued_count", unit_id))
		_tiles[i].set_queue_count(count)


func _hide_actions() -> void:
	_action_signature = ""
	for i in range(_tiles.size()):
		_tiles[i].visible = false
		_slot_kind[i] = ""
		_slot_id[i] = ""
		_slot_action[i] = ""
		_slot_price[i] = 0
		_slot_count[i] = 0
		_slot_cost[i] = {}


func _unit_display_name(unit) -> String:
	var value = unit.get("display_name")
	if value == null:
		return "单位"
	return str(value)