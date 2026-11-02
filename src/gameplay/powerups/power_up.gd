class_name PowerUp
extends Node2D
## One power-up pickup lying on a tile. Pure view: draws its config's colour and
## silhouette inside a pale halo so it stands apart from the mess items.
## Implements: design/game-brief.md MVP feature 4; story-003-power-ups.

## Inner radius of a spiky silhouette as a fraction of its outer radius.
const SPIKE_INNER_RATIO: float = 0.5
## Halo radius as a multiple of the silhouette radius.
const HALO_SCALE: float = 1.45
const HALO_COLOR: Color = Color(1.0, 1.0, 1.0, 0.7)
## Outline darkening so pale colours still read on a pale floor.
const OUTLINE_DARKEN: float = 0.55
const OUTLINE_WIDTH: float = 2.0
const HALO_ARC_POINTS: int = 32

## The kind of power-up this pickup grants.
var config: PowerUpConfig
## The maze tile the pickup sits on.
var cell: Vector2i

var _radius: float = 0.0


## Places the pickup at the centre of `p_cell`.
func setup(p_config: PowerUpConfig, p_cell: Vector2i, cell_size: int) -> void:
	config = p_config
	cell = p_cell
	_radius = float(cell_size) * p_config.radius_fraction
	position = (Vector2(p_cell) + Vector2(0.5, 0.5)) * float(cell_size)


func _draw() -> void:
	draw_circle(Vector2.ZERO, _radius * HALO_SCALE, HALO_COLOR)
	draw_arc(Vector2.ZERO, _radius * HALO_SCALE, 0.0, TAU, HALO_ARC_POINTS, config.color, OUTLINE_WIDTH)
	var points: PackedVector2Array = _silhouette_points()
	draw_colored_polygon(points, config.color)
	points.append(points[0])
	draw_polyline(points, config.color.darkened(OUTLINE_DARKEN), OUTLINE_WIDTH)


func _silhouette_points() -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	var vertex_count: int = config.sides * 2 if config.spiky else config.sides
	for i: int in vertex_count:
		var r: float = _radius
		if config.spiky and i % 2 == 1:
			r *= SPIKE_INNER_RATIO
		points.append(Vector2.from_angle(-PI / 2.0 + TAU * float(i) / float(vertex_count)) * r)
	return points
