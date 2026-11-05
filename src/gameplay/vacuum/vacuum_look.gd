class_name VacuumLook
extends RefCounted
## What the bot looks like: the colours of its body, bumper, sensor and decal, plus a two-tone
## body pattern. Built from exported toy-sprite layers (assets/art/bot/, authored as SVG masters
## in assets/art/source/ and exported by tools/export_art.gd). The body, pattern, bumper, dome and
## decal are white grey-shaded masks tinted with the swatch colours; the shadow, inner line, outline,
## highlight and eyes are untinted full-colour layers, so every colour and pattern combination keeps
## them. The Garage preview, the tab icons and the in-level `Vacuum` all call `draw`.
## The bot is drawn facing up; pass `facing_angle` to turn it. Layers, back to front: shadow, body,
## pattern (tone colour), bumper arc, sensor dome, decal, inner line (separates bumper, dome and decal
## from the body), outline, highlight, eyes. The shadow (down-right) and highlight (top-left) stay
## fixed on screen while the rest turns; the eyes turn with the bot so they face the way it moves.
## Tinting uses the `modulate` argument of `draw_texture_rect` (the layers are drawn onto a CanvasItem),
## not a palette shader or a per-colour file (art bible section 8).
## Implements: design/game-brief.md MVP feature 6; story-006-garage-save; story-008-art-pipeline-toy-sprites.

## Distance of the bot's outermost edge from its centre, in radii. Fit previews to this. The sprite
## layers are square images whose half-width is this many radii.
const EXTENT: float = 1.25
## Neutral colours of the parts that are not the focus of a tab icon.
const ICON_BODY_COLOR: Color = Color(0.96, 0.96, 0.97)
const ICON_PART_COLOR: Color = Color(0.85, 0.86, 0.89)

# Tinted white masks.
const BODY_MASK: Texture2D = preload("res://assets/art/bot/bot_body_round_mask.png")
const BUMPER_MASK: Texture2D = preload("res://assets/art/bot/bot_bumper_arc_mask.png")
const DOME_MASK: Texture2D = preload("res://assets/art/bot/bot_dome_mask.png")
const DECAL_MASK: Texture2D = preload("res://assets/art/bot/bot_decal_bolt_mask.png")
# Untinted full-colour layers.
const SHADOW: Texture2D = preload("res://assets/art/bot/bot_shadow.png")
const INNER_LINE: Texture2D = preload("res://assets/art/bot/bot_inner_line.png")
const OUTLINE: Texture2D = preload("res://assets/art/bot/bot_outline.png")
const HIGHLIGHT: Texture2D = preload("res://assets/art/bot/bot_highlight.png")
const EYES: Texture2D = preload("res://assets/art/bot/bot_eyes_neutral.png")
## Pattern masks by (PatternKind, pattern_count), matching the pattern options in parts_catalog.tres.
## A kind with no entry for the exact count uses the entry of that kind with the nearest count.
const PATTERN_MASKS: Dictionary[Vector2i, Texture2D] = {
	Vector2i(PartOption.PatternKind.STRIPES, 1): preload("res://assets/art/bot/bot_pattern_racing_mask.png"),
	Vector2i(PartOption.PatternKind.STRIPES, 2): preload("res://assets/art/bot/bot_pattern_stripes_mask.png"),
	Vector2i(PartOption.PatternKind.DOTS, 4): preload("res://assets/art/bot/bot_pattern_dots_mask.png"),
	Vector2i(PartOption.PatternKind.STARS, 3): preload("res://assets/art/bot/bot_pattern_stars_mask.png"),
	Vector2i(PartOption.PatternKind.CHECKER, 4): preload("res://assets/art/bot/bot_pattern_checker_mask.png"),
}

## Each part's centre on the bot (x, y in body radii, y down; from the 48-unit SVG masters, where
## one body radius is 19.2 units) and the Garage zoom (z) that makes it fill a small picture.
## The pattern and its tone cover the whole body.
const PART_FOCUS: Dictionary[StringName, Vector3] = {
	&"body": Vector3(0.0, 0.0, 1.0),
	&"bumper": Vector3(0.0, -0.73, 1.45),
	&"sensor": Vector3(0.0, 0.0, 1.9),
	&"decal": Vector3(0.0, 0.76, 3.0),
	&"pattern": Vector3(0.0, 0.0, 1.0),
	&"tone": Vector3(0.0, 0.0, 1.0),
}
## Each part's size from its centre, in body radii (the Garage glow ring).
const PART_REACH: Dictionary[StringName, float] = {
	&"body": 1.12,
	&"bumper": 0.62,
	&"sensor": 0.52,
	&"decal": 0.34,
	&"pattern": 1.12,
	&"tone": 1.12,
}
## The pattern (kind, count) a tone choice is shown on when the bot wears a plain body.
const FALLBACK_PATTERN: Vector2i = Vector2i(PartOption.PatternKind.DOTS, 4)

var body_color: Color = Color.WHITE
var bumper_color: Color = Color.WHITE
var sensor_color: Color = Color.WHITE
var decal_color: Color = Color.WHITE
## The colour the pattern is painted in.
var tone_color: Color = Color.WHITE
var pattern_kind: PartOption.PatternKind = PartOption.PatternKind.NONE
var pattern_count: int = 2


## Builds the look for `layers` (layer id -> option id) using the colours in `catalog`.
static func from_layers(layers: Dictionary, catalog: PartsCatalog) -> VacuumLook:
	var look: VacuumLook = VacuumLook.new()
	look.body_color = catalog.find(PartsCatalog.LAYER_BODY, layers[PartsCatalog.LAYER_BODY]).color
	look.bumper_color = catalog.find(PartsCatalog.LAYER_BUMPER, layers[PartsCatalog.LAYER_BUMPER]).color
	look.sensor_color = catalog.find(PartsCatalog.LAYER_SENSOR, layers[PartsCatalog.LAYER_SENSOR]).color
	look.decal_color = catalog.find(PartsCatalog.LAYER_DECAL, layers[PartsCatalog.LAYER_DECAL]).color
	look.tone_color = catalog.find(PartsCatalog.LAYER_TONE, layers[PartsCatalog.LAYER_TONE]).color
	var pattern: PartOption = catalog.find(PartsCatalog.LAYER_PATTERN, layers[PartsCatalog.LAYER_PATTERN])
	look.pattern_kind = pattern.pattern_kind
	look.pattern_count = pattern.pattern_count
	return look


## A copy of this look.
func copy() -> VacuumLook:
	var other: VacuumLook = VacuumLook.new()
	other.body_color = body_color
	other.bumper_color = bumper_color
	other.sensor_color = sensor_color
	other.decal_color = decal_color
	other.tone_color = tone_color
	other.pattern_kind = pattern_kind
	other.pattern_count = pattern_count
	return other


## A copy of this look with a different body pattern (for the pattern choices in the Garage).
func with_pattern(kind: PartOption.PatternKind, count: int) -> VacuumLook:
	var other: VacuumLook = copy()
	other.pattern_kind = kind
	other.pattern_count = count
	return other


## A copy with the part of `layer` (body, bumper, sensor, decal or tone) painted `color`: a Garage
## choice shows the bot already wearing it. A tone on a plain body would not show, so the tone
## choices fall back to `FALLBACK_PATTERN` there.
func with_part(layer: StringName, color: Color) -> VacuumLook:
	var other: VacuumLook = copy()
	match layer:
		PartsCatalog.LAYER_BODY:
			other.body_color = color
		PartsCatalog.LAYER_BUMPER:
			other.bumper_color = color
		PartsCatalog.LAYER_SENSOR:
			other.sensor_color = color
		PartsCatalog.LAYER_DECAL:
			other.decal_color = color
		PartsCatalog.LAYER_TONE:
			other.tone_color = color
			if other.pattern_kind == PartOption.PatternKind.NONE:
				other.pattern_kind = FALLBACK_PATTERN.x as PartOption.PatternKind
				other.pattern_count = FALLBACK_PATTERN.y
	return other


## Where the part of `layer` sits on the bot, in body radii from the centre (y grows downwards).
static func part_center(layer: StringName) -> Vector2:
	var focus: Vector3 = PART_FOCUS.get(layer, Vector3(0.0, 0.0, 1.0))
	return Vector2(focus.x, focus.y)


## How far a small Garage picture zooms in so the part of `layer` fills it (1 = the whole bot).
static func part_zoom(layer: StringName) -> float:
	var focus: Vector3 = PART_FOCUS.get(layer, Vector3(0.0, 0.0, 1.0))
	return focus.z


## How big the part of `layer` is, in body radii from its centre (the Garage glow ring's size).
static func part_reach(layer: StringName) -> float:
	return PART_REACH.get(layer, 1.0)


## Draws the bot zoomed in on the part of `layer`, so that part sits in the middle of `rect`,
## raised by `lift` pixels. At zoom 1 the whole bot fills `fill` of the rect's smaller side. The
## caller clips to `rect`.
func draw_focused(canvas: CanvasItem, rect: Rect2, layer: StringName, fill: float, lift: float = 0.0) -> void:
	var radius: float = minf(rect.size.x, rect.size.y) * 0.5 * fill / EXTENT * part_zoom(layer)
	draw(canvas, rect.get_center() - Vector2(0.0, lift) - part_center(layer) * radius, radius)


## A copy for a tab icon: the part of `layer` keeps its real colour, the rest turns neutral grey.
## The pattern icon keeps the body colour too, and shows `FALLBACK_PATTERN` on a plain body, so a
## pattern always shows and the Pattern tab never looks like the Body tab.
func make_icon(layer: StringName) -> VacuumLook:
	var icon: VacuumLook = VacuumLook.new()
	icon.body_color = ICON_BODY_COLOR
	icon.bumper_color = ICON_PART_COLOR
	icon.sensor_color = ICON_PART_COLOR
	icon.decal_color = ICON_PART_COLOR
	icon.tone_color = ICON_PART_COLOR
	match layer:
		PartsCatalog.LAYER_BODY:
			icon.body_color = body_color
		PartsCatalog.LAYER_BUMPER:
			icon.bumper_color = bumper_color
		PartsCatalog.LAYER_SENSOR:
			icon.sensor_color = sensor_color
		PartsCatalog.LAYER_DECAL:
			icon.decal_color = decal_color
		PartsCatalog.LAYER_PATTERN:
			icon.body_color = body_color
			icon.tone_color = tone_color
			icon.pattern_kind = pattern_kind
			icon.pattern_count = pattern_count
			if pattern_kind == PartOption.PatternKind.NONE:
				icon.pattern_kind = FALLBACK_PATTERN.x as PartOption.PatternKind
				icon.pattern_count = FALLBACK_PATTERN.y
	return icon


## Draws the bot onto `canvas` (call it from that item's draw callback) centred on `center`, with
## body radius `radius`, turned by `facing_angle` radians (0 = front up). Leaves the canvas
## transform reset.
func draw(canvas: CanvasItem, center: Vector2, radius: float, facing_angle: float = 0.0, pose: VacuumPose = null) -> void:
	var half: float = radius * EXTENT
	var rect: Rect2 = Rect2(-half, -half, half * 2.0, half * 2.0)
	# `pose` (story-011) squashes/stretches the bot in its own frame, offsets and wobbles it, swaps the
	# eyes, pulses the bolt and adds a rim glow. Null draws the resting bot (Garage, tab icons).
	var body_scale: Vector2 = Vector2.ONE
	var fixed_scale: Vector2 = Vector2.ONE
	var decal_scale: Vector2 = Vector2.ONE
	var eyes: Texture2D = EYES
	var eye_tint: Color = Color.WHITE
	if pose != null:
		center += pose.offset
		facing_angle += pose.spin
		body_scale = pose.scale
		fixed_scale = Vector2.ONE * (pose.scale.x + pose.scale.y) * 0.5
		decal_scale = pose.scale * pose.decal_scale
		eye_tint = pose.eye_tint
		if pose.eyes != null:
			eyes = pose.eyes
		if pose.glow_color.a > 0.0:
			canvas.draw_set_transform(center, 0.0, fixed_scale)
			canvas.draw_circle(Vector2.ZERO, radius * pose.glow_radius_scale,
					Color(pose.glow_color, pose.glow_color.a * pose.glow_fill_alpha))
			canvas.draw_arc(Vector2.ZERO, radius * pose.glow_radius_scale, 0.0, TAU, 48, pose.glow_color,
					radius * pose.glow_width_scale, true)
	canvas.draw_set_transform(center, 0.0, fixed_scale)
	canvas.draw_texture_rect(SHADOW, rect, false)
	canvas.draw_set_transform(center, facing_angle, body_scale)
	canvas.draw_texture_rect(BODY_MASK, rect, false, body_color)
	var pattern_mask: Texture2D = _pattern_mask()
	if pattern_mask != null:
		canvas.draw_texture_rect(pattern_mask, rect, false, tone_color)
	canvas.draw_texture_rect(BUMPER_MASK, rect, false, bumper_color)
	canvas.draw_texture_rect(DOME_MASK, rect, false, sensor_color)
	canvas.draw_set_transform(center, facing_angle, decal_scale)
	canvas.draw_texture_rect(DECAL_MASK, rect, false, decal_color)
	canvas.draw_set_transform(center, facing_angle, body_scale)
	canvas.draw_texture_rect(INNER_LINE, rect, false)
	canvas.draw_texture_rect(OUTLINE, rect, false)
	canvas.draw_set_transform(center, 0.0, fixed_scale)
	canvas.draw_texture_rect(HIGHLIGHT, rect, false)
	canvas.draw_set_transform(center, facing_angle, body_scale)
	canvas.draw_texture_rect(eyes, rect, false, eye_tint)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The mask for the current pattern, or null for a plain body.
func _pattern_mask() -> Texture2D:
	if pattern_kind == PartOption.PatternKind.NONE:
		return null
	var best: Texture2D = null
	var best_gap: int = 0
	for key: Vector2i in PATTERN_MASKS:
		if key.x != int(pattern_kind):
			continue
		var gap: int = absi(key.y - pattern_count)
		if best == null or gap < best_gap:
			best = PATTERN_MASKS[key]
			best_gap = gap
	return best
