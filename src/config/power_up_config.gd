class_name PowerUpConfig
extends Resource
## One kind of power-up: how it looks on the floor, how long it lasts, and the
## effect values it contributes. One .tres instance per kind in src/config/power_ups/.
## Effects only multiply / add on top of the base configs; they never rewrite them.
## Implements: design/game-brief.md MVP feature 4; story-003-power-ups.

## Stable identifier, e.g. &"super_wheels".
@export var id: StringName
## Human-readable name for HUD/debug.
@export var display_name: String
## Pickup colour and countdown-ring colour.
@export var color: Color = Color.WHITE
## Corner count of the pickup silhouette (points, when `spiky`). Distinct per power-up so it reads without colour vision.
@export_range(3, 12) var sides: int = 8
## True draws a star with `sides` points instead of a plain polygon.
@export var spiky: bool = false
## Drawn pickup radius as a fraction of the tile size.
@export_range(0.1, 0.5) var radius_fraction: float = 0.34
## How long the effect lasts after pickup, in seconds. Brief range: 8-10 s.
@export_range(0.1, 60.0, 0.1, "or_greater") var duration_seconds: float = 9.0
## Multiplies the bot's move speed while active (1.0 = no change). Super Wheels.
@export_range(0.1, 4.0, 0.05, "or_greater") var speed_multiplier: float = 1.0
## Extra tiles picked up on each side of the bot's path while active (0 = none). Dual Brushes.
@export_range(0, 4) var pickup_reach: int = 0
