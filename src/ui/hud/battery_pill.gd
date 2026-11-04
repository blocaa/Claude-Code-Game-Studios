class_name BatteryPill
extends HudPill
## Battery: a bolt and one segmented bar per battery bar (Go Green, amber, then Danger Red as
## it runs low), with dark empty slots and Toy Ink outlines. The last bar drains smoothly.
## Implements: story-010-hud-pills; design/art/art-bible.md sections 4 and 7.

const BOLT_SIZE: float = 34.0
const BAR_HEIGHT: float = 38.0
const SLOT_GAP: float = 3.0

var _clock: float = 0.0


func _update(delta: float) -> void:
	_clock += delta


func _draw_content() -> void:
	var battery: Battery = level.battery
	var cy: float = size.y * 0.5
	var outline: float = float(look.outline_width)
	UiIcons.draw_bolt(self, Vector2(look.pill_padding + BOLT_SIZE * 0.35, cy), BOLT_SIZE, look.go_green, look.toy_ink, outline)
	var left: float = look.pill_padding * 2.0 + BOLT_SIZE * 0.7 + 4.0
	var config: BatteryConfig = battery.config
	var low: bool = battery.get_bars() <= config.amber_at_bars and not battery.is_empty()
	var lit: Color = look.go_green
	if battery.get_bars() <= config.red_at_bars:
		lit = look.danger_red
	elif battery.get_bars() <= config.amber_at_bars:
		lit = look.battery_amber
	var strip: Rect2 = Rect2(left, cy - BAR_HEIGHT * 0.5, size.x - left - look.pill_padding, BAR_HEIGHT)
	draw_rect(strip, look.toy_ink)
	var inner: Rect2 = strip.grow(-outline)
	draw_rect(inner, look.slot_empty)
	var slot_w: float = (inner.size.x - SLOT_GAP * float(config.bar_count + 1)) / float(config.bar_count)
	for i: int in config.bar_count:
		var fill: float = clampf(battery.get_charge() - float(i), 0.0, 1.0)
		if fill > 0.0:
			var color: Color = lit
			# Low battery (story-011): the last lit bar breathes on a slow sine, alpha only (no flashing).
			if low and i == battery.get_bars() - 1:
				var wave: float = 0.5 + 0.5 * sin(TAU * _clock / look.low_pulse_seconds)
				color.a = lerpf(look.low_pulse_min_alpha, 1.0, wave)
			draw_rect(Rect2(inner.position.x + SLOT_GAP + float(i) * (slot_w + SLOT_GAP), inner.position.y + SLOT_GAP, slot_w * fill, inner.size.y - SLOT_GAP * 2.0), color)
