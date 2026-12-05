class_name UiStyle
extends RefCounted

## Shared dark-fantasy palette, sizes and builders.
## All UI components draw from here so the look stays consistent.
## Pixel font arrives with the art pass. Until then, default font.

const BG := Color("#14101d")
const BG_LIGHT := Color("#241c33")
const BORDER := Color("#6b5a8e")
const GOLD := Color("#e8c25a")
const TEXT := Color("#f2ead8")
const DIM := Color("#9a8fb5")
const GOOD := Color("#58d658")
const BAD := Color("#e05252")

const FONT_S := 12
const FONT_M := 14
const FONT_L := 20

const TOP_H := 60.0
const BOTTOM_Y := 306.0

static func panel(border: Color = BORDER) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = BG
	style.border_color = border
	style.set_border_width_all(2)
	style.content_margin_left = 6.0
	style.content_margin_right = 6.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	return style

static func apply_button(button: Button, accent: Color = BORDER) -> void:
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_color_override("font_color", TEXT)
	button.add_theme_color_override("font_hover_color", GOLD)
	button.add_theme_color_override("font_disabled_color", DIM)
	button.add_theme_font_size_override("font_size", FONT_M)

static func bar_back() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.08)
	style.set_border_width_all(1)
	style.border_color = BORDER
	return style

static func bar_fill(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	return style

## Relative luminance contrast ratio. UI text pairs should clear 4.5.
static func contrast(a: Color, b: Color) -> float:
	var la := _luminance(a) + 0.05
	var lb := _luminance(b) + 0.05
	return maxf(la, lb) / minf(la, lb)

static func _luminance(color: Color) -> float:
	return 0.2126 * color.r + 0.7152 * color.g + 0.0722 * color.b
