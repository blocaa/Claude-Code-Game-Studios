class_name DoorState
extends RefCounted
## Which doors of a level are open. Every door starts closed; `open_colour` opens all the doors of
## one colour at once, and they stay open for the rest of the level (they never close again).
## `Level` asks `is_closed` as part of its "blocked" query, so a closed door stops the bot and the
## pets like a wall and an open one is floor. No scene dependency: build it from a `LevelData`.
## Implements: design/game-brief.md Phase 2 item 4; story-016-doors-and-switches.

## Emitted once per colour, the first time `open_colour` opens it, with every door tile of that colour.
signal door_opened(colour_index: int, cells: Array[Vector2i])

var _door_colours: Dictionary[Vector2i, int] = {}
var _cells_by_colour: Dictionary[int, Array] = {}
var _open_colours: Dictionary[int, bool] = {}


func _init(level_data: LevelData) -> void:
	_door_colours = level_data.get_door_cells()
	for cell: Vector2i in _door_colours:
		var colour: int = _door_colours[cell]
		if not _cells_by_colour.has(colour):
			_cells_by_colour[colour] = []
		_cells_by_colour[colour].append(cell)


## True while `cell` holds a door that has not been opened (tiles with no door are never closed).
func is_closed(cell: Vector2i) -> bool:
	return _door_colours.has(cell) and not _open_colours.has(_door_colours[cell])


## True once the doors of `colour_index` have been opened.
func is_open(colour_index: int) -> bool:
	return _open_colours.has(colour_index)


## The door tiles of `colour_index` (empty when the level has none of that colour).
func get_door_cells(colour_index: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	cells.assign(_cells_by_colour.get(colour_index, []))
	return cells


## Opens every door of `colour_index` and emits `door_opened`. Returns false and does nothing when
## that colour is already open or the level has no door of that colour.
func open_colour(colour_index: int) -> bool:
	if _open_colours.has(colour_index) or not _cells_by_colour.has(colour_index):
		return false
	_open_colours[colour_index] = true
	door_opened.emit(colour_index, get_door_cells(colour_index))
	return true
