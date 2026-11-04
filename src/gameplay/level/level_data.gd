class_name LevelData
extends Resource
## One level as data: the maze layout, the mess mix, the power-up / pet / dock / start
## placements, and the star targets. Adding a level means adding a .tres of this type.
##
## Layout legend (one character per tile, rows top to bottom, all rows the same length):
##   '#' wall      '.' floor      'S' bot start      'D' dock      'P' pet start (floor)
##   'W' Super Wheels pickup      'B' Dual Brushes pickup
## Mess goes on every '.' and 'P' tile (never on S, D, W or B). Which type lands where is
## drawn from the weighted `mess_types` mix with `mess_seed`, so a level always fills the same way.
## `validate()` is the one place a level is checked; call it when a level is loaded.
## Implements: design/game-brief.md MVP feature 5; story-005-levels-stars-scoring.

const WALL: String = "#"
const FLOOR: String = "."
const START: String = "S"
const DOCK: String = "D"
const PET: String = "P"
const SUPER_WHEELS: String = "W"
const DUAL_BRUSHES: String = "B"
const SYMBOLS: String = "#.SDPWB"
const APPLIANCE_KINDS: Array[StringName] = [&"hob", &"sink", &"fridge"]
const DIRECTIONS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]

## Stable identifier, e.g. &"kitchen_01". Keys the best-stars store.
@export var id: StringName
## Name shown on the level select, e.g. "Kitchen 1".
@export var display_name: String
## Maze rows, see the legend above.
@export var layout: PackedStringArray = PackedStringArray()

@export_group("Mess")
## The mess types used in this level (any number, any order).
@export var mess_types: Array[MessType] = []
## Relative weight of each entry of `mess_types`, same order (a 2 shows up twice as often as a 1).
@export var mess_weights: PackedInt32Array = PackedInt32Array()
## Floor tiles per run of one mess type, in row-major order (runs make colour chains possible).
@export_range(1, 12) var mess_run_length: int = 2
## Seed for the mess fill. The same seed and layout always give the same mess.
@export var mess_seed: int = 1

@export_group("Placements")
## The pickup placed on every 'W' tile.
@export var super_wheels: PowerUpConfig
## The pickup placed on every 'B' tile.
@export var dual_brushes: PowerUpConfig
## Wander seed of the pet that starts on the 'P' tile.
@export var pet_seed: int = 1
## Optional battery tuning for this level. Null uses the level scene's default battery.
@export var battery_config: BatteryConfig

@export_group("Room look")
## Appliance walls: each entry is {"cell": Vector2i, "kind": StringName} with kind "hob", "sink"
## or "fridge". The cell must be a wall. Only the look reads this (story-009); collision ignores it.
@export var appliances: Array[Dictionary] = []

@export_group("Stars and coins")
## Cleaned share (0..1) needed for 1 star.
@export_range(0.0, 1.0, 0.01) var clean_one_star_fraction: float = 0.8
## Cleaned share (0..1) a win needs for 2 stars (1.0 = every piece).
@export_range(0.0, 1.0, 0.01) var clean_two_star_fraction: float = 1.0
## Best combo count needed (together with the battery target) for 3 stars.
@export_range(0, 200) var combo_target: int = 10
## Battery bars that must be left at the end (together with the combo target) for 3 stars.
@export_range(0, 12) var battery_bars_target: int = 3
## Coins awarded on a win for each star earned.
@export_range(0, 1000) var coins_per_star: int = 10


## Maze size in tiles: x = columns, y = rows.
func get_size() -> Vector2i:
	return Vector2i(0 if layout.is_empty() else layout[0].length(), layout.size())


## True for a wall tile; tiles outside the layout count as walls.
func is_wall(cell: Vector2i) -> bool:
	return _symbol_at(cell) == WALL


## The first tile marked `symbol` (use START, DOCK or PET: validation guarantees exactly one).
func find_cell(symbol: String) -> Vector2i:
	for y: int in layout.size():
		var x: int = layout[y].find(symbol)
		if x != -1:
			return Vector2i(x, y)
	return Vector2i(-1, -1)


## The appliance kind on each appliance wall tile (see `appliances`).
func get_appliance_cells() -> Dictionary[Vector2i, StringName]:
	var cells: Dictionary[Vector2i, StringName] = {}
	for entry: Dictionary in appliances:
		cells[entry.get("cell", Vector2i(-1, -1))] = entry.get("kind", &"")
	return cells


## Every pickup tile with the power-up that sits on it.
func get_power_up_cells() -> Dictionary[Vector2i, PowerUpConfig]:
	var cells: Dictionary[Vector2i, PowerUpConfig] = {}
	for y: int in layout.size():
		for x: int in layout[y].length():
			var cell: Vector2i = Vector2i(x, y)
			match _symbol_at(cell):
				SUPER_WHEELS:
					cells[cell] = super_wheels
				DUAL_BRUSHES:
					cells[cell] = dual_brushes
	return cells


## The mess type for every tile that holds mess, filled in row-major runs from the weighted mix.
func build_mess_plan() -> Dictionary[Vector2i, MessType]:
	var plan: Dictionary[Vector2i, MessType] = {}
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = mess_seed
	var total_weight: int = 0
	for weight: int in mess_weights:
		total_weight += weight
	var run_type: MessType = null
	var run_left: int = 0
	for y: int in layout.size():
		for x: int in layout[y].length():
			var cell: Vector2i = Vector2i(x, y)
			if not _holds_mess(cell):
				continue
			if run_left == 0:
				var roll: int = rng.randi_range(0, total_weight - 1)
				var index: int = 0
				while roll >= mess_weights[index]:
					roll -= mess_weights[index]
					index += 1
				run_type = mess_types[index]
				run_left = mess_run_length
			plan[cell] = run_type
			run_left -= 1
	return plan


## Checks the level and returns one readable message per problem (empty = valid): rows of
## equal length, only legend symbols, exactly one S, D and P, power-up configs for W / B,
## a usable mess mix, and every floor tile reachable from the start.
func validate() -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	if layout.is_empty():
		problems.append("%s: layout has no rows." % id)
		return problems
	var width: int = layout[0].length()
	for y: int in layout.size():
		if layout[y].length() != width:
			problems.append("%s: row %d is %d tiles wide, row 0 is %d (layout must be rectangular)." % [id, y, layout[y].length(), width])
		for x: int in layout[y].length():
			if not SYMBOLS.contains(layout[y][x]):
				problems.append("%s: unknown symbol '%s' at column %d, row %d." % [id, layout[y][x], x, y])
	if not problems.is_empty():
		return problems
	var all_tiles: String = "".join(layout)
	for symbol: String in [START, DOCK, PET]:
		if all_tiles.count(symbol) != 1:
			problems.append("%s: layout needs exactly one '%s' but has %d." % [id, symbol, all_tiles.count(symbol)])
	var appliance_cells: Dictionary[Vector2i, StringName] = get_appliance_cells()
	for cell: Vector2i in appliance_cells:
		if not is_wall(cell) or _symbol_at(cell) != WALL:
			problems.append("%s: appliance at %s is not on a wall tile." % [id, cell])
		if not APPLIANCE_KINDS.has(appliance_cells[cell]):
			problems.append("%s: appliance at %s has unknown kind '%s'." % [id, cell, appliance_cells[cell]])
	if all_tiles.contains(SUPER_WHEELS) and super_wheels == null:
		problems.append("%s: layout has a 'W' tile but super_wheels is not set." % id)
	if all_tiles.contains(DUAL_BRUSHES) and dual_brushes == null:
		problems.append("%s: layout has a 'B' tile but dual_brushes is not set." % id)
	if mess_types.is_empty() or mess_weights.size() != mess_types.size():
		problems.append("%s: mess_types (%d) and mess_weights (%d) must be the same non-zero length." % [id, mess_types.size(), mess_weights.size()])
	else:
		for weight: int in mess_weights:
			if weight <= 0:
				problems.append("%s: every mess weight must be above 0." % id)
				break
	if not problems.is_empty():
		return problems
	var mess_tiles: int = 0
	var floor_tiles: int = 0
	for y: int in layout.size():
		for x: int in layout[y].length():
			if not is_wall(Vector2i(x, y)):
				floor_tiles += 1
			if _holds_mess(Vector2i(x, y)):
				mess_tiles += 1
	if mess_tiles == 0:
		problems.append("%s: layout has no tile that can hold mess." % id)
	var reached: int = _count_reachable(find_cell(START))
	if reached != floor_tiles:
		problems.append("%s: %d of %d floor tiles cannot be reached from the start." % [id, floor_tiles - reached, floor_tiles])
	return problems


func _symbol_at(cell: Vector2i) -> String:
	if cell.y < 0 or cell.y >= layout.size() or cell.x < 0 or cell.x >= layout[cell.y].length():
		return WALL
	return layout[cell.y][cell.x]


func _holds_mess(cell: Vector2i) -> bool:
	var symbol: String = _symbol_at(cell)
	return symbol == FLOOR or symbol == PET


## Number of non-wall tiles connected to `from` (four-way flood fill).
func _count_reachable(from: Vector2i) -> int:
	var seen: Dictionary[Vector2i, bool] = {from: true}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var here: Vector2i = queue.pop_back()
		for dir: Vector2i in DIRECTIONS:
			var next_cell: Vector2i = here + dir
			if not seen.has(next_cell) and not is_wall(next_cell):
				seen[next_cell] = true
				queue.append(next_cell)
	return seen.size()
