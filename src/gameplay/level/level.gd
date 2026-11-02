class_name Level
extends Node2D
## One playable level, built from a `LevelData`: the maze, the bot, the mess, the power-ups,
## the dock, the pet, the battery and its HUD. Set `level_data` (and optionally `cell_size`)
## before adding the scene to the tree. The level tracks cleaned %, best combo and battery
## bars, and ends exactly once: `level_won` when the last mess is picked up, `level_failed`
## when the battery runs out. At the end the bot and the pet freeze. To retry, free the level
## and instance a fresh one (see `GameFlow`).
## Implements: design/game-brief.md MVP feature 5 + "Player goal & fail state"; story-005-levels-stars-scoring.

## Emitted once when all mess is cleared.
signal level_won(result: LevelResult)
## Emitted once when the battery runs out before all mess is cleared.
signal level_failed(result: LevelResult)

const WALL_COLOR: Color = Color(0.25, 0.3, 0.45)
const FLOOR_COLOR: Color = Color(0.85, 0.85, 0.8)
## Every other floor tile is tinted by this much so the kitchen tiles read as a checkerboard.
const FLOOR_CHECKER_DARKEN: float = 0.06

## The level to build. Required.
@export var level_data: LevelData
## Battery tuning used when the level has none of its own (`LevelData.battery_config`).
@export var battery_config: BatteryConfig
## Pixel size of one maze tile.
@export var cell_size: int = 48
## Gap between the top of the screen and the maze, in pixels. The maze is centred sideways.
@export var maze_top_margin: int = 16

## The bot. Readable by capture helpers and autopilots.
@onready var vacuum: Vacuum = $Vacuum
@onready var _steering: SteeringInput = $SteeringInput
@onready var _spawner: MessSpawner = $MessSpawner
@onready var _powerups: PowerUpSpawner = $PowerUpSpawner
@onready var _ring: PowerUpRing = $Vacuum/PowerUpRing
@onready var _readout: Label = $Hud/Readout
@onready var _dock: Dock = $Dock
@onready var _pet: Pet = $Pet
@onready var _battery_bars: BatteryBars = $Hud/BatteryBars

## Battery state, readable by the HUD and capture helpers.
var battery: Battery
## Highest combo count reached so far.
var best_combo: int = 0

var _ended: bool = false
## Clock for the battery: accumulated `_process` delta (deterministic when recording).
var _elapsed: float = 0.0
var _active_battery_config: BatteryConfig


func _ready() -> void:
	var problems: PackedStringArray = level_data.validate()
	if not problems.is_empty():
		for problem: String in problems:
			push_error("Level data rejected: " + problem)
		set_process(false)
		return
	var size: Vector2i = level_data.get_size()
	position = Vector2((get_viewport_rect().size.x - float(size.x * cell_size)) * 0.5, float(maze_top_margin))
	vacuum.cell_size = cell_size
	vacuum.setup(level_data.find_cell(LevelData.START), level_data.is_wall)
	_steering.heading_requested.connect(vacuum.request_heading)
	_spawner.cell_size = cell_size
	_powerups.cell_size = cell_size
	_ring.cell_size = cell_size
	_ring.effects = _powerups.effects
	var power_up_cells: Dictionary[Vector2i, PowerUpConfig] = level_data.get_power_up_cells()
	for cell: Vector2i in power_up_cells:
		_powerups.spawn(power_up_cells[cell], cell)
	var mess_plan: Dictionary[Vector2i, MessType] = level_data.build_mess_plan()
	for cell: Vector2i in mess_plan:
		_spawner.spawn(mess_plan[cell], cell)
	vacuum.cell_entered.connect(_on_cell_entered)
	_spawner.mess_picked_up.connect(_on_mess_picked_up)
	_spawner.room_cleared.connect(_finish.bind(true))
	_active_battery_config = level_data.battery_config if level_data.battery_config != null else battery_config
	battery = Battery.new(_active_battery_config)
	battery.battery_empty.connect(_finish.bind(false))
	_battery_bars.battery = battery
	_dock.setup(level_data.find_cell(LevelData.DOCK), cell_size, vacuum, battery)
	_pet.cell_size = cell_size
	_pet.rng_seed = level_data.pet_seed
	_pet.setup(level_data.find_cell(LevelData.PET), level_data.is_wall, vacuum)
	_pet.caught_bot.connect(func() -> void: battery.catch_hit(_elapsed))


func _process(delta: float) -> void:
	if _ended:
		return
	_elapsed += delta
	battery.update(_elapsed, vacuum.is_moving())
	vacuum.speed_multiplier = _powerups.effects.get_speed_multiplier()
	var blink_dim: bool = battery.is_invulnerable() and not battery.is_empty() \
			and floori(_elapsed / _active_battery_config.blink_interval_seconds) % 2 == 0
	vacuum.modulate.a = _active_battery_config.blink_dim_alpha if blink_dim else 1.0
	_readout.text = "Cleaned %d%% (%d/%d)\nCombo x%d   Best x%d\nScore %d%s\n3 stars: combo x%d + %d bars" % [
		roundi(_spawner.progress.get_cleaned_fraction() * 100.0),
		_spawner.progress.picked,
		_spawner.progress.total,
		_spawner.combo.count,
		best_combo,
		_spawner.progress.score,
		_active_power_ups_text(),
		level_data.combo_target,
		level_data.battery_bars_target,
	]


## True for a wall tile; tiles outside the maze count as walls.
func is_wall(cell: Vector2i) -> bool:
	return level_data.is_wall(cell)


## Ends the level once: freezes the bot and the pet, rates the run and emits the matching signal.
func _finish(won: bool) -> void:
	if _ended:
		return
	_ended = true
	vacuum.set_physics_process(false)
	_pet.set_physics_process(false)
	_steering.set_process_input(false)
	vacuum.modulate.a = 1.0
	var result: LevelResult = LevelResult.new()
	result.level_id = level_data.id
	result.won = won
	result.cleaned_fraction = _spawner.progress.get_cleaned_fraction()
	result.best_combo = best_combo
	result.bars_left = battery.get_bars()
	result.stars = StarRating.compute(result.cleaned_fraction, result.best_combo, result.bars_left, won, level_data)
	result.coins = result.stars * level_data.coins_per_star if won else 0
	if won:
		level_won.emit(result)
	else:
		level_failed.emit(result)


func _on_mess_picked_up(_mess_type: MessType, combo_count: int) -> void:
	best_combo = maxi(best_combo, combo_count)


## Power-ups first, so a fresh Dual Brushes pickup already sweeps the tile it was picked up on.
func _on_cell_entered(cell: Vector2i) -> void:
	_powerups.collect_at(cell)
	_spawner.collect_at(cell)
	var reach: int = _powerups.effects.get_pickup_reach()
	if reach > 0:
		_spawner.collect_beside(cell, vacuum.get_heading(), reach, is_wall)


## One readout line listing each active power-up and its seconds left; empty when none is active.
func _active_power_ups_text() -> String:
	var parts: PackedStringArray = PackedStringArray()
	for config: PowerUpConfig in _powerups.effects.get_active_configs():
		var seconds_left: float = _powerups.effects.get_remaining_fraction(config.id) * config.duration_seconds
		parts.append("%s %.1fs" % [config.display_name, seconds_left])
	return "" if parts.is_empty() else "\n" + "  ".join(parts)


func _draw() -> void:
	var size: Vector2i = level_data.get_size()
	for y: int in size.y:
		for x: int in size.x:
			var color: Color = WALL_COLOR
			if not level_data.is_wall(Vector2i(x, y)):
				color = FLOOR_COLOR.darkened(FLOOR_CHECKER_DARKEN) if (x + y) % 2 == 0 else FLOOR_COLOR
			draw_rect(Rect2(x * cell_size, y * cell_size, cell_size, cell_size), color)
