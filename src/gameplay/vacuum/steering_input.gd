class_name SteeringInput
extends Node
## Turns touch drags and mouse drags into four-way heading requests.
## One gesture path serves swipe and joystick: once the pointer has travelled
## `drag_threshold_pixels` from its anchor, the dominant axis of the displacement
## becomes the heading and the anchor moves to the pointer, so a held drag keeps
## steering like a dynamic joystick. Call `steer_from_vector` for any other
## stick-style source (e.g. an on-screen joystick node).
## Implements: design/game-brief.md MVP feature 1; story-001-grid-steering.

## Emitted with a unit four-way heading (never zero).
signal heading_requested(heading: Vector2i)

@export var config: MovementConfig

var _anchor: Vector2
var _dragging: bool = false


## Emits `heading_requested` for the dominant axis of `v` (joystick/swipe share this rule).
func steer_from_vector(v: Vector2) -> void:
	var heading: Vector2i = GridMover.heading_from_vector(v)
	if heading != Vector2i.ZERO:
		heading_requested.emit(heading)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_set_pressed(event.pressed, event.position)
	elif event is InputEventScreenDrag:
		_drag_to(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_set_pressed(event.pressed, event.position)
	elif event is InputEventMouseMotion and _dragging:
		_drag_to(event.position)


func _set_pressed(pressed: bool, pos: Vector2) -> void:
	_dragging = pressed
	_anchor = pos


func _drag_to(pos: Vector2) -> void:
	if not _dragging:
		return
	var delta: Vector2 = pos - _anchor
	if delta.length() >= config.drag_threshold_pixels:
		steer_from_vector(delta)
		_anchor = pos
