class_name PetConfig
extends Resource
## Tunable values for the wandering pet hazard: how fast it walks, how it wanders,
## how close counts as a catch, and how the cat is drawn.
## Implements: design/game-brief.md MVP feature 3; story-004-battery-dock-pet.

## Walk speed in tiles per second. Keep it a bit slower than the bot (4.0).
@export_range(0.1, 12.0, 0.1, "or_greater") var move_speed_tiles_per_second: float = 3.0

## Chance (0..1) of turning back at a tile centre when it could walk on. It always
## turns back at a dead end. 0 never reverses by choice.
@export_range(0.0, 1.0, 0.01) var reverse_chance: float = 0.1

## The pet catches the bot when their centres are closer than this many tiles.
@export_range(0.1, 2.0, 0.05) var catch_distance_tiles: float = 0.6

## Drawn head radius as a fraction of the tile size.
@export_range(0.1, 0.5) var radius_fraction: float = 0.34

## Fur colour. Distinct from the bot (yellow) and the mess colours.
@export var body_color: Color = Color(0.5, 0.35, 0.6)

## Inner-ear and nose colour.
@export var accent_color: Color = Color(1.0, 0.6, 0.75)
