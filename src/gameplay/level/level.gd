class_name Level
extends Node2D
## One playable level, built from a `LevelData`: the maze, the bot, the mess, the power-ups,
## the dock, the pets and the battery. Its `Hud` child shows the state (story-010). Set `level_data` (and optionally `cell_size`)
## before adding the scene to the tree. The level tracks cleaned %, best combo and battery
## bars, and ends exactly once: `level_won` when the last mess is picked up, `level_failed`
## when the battery runs out or a pet catches the bot out (the second catch by default). At
## the end the bot and every pet freeze. To retry, free the level
## and instance a fresh one (see `GameFlow`).
## Doors (story-016): a closed door blocks the bot and the pet like a wall; the bot rolling onto a
## switch opens every door of its colour (`door_opened`). Pets never press switches.
## Floor hazards (story-017): a sock tile tangles the bot for `HazardConfig.tangle_seconds` (`sock_tangled`,
## then `sock_freed` when it is untangled and the sock is gone); a spill tile makes it slide in its heading
## until it leaves the puddle or meets a wall (`spill_slid`). Pets ignore both.
## Pets (story-018): a 'P' tile starts the cat (`$Pet`, `pet_config.tres`), a 'G' tile starts the dog (a second
## `pet.tscn` instance named "Dog" with `dog_config`), both when both. A catch by either costs the same
## (`Battery.catch_hit`), so two catches in total lose. `pet_woke_up` relays a pet waking from a nap.
## Implements: design/game-brief.md MVP feature 5 + "Player goal & fail state" + Phase 2 item 4; story-005-levels-stars-scoring, story-016-doors-and-switches, story-017-socks-and-spills, story-018-living-room.

## Emitted once when all mess is cleared.
signal level_won(result: LevelResult)
## Emitted once when the battery runs out before all mess is cleared.
signal level_failed(result: LevelResult)
## Emitted when the bot rolls onto a switch and the doors of that colour open (once per colour).
signal door_opened(colour_index: int, cells: Array[Vector2i])
## Emitted when the bot rolls onto a sock and gets tangled in it.
signal sock_tangled(cell: Vector2i)
## Emitted when the tangle ends: the bot is free and the sock on `cell` is gone.
signal sock_freed(cell: Vector2i)
## Emitted when the bot starts sliding on a spill (once per slide, not for every puddle tile).
signal spill_slid(cell: Vector2i)
## Emitted when a pet wakes from a nap and starts wandering again (the dog's yip plays on it).
signal pet_woke_up(pet: Pet)

const PET_SCENE: PackedScene = preload("res://src/gameplay/hazards/pet.tscn")

## The level to build. Required.
@export var level_data: LevelData
## How the room looks: floor and wall colours, backdrop, sparkles (story-009). Required.
@export var room_look: RoomLookConfig
## Battery tuning used when the level has none of its own (`LevelData.battery_config`).
@export var battery_config: BatteryConfig
## Pixel size of one maze tile.
@export var cell_size: int = 48
## Gap between the top of the screen and the maze, in pixels: the HUD pill band sits above it
## (moved down further by `Hud.get_safe_shift` on a notched phone). The maze is centred sideways.
@export var maze_top_margin: int = 232
## Skips the slide-open animation of doors (they open at once) for players who want less motion.
@export var reduce_motion: bool = false
## Sock tangle time and slide speed (story-017). Required.
@export var hazard_config: HazardConfig
## The dog's tuning, used when the layout has a 'G' tile (story-018). The cat's tuning is on `$Pet`.
@export var dog_config: PetConfig

## What the bot wears (story-006); set before adding the level to the tree. Null keeps the
## default look.
var look: VacuumLook

## The bot. Readable by capture helpers and autopilots.
@onready var vacuum: Vacuum = $Vacuum
@onready var _steering: SteeringInput = $SteeringInput
@onready var _spawner: MessSpawner = $MessSpawner
@onready var _powerups: PowerUpSpawner = $PowerUpSpawner
@onready var _ring: PowerUpRing = $Vacuum/PowerUpRing
@onready var _dock: Dock = $Dock
## The cat (the 'P' tile), or null when the layout has no cat.
@onready var _pet: Pet = $Pet
## The HUD pills and pause menu. Display only; it reads this level, the level never calls it.
@onready var hud: Hud = $Hud

## Which doors are open; readable by capture helpers.
var door_state: DoorState
## Which tiles hold a sock or a spill; readable by capture helpers.
var floor_hazards: FloorHazards
## Battery state, readable by the HUD and capture helpers.
var battery: Battery
## Highest combo count reached so far.
var best_combo: int = 0
## Every pet in this level (the cat first, then the dog); readable by capture helpers and listeners.
var pets: Array[Pet] = []
## The dog (the 'G' tile), or null when the layout has no dog.
var dog: Pet
## The mess spawner (its `mess_picked_up` and `room_cleared` signals); read-only, for listeners such as the audio router.
var mess_spawner: MessSpawner:
	get:
		return _spawner
## The active power-up effects (its `power_up_started` / `power_up_refreshed` signals); read-only.
var power_up_effects: PowerUpEffects:
	get:
		return _powerups.effects
## The steering input (swipes, and the commands the steering pad sends); read-only.
var steering: SteeringInput:
	get:
		return _steering
## The charging dock (its `bot_docked` signal); read-only.
var dock: Dock:
	get:
		return _dock

## Backdrop kept below the bottom of the screen so taller (expanded) windows stay covered.
const BACKDROP_EXTRA_BOTTOM: float = 600.0

var _ended: bool = false
var _room_view: RoomView
## Clock for the battery: accumulated `_process` delta (deterministic when recording).
var _elapsed: float = 0.0
var _active_battery_config: BatteryConfig
## The tile of the sock the bot is tangled in.
var _tangled_cell: Vector2i = Vector2i.ZERO


func _ready() -> void:
	var problems: PackedStringArray = level_data.validate()
	if not problems.is_empty():
		for problem: String in problems:
			push_error("Level data rejected: " + problem)
		set_process(false)
		return
	var size: Vector2i = level_data.get_size()
	_fit_to_screen(size)
	vacuum.cell_size = cell_size
	if look != null:
		vacuum.look = look
	door_state = DoorState.new(level_data)
	door_state.door_opened.connect(door_opened.emit)
	floor_hazards = FloorHazards.new(level_data)
	floor_hazards.sock_hit.connect(_on_sock_hit)
	floor_hazards.spill_entered.connect(_on_spill_entered)
	vacuum.tangle_ended.connect(func() -> void: sock_freed.emit(_tangled_cell))
	vacuum.setup(level_data.find_cell(LevelData.START), is_wall)
	_steering.heading_requested.connect(vacuum.request_heading)
	_steering.heading_held.connect(vacuum.hold_heading)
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
	# Presentation only (story-009): it listens to the progress and win signals, gameplay never calls it.
	_room_view = RoomView.new()
	add_child(_room_view)
	_room_view.reduce_motion = reduce_motion
	_room_view.setup(level_data, cell_size, room_look, mess_plan, get_viewport_rect().size.y + BACKDROP_EXTRA_BOTTOM)
	_spawner.progress.tile_cleaned.connect(_room_view.mark_cleaned)
	level_won.connect(func(_result: LevelResult) -> void: _room_view.show_cleared())
	door_opened.connect(_room_view.open_doors)
	sock_freed.connect(_room_view.poof_sock)
	vacuum.cell_entered.connect(_on_cell_entered)
	_spawner.mess_picked_up.connect(_on_mess_picked_up)
	_spawner.room_cleared.connect(_finish.bind(true))
	_active_battery_config = level_data.battery_config if level_data.battery_config != null else battery_config
	battery = Battery.new(_active_battery_config)
	battery.battery_empty.connect(_finish.bind(false))
	battery.caught_out.connect(_finish.bind(false))
	_dock.setup(level_data.find_cell(LevelData.DOCK), cell_size, vacuum, battery)
	if level_data.has_symbol(LevelData.PET):
		_add_pet(_pet, LevelData.PET, level_data.pet_seed)
	else:
		remove_child(_pet)
		_pet.free()
		_pet = null
	if level_data.has_symbol(LevelData.DOG):
		dog = PET_SCENE.instantiate() as Pet
		dog.name = "Dog"
		dog.config = dog_config
		add_child(dog)
		move_child(dog, vacuum.get_index())
		_add_pet(dog, LevelData.DOG, level_data.dog_seed)


## Starts `pet` on the tile marked `symbol` and wires its catch and wake-up signals.
func _add_pet(pet: Pet, symbol: String, wander_seed: int) -> void:
	pet.cell_size = cell_size
	pet.rng_seed = wander_seed
	pet.setup(level_data.find_cell(symbol), is_wall, vacuum)
	pet.caught_bot.connect(func() -> void: battery.catch_hit(_elapsed))
	pet.woke_up.connect(pet_woke_up.emit.bind(pet))
	pets.append(pet)


## Places the maze under the HUD band and above the steering pad (story-013), centred sideways,
## and scales it down (never up) when it would not fit between them. Everything in the level
## shrinks together, so gameplay still works in tile units; the HUD reads `position` and `scale`.
func _fit_to_screen(size: Vector2i) -> void:
	var screen: Vector2 = get_viewport_rect().size
	var top: float = float(maze_top_margin) + hud.get_safe_shift()
	var room: Vector2 = Vector2(screen.x, screen.y - top - hud.get_bottom_reserve())
	var maze: Vector2 = Vector2(size * cell_size)
	var fit: float = minf(1.0, minf(room.x / maze.x, room.y / maze.y))
	scale = Vector2.ONE * fit
	position = Vector2((screen.x - maze.x * fit) * 0.5, top)


## Places the maze again, e.g. after the phone's safe-area insets changed (they can read zero while the
## game starts). Nothing moves when the insets are unchanged.
func refit_to_screen() -> void:
	_fit_to_screen(level_data.get_size())


func _process(delta: float) -> void:
	if _ended:
		return
	_elapsed += delta
	battery.update(_elapsed, vacuum.is_moving())
	vacuum.speed_multiplier = _powerups.effects.get_speed_multiplier()
	var blink_dim: bool = battery.is_invulnerable() and not battery.is_empty() \
			and floori(_elapsed / _active_battery_config.blink_interval_seconds) % 2 == 0
	vacuum.modulate.a = _active_battery_config.blink_dim_alpha if blink_dim else 1.0


## True for a tile the bot and the pets cannot enter: a wall (tiles outside the maze count as
## walls) or a door that is still closed.
func is_wall(cell: Vector2i) -> bool:
	return level_data.is_wall(cell) or door_state.is_closed(cell)


## Ends the level once: freezes the bot and every pet, rates the run and emits the matching signal.
func _finish(won: bool) -> void:
	if _ended:
		return
	_ended = true
	vacuum.set_physics_process(false)
	for pet: Pet in pets:
		pet.set_physics_process(false)
	_steering.set_process_input(false)
	vacuum.modulate.a = 1.0
	var result: LevelResult = LevelResult.new()
	result.level_id = level_data.id
	result.won = won
	result.cleaned_fraction = _spawner.progress.get_cleaned_fraction()
	result.best_combo = best_combo
	result.score = _spawner.progress.score
	result.bars_left = battery.get_bars()
	result.caught_out = battery.is_caught_out()
	result.stars = StarRating.compute(result.cleaned_fraction, result.best_combo, result.bars_left, won, level_data)
	if won:
		level_won.emit(result)
	else:
		level_failed.emit(result)


func _on_mess_picked_up(_mess_type: MessType, combo_count: int) -> void:
	best_combo = maxi(best_combo, combo_count)


## Power-ups first, so a fresh Dual Brushes pickup already sweeps the tile it was picked up on.
func _on_cell_entered(cell: Vector2i) -> void:
	var switch_colour: int = level_data.switch_colour(cell)
	if switch_colour != -1:
		door_state.open_colour(switch_colour)
	_powerups.collect_at(cell)
	_spawner.collect_at(cell)
	var reach: int = _powerups.effects.get_pickup_reach()
	if reach > 0:
		_spawner.collect_beside(cell, vacuum.get_heading(), reach, is_wall)
	# Hazards last: the tile's mess is already picked up when a tangle freezes the bot here. A pickup
	# that just won the level has ended it: no tangle or slide after the win.
	if _ended:
		return
	if not floor_hazards.is_spill(cell):
		vacuum.end_slide()
	floor_hazards.step_on(cell)


func _on_sock_hit(cell: Vector2i) -> void:
	_tangled_cell = cell
	vacuum.tangle(hazard_config.tangle_seconds)
	sock_tangled.emit(cell)


func _on_spill_entered(cell: Vector2i) -> void:
	if vacuum.is_sliding():
		return
	vacuum.begin_slide(hazard_config.slide_speed_tiles_per_second)
	spill_slid.emit(cell)

