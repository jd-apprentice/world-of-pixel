class_name AbilitySlot
extends PanelContainer

## One hero action slot. Shows the role letter and live cooldown.
## Auto battler: display only, the sim drives itself.

var _letter: Label
var _cooldown: Label
var _unit: BattleUnit = null

func _ready() -> void:
	custom_minimum_size = Vector2(48, 48)
	add_theme_stylebox_override("panel", UiStyle.panel())
	_letter = Label.new()
	_letter.add_theme_font_size_override("font_size", UiStyle.FONT_L)
	_letter.add_theme_color_override("font_color", UiStyle.TEXT)
	_letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_letter.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_letter)
	_cooldown = Label.new()
	_cooldown.add_theme_font_size_override("font_size", UiStyle.FONT_S)
	_cooldown.add_theme_color_override("font_color", UiStyle.GOLD)
	_cooldown.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_cooldown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_cooldown)
	if _unit != null:
		_letter.text = _role_letter(_unit.role)

func bind(unit: BattleUnit) -> void:
	_unit = unit
	if is_instance_valid(_letter):
		_letter.text = _role_letter(unit.role)
	tooltip_text = "%s: %s" % [unit.display_name, _role_text(unit.role)]

func _process(_delta: float) -> void:
	if _unit == null or not is_instance_valid(_unit):
		return
	if _cooldown == null:
		return
	if _unit.state == BattleUnit.State.DEAD:
		_cooldown.text = "X"
	elif _unit._cooldown > 0.0:
		_cooldown.text = "%d" % int(ceil(_unit._cooldown))
	else:
		_cooldown.text = "GO"

func _role_letter(role: String) -> String:
	match role:
		"tank":
			return "T"
		"melee_dps":
			return "M"
		"ranged_dps":
			return "R"
		"healer":
			return "+"
		"summoner":
			return "S"
	return "?"

func _role_text(role: String) -> String:
	match role:
		"tank":
			return "taunts enemies"
		"melee_dps":
			return "close fighter"
		"ranged_dps":
			return "kites at range"
		"healer":
			return "heals allies"
		"summoner":
			return "calls minions"
	return role
