class_name BattleScreen
extends Control

## Placeholder arena. Real BattleController and units arrive in M1.
## Shows left (party) and right (enemy) markers to validate layout.

func _ready() -> void:
	_build()

func _build() -> void:
	var label := Label.new()
	label.text = "BATTLE (placeholder)\nHeroes left, enemies right. No combat sim yet."
	label.add_theme_font_size_override("font_size", 16)
	label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	label.offset_top = 48.0
	add_child(label)

	var heroes := Label.new()
	heroes.text = "HEROES"
	heroes.position = Vector2(80, 160)
	add_child(heroes)

	var enemies := Label.new()
	enemies.text = "ENEMIES"
	enemies.position = Vector2(480, 160)
	add_child(enemies)

	var win := Button.new()
	win.text = "Simulate Win"
	win.custom_minimum_size = Vector2(180, 36)
	win.position = Vector2(120, 260)
	win.pressed.connect(func() -> void: RunManager.report_battle_result(true))
	add_child(win)

	var lose := Button.new()
	lose.text = "Simulate Lose"
	lose.custom_minimum_size = Vector2(180, 36)
	lose.position = Vector2(340, 260)
	lose.pressed.connect(func() -> void: RunManager.report_battle_result(false))
	add_child(lose)
