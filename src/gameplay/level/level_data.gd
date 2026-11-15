class_name LevelData
extends Resource
## One level as data: the maze layout, the mess mix, the power-up / pet / dock / start
## placements, and the star targets. Adding a level means adding a .tres of this type.
##
## Layout legend (one character per tile, rows top to bottom, all rows the same length):
##   '#' wall      '.' floor      'S' bot start      'D' dock      'P' cat start (floor)      'G' dog start (floor)
## A level has at least one pet: one 'P' (the cat), one 'G' (the dog, story-018), or both.
##   'W' Super Wheels pickup      'B' Dual Brushes pickup
##   '1' '2' '3' doors (closed until opened)      'a' 'b' 'c' their switches (pairs 1/a, 2/b, 3/c)
## A door blocks like a wall until the bot rolls over a switch of its colour; then every door of that
## colour is floor for the rest of the level. Doors and switches never hold mess.
##   'x' sock (tangles the bot for a moment, then is gone)      '~' spill (the bot slides over it)
## Socks and spills are floor for reachability (the bot can cross a sock, and a spill only delays
## steering, it never closes a tile off) and never hold mess.
## Mess goes on every '.', 'P' and 'G' tile (never on S, D, W, B, doors or switches). Which type lands where is
## drawn from the weighted `mess_types` mix with `mess_seed`, so a level always fills the same way.
## `validate()` is the one place a level is checked; call it when a level is loaded.
## Implements: design/game-brief.md MVP feature 5 + Phase 2 item 4; story-005-levels-stars-scoring, story-016-doors-and-switches, story-017-socks-and-spills, story-018-living-room, story-019-kids-room.

const WALL: String = "#"
const FLOOR: String = "."
const START: String = "S"
const DOCK: String = "D"
const PET: String = "P"
## The dog's start tile (D is taken by the dock).
const DOG: String = "G"
const SUPER_WHEELS: String = "W"
const DUAL_BRUSHES: String = "B"
## Door symbols, one per colour pair: the position in the string is the colour index.
const DOORS: String = "123"
## Switch symbols, same order as `DOORS` (switch `SWITCHES[i]` opens the doors `DOORS[i]`).
const SWITCHES: String = "abc"
## Floor hazards: a sock tile and a spill tile.
const SOCK: String = "x"
const SPILL: String = "~"
const SYMBOLS: String = "#.SDPGWB123abcx~"
## Wall furniture kinds the look can draw: the Kitchen appliances, the Living Room furniture (story-018), then the Kids' Room
## furniture (story-019; the bookshelf is shared with the Living Room).
const APPLIANCE_KINDS: Array[StringName] = [&"hob", &"sink", &"fridge", &"sofa", &"tv", &"bookshelf", &"plant", &"bed", &"toybox", &"desk"]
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
## Wander seed of the cat that starts on the 'P' tile.
@export var pet_seed: int = 1
## Wander (and nap timing) seed of the dog that starts on the 'G' tile.
@export var dog_seed: int = 2
## Optional battery tuning for this level. Null uses the level scene's default battery.
@export var battery_config: BatteryConfig

@export_group("Room look")
## Appliance walls: each entry is {"cell": Vector2i, "kind": StringName} with a kind from
## `APPLIANCE_KINDS` (hob, sink, fridge, sofa, tv, bookshelf, plant, bed, toybox, desk). The cell must be a wall. Only the look reads this (story-009); collision ignores it.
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


## Colour index (0..2) of the door on `cell`, or -1 when it is not a door.
func door_colour(cell: Vector2i) -> int:
	return DOORS.find(_symbol_at(cell))


## Colour index (0..2) of the switch on `cell`, or -1 when it is not a switch.
func switch_colour(cell: Vector2i) -> int:
	return SWITCHES.find(_symbol_at(cell))


## Every door tile with its colour index.
func get_door_cells() -> Dictionary[Vector2i, int]:
	return _colour_cells(true)


## Every switch tile with its colour index.
func get_switch_cells() -> Dictionary[Vector2i, int]:
	return _colour_cells(false)


## Every tile marked as a sock.
func get_sock_cells() -> Array[Vector2i]:
	return _cells_of(SOCK)


## Every tile marked as a spill.
func get_spill_cells() -> Array[Vector2i]:
	return _cells_of(SPILL)


## True when the layout has at least one tile marked `symbol`.
func has_symbol(symbol: String) -> bool:
	for row: String in layout:
		if row.contains(symbol):
			return true
	return false


## The first tile marked `symbol` (use START, DOCK, PET or DOG: validation allows at most one of each).
## Returns (-1, -1) when there is none.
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
## equal length, only legend symbols, exactly one S and D, at most one P and one G with at least
## one of them, power-up configs for W / B,
## a usable mess mix, a switch for every door colour and a door for every switch colour, and
## every non-wall tile reachable from the start once the switches are used in a workable order
## (so no switch sits behind its own door).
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
	for symbol: String in [START, DOCK]:
		if all_tiles.count(symbol) != 1:
			problems.append("%s: layout needs exactly one '%s' but has %d." % [id, symbol, all_tiles.count(symbol)])
	var cats: int = all_tiles.count(PET)
	var dogs: int = all_tiles.count(DOG)
	if cats > 1:
		problems.append("%s: layout has %d cats ('%s'); at most one is allowed." % [id, cats, PET])
	if dogs > 1:
		problems.append("%s: layout has %d dogs ('%s'); at most one is allowed." % [id, dogs, DOG])
	if cats == 0 and dogs == 0:
		problems.append("%s: layout has no pet; add a cat ('%s'), a dog ('%s') or both." % [id, PET, DOG])
	var appliance_cells: Dictionary[Vector2i, StringName] = get_appliance_cells()
	for cell: Vector2i in appliance_cells:
		if not is_wall(cell) or _symbol_at(cell) != WALL:
			problems.append("%s: appliance at %s is not on a wall tile." % [id, cell])
		if not APPLIANCE_KINDS.has(appliance_cells[cell]):
			problems.append("%s: appliance at %s has unknown kind '%s'." % [id, cell, appliance_cells[cell]])
	for colour: int in DOORS.length():
		var doors: int = all_tiles.count(DOORS[colour])
		var switches: int = all_tiles.count(SWITCHES[colour])
		if doors > 0 and switches == 0:
			problems.append("%s: door '%s' has no switch '%s' to open it." % [id, DOORS[colour], SWITCHES[colour]])
		if switches > 0 and doors == 0:
			problems.append("%s: switch '%s' has no door '%s' to open." % [id, SWITCHES[colour], DOORS[colour]])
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
		problems.append("%s: %d of %d floor tiles cannot be reached from the start (with doors, a switch may sit behind its own door)." % [id, floor_tiles - reached, floor_tiles])
	return problems


func _symbol_at(cell: Vector2i) -> String:
	if cell.y < 0 or cell.y >= layout.size() or cell.x < 0 or cell.x >= layout[cell.y].length():
		return WALL
	return layout[cell.y][cell.x]


func _holds_mess(cell: Vector2i) -> bool:
	var symbol: String = _symbol_at(cell)
	return symbol == FLOOR or symbol == PET or symbol == DOG


## Every tile marked `symbol`, row by row.
func _cells_of(symbol: String) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y: int in layout.size():
		for x: int in layout[y].length():
			if layout[y][x] == symbol:
				cells.append(Vector2i(x, y))
	return cells


## Every tile of the door (or switch) symbols with its colour index.
func _colour_cells(doors: bool) -> Dictionary[Vector2i, int]:
	var cells: Dictionary[Vector2i, int] = {}
	for y: int in layout.size():
		for x: int in layout[y].length():
			var cell: Vector2i = Vector2i(x, y)
			var colour: int = door_colour(cell) if doors else switch_colour(cell)
			if colour != -1:
				cells[cell] = colour
	return cells


## Number of non-wall tiles the bot can reach from `from` (four-way flood fill) when every door
## starts closed and a switch it rolls over opens its colour. Repeats until no new colour opens.
func _count_reachable(from: Vector2i) -> int:
	var opened: Dictionary[int, bool] = {}
	while true:
		var seen: Dictionary[Vector2i, bool] = {from: true}
		var queue: Array[Vector2i] = [from]
		var opened_one: bool = false
		while not queue.is_empty():
			var here: Vector2i = queue.pop_back()
			var colour: int = switch_colour(here)
			if colour != -1 and not opened.has(colour):
				opened[colour] = true
				opened_one = true
			for dir: Vector2i in DIRECTIONS:
				var next_cell: Vector2i = here + dir
				var door: int = door_colour(next_cell)
				if not seen.has(next_cell) and not is_wall(next_cell) and (door == -1 or opened.has(door)):
					seen[next_cell] = true
					queue.append(next_cell)
		if not opened_one:
			return seen.size()
	return 0
