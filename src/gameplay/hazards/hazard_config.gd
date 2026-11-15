class_name HazardConfig
extends Resource
## Tuning for the floor hazards: how long a sock tangles the bot, how fast it slides over a spill,
## and the size and speed of the tangle wiggle. No battery fields: a tangle and a slide cost nothing
## extra (the battery drains only while the bot is moving, and a tangled bot is not).
## Implements: design/game-brief.md Phase 2 item 4; story-017-socks-and-spills.

@export_group("Sock")
## Real seconds the bot is stuck on a sock. Super Wheels does not shorten it.
@export_range(0.2, 3.0, 0.05) var tangle_seconds: float = 1.0
## Peak sideways shake of the bot while tangled, in degrees (skipped under reduced motion).
@export_range(0.0, 45.0, 1.0) var tangle_wiggle_degrees: float = 12.0
## Shakes per second while tangled.
@export_range(0.5, 12.0, 0.5) var tangle_wiggle_hz: float = 6.0

@export_group("Spill")
## Speed of a slide in tiles per second, a little above the bot's normal speed. Ignores Super Wheels.
@export_range(1.0, 8.0, 0.1) var slide_speed_tiles_per_second: float = 3.6
