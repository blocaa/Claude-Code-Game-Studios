extends SceneTree
## Makes the Android launcher icons and the Google Play store graphics from the game's own art
## (the default bot, the Kitchen floor, the pets), the way the itch.io cover was made.
## Run it windowed (it needs the renderer):
##   Godot_v4.7.2-stable_win64.exe --path . -s res://tools/make_android_icons.gd
## Writes: assets/icons/icon_main_192.png, icon_adaptive_fg_432.png, icon_adaptive_bg_432.png,
## icon_adaptive_mono_432.png and production/marketing/play/play-icon-512.png, feature-graphic-1024x500.png.
## Implements: story-021-android-release (icons, store images).

const ICON_DIR: String = "res://assets/icons/"
const PLAY_DIR: String = "res://production/marketing/play/"
const INK: Color = Color("33264D")
const SKY: Color = Color("8ADBFF")
const SAND: Color = Color("F0E2C8")
## The adaptive icon's safe circle is 66 of 108 dp; the bot fills this share of the icon side,
## so every launcher mask (circle, squircle, teardrop) leaves it whole.
const BOT_SHARE: float = 0.62
## Share of the icon height where the floor starts.
const FLOOR_SHARE: float = 0.6
const LEGACY_CORNER_SHARE: float = 0.2
## Alpha at or above this counts as the bot in the monochrome layer.
const MONO_ALPHA_CUTOFF: float = 0.7
## Pixels darker than this (luminance) are drawn in the monochrome layer.
const MONO_DARK_LUMINANCE: float = 0.4

var _flow: GameFlow


func _sprite(parent: Node, path: String, pos: Vector2, size: float, flip: bool = false) -> void:
	var t: TextureRect = TextureRect.new()
	t.texture = load(path) as Texture2D
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.size = Vector2(size, size)
	t.position = pos - Vector2(size, size) * 0.5
	t.flip_h = flip
	parent.add_child(t)


func _bot(parent: Node, centre: Vector2, size: float) -> void:
	var preview: BotPreview = BotPreview.new()
	preview.look = VacuumLook.from_layers(_flow.catalog.get_default_look(), _flow.catalog)
	preview.size = Vector2(size, size)
	preview.position = centre - preview.size * 0.5
	parent.add_child(preview)


func _rect(parent: Node, pos: Vector2, size: Vector2, color: Color) -> void:
	var r: ColorRect = ColorRect.new()
	r.color = color
	r.position = pos
	r.size = size
	parent.add_child(r)


## A SubViewport of `size` pixels drawn at 1:1, with an optional transparent background.
func _view(size: Vector2i, transparent: bool) -> SubViewport:
	var vp: SubViewport = SubViewport.new()
	vp.size = size
	vp.transparent_bg = transparent
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	return vp


func _grab(vp: SubViewport) -> Image:
	for i: int in 4:
		await process_frame
	var img: Image = vp.get_texture().get_image()
	vp.queue_free()
	return img


func _icon_background(parent: Node, side: float) -> void:
	_rect(parent, Vector2.ZERO, Vector2(side, side), SKY)
	var floor_y: float = side * FLOOR_SHARE
	_rect(parent, Vector2(0, floor_y), Vector2(side, side - floor_y), SAND)
	_rect(parent, Vector2(0, floor_y - side * 0.012), Vector2(side, side * 0.024), INK)


func _icon_foreground(parent: Node, side: float) -> void:
	_bot(parent, Vector2(side, side) * 0.5, side * BOT_SHARE)
	_sprite(parent, "res://assets/art/vfx/vfx_sparkle_white.png", Vector2(side * 0.7, side * 0.3), side * 0.11)
	_sprite(parent, "res://assets/art/vfx/vfx_sparkle_white.png", Vector2(side * 0.31, side * 0.66), side * 0.075)


func _icon(side: int, with_background: bool) -> Image:
	var vp: SubViewport = _view(Vector2i(side, side), not with_background)
	var canvas: Control = Control.new()
	canvas.size = Vector2(side, side)
	vp.add_child(canvas)
	if with_background:
		_icon_background(canvas, float(side))
	_icon_foreground(canvas, float(side))
	return await _grab(vp)


func _round_corners(img: Image, share: float) -> void:
	var side: int = img.get_width()
	var radius: float = side * share
	for y: int in side:
		for x: int in side:
			var dx: float = maxf(radius - x - 0.5, maxf(x + 0.5 - (side - radius), 0.0))
			var dy: float = maxf(radius - y - 0.5, maxf(y + 0.5 - (side - radius), 0.0))
			if dx * dx + dy * dy > radius * radius:
				img.set_pixel(x, y, Color(0, 0, 0, 0))


## The themed (monochrome) layer: the bot's dark ink lines, eyes and bolt in one colour; the light
## body, the glass and the sparkles are left clear, so the system can tint a line drawing.
func _silhouette(fg: Image) -> Image:
	var mono: Image = Image.create(fg.get_width(), fg.get_height(), false, Image.FORMAT_RGBA8)
	for y: int in fg.get_height():
		for x: int in fg.get_width():
			var c: Color = fg.get_pixel(x, y)
			var dark: bool = c.a >= MONO_ALPHA_CUTOFF and c.get_luminance() < MONO_DARK_LUMINANCE
			mono.set_pixel(x, y, Color(0, 0, 0, 1.0 if dark else 0.0))
	return mono


func _feature_graphic() -> Image:
	var w: int = 1024
	var h: int = 500
	var tile: float = 100.0
	var floor_top: float = 300.0
	var vp: SubViewport = _view(Vector2i(w, h), false)
	var canvas: Control = Control.new()
	canvas.size = Vector2(w, h)
	vp.add_child(canvas)
	_rect(canvas, Vector2.ZERO, Vector2(w, h), SKY)
	var band: Control = Control.new()
	band.position = Vector2(-40, floor_top)
	band.rotation_degrees = -3.0
	canvas.add_child(band)
	var rim: Panel = Panel.new()
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = SAND
	box.border_color = INK
	box.set_border_width_all(6)
	box.set_corner_radius_all(18)
	rim.add_theme_stylebox_override("panel", box)
	rim.position = Vector2(-10, -12)
	rim.size = Vector2(w + 120, tile * 3 + 24)
	band.add_child(rim)
	var dirty: Array[String] = ["a", "b", "c"]
	var mess: Array[String] = ["mess_crumbs_pink", "mess_glitter_blue", "mess_popcorn_yellow", "mess_dust_green", "mess_brick_striped"]
	var bot_pos: Vector2 = Vector2(290, 365)
	var cat_pos: Vector2 = Vector2(640, 335)
	var dog_pos: Vector2 = Vector2(830, 385)
	for row: int in 3:
		for col: int in 11:
			var clean: bool = col <= 3
			var path: String = "res://assets/art/env/env_floor_clean.png" if clean else "res://assets/art/env/env_floor_dirty_%s.png" % dirty[(row + col) % 3]
			var t: TextureRect = TextureRect.new()
			t.texture = load(path) as Texture2D
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.size = Vector2(tile, tile)
			t.position = Vector2(col * tile, row * tile)
			if not clean:
				t.modulate = SAND
			band.add_child(t)
			var centre: Vector2 = band.get_transform() * Vector2(col * tile + tile * 0.5, row * tile + tile * 0.5)
			var near_pet: bool = centre.distance_to(cat_pos) < 85.0 or centre.distance_to(dog_pos) < 90.0
			if not clean and not near_pet and centre.y > floor_top - 20.0:
				_sprite(band, "res://assets/art/mess/%s.png" % mess[(row * 3 + col) % mess.size()], Vector2(col * tile + tile * 0.5, row * tile + tile * 0.5), tile * 0.6)
	_bot(canvas, bot_pos, 210.0)
	_sprite(canvas, "res://assets/art/vfx/vfx_sparkle_white.png", Vector2(150, 330), 40.0)
	_sprite(canvas, "res://assets/art/vfx/vfx_sparkle_white.png", Vector2(190, 430), 28.0)
	_sprite(canvas, "res://assets/art/cat/cat_body_lilac.png", cat_pos, 140.0)
	_sprite(canvas, "res://assets/art/cat/cat_dog_body_tan.png", dog_pos, 155.0)
	var theme: HudTheme = HudTheme.shared()
	var title: Label = Label.new()
	title.text = "Sweep Bots!"
	title.add_theme_font_override("font", theme.get_font(700))
	title.add_theme_font_size_override("font_size", 112)
	title.add_theme_color_override("font_color", INK)
	title.add_theme_color_override("font_outline_color", Color.WHITE)
	title.add_theme_constant_override("outline_size", 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size = Vector2(w, 140)
	title.position = Vector2(0, 22)
	canvas.add_child(title)
	var line: Label = Label.new()
	line.text = "Clean every room. Dodge the pets!"
	line.add_theme_font_override("font", theme.get_font(600))
	line.add_theme_font_size_override("font_size", 34)
	line.add_theme_color_override("font_color", INK)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.size = Vector2(w, 48)
	line.position = Vector2(0, 160)
	canvas.add_child(line)
	return await _grab(vp)


func _initialize() -> void:
	create_timer(60.0).timeout.connect(func() -> void: quit(1))
	_flow = (load("res://src/gameplay/level/game_flow.tscn") as PackedScene).instantiate() as GameFlow
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ICON_DIR))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PLAY_DIR))
	var main_icon: Image = await _icon(192, true)
	_round_corners(main_icon, LEGACY_CORNER_SHARE)
	main_icon.save_png(ICON_DIR + "icon_main_192.png")
	var fg: Image = await _icon(432, false)
	fg.save_png(ICON_DIR + "icon_adaptive_fg_432.png")
	_silhouette(fg).save_png(ICON_DIR + "icon_adaptive_mono_432.png")
	var bg_vp: SubViewport = _view(Vector2i(432, 432), false)
	var bg_canvas: Control = Control.new()
	bg_canvas.size = Vector2(432, 432)
	bg_vp.add_child(bg_canvas)
	_icon_background(bg_canvas, 432.0)
	(await _grab(bg_vp)).save_png(ICON_DIR + "icon_adaptive_bg_432.png")
	(await _icon(512, true)).save_png(PLAY_DIR + "play-icon-512.png")
	(await _feature_graphic()).save_png(PLAY_DIR + "feature-graphic-1024x500.png")
	print("saved icons and store graphics")
	_flow.free()
	quit()
