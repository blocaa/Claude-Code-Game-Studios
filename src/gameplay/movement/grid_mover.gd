class_name GridMover
extends RefCounted
## Pure grid-steering logic: position, heading, wall checks and auto-bump.
## No scene dependency; the wall query is injected so tests can fake a grid.
## Implements: design/game-brief.md MVP feature 1; story-001-grid-steering.

## Emitted each time the bot reaches the centre of a new tile (never for the start tile).
signal cell_entered(entered_cell: Vector2i)
## Emitted once each time a move is blocked by a wall at a tile centre: the bot drove into a wall
## (and auto-bumped) or a requested heading pointed into one (and was ignored). Never repeats
## while pressed against a wall: a bot with no way out stops and stays quiet.
signal bumped

## Current tile (the tile whose centre the bot last passed).
var cell: Vector2i
## Current heading: one of the four unit directions, or Vector2i.ZERO when idle.
var heading: Vector2i = Vector2i.ZERO
## Fraction (0..1) of the way from `cell` to `cell + heading`. 0 means at a tile centre.
var progress: float = 0.0
## Multiplies the configured glide speed (1.0 = base speed). Set by power-ups
## (story-003); the config itself is never rewritten.
var speed_multiplier: float = 1.0

var _config: MovementConfig
var _is_wall: Callable
var _requested: Vector2i = Vector2i.ZERO
## A heading the player is holding (the steering pad, story-013): taken at the first tile centre
## where it is open, and silently waited for where it is blocked (no bump). ZERO when nothing is held.
var held_heading: Vector2i = Vector2i.ZERO


## `p_is_wall` is a Callable taking a Vector2i cell and returning bool (true = wall).
func _init(p_config: MovementConfig, p_is_wall: Callable, start_cell: Vector2i) -> void:
	_config = p_config
	_is_wall = p_is_wall
	cell = start_cell


## Converts any 2D vector (swipe delta, joystick axis) to a four-way heading.
## The dominant axis wins; ties go to horizontal. A zero vector returns Vector2i.ZERO.
static func heading_from_vector(v: Vector2) -> Vector2i:
	if v == Vector2.ZERO:
		return Vector2i.ZERO
	if absf(v.x) >= absf(v.y):
		return Vector2i(1 if v.x > 0.0 else -1, 0)
	return Vector2i(0, 1 if v.y > 0.0 else -1)


## Queues a new heading. It is applied at the next tile centre, never mid-tile.
## A request that points into a wall at that centre is ignored.
func request_heading(new_heading: Vector2i) -> void:
	_requested = new_heading


## Holds `new_heading` until it is released with Vector2i.ZERO: at every tile centre where it is
## open the bot turns into it; where it is blocked the bot carries on without a bump.
func hold_heading(new_heading: Vector2i) -> void:
	held_heading = new_heading


## Position in tile units (tile centre = integer value) for the view to render.
func get_tile_position() -> Vector2:
	return Vector2(cell) + Vector2(heading) * progress


## Moves the bot by `config.move_speed_tiles_per_second * speed_multiplier * delta` tiles.
func advance(delta: float) -> void:
	var remaining: float = _config.move_speed_tiles_per_second * speed_multiplier * delta
	while remaining > 0.0:
		if progress == 0.0:
			_steer_at_centre()
			if heading == Vector2i.ZERO:
				return
		var to_centre: float = 1.0 - progress
		if remaining >= to_centre:
			cell += heading
			progress = 0.0
			remaining -= to_centre
			cell_entered.emit(cell)
		else:
			progress += remaining
			remaining = 0.0


func _steer_at_centre() -> void:
	var blocked: bool = false
	if _requested != Vector2i.ZERO:
		if _is_wall.call(cell + _requested):
			blocked = true
		else:
			heading = _requested
		_requested = Vector2i.ZERO
	if held_heading != Vector2i.ZERO and held_heading != heading and not _is_wall.call(cell + held_heading):
		heading = held_heading
		blocked = false
	if heading != Vector2i.ZERO and _is_wall.call(cell + heading):
		_bump()
		blocked = true
	if blocked:
		bumped.emit()


func _bump() -> void:
	for turn: int in _config.bump_order:
		var candidate: Vector2i = _turned(turn)
		if not _is_wall.call(cell + candidate):
			heading = candidate
			return
	heading = Vector2i.ZERO


func _turned(turn: int) -> Vector2i:
	match turn:
		MovementConfig.BumpTurn.RIGHT:
			return Vector2i(-heading.y, heading.x)  # clockwise on a y-down screen
		MovementConfig.BumpTurn.LEFT:
			return Vector2i(heading.y, -heading.x)
		_:
			return -heading
