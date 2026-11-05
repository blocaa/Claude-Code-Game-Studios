class_name BotPreview
extends Control
## Draws the bot wearing a `VacuumLook`, centred and sized to fit the control. With `show_stage`
## it sits on a rounded floor with a soft shadow (the Garage preview). Display only: it ignores
## the mouse.
## The bot sprite brings its own drop shadow; the stage adds the soft floor shadow beneath it.
## With `highlight_layer` set (the Garage's open tab), a glowing ring circles that part and a
## bouncing arrow points at it, so a child sees which part the choices below will change. Both
## pulse and bounce unless `reduce_motion` is set.
## Implements: design/game-brief.md MVP feature 6; story-006-garage-save; story-008-art-pipeline-toy-sprites;
## owner change 2026-11-05 (Garage clarity).

## Kitchen Sand floor and Toy Ink rim (art bible section 4), so the preview shows the bot on the floor it plays on.
const STAGE_COLOR: Color = Color("F0E2C8")
const STAGE_BORDER_COLOR: Color = Color(0.2, 0.149, 0.302)
const STAGE_BORDER_WIDTH: int = 6
const STAGE_CORNER_RADIUS: int = 32
const SHADOW_COLOR: Color = Color(0.2, 0.15, 0.3, 0.18)
const SHADOW_DROP: float = 0.95
const SHADOW_SQUASH: float = 0.25
const SHADOW_SPREAD: float = 1.05
## Share of the control's smaller side the bot may fill.
const FILL_FRACTION: float = 0.9
## The highlight: a Toy Ink ring with a Sunny Yellow ring on it (reads on the sand stage and on any
## part colour), and an arrow in the same colours.
const GLOW_COLOR: Color = Color("FFC21A")
const GLOW_INK: Color = Color("33264D")
const GLOW_WIDTH: float = 7.0
const GLOW_INK_WIDTH: float = 13.0
## Extra ring radius at the top of each pulse, in pixels, and pulses per second.
const GLOW_PULSE_PX: float = 5.0
const GLOW_PULSE_HZ: float = 1.2
## The bumper's ring is an arc over the top of the bot: its radius (body radii) and end angles.
const BUMPER_ARC_RADIUS: float = 1.18
const BUMPER_ARC_FROM: float = -2.6529  # -152 degrees
const BUMPER_ARC_TO: float = -0.4887  # -28 degrees
const ARC_POINTS: int = 40
## The arrow: its size in pixels, the gap between its tip and the ring, how far it bounces and how often.
const ARROW_SIZE: float = 54.0
const ARROW_GAP: float = 10.0
const ARROW_BOUNCE_PX: float = 9.0
const ARROW_BOUNCE_HZ: float = 1.6
const ARROW_OUTLINE_PX: float = 4.0

## Draw the rounded floor and shadow behind the bot.
@export var show_stage: bool = false

## The part to point at (a `PartsCatalog` layer), or empty for none.
var highlight_layer: StringName = &"":
	set(value):
		highlight_layer = value
		set_process(not highlight_layer.is_empty() and not reduce_motion)
		queue_redraw()
## Holds the ring and arrow still.
var reduce_motion: bool = false:
	set(value):
		reduce_motion = value
		set_process(not highlight_layer.is_empty() and not reduce_motion)
		queue_redraw()

## The look to draw; nothing is drawn while it is null.
var look: VacuumLook:
	set(value):
		look = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if show_stage:
		var stage: StyleBoxFlat = StyleBoxFlat.new()
		stage.bg_color = STAGE_COLOR
		stage.border_color = STAGE_BORDER_COLOR
		stage.set_border_width_all(STAGE_BORDER_WIDTH)
		stage.set_corner_radius_all(STAGE_CORNER_RADIUS)
		draw_style_box(stage, Rect2(Vector2.ZERO, size))
	if look == null:
		return
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.5 * FILL_FRACTION / VacuumLook.EXTENT
	if show_stage:
		draw_set_transform(center + Vector2(0.0, radius * SHADOW_DROP), 0.0, Vector2(1.0, SHADOW_SQUASH))
		draw_circle(Vector2.ZERO, radius * SHADOW_SPREAD, SHADOW_COLOR)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	look.draw(self, center, radius)
	if not highlight_layer.is_empty():
		_draw_highlight(center, radius)


func _draw_highlight(center: Vector2, radius: float) -> void:
	var seconds: float = 0.0 if reduce_motion else Time.get_ticks_msec() / 1000.0
	var pulse: float = 0.5 + 0.5 * sin(seconds * TAU * GLOW_PULSE_HZ)
	var bounce: float = ARROW_BOUNCE_PX * (0.5 + 0.5 * sin(seconds * TAU * ARROW_BOUNCE_HZ))
	var tip: Vector2
	if highlight_layer == PartsCatalog.LAYER_BUMPER:
		var arc_radius: float = radius * BUMPER_ARC_RADIUS + pulse * GLOW_PULSE_PX
		_ring(center, arc_radius, BUMPER_ARC_FROM, BUMPER_ARC_TO)
		tip = center + Vector2.from_angle(BUMPER_ARC_TO) * (arc_radius + GLOW_INK_WIDTH * 0.5 + ARROW_GAP)
	else:
		var part: Vector2 = center + VacuumLook.part_center(highlight_layer) * radius
		var ring_radius: float = radius * VacuumLook.part_reach(highlight_layer) + pulse * GLOW_PULSE_PX
		_ring(part, ring_radius, 0.0, TAU)
		tip = part + Vector2(ring_radius + GLOW_INK_WIDTH * 0.5 + ARROW_GAP, 0.0)
	_arrow(tip + Vector2(bounce, 0.0))


func _ring(at: Vector2, ring_radius: float, from: float, to: float) -> void:
	draw_arc(at, ring_radius, from, to, ARC_POINTS, GLOW_INK, GLOW_INK_WIDTH, true)
	draw_arc(at, ring_radius, from, to, ARC_POINTS, GLOW_COLOR, GLOW_WIDTH, true)


## A left-pointing arrow whose tip is at `tip`.
func _arrow(tip: Vector2) -> void:
	var half: float = ARROW_SIZE * 0.5
	var shape: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in UiIcons.ARROW_LEFT_SHAPE:
		shape.append(tip + (point + Vector2(1.0, 0.0)) * half)
	for rim: PackedVector2Array in Geometry2D.offset_polygon(shape, ARROW_OUTLINE_PX, Geometry2D.JOIN_ROUND):
		draw_colored_polygon(rim, GLOW_INK)
	draw_colored_polygon(shape, GLOW_COLOR)
