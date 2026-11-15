class_name GridMover
extends RefCounted
## Pure grid-steering logic: position, heading, wall checks and auto-bump.
## No scene dependency; the wall query is injected so tests can fake a grid.
## A sliding bot (story-017, a spill) keeps its heading at the slide speed with steering held off,
## and a locked bot (a sock tangle) does not move and ignores steering requests.
## Implements: design/game-brief.md MVP feature 1 + Phase 2 item 4; story-001-grid-steering, story-017-socks-and-spills.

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
## Slide speed in tiles per second while sliding, 0 when not (see `begin_slide`).
var _slide_speed: float = 0.0
var _locked: bool = false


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
## Ignored while sliding or locked.
func request_heading(new_heading: Vector2i) -> void:
	if _locked or is_sliding():
		return
	_requested = new_heading


## Holds `new_heading` until it is released with Vector2i.ZERO: at every tile centre where it is
## open the bot turns into it; where it is blocked the bot carries on without a bump.
func hold_heading(new_heading: Vector2i) -> void:
	held_heading = new_heading


## Position in tile units (tile centre = integer value) for the view to render.
func get_tile_position() -> Vector2:
	return Vector2(cell) + Vector2(heading) * progress


## True while the bot is locked in place (`set_locked`).
func is_locked() -> bool:
	return _locked


## Locks the bot in place (a sock tangle) or releases it. While locked `advance` does nothing and the
## bot keeps its heading, so it carries on from where it stands when released. Safe to call from a
## `cell_entered` handler: the move in progress stops at that tile centre.
func set_locked(locked: bool) -> void:
	_locked = locked


## True while the bot slides (a spill).
func is_sliding() -> bool:
	return _slide_speed > 0.0


## Starts a slide: the bot keeps its heading at `speed_tiles_per_second` (ignoring `speed_multiplier`)
## and steering is held off (requests are dropped, the held heading waits) until `end_slide`, or until
## the tile ahead is blocked at a tile centre (the normal wall handling then applies). Does nothing
## when the bot has no heading or the speed is not above 0.
func begin_slide(speed_tiles_per_second: float) -> void:
	if heading == Vector2i.ZERO or speed_tiles_per_second <= 0.0:
		return
	_slide_speed = speed_tiles_per_second
	_requested = Vector2i.ZERO


## Ends a slide: normal speed and steering resume at the next tile centre.
func end_slide() -> void:
	_slide_speed = 0.0


## Moves the bot by `config.move_speed_tiles_per_second * speed_multiplier * delta` tiles (the slide
## speed while sliding). Does nothing while locked.
func advance(delta: float) -> void:
	if _locked:
		return
	var speed: float = _slide_speed if is_sliding() else _config.move_speed_tiles_per_second * speed_multiplier
	var remaining: float = speed * delta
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
			if _locked:
				return
		else:
			progress += remaining
			remaining = 0.0


func _steer_at_centre() -> void:
	if is_sliding():
		if not _is_wall.call(cell + heading):
			return
		end_slide()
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
