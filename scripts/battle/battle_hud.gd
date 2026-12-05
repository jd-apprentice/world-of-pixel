class_name BattleHud
extends Control

## In-battle overlay. Top strip: encounter name, boss bar, pause/speed.
## Bottom strip: hero unit cards and live ability cooldowns.
## Stays inside the top 60 and bottom 54 pixels so the arena reads clear.

var _arena: BattleController
var _cards: Array[UnitCard] = []

func setup(arena: BattleController, encounter_name: String) -> void:
	_arena = arena
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_top(encounter_name)
	_build_heroes()
	_bind_boss()

func _build_top(encounter_name: String) -> void:
	var top := HBoxContainer.new()
	top.position = Vector2(8, 6)
	top.custom_minimum_size = Vector2(624, 50)
	top.add_theme_constant_override("separation", 8)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	var name_label := Label.new()
	name_label.text = encounter_name
	name_label.add_theme_font_size_override("font_size", UiStyle.FONT_M)
	name_label.add_theme_color_override("font_color", UiStyle.TEXT)
	name_label.custom_minimum_size = Vector2(150, 0)
	top.add_child(name_label)
	var pause := Button.new()
	pause.text = "II"
	UiStyle.apply_button(pause)
	pause.tooltip_text = "Pause (P)"
	pause.pressed.connect(_arena.toggle_pause)
	top.add_child(pause)
	for speed in [1.0, 2.0, 3.0]:
		var button := Button.new()
		button.text = "%dx" % int(speed)
		UiStyle.apply_button(button)
		button.tooltip_text = "Speed %dx" % int(speed)
		button.pressed.connect(_arena.set_speed.bind(speed))
		top.add_child(button)
	var tip := Tooltip.new()
	top.add_child(tip)

func _build_heroes() -> void:
	var row := HBoxContainer.new()
	row.position = Vector2(8, UiStyle.BOTTOM_Y)
	row.add_theme_constant_override("separation", 6)
	add_child(row)
	for unit in _arena.all_units():
		if not is_instance_valid(unit) or unit.team != "heroes":
			continue
		var card := UnitCard.new()
		row.add_child(card)
		card.bind(unit)
		_cards.append(card)
		var slot := AbilitySlot.new()
		row.add_child(slot)
		slot.bind(unit)

func _bind_boss() -> void:
	for unit in _arena.all_units():
		if is_instance_valid(unit) and unit.is_boss:
			var bar := BossBar.new()
			bar.position = Vector2(180, 4)
			add_child(bar)
			bar.bind_boss(unit)
			return
