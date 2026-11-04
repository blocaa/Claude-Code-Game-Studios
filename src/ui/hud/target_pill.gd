class_name TargetPill
extends HudPill
## 3-star target: a star, the combo icon with the level's combo target, and a 3-bar battery
## icon. The combo part ticks once the best combo reached the target; the battery part ticks
## while the bars left are at least the target (the rule is judged on the bars left at the end).
## The star lights Reward Gold when both parts are met.
## Implements: story-010-hud-pills; design/art/art-bible.md section 7; StarRating.

const STAR_SIZE: float = 32.0
const ICON_SIZE: float = 32.0
const TICK_SIZE: float = 22.0
const BATTERY_SIZE: Vector2 = Vector2(30.0, 24.0)

## The mess texture shown as the combo icon (shared with the Combo pill).
var icon: Texture2D


func _draw_content() -> void:
	var data: LevelData = level.level_data
	var cy: float = size.y * 0.5
	var outline: float = float(look.outline_width)
	var combo_met: bool = level.best_combo >= data.combo_target
	var battery_met: bool = level.battery.get_bars() >= data.battery_bars_target
	var x: float = look.pill_padding - 2.0
	UiIcons.draw_star(self, Vector2(x + STAR_SIZE * 0.5, cy), STAR_SIZE, look.reward_gold if combo_met and battery_met else look.track_oat, look.toy_ink, outline)
	x += STAR_SIZE + 6.0
	_draw_mess_icon(icon, Vector2(x + ICON_SIZE * 0.5, cy), ICON_SIZE)
	x += ICON_SIZE + 2.0
	x += _draw_text("x%d" % data.combo_target, x, cy, look.target_numeral_size)
	if combo_met:
		_draw_tick(Vector2(x - 4.0, cy + 18.0))
	x += 4.0
	var battery_rect: Rect2 = Rect2(x, cy - BATTERY_SIZE.y * 0.5, BATTERY_SIZE.x, BATTERY_SIZE.y)
	UiIcons.draw_battery(self, battery_rect, 3, 3.0 if battery_met else 0.0, look.go_green, look.slot_empty, look.toy_ink, outline)
	if battery_met:
		_draw_tick(battery_rect.end + Vector2(-2.0, 6.0))


func _draw_tick(at: Vector2) -> void:
	UiIcons.draw_check(self, at, TICK_SIZE + 6.0, look.toy_ink)
	UiIcons.draw_check(self, at, TICK_SIZE, look.go_green)
