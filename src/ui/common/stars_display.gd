class_name StarsDisplay
extends Control
## A row of big star shapes: `earned` of them solid gold, the rest hollow (an outline with
## the `hollow_color` inside), so earned and missing stars differ by shape fill, not by colour
## alone. Display only: set `earned` and size the control; it ignores the mouse.
## Implements: design/game-brief.md "Player goal & fail state"; story-005-levels-stars-scoring.

## Inner radius of the star as a fraction of its outer radius (a plump, friendly star).
const INNER_RATIO: float = 0.5
## Size of the coloured middle as a fraction of the whole star; the rest is the outline.
const MIDDLE_FRACTION: float = 0.74
## Share of the slot or height a star may fill.
const FILL_FRACTION: float = 0.92
const POINTS: int = 5
const EARNED_OUTLINE: Color = Color(0.72, 0.4, 0.05)
const EARNED_FILL: Color = Color(1.0, 0.82, 0.12)
const MISSING_OUTLINE: Color = Color(0.45, 0.47, 0.55)

## How many stars the row shows.
@export var star_count: int = 3
## What fills a missing star; set it to the colour of whatever sits behind the row.
@export var hollow_color: Color = Color(0.98, 0.95, 0.85)

## Stars drawn solid, 0..`star_count`.
var earned: int = 0:
	set(value):
		earned = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var slot_width: float = size.x / float(star_count)
	var radius: float = minf(slot_width, size.y) * 0.5 * FILL_FRACTION
	for i: int in star_count:
		var center: Vector2 = Vector2(slot_width * (float(i) + 0.5), size.y * 0.5)
		var is_earned: bool = i < earned
		draw_colored_polygon(_star_points(center, radius), EARNED_OUTLINE if is_earned else MISSING_OUTLINE)
		draw_colored_polygon(_star_points(center, radius * MIDDLE_FRACTION), EARNED_FILL if is_earned else hollow_color)


func _star_points(center: Vector2, radius: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in POINTS * 2:
		var r: float = radius if i % 2 == 0 else radius * INNER_RATIO
		points.append(center + Vector2.from_angle(-PI / 2.0 + TAU * float(i) / float(POINTS * 2)) * r)
	return points
