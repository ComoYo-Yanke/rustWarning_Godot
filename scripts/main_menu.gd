extends Control

## Main menu: start, MOD manager, settings and quit.

@onready var start_button: Button = %StartButton
@onready var mods_button: Button = %ModsButton
@onready var settings_button: Button = %SettingsButton
@onready var exit_button: Button = %ExitButton
@onready var menu_card: PanelContainer = %MenuCard
@onready var mod_summary: Label = %ModSummary
@onready var mods_panel: Control = %ModsPanel


func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	mods_button.pressed.connect(_on_mods_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	mods_panel.closed.connect(_refresh_mod_summary)
	start_button.grab_focus()
	_refresh_mod_summary()

	menu_card.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(menu_card, "modulate:a", 1.0, 0.35) \
		.set_trans(Tween.TRANS_SINE) \
		.set_ease(Tween.EASE_OUT)


func _refresh_mod_summary() -> void:
	var packages := ModManager.get_packages()
	var enabled := 0
	for package in packages:
		if bool(package.get("enabled", false)):
			enabled += 1
	mod_summary.text = "已启用 MOD %d 个 · 单位定义 %d 个" % [
		enabled, UnitDB.get_unit_ids().size()
	]


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://Lobby.tscn")


func _on_mods_pressed() -> void:
	mods_panel.open_panel()


func _on_settings_pressed() -> void:
	SettingsManager.previous_scene = "res://MainMenu.tscn"
	get_tree().change_scene_to_file("res://Settings.tscn")


func _on_exit_pressed() -> void:
	get_tree().quit()