class_name Pet
extends Node2D
## The wandering pet hazard (the cat or the dog: one script, one `PetConfig` per animal). Walks the
## maze grid on its own GridMover and emits `caught_bot` while it overlaps the bot. The battery
## decides what a catch costs, so a catch by any pet costs the same.
## Wander rule, at every tile centre: pick uniformly among the open neighbours that are
## not straight back, turning back only at a dead end or by `reverse_chance`. Choices
## come from a seeded RandomNumberGenerator, so a given seed always walks the same way.
## It never looks at the bot, so it never chases; it does not block tiles, so the bot can
## always drive through it. A catch only costs a bar (once per invulnerability window),
## so the pet can never trap the bot permanently.
## Naps (story-018): when `config.naps()`, the pet wanders for about `wander_seconds`, then stops
## where it is for about `nap_seconds` (`fell_asleep`), drawn with its nap sprite, dimmed and with
## two "z" marks, then wakes (`woke_up`) and wanders on. Nap timing has its own seeded generator, so
## the walk for a seed is the same whether or not the animal naps. A napping pet still catches a
## bot that drives into it (the catch is distance only, same as for a tangled bot).
## Drawn from `config.texture` (cat: matte lilac, ears and tail; art bible section 3).
## Implements: design/game-brief.md MVP feature 3 + Phase 2 item 3; story-004-battery-dock-pet;
## story-008-art-pipeline-toy-sprites; story-018-living-room.

## Emitted every physics frame the pet and the bot are closer than `config.catch_distance_tiles`.
signal caught_bot
## Emitted when the pet stops wandering and lies down for a nap.
signal fell_asleep
## Emitted when a nap ends and the pet starts wandering again (the dog's yip plays on it).
signal woke_up

const DIRECTIONS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
## The "z" marks above a napping pet: centre offsets and half sizes as fractions of the tile size.
const NAP_MARKS: Array[Vector3] = [Vector3(0.28, -0.42, 0.08), Vector3(0.44, -0.62, 0.11)]

@export var config: PetConfig
## Wander seed. The same seed and maze give the same walk.
@export var rng_seed: int = 1
## Pixel size of one maze tile.
@export var cell_size: int = 48

var _mover: GridMover
var _is_wall: Callable
var _bot: Vacuum
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _nap_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _napping: bool = false
## Seconds left in the current wander (or nap) before the next nap (or wake-up).
var _state_left: float = INF


## Places the pet on `start_cell` and starts it wandering. `is_wall` takes a Vector2i
## cell and returns bool; `bot` is the vacuum it can catch.
func setup(start_cell: Vector2i, is_wall: Callable, bot: Vacuum) -> void:
	_is_wall = is_wall
	_bot = bot
	_rng.seed = rng_seed
	_nap_rng.seed = rng_seed
	_napping = false
	_state_left = _roll(config.wander_seconds, config.wander_spread_seconds) if config.naps() else INF
	# GridMover reads only the speed and bump order; the pet always requests an open heading.
	var movement: MovementConfig = MovementConfig.new()
	movement.move_speed_tiles_per_second = config.move_speed_tiles_per_second
	_mover = GridMover.new(movement, is_wall, start_cell)
	_mover.cell_entered.connect(_on_cell_entered)
	_choose_heading()
	_update_position()
	queue_redraw()


## True while the pet is napping (standing still).
func is_napping() -> bool:
	return _napping


## The pet's position in tile units (the tile's top-left corner is the whole number).
func get_tile_position() -> Vector2:
	return _mover.get_tile_position() if _mover != null else Vector2.ZERO


func _physics_process(delta: float) -> void:
	if _mover == null:
		return
	if config.naps():
		_state_left -= delta
		if _state_left <= 0.0:
			_set_napping(not _napping)
	if not _napping:
		_mover.advance(delta)
		_update_position()
	if _mover.get_tile_position().distance_to(_bot.get_tile_position()) < config.catch_distance_tiles:
		caught_bot.emit()


func _set_napping(napping: bool) -> void:
	_napping = napping
	if napping:
		_state_left = _roll(config.nap_seconds, config.nap_spread_seconds)
	else:
		_state_left = _roll(config.wander_seconds, config.wander_spread_seconds)
	queue_redraw()
	if napping:
		fell_asleep.emit()
	else:
		woke_up.emit()


## `base` seconds +/- up to `spread`, never below `config.min_state_seconds`.
func _roll(base: float, spread: float) -> float:
	var offset: float = _nap_rng.randf_range(-spread, spread) if spread > 0.0 else 0.0
	return maxf(base + offset, config.min_state_seconds)


func _on_cell_entered(_cell: Vector2i) -> void:
	_choose_heading()


func _choose_heading() -> void:
	var back: Vector2i = -_mover.heading
	var onward: Array[Vector2i] = []
	var can_go_back: bool = false
	for dir: Vector2i in DIRECTIONS:
		if _is_wall.call(_mover.cell + dir):
			continue
		if dir == back:
			can_go_back = true
		else:
			onward.append(dir)
	if onward.is_empty():
		if can_go_back:
			_mover.request_heading(back)
		return
	if can_go_back and _rng.randf() < config.reverse_chance:
		_mover.request_heading(back)
		return
	_mover.request_heading(onward[_rng.randi_range(0, onward.size() - 1)])


func _update_position() -> void:
	position = (_mover.get_tile_position() + Vector2(0.5, 0.5)) * float(cell_size)


func _draw() -> void:
	var half: float = float(cell_size) * config.radius_fraction
	var rect: Rect2 = Rect2(-half, -half, half * 2.0, half * 2.0)
	if not _napping:
		draw_texture_rect(config.texture, rect, false)
		return
	var sprite: Texture2D = config.nap_texture if config.nap_texture != null else config.texture
	draw_texture_rect(sprite, rect, false, config.nap_tint)
	var tile: float = float(cell_size)
	for mark: Vector3 in NAP_MARKS:
		var centre: Vector2 = Vector2(mark.x, mark.y) * tile
		var size: float = mark.z * tile
		var stroke: PackedVector2Array = PackedVector2Array([
			centre + Vector2(-size, -size), centre + Vector2(size, -size),
			centre + Vector2(-size, size), centre + Vector2(size, size),
		])
		draw_polyline(stroke, config.nap_mark_outline_color, tile * 0.11)
		draw_polyline(stroke, config.nap_mark_color, tile * 0.055)
