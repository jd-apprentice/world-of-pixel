extends SceneTree

## Prompt 08 drills: settings, meta defaults and migration, corrupt
## files, version handling, wipe, snapshot compatibility, flash flag.
## Touches the real user://save dir with backup and restore.
## Run: godot --headless --path . --script res://tests/test_save.gd

const Saver := preload("res://scripts/services/save_manager.gd")

var _failures := 0
var _saver: Node
var _backup := {}

func _initialize() -> void:
	_saver = Saver.new()
	_run_all()
	quit(_failures)

func _check(label: String, condition: bool) -> void:
	print("SAVE %s: %s" % [label, "PASS" if condition else "FAIL"])
	if not condition:
		_failures += 1

func _paths() -> Array:
	return [Saver.META_PATH, Saver.RUN_PATH, Saver.SETTINGS_PATH]

func _backup_files() -> void:
	_backup.clear()
	for path in _paths():
		if FileAccess.file_exists(path):
			_backup[path] = FileAccess.get_file_as_bytes(path)
		else:
			_backup[path] = null

func _restore_files() -> void:
	for path in _paths():
		if _backup.get(path) == null:
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(path)
		else:
			var file := FileAccess.open(path, FileAccess.WRITE)
			file.store_buffer(_backup[path])
			file.close()

func _clear_files() -> void:
	for path in _paths():
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)

func _write_raw(path: String, text: String) -> void:
	var dir := path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_recursive_absolute(dir)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()

func _run_all() -> void:
	_backup_files()
	_settings()
	_meta_defaults()
	_meta_migrate()
	_meta_newer()
	_meta_partial()
	_run_legacy()
	_run_newer()
	_corrupt()
	_wipe()
	_snapshot_compat()
	_flash_flag()
	_restore_files()

func _settings() -> void:
	_check("default flash off", bool(_saver.get_setting("reduced_flashes")) == false)
	_saver.set_setting("reduced_flashes", true)
	_check("setting roundtrip", bool(_saver.get_setting("reduced_flashes")) == true)
	_check("unknown key default", _saver.get_setting("nope") == null)

func _meta_defaults() -> void:
	_clear_files()
	var meta: Dictionary = _saver.load_meta()
	_check("missing meta gives defaults", int(meta["runs_completed"]) == 0 and meta.has("unlocks"))
	_saver.save_meta({"runs_completed": 2})
	_check("meta roundtrip", int(_saver.load_meta()["runs_completed"]) == 2)

func _meta_migrate() -> void:
	_clear_files()
	_write_raw(Saver.META_PATH, "[save]\nruns_completed=3\n")
	var meta: Dictionary = _saver.load_meta()
	_check("v0 keeps values", int(meta["runs_completed"]) == 3)
	_check("v0 gains new keys", meta.has("best_node") and meta.has("unlocks"))

func _meta_newer() -> void:
	_clear_files()
	_write_raw(Saver.META_PATH, "[save]\nformat_version=999\nruns_completed=9\n")
	var meta: Dictionary = _saver.load_meta()
	_check("newer meta falls back", int(meta["runs_completed"]) == 0)

func _meta_partial() -> void:
	_clear_files()
	_write_raw(Saver.META_PATH, "[save]\nformat_version=1\nruns_completed=5\n")
	var meta: Dictionary = _saver.load_meta()
	_check("partial meta merges", int(meta["runs_completed"]) == 5 and int(meta["runs_won"]) == 0)

func _run_legacy() -> void:
	_clear_files()
	_write_raw(Saver.RUN_PATH, "[save]\nseed_value=7\nstatus=\"ongoing\"\n")
	var snap: Dictionary = _saver.load_run_snapshot()
	_check("versionless run loads", int(snap.get("seed_value", 0)) == 7)

func _run_newer() -> void:
	_clear_files()
	_write_raw(Saver.RUN_PATH, "[save]\nformat_version=999\nstatus=\"ongoing\"\n")
	_check("newer run rejected", _saver.load_run_snapshot().is_empty())

func _corrupt() -> void:
	_clear_files()
	_write_raw(Saver.META_PATH, "not a config {{{")
	_write_raw(Saver.RUN_PATH, "not a config {{{")
	_check("corrupt meta safe", int(_saver.load_meta()["runs_completed"]) == 0)
	_check("corrupt run safe", _saver.load_run_snapshot().is_empty())

func _wipe() -> void:
	_clear_files()
	_saver.save_meta({"runs_completed": 4})
	_saver.save_run_snapshot({"seed_value": 1, "status": "ongoing"})
	_check("wipe ok", _saver.wipe_progress())
	_check("run file gone", not FileAccess.file_exists(Saver.RUN_PATH))
	_check("meta reset", int(_saver.load_meta()["runs_completed"]) == 0)

func _snapshot_compat() -> void:
	var flow := RunFlow.new()
	flow.start_new("zone_glacier", 5)
	var snap: Dictionary = flow.snapshot()
	snap.erase("inventory")
	for entry in snap["party"]:
		entry.erase("equipment")
	var loaded := RunFlow.new()
	_check("pre-inventory snapshot loads", loaded.load_snapshot(snap))
	_check("missing equipment defaults", (loaded.party.members[0].equipment as Dictionary).is_empty())

func _flash_flag() -> void:
	var arena := BattleController.new()
	root.add_child(arena)
	arena.reduced_flashes = true
	var stats := UnitStats.new()
	var unit: BattleUnit = arena.add_unit("H", "heroes", stats, Vector2(100, 150))
	_check("flag reaches units", unit.reduced_flashes)
	arena.queue_free()
