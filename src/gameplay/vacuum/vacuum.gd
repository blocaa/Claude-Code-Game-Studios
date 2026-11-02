class_name Vacuum
extends Node2D
## The robot vacuum. Owns a GridMover and only renders/animates its state.
## Implements: design/game-brief.md MVP feature 1; story-001-grid-steering.

## Emitted when the bot reaches the centre of a new tile.
signal cell_entered(entered_cell: Vector2i)

@export var config: MovementConfig
## Pixel size of one maze tile.
@export var cell_size: int = 48

## Multiplies the configured glide speed (1.0 = base). Driven by active power-ups.
var speed_multiplier: float = 1.0

var _mover: GridMover


## Places the bot on `start_cell`. `is_wall` takes a Vector2i cell and returns bool.
func setup(start_cell: Vector2i, is_wall: Callable) -> void:
	_mover = GridMover.new(config, is_wall, start_cell)
	_mover.cell_entered.connect(cell_entered.emit)
	_update_position()


## Requests a four-way heading; applied at the next tile centre.
func request_heading(heading: Vector2i) -> void:
	_mover.request_heading(heading)


## The current four-way heading (Vector2i.ZERO when idle). At `cell_entered` it is
## the direction the bot just travelled in.
func get_heading() -> Vector2i:
	return _mover.heading


## True while the bot is gliding (it has a heading); false when idle or boxed in.
func is_moving() -> bool:
	return _mover.heading != Vector2i.ZERO


## Position in tile units (tile centre = integer value), e.g. for overlap checks.
func get_tile_position() -> Vector2:
	return _mover.get_tile_position()


func _physics_process(delta: float) -> void:
	if _mover == null:
		return
	_mover.speed_multiplier = speed_multiplier
	_mover.advance(delta)
	_update_position()


func _update_position() -> void:
	position = (_mover.get_tile_position() + Vector2(0.5, 0.5)) * float(cell_size)


func _draw() -> void:
	draw_circle(Vector2.ZERO, cell_size * 0.38, Color(0.95, 0.75, 0.1))
