class_name Pet
extends Node2D
## The wandering pet hazard (a cat). Walks the maze grid on its own GridMover and emits
## `caught_bot` while it overlaps the bot. The battery decides what a catch costs.
## Wander rule, at every tile centre: pick uniformly among the open neighbours that are
## not straight back, turning back only at a dead end or by `reverse_chance`. Choices
## come from a seeded RandomNumberGenerator, so a given seed always walks the same way.
## It never looks at the bot, so it never chases; it does not block tiles, so the bot can
## always drive through it. A catch only costs a bar (once per invulnerability window),
## so the pet can never trap the bot permanently.
## Implements: design/game-brief.md MVP feature 3; story-004-battery-dock-pet.

## Emitted every physics frame the pet and the bot are closer than `config.catch_distance_tiles`.
signal caught_bot

const DIRECTIONS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
## Outline width as a fraction of the tile size (wide: lines draw without a feather).
const OUTLINE_FRACTION: float = 0.06
const OUTLINE_COLOR: Color = Color(0.15, 0.1, 0.2)
const EYE_COLOR: Color = Color(1.0, 1.0, 0.85)
const HEAD_ARC_POINTS: int = 32

@export var config: PetConfig
## Wander seed. The same seed and maze give the same walk.
@export var rng_seed: int = 1
## Pixel size of one maze tile.
@export var cell_size: int = 48

var _mover: GridMover
var _is_wall: Callable
var _bot: Vacuum
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


## Places the pet on `start_cell` and starts it wandering. `is_wall` takes a Vector2i
## cell and returns bool; `bot` is the vacuum it can catch.
func setup(start_cell: Vector2i, is_wall: Callable, bot: Vacuum) -> void:
	_is_wall = is_wall
	_bot = bot
	_rng.seed = rng_seed
	# GridMover reads only the speed and bump order; the pet always requests an open heading.
	var movement: MovementConfig = MovementConfig.new()
	movement.move_speed_tiles_per_second = config.move_speed_tiles_per_second
	_mover = GridMover.new(movement, is_wall, start_cell)
	_mover.cell_entered.connect(_on_cell_entered)
	_choose_heading()
	_update_position()


func _physics_process(delta: float) -> void:
	if _mover == null:
		return
	_mover.advance(delta)
	_update_position()
	if _mover.get_tile_position().distance_to(_bot.get_tile_position()) < config.catch_distance_tiles:
		caught_bot.emit()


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
	var r: float = float(cell_size) * config.radius_fraction
	var outline: float = float(cell_size) * OUTLINE_FRACTION
	for side: float in [-1.0, 1.0]:
		var ear: PackedVector2Array = [
			Vector2(side * 0.95, -0.15) * r, Vector2(side * 0.8, -1.3) * r, Vector2(side * 0.1, -0.8) * r,
		]
		var ear_outline: PackedVector2Array = [
			Vector2(side * 1.12, -0.05) * r, Vector2(side * 0.85, -1.55) * r, Vector2(side * -0.05, -0.85) * r,
		]
		draw_colored_polygon(ear_outline, OUTLINE_COLOR)
		draw_colored_polygon(ear, config.body_color)
		var inner: PackedVector2Array = [
			Vector2(side * 0.8, -0.35) * r, Vector2(side * 0.75, -1.0) * r, Vector2(side * 0.35, -0.7) * r,
		]
		draw_colored_polygon(inner, config.accent_color)
	draw_circle(Vector2.ZERO, r + outline, OUTLINE_COLOR)
	draw_circle(Vector2.ZERO, r, config.body_color)
	for side: float in [-1.0, 1.0]:
		draw_circle(Vector2(side * 0.38, -0.15) * r, r * 0.2, EYE_COLOR)
		draw_circle(Vector2(side * 0.38, -0.12) * r, r * 0.09, OUTLINE_COLOR)
		for tilt: float in [-0.12, 0.12]:
			draw_line(Vector2(side * 0.3, 0.3) * r, Vector2(side * 1.25, 0.3 + tilt * 2.0) * r, OUTLINE_COLOR, outline)
	draw_circle(Vector2(0.0, 0.22) * r, r * 0.12, config.accent_color)
