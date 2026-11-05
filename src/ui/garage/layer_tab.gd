class_name LayerTab
extends Button
## A big Garage tab for one bot layer: a close-up of the bot zoomed in on that part (the part in
## its real colour, the rest faded) with the part's name under it, so a child who cannot read yet
## still sees which part the tab changes. The open tab has a thick dark border, a bright fill and
## a bar under the word, so it is told apart by shape and not by colour alone. Keyboard and gamepad
## focus shows the theme's focus ring just inside the outline.
## Implements: design/game-brief.md MVP feature 6; story-006-garage-save; story-012-menus-reward-sequence;
## owner change 2026-11-05 (Garage clarity).

const MIN_SIZE: Vector2 = Vector2(92.0, 136.0)
const CORNER_RADIUS: int = 22
const BORDER_WIDTH: int = 3
const SELECTED_BORDER_WIDTH: int = 6
const IDLE_COLOR: Color = Color("FFFFFF")
const SELECTED_COLOR: Color = Color("FFC21A")
const BORDER_COLOR: Color = Color("33264D")
## The close-up's backdrop: the Kitchen Sand floor (art bible section 4).
const PICTURE_COLOR: Color = Color("F0E2C8")
## Share of the close-up's smaller side the whole bot fills before the part zoom.
const ICON_FILL: float = 0.9
## Space between the tab's edge and the close-up.
const PICTURE_INSET: float = 10.0
const PICTURE_RADIUS: int = 12
## Height kept under the close-up for the word and the open-tab bar.
const WORD_AREA: float = 44.0
const WORD_FONT_SIZE: int = 20
const WORD_LIFT: float = 12.0
const BAR_HEIGHT: float = 6.0
const BAR_MARGIN: float = 20.0
const BAR_BOTTOM: float = 7.0
## The word under each tab, by layer (run through `tr`).
const WORDS: Dictionary[StringName, String] = {
	&"body": "Body",
	&"bumper": "Bumper",
	&"sensor": "Eyes",
	&"decal": "Bolt",
	&"pattern": "Pattern",
}

## The layer this tab opens (the first layer it shows).
var layer: StringName
## The icon bot (see `VacuumLook.make_icon`).
var icon_look: VacuumLook:
	set(value):
		icon_look = value
		_picture.queue_redraw()
## True while this tab is the open one.
var selected: bool = false:
	set(value):
		selected = value
		_apply_style()
		_art.queue_redraw()

var _picture: Control
var _art: Control


func _init(p_layer: StringName = &"") -> void:
	layer = p_layer
	custom_minimum_size = MIN_SIZE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tooltip_text = tr(WORDS.get(layer, ""))
	MenuMotion.hook_press(self, HudTheme.shared())
	# The close-up is clipped to its own box so the zoomed bot never spills over the tab's border.
	_picture = Control.new()
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.clip_contents = true
	_picture.set_anchors_preset(Control.PRESET_FULL_RECT)
	_picture.offset_left = PICTURE_INSET
	_picture.offset_top = PICTURE_INSET
	_picture.offset_right = -PICTURE_INSET
	_picture.offset_bottom = -WORD_AREA
	_picture.draw.connect(_paint_picture)
	add_child(_picture)
	_art = Control.new()
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_art.set_anchors_preset(Control.PRESET_FULL_RECT)
	_art.draw.connect(_paint)
	add_child(_art)
	_apply_style()


func _apply_style() -> void:
	var fill: Color = SELECTED_COLOR if selected else IDLE_COLOR
	var width: int = SELECTED_BORDER_WIDTH if selected else BORDER_WIDTH
	for state: String in ["normal", "hover", "pressed"]:
		add_theme_stylebox_override(state, _box(fill, width))
	# Inset: tabs sit closer together than an outside ring needs.
	add_theme_stylebox_override("focus", HudTheme.shared().make_focus_box(CORNER_RADIUS, true))


func _box(fill: Color, border_width: int) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = BORDER_COLOR
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(CORNER_RADIUS)
	return box


func _paint_picture() -> void:
	var area: Rect2 = Rect2(Vector2.ZERO, _picture.size)
	var backdrop: StyleBoxFlat = StyleBoxFlat.new()
	backdrop.bg_color = PICTURE_COLOR
	backdrop.set_corner_radius_all(PICTURE_RADIUS)
	_picture.draw_style_box(backdrop, area)
	if icon_look != null:
		icon_look.draw_focused(_picture, area, layer, ICON_FILL)


func _paint() -> void:
	var look: HudTheme = HudTheme.shared()
	var font: Font = look.get_font(look.weight_bold)
	var word: String = tr(WORDS.get(layer, ""))
	var baseline: float = _art.size.y - WORD_LIFT - BAR_HEIGHT
	_art.draw_string(font, Vector2(0.0, baseline), word, HORIZONTAL_ALIGNMENT_CENTER, _art.size.x,
			WORD_FONT_SIZE, BORDER_COLOR)
	if selected:
		_art.draw_rect(Rect2(BAR_MARGIN, _art.size.y - BAR_BOTTOM - BAR_HEIGHT,
				_art.size.x - BAR_MARGIN * 2.0, BAR_HEIGHT), BORDER_COLOR)


func _has_point(point: Vector2) -> bool:
	return MenuMotion.stable_rect(self).has_point(point)
