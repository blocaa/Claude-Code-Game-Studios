class_name PowerUpSpawner
extends Node2D
## Owns the power-up pickups in a room and the PowerUpEffects they feed. Mirrors
## MessSpawner: connect `Vacuum.cell_entered` to `collect_at`. The effects clock is
## the time accumulated from `_process` deltas.
## Implements: design/game-brief.md MVP feature 4; story-003-power-ups.

## Pixel size of one maze tile.
@export var cell_size: int = 48

## Active-effect state, readable by gameplay (speed, reach) and the HUD ring.
var effects: PowerUpEffects = PowerUpEffects.new()

var _items: Dictionary[Vector2i, PowerUp] = {}
var _elapsed: float = 0.0


func _process(delta: float) -> void:
	_elapsed += delta
	effects.update(_elapsed)


## Places one pickup of `config` on `cell`.
func spawn(config: PowerUpConfig, cell: Vector2i) -> void:
	var item: PowerUp = PowerUp.new()
	item.setup(config, cell, cell_size)
	add_child(item)
	_items[cell] = item


## Picks up the power-up on `cell`, if any: removes it and activates (or refreshes) its effect.
func collect_at(cell: Vector2i) -> void:
	var item: PowerUp = _items.get(cell)
	if item == null:
		return
	_items.erase(cell)
	item.queue_free()
	effects.activate(item.config, _elapsed)
