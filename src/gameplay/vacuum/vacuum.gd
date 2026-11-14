class_name Vacuum
extends Node2D
## The robot vacuum. Owns a GridMover and only renders/animates its state.
## Implements: design/game-brief.md MVP feature 1; story-001-grid-steering.

## Emitted when the bot reaches the centre of a new tile.
signal cell_entered(entered_cell: Vector2i)
## Emitted when a move is blocked by a wall (see `GridMover.bumped`).
signal bumped

## Radius of the bot's body as a share of a tile (the bumper reaches a little past it).
const BODY_RADIUS_FRACTION: float = 0.38

@export var config: MovementConfig
## Pixel size of one maze tile.
@export var cell_size: int = 48
## Parts catalog; its default look is worn until `look` is set.
@export var catalog: PartsCatalog

## Multiplies the configured glide speed (1.0 = base). Driven by active power-ups.
var speed_multiplier: float = 1.0
## What the bot looks like (story-006). Defaults to the catalog's default look.
var look: VacuumLook:
	set(value):
		look = value
		queue_redraw()

## Momentary squash, eyes and glow (story-011). Presentation only: `BotFeel` writes it and redraws.
var pose: VacuumPose

var _mover: GridMover
## The last heading, so the bumper and sensor keep facing the way the bot drove.
var _facing: Vector2i = Vector2i.UP


## Places the bot on `start_cell`. `is_wall` takes a Vector2i cell and returns bool.
func setup(start_cell: Vector2i, is_wall: Callable) -> void:
	_mover = GridMover.new(config, is_wall, start_cell)
	_mover.cell_entered.connect(cell_entered.emit)
	_mover.bumped.connect(bumped.emit)
	_update_position()


## Requests a four-way heading; applied at the next tile centre.
func request_heading(heading: Vector2i) -> void:
	_mover.request_heading(heading)


## Holds a heading until released with Vector2i.ZERO (the steering pad): see `GridMover.hold_heading`.
func hold_heading(heading: Vector2i) -> void:
	_mover.hold_heading(heading)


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


func _ready() -> void:
	if look == null:
		look = VacuumLook.from_layers(catalog.default_look, catalog)


func _physics_process(delta: float) -> void:
	if _mover == null:
		return
	_mover.speed_multiplier = speed_multiplier
	_mover.advance(delta)
	_update_position()
	if _mover.heading != Vector2i.ZERO and _mover.heading != _facing:
		_facing = _mover.heading
		queue_redraw()


func _update_position() -> void:
	position = (_mover.get_tile_position() + Vector2(0.5, 0.5)) * float(cell_size)


func _draw() -> void:
	look.draw(self, Vector2.ZERO, cell_size * BODY_RADIUS_FRACTION, Vector2(_facing).angle() + PI / 2.0, pose)
