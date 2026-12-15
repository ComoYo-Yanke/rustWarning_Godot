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


func _ready() -> void:
	ready_button.pressed.connect(_on_ready_pressed)
	back_button.pressed.connect(_on_back_pressed)
	mods_button.pressed.connect(_on_mods_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	mods_panel.closed.connect(_update_mods)
	ready_button.grab_focus()
	_update_mods()

	menu_card.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(menu_card, "modulate:a", 1.0, 0.3) \
		.set_trans(Tween.TRANS_SINE) \
		.set_ease(Tween.EASE_OUT)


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