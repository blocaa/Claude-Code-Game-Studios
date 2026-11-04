class_name CatchPill
extends HudPill
## Pet catches left: one lilac paw per catch the bot can still take; a used catch turns into a
## dark paw and pops once so it is noticed. When the last paw goes the level is lost (no text to
## read: the paws are the count). Hidden when catches never end the level.
## Implements: design/game-brief.md "Player goal & fail state"; story-010-hud-pills.

## Paw shape, as shares of the paw size: the main pad and four toes.
const PAD_CENTER: Vector2 = Vector2(0.0, 0.17)
const PAD_RADIUS: float = 0.27
const TOE_RADIUS: float = 0.12
const TOES: Array[Vector2] = [Vector2(-0.33, -0.12), Vector2(-0.12, -0.32), Vector2(0.12, -0.32), Vector2(0.33, -0.12)]

var _clock: float = 0.0
## When the last catch was used (pill clock); the paw it took pops from this moment.
var _lost_at: float = -INF


func _on_setup() -> void:
	visible = level.battery.get_catches_left() >= 0
	level.battery.caught.connect(func(_bars_left: int) -> void: _lost_at = _clock)


func _update(delta: float) -> void:
	_clock += delta


func _draw_content() -> void:
	var battery: Battery = level.battery
	var total: int = battery.config.catches_to_fail
	var left: int = battery.get_catches_left()
	var slot: float = (size.x - look.pill_padding * 2.0) / float(maxi(total, 1))
	var pop: float = clampf((_clock - _lost_at) / look.paw_pop_time, 0.0, 1.0)
	for i: int in total:
		var center: Vector2 = Vector2(look.pill_padding + slot * (float(i) + 0.5), size.y * 0.5)
		var used: bool = i >= left
		var scale_by: float = 1.0
		# The paw just lost is the first used one.
		if used and i == left and pop < 1.0:
			scale_by = lerpf(look.paw_pop_scale, 1.0, pop)
		_draw_paw(center, look.paw_size * scale_by, look.slot_empty if used else look.paw_lilac)


func _draw_paw(center: Vector2, paw_size: float, fill: Color) -> void:
	var outline: float = float(look.outline_width)
	var pad: Vector2 = center + PAD_CENTER * paw_size
	draw_circle(pad, PAD_RADIUS * paw_size + outline, look.toy_ink)
	for toe: Vector2 in TOES:
		draw_circle(center + toe * paw_size, TOE_RADIUS * paw_size + outline, look.toy_ink)
	draw_circle(pad, PAD_RADIUS * paw_size, fill)
	for toe: Vector2 in TOES:
		draw_circle(center + toe * paw_size, TOE_RADIUS * paw_size, fill)
