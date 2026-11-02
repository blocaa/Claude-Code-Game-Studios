class_name MessItem
extends Node2D
## One piece of mess on a tile. Pure view: draws its type's colour and shape.
## Implements: design/game-brief.md MVP feature 2; story-002-mess-pickup-combo.

## Inner radius of the star as a fraction of its outer radius.
const STAR_INNER_RATIO: float = 0.45
## Vertex count used to approximate the circle.
const CIRCLE_SIDES: int = 24
## Outline darkening so pale colours still read on a pale floor.
const OUTLINE_DARKEN: float = 0.55
const OUTLINE_WIDTH: float = 2.0

## The kind of mess this item is.
var mess_type: MessType
## The maze tile the item sits on.
var cell: Vector2i

var _radius: float = 0.0


## Places the item at the centre of `p_cell`.
func setup(p_type: MessType, p_cell: Vector2i, cell_size: int) -> void:
	mess_type = p_type
	cell = p_cell
	_radius = float(cell_size) * p_type.radius_fraction
	position = (Vector2(p_cell) + Vector2(0.5, 0.5)) * float(cell_size)


func _draw() -> void:
	var points: PackedVector2Array = _shape_points()
	draw_colored_polygon(points, mess_type.color)
	points.append(points[0])
	draw_polyline(points, mess_type.color.darkened(OUTLINE_DARKEN), OUTLINE_WIDTH)


func _shape_points() -> PackedVector2Array:
	match mess_type.shape:
		MessType.Shape.CIRCLE:
			return _regular_polygon(CIRCLE_SIDES, 0.0)
		MessType.Shape.SQUARE:
			return _regular_polygon(4, -PI / 4.0)
		MessType.Shape.TRIANGLE:
			return _regular_polygon(3, -PI / 2.0)
		MessType.Shape.DIAMOND:
			return _regular_polygon(4, -PI / 2.0)
		MessType.Shape.HEXAGON:
			return _regular_polygon(6, 0.0)
		_:
			return _star_polygon()


func _regular_polygon(sides: int, start_angle: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in sides:
		points.append(Vector2.from_angle(start_angle + TAU * float(i) / float(sides)) * _radius)
	return points


func _star_polygon() -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 10:
		var r: float = _radius if i % 2 == 0 else _radius * STAR_INNER_RATIO
		points.append(Vector2.from_angle(-PI / 2.0 + TAU * float(i) / 10.0) * r)
	return points
