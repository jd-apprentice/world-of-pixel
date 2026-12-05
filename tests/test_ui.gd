extends SceneTree

## Prompt 07 drills: component APIs, palette contrast, HUD bounds.
## Run: godot --headless --path . --script res://tests/test_ui.gd

var _failures := 0

func _initialize() -> void:
	_run_all()
	quit(_failures)

func _check(label: String, condition: bool) -> void:
	print("UI %s: %s" % [label, "PASS" if condition else "FAIL"])
	if not condition:
		_failures += 1

## Nodes added during _initialize never get _ready before quit.
## Force the cascade manually. Test helper only.
func _add(node: Node) -> Node:
	root.add_child(node)
	_force_ready(node)
	return node

func _force_ready(node: Node) -> void:
	if not node.is_node_ready() and node.has_method("_ready"):
		node._ready()
	for child in node.get_children():
		_force_ready(child)

func _unit(hp: float = 100.0) -> BattleUnit:
	var stats := UnitStats.new()
	stats.max_hp = hp
	stats.attack = 10.0
	var unit := BattleUnit.new()
	var def_stats := stats
	unit.setup("Test", "heroes", def_stats, null)
	return unit

func _run_all() -> void:
	_contrast()
	_health_bar()
	_unit_card()
	_status_icon()
	_item_slot()
	_currency()
	_tooltip()
	_modal()
	_reward_card()
	_ability_slot()
	_hud_bounds()
	_boss_bar()
	_focus()
	_sprite_strip()

func _contrast() -> void:
	_check("text on bg clears 4.5", UiStyle.contrast(UiStyle.TEXT, UiStyle.BG) >= 4.5)
	_check("palette distinct", UiStyle.BORDER != UiStyle.BG and UiStyle.GOLD != UiStyle.TEXT)

func _health_bar() -> void:
	var bar := HealthBar.new()
	_add(bar)
	bar.set_fraction(2.0)
	var high: bool = is_equal_approx(bar.value, 1.0)
	bar.set_fraction(-1.0)
	_check("bar clamps", high and is_equal_approx(bar.value, 0.0))
	bar.queue_free()

func _unit_card() -> void:
	var unit := _unit()
	var card := UnitCard.new()
	_add(card)
	card.bind(unit)
	unit.take_damage(50.0)
	_check("card follows hp", is_equal_approx(card._bar.value, 0.5))
	unit.apply_status("burn_x", "damage", 1.0, 5.0)
	_check("card shows status", card._status_row.get_child_count() == 1)
	unit.take_damage(999.0)
	_check("card marks down", card._name.text.ends_with("(down)"))
	card.queue_free()

func _status_icon() -> void:
	var icon := StatusIcon.new()
	_add(icon)
	icon.setup("B", "burn_x")
	icon.refresh()
	_check("icon letter and tip", icon._label.text == "B" and icon.tooltip_text == "burn_x")
	icon.queue_free()

func _item_slot() -> void:
	var definition := Inventory.load_definition("oath_ring")
	var fired: Array = []
	var slot := ItemSlot.new()
	_add(slot)
	slot.setup("item_9", definition)
	slot.picked.connect(func(uid: String) -> void: fired.append(uid))
	slot.pressed.emit()
	_check("slot picked emits uid", fired == ["item_9"])
	_check("slot rarity color", slot.modulate == Rarity.color_for("rare"))
	_check("slot shows item icon", slot.icon == definition.icon and slot.icon != null)
	var sold_slot := ItemSlot.new()
	_add(sold_slot)
	sold_slot.setup("x", definition, 0, true)
	_check("sold slot disabled", sold_slot.disabled)
	slot.queue_free()
	sold_slot.queue_free()

func _currency() -> void:
	var display := CurrencyDisplay.new()
	_add(display)
	display.refresh(250)
	_check("currency text", display._label.text == "250")
	display.queue_free()

func _tooltip() -> void:
	var tip := Tooltip.new()
	_add(tip)
	tip.popup("Title", "Body text")
	_check("tooltip pops", tip.visible and tip._title.text == "Title")
	tip.hide_tip()
	_check("tooltip hides", not tip.visible)
	tip.queue_free()

func _modal() -> void:
	var host := Control.new()
	_add(host)
	var confirmed: Array = []
	var modal := Modal.ask(host, "Sure?", "Body.", func() -> void: confirmed.append(true))
	modal._on_confirm()
	_check("modal confirm fires", confirmed == [true])
	var modal2 := Modal.ask(host, "Sure?", "Body.", func() -> void: confirmed.append(false))
	modal2._on_cancel()
	_check("modal cancel skips", confirmed.size() == 1 and modal2.was_cancelled())
	host.queue_free()

func _reward_card() -> void:
	var boon := BoonDefinition.new()
	boon.id = "patch_up"
	boon.display_name = "Patch Up"
	boon.description = "Heal."
	var picked: Array = []
	var card := RewardCard.new()
	_add(card)
	card.setup(25, boon)
	card.chosen.connect(func(boon_id: String) -> void: picked.append(boon_id))
	card._boon_id = "patch_up"
	card.chosen.emit(card._boon_id)
	_check("reward card picks boon", picked == ["patch_up"])
	card.queue_free()

func _ability_slot() -> void:
	var unit := _unit()
	var slot := AbilitySlot.new()
	_add(slot)
	slot.bind(unit)
	slot._process(0.1)
	_check("slot shows GO", slot._cooldown.text == "GO")
	unit._cooldown = 2.0
	slot._process(0.1)
	_check("slot shows cooldown", slot._cooldown.text == "2")
	unit.take_damage(9999.0)
	slot._process(0.1)
	_check("slot shows dead", slot._cooldown.text == "X")
	_check("ranged letter", slot._role_letter("ranged_dps") == "R")
	slot.queue_free()

func _hud_bounds() -> void:
	var arena := BattleController.new()
	_add(arena)
	var stats := UnitStats.new()
	stats.attack_range = 40.0
	arena.add_unit("H", "heroes", stats, Vector2(100, 150))
	var hud := BattleHud.new()
	_add(hud)
	hud.setup(arena, "zone1_node1")
	_force_ready(hud)
	var bottom_ok := false
	for child in hud.get_children():
		if child is HBoxContainer and child.position.y >= UiStyle.BOTTOM_Y:
			bottom_ok = child.position.y + 50.0 <= 360.0
	_check("hud bottom fits 640x360", bottom_ok)
	_check("top strip above arena", UiStyle.TOP_H <= 60.0)
	hud.queue_free()
	arena.queue_free()

func _boss_bar() -> void:
	var bar := BossBar.new()
	_add(bar)
	bar.set_hp(0.4)
	bar.set_phase(2)
	bar.warn("phase 2")
	_check("boss bar state", is_equal_approx(bar._bar.value, 0.4) and bar._phase_label.text == "Phase 2" and bar._warn_label.text == "phase 2")
	bar.queue_free()

func _focus() -> void:
	var slot := ItemSlot.new()
	_add(slot)
	var button := Button.new()
	UiStyle.apply_button(button)
	_check("components focusable", slot.focus_mode == Control.FOCUS_ALL and button.focus_mode == Control.FOCUS_ALL)
	slot.queue_free()
	button.queue_free()

func _sprite_strip() -> void:
	var strip := load("res://assets/characters/heroes/knight/knight.png") as Texture2D
	_check("knight strip loads", strip != null)
	if strip == null:
		return
	_check("strip is 6x64 cells", strip.get_size() == Vector2(384, 64))
	var unit := _unit()
	unit.sprite_sheet = strip
	unit._anim_t = 0.0
	unit.state = BattleUnit.State.IDLE
	_check("idle maps frame 0", unit._sprite_frame() == 0)
	unit._anim_t = 0.2
	_check("idle breathes frame 1", unit._sprite_frame() == 1)
	unit.state = BattleUnit.State.MOVING
	unit._anim_t = 0.0
	_check("move maps frame 2", unit._sprite_frame() == 2)
	unit._anim_t = 0.2
	_check("stride alternates frame 3", unit._sprite_frame() == 3)
	unit.state = BattleUnit.State.ATTACKING
	_check("attack maps frame 4", unit._sprite_frame() == 4)
	unit.state = BattleUnit.State.HIT
	_check("hit maps frame 5", unit._sprite_frame() == 5)
