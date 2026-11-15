class_name RoomView
extends Node2D
## How a room looks: the backdrop, a `TileMapLayer` floor, rounded toy-block walls built from
## straight / outer-corner / inner-corner pieces, faint appliance symbols, the clean-floor
## sparkles and the level-clear glow. Pure presentation: it reads a `LevelData` (the grid stays
## the source of truth for collision) and is told about cleaned tiles by the level, which relays
## `RoomProgress.tile_cleaned` and the win. Gameplay never calls into it.
##
## Walls use a dual grid: one tile per corner between four maze cells (half a cell off), picked by
## which of the four cells are walls. The piece art is authored in grey and tinted by
## `RoomLookConfig.get_wall_tint()`. Each family of pieces is packed into one runtime atlas so the
## floor and the walls cost a handful of draw calls, not one per tile.
## Doors and switches (story-016) are drawn as sprites on top of the floor; `open_doors` slides a
## colour's doors away and presses its switches (instantly under `reduce_motion`).
## Floor hazards (story-017): a puddle sprite per spill tile and a sock sprite per sock tile; `poof_sock`
## shrinks a sock away with a few sparkles (instantly under `reduce_motion`).
## Implements: design/art/art-bible.md sections 2, 4, 6; story-009-kitchen-room-look, story-016-doors-and-switches, story-017-socks-and-spills.

## Side of one exported tile texture in pixels (48 px logical at the 3x export).
const TEXTURE_PX: int = 144
const ATLAS_COLUMNS: int = 4
## Wall pieces by name; the PNG is `env_wall_<name>.png`. Inner = floor in that corner, outer = wall in it.
const WALL_PIECES: PackedStringArray = [
	"fill", "straight_n", "straight_e", "straight_s", "straight_w",
	"outer_nw", "outer_ne", "outer_se", "outer_sw",
	"inner_nw", "inner_ne", "inner_se", "inner_sw",
]
## Floor tiles: three scuffed variants, then the clean one; `<RoomLookConfig.floor_prefix><name>.png`.
const FLOOR_PIECES: PackedStringArray = ["dirty_a", "dirty_b", "dirty_c", "clean"]
const FLOOR_DIRTY_VARIANTS: int = 3
## Appliance kinds that have a symbol; `env_symbol_<kind>.png`. Every kind needs its PNG (the atlas loads
## them all): Kitchen appliances, the Living Room furniture (story-018), then the Kids' Room furniture (story-019).
const SYMBOL_KINDS: PackedStringArray = ["hob", "sink", "fridge", "sofa", "tv", "bookshelf", "plant", "bed", "toybox", "desk"]
## The drawn symbol of each door / switch colour pair, by colour index: `env_door_<shape>.png` and
## `env_switch_<shape>.png`. The shape tells the pairs apart when colour does not.
const PAIR_SHAPES: PackedStringArray = ["circle", "triangle", "square"]

## When true, doors open and switches press at once, with no slide or sink animation.
var reduce_motion: bool = false

var _config: RoomLookConfig
var _data: LevelData
var _cell_size: int = 48
var _floor: TileMapLayer
var _glints: _GlintLayer
var _glow: Sprite2D
var _cleaned: Dictionary[Vector2i, bool] = {}
## Cleaned tiles that may glint (tiles with no mess to clean start clean but never glint).
var _glint_cells: Array[Vector2i] = []
var _sparkles: Array[Dictionary] = []
var _glint_timer: float = 0.0
var _won: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _redraw_pending: bool = false
var _theme: HudTheme
var _layer_scale: float = 1.0
## Door and switch sprites by colour index.
var _door_sprites: Dictionary[int, Array] = {}
var _switch_sprites: Dictionary[int, Array] = {}
## Sock sprites by tile.
var _sock_sprites: Dictionary[Vector2i, Sprite2D] = {}


## Builds the view. `mess_cells` are the tiles that start dirty (every other floor tile starts
## clean); `backdrop_bottom` is the screen y where the backdrop stops (the HUD is Cream pills over it, no strip).
## Call once, after adding the view to the tree.
func setup(level_data: LevelData, cell_size: int, config: RoomLookConfig, mess_cells: Dictionary[Vector2i, MessType], backdrop_bottom: float) -> void:
	_data = level_data
	_cell_size = cell_size
	_config = config
	_rng.seed = level_data.mess_seed
	z_index = -20
	_theme = HudTheme.shared()
	var layer_scale: float = float(cell_size) / float(TEXTURE_PX)
	_layer_scale = layer_scale
	var size: Vector2i = level_data.get_size()
	_add_backdrop(backdrop_bottom)
	_floor = _make_layer(_build_floor_set(), Vector2.ZERO, layer_scale, 0)
	for y: int in size.y:
		for x: int in size.x:
			var cell: Vector2i = Vector2i(x, y)
			if level_data.is_wall(cell):
				# Floor under the wall too, so the backdrop never shows through a rounded wall corner.
				# Dirty tone (most of the floor is dirty); `show_cleared` turns it clean with the rest.
				_floor.set_cell(cell, 0, _floor_coords(cell))
				continue
			if mess_cells.has(cell):
				_floor.set_cell(cell, 0, _floor_coords(cell))
			else:
				_cleaned[cell] = true
				_floor.set_cell(cell, 0, _clean_coords())
	var wall_set: TileSet = _build_wall_set()
	var half_cell: Vector2 = Vector2(cell_size, cell_size) * 0.5
	var walls_a: TileMapLayer = _make_layer(wall_set, -half_cell, layer_scale, 1)
	var walls_b: TileMapLayer = _make_layer(wall_set, -half_cell, layer_scale, 1)
	_build_walls(walls_a, walls_b)
	var symbols: TileMapLayer = _make_layer(_build_symbol_set(), Vector2.ZERO, layer_scale, 2)
	var appliances: Dictionary[Vector2i, StringName] = level_data.get_appliance_cells()
	for cell: Vector2i in appliances:
		var index: int = SYMBOL_KINDS.find(String(appliances[cell]))
		if index != -1:
			symbols.set_cell(cell, 0, _atlas_coords(index))
	for cell: Vector2i in level_data.get_spill_cells():
		_add_hazard_sprite(cell, "env_hazard_spill.png", 1)
	for cell: Vector2i in level_data.get_sock_cells():
		_sock_sprites[cell] = _add_hazard_sprite(cell, "env_hazard_sock.png", 2)
	_add_pair_sprites(level_data.get_switch_cells(), "env_switch_", _switch_sprites, 1, true)
	_add_pair_sprites(level_data.get_door_cells(), "env_door_", _door_sprites, 2, false)
	_add_glow(Vector2(size.x * cell_size, size.y * cell_size))
	_glints = _GlintLayer.new()
	_glints.z_index = 4
	_glints.sparkles = _sparkles
	_glints.color = config.sparkle_color
	add_child(_glints)


func _process(delta: float) -> void:
	if _config == null:
		return
	var finished: bool = false
	for i: int in range(_sparkles.size() - 1, -1, -1):
		_sparkles[i]["age"] = float(_sparkles[i]["age"]) + delta
		if float(_sparkles[i]["age"]) >= float(_sparkles[i]["life"]):
			_sparkles.remove_at(i)
			finished = true
	if not _glint_cells.is_empty():
		_glint_timer -= delta
		if _glint_timer <= 0.0:
			var gap: float = _config.glint_interval_seconds * _rng.randf_range(0.5, 1.5)
			_glint_timer = gap / (_config.win_glint_speedup if _won else 1.0)
			_add_sparkle(_glint_cells[_rng.randi_range(0, _glint_cells.size() - 1)], _config.sparkle_size_px * _config.glint_size_fraction)
	if finished or not _sparkles.is_empty() or _redraw_pending:
		_redraw_pending = false
		_glints.queue_redraw()


## Turns `cell` clean: its scuffs go, it takes the lighter clean tone and shows one sparkle.
## Does nothing for a tile that is already clean or is a wall.
func mark_cleaned(cell: Vector2i) -> void:
	if _cleaned.has(cell) or _data.is_wall(cell):
		return
	_cleaned[cell] = true
	_glint_cells.append(cell)
	_floor.set_cell(cell, 0, _clean_coords())
	_add_sparkle(cell, _config.sparkle_size_px)


## The level is won: the whole floor turns clean, warms to the golden clear mood and sparkles.
func show_cleared() -> void:
	if _won:
		return
	_won = true
	var size: Vector2i = _data.get_size()
	for y: int in size.y:
		for x: int in size.x:
			var cell: Vector2i = Vector2i(x, y)
			if _data.is_wall(cell):
				_floor.set_cell(cell, 0, _clean_coords())
				continue
			if not _glint_cells.has(cell):
				_glint_cells.append(cell)
			_cleaned[cell] = true
			_floor.set_cell(cell, 0, _clean_coords())
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(_floor, "modulate", _config.win_floor_tint, _config.win_tween_seconds)
	tween.tween_property(_glow, "modulate:a", 1.0, _config.win_tween_seconds)
	for i: int in _config.win_sparkle_count:
		_add_sparkle(_glint_cells[_rng.randi_range(0, _glint_cells.size() - 1)], _config.sparkle_size_px)


## The doors of `colour_index` slide away (over `HudTheme.door_open_seconds`, then they are gone and
## the floor shows) with a few sparkles over `cells`, and the switches of that colour show pressed.
func open_doors(colour_index: int, cells: Array[Vector2i]) -> void:
	for cell: Vector2i in cells:
		for i: int in _theme.door_sparkle_count:
			_add_sparkle(cell, _config.sparkle_size_px)
	for sprite: Sprite2D in _door_sprites.get(colour_index, []):
		if reduce_motion:
			sprite.queue_free()
			continue
		# Slide into the wall line: shrink along the axis the door sits in, pinned to one edge.
		var cell: Vector2i = sprite.get_meta("cell")
		var along_x: bool = _data.is_wall(cell + Vector2i.LEFT) and _data.is_wall(cell + Vector2i.RIGHT)
		var tween: Tween = sprite.create_tween()
		tween.tween_property(sprite, "scale:x" if along_x else "scale:y", 0.0, _theme.door_open_seconds)
		tween.tween_callback(sprite.queue_free)
	_door_sprites.erase(colour_index)
	for sprite: Sprite2D in _switch_sprites.get(colour_index, []):
		var pressed_scale: Vector2 = Vector2.ONE * _layer_scale * _theme.switch_pressed_scale
		if reduce_motion:
			sprite.scale = pressed_scale
			sprite.modulate = _theme.switch_pressed_tint
			continue
		var tween: Tween = sprite.create_tween().set_parallel(true)
		tween.tween_property(sprite, "scale", pressed_scale, _theme.switch_press_seconds)
		tween.tween_property(sprite, "modulate", _theme.switch_pressed_tint, _theme.switch_press_seconds)


## The sock on `cell` shrinks away with a few sparkles; instant (no sparkles) under reduced motion.
## Does nothing when the tile has no sock sprite.
func poof_sock(cell: Vector2i) -> void:
	var sprite: Sprite2D = _sock_sprites.get(cell)
	if sprite == null:
		return
	_sock_sprites.erase(cell)
	if reduce_motion:
		sprite.queue_free()
		return
	for i: int in _theme.sock_poof_sparkle_count:
		_add_sparkle(cell, _config.sparkle_size_px)
	var tween: Tween = sprite.create_tween()
	tween.tween_property(sprite, "scale", Vector2.ZERO, _theme.sock_poof_seconds)
	tween.tween_callback(sprite.queue_free)


## A centred sprite of `file_name` in the middle of `cell` (a sock or a puddle).
func _add_hazard_sprite(cell: Vector2i, file_name: String, z: int) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = load(_config.texture_dir + file_name) as Texture2D
	sprite.position = (Vector2(cell) + Vector2(0.5, 0.5)) * float(_cell_size)
	sprite.scale = Vector2.ONE * _layer_scale
	sprite.z_index = z
	add_child(sprite)
	return sprite


## One sprite per door (or switch) tile, filed under its colour index in `store`. A `centered`
## sprite scales about its middle (a switch sinking); the others about their top-left corner.
func _add_pair_sprites(cells: Dictionary[Vector2i, int], prefix: String, store: Dictionary[int, Array], z: int, centered: bool) -> void:
	var corner_to_middle: Vector2 = Vector2.ONE * float(_cell_size) * 0.5 if centered else Vector2.ZERO
	for cell: Vector2i in cells:
		var colour: int = cells[cell]
		var sprite: Sprite2D = Sprite2D.new()
		sprite.texture = load(_config.texture_dir + prefix + PAIR_SHAPES[colour] + ".png") as Texture2D
		sprite.centered = centered
		sprite.position = Vector2(cell) * float(_cell_size) + corner_to_middle
		sprite.scale = Vector2.ONE * _layer_scale
		sprite.z_index = z
		sprite.set_meta("cell", cell)
		add_child(sprite)
		if not store.has(colour):
			store[colour] = []
		store[colour].append(sprite)


## Starts a sparkle at a spot inside `cell`, unless the pool is full.
func _add_sparkle(cell: Vector2i, half_size: float) -> void:
	if _sparkles.size() >= _config.max_sparkles:
		return
	var jitter: Vector2 = Vector2(_rng.randf_range(-0.25, 0.25), _rng.randf_range(-0.25, 0.25)) * float(_cell_size)
	_sparkles.append({
		"pos": (Vector2(cell) + Vector2(0.5, 0.5)) * float(_cell_size) + jitter,
		"age": 0.0,
		"life": _config.sparkle_life_seconds,
		"size": half_size,
	})
	_redraw_pending = true


func _add_backdrop(bottom: float) -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.color = _config.background_color
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.z_index = -1
	add_child(backdrop)
	backdrop.global_position = Vector2(-4000.0, -4000.0)
	# The level may be scaled down to fit the screen (story-013); size is in local units.
	backdrop.size = Vector2(8540.0, 4000.0 + bottom) / get_global_transform().get_scale()


func _add_glow(maze_pixels: Vector2) -> void:
	var gradient: Gradient = Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	gradient.colors = PackedColorArray([
		Color(_config.win_glow_color, _config.win_glow_alpha),
		Color(_config.win_glow_color, 0.0),
	])
	var texture: GradientTexture2D = GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 128
	texture.height = 128
	texture.fill = GradientTexture2D.FILL_LINEAR
	texture.fill_from = Vector2(0.0, 0.0)
	texture.fill_to = Vector2(1.0, 1.0)
	_glow = Sprite2D.new()
	_glow.texture = texture
	_glow.centered = false
	_glow.scale = maze_pixels / 128.0
	_glow.z_index = 3
	_glow.modulate.a = 0.0
	var material: CanvasItemMaterial = CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = material
	add_child(_glow)


func _make_layer(tile_set: TileSet, offset: Vector2, layer_scale: float, z: int) -> TileMapLayer:
	var layer: TileMapLayer = TileMapLayer.new()
	layer.tile_set = tile_set
	layer.position = offset
	layer.scale = Vector2(layer_scale, layer_scale)
	layer.z_index = z
	add_child(layer)
	return layer


## A tile set whose tiles are `TEXTURE_PX` squares (the layer is scaled down to the cell size).
func _new_tile_set() -> TileSet:
	var tile_set: TileSet = TileSet.new()
	tile_set.tile_size = Vector2i(TEXTURE_PX, TEXTURE_PX)
	return tile_set


func _build_floor_set() -> TileSet:
	var tile_set: TileSet = _new_tile_set()
	var tones: Array[Color] = [_config.floor_color, _config.floor_color, _config.floor_color, _config.get_clean_tone()]
	_add_atlas(tile_set, _config.floor_prefix, FLOOR_PIECES, tones)
	return tile_set


func _build_wall_set() -> TileSet:
	var tile_set: TileSet = _new_tile_set()
	var tones: Array[Color] = []
	tones.resize(WALL_PIECES.size())
	tones.fill(_config.get_wall_tint())
	_add_atlas(tile_set, "env_wall_", WALL_PIECES, tones)
	return tile_set


func _build_symbol_set() -> TileSet:
	var tile_set: TileSet = _new_tile_set()
	var tones: Array[Color] = []
	tones.resize(SYMBOL_KINDS.size())
	tones.fill(Color.WHITE)
	_add_atlas(tile_set, "env_symbol_", SYMBOL_KINDS, tones)
	return tile_set


## Packs the named PNGs into one atlas texture (one source, one tile per name, left to right,
## top to bottom) and tints each tile with its entry of `tones`.
func _add_atlas(tile_set: TileSet, prefix: String, names: PackedStringArray, tones: Array[Color]) -> void:
	var rows: int = ceili(float(names.size()) / float(ATLAS_COLUMNS))
	var atlas: Image = Image.create(ATLAS_COLUMNS * TEXTURE_PX, rows * TEXTURE_PX, false, Image.FORMAT_RGBA8)
	for i: int in names.size():
		var source_texture: Texture2D = load(_config.texture_dir + prefix + names[i] + ".png") as Texture2D
		var piece: Image = source_texture.get_image()
		piece.convert(Image.FORMAT_RGBA8)
		atlas.blit_rect(piece, Rect2i(0, 0, TEXTURE_PX, TEXTURE_PX), Vector2i((i % ATLAS_COLUMNS) * TEXTURE_PX, (i / ATLAS_COLUMNS) * TEXTURE_PX))
	var source: TileSetAtlasSource = TileSetAtlasSource.new()
	tile_set.add_source(source, 0)
	source.texture = ImageTexture.create_from_image(atlas)
	source.texture_region_size = Vector2i(TEXTURE_PX, TEXTURE_PX)
	for i: int in names.size():
		var coords: Vector2i = Vector2i(i % ATLAS_COLUMNS, i / ATLAS_COLUMNS)
		source.create_tile(coords)
		source.get_tile_data(coords, 0).modulate = tones[i]


func _atlas_coords(index: int) -> Vector2i:
	return Vector2i(index % ATLAS_COLUMNS, index / ATLAS_COLUMNS)


func _clean_coords() -> Vector2i:
	return _atlas_coords(FLOOR_DIRTY_VARIANTS)


## One of the scuffed floor variants, picked from the cell so it is stable and not a pattern.
func _floor_coords(cell: Vector2i) -> Vector2i:
	return _atlas_coords(posmod(cell.x * 7 + cell.y * 13 + cell.x * cell.y, FLOOR_DIRTY_VARIANTS))


## True for a wall inside the maze; tiles outside count as open so the outer edge gets a rim and shadow.
func _is_solid(cell: Vector2i) -> bool:
	var size: Vector2i = _data.get_size()
	return cell.x >= 0 and cell.y >= 0 and cell.x < size.x and cell.y < size.y and _data.is_wall(cell)


func _build_walls(layer_a: TileMapLayer, layer_b: TileMapLayer) -> void:
	var size: Vector2i = _data.get_size()
	for j: int in size.y + 1:
		for i: int in size.x + 1:
			var pieces: PackedStringArray = _pieces_for(
					_is_solid(Vector2i(i - 1, j - 1)), _is_solid(Vector2i(i, j - 1)),
					_is_solid(Vector2i(i - 1, j)), _is_solid(Vector2i(i, j)))
			for k: int in pieces.size():
				var layer: TileMapLayer = layer_a if k == 0 else layer_b
				layer.set_cell(Vector2i(i, j), 0, _atlas_coords(WALL_PIECES.find(pieces[k])))


## The wall piece(s) for the four cells around a dual-grid corner (NW, NE, SW, SE walls).
## Two diagonal walls need two pieces, so a second layer carries the second one.
func _pieces_for(nw: bool, ne: bool, sw: bool, se: bool) -> PackedStringArray:
	var count: int = int(nw) + int(ne) + int(sw) + int(se)
	match count:
		0:
			return PackedStringArray()
		4:
			return PackedStringArray(["fill"])
		3:
			return PackedStringArray(["inner_" + _corner(nw, ne, sw, se, false)])
		1:
			return PackedStringArray(["outer_" + _corner(nw, ne, sw, se, true)])
	if nw and ne:
		return PackedStringArray(["straight_n"])
	if sw and se:
		return PackedStringArray(["straight_s"])
	if nw and sw:
		return PackedStringArray(["straight_w"])
	if ne and se:
		return PackedStringArray(["straight_e"])
	if nw:
		return PackedStringArray(["outer_nw", "outer_se"])
	return PackedStringArray(["outer_ne", "outer_sw"])


## Name of the first corner whose wall state equals `want`.
func _corner(nw: bool, ne: bool, sw: bool, se: bool, want: bool) -> String:
	if nw == want:
		return "nw"
	if ne == want:
		return "ne"
	if se == want:
		return "se"
	return "sw"


## Draws the live sparkles as small white four-point stars that swell and fade.
class _GlintLayer extends Node2D:
	var sparkles: Array[Dictionary] = []
	var color: Color = Color.WHITE

	func _draw() -> void:
		for sparkle: Dictionary in sparkles:
			var pulse: float = sin(clampf(float(sparkle["age"]) / float(sparkle["life"]), 0.0, 1.0) * PI)
			var r: float = float(sparkle["size"]) * pulse
			# A zero-size star collapses to one point and cannot be triangulated.
			if r < 0.5:
				continue
			var waist: float = r * 0.22
			var at: Vector2 = sparkle["pos"]
			var points: PackedVector2Array = PackedVector2Array([
				at + Vector2(0, -r), at + Vector2(waist, -waist), at + Vector2(r, 0), at + Vector2(waist, waist),
				at + Vector2(0, r), at + Vector2(-waist, waist), at + Vector2(-r, 0), at + Vector2(-waist, -waist),
			])
			draw_colored_polygon(points, Color(color, pulse))
