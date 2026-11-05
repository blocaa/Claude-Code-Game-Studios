class_name PartCell
extends Button
## One big Garage choice: a close-up of the bot already wearing it (zoomed in on the part it
## changes, on the Kitchen Sand floor), so a child sees the result before tapping. Locked items
## show a light veil, a lock badge and a chip with a coin and the price, and the part stays visible
## under them; the one being worn has a thick ring AND a check badge, so it never relies on colour alone. A refused purchase
## wobbles the cell and flashes the price chip red. Keyboard and gamepad focus shows the theme's
## focus ring inside the outline. Display only: it reports taps through `pressed`.
## Implements: design/game-brief.md MVP feature 6; story-006-garage-save; story-012-menus-reward-sequence;
## owner change 2026-11-05 (Garage clarity).

const MIN_SIZE: Vector2 = Vector2(96.0, 124.0)
const CORNER_RADIUS: int = 24
const BORDER_WIDTH: int = 3
const HOVER_LIGHTEN: float = 0.1
const PRESSED_DARKEN: float = 0.12
const INSET: float = 12.0
## The close-up's backdrop: the Kitchen Sand floor (art bible section 4).
const PICTURE_COLOR: Color = Color("F0E2C8")
## Share of the close-up's smaller side the whole bot fills before the part zoom.
const PICTURE_FILL: float = 0.9
const LOCKED_VEIL: Color = Color(1.0, 1.0, 1.0, 0.22)
## The lock badge in the top-right corner (where the worn item's check badge sits).
const LOCK_SIZE: float = 30.0
const LOCK_BADGE_RADIUS: float = 20.0
const CHIP_HEIGHT: float = 36.0
const CHIP_MARGIN: float = 6.0
const CHIP_RADIUS: int = 14
const CHIP_DENIED_COLOR: Color = Color(0.85, 0.15, 0.15, 0.95)
const CHIP_COIN_RADIUS: float = 12.0
const CHIP_GAP: float = 6.0
const PRICE_FONT_SIZE: int = 26
const RING_COLOR: Color = Color(0.08, 0.15, 0.55)
const RING_WIDTH: int = 10
const BADGE_COLOR: Color = Color(0.2, 0.7, 0.3)
const BADGE_RADIUS: float = 20.0
const BADGE_RIM: float = 4.0
const BADGE_CHECK_SIZE: float = 26.0
## Seconds the price chip stays red after a refused purchase.
const DENIED_FLASH_SECONDS: float = 0.5
const WOBBLE_ANGLE: float = 0.1
const WOBBLE_STEP_SECONDS: float = 0.05
const WOBBLE_SWINGS: int = 3

## The layer this choice belongs to.
var layer: StringName
## The catalog entry shown.
var option: PartOption
## True when the player may wear it (free or bought).
var owned: bool = true
## True while the bot wears it.
var selected: bool = false
## The mini bot to draw: the current look wearing this choice.
var bot_look: VacuumLook

var _look: HudTheme
var _picture: Control
var _art: Control
var _denied: bool = false
var _wobble: Tween
# Built once; `_paint` runs on every redraw.
var _veil_box: StyleBoxFlat
var _ring_box: StyleBoxFlat
var _chip_box: StyleBoxFlat
var _chip_denied_box: StyleBoxFlat
var _focus_box: StyleBoxFlat
var _focus_worn_box: StyleBoxFlat


func _init(p_layer: StringName = &"", p_option: PartOption = null) -> void:
	layer = p_layer
	option = p_option
	_look = HudTheme.shared()
	custom_minimum_size = MIN_SIZE
	MenuMotion.hook_press(self, _look)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_stylebox_override("normal", _box(_look.cream))
	add_theme_stylebox_override("hover", _box(_look.cream.lightened(HOVER_LIGHTEN)))
	add_theme_stylebox_override("pressed", _box(_look.cream.darkened(PRESSED_DARKEN)))
	# The art draws the focus ring itself, inset and on top: the grid's scroll area clips an outside
	# ring, and the worn-item ring would cover an inset style box.
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_build_paint_boxes()
	# The close-up is clipped to its own box so the zoomed bot never spills over the cell's border.
	_picture = Control.new()
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.clip_contents = true
	_picture.set_anchors_preset(Control.PRESET_FULL_RECT)
	_picture.offset_left = INSET
	_picture.offset_top = INSET
	_picture.offset_right = -INSET
	_picture.offset_bottom = -INSET
	_picture.draw.connect(_paint_picture)
	add_child(_picture)
	_art = Control.new()
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_art.set_anchors_preset(Control.PRESET_FULL_RECT)
	_art.draw.connect(_paint)
	add_child(_art)
	focus_entered.connect(_art.queue_redraw)
	focus_exited.connect(_art.queue_redraw)


## Updates what the cell shows; `p_bot_look` is the current look wearing this choice.
func set_state(p_owned: bool, p_selected: bool, p_bot_look: VacuumLook = null) -> void:
	owned = p_owned
	selected = p_selected
	bot_look = p_bot_look
	_picture.queue_redraw()
	_art.queue_redraw()


## Shows that the purchase was refused: the price chip turns red for a moment and, unless
## `reduce_motion` is set, the cell wobbles.
func flash_denied(reduce_motion: bool) -> void:
	_denied = true
	_art.queue_redraw()
	get_tree().create_timer(DENIED_FLASH_SECONDS).timeout.connect(_clear_denied)
	if reduce_motion:
		return
	# A second refusal restarts the wobble instead of stacking a second one on it.
	if _wobble != null and _wobble.is_valid():
		_wobble.kill()
	rotation = 0.0
	pivot_offset = size * 0.5
	_wobble = create_tween()
	for i: int in WOBBLE_SWINGS:
		var swing: float = WOBBLE_ANGLE if i % 2 == 0 else -WOBBLE_ANGLE
		_wobble.tween_property(self, "rotation", swing, WOBBLE_STEP_SECONDS)
	_wobble.tween_property(self, "rotation", 0.0, WOBBLE_STEP_SECONDS)


func _clear_denied() -> void:
	_denied = false
	_art.queue_redraw()


func _box(fill: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = _look.toy_ink
	box.set_border_width_all(BORDER_WIDTH)
	box.set_corner_radius_all(CORNER_RADIUS)
	return box


func _build_paint_boxes() -> void:
	_veil_box = StyleBoxFlat.new()
	_veil_box.bg_color = LOCKED_VEIL
	_ring_box = StyleBoxFlat.new()
	_ring_box.draw_center = false
	_ring_box.border_color = RING_COLOR
	_ring_box.set_border_width_all(RING_WIDTH)
	_ring_box.set_corner_radius_all(CORNER_RADIUS)
	_chip_box = _chip(_look.cream)
	_chip_denied_box = _chip(CHIP_DENIED_COLOR)
	_focus_box = _look.make_focus_box(CORNER_RADIUS, true)
	_focus_worn_box = _focus_box.duplicate() as StyleBoxFlat
	_focus_worn_box.border_color = _look.cream


func _chip(fill: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(CHIP_RADIUS)
	box.border_color = _look.toy_ink
	box.set_border_width_all(BORDER_WIDTH)
	return box


func _paint_picture() -> void:
	var area: Rect2 = Rect2(Vector2.ZERO, _picture.size)
	_picture.draw_rect(area, PICTURE_COLOR)
	if bot_look == null:
		return
	# A locked choice raises its part above the price chip, at the same size as an owned one.
	var lift: float = 0.0 if owned else (CHIP_HEIGHT + CHIP_MARGIN) * 0.5
	bot_look.draw_focused(_picture, area, layer, PICTURE_FILL, lift)
	if not owned:
		_picture.draw_style_box(_veil_box, area)


func _paint() -> void:
	var frame: Rect2 = Rect2(Vector2.ZERO, _art.size)
	var inner: Rect2 = frame.grow(-INSET)
	if not owned:
		var lock_center: Vector2 = Vector2(frame.end.x - LOCK_BADGE_RADIUS - 4.0, frame.position.y + LOCK_BADGE_RADIUS + 4.0)
		_art.draw_circle(lock_center, LOCK_BADGE_RADIUS + BADGE_RIM, _look.toy_ink)
		_art.draw_circle(lock_center, LOCK_BADGE_RADIUS, _look.cream)
		UiIcons.draw_icon(_art, &"padlock", lock_center, LOCK_SIZE, _look.toy_ink)
		_paint_price_chip(inner)
	if selected:
		_art.draw_style_box(_ring_box, frame.grow(-2.0))
	# Only visible focus (a key or gamepad press), never the hidden focus a tap or screen open gives.
	# Cream on the worn item, where an ink ring would vanish into its dark ring.
	if has_focus(true):
		_art.draw_style_box(_focus_worn_box if selected else _focus_box, frame)
	if selected:
		var badge_center: Vector2 = Vector2(frame.end.x - BADGE_RADIUS - 4.0, frame.position.y + BADGE_RADIUS + 4.0)
		_art.draw_circle(badge_center, BADGE_RADIUS + BADGE_RIM, RING_COLOR)
		_art.draw_circle(badge_center, BADGE_RADIUS, BADGE_COLOR)
		UiIcons.draw_check(_art, badge_center, BADGE_CHECK_SIZE, _look.toy_ink)


func _paint_price_chip(inner: Rect2) -> void:
	var chip: Rect2 = Rect2(inner.position.x + CHIP_MARGIN, inner.end.y - CHIP_HEIGHT - CHIP_MARGIN,
			inner.size.x - CHIP_MARGIN * 2.0, CHIP_HEIGHT)
	_art.draw_style_box(_chip_denied_box if _denied else _chip_box, chip)
	var font: Font = _look.get_font(_look.weight_bold)
	var text: String = str(option.price)
	var text_width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, PRICE_FONT_SIZE).x
	var content_width: float = CHIP_COIN_RADIUS * 2.0 + CHIP_GAP + text_width
	var left: float = chip.get_center().x - content_width * 0.5
	var middle: float = chip.get_center().y
	UiIcons.draw_coin(_art, Vector2(left + CHIP_COIN_RADIUS, middle), CHIP_COIN_RADIUS)
	var baseline: float = middle + (font.get_ascent(PRICE_FONT_SIZE) - font.get_descent(PRICE_FONT_SIZE)) * 0.5
	_art.draw_string(font, Vector2(left + CHIP_COIN_RADIUS * 2.0 + CHIP_GAP, baseline), text,
			HORIZONTAL_ALIGNMENT_LEFT, -1.0, PRICE_FONT_SIZE, _look.toy_ink)


func _has_point(point: Vector2) -> bool:
	return MenuMotion.stable_rect(self).has_point(point)
