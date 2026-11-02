class_name BigButton
extends Button
## A chunky, rounded, kid-friendly button: at least 112 px tall with a large label, a bright
## fill, a dark border, and a thick focus ring for keyboard / gamepad play.
## Implements: story-005-levels-stars-scoring (level select and end-of-level screens).

const MIN_HEIGHT: float = 112.0
const FONT_SIZE: int = 40
const CORNER_RADIUS: int = 28
const BORDER_WIDTH: int = 6
const FOCUS_BORDER_WIDTH: int = 10
const BORDER_DARKEN: float = 0.5
const HOVER_LIGHTEN: float = 0.12
const PRESSED_DARKEN: float = 0.15
const FOCUS_COLOR: Color = Color(0.1, 0.3, 0.9)


## `p_color` is the button fill; `p_font_color` the label colour.
func _init(p_text: String = "", p_color: Color = Color(0.3, 0.75, 0.4), p_font_color: Color = Color.WHITE) -> void:
	text = p_text
	custom_minimum_size = Vector2(0.0, MIN_HEIGHT)
	add_theme_font_size_override("font_size", FONT_SIZE)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		add_theme_color_override(state, p_font_color)
	add_theme_stylebox_override("normal", _box(p_color))
	add_theme_stylebox_override("hover", _box(p_color.lightened(HOVER_LIGHTEN)))
	add_theme_stylebox_override("pressed", _box(p_color.darkened(PRESSED_DARKEN)))
	var focus: StyleBoxFlat = _box(p_color)
	focus.draw_center = false
	focus.border_color = FOCUS_COLOR
	focus.set_border_width_all(FOCUS_BORDER_WIDTH)
	add_theme_stylebox_override("focus", focus)


func _box(fill: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = fill.darkened(BORDER_DARKEN)
	box.set_border_width_all(BORDER_WIDTH)
	box.set_corner_radius_all(CORNER_RADIUS)
	return box
