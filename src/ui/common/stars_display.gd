class_name StarsDisplay
extends Control
## A row of big star shapes: `earned` of them solid gold, the rest hollow (an outline with
## the `hollow_color` inside), so earned and missing stars differ by shape fill, not by colour
## alone. Display only: set `earned` and size the control; it ignores the mouse.
## The level-end reward sequence stamps the earned stars one by one with `revealed` (how many of
## the earned stars show solid so far) and `set_star_scale` (a per-star stamp / squash scale).
## Implements: design/game-brief.md "Player goal & fail state"; story-005-levels-stars-scoring; story-012-menus-reward-sequence.

## Inner radius of the star as a fraction of its outer radius (a plump, friendly star).
const INNER_RATIO: float = 0.5
## Size of the coloured middle as a fraction of the whole star; the rest is the outline.
const MIDDLE_FRACTION: float = 0.74
## Share of the slot or height a star may fill.
const FILL_FRACTION: float = 0.92
const POINTS: int = 5
const EARNED_OUTLINE: Color = Color(0.72, 0.4, 0.05)
const EARNED_FILL: Color = Color(1.0, 0.82, 0.12)
const MISSING_OUTLINE: Color = Color(0.2, 0.149, 0.302)

## How many stars the row shows.
@export var star_count: int = 3
## What fills a missing star; set it to the colour of whatever sits behind the row.
@export var hollow_color: Color = Color(0.98, 0.95, 0.85)

## Stars drawn solid, 0..`star_count`.
var earned: int = 0:
	set(value):
		earned = value
		queue_redraw()
## How many of the `earned` stars are shown solid so far (the rest draw hollow). Large = all.
var revealed: int = 99:
	set(value):
		revealed = value
		queue_redraw()

var _scales: Dictionary[int, Vector2] = {}


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Scales star `index` around its own centre (1,1 = normal). Used for the stamp and squash.
func set_star_scale(index: int, star_scale: Vector2) -> void:
	_scales[index] = star_scale
	queue_redraw()


## Puts every star back to normal size.
func reset_scales() -> void:
	_scales.clear()
	queue_redraw()


## The centre of star `index` in this control's coordinates.
func star_center(index: int) -> Vector2:
	return Vector2(size.x / float(star_count) * (float(index) + 0.5), size.y * 0.5)


func _draw() -> void:
	var slot_width: float = size.x / float(star_count)
	var radius: float = minf(slot_width, size.y) * 0.5 * FILL_FRACTION
	for i: int in star_count:
		var center: Vector2 = star_center(i)
		var is_earned: bool = i < mini(earned, revealed)
		var factor: Vector2 = _scales.get(i, Vector2.ONE)
		draw_colored_polygon(_star_points(center, radius, factor), EARNED_OUTLINE if is_earned else MISSING_OUTLINE)
		draw_colored_polygon(_star_points(center, radius * MIDDLE_FRACTION, factor), EARNED_FILL if is_earned else hollow_color)


func _star_points(center: Vector2, radius: float, factor: Vector2) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in POINTS * 2:
		var r: float = radius if i % 2 == 0 else radius * INNER_RATIO
		points.append(center + Vector2.from_angle(-PI / 2.0 + TAU * float(i) / float(POINTS * 2)) * r * factor)
	return points
