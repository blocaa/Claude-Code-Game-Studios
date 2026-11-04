class_name MovementConfig
extends Resource
## Tunable values for grid steering.
## Implements: design/game-brief.md MVP feature 1; story-001-grid-steering.

## Relative turns the auto-bump tries, in order, when the tile ahead is a wall.
enum BumpTurn { RIGHT, LEFT, REVERSE }

## Glide speed in tiles per second. Calm on purpose: the players are young kids.
@export var move_speed_tiles_per_second: float = 2.6

## Auto-bump rule order (BumpTurn values). The first turn whose tile is open wins.
@export var bump_order: Array[int] = [BumpTurn.RIGHT, BumpTurn.LEFT, BumpTurn.REVERSE]

## Pointer/finger travel (in pixels) before a drag counts as a steering input.
@export var drag_threshold_pixels: float = 24.0
