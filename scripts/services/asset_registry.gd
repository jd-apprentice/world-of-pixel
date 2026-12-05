class_name AssetRegistry
extends RefCounted

## Single source of truth for art paths. Convention over config:
## units: assets/characters/<kind>/<id>/<id>.png (384x64, 6 frames)
## portraits: assets/characters/<kind>/<id>/portrait.png (64x64)
## items: assets/items/<id>.png (32x32)
## vfx: assets/vfx/<name>/<name>.png (96x24, 4 frames)
## backgrounds: assets/backgrounds/<zone>_<layer>.png (640x360)
## Missing files return "" and callers fall back to placeholders.
## Nothing here ever crashes on missing art.

const UNIT_FRAMES := 6
const UNIT_CELL := Vector2(64, 64)
const UNIT_ANIMS := {
	"idle": {"frames": [0, 1], "fps": 6, "loop": true},
	"move": {"frames": [2, 3], "fps": 8, "loop": true},
	"attack": {"frames": [4], "fps": 10, "loop": false},
	"hit": {"frames": [5], "fps": 12, "loop": false},
	"cast": {"frames": [4], "fps": 8, "loop": false},
	"death": {"frames": [0], "fps": 6, "loop": false},
}

static func unit_sheet(kind: String, unit_id: String) -> String:
	var direct := "res://assets/characters/%s/%s/%s.png" % [kind, unit_id, unit_id]
	if ResourceLoader.exists(direct):
		return direct
	var boss := "res://assets/characters/bosses/%s/%s.png" % [unit_id, unit_id]
	if ResourceLoader.exists(boss):
		return boss
	return ""

static func portrait(kind: String, unit_id: String) -> String:
	return _check("res://assets/characters/%s/%s/portrait.png" % [kind, unit_id])

static func item_icon(item_id: String) -> String:
	return _check("res://assets/items/%s.png" % item_id)

static func vfx(effect: String) -> String:
	return _check("res://assets/vfx/%s/%s.png" % [effect, effect])

static func background(zone_id: String, layer: String) -> String:
	return _check("res://assets/backgrounds/%s_%s.png" % [zone_id, layer])

static func load_sheet(path: String) -> SpriteFrames:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load_sheet_from(ResourceLoader.load(path) as Texture2D)

static func load_sheet_from(strip: Texture2D) -> SpriteFrames:
	var frames := SpriteFrames.new()
	if strip == null:
		return null
	for anim in UNIT_ANIMS.keys():
		var spec: Dictionary = UNIT_ANIMS[anim]
		frames.add_animation(anim)
		frames.set_animation_loop(anim, bool(spec["loop"]))
		frames.set_animation_speed(anim, float(spec["fps"]))
		for index in spec["frames"]:
			var region := AtlasTexture.new()
			region.atlas = strip
			region.region = Rect2(int(index) * 64, 0, 64, 64)
			frames.add_frame(anim, region)
	if not frames.has_animation("default"):
		frames.add_animation("default")
	return frames

## Required art for the slice. Used by the checker and tests.
static func required() -> Array:
	var needed := []
	for hero_id in ["knight", "brawler", "archer", "priest"]:
		needed.append(["hero sheet", unit_sheet("heroes", hero_id)])
		needed.append(["hero portrait", portrait("heroes", hero_id)])
	for enemy_id in ["skeleton", "elf_hunter", "slime", "brute", "acolyte", "broodmother", "brute_elite", "frost_guardian"]:
		needed.append(["enemy sheet", unit_sheet("enemies", enemy_id)])
	for layer in ["back", "mid", "front"]:
		needed.append(["zone bg", background("zone_glacier", layer)])
	for effect in ["impact", "heal", "ice", "shield"]:
		needed.append(["vfx", vfx(effect)])
	return needed

static func audit() -> Array:
	var missing := []
	for entry in required():
		if str(entry[1]).is_empty():
			missing.append(str(entry[0]))
	return missing

static func _check(path: String) -> String:
	return path if ResourceLoader.exists(path) else ""
