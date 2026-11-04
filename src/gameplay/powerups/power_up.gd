class_name PowerUp
extends Node2D
## One power-up pickup lying on a tile. Pure view: draws its config's sprite, a hardware icon inside a
## white halo so it stands apart from the mess items.
## Implements: design/game-brief.md MVP feature 4; story-003-power-ups; story-008-art-pipeline-toy-sprites.

## Halo radius as a multiple of the icon radius; the sprite's square spans the halo.
const HALO_SCALE: float = 1.45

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
	# Configs built inline without a sprite (older capture scenes) draw nothing rather than erroring.
	if config.texture == null:
		return
	var half: float = _radius * HALO_SCALE
	draw_texture_rect(config.texture, Rect2(-half, -half, half * 2.0, half * 2.0), false)
