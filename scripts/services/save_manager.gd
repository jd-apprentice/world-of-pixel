extends Node

## Versioned saves: game settings, meta progress, run snapshots.
## Template PlayerConfig owns audio, video, locale and input bindings
## in user://player_config.cfg. This manager never touches those.
## All writes are atomic (tmp file plus rename). All reads tolerate
## missing files, corrupt content and unknown versions.

const FORMAT_VERSION := 1
const META_PATH := "user://save/meta_v1.cfg"
const RUN_PATH := "user://save/run_v1.cfg"
const SETTINGS_PATH := "user://save/settings_v1.cfg"

const META_DEFAULTS := {
	"runs_completed": 0,
	"runs_won": 0,
	"best_node": 0,
	"total_gold": 0,
	"unlocks": [],
}

const SETTINGS_DEFAULTS := {
	"reduced_flashes": false,
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

# Settings (game specific, persisted immediately on set).

func get_setting(key: String) -> Variant:
	var data := _read_config(SETTINGS_PATH, false)
	if data.is_empty():
		return SETTINGS_DEFAULTS.get(key)
	return data.get(key, SETTINGS_DEFAULTS.get(key))

func set_setting(key: String, value: Variant) -> bool:
	var data := _read_config(SETTINGS_PATH, false)
	if data.is_empty():
		data = SETTINGS_DEFAULTS.duplicate()
	data[key] = value
	return _write_atomic(SETTINGS_PATH, data)

# Meta progress (tolerant reader: merges defaults, migrates v0).

func save_meta(data: Dictionary) -> bool:
	return _write_atomic(META_PATH, _with_version(data))

func load_meta() -> Dictionary:
	var raw := _read_config(META_PATH, false)
	if raw.is_empty():
		return META_DEFAULTS.duplicate()
	if int(raw.get("format_version", 0)) > FORMAT_VERSION:
		push_warning("SaveManager: meta from a newer version, using defaults")
		return META_DEFAULTS.duplicate()
	var out := META_DEFAULTS.duplicate()
	for key in raw.keys():
		out[key] = raw[key]
	return out

# Run snapshots (tolerates pre-inventory files, rejects newer ones).

func save_run_snapshot(data: Dictionary) -> bool:
	return _write_atomic(RUN_PATH, _with_version(data))

func load_run_snapshot() -> Dictionary:
	var raw := _read_config(RUN_PATH, false)
	if raw.is_empty():
		return {}
	var version := int(raw.get("format_version", 0))
	if version == 0:
		raw["format_version"] = FORMAT_VERSION
		return raw
	if version != FORMAT_VERSION:
		push_warning("SaveManager: unsupported run version %d" % version)
		return {}
	return raw

## Deletes the run snapshot and resets meta. Settings survive.
func wipe_progress() -> bool:
	var ok := true
	if FileAccess.file_exists(RUN_PATH):
		if DirAccess.remove_absolute(RUN_PATH) != OK:
			push_warning("SaveManager: cannot delete run file")
			ok = false
	if not save_meta(META_DEFAULTS.duplicate()):
		ok = false
	return ok

func _with_version(data: Dictionary) -> Dictionary:
	var payload := data.duplicate()
	payload["format_version"] = FORMAT_VERSION
	return payload

func _write_atomic(path: String, data: Dictionary) -> bool:
	var dir := path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		if DirAccess.make_dir_recursive_absolute(dir) != OK:
			push_warning("SaveManager: cannot create save dir: %s" % dir)
			return false
	var tmp_path := path + ".tmp"
	var cfg := ConfigFile.new()
	for key in data.keys():
		cfg.set_value("save", str(key), data[key])
	if cfg.save(tmp_path) != OK:
		push_warning("SaveManager: failed to write tmp file: %s" % tmp_path)
		return false
	if DirAccess.rename_absolute(tmp_path, path) != OK:
		push_warning("SaveManager: failed to commit save file: %s" % path)
		return false
	return true

func _read_config(path: String, _strict: bool) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		push_warning("SaveManager: corrupt or unreadable save: %s" % path)
		return {}
	if not cfg.has_section("save"):
		push_warning("SaveManager: missing save section: %s" % path)
		return {}
	var out := {}
	for key in cfg.get_section_keys("save"):
		out[key] = cfg.get_value("save", key)
	return out
