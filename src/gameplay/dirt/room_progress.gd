class_name RoomProgress
extends RefCounted
## Pure tracker for a room's mess: total, picked, cleaned % and score.
## No scene dependency.
## Implements: design/game-brief.md MVP feature 2; story-002-mess-pickup-combo;
## story-009-kitchen-room-look (tile_cleaned).

## Emitted once, when the last mess item is picked up.
signal room_cleared
## Emitted for each pickup that names its tile, before `room_cleared` when it was the last one.
## The room view listens to turn that tile clean.
signal tile_cleaned(cell: Vector2i)

## Pass as the cell of `record_pickup` when the tile is unknown (no `tile_cleaned` is emitted).
const NO_CELL: Vector2i = Vector2i(-1, -1)

## Mess items placed in the room.
var total: int = 0
## Mess items picked up so far.
var picked: int = 0
## Points scored so far (pickups plus chain bonuses).
var score: int = 0


## Registers one more mess item in the room.
func add_mess() -> void:
	total += 1


## Records one pickup on `cell`; emits `tile_cleaned`, then `room_cleared` when it was the last item.
func record_pickup(cell: Vector2i = NO_CELL) -> void:
	picked += 1
	if cell != NO_CELL:
		tile_cleaned.emit(cell)
	if picked == total:
		room_cleared.emit()


## Adds points to the score.
func add_score(points: int) -> void:
	score += points


## Cleaned fraction, picked / total, in 0..1.
func get_cleaned_fraction() -> float:
	return float(picked) / float(total)
