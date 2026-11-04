class_name FeelConfig
extends Resource
## Tuning for the feel pass: squash/stretch pulses, eye holds, power-up glow, the combo pop, the mess
## bursts and the clean trail, and the cat's sit. Read by `BotFeel`; no gameplay value lives here.
## Scale amplitudes are added to (1, 1) in the bot's frame: x is across, y along its heading.
## Implements: story-011-feel-pass; design/art/art-bible.md sections 5, 7 and 8.

@export_group("Squash and stretch")
## Plain pickup: a small squash. Each pulse lasts 0.1 to 0.3 s (art bible section 7).
@export var pickup_amp: Vector2 = Vector2(0.08, -0.10)
@export_range(0.1, 0.3, 0.01) var pickup_seconds: float = 0.12
## Pickup that steps the combo: a bigger squash with ^ ^ eyes.
@export var combo_amp: Vector2 = Vector2(0.14, -0.18)
@export_range(0.1, 0.3, 0.01) var combo_seconds: float = 0.18
## Wall bump: squashed flat against the wall, squinting.
@export var bump_amp: Vector2 = Vector2(0.22, -0.30)
@export_range(0.1, 0.3, 0.01) var bump_seconds: float = 0.2
## Seconds after a bump pulse before the next bump may start one (a bot pushing on a wall keeps bumping).
@export_range(0.0, 2.0, 0.05) var bump_rest_seconds: float = 0.25
## Docking: a settle squash with happily closed eyes.
@export var dock_amp: Vector2 = Vector2(0.16, -0.20)
@export_range(0.1, 0.3, 0.01) var dock_seconds: float = 0.3
## Power-up pickup: a stretch pop.
@export var power_up_amp: Vector2 = Vector2(-0.14, 0.26)
@export_range(0.1, 0.3, 0.01) var power_up_seconds: float = 0.25
## Cat catch: a small squash, a hop away from the cat and a wobble.
@export var catch_amp: Vector2 = Vector2(0.10, -0.12)
@export_range(0.1, 0.3, 0.01) var catch_seconds: float = 0.3
## Hop away from the cat, in tiles.
@export_range(0.0, 0.5, 0.01) var catch_hop_tiles: float = 0.2
@export_range(0.0, 45.0, 1.0) var catch_wobble_degrees: float = 14.0
@export_range(0.5, 6.0, 0.5) var catch_wobble_cycles: float = 2.0
## Empty battery: the droopy squash the bot settles into.
@export var droop_amp: Vector2 = Vector2(0.14, -0.20)
@export_range(0.1, 0.3, 0.01) var droop_seconds: float = 0.3

@export_group("Eyes")
## How long an expression (squint, ^ ^, wide O, closed-happy) shows before the eyes go back.
@export_range(0.1, 0.3, 0.01) var eyes_hold_seconds: float = 0.3
## The closed blink when a power-up ends.
@export_range(0.1, 0.3, 0.01) var blink_seconds: float = 0.2
## How far the eyes take the power-up colour (0 = stay white, 1 = fully tinted).
@export_range(0.0, 1.0, 0.05) var eye_tint_strength: float = 0.45

@export_group("Power-up glow")
@export_range(1.0, 1.5, 0.01) var glow_radius_scale: float = 1.12
@export_range(0.02, 0.4, 0.01) var glow_width_scale: float = 0.16
@export_range(0.0, 1.0, 0.05) var glow_fill_alpha: float = 0.3
## When the last power-up ends the glow flickers off over this long ...
@export_range(0.1, 1.0, 0.05) var flicker_seconds: float = 0.3
## ... in this many on/off flickers ...
@export_range(1, 6) var flicker_count: int = 3
## ... dropping to this share of full glow in the off phases.
@export_range(0.0, 1.0, 0.05) var flicker_dim_alpha: float = 0.2

@export_group("Dock bolt")
## Seconds per bolt pulse while the bot is on the dock.
@export_range(0.2, 2.0, 0.05) var bolt_pulse_seconds: float = 0.5
## Extra bolt scale at the top of a pulse.
@export_range(0.0, 0.5, 0.01) var bolt_pulse_amount: float = 0.18

@export_group("Combo pop")
## A pickup that takes the combo to at least this count gets the pop and the ^ ^ eyes.
@export_range(2, 10) var combo_step_min: int = 2
@export_range(0.1, 1.0, 0.05) var pop_seconds: float = 0.4
## Text size in px. Never drawn under the HUD's minimum text size.
@export_range(28, 64) var pop_text_size: int = 32
@export var pop_padding: Vector2 = Vector2(14.0, 6.0)
@export_range(0.0, 40.0, 1.0) var pop_corner_radius: float = 20.0
## How high the pop rises, in tiles, and where it starts above the bot.
@export_range(0.0, 3.0, 0.05) var pop_rise_tiles: float = 0.8
@export_range(0.0, 1.5, 0.05) var pop_start_tiles: float = 0.55
## Sideways step between successive combo counts and the most it may ever move off the bot (px).
@export_range(0.0, 60.0, 1.0) var pop_spread_px: float = 18.0
@export_range(0.0, 60.0, 1.0) var pop_max_spread_px: float = 24.0
## The pop grows from this scale to full in `pop_scale_in_seconds`.
@export_range(0.1, 1.0, 0.05) var pop_start_scale: float = 0.6
@export_range(0.02, 0.3, 0.01) var pop_scale_in_seconds: float = 0.1
## Distance kept from the screen sides, in px.
@export_range(0.0, 60.0, 1.0) var pop_screen_margin: float = 8.0

@export_group("Particles")
## Hard limits (art bible section 8): particles in one burst, and in all live bursts together.
@export_range(1, 24) var max_burst_particles: int = 24
@export_range(1, 150) var max_particles_on_screen: int = 150
## Pickup burst in the mess colour.
@export_range(1, 24) var burst_amount: int = 14
@export_range(0.1, 2.0, 0.05) var burst_lifetime: float = 0.5
@export var burst_speed_min: float = 50.0
@export var burst_speed_max: float = 120.0
## Sprite scale (the white dot image is 48 px).
@export_range(0.05, 1.0, 0.01) var burst_scale: float = 0.22
## Sparkle trail: dots dropped behind the bot each tile.
@export_range(0, 24) var trail_amount: int = 3
@export_range(0.1, 2.0, 0.05) var trail_lifetime: float = 0.5
@export var trail_speed: float = 24.0
@export_range(0.05, 1.0, 0.01) var trail_scale: float = 0.16
@export var trail_color: Color = Color(1.0, 1.0, 1.0, 1.0)

@export_group("Cat sit")
## Longest the sit lasts, and how long it takes to sit down and to get up again.
@export_range(0.2, 3.0, 0.05) var cat_sit_seconds: float = 1.0
@export_range(0.05, 0.3, 0.01) var cat_sit_in_seconds: float = 0.2
## Seconds after a sit ends before another catch may start one.
@export_range(0.0, 3.0, 0.05) var cat_cooldown_seconds: float = 0.8
## Sitting shape, and the little "oops" perk (ears up) just after sitting.
@export var cat_sit_amp: Vector2 = Vector2(0.10, -0.16)
@export var cat_perk_amp: Vector2 = Vector2(-0.05, 0.14)
@export_range(0.05, 0.4, 0.01) var cat_perk_seconds: float = 0.2
@export_range(0.0, 90.0, 1.0) var cat_tail_flick_degrees: float = 35.0
@export_range(0.5, 6.0, 0.5) var cat_tail_flick_hz: float = 3.0
@export var cat_tail_color: Color = Color("C9B6EC")
@export var cat_tail_ink: Color = Color("33264D")
