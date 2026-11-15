class_name RoomCard
extends BigButton
## One big room card on the level select: a small drawn picture of the room's floor and walls (from
## its `RoomLookConfig`), the room's name, and under it what the player needs to know without reading:
##   OPEN         a drawn star and "earned / possible" stars.
##   LOCKED       a padlock over the picture and a drawn star beside the number of stars still needed.
##   COMING_SOON  a faint card with a drawn sparkle and "Coming soon" (a room without levels yet).
## Locked wins over coming soon. Display only: the screen decides what a tap does and calls `deny`
## (wobble and a red ring) for a card that cannot be opened, or `pop` for a room that just unlocked.
## Every size, colour and time comes from `HudTheme` (Room cards); the wobble and pop are skipped
## under reduce-motion.
## Implements: design/game-brief.md Phase 2 item 3; story-015-rooms-and-unlocks; design/art/art-bible.md section 7.

enum State { OPEN, LOCKED, COMING_SOON }

## The room shown.
var room: RoomData
## What the card shows and what a tap means.
var state: State = State.OPEN

var _theme: HudTheme
var _earned: int = 0
var _needed: int = 0
var _wall_box: StyleBoxFlat
var _floor_box: StyleBoxFlat
var _veil_box: StyleBoxFlat
var _denied_box: StyleBoxFlat
var _denied: bool = false
var _wobble: Tween
var _pop: Tween


## `p_best_stars` is the profile's best stars per level: it decides the state and the numbers.
func _init(p_room: RoomData, p_best_stars: Dictionary[StringName, int]) -> void:
	_theme = HudTheme.shared()
	super(p_room.display_name, _theme.cream, _theme.toy_ink)
	room = p_room
	_earned = room.stars_earned(p_best_stars)
	_needed = room.stars_needed(p_best_stars)
	if _needed > 0:
		state = State.LOCKED
	elif room.levels.is_empty():
		state = State.COMING_SOON
		modulate.a = _theme.room_soon_alpha
	custom_minimum_size = Vector2(0.0, _theme.room_card_height)
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	clip_text = true
	# Inset ring: the scroll area clips anything drawn outside the card.
	add_theme_stylebox_override("focus", _theme.make_focus_box(_theme.button_radius, true))
	# The name sits in the upper part, right of the picture; the stats row is drawn below it.
	for box_name: String in ["normal", "hover", "pressed"]:
		var box: StyleBoxFlat = get_theme_stylebox(box_name) as StyleBoxFlat
		box.content_margin_left = _text_left()
		box.content_margin_bottom = _theme.room_stats_height
	_wall_box = _theme.make_box(room.look.wall_color, true, _theme.room_picture_radius)
	_floor_box = _theme.make_box(room.look.floor_color, true, maxi(_theme.room_picture_radius - int(_theme.room_picture_wall), 0))
	_veil_box = _theme.make_box(_theme.room_locked_veil, false, _theme.room_picture_radius)
	_denied_box = _theme.make_focus_box(_theme.button_radius, true)
	_denied_box.border_color = _theme.danger_red
	button_down.connect(_stop_pop)


## Shows that the card cannot be opened: a red ring for `room_denied_flash_time` seconds and, unless
## `reduce_motion` is set, a wobble.
func deny(reduce_motion: bool) -> void:
	_denied = true
	queue_redraw()
	get_tree().create_timer(_theme.room_denied_flash_time).timeout.connect(_clear_denied)
	if reduce_motion:
		return
	# A second refusal restarts the wobble instead of stacking a second one on it.
	if _wobble != null and _wobble.is_valid():
		_wobble.kill()
	rotation = 0.0
	_wobble = create_tween()
	for i: int in _theme.room_wobble_swings:
		var swing: float = _theme.room_wobble_angle if i % 2 == 0 else -_theme.room_wobble_angle
		_wobble.tween_property(self, "rotation", swing, _theme.room_wobble_step)
	_wobble.tween_property(self, "rotation", 0.0, _theme.room_wobble_step)


## The unlock pop: after `delay` seconds the card grows to `room_pop_scale` and settles back. Does
## nothing under `reduce_motion`. The card must be in the tree.
func pop(delay: float, reduce_motion: bool) -> void:
	if reduce_motion:
		return
	_stop_pop()
	_pop = create_tween()
	_pop.tween_interval(delay)
	_pop.tween_property(self, "scale", Vector2.ONE * _theme.room_pop_scale, _theme.room_pop_time * _theme.room_pop_up_share) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pop.tween_property(self, "scale", Vector2.ONE, _theme.room_pop_time * (1.0 - _theme.room_pop_up_share)) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var picture: Rect2 = Rect2(Vector2(_theme.room_card_pad, (size.y - _theme.room_picture_size) * 0.5),
			Vector2.ONE * _theme.room_picture_size)
	draw_style_box(_wall_box, picture)
	draw_style_box(_floor_box, picture.grow(-_theme.room_picture_wall))
	if state == State.LOCKED:
		draw_style_box(_veil_box, picture)
		UiIcons.draw_icon(self, &"padlock", picture.get_center(), _theme.room_lock_size, _theme.toy_ink, _theme.icon_outline)
	_draw_stats_row()
	if _denied:
		draw_style_box(_denied_box, Rect2(Vector2.ZERO, size))


## The icon and text under the name; where they go depends on the state.
func _draw_stats_row() -> void:
	var icon_size: float = _theme.room_stats_icon_size
	var middle: float = size.y - _theme.room_stats_height * 0.5 - _theme.room_card_pad * 0.5
	var icon_kind: StringName = &"sparkle" if state == State.COMING_SOON else &"star"
	var text: String
	var text_size: int = _theme.numeral_size
	match state:
		State.OPEN:
			text = "%d / %d" % [_earned, room.stars_possible()]
		State.LOCKED:
			text = str(_needed)
		_:
			text = tr("Coming soon")
			text_size = _theme.button_size
	var left: float = _text_left()
	UiIcons.draw_icon(self, icon_kind, Vector2(left + icon_size * 0.5, middle), icon_size, _theme.toy_ink, _theme.icon_outline)
	var font: Font = _theme.get_font(_theme.weight_bold)
	var baseline: float = middle + (font.get_ascent(text_size) - font.get_descent(text_size)) * 0.5
	draw_string(font, Vector2(left + icon_size + _theme.room_stats_gap, baseline), text,
			HORIZONTAL_ALIGNMENT_LEFT, -1.0, text_size, _theme.toy_ink)


## Where the name and the stats row start: right of the picture.
func _text_left() -> float:
	return _theme.room_card_pad * 2.0 + _theme.room_picture_size


func _stop_pop() -> void:
	if _pop != null and _pop.is_valid():
		_pop.kill()


func _clear_denied() -> void:
	_denied = false
	queue_redraw()
