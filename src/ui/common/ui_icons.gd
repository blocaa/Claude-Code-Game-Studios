class_name UiIcons
extends RefCounted
## Drawn icons for screens that must work without reading: a coin, a lock, a check mark, a
## back arrow and a loudspeaker (story-007). All are filled shapes (no thin lines, which the renderer does not antialias).
## Call the static functions from a CanvasItem's draw callback.
## Implements: story-006-garage-save (Garage, level select).

const COIN_RIM: Color = Color(0.72, 0.42, 0.0)
const COIN_FACE: Color = Color(1.0, 0.82, 0.12)
const COIN_FACE_INNER: float = 0.8
const COIN_EMBOSS_RING: float = 0.5
const COIN_EMBOSS_FILL: float = 0.36
const LOCK_KEYHOLE: Color = Color(0.95, 0.95, 0.98)
## A check mark as a polygon, in units of half the icon size (y grows downwards).
const CHECK_SHAPE: Array[Vector2] = [
	Vector2(-0.55, 0.05), Vector2(-0.35, -0.15), Vector2(-0.12, 0.08),
	Vector2(0.38, -0.45), Vector2(0.58, -0.25), Vector2(-0.12, 0.48),
]
## A left-pointing arrow, in units of half the icon size.
const ARROW_LEFT_SHAPE: Array[Vector2] = [
	Vector2(-1.0, 0.0), Vector2(-0.1, -0.9), Vector2(-0.1, -0.35), Vector2(1.0, -0.35),
	Vector2(1.0, 0.35), Vector2(-0.1, 0.35), Vector2(-0.1, 0.9),
]
## The speaker's box and cone, in units of half the icon size.
const SPEAKER_BOX_SHAPE: Array[Vector2] = [
	Vector2(-0.9, -0.28), Vector2(-0.4, -0.28), Vector2(-0.4, 0.28), Vector2(-0.9, 0.28),
]
const SPEAKER_CONE_SHAPE: Array[Vector2] = [
	Vector2(-0.45, -0.28), Vector2(0.1, -0.75), Vector2(0.1, 0.75), Vector2(-0.45, 0.28),
]
## Where the sound waves are centred (half-size units) and each wave's inner / outer radius.
const SPEAKER_WAVE_CENTER: Vector2 = Vector2(0.1, 0.0)
const SPEAKER_WAVE_RADII: Array[Vector2] = [Vector2(0.38, 0.56), Vector2(0.68, 0.86)]
const SPEAKER_WAVE_HALF_ANGLE: float = 0.75
const SPEAKER_WAVE_STEPS: int = 8
## The mute slash: end point (half-size units), half thickness, light edge thickness and colours.
const SPEAKER_SLASH_END: Vector2 = Vector2(0.95, 0.95)
const SPEAKER_SLASH_HALF_WIDTH: float = 0.1
const SPEAKER_SLASH_EDGE: float = 0.07
const SPEAKER_SLASH_COLOR: Color = Color(0.86, 0.12, 0.15)
const SPEAKER_SLASH_EDGE_COLOR: Color = Color(1.0, 0.97, 0.9)


## A gold coin with a raised centre.
static func draw_coin(canvas: CanvasItem, center: Vector2, radius: float) -> void:
	canvas.draw_circle(center, radius, COIN_RIM)
	canvas.draw_circle(center, radius * COIN_FACE_INNER, COIN_FACE)
	canvas.draw_circle(center, radius * COIN_EMBOSS_RING, COIN_RIM)
	canvas.draw_circle(center, radius * COIN_EMBOSS_FILL, COIN_FACE)


## A padlock `size` pixels tall in `color`.
static func draw_lock(canvas: CanvasItem, center: Vector2, size: float, color: Color) -> void:
	var bar: float = size * 0.14
	var left: float = center.x - size * 0.3
	var top: float = center.y - size * 0.5
	canvas.draw_rect(Rect2(left, top, bar, size * 0.55), color)
	canvas.draw_rect(Rect2(left + size * 0.6 - bar, top, bar, size * 0.55), color)
	canvas.draw_rect(Rect2(left, top, size * 0.6, bar), color)
	canvas.draw_rect(Rect2(center.x - size * 0.45, center.y - size * 0.05, size * 0.9, size * 0.55), color)
	canvas.draw_circle(Vector2(center.x, center.y + size * 0.22), size * 0.08, LOCK_KEYHOLE)


## A check mark filling a square of `size` pixels.
static func draw_check(canvas: CanvasItem, center: Vector2, size: float, color: Color) -> void:
	canvas.draw_colored_polygon(_place(CHECK_SHAPE, center, size * 0.5), color)


## A left-pointing arrow filling a square of `size` pixels.
static func draw_arrow_left(canvas: CanvasItem, center: Vector2, size: float, color: Color) -> void:
	canvas.draw_colored_polygon(_place(ARROW_LEFT_SHAPE, center, size * 0.5), color)


## A loudspeaker filling a square of `size` pixels. With `sound_on` it shows two sound waves;
## without, a red slash (with a light edge so it reads on any fill) crosses it.
static func draw_speaker(canvas: CanvasItem, center: Vector2, size: float, color: Color, sound_on: bool) -> void:
	var half: float = size * 0.5
	canvas.draw_colored_polygon(_place(SPEAKER_BOX_SHAPE, center, half), color)
	canvas.draw_colored_polygon(_place(SPEAKER_CONE_SHAPE, center, half), color)
	if sound_on:
		for wave: Vector2 in SPEAKER_WAVE_RADII:
			canvas.draw_colored_polygon(_ring_sector(center + SPEAKER_WAVE_CENTER * half, wave.x * half, wave.y * half), color)
	else:
		canvas.draw_colored_polygon(_slash(center, half, SPEAKER_SLASH_HALF_WIDTH + SPEAKER_SLASH_EDGE), SPEAKER_SLASH_EDGE_COLOR)
		canvas.draw_colored_polygon(_slash(center, half, SPEAKER_SLASH_HALF_WIDTH), SPEAKER_SLASH_COLOR)


## A diagonal bar from the top-left to the bottom-right of the icon, `half_width` thick (in half-size units).
static func _slash(center: Vector2, half: float, half_width: float) -> PackedVector2Array:
	var along: Vector2 = SPEAKER_SLASH_END.normalized()
	var across: Vector2 = Vector2(-along.y, along.x) * half_width
	return _place([-SPEAKER_SLASH_END - across, SPEAKER_SLASH_END - across, SPEAKER_SLASH_END + across,
			-SPEAKER_SLASH_END + across], center, half)


## A filled arc between two radii, spanning `SPEAKER_WAVE_HALF_ANGLE` either side of straight right.
static func _ring_sector(origin: Vector2, inner: float, outer: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in SPEAKER_WAVE_STEPS + 1:
		var angle: float = lerpf(-SPEAKER_WAVE_HALF_ANGLE, SPEAKER_WAVE_HALF_ANGLE, float(i) / float(SPEAKER_WAVE_STEPS))
		points.append(origin + Vector2.from_angle(angle) * outer)
	for i: int in SPEAKER_WAVE_STEPS + 1:
		var angle: float = lerpf(SPEAKER_WAVE_HALF_ANGLE, -SPEAKER_WAVE_HALF_ANGLE, float(i) / float(SPEAKER_WAVE_STEPS))
		points.append(origin + Vector2.from_angle(angle) * inner)
	return points


static func _place(shape: Array[Vector2], center: Vector2, scale_factor: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in shape:
		points.append(center + point * scale_factor)
	return points


## A lightning bolt, in units of half the icon size.
const BOLT_SHAPE: Array[Vector2] = [
	Vector2(0.2, -1.0), Vector2(-0.65, 0.15), Vector2(-0.1, 0.15),
	Vector2(-0.3, 1.0), Vector2(0.65, -0.2), Vector2(0.1, -0.2),
]
## Inner radius of a star as a fraction of its outer radius.
const STAR_INNER_RATIO: float = 0.46
const SPARKLE_INNER_RATIO: float = 0.28


## A star `size` pixels across with an `outline` colour rim `outline_px` thick.
static func draw_star(canvas: CanvasItem, center: Vector2, size: float, fill: Color, outline: Color, outline_px: float) -> void:
	canvas.draw_colored_polygon(_star_points(center, size * 0.5, 5, STAR_INNER_RATIO), outline)
	canvas.draw_colored_polygon(_star_points(center, size * 0.5 - outline_px, 5, STAR_INNER_RATIO), fill)


## A lightning bolt `size` pixels tall with an outline rim.
static func draw_bolt(canvas: CanvasItem, center: Vector2, size: float, fill: Color, outline: Color, outline_px: float) -> void:
	canvas.draw_colored_polygon(_place(BOLT_SHAPE, center, size * 0.5 + outline_px), outline)
	canvas.draw_colored_polygon(_place(BOLT_SHAPE, center, size * 0.5), fill)


## A clean floor tile (outlined square) with a four-point sparkle on it.
static func draw_sparkle_tile(canvas: CanvasItem, center: Vector2, size: float, tile: Color, sparkle: Color, outline: Color, outline_px: float) -> void:
	var half: float = size * 0.5
	var corner: Vector2 = center - Vector2(half, half)
	canvas.draw_rect(Rect2(corner, Vector2(size, size)), outline)
	canvas.draw_rect(Rect2(corner + Vector2(outline_px, outline_px), Vector2(size, size) - Vector2(outline_px, outline_px) * 2.0), tile)
	canvas.draw_colored_polygon(_star_points(center, half * 0.8, 4, SPARKLE_INNER_RATIO), sparkle)


## A battery of `slots` bars in `rect`. `charge` is in bars (a fraction fills a slot partly);
## lit slots use `lit`, empty ones show the dark `empty` track inside an `outline` border.
static func draw_battery(canvas: CanvasItem, rect: Rect2, slots: int, charge: float, lit: Color, empty: Color, outline: Color, border: float) -> void:
	var cap_w: float = rect.size.y * 0.22
	var body: Rect2 = Rect2(rect.position, Vector2(rect.size.x - cap_w, rect.size.y))
	canvas.draw_rect(Rect2(body.end.x - border, rect.position.y + rect.size.y * 0.3, cap_w + border, rect.size.y * 0.4), outline)
	canvas.draw_rect(body, outline)
	var inner: Rect2 = body.grow(-border)
	canvas.draw_rect(inner, empty)
	var gap: float = maxf(2.0, border * 0.7)
	var slot_w: float = (inner.size.x - gap * float(slots + 1)) / float(slots)
	for i: int in slots:
		var fill: float = clampf(charge - float(i), 0.0, 1.0)
		if fill > 0.0:
			canvas.draw_rect(Rect2(inner.position.x + gap + float(i) * (slot_w + gap), inner.position.y + gap, slot_w * fill, inner.size.y - gap * 2.0), lit)


const SPARKLE_TILE: Color = Color(1.0, 0.9, 0.5)
const GLYPH_HIGHLIGHT: Color = Color(1.0, 1.0, 1.0, 0.9)
const GLYPH_HIGHLIGHT_RADIUS: float = 0.07
## Chunky glyph shapes in units of half the icon size (y grows downwards).
const PLAY_SHAPE: Array[Vector2] = [Vector2(-0.55, -0.8), Vector2(0.85, 0.0), Vector2(-0.55, 0.8)]
const HOUSE_ROOF_SHAPE: Array[Vector2] = [Vector2(-1.0, -0.1), Vector2(0.0, -0.95), Vector2(1.0, -0.1)]
const HOUSE_BODY_SHAPE: Array[Vector2] = [
	Vector2(-0.7, -0.2), Vector2(0.7, -0.2), Vector2(0.7, 0.85), Vector2(0.2, 0.85),
	Vector2(0.2, 0.3), Vector2(-0.2, 0.3), Vector2(-0.2, 0.85), Vector2(-0.7, 0.85),
]
const WRENCH_ANGLE: float = -0.785
const WRENCH_SCALE: float = 0.92


## Draws icon `kind` (play, retry, home, wrench, padlock, back, pause, star, coin, bolt, sparkle,
## speaker) `size` pixels across in Toy Ink `ink`: filled and chunky, `outline_px` outline, one
## white top-left highlight and a soft down-right shadow (art bible section 7).
static func draw_icon(canvas: CanvasItem, kind: StringName, center: Vector2, size: float, ink: Color, outline_px: float = 3.0) -> void:
	match kind:
		&"coin":
			canvas.draw_circle(center, size * 0.5, ink)
			draw_coin(canvas, center, size * 0.5 - outline_px)
		&"star":
			draw_star(canvas, center, size, COIN_FACE, ink, outline_px)
		&"bolt":
			draw_bolt(canvas, center, size, COIN_FACE, ink, outline_px)
		&"sparkle":
			draw_sparkle_tile(canvas, center, size * 0.9, SPARKLE_TILE, Color.WHITE, ink, outline_px)
		&"speaker":
			draw_speaker(canvas, center, size, ink, true)
		_:
			var glyph: Dictionary = _glyph(kind)
			if not glyph.is_empty():
				_draw_glyph(canvas, glyph["polys"], glyph["highlight"], center, size, ink, outline_px)


static func _draw_glyph(canvas: CanvasItem, polys: Array, highlight: Vector2, center: Vector2, size: float, ink: Color, outline_px: float) -> void:
	var half: float = size * 0.5
	var placed: Array[PackedVector2Array] = []
	for poly: Variant in polys:
		var moved: PackedVector2Array = PackedVector2Array()
		for point: Vector2 in (poly as PackedVector2Array):
			moved.append(center + point * half)
		placed.append(moved)
	var look: HudTheme = HudTheme.shared()
	var shadow: Color = Color(ink, look.icon_shadow_alpha)
	var shadow_shift: Vector2 = look.icon_shadow_offset * size
	for poly: PackedVector2Array in placed:
		var shifted: PackedVector2Array = PackedVector2Array()
		for point: Vector2 in poly:
			shifted.append(point + shadow_shift)
		canvas.draw_colored_polygon(shifted, shadow)
	for poly: PackedVector2Array in placed:
		for rim: PackedVector2Array in Geometry2D.offset_polygon(poly, outline_px, Geometry2D.JOIN_ROUND):
			canvas.draw_colored_polygon(rim, ink)
	for poly: PackedVector2Array in placed:
		canvas.draw_colored_polygon(poly, ink)
	canvas.draw_circle(center + highlight * half, size * GLYPH_HIGHLIGHT_RADIUS, GLYPH_HIGHLIGHT)


static func _glyph(kind: StringName) -> Dictionary:
	match kind:
		&"play":
			return {"polys": [PackedVector2Array(PLAY_SHAPE)], "highlight": Vector2(-0.3, -0.4)}
		&"back":
			return {"polys": [PackedVector2Array(ARROW_LEFT_SHAPE)], "highlight": Vector2(-0.45, -0.1)}
		&"home":
			return {"polys": [PackedVector2Array(HOUSE_ROOF_SHAPE), PackedVector2Array(HOUSE_BODY_SHAPE)],
					"highlight": Vector2(-0.4, -0.3)}
		&"pause":
			return {"polys": [_rect(-0.55, -0.7, -0.15, 0.7), _rect(0.15, -0.7, 0.55, 0.7)], "highlight": Vector2(-0.45, -0.5)}
		&"padlock", &"lock":
			var shackle: PackedVector2Array = _band(Vector2(0.0, -0.2), 0.32, 0.55, PI, TAU)
			return {"polys": [shackle, _rect(-0.55, -0.2, -0.32, 0.1), _rect(0.32, -0.2, 0.55, 0.1), _rect(-0.75, -0.1, 0.75, 0.9)],
					"highlight": Vector2(-0.5, 0.1)}
		&"retry":
			var ring: PackedVector2Array = _band(Vector2.ZERO, 0.5, 0.85, -2.4, 2.6)
			var head: PackedVector2Array = PackedVector2Array([Vector2.from_angle(2.6) * 0.25,
					Vector2.from_angle(2.6) * 1.1, Vector2.from_angle(2.6 + 0.85) * 0.675])
			return {"polys": [ring, head], "highlight": Vector2(-0.28, -0.61)}
		&"wrench":
			var head_points: PackedVector2Array = PackedVector2Array()
			for i: int in 15:
				head_points.append(Vector2(0.0, -0.5) + Vector2.from_angle(deg_to_rad(-55.0 + 290.0 * float(i) / 14.0)) * 0.5)
			head_points.append(Vector2(-0.2, -0.6))
			head_points.append(Vector2(0.2, -0.6))
			var handle: PackedVector2Array = _rect(-0.2, -0.1, 0.2, 0.95)
			var polys: Array[PackedVector2Array] = []
			for poly: PackedVector2Array in [head_points, handle]:
				var turned: PackedVector2Array = PackedVector2Array()
				for point: Vector2 in poly:
					turned.append(point.rotated(WRENCH_ANGLE) * WRENCH_SCALE)
				polys.append(turned)
			return {"polys": polys, "highlight": Vector2(-0.55, -0.4)}
	return {}


static func _rect(left: float, top: float, right: float, bottom: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(left, top), Vector2(right, top), Vector2(right, bottom), Vector2(left, bottom)])


## A filled arc between two radii from angle `from` to `to` (radians).
static func _band(origin: Vector2, inner: float, outer: float, from: float, to: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	var steps: int = 16
	for i: int in steps + 1:
		points.append(origin + Vector2.from_angle(lerpf(from, to, float(i) / float(steps))) * outer)
	for i: int in steps + 1:
		points.append(origin + Vector2.from_angle(lerpf(to, from, float(i) / float(steps))) * inner)
	return points


static func _star_points(center: Vector2, radius: float, points: int, inner_ratio: float) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array()
	for i: int in points * 2:
		var r: float = radius if i % 2 == 0 else radius * inner_ratio
		result.append(center + Vector2.from_angle(-PI * 0.5 + float(i) * PI / float(points)) * r)
	return result
