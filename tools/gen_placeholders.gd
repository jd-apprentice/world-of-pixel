extends SceneTree

## Procedural placeholders at locked sizes. Deterministic (seed 7).
## Run: godot --headless --path . --script res://tools/gen_placeholders.gd
## MUSE finals overwrite the same paths later. Never hand-edit output.

const NIGHT := Color("#0d1626")
const STEEL := Color("#4a6b8a")
const ICE := Color("#9fd8ff")
const SNOW := Color("#e8f4ff")
const EMBER := Color("#ff9a3d")
const BLOOD := Color("#c0392b")
const GOLD := Color("#e8c25a")
const LEATHER := Color("#6b4a2f")
const GOBLIN_SKIN := Color("#6da544")
const BONE := Color("#d8cfb0")

var _rng := RandomNumberGenerator.new()

func _initialize() -> void:
	_rng.seed = 7
	_units()
	_boss()
	_portraits()
	_icons()
	_vfx()
	_backgrounds()
	_audio()
	print("PLACEHOLDERS done")
	quit()

# Primitives.

func _img(w: int, h: int) -> Image:
	return Image.create_empty(w, h, false, Image.FORMAT_RGBA8)

func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)

func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for j in range(y, y + h):
		for i in range(x, x + w):
			_px(img, i, j, c)

func _line(img: Image, x0: int, y0: int, x1: int, y1: int, c: Color) -> void:
	var steps := maxi(abs(x1 - x0), abs(y1 - y0))
	for s in range(steps + 1):
		var t := float(s) / float(maxi(steps, 1))
		_px(img, int(round(lerpf(x0, x1, t))), int(round(lerpf(y0, y1, t))), c)

func _save(img: Image, path: String) -> void:
	if FileAccess.file_exists(path):
		print("gen_placeholders: kept existing ", path)
		return
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	if img.save_png(path) != OK:
		push_error("gen failed: %s" % path)

func _white_out(img: Image, x0: int, w: int) -> void:
	for y in range(img.get_height()):
		for x in range(x0, x0 + w):
			var c := img.get_pixel(x, y)
			if c.a > 0.0:
				img.set_pixel(x, y, Color(1, 1, 1, c.a))

# Units: 64x64 strips of 4 (idle, move, attack, hit). Facing +1 right.

func _humanoid(img: Image, fx: int, body: Color, trim: Color, weapon: String, facing: int, elite: bool = false) -> void:
	var dir := facing
	var cx := fx + 32
	var skin := Color("#e8c39a")
	# legs
	_rect(img, cx - 7, 48, 5, 12, NIGHT)
	_rect(img, cx + 2, 48, 5, 12, NIGHT)
	# torso
	_rect(img, cx - 10, 30, 20, 19, body)
	_rect(img, cx - 10, 30, 20, 3, trim)
	# head
	_rect(img, cx - 6, 20, 12, 10, skin)
	_px(img, cx - 3 + dir, 24, NIGHT)
	_px(img, cx + 1 + dir, 24, NIGHT)
	if elite:
		_rect(img, cx - 8, 14, 4, 6, ICE)
		_rect(img, cx + 4, 14, 4, 6, ICE)
	# weapon side
	var wx := cx + 10 if dir > 0 else cx - 10
	match weapon:
		"sword":
			_line(img, wx, 44, wx + dir * 2, 26, BONE)
			_rect(img, wx - 3, 42, 7, 3, GOLD)
		"bow":
			_line(img, wx, 24, wx, 46, LEATHER)
			_line(img, wx, 24, wx - dir * 3, 35, SNOW)
			_line(img, wx - dir * 3, 35, wx, 46, SNOW)
		"staff":
			_line(img, wx, 12, wx, 50, LEATHER)
			_rect(img, wx - 2, 8, 5, 5, ICE)
			_px(img, wx, 10, EMBER)
		"knife":
			_line(img, wx, 42, wx + dir * 6, 38, BONE)
		"sling":
			_line(img, wx, 30, wx + dir * 8, 36, LEATHER)
			_px(img, wx + dir * 8, 36, SNOW)
		"club":
			_rect(img, wx - 2, 18, 6, 26, LEATHER)
			_rect(img, wx - 3, 14, 8, 6, STEEL)
		"censer":
			_line(img, wx, 26, wx, 34, GOLD)
			_rect(img, wx - 2, 34, 5, 5, Color("#8a9a5b"))
	_eyes(img, fx, dir, elite)

func _eyes(img: Image, fx: int, dir: int, elite: bool) -> void:
	var cx := fx + 32
	var c := EMBER if elite else BLOOD
	_px(img, cx - 3 + dir, 24, c)
	_px(img, cx + 1 + dir, 24, c)

func _unit(variant: Dictionary) -> void:
	var strip := _img(384, 64)
	var facing: int = variant.get("facing", 1)
	var order := [0, 0, 1, 1, 2, 3]
	for f in range(6):
		var ox := 0
		if f in [1, 3]:
			ox = facing
		var tmp := _img(64, 64)
		_humanoid(tmp, 0, variant["body"], variant["trim"], variant["weapon"], facing, bool(variant.get("elite", false)))
		if f == 4 and str(variant["weapon"]) == "sword":
			_line(tmp, 32 + facing * 10, 40, 32 + facing * 26, 30, BONE)
		for y in range(64):
			for x in range(64):
				var c := tmp.get_pixel(x, y)
				if c.a > 0.0:
					strip.set_pixel(f * 64 + x + (ox if y > 30 else 0), y, c)
		if f == 5:
			_white_out(strip, f * 64, 64)
	_save(strip, str(variant["path"]))

func _units() -> void:
	var heroes := [
		{"path": "res://assets/characters/heroes/knight/knight.png", "body": STEEL, "trim": ICE, "weapon": "sword", "facing": 1},
		{"path": "res://assets/characters/heroes/brawler/brawler.png", "body": LEATHER, "trim": BLOOD, "weapon": "sword", "facing": 1},
		{"path": "res://assets/characters/heroes/archer/archer.png", "body": NIGHT, "trim": ICE, "weapon": "bow", "facing": 1},
		{"path": "res://assets/characters/heroes/priest/priest.png", "body": NIGHT, "trim": GOLD, "weapon": "staff", "facing": 1},
	]
	var enemies := [
		{"path": "res://assets/characters/enemies/goblin/goblin.png", "body": GOBLIN_SKIN, "trim": LEATHER, "weapon": "knife", "facing": -1},
		{"path": "res://assets/characters/enemies/slinger/slinger.png", "body": STEEL, "trim": BONE, "weapon": "sling", "facing": -1},
		{"path": "res://assets/characters/enemies/brute/brute.png", "body": Color("#5a5a66"), "trim": BLOOD, "weapon": "club", "facing": -1},
		{"path": "res://assets/characters/enemies/acolyte/acolyte.png", "body": Color("#3a3a44"), "trim": Color("#8a9a5b"), "weapon": "censer", "facing": -1},
		{"path": "res://assets/characters/enemies/broodmother/broodmother.png", "body": Color("#5b3a6e"), "trim": Color("#b8a53d"), "weapon": "censer", "facing": -1},
		{"path": "res://assets/characters/enemies/brute_elite/brute_elite.png", "body": Color("#5a5a66"), "trim": ICE, "weapon": "club", "facing": -1, "elite": true},
	]
	for spec in heroes + enemies:
		_unit(spec)

func _boss() -> void:
	var strip := _img(512, 128)
	for f in range(4):
		var fx := f * 128
		var cx := fx + 64
		_rect(strip, cx - 30, 60, 60, 64, STEEL)
		_rect(strip, cx - 38, 40, 22, 26, NIGHT)
		_rect(strip, cx + 16, 40, 22, 26, NIGHT)
		_rect(strip, cx - 14, 44, 28, 20, NIGHT)
		_rect(strip, cx - 8, 84, 16, 12, EMBER if f >= 2 else BLOOD)
		_line(strip, cx - 30, 70, cx - 44, 100, ICE)
		_line(strip, cx + 30, 70, cx + 44, 100, ICE)
		if f == 3:
			_white_out(strip, fx, 128)
	_save(strip, "res://assets/characters/bosses/frost_guardian/frost_guardian.png")

func _portraits() -> void:
	var specs := {"knight": STEEL, "brawler": LEATHER, "archer": NIGHT, "priest": GOLD}
	for hero_id in specs.keys():
		var img := _img(64, 64)
		_rect(img, 0, 0, 64, 64, NIGHT)
		_rect(img, 14, 12, 36, 30, Color("#e8c39a"))
		_rect(img, 14, 12, 36, 8, specs[hero_id])
		_px(img, 26, 28, NIGHT)
		_px(img, 38, 28, NIGHT)
		_rect(img, 10, 42, 44, 22, specs[hero_id])
		_save(img, "res://assets/characters/heroes/%s/portrait.png" % hero_id)

func _icons() -> void:
	var names := ["iron_sword", "ranger_bow", "ritual_staff", "iron_plate", "leather_garb", "wolf_fang", "oath_ring", "healing_potion", "frost_salve", "frostbell", "ember_charm", "frost_shard"]
	for i in names.size():
		var img := _img(32, 32)
		var c: Color = [STEEL, LEATHER, ICE, STEEL, LEATHER, BONE, GOLD, Color("#58d658"), ICE, ICE, EMBER, ICE][i]
		_rect(img, 8, 8, 16, 16, NIGHT)
		_rect(img, 10, 10, 12, 12, c)
		_line(img, 10, 10, 21, 21, SNOW)
		_save(img, "res://assets/items/%s.png" % names[i])

func _vfx() -> void:
	var defs := {"impact": Color("#ffd94d"), "heal": Color("#58d658"), "ice": ICE, "shield": SNOW}
	for key in defs.keys():
		var strip := _img(96, 24)
		for f in range(4):
			var r := 4 + f * 4
			var cx := f * 24 + 12
			for y in range(24):
				for x in range(24):
					var d := Vector2(x - 12, y - 12).length()
					if d < r and d > r - 4:
						strip.set_pixel(cx - 12 + x, y, defs[key])
		_save(strip, "res://assets/vfx/%s/%s.png" % [key, key])

func _ridge(img: Image, y_base: int, amp: float, freq: float, phase: float, c: Color, snow_top: bool) -> void:
	for x in range(img.get_width()):
		var y := int(y_base + sin(x * freq + phase) * amp + sin(x * freq * 2.7 + phase * 2.0) * amp * 0.4)
		for yy in range(y, img.get_height()):
			img.set_pixel(x, yy, c)
		if snow_top:
			for yy in range(y, y + 5):
				_px(img, x, yy, SNOW)

func _backgrounds() -> void:
	for variant in ["zone_glacier", "boss"]:
		var dark: bool = variant == "boss"
		var sky := NIGHT if dark else Color("#16283f")
		var back := _img(640, 360)
		for y in range(360):
			var t := float(y) / 360.0
			for x in range(640):
				back.set_pixel(x, y, sky.lerp(Color("#3d5a7a"), t * 0.5))
		_px(back, 500, 60, SNOW)
		_rect(back, 496, 56, 9, 9, SNOW)
		_ridge(back, 200, 40, 0.01, 1.0, Color("#0a1220") if dark else Color("#24405c"), true)
		_save(back, "res://assets/backgrounds/%s_back.png" % variant)
		var mid := _img(640, 360)
		_ridge(mid, 260, 26, 0.02, 3.0, Color("#0a1420") if dark else Color("#1b3247"), false)
		for x in range(0, 640, 46):
			var h := 40 + (x * 7) % 40
			_rect(mid, x + 10, 300 - h, 10, h, Color("#0a1420") if dark else Color("#14293a"))
		_save(mid, "res://assets/backgrounds/%s_mid.png" % variant)
		var front := _img(640, 360)
		_rect(front, 0, 300, 640, 60, Color("#080d16") if dark else Color("#101c2b"))
		for i in 400:
			_px(front, _rng.randi_range(0, 639), _rng.randi_range(300, 359), SNOW if _rng.randf() > 0.7 else STEEL)
		_rect(front, 0, 0, 40, 360, Color(0, 0, 0, 0.45))
		_rect(front, 600, 0, 40, 360, Color(0, 0, 0, 0.45))
		_save(front, "res://assets/backgrounds/%s_front.png" % variant)
	var menu := _img(640, 360)
	for y in range(360):
		for x in range(640):
			menu.set_pixel(x, y, NIGHT.lerp(Color("#3d5a7a"), float(y) / 720.0))
	_rect(menu, 380, 120, 140, 240, Color("#0a1220"))
	_rect(menu, 420, 170, 60, 190, NIGHT)
	_save(menu, "res://assets/backgrounds/menu.png")

# Audio: 22050 Hz 16-bit mono WAV, peak-normalized placeholders.

func _tone(freq: float, dur: float, vol: float, decay: float, rate: int) -> PackedFloat32Array:
	var n := int(dur * rate)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var t := float(i) / rate
		out[i] = sin(TAU * freq * t) * vol * exp(-t * decay)
	return out

func _mix_into(dst: PackedFloat32Array, src: PackedFloat32Array, at: int) -> void:
	for i in range(src.size()):
		if at + i < dst.size():
			dst[at + i] += src[i]

func _save_wav(path: String, samples: PackedFloat32Array, rate: int) -> void:
	var peak := 0.001
	for s in samples:
		peak = maxf(peak, absf(s))
	var spb := StreamPeerBuffer.new()
	spb.put_data("RIFF".to_ascii_buffer())
	spb.put_32(36 + samples.size() * 2)
	spb.put_data("WAVE".to_ascii_buffer())
	spb.put_data("fmt ".to_ascii_buffer())
	spb.put_32(16)
	spb.put_16(1)
	spb.put_16(1)
	spb.put_32(rate)
	spb.put_32(rate * 2)
	spb.put_16(2)
	spb.put_16(16)
	spb.put_data("data".to_ascii_buffer())
	spb.put_32(samples.size() * 2)
	for s in samples:
		spb.put_16(int(clampf(s / peak * 0.89, -1.0, 1.0) * 32767.0))
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer(spb.data_array)
	file.close()

func _audio() -> void:
	var rate := 22050
	var menu := PackedFloat32Array()
	menu.resize(rate * 6)
	for f in [110.0, 164.81, 220.0, 261.63]:
		var tone := _tone(f, 6.0, 0.12, 0.05, rate)
		_mix_into(menu, tone, 0)
	_save_wav("res://audio/music/menu.wav", menu, rate)
	var beat := 60.0 / 140.0
	var battle := PackedFloat32Array()
	battle.resize(int(rate * 8))
	var bass := [55.0, 55.0, 65.41, 73.42]
	for b in range(18):
		var kick := _tone(110.0 - b * 2.0, 0.18, 0.5, 22.0, rate)
		_mix_into(battle, kick, int(b * beat * rate))
		var note := _tone(bass[b % 4], 0.2, 0.22, 9.0, rate)
		_mix_into(battle, note, int(b * beat * 0.5 * rate))
	var riff := [220.0, 261.63, 293.66, 329.63, 392.0, 329.63, 293.66, 261.63]
	for n in range(16):
		_mix_into(battle, _tone(riff[n % 8], 0.2, 0.14, 10.0, rate), int(n * beat * 0.5 * rate))
	_save_wav("res://audio/music/battle_normal.wav", battle, rate)
	var victory := PackedFloat32Array()
	victory.resize(int(rate * 2.5))
	for n in range(4):
		_mix_into(victory, _tone([440.0, 523.25, 659.25, 880.0][n], 1.6, 0.3, 2.6, rate), int(n * 0.16 * rate))
	_save_wav("res://audio/music/victory.wav", victory, rate)
	var defeat := PackedFloat32Array()
	defeat.resize(int(rate * 2.5))
	for n in range(3):
		_mix_into(defeat, _tone([220.0, 174.61, 164.81][n], 2.0, 0.3, 1.8, rate), int(n * 0.4 * rate))
	_save_wav("res://audio/music/defeat.wav", defeat, rate)
	var hit := PackedFloat32Array()
	hit.resize(int(rate * 0.12))
	for i in range(hit.size()):
		hit[i] = _rng.randf_range(-1.0, 1.0) * 0.5 * exp(-float(i) / rate * 40.0)
	_save_wav("res://audio/sfx/hit.wav", hit, rate)
	var shoot := PackedFloat32Array()
	shoot.resize(int(rate * 0.2))
	for i in range(shoot.size()):
		var t := float(i) / rate
		shoot[i] = sin(TAU * lerpf(1400.0, 300.0, t / 0.2) * t) * 0.4 * exp(-t * 12.0)
	_save_wav("res://audio/sfx/shoot.wav", shoot, rate)
	var coin := PackedFloat32Array()
	coin.resize(int(rate * 0.3))
	_mix_into(coin, _tone(988.0, 0.09, 0.4, 20.0, rate), 0)
	_mix_into(coin, _tone(1319.0, 0.18, 0.4, 14.0, rate), int(0.09 * rate))
	_save_wav("res://audio/sfx/coin.wav", coin, rate)
	var heal := PackedFloat32Array()
	heal.resize(int(rate * 0.5))
	_mix_into(heal, _tone(523.25, 0.4, 0.25, 5.0, rate), 0)
	_mix_into(heal, _tone(784.0, 0.4, 0.25, 5.0, rate), int(0.08 * rate))
	_save_wav("res://audio/sfx/heal.wav", heal, rate)
	var click := _tone(700.0, 0.06, 0.3, 60.0, rate)
	_save_wav("res://audio/sfx/click.wav", click, rate)
