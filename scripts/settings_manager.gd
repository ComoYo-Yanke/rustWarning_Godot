extends Node

## Global display/audio settings, persisted to user://settings.cfg.

signal settings_changed

const CONFIG_PATH := "user://settings.cfg"
const DEFAULT_MASTER_VOLUME := 0.8
const DEFAULT_FULLSCREEN := false
const DEFAULT_VSYNC := true

var master_volume := DEFAULT_MASTER_VOLUME
var fullscreen := DEFAULT_FULLSCREEN
var vsync := DEFAULT_VSYNC
var previous_scene := "res://MainMenu.tscn"


func _ready() -> void:
	load_settings()
	apply_all()


func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) != OK:
		return

	master_volume = clampf(
		float(config.get_value("audio", "master_volume", DEFAULT_MASTER_VOLUME)),
		0.0,
		1.0
	)
	fullscreen = bool(config.get_value("display", "fullscreen", DEFAULT_FULLSCREEN))
	vsync = bool(config.get_value("display", "vsync", DEFAULT_VSYNC))


func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master_volume", master_volume)
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("display", "vsync", vsync)
	config.save(CONFIG_PATH)


func apply_all() -> void:
	apply_audio()
	apply_display()
	apply_vsync()


func apply_audio() -> void:
	AudioServer.set_bus_mute(0, master_volume <= 0.001)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master_volume, 0.001)))


func apply_display() -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen
		else DisplayServer.WINDOW_MODE_WINDOWED
	)


func apply_vsync() -> void:
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED
	)


func set_master_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	apply_audio()
	save_settings()
	settings_changed.emit()


func set_fullscreen(value: bool) -> void:
	fullscreen = value
	apply_display()
	save_settings()
	settings_changed.emit()


func set_vsync(value: bool) -> void:
	vsync = value
	apply_vsync()
	save_settings()
	settings_changed.emit()


func reset_defaults() -> void:
	master_volume = DEFAULT_MASTER_VOLUME
	fullscreen = DEFAULT_FULLSCREEN
	vsync = DEFAULT_VSYNC
	apply_all()
	save_settings()
	settings_changed.emit()