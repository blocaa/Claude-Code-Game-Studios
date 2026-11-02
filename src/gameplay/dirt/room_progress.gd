class_name RoomProgress
extends RefCounted
## Pure tracker for a room's mess: total, picked, cleaned % and score.
## No scene dependency.
## Implements: design/game-brief.md MVP feature 2; story-002-mess-pickup-combo.

## Emitted once, when the last mess item is picked up.
signal room_cleared

## Mess items placed in the room.
var total: int = 0
## Mess items picked up so far.
var picked: int = 0
## Points scored so far (pickups plus chain bonuses).
var score: int = 0


## Registers one more mess item in the room.
func add_mess() -> void:
	total += 1


## Records one pickup; emits `room_cleared` when it was the last item.
func record_pickup() -> void:
	picked += 1
	if picked == total:
		room_cleared.emit()


## Adds points to the score.
func add_score(points: int) -> void:
	score += points


## Cleaned fraction, picked / total, in 0..1.
func get_cleaned_fraction() -> float:
	return float(picked) / float(total)
