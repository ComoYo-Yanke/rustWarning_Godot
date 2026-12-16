extends Control

## Preparation / lobby scene.
## READY -> GameMap, BACK (or Esc) -> MainMenu.

@onready var ready_button: Button = %ReadyButton
@onready var back_button: Button = %BackButton
@onready var mods_button: Button = %ModsButton
@onready var settings_button: Button = %SettingsButton
@onready var menu_card: PanelContainer = %MenuCard
@onready var mod_value: Label = %ModValue
@onready var mods_panel: Control = %ModsPanel
@onready var funds_spin: SpinBox = %StartingFundsSpin
@onready var difficulty_option: OptionButton = %DifficultyOption
@onready var difficulty_detail: Label = %DifficultyDetail


func _ready() -> void:
	ready_button.pressed.connect(_on_ready_pressed)
	back_button.pressed.connect(_on_back_pressed)
	mods_button.pressed.connect(_on_mods_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	mods_panel.closed.connect(_update_mods)
	_setup_match_settings()
	ready_button.grab_focus()
	_update_mods()

	menu_card.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(menu_card, "modulate:a", 1.0, 0.3) \
		.set_trans(Tween.TRANS_SINE) \
		.set_ease(Tween.EASE_OUT)


func _setup_match_settings() -> void:
	funds_spin.min_value = 0.0
	funds_spin.max_value = 50000.0
	funds_spin.step = 100.0
	funds_spin.value = float(GameState.starting_credits)
	funds_spin.value_changed.connect(_on_starting_funds_changed)

	difficulty_option.clear()
	for difficulty_id in GameState.DIFFICULTY_ORDER:
		difficulty_option.add_item(GameState.get_difficulty_name(str(difficulty_id)))
	var selected_index := GameState.DIFFICULTY_ORDER.find(GameState.difficulty_id)
	if selected_index < 0:
		selected_index = 1
	difficulty_option.select(selected_index)
	difficulty_option.item_selected.connect(_on_difficulty_selected)
	_update_difficulty_detail()


func _on_starting_funds_changed(value: float) -> void:
	GameState.starting_credits = int(round(value))


func _on_difficulty_selected(index: int) -> void:
	if index < 0 or index >= GameState.DIFFICULTY_ORDER.size():
		return
	GameState.difficulty_id = str(GameState.DIFFICULTY_ORDER[index])
	_update_difficulty_detail()


func _update_difficulty_detail() -> void:
	var config := GameState.get_difficulty_config(GameState.difficulty_id)
	difficulty_detail.text = str(config.get("description", ""))


func _update_mods() -> void:
	var packages := ModManager.get_packages()
	var enabled := 0
	for package in packages:
		if bool(package.get("enabled", false)):
			enabled += 1
	mod_value.text = "已启用 %d 个 · 单位定义 %d 个" % [
		enabled, UnitDB.get_unit_ids().size()
	]


func _on_mods_pressed() -> void:
	mods_panel.open_panel()


func _on_settings_pressed() -> void:
	SettingsManager.previous_scene = "res://Lobby.tscn"
	get_tree().change_scene_to_file("res://Settings.tscn")


func _on_ready_pressed() -> void:
	get_tree().change_scene_to_file("res://GameMap.tscn")


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://MainMenu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if mods_panel.visible:
		return
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()