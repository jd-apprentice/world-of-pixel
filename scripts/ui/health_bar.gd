class_name HealthBar
extends ProgressBar

## Thin HP bar with green to red shift. Presentation only.

func _ready() -> void:
	min_value = 0.0
	max_value = 1.0
	custom_minimum_size = Vector2(64, 8)
	show_percentage = false
	add_theme_stylebox_override("background", UiStyle.bar_back())
	set_fraction(1.0)

func set_fraction(fraction: float) -> void:
	value = clampf(fraction, 0.0, 1.0)
	var color := UiStyle.GOOD
	if value < 0.3:
		color = UiStyle.BAD
	elif value < 0.65:
		color = UiStyle.GOLD
	add_theme_stylebox_override("fill", UiStyle.bar_fill(color))
