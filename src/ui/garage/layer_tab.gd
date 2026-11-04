class_name LayerTab
extends Button
## A big Garage tab for one bot layer. Its icon is a small bot with only that layer in colour
## (no text to read). The open tab has a thick dark border, a bright fill and a bar under the icon,
## so it is told apart by shape and not by colour alone. Keyboard and gamepad focus shows the
## theme's focus ring just inside the outline.
## Implements: design/game-brief.md MVP feature 6; story-006-garage-save; story-012-menus-reward-sequence.

const MIN_SIZE: Vector2 = Vector2(96.0, 104.0)
const CORNER_RADIUS: int = 22
const BORDER_WIDTH: int = 3
const SELECTED_BORDER_WIDTH: int = 6
const IDLE_COLOR: Color = Color("FFFFFF")
const SELECTED_COLOR: Color = Color("FFC21A")
const BORDER_COLOR: Color = Color("33264D")
const ICON_FILL: float = 0.8
const BAR_HEIGHT: float = 10.0
const BAR_MARGIN: float = 12.0

## The layer this tab opens (the first layer it shows).
var layer: StringName
## The icon bot (see `VacuumLook.make_icon`).
var icon_look: VacuumLook:
	set(value):
		icon_look = value
		_art.queue_redraw()
## True while this tab is the open one.
var selected: bool = false:
	set(value):
		selected = value
		_apply_style()
		_art.queue_redraw()

var _art: Control


func _init(p_layer: StringName = &"") -> void:
	layer = p_layer
	custom_minimum_size = MIN_SIZE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	MenuMotion.hook_press(self, HudTheme.shared())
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


func _paint() -> void:
	if icon_look != null:
		var radius: float = minf(_art.size.x, _art.size.y) * 0.5 * ICON_FILL / VacuumLook.EXTENT
		icon_look.draw(_art, _art.size * 0.5 - Vector2(0.0, BAR_HEIGHT * 0.5), radius)
	if selected:
		_art.draw_rect(Rect2(BAR_MARGIN * 2.0, _art.size.y - BAR_MARGIN - BAR_HEIGHT,
				_art.size.x - BAR_MARGIN * 4.0, BAR_HEIGHT), BORDER_COLOR)


func _has_point(point: Vector2) -> bool:
	return MenuMotion.stable_rect(self).has_point(point)
