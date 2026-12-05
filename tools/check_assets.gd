extends SceneTree

## Asset checker. Lists missing files and unexpected dimensions.
## Run: godot --headless --path . --script res://tools/check_assets.gd
## Exit code 0 means clean, 1 means problems found.

var _failures := 0

func _initialize() -> void:
	_project_filter()
	_required()
	quit(1 if _failures > 0 else 0)

func _report(ok: bool, label: String, detail: String = "") -> void:
	print("ASSET %s %s %s" % ["OK " if ok else "MISS", label, detail])
	if not ok:
		_failures += 1

func _project_filter() -> void:
	var mode: int = ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter", -1)
	_report(int(mode) == 0, "nearest filter default", "(mode=%s)" % str(mode))

func _required() -> void:
	for entry in AssetRegistry.required():
		_check_file(str(entry[0]), str(entry[1]), _expected_size(str(entry[1])))

func _expected_size(path: String) -> Vector2:
	if path.contains("/bosses/"):
		return Vector2(512, 128)
	if path.contains("/characters/"):
		return Vector2(384, 64) if path.ends_with(".png") and not path.contains("portrait") else Vector2(64, 64)
	if path.contains("/items/"):
		return Vector2(32, 32)
	if path.contains("/vfx/"):
		return Vector2(96, 24)
	if path.contains("/backgrounds/"):
		return Vector2(640, 360)
	return Vector2.ZERO

func _check_file(label: String, path: String, expected: Vector2) -> void:
	if path.is_empty() or not ResourceLoader.exists(path):
		_report(false, label, path)
		return
	var tex := ResourceLoader.load(path) as Texture2D
	if tex == null:
		_report(false, label, "%s (unloadable)" % path)
		return
	if expected != Vector2.ZERO and tex.get_size() != expected:
		_report(false, label, "%s size %s, want %s" % [path, str(tex.get_size()), str(expected)])
		return
	_report(true, label, "%s %s" % [path, str(tex.get_size())])
