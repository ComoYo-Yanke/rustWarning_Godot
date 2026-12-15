extends Control

## Modal MOD manager used by the main menu and lobby.

signal closed

@onready var mod_list: VBoxContainer = %ModList
@onready var status_label: Label = %StatusLabel
@onready var count_label: Label = %CountLabel
@onready var path_label: Label = %PathValue
@onready var refresh_button: Button = %RefreshButton
@onready var close_button: Button = %CloseButton
@onready var open_folder_button: Button = %OpenFolderButton


func _ready() -> void:
	visible = false
	refresh_button.pressed.connect(_on_refresh_pressed)
	close_button.pressed.connect(_on_close_pressed)
	open_folder_button.pressed.connect(_on_open_folder_pressed)
	ModManager.mods_changed.connect(_on_mods_changed)
	_update_path()


func open_panel() -> void:
	visible = true
	_refresh_list()
	close_button.grab_focus()


func _on_close_pressed() -> void:
	visible = false
	closed.emit()


func _on_open_folder_pressed() -> void:
	ModManager.open_user_mods_dir()


func _on_refresh_pressed() -> void:
	status_label.text = "正在刷新 MOD 目录..."
	ModManager.refresh()
	_update_status()


func _on_mods_changed() -> void:
	if visible:
		call_deferred("_refresh_list")


func _refresh_list() -> void:
	if not is_inside_tree():
		return

	for child in mod_list.get_children():
		mod_list.remove_child(child)
		child.queue_free()

	var packages := ModManager.get_packages()
	if packages.is_empty():
		var empty := Label.new()
		empty.text = "未发现 MOD 包。把一个包含 INI 的文件夹或 .zip 放进 MOD 目录后点击“刷新”。"
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_color_override("font_color", Color(0.62, 0.72, 0.74))
		empty.add_theme_font_size_override("font_size", 13)
		mod_list.add_child(empty)
	else:
		for package in packages:
			mod_list.add_child(_build_row(package))

	_update_path()
	_update_status()


func _build_row(package: Dictionary) -> Control:
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", _row_style())

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 11)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 11)
	row.add_child(margin)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 14)
	margin.add_child(hbox)

	var toggle := CheckBox.new()
	toggle.button_pressed = bool(package.get("enabled", true))
	toggle.disabled = bool(package.get("required", false))
	toggle.custom_minimum_size = Vector2(26, 0)
	toggle.tooltip_text = "启用或关闭此 MOD"
	hbox.add_child(toggle)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	hbox.add_child(info)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	info.add_child(title_row)

	var title := Label.new()
	title.text = str(package.get("name", package.get("id", "MOD")))
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color(0.9, 0.96, 0.94))
	title_row.add_child(title)

	if bool(package.get("required", false)):
		var badge := Label.new()
		badge.text = "必需"
		badge.add_theme_font_size_override("font_size", 10)
		badge.add_theme_color_override("font_color", Color(0.35, 0.95, 0.72))
		title_row.add_child(badge)

	var meta := Label.new()
	var author := str(package.get("author", ""))
	var meta_text := "%s · %s · %d 个定义文件" % [
		str(package.get("source", "")),
		str(package.get("kind", "")),
		int(package.get("ini_count", 0)),
	]
	if not author.is_empty():
		meta_text = "%s · %s" % [author, meta_text]
	meta.text = meta_text
	meta.add_theme_font_size_override("font_size", 11)
	meta.add_theme_color_override("font_color", Color(0.48, 0.6, 0.62))
	info.add_child(meta)

	var description := str(package.get("description", ""))
	if not description.is_empty():
		var desc := Label.new()
		desc.text = description
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		desc.add_theme_font_size_override("font_size", 12)
		desc.add_theme_color_override("font_color", Color(0.66, 0.76, 0.76))
		info.add_child(desc)

	toggle.toggled.connect(_on_toggle.bind(str(package.get("id", ""))))
	return row


func _row_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.012, 0.03, 0.04, 0.72)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.16, 0.36, 0.34, 0.55)
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_right = 6
	style.corner_radius_bottom_left = 6
	return style


func _on_toggle(pressed: bool, package_id: String) -> void:
	if package_id.is_empty():
		return
	ModManager.set_enabled(package_id, pressed)
	_update_status()


func _update_path() -> void:
	path_label.text = ModManager.get_mods_dir()


func _update_status() -> void:
	var packages := ModManager.get_packages()
	var enabled := 0
	for package in packages:
		if bool(package.get("enabled", false)):
			enabled += 1
	count_label.text = "已启用 %d / %d" % [enabled, packages.size()]
	var unit_count := UnitDB.get_unit_ids().size()
	status_label.text = "已加载 %d 个单位/建筑定义 · 修改会立即生效" % unit_count


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		_on_close_pressed()
		get_viewport().set_input_as_handled()