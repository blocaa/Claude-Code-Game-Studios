class_name BigButton
extends Button
## A chunky, rounded, kid-friendly button: at least 96 px wide and 112 px tall, a bright fill with
## a 3 px Toy Ink outline and a raised shadow, Fredoka label and glyph in Toy Ink (never white).
## It may carry a chunky icon (`icon_kind`) at the left, right or top of the label, optionally on
## a coloured round badge. It squashes on press and overshoots on release (see `MenuMotion`), and
## keeps its touch area at final size while scaled. Keyboard and gamepad focus shows the theme's
## focus ring.
## Implements: story-005-levels-stars-scoring; story-012-menus-reward-sequence (art bible section 7).

## Which icon to draw (see `UiIcons.draw_icon`); empty for none.
var icon_kind: StringName = &"":
	set(value):
		icon_kind = value
		_apply_margins()
		queue_redraw()
## Where the icon sits: left, right or top. An icon on a button without text is centred (unless right).
var icon_side: StringName = &"left":
	set(value):
		icon_side = value
		_apply_margins()
		queue_redraw()
## When not transparent, the icon sits on a round badge of this colour (Toy Ink outline).
var icon_badge: Color = Color(0.0, 0.0, 0.0, 0.0):
	set(value):
		icon_badge = value
		_apply_margins()
		queue_redraw()

var _look: HudTheme
var _boxes: Array[StyleBoxFlat] = []


## `p_color` is the button fill; `p_font_color` the label colour (transparent = Toy Ink).
func _init(p_text: String = "", p_color: Color = Color("40B359"), p_font_color: Color = Color(0.0, 0.0, 0.0, 0.0)) -> void:
	_look = HudTheme.shared()
	text = p_text
	var ink: Color = _look.toy_ink if p_font_color.a == 0.0 else p_font_color
	custom_minimum_size = Vector2(_look.touch_min, _look.button_height)
	add_theme_font_override("font", _look.get_font(_look.weight_bold))
	add_theme_font_size_override("font_size", _look.button_size)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		add_theme_color_override(state, ink)
	_boxes = [_look.make_button_box(p_color), _look.make_button_box(p_color.lightened(_look.hover_lighten)),
			_look.make_button_box(p_color.darkened(_look.pressed_darken), false)]
	add_theme_stylebox_override("normal", _boxes[0])
	add_theme_stylebox_override("hover", _boxes[1])
	add_theme_stylebox_override("pressed", _boxes[2])
	add_theme_stylebox_override("focus", _look.make_focus_box(_look.button_radius))
	MenuMotion.hook_press(self, _look)


func _has_point(point: Vector2) -> bool:
	return MenuMotion.stable_rect(self).has_point(point)


func _draw() -> void:
	if icon_kind.is_empty():
		return
	var center: Vector2 = _icon_center()
	if icon_badge.a > 0.0:
		var radius: float = _look.icon_size * _look.badge_ratio
		draw_circle(center, radius + _look.outline_width, _look.toy_ink)
		draw_circle(center, radius, icon_badge)
	UiIcons.draw_icon(self, icon_kind, center, _look.icon_size, _look.toy_ink, _look.icon_outline)


func _icon_center() -> Vector2:
	var reach: float = _look.icon_size * (_look.badge_ratio if icon_badge.a > 0.0 else 0.5)
	if icon_side == &"top":
		return Vector2(size.x * 0.5, _look.icon_pad * 0.5 + reach)
	if icon_side == &"right":
		return Vector2(size.x - _look.icon_pad - reach, size.y * 0.5)
	if text.is_empty():
		return size * 0.5
	return Vector2(_look.icon_pad + reach, size.y * 0.5)


## Reserves room for the icon so the label centres in what is left.
func _apply_margins() -> void:
	if _boxes.is_empty():
		return
	var left: float = 0.0
	var right: float = 0.0
	var top: float = 0.0
	if not icon_kind.is_empty() and not text.is_empty():
		var reach: float = _look.icon_size * (_look.badge_ratio if icon_badge.a > 0.0 else 0.5)
		var room: float = _look.icon_pad + reach * 2.0 + _look.icon_text_gap
		match icon_side:
			&"top":
				top = _look.icon_pad * 0.5 + reach * 2.0
			&"right":
				right = room
			_:
				left = room
	for box: StyleBoxFlat in _boxes:
		box.content_margin_left = left
		box.content_margin_right = right
		box.content_margin_top = top
