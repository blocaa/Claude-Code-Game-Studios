class_name PowerUpRing
extends Node2D
## Countdown rings around the bot: one arc per active power-up, in that power-up's
## colour, concentric when several are active. Each arc starts full at pickup and
## empties clockwise-from-the-end as time runs out. Parent it to the Vacuum to follow it.
## Implements: design/game-brief.md MVP feature 4; story-003-power-ups.

## Arc start: straight up.
const START_ANGLE: float = -PI / 2.0
const ARC_POINTS: int = 48
## Radius of the innermost ring, as a fraction of the tile size.
const BASE_RADIUS_FRACTION: float = 0.5
## Extra radius per additional ring, as a fraction of the tile size.
const RING_GAP_FRACTION: float = 0.12
const RING_WIDTH_FRACTION: float = 0.07
## Darkening and opacity of the faint track that shows the already-empty part of a ring.
const TRACK_DARKEN: float = 0.5
const TRACK_ALPHA: float = 0.35

## The effects whose remaining time is drawn. Set by whoever wires the scene.
var effects: PowerUpEffects
## Pixel size of one maze tile.
@export var cell_size: int = 48


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if effects == null:
		return
	var width: float = float(cell_size) * RING_WIDTH_FRACTION
	var ring_index: int = 0
	for config: PowerUpConfig in effects.get_active_configs():
		var radius: float = float(cell_size) * (BASE_RADIUS_FRACTION + RING_GAP_FRACTION * float(ring_index))
		var track_color: Color = Color(config.color.darkened(TRACK_DARKEN), TRACK_ALPHA)
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, ARC_POINTS, track_color, width)
		var remaining: float = effects.get_remaining_fraction(config.id)
		draw_arc(Vector2.ZERO, radius, START_ANGLE, START_ANGLE + TAU * remaining, ARC_POINTS, config.color, width)
		ring_index += 1
