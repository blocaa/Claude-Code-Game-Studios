class_name BatteryBars
extends Control
## HUD battery: an outlined battery body with a cap and one slot per bar. A slot's fill
## shows its share of charge, so the last bar visibly drains. Filled slots are solid,
## empty slots are a dark track; the fill turns amber, then red, as bars run low.
## Display only: reads the Battery, never changes it. Size and place it in the scene.
## Implements: design/game-brief.md MVP feature 3; story-004-battery-dock-pet.

## Borders are filled rects, wide on purpose: lines draw without an antialiasing feather.
const BORDER_WIDTH: float = 6.0
const SLOT_GAP: float = 6.0
## Cap width and height as fractions of the control height.
const CAP_WIDTH_FRACTION: float = 0.22
const CAP_HEIGHT_FRACTION: float = 0.45
const BORDER_COLOR: Color = Color(0.1, 0.1, 0.15)
const BODY_COLOR: Color = Color(0.92, 0.92, 0.9)
const TRACK_COLOR: Color = Color(0.35, 0.35, 0.4)
const GREEN: Color = Color(0.2, 0.8, 0.3)
const AMBER: Color = Color(1.0, 0.7, 0.1)
const RED: Color = Color(0.95, 0.2, 0.15)

## The battery to draw. Set by whoever wires the scene.
var battery: Battery


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if battery == null:
		return
	var config: BatteryConfig = battery.config
	var cap_width: float = size.y * CAP_WIDTH_FRACTION
	var body: Rect2 = Rect2(Vector2.ZERO, Vector2(size.x - cap_width, size.y))
	var cap_height: float = size.y * CAP_HEIGHT_FRACTION
	var border_color: Color = RED if battery.is_empty() else BORDER_COLOR
	draw_rect(Rect2(body.end.x - BORDER_WIDTH, (size.y - cap_height) * 0.5, cap_width + BORDER_WIDTH, cap_height), border_color)
	draw_rect(body, border_color)
	draw_rect(body.grow(-BORDER_WIDTH), BODY_COLOR)

	var bars: int = battery.get_bars()
	var fill_color: Color = GREEN
	if bars <= config.red_at_bars:
		fill_color = RED
	elif bars <= config.amber_at_bars:
		fill_color = AMBER
	var inner: Rect2 = body.grow(-(BORDER_WIDTH + SLOT_GAP))
	var slot_width: float = (inner.size.x - SLOT_GAP * float(config.bar_count - 1)) / float(config.bar_count)
	for i: int in config.bar_count:
		var slot: Rect2 = Rect2(inner.position.x + float(i) * (slot_width + SLOT_GAP), inner.position.y, slot_width, inner.size.y)
		draw_rect(slot, TRACK_COLOR)
		var fill: float = clampf(battery.get_charge() - float(i), 0.0, 1.0)
		if fill > 0.0:
			draw_rect(Rect2(slot.position, Vector2(slot.size.x * fill, slot.size.y)), fill_color)
