extends Node

## Discovers mod packages and tells UnitDB which packages to load.
##
## Mods live in the game installation's "mods" folder:
##   - editor / running from the project: <project>/mods (res://mods)
##   - exported game: <directory containing the executable>/mods
## (No longer stored in the user:// AppData directory on C:.)
##
## A mod package is either a folder or a .zip file inside that folder.
## Packages may contain any number of unit/resource INIs plus their own assets.
## An optional mod.ini (or mod-info.txt) at the package root provides metadata:
##   [mod]
##   name: My Mod
##   author: Someone
##   description: ...
##   default_enabled: true
##
## The core package is required. Other packages can be toggled from the menu;
## changes are stored in user://mods.cfg and applied immediately.

signal mods_changed

const PROJECT_MODS_DIR := "res://mods"
const CACHE_DIR_NAME := ".cache"
const CONFIG_PATH := "user://mods.cfg"
const CORE_ID := "core"

var packages: Array = []
var _enabled: Dictionary = {}


func _ready() -> void:
	_ensure_dirs()
	_load_config()
	refresh()


## Absolute path of the game installation's mods folder.
func get_mods_dir() -> String:
	if OS.has_feature("editor") or not OS.has_feature("template"):
		return ProjectSettings.globalize_path(PROJECT_MODS_DIR)

	var exe_mods := OS.get_executable_path().get_base_dir().path_join("mods")
	if DirAccess.dir_exists_absolute(exe_mods):
		return exe_mods
	var bundled := ProjectSettings.globalize_path(PROJECT_MODS_DIR)
	if DirAccess.dir_exists_absolute(bundled):
		return bundled
	return exe_mods


func get_cache_dir() -> String:
	return get_mods_dir().path_join(CACHE_DIR_NAME)


func refresh() -> void:
	packages.clear()
	_ensure_dirs()
	_scan_root(get_mods_dir(), "游戏目录")
	_resolve_states()
	# Core is always loaded first; later packages override earlier ones.
	packages.sort_custom(_sort_packages)
	_save_config()
	apply_changes()
	mods_changed.emit()


func apply_changes() -> void:
	var db := get_node_or_null("/root/UnitDB")
	if db != null and db.has_method("reload"):
		db.reload()


func _sort_packages(a: Dictionary, b: Dictionary) -> bool:
	var a_required := bool(a.get("required", false))
	var b_required := bool(b.get("required", false))
	if a_required != b_required:
		return a_required
	return str(a.get("id", "")) < str(b.get("id", ""))


func set_enabled(package_id: String, value: bool, apply_now := true) -> void:
	for package in packages:
		if str(package["id"]) != package_id:
			continue
		if bool(package["required"]):
			return
		package["enabled"] = value
		_enabled[package_id] = value
		_save_config()
		mods_changed.emit()
		if apply_now:
			apply_changes()
		return


func get_packages() -> Array:
	return packages.duplicate(true)


func get_enabled_package_paths() -> Array:
	var paths: Array = []
	for package in packages:
		if not bool(package["enabled"]):
			continue
		var path := str(package["path"])
		if not path.is_empty():
			paths.append(path)
	return paths


func get_user_mods_dir() -> String:
	return get_mods_dir()


func open_user_mods_dir() -> void:
	_ensure_dirs()
	OS.shell_open(get_mods_dir())


func enabled_package_count() -> int:
	var count := 0
	for package in packages:
		if bool(package["enabled"]):
			count += 1
	return count


# --- discovery --------------------------------------------------------------

func _scan_root(root: String, source: String) -> void:
	var dir := DirAccess.open(root)
	if dir == null:
		return

	dir.list_dir_begin()
	var entry := dir.get_next()
	while not entry.is_empty():
		if entry.begins_with("."):
			entry = dir.get_next()
			continue

		var full_path := root.path_join(entry)
		if dir.current_is_dir():
			_add_folder_package(full_path, entry, source)
		elif entry.get_extension().to_lower() == "zip":
			_add_zip_package(full_path, entry.get_basename(), source)

		entry = dir.get_next()
	dir.list_dir_end()


func _add_folder_package(path: String, base_id: String, source: String) -> void:
	var ini_count := _count_ini(path)
	if ini_count <= 0:
		return
	var package_id := _unique_id(base_id)
	var manifest := _read_manifest(path)
	packages.append({
		"id": package_id,
		"name": str(manifest.get("name", package_id)),
		"author": str(manifest.get("author", "")),
		"description": str(manifest.get("description", "")),
		"source": source,
		"kind": "文件夹",
		"path": path,
		"ini_count": ini_count,
		"default_enabled": _as_bool(manifest.get("default_enabled", true)),
	})


func _add_zip_package(zip_path: String, base_id: String, source: String) -> void:
	var package_id := _unique_id(base_id)
	var dest := get_cache_dir().path_join(package_id)
	if not _extract_zip(zip_path, dest):
		push_warning("ModManager: failed to extract %s" % zip_path)
		return

	var ini_count := _count_ini(dest)
	if ini_count <= 0:
		return
	var manifest := _read_manifest(dest)
	packages.append({
		"id": package_id,
		"name": str(manifest.get("name", package_id)),
		"author": str(manifest.get("author", "")),
		"description": str(manifest.get("description", "")),
		"source": source,
		"kind": "压缩包",
		"path": dest,
		"ini_count": ini_count,
		"default_enabled": _as_bool(manifest.get("default_enabled", true)),
	})


func _unique_id(base_id: String) -> String:
	var candidate := base_id
	var suffix := 2
	while _has_package_id(candidate):
		candidate = "%s_%d" % [base_id, suffix]
		suffix += 1
	return candidate


func _has_package_id(package_id: String) -> bool:
	for package in packages:
		if str(package["id"]) == package_id:
			return true
	return false


func _resolve_states() -> void:
	for package in packages:
		var package_id := str(package["id"])
		if package_id == CORE_ID:
			package["required"] = true
			package["enabled"] = true
			continue

		package["required"] = false
		package["enabled"] = bool(_enabled.get(package_id, package["default_enabled"]))


# --- package helpers --------------------------------------------------------

func _count_ini(path: String) -> int:
	var total := 0
	var dir := DirAccess.open(path)
	if dir == null:
		return 0

	dir.list_dir_begin()
	var entry := dir.get_next()
	while not entry.is_empty():
		if entry.begins_with("."):
			entry = dir.get_next()
			continue
		var full_path := path.path_join(entry)
		if dir.current_is_dir():
			total += _count_ini(full_path)
		elif entry.get_extension().to_lower() == "ini" and entry.to_lower() != "mod.ini":
			total += 1
		entry = dir.get_next()
	dir.list_dir_end()
	return total


func _read_manifest(package_path: String) -> Dictionary:
	var manifest_path := _find_manifest(package_path, 0)
	if manifest_path.is_empty():
		return {}
	return _parse_manifest(manifest_path)


func _find_manifest(path: String, depth: int) -> String:
	for manifest_name in ["mod.ini", "mod-info.txt"]:
		var direct := path.path_join(manifest_name)
		if FileAccess.file_exists(direct):
			return direct
	if depth >= 2:
		return ""

	var dir := DirAccess.open(path)
	if dir == null:
		return ""
	dir.list_dir_begin()
	var entry := dir.get_next()
	while not entry.is_empty():
		if not entry.begins_with(".") and dir.current_is_dir():
			var found := _find_manifest(path.path_join(entry), depth + 1)
			if not found.is_empty():
				dir.list_dir_end()
				return found
		entry = dir.get_next()
	dir.list_dir_end()
	return ""


func _parse_manifest(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}

	var values: Dictionary = {}
	var current := ""
	while not file.eof_reached():
		var line := file.get_line().strip_edges()
		if line.is_empty() or line.begins_with("#") or line.begins_with(";"):
			continue
		if line.begins_with("[") and line.ends_with("]"):
			current = line.substr(1, line.length() - 2).strip_edges()
			continue
		if current != "mod":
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
		var key := line.substr(0, split).strip_edges().to_lower()
		var value := line.substr(split + 1).strip_edges()
		if value.length() >= 2 and value.begins_with("\"") and value.ends_with("\""):
			value = value.substr(1, value.length() - 2)
		values[key] = value

	return {
		"name": values.get("name", values.get("title", "")),
		"author": values.get("author", ""),
		"description": values.get("description", ""),
		"default_enabled": values.get("default_enabled", "true"),
	}


# --- zip --------------------------------------------------------------------

func _extract_zip(zip_path: String, dest: String) -> bool:
	_clear_dir(dest)
	DirAccess.make_dir_recursive_absolute(dest)

	var reader := ZIPReader.new()
	if reader.open(zip_path) != OK:
		return false

	for file_path in reader.get_files():
		var entry: String = str(file_path).replace("\\", "/")
		if entry.is_empty() or entry.ends_with("/"):
			continue
		if entry.begins_with("/") or entry.contains(".."):
			continue

		var target := dest.path_join(entry)
		DirAccess.make_dir_recursive_absolute(target.get_base_dir())
		var data := reader.read_file(str(file_path))
		var file := FileAccess.open(target, FileAccess.WRITE)
		if file != null:
			file.store_buffer(data)
			file.close()

	reader.close()
	return true


func _clear_dir(path: String) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		return

	dir.list_dir_begin()
	var entry := dir.get_next()
	while not entry.is_empty():
		if entry != "." and entry != "..":
			var child := path.path_join(entry)
			if dir.current_is_dir():
				_clear_dir(child)
			dir.remove(entry)
		entry = dir.get_next()
	dir.list_dir_end()


# --- dirs / config ----------------------------------------------------------

func _ensure_dirs() -> void:
	DirAccess.make_dir_recursive_absolute(get_mods_dir())
	DirAccess.make_dir_recursive_absolute(get_cache_dir())


func _load_config() -> void:
	_enabled.clear()
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) != OK:
		return
	if not config.has_section("mods"):
		return
	for key in config.get_section_keys("mods"):
		_enabled[key] = bool(config.get_value("mods", key))


func _save_config() -> void:
	var config := ConfigFile.new()
	for package in packages:
		if bool(package["required"]):
			continue
		config.set_value("mods", str(package["id"]), bool(package["enabled"]))
	config.save(CONFIG_PATH)


func _as_bool(value) -> bool:
	if value is bool:
		return value
	return str(value).strip_edges().to_lower() in ["true", "1", "yes", "on"]