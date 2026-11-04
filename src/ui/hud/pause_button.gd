class_name PauseButton
extends HudPill
## The one touchable control in play. It never swallows input: SteeringInput reads raw input
## before any control, and this button does not mark events handled, so a drag that starts on it
## still steers. `tapped` fires only for a clean tap: pressed and released on the button without
## the pointer drifting further than `HudTheme.pause_tap_slop`.
## Implements: story-010-hud-pills; design/art/art-bible.md section 7.

## Emitted on a clean tap.
signal tapped

const PRESS_SCALE: float = 0.92
const BAR_SIZE: Vector2 = Vector2(14.0, 42.0)
const BAR_GAP: float = 14.0

var _armed: bool = false
var _press_position: Vector2 = Vector2.ZERO


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button: InputEventMouseButton = event as InputEventMouseButton
		if button.pressed:
			_armed = true
			_press_position = button.position
			scale = Vector2(PRESS_SCALE, PRESS_SCALE)
		else:
			scale = Vector2.ONE
			if _armed and Rect2(Vector2.ZERO, size).has_point(button.position):
				tapped.emit()
			_armed = false
	elif event is InputEventMouseMotion and _armed:
		if (event as InputEventMouseMotion).position.distance_to(_press_position) > look.pause_tap_slop:
			_armed = false
			scale = Vector2.ONE


func _draw_content() -> void:
	var center: Vector2 = size * 0.5
	for side: float in [-1.0, 1.0]:
		var bar_center: Vector2 = center + Vector2(side * (BAR_GAP + BAR_SIZE.x) * 0.5, 0.0)
		draw_rect(Rect2(bar_center - BAR_SIZE * 0.5, BAR_SIZE), look.toy_ink)
