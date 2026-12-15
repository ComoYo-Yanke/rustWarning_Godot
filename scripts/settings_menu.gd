extends Control

## Settings screen: master volume, fullscreen and vsync.

@onready var master_slider: HSlider = %MasterSlider
@onready var master_value: Label = %MasterValue
@onready var fullscreen_check: CheckButton = %FullscreenCheck
@onready var vsync_check: CheckButton = %VSyncCheck
@onready var reset_button: Button = %ResetButton
@onready var back_button: Button = %BackButton


func _ready() -> void:
	master_slider.value_changed.connect(_on_master_volume_changed)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	vsync_check.toggled.connect(_on_vsync_toggled)
	reset_button.pressed.connect(_on_reset_pressed)
	back_button.pressed.connect(_on_back_pressed)
	_sync_from_manager()
	back_button.grab_focus()


func _sync_from_manager() -> void:
	master_slider.set_value_no_signal(SettingsManager.master_volume)
	master_value.text = "%d%%" % roundi(SettingsManager.master_volume * 100.0)
	fullscreen_check.set_pressed_no_signal(SettingsManager.fullscreen)
	vsync_check.set_pressed_no_signal(SettingsManager.vsync)


func _on_master_volume_changed(value: float) -> void:
	SettingsManager.set_master_volume(value)
	master_value.text = "%d%%" % roundi(value * 100.0)


func _on_fullscreen_toggled(toggled_on: bool) -> void:
	SettingsManager.set_fullscreen(toggled_on)


func _on_vsync_toggled(toggled_on: bool) -> void:
	SettingsManager.set_vsync(toggled_on)


func _on_reset_pressed() -> void:
	SettingsManager.reset_defaults()
	_sync_from_manager()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(SettingsManager.previous_scene)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()