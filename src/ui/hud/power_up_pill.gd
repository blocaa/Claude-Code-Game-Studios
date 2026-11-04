class_name PowerUpPill
extends HudPill
## Power-ups: one small ring per active power-up, side by side, each mirroring its countdown
## (the same remaining fraction the ring around the bot shows). Hidden while none is active.
## Implements: story-010-hud-pills; design/art/art-bible.md section 7.

const RING_RADIUS: float = 15.0
const RING_SLOT: float = 42.0
const RING_WIDTH: float = 6.0
const START_ANGLE: float = -PI / 2.0
const ARC_POINTS: int = 40
const ICON_SIZE: float = 22.0


func _update(_delta: float) -> void:
	visible = not level.power_up_effects.get_active_configs().is_empty()


func _draw_content() -> void:
	var effects: PowerUpEffects = level.power_up_effects
	var configs: Array[PowerUpConfig] = effects.get_active_configs()
	var total: float = RING_SLOT * float(configs.size())
	var x: float = (size.x - total) * 0.5 + RING_SLOT * 0.5
	var cy: float = size.y * 0.5
	for config: PowerUpConfig in configs:
		var center: Vector2 = Vector2(x, cy)
		draw_arc(center, RING_RADIUS, 0.0, TAU, ARC_POINTS, look.toy_ink, RING_WIDTH + float(look.outline_width) * 2.0, true)
		draw_arc(center, RING_RADIUS, 0.0, TAU, ARC_POINTS, look.track_oat, RING_WIDTH, true)
		draw_arc(center, RING_RADIUS, START_ANGLE, START_ANGLE + TAU * effects.get_remaining_fraction(config.id), ARC_POINTS, config.color, RING_WIDTH, true)
		if config.texture != null:
			draw_texture_rect(config.texture, Rect2(center - Vector2(ICON_SIZE, ICON_SIZE) * 0.5, Vector2(ICON_SIZE, ICON_SIZE)), false)
		x += RING_SLOT
