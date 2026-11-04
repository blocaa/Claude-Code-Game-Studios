class_name BatteryConfig
extends Resource
## Tunable values for the battery, the dock recharge and the "uh-oh" feedback after a pet catch.
## Implements: design/game-brief.md MVP feature 3; story-004-battery-dock-pet.

## Number of battery bars when full.
@export_range(1, 12) var bar_count: int = 5

## Seconds of driving that drain one bar. Slow on purpose: tens of seconds per bar.
## The battery only drains while the bot is moving. Scale it with the bot's speed so a bar
## lasts the same distance (46 s at 2.6 tiles/s).
@export_range(0.1, 600.0, 0.1, "or_greater") var drain_seconds_per_bar: float = 46.0

## Seconds on the dock tile to refill one bar. The bot only stays on the dock tile for one
## tile of travel, so this is quick: the default fills an empty battery in one base-speed pass.
@export_range(0.01, 60.0, 0.01, "or_greater") var recharge_seconds_per_bar: float = 0.05

## Bars lost when a pet catches the bot (0 = a catch costs no battery). A catch never costs
## more than this.
@export_range(0, 12) var catch_cost_bars: int = 0

## Pet catches that end the level: the bot is "caught out" on this catch. 0 = catches never
## end the level. The HUD shows one paw per catch left.
@export_range(0, 12) var catches_to_fail: int = 2

## Seconds after a catch during which further catches cost nothing, so one catch
## can never cost several bars.
@export_range(0.0, 10.0, 0.1, "or_greater") var invulnerability_seconds: float = 2.0

## The bars turn amber when this many bars or fewer are left (HUD only).
@export_range(0, 12) var amber_at_bars: int = 3

## The bars turn red when this many bars or fewer are left (HUD only).
@export_range(0, 12) var red_at_bars: int = 1

## Seconds per blink phase of the bot while it is invulnerable after a catch.
@export_range(0.02, 1.0, 0.01) var blink_interval_seconds: float = 0.12

## Opacity of the bot in its dim blink phase (1.0 = no blink).
@export_range(0.0, 1.0, 0.05) var blink_dim_alpha: float = 0.3
