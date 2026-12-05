class_name BossBar
extends Control

## Reusable boss HP bar. Name, fraction, phase pips and warning line.
## Presentation only. Feed it from BattleController signals.

var _name_label: Label
var _bar: ProgressBar
var _phase_label: Label
var _warn_label: Label
var _warn_timer: float = 0.0

func _ready() -> void:
	custom_minimum_size = Vector2(400, 52)
	_name_label = Label.new()
	_name_label.add_theme_font_size_override("font_size", UiStyle.FONT_M)
	_name_label.add_theme_color_override("font_color", UiStyle.GOLD)
	add_child(_name_label)
	_bar = ProgressBar.new()
	_bar.min_value = 0.0
	_bar.max_value = 1.0
	_bar.custom_minimum_size = Vector2(400, 14)
	_bar.position = Vector2(0, 20)
	_bar.show_percentage = false
	_bar.add_theme_stylebox_override("background", UiStyle.bar_back())
	_bar.add_theme_stylebox_override("fill", UiStyle.bar_fill(Color("#c0392b")))
	add_child(_bar)
	_phase_label = Label.new()
	_phase_label.add_theme_font_size_override("font_size", UiStyle.FONT_S)
	_phase_label.add_theme_color_override("font_color", UiStyle.TEXT)
	_phase_label.position = Vector2(0, 36)
	add_child(_phase_label)
	_warn_label = Label.new()
	_warn_label.add_theme_font_size_override("font_size", UiStyle.FONT_S)
	_warn_label.add_theme_color_override("font_color", UiStyle.BAD)
	_warn_label.position = Vector2(180, 36)
	add_child(_warn_label)

func bind_boss(unit: BattleUnit) -> void:
	_name_label.text = unit.display_name
	set_hp(unit.hp / unit.stats.max_hp)
	set_phase(unit.phase)
	unit.health_changed.connect(func(hp: float, max_hp: float) -> void: set_hp(hp / max_hp))
	unit.died.connect(func(_u: BattleUnit) -> void: warn("boss down"))

func set_hp(fraction: float) -> void:
	_bar.value = clampf(fraction, 0.0, 1.0)

func set_phase(phase: int) -> void:
	_phase_label.text = "Phase %d" % phase

func warn(message: String) -> void:
	_warn_label.text = message
	_warn_timer = 3.0

func _process(delta: float) -> void:
	if _warn_timer > 0.0:
		_warn_timer -= delta
		if _warn_timer <= 0.0:
			_warn_label.text = ""
