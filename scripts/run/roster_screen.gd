class_name RosterScreen
extends Control

## Party roster with stat display and two-hero comparison.
## Data comes from RunManager.party. No editing rules yet (M5/M6).

var _detail: Label
var _compare: Label
var _first: HeroInstance = null

func _ready() -> void:
	var title := Label.new()
	title.text = "ROSTER (heroes, roles, synergies)"
	title.add_theme_font_size_override("font_size", 16)
	title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 48.0
	add_child(title)

	var row := HBoxContainer.new()
	row.position = Vector2(8, 90)
	add_child(row)
	for hero in RunManager.party.members:
		var button := Button.new()
		button.text = _hero_title(hero)
		button.pressed.connect(_on_pick.bind(hero))
		row.add_child(button)

	_detail = Label.new()
	_detail.add_theme_font_size_override("font_size", 13)
	_detail.position = Vector2(8, 130)
	add_child(_detail)

	_compare = Label.new()
	_compare.add_theme_font_size_override("font_size", 13)
	_compare.position = Vector2(330, 130)
	add_child(_compare)

	_show_synergies()

	var back := Button.new()
	back.text = "Back to Preparation"
	back.custom_minimum_size = Vector2(220, 36)
	back.position = Vector2(8, 300)
	back.pressed.connect(func() -> void: RunManager.show_screen(RunManager.SCREEN_PREPARATION))
	add_child(back)

func _hero_title(hero: HeroInstance) -> String:
	var definition: HeroDefinition = hero.load_definition()
	if definition == null:
		return hero.hero_id
	return "%s Lv%d" % [definition.display_name, hero.level]

func _on_pick(hero: HeroInstance) -> void:
	if _first == null:
		_first = hero
		_detail.text = _hero_text(hero)
		_compare.text = "Pick a second hero to compare."
	else:
		_compare.text = _compare_text(_first, hero)
		_first = null

func _hero_text(hero: HeroInstance) -> String:
	var hero_def: HeroDefinition = hero.load_definition()
	if hero_def == null:
		return hero.hero_id
	var stats: UnitStats = RunManager.party.battle_stats_for(hero)
	var lines := [
		"%s (%s, %s)" % [hero_def.display_name, hero_def.role, hero_def.rarity],
		"Level %d  xp %d/%d  hp %d%%" % [hero.level, hero.xp, HeroInstance.xp_for_next(hero.level), int(hero.hp_pct * 100.0)],
		"HP %.0f  ATK %.1f  DEF %.1f" % [stats.max_hp, stats.attack, stats.defense],
		"Traits: %s" % ", ".join(hero_def.trait_ids),
	]
	return "\n".join(lines)

func _compare_text(a: HeroInstance, b: HeroInstance) -> String:
	var sa: UnitStats = RunManager.party.battle_stats_for(a)
	var sb: UnitStats = RunManager.party.battle_stats_for(b)
	return "%s vs %s\nHP %+.0f\nATK %+.1f\nDEF %+.1f" % [a.hero_id, b.hero_id, sb.max_hp - sa.max_hp, sb.attack - sa.attack, sb.defense - sa.defense]

func _show_synergies() -> void:
	var parts: Array[String] = []
	for trait_id in RunManager.party.compute_synergies().keys():
		var entry: Dictionary = RunManager.party.compute_synergies()[trait_id]
		var mark := "ACTIVE" if int(entry["tier"]) > 0 else "off"
		parts.append("%s x%d [%s]" % [trait_id, int(entry["count"]), mark])
	_detail.text = "Synergies: %s\n\nPick a hero." % "  ".join(parts)
