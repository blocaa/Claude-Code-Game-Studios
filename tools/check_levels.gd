extends SceneTree
## Level check for the Kitchen, Living Room and Kids' Room levels (story-014-open-plan-kitchen, story-018-living-room,
## story-019-kids-room). Levels are checked in room order (every kitchen_*, then every living_*, then every kids_*; each
## room's levels by name), so every level, and so each room's first, must have more floor than the one before it. It also prints whether a level has the cat (P) and the dog (G). Run it with:
##   godot --headless --path . -s res://tools/check_levels.gd
## For every `kitchen_*.tres`, `living_*.tres` and `kids_*.tres` it reports the size, floor and mess counts, and checks that the level
## passes `LevelData.validate()` (every floor tile, the dock, the pet and the power-ups are reachable
## from the start), has no dead end longer than the room's limit, and (for the first open rooms) that
## most floor tiles have three or four open neighbours. It also reports the tile size on a 540x960
## screen with the steering pad, and how many door colours it has (story-016: doors and switches
## count as open tiles here; `validate()` checks they can really be opened in some order) and how many socks
## and spills it holds (story-017: both are floor here, since the bot can cross a sock and a spill never
## closes a tile off, so every level that was winnable stays winnable). Exit code 1 if any level has a problem; it only reports, it never
## judges anything it was not told to.

const LEVEL_DIR: String = "res://assets/data/levels/"
## File-name prefixes of the rooms' levels, in the order the rooms are played (and so in the order checked).
const ROOM_PREFIXES: PackedStringArray = ["kitchen_", "living_", "kids_"]
## Kitchen 1-2 are the open rooms: dead ends of one tile at most, and most tiles open on 3+ sides.
const OPEN_ROOM_COUNT: int = 2
const OPEN_ROOM_MAX_DEAD_END: int = 1
const MAX_DEAD_END: int = 2
const OPEN_SHARE_MIN: float = 0.5
## Smallest tile (px) the room may be drawn at. The screen numbers mirror the level scene; the
## space under the room comes from the HUD theme (pad + its margins), as `Hud.get_bottom_reserve`.
const MIN_TILE_PX: float = 40.0
const SCREEN: Vector2 = Vector2(540.0, 960.0)
const CELL_SIZE: float = 48.0
const MAZE_TOP: float = 232.0


func _init() -> void:
	var files: PackedStringArray = DirAccess.get_files_at(LEVEL_DIR)
	var names: Array[String] = []
	for prefix: String in ROOM_PREFIXES:
		var room_names: Array[String] = []
		for file: String in files:
			if file.begins_with(prefix) and file.ends_with(".tres"):
				room_names.append(file)
		room_names.sort()
		names.append_array(room_names)
	var look: HudTheme = HudTheme.shared()
	var pad_reserve: float = look.pad_diameter + look.pad_bottom_margin + look.pad_board_gap
	var failed: bool = false
	var previous_floor: int = 0
	for index: int in names.size():
		var level: LevelData = load(LEVEL_DIR + names[index]) as LevelData
		var problems: PackedStringArray = level.validate()
		var size: Vector2i = level.get_size()
		var cells: Array[Vector2i] = _floor_cells(level)
		var open_share: float = _open_share(level, cells)
		var dead_end: int = _longest_dead_end(level, cells)
		var tile: float = CELL_SIZE * minf(1.0, minf(SCREEN.x / (size.x * CELL_SIZE), (SCREEN.y - MAZE_TOP - pad_reserve) / (size.y * CELL_SIZE)))
		var limit: int = OPEN_ROOM_MAX_DEAD_END if index < OPEN_ROOM_COUNT else MAX_DEAD_END
		if dead_end > limit:
			problems.append("%s: a dead end %d tiles long (limit %d)." % [level.id, dead_end, limit])
		if index < OPEN_ROOM_COUNT and open_share < OPEN_SHARE_MIN:
			problems.append("%s: only %d%% of floor tiles are open on 3+ sides (need %d%%)." % [level.id, roundi(open_share * 100.0), roundi(OPEN_SHARE_MIN * 100.0)])
		if tile < MIN_TILE_PX:
			problems.append("%s: tiles draw at %.1f px (need %d)." % [level.id, tile, roundi(MIN_TILE_PX)])
		if cells.size() <= previous_floor:
			problems.append("%s: %d floor tiles is not more than the level before (%d)." % [level.id, cells.size(), previous_floor])
		previous_floor = cells.size()
		var door_colours: Dictionary[int, bool] = {}
		var door_cells: Dictionary[Vector2i, int] = level.get_door_cells()
		for door_cell: Vector2i in door_cells:
			door_colours[door_cells[door_cell]] = true
		print("%s: %dx%d floor=%d open3+=%d%% deadend=%d tile=%.1fpx door_colours=%d socks=%d spills=%d cat=%d dog=%d battery_target=%d %s" % [
				level.id, size.x, size.y, cells.size(), roundi(open_share * 100.0), dead_end, tile, door_colours.size(),
				level.get_sock_cells().size(), level.get_spill_cells().size(), 1 if level.has_symbol(LevelData.PET) else 0,
				1 if level.has_symbol(LevelData.DOG) else 0, level.battery_bars_target, "ok" if problems.is_empty() else "PROBLEMS"])
		for problem: String in problems:
			print("  PROBLEM: " + problem)
			failed = true
	print("levels checked: %d" % names.size())
	quit(1 if failed else 0)


func _floor_cells(level: LevelData) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var size: Vector2i = level.get_size()
	for y: int in size.y:
		for x: int in size.x:
			if not level.is_wall(Vector2i(x, y)):
				cells.append(Vector2i(x, y))
	return cells


func _open_neighbours(level: LevelData, cell: Vector2i) -> int:
	var open: int = 0
	for dir: Vector2i in LevelData.DIRECTIONS:
		if not level.is_wall(cell + dir):
			open += 1
	return open


func _open_share(level: LevelData, cells: Array[Vector2i]) -> float:
	var open: int = 0
	for cell: Vector2i in cells:
		if _open_neighbours(level, cell) >= 3:
			open += 1
	return float(open) / float(cells.size())


## Length of the longest run of tiles that ends in a one-way tile, counted back to the first
## junction (a tile with three or more open sides).
func _longest_dead_end(level: LevelData, cells: Array[Vector2i]) -> int:
	var longest: int = 0
	for start: Vector2i in cells:
		if _open_neighbours(level, start) != 1:
			continue
		var length: int = 1
		var previous: Vector2i = Vector2i(-1000, -1000)
		var current: Vector2i = start
		while true:
			var next_cell: Vector2i = Vector2i(-1000, -1000)
			for dir: Vector2i in LevelData.DIRECTIONS:
				var candidate: Vector2i = current + dir
				if not level.is_wall(candidate) and candidate != previous:
					next_cell = candidate
					break
			if next_cell.x == -1000 or _open_neighbours(level, next_cell) >= 3:
				break
			length += 1
			previous = current
			current = next_cell
		longest = maxi(longest, length)
	return longest
