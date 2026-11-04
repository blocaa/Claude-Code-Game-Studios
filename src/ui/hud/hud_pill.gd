class_name HudPill
extends Control
## Base of every in-level HUD pill: a Cream rounded box with a Toy Ink outline and a small
## offset shadow (StyleBoxFlat, no textures). A pill takes no touch input, so a drag that
## starts on it still steers. Subclasses draw their content in `_draw_content`.
## Implements: story-010-hud-pills; design/art/art-bible.md section 7.

## The shared HUD look.
var look: HudTheme
## The level whose state is shown.
var level: Level
## The pill's fill; subclasses change it to warm a pill (redrawn every frame).
var fill_color: Color = Color.WHITE

var _body: StyleBoxFlat
var _shadow: StyleBoxFlat
var _body_color: Color


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Hands the pill its look and level; call once, before the first frame.
func setup(p_look: HudTheme, p_level: Level) -> void:
	look = p_look
	level = p_level
	fill_color = look.cream
	_shadow = look.make_box(look.shadow_color, false)
	_on_setup()


func _process(delta: float) -> void:
	if look == null:
		return
	_update(delta)
	queue_redraw()


func _draw() -> void:
	if look == null:
		return
	if _body == null or _body_color != fill_color:
		_body = look.make_box(fill_color)
		_body_color = fill_color
	draw_style_box(_shadow, Rect2(look.shadow_offset, size))
	draw_style_box(_body, Rect2(Vector2.ZERO, size))
	_draw_content()


## Called once from `setup`.
func _on_setup() -> void:
	pass


## Called every frame before the redraw.
func _update(_delta: float) -> void:
	pass


## Draws the pill's content inside the box.
func _draw_content() -> void:
	pass


## Draws `text` with its left edge at `x`, vertically centred on `center_y`, in Toy Ink unless
## `color` says otherwise. Sizes under the HUD minimum are raised to it. Returns the text width.
func _draw_text(text: String, x: float, center_y: float, font_size: int, color: Color = Color.TRANSPARENT, weight: int = -1) -> float:
	var font: Font = look.get_font(look.weight_semibold if weight < 0 else weight)
	var px: int = maxi(font_size, look.min_text_size)
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var baseline: float = center_y + (font.get_ascent(px) - font.get_descent(px)) * 0.5
	draw_string(font, Vector2(x, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, look.toy_ink if color.a == 0.0 else color)
	return width


## Draws a mess texture `icon_size` pixels across centred on `center`, or a plain dot when null.
func _draw_mess_icon(texture: Texture2D, center: Vector2, icon_size: float) -> void:
	if texture == null:
		draw_circle(center, icon_size * 0.4, look.toy_ink)
		draw_circle(center, icon_size * 0.4 - float(look.outline_width), look.track_oat)
		return
	draw_texture_rect(texture, Rect2(center - Vector2(icon_size, icon_size) * 0.5, Vector2(icon_size, icon_size)), false)
