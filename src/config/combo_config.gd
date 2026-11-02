class_name ComboConfig
extends Resource
## Tunable values for the combo meter and the colour-chain bonus.
## Implements: design/game-brief.md MVP feature 2; story-002-mess-pickup-combo.

## Max seconds between two pickups for the second to extend the combo.
## A longer gap resets the combo to 0.
@export var combo_window_seconds: float = 1.5

## Consecutive same-colour pickups within a combo needed to trigger the chain bonus.
## The streak restarts after each bonus.
@export var chain_length: int = 3

## Extra points awarded by one colour-chain bonus.
@export var chain_bonus_points: int = 50

## Number of sparkle particles in a chain-bonus burst.
@export var sparkle_count: int = 18

## Lifetime of a sparkle particle, in seconds.
@export var sparkle_lifetime_seconds: float = 0.7

## Initial sparkle speed in pixels per second.
@export var sparkle_speed: float = 110.0

## Drawn size multiplier of a sparkle particle (base particle is 1 pixel).
@export var sparkle_scale: float = 5.0
