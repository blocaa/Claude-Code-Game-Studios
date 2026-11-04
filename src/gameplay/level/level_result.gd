class_name LevelResult
extends RefCounted
## What a finished level reports: the outcome and the numbers behind the stars.
## Plain data, built by `Level` when the level ends.
## Implements: design/game-brief.md MVP feature 5; story-005-levels-stars-scoring.

## The `LevelData.id` of the level that ended.
var level_id: StringName
## True when all mess was cleared; false when the battery ran out or the pet caught the bot out first.
var won: bool = false
## True when the level was lost to pet catches (`BatteryConfig.catches_to_fail`), not an empty battery.
var caught_out: bool = false
## Stars earned, 0..3 (see `StarRating`). A fail keeps at most 1.
var stars: int = 0
## Mess picked up / mess placed, 0..1.
var cleaned_fraction: float = 0.0
## Highest combo count reached during the level.
var best_combo: int = 0
## Points scored during the level (mess pickups plus chain bonuses, from `RoomProgress.score`).
var score: int = 0
## Battery bars still holding charge when the level ended.
var bars_left: int = 0
## Coins awarded for this run. 0 until `GameFlow` fills it in: coins are paid only for stars
## above the level's previous best (`new stars * coins_per_star`), so the level cannot know it.
var coins: int = 0
