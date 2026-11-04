class_name ComboPill
extends HudPill
## Combo: the current chain's mess icon and "xN". The pill warms to Reward Gold once the combo
## reaches the level's combo target (the top tier; the 3-star combo goal).
## Implements: story-010-hud-pills; design/art/art-bible.md section 7.

const ICON_SIZE: float = 48.0

## The mess texture of the chain being built; null before the first pickup.
var icon: Texture2D


func _update(_delta: float) -> void:
	var count: int = level.mess_spawner.combo.count
	fill_color = look.reward_gold if count > 0 and count >= level.level_data.combo_target else look.cream


func _draw_content() -> void:
	var cy: float = size.y * 0.5
	_draw_mess_icon(icon, Vector2(look.pill_padding + ICON_SIZE * 0.5, cy), ICON_SIZE)
	_draw_text("x%d" % level.mess_spawner.combo.count, look.pill_padding * 2.0 + ICON_SIZE - 4.0, cy, look.numeral_size)
