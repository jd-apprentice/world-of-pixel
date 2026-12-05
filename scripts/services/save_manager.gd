extends Node

## Versioned save stub for Milestone 0. Atomic writes, no node refs.
## Real run snapshot and meta saves arrive in M4/M8.
## Template GlobalState keeps handling settings and level states.

const FORMAT_VERSION := 1
const META_PATH := "user://save/meta_v1.cfg"
const RUN_PATH := "user://save/run_v1.cfg"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func save_meta(data: Dictionary) -> bool:
	var payload := data.duplicate()
	payload["format_version"] = FORMAT_VERSION
	return _write_atomic(META_PATH, payload)

func load_meta() -> Dictionary:
	return _read_config(META_PATH)

func save_run_snapshot(data: Dictionary) -> bool:
	var payload := data.duplicate()
	payload["format_version"] = FORMAT_VERSION
	return _write_atomic(RUN_PATH, payload)

func load_run_snapshot() -> Dictionary:
	return _read_config(RUN_PATH)

func _write_atomic(path: String, data: Dictionary) -> bool:
	var dir := path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		var err := DirAccess.make_dir_recursive_absolute(dir)
		if err != OK:
			push_warning("SaveManager: cannot create save dir: %s" % dir)
			return false
	var tmp_path := path + ".tmp"
	var cfg := ConfigFile.new()
	cfg.set_value("save", "format_version", FORMAT_VERSION)
	for key in data.keys():
		cfg.set_value("save", str(key), data[key])
	if cfg.save(tmp_path) != OK:
		push_warning("SaveManager: failed to write tmp file: %s" % tmp_path)
		return false
	if DirAccess.rename_absolute(tmp_path, path) != OK:
		push_warning("SaveManager: failed to commit save file: %s" % path)
		return false
	return true

func _read_config(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		push_warning("SaveManager: corrupt or unreadable save: %s" % path)
		return {}
	var out := {}
	for key in cfg.get_section_keys("save"):
		out[key] = cfg.get_value("save", key)
	if int(out.get("format_version", 0)) != FORMAT_VERSION:
		push_warning("SaveManager: unsupported save version in %s" % path)
		return {}
	return out
