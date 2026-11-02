class_name StarRating
extends RefCounted
## Pure star rule. No scene dependency: every threshold comes from the `LevelData` passed in.
##   0 stars: less than the one-star share cleaned.
##   1 star:  at least `clean_one_star_fraction` cleaned.
##   2 stars: a win with at least `clean_two_star_fraction` cleaned.
##   3 stars: 2 stars, plus `combo_target` and `battery_bars_target` both met.
## A fail (battery empty) never earns more than 1 star.
## Implements: design/game-brief.md "Player goal & fail state"; story-005-levels-stars-scoring.


## Stars earned (0..3). `targets` supplies the thresholds; `won` is true when all mess was cleared.
static func compute(cleaned_fraction: float, best_combo: int, battery_bars_left: int, won: bool, targets: LevelData) -> int:
	if cleaned_fraction < targets.clean_one_star_fraction:
		return 0
	if not won or cleaned_fraction < targets.clean_two_star_fraction:
		return 1
	if best_combo >= targets.combo_target and battery_bars_left >= targets.battery_bars_target:
		return 3
	return 2
