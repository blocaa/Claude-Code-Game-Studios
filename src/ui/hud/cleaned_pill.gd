class_name CleanedPill
extends HudPill
## Cleaned: a sparkle-tile icon and a smooth fill track with star notches at the one-star and
## two-star shares (from the level data). No count, no number. Both stars sit fully inside the
## track: cream until reached, gold after; the last one is pulled into the track's rounded end.
## Implements: story-010-hud-pills; design/art/art-bible.md section 7.

const ICON_SIZE: float = 48.0
const TRACK_HEIGHT: float = 38.0
## Fits inside the track with a little room above and below.
const STAR_SIZE: float = 28.0

var _shown: float = 0.0


func _update(delta: float) -> void:
	var progress: RoomProgress = level.mess_spawner.progress
	var target: float = 0.0 if progress.total <= 0 else progress.get_cleaned_fraction()
	_shown = lerpf(_shown, target, 1.0 - exp(-delta * look.fill_smoothing))


func _draw_content() -> void:
	var cy: float = size.y * 0.5
	var outline: float = float(look.outline_width)
	UiIcons.draw_sparkle_tile(self, Vector2(look.pill_padding + ICON_SIZE * 0.5, cy), ICON_SIZE, look.track_fill, look.reward_gold, look.toy_ink, outline)
	var left: float = look.pill_padding * 2.0 + ICON_SIZE
	var track: Rect2 = Rect2(left, cy - TRACK_HEIGHT * 0.5, size.x - left - look.pill_padding, TRACK_HEIGHT)
	draw_style_box(look.make_box(look.track_oat, true, int(TRACK_HEIGHT * 0.5)), track)
	var fill_width: float = (track.size.x - outline * 2.0) * clampf(_shown, 0.0, 1.0)
	if fill_width > 1.0:
		var fill_height: float = TRACK_HEIGHT - outline * 2.0
		draw_style_box(look.make_box(look.track_fill, false, int(fill_height * 0.5)), Rect2(track.position.x + outline, track.position.y + outline, maxf(fill_width, fill_height), fill_height))
	for share: float in [level.level_data.clean_one_star_fraction, level.level_data.clean_two_star_fraction]:
		var reached: bool = _shown + 0.002 >= share
		# Shares map onto the span between the two end-cap centres, so 100% sits in the right cap.
		var star_x: float = lerpf(track.position.x + TRACK_HEIGHT * 0.5, track.end.x - TRACK_HEIGHT * 0.5, share)
		UiIcons.draw_star(self, Vector2(star_x, cy), STAR_SIZE, look.reward_gold if reached else look.cream, look.toy_ink, outline)
