class_name RoomData
extends Resource
## One room of the house: its name, its look (floor, walls, backdrop), its ordered levels and the
## stars the player must have earned in total before it opens. A room is unlocked when the sum of
## ALL best stars (every room) reaches `stars_to_unlock`; nothing about that is saved, it is derived.
## A room with no levels yet is shown as "coming soon".
## Implements: design/game-brief.md Phase 2 item 3; story-015-rooms-and-unlocks.

## Stars one level can give at most.
const STARS_PER_LEVEL: int = SaveService.MAX_STARS

## Stable id (saved in the "rooms seen" set), e.g. `kitchen`.
@export var id: StringName
## The name shown on the room card and above the room's levels.
@export var display_name: String = ""
## Floor, walls and backdrop the room's levels are played in.
@export var look: RoomLookConfig
## The room's levels, in play order.
@export var levels: Array[LevelData] = []
## Total best stars (over all rooms) needed to open the room; 0 means open from the start.
@export var stars_to_unlock: int = 0


## The stars this room's levels can give in total.
func stars_possible() -> int:
	return levels.size() * STARS_PER_LEVEL


## The best stars earned in this room's levels (`best_stars` is the profile's per-level record).
func stars_earned(best_stars: Dictionary[StringName, int]) -> int:
	var total: int = 0
	for level_data: LevelData in levels:
		total += best_stars.get(level_data.id, 0)
	return total


## The sum of every value in `best_stars`: the player's total best stars over all rooms.
static func total_stars(best_stars: Dictionary[StringName, int]) -> int:
	var total: int = 0
	for stars: int in best_stars.values():
		total += stars
	return total


## True when the player's total best stars reach `stars_to_unlock`.
func is_unlocked(best_stars: Dictionary[StringName, int]) -> bool:
	return total_stars(best_stars) >= stars_to_unlock


## Stars still missing before the room opens (0 when it is already open).
func stars_needed(best_stars: Dictionary[StringName, int]) -> int:
	return maxi(0, stars_to_unlock - total_stars(best_stars))
