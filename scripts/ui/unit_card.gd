class_name UnitCard
extends PanelContainer

## Compact hero panel: name, HP bar, status icons. Binds to a live unit.

var _name: Label
var _bar: HealthBar
var _status_row: HBoxContainer
var _unit: BattleUnit = null

func _ready() -> void:
	custom_minimum_size = Vector2(86, 50)
	add_theme_stylebox_override("panel", UiStyle.panel())
	_name = Label.new()
	_name.add_theme_font_size_override("font_size", UiStyle.FONT_S)
	_name.add_theme_color_override("font_color", UiStyle.TEXT)
	_bar = HealthBar.new()
	_status_row = HBoxContainer.new()
	_status_row.add_theme_constant_override("separation", 2)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	box.add_child(_name)
	box.add_child(_bar)
	box.add_child(_status_row)
	add_child(box)

func bind(unit: BattleUnit) -> void:
	_unit = unit
	unit.health_changed.connect(_on_changed)
	unit.died.connect(_on_died)
	unit.status_applied.connect(_on_status)
	refresh()

func refresh() -> void:
	if _unit == null or not is_instance_valid(_unit):
		return
	if _name == null:
		return
	_name.text = _unit.display_name
	_bar.set_fraction(_unit.hp / _unit.stats.max_hp)
	for child in _status_row.get_children():
		child.queue_free()
	for fx in _unit._statuses:
		var icon := StatusIcon.new()
		icon.setup(str(fx.id).left(1).to_upper(), str(fx.id))
		_status_row.add_child(icon)

func _on_changed(_hp: float, _max_hp: float) -> void:
	refresh()

func _on_died(_unit: BattleUnit) -> void:
	_name.text += " (down)"
	_bar.set_fraction(0.0)

func _on_status(_status_id: String) -> void:
	refresh()
