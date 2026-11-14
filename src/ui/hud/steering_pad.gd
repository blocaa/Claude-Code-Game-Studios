class_name SteeringPad
extends Control
## The round steering pad at the bottom of the play screen: a Cloud White disc with four drawn
## arrows and a knob. Dragging the knob past the dead zone, or pressing straight on an arrow,
## asks for the dominant one of four headings; the matching arrow lights up. Holding keeps the
## heading, moving to another side turns, and letting go springs the knob back to the middle
## (the bot keeps gliding, as after a swipe). A touch that starts on the pad belongs to it from
## press to release: `owns_point` tells `SteeringInput` to leave it alone, so it is never also a
## swipe. Display and input only: it emits `vector_requested` and never touches the bot.
## Sizes and colours come from `HudTheme` (Steering pad group).
## Implements: design/game-brief.md Phase 2 item 1; story-013-steering-pad.

## Emitted with the pad's knob offset (never shorter than the dead zone) when the heading it
## points to changes, and on a press that lands outside the dead zone.
signal vector_requested(vector: Vector2)
## Emitted when the press that was steering lets go (the held heading ends).
signal released

## Touch index meaning "the mouse" (no touch in progress).
const MOUSE_POINTER: int = -1
const NO_POINTER: int = -2
## The arrow shape (pointing up), in units of half the arrow size.
const ARROW_SHAPE: Array[Vector2] = [
	Vector2(0.0, -1.0), Vector2(0.9, 0.1), Vector2(0.35, 0.1), Vector2(0.35, 0.8),
	Vector2(-0.35, 0.8), Vector2(-0.35, 0.1), Vector2(-0.9, 0.1),
]
const HEADINGS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

## The shared HUD look. Set before the first frame.
var look: HudTheme

var _pointer: int = NO_POINTER
var _knob: Vector2 = Vector2.ZERO
var _heading: Vector2i = Vector2i.ZERO


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## True when a press at `screen_point` (viewport coordinates) belongs to the pad, or the pad is
## already holding a press. `SteeringInput` skips such presses.
func owns_point(screen_point: Vector2) -> bool:
	if not is_visible_in_tree():
		return false
	return _pointer != NO_POINTER or _reaches(screen_point)


## Lets go of any press and centres the knob (the level ended or the game paused).
func release() -> void:
	var was_held: bool = _pointer != NO_POINTER
	_pointer = NO_POINTER
	_knob = Vector2.ZERO
	_heading = Vector2i.ZERO
	queue_redraw()
	if was_held:
		released.emit()


func _radius() -> float:
	return look.pad_diameter * 0.5


func _center_global() -> Vector2:
	return global_position + size * 0.5


func _reaches(screen_point: Vector2) -> bool:
	return screen_point.distance_to(_center_global()) <= _radius() * (1.0 + look.pad_touch_slop)


func _input(event: InputEvent) -> void:
	if look == null or not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		_on_press(touch.index, touch.pressed, touch.position)
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		if drag.index == _pointer:
			_move_to(drag.position)
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button: InputEventMouseButton = event as InputEventMouseButton
		_on_press(MOUSE_POINTER, button.pressed, button.position)
	elif event is InputEventMouseMotion and _pointer == MOUSE_POINTER:
		_move_to((event as InputEventMouseMotion).position)


func _on_press(pointer: int, pressed: bool, screen_point: Vector2) -> void:
	if pressed:
		# A touch also arrives as an emulated mouse press; whichever comes first owns the pad.
		if _pointer == NO_POINTER and _reaches(screen_point):
			_pointer = pointer
			_move_to(screen_point)
	elif pointer == _pointer or (_pointer != NO_POINTER and pointer == MOUSE_POINTER):
		# The finger let go: the knob springs back in `_process`.
		_pointer = NO_POINTER
		_heading = Vector2i.ZERO
		queue_redraw()
		released.emit()


func _move_to(screen_point: Vector2) -> void:
	var offset: Vector2 = screen_point - _center_global()
	var reach: float = _radius() - look.pad_knob_diameter * 0.5
	_knob = offset.limit_length(reach)
	queue_redraw()
	if offset.length() < look.pad_dead_zone:
		return
	var heading: Vector2i = GridMover.heading_from_vector(offset)
	if heading != _heading:
		_heading = heading
		vector_requested.emit(offset)


func _process(delta: float) -> void:
	if _pointer == NO_POINTER and _knob != Vector2.ZERO:
		_knob = _knob.lerp(Vector2.ZERO, minf(1.0, delta * look.pad_return_speed))
		if _knob.length() < 0.5:
			_knob = Vector2.ZERO
			_heading = Vector2i.ZERO
		queue_redraw()


func _draw() -> void:
	if look == null:
		return
	var center: Vector2 = size * 0.5
	var radius: float = _radius()
	draw_circle(center + look.shadow_offset, radius, look.shadow_color)
	draw_circle(center, radius, look.toy_ink)
	draw_circle(center, radius - look.outline_width, look.cream)
	# The knob first, then the arrows on top, so the lit arrow still shows when the knob is under it.
	var knob_center: Vector2 = center + _knob
	var knob_radius: float = look.pad_knob_diameter * 0.5
	draw_circle(knob_center + look.shadow_offset, knob_radius, look.shadow_color)
	draw_circle(knob_center, knob_radius, look.toy_ink)
	draw_circle(knob_center, knob_radius - look.outline_width, look.cream)
	draw_circle(knob_center + Vector2(-0.3, -0.3) * knob_radius, knob_radius * 0.18, look.cream.darkened(0.08))
	for heading: Vector2i in HEADINGS:
		var lit: bool = heading == _heading and _pointer != NO_POINTER
		_draw_arrow(center + Vector2(heading) * radius * look.pad_arrow_reach, Vector2(heading).angle() + PI * 0.5, lit)


func _draw_arrow(at: Vector2, angle: float, lit: bool) -> void:
	var half: float = look.pad_arrow_size * 0.5
	var shape: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in ARROW_SHAPE:
		shape.append(at + (point * half).rotated(angle))
	for rim: PackedVector2Array in Geometry2D.offset_polygon(shape, float(look.outline_width), Geometry2D.JOIN_ROUND):
		draw_colored_polygon(rim, look.toy_ink)
	draw_colored_polygon(shape, look.pad_lit_color if lit else look.cream.darkened(0.12))
