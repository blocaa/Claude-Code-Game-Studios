class_name MessItem
extends Node2D
## One piece of mess (or a coin) on a tile. Pure view: draws its type's sprite, which carries the
## type's colour, shape, 2 px Toy Ink outline and shine dot. Completely still (art bible section 5).
## Implements: design/game-brief.md MVP feature 2; story-002-mess-pickup-combo; story-008-art-pipeline-toy-sprites.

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
	draw_texture_rect(mess_type.texture, Rect2(-_radius, -_radius, _radius * 2.0, _radius * 2.0), false)
