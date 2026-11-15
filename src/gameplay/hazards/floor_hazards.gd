class_name FloorHazards
extends RefCounted
## The floor-hazard rules of one level: which tiles hold a sock and which a spill. Stepping on a sock
## consumes it (`sock_hit`, once; a second visit does nothing); a spill is permanent and reports
## every entry (`spill_entered`). Only the bot calls `step_on`: pets ignore both hazards. No scene
## dependency: build it from a `LevelData`; `Level` reacts to the signals.
## Implements: design/game-brief.md Phase 2 item 4; story-017-socks-and-spills.

## Emitted when the bot steps on a tile that still holds a sock (the sock is gone afterwards).
signal sock_hit(cell: Vector2i)
## Emitted each time the bot steps on a spill tile.
signal spill_entered(cell: Vector2i)

var _socks: Dictionary[Vector2i, bool] = {}
var _spills: Dictionary[Vector2i, bool] = {}


func _init(level_data: LevelData) -> void:
	for cell: Vector2i in level_data.get_sock_cells():
		_socks[cell] = true
	for cell: Vector2i in level_data.get_spill_cells():
		_spills[cell] = true


## True while `cell` still holds a sock.
func has_sock(cell: Vector2i) -> bool:
	return _socks.has(cell)


## True when `cell` is a spill (spills never go away).
func is_spill(cell: Vector2i) -> bool:
	return _spills.has(cell)


## The bot arrived at the centre of `cell`: a sock is consumed (`sock_hit`), a spill reports `spill_entered`.
func step_on(cell: Vector2i) -> void:
	if _socks.erase(cell):
		sock_hit.emit(cell)
	elif _spills.has(cell):
		spill_entered.emit(cell)
