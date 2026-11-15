class_name HudTheme
extends Resource
## The one shared place for the in-level HUD look: colours (art bible section 4), pill style,
## layout numbers, text sizes and the Fredoka font. Pills, the pause button and the pause menu
## read it; nothing else hardcodes a HUD colour or size.
## Implements: story-010-hud-pills; design/art/art-bible.md sections 4, 7 and 8.

## The OpenType axis tag for weight ("wght") as TextServer expects it as a dictionary key.
const WGHT_TAG: int = 2003265652

@export_group("Colours")
## Pill, card and panel fill. Cloud White since the 2026-11-04 colour pass (was Cream #FAF2D9);
## the name is kept so every reader stays the same.
@export var cream: Color = Color("FFFFFF")
@export var toy_ink: Color = Color("33264D")
@export var reward_gold: Color = Color("FFC21A")
@export var reward_gold_rim: Color = Color("B86B00")
@export var go_green: Color = Color("2FCB5A")
@export var battery_amber: Color = Color("FF8C1A")
@export var danger_red: Color = Color("F23326")
## The empty part of the Cleaned track.
@export var track_oat: Color = Color("E6D6AE")
## The filled part of the Cleaned track.
@export var track_fill: Color = Color("FFFFFF")
## A dark, empty battery slot (also a used-up catch paw).
@export var slot_empty: Color = Color("4B3F66")
## A catch paw still left (the cat's lilac).
@export var paw_lilac: Color = Color("B79CE0")
## The offset shadow under every pill (Toy Ink at 25%).
@export var shadow_color: Color = Color(0.2, 0.149, 0.302, 0.25)

@export_group("Pills")
@export var pill_radius: int = 28
@export var outline_width: int = 3
@export var shadow_offset: Vector2 = Vector2(3.0, 5.0)
## Space between a pill's edge and its content.
@export var pill_padding: float = 12.0

@export_group("Layout")
@export var screen_margin: float = 16.0
## Top of the first row; also the minimum distance kept from the top of the screen.
@export var row1_top: float = 28.0
@export var row1_height: float = 96.0
@export var row2_top: float = 136.0
@export var row2_height: float = 80.0
@export var pill_gap: float = 8.0
@export var pause_size: float = 96.0
@export var power_up_pill_width: float = 96.0
## The catches pill (centred under the maze): one paw per pet catch left. Its gap from the maze.
@export var catch_pill_width: float = 150.0
@export var catch_pill_height: float = 80.0
@export var catch_pill_gap: float = 16.0
@export var paw_size: float = 44.0
## A paw that was just lost pops from this scale back to 1.0 over `paw_pop_time` seconds.
@export var paw_pop_scale: float = 1.5
@export var paw_pop_time: float = 0.35
@export var combo_pill_width: float = 150.0
@export var battery_pill_width: float = 170.0

@export_group("Steering pad")
## The round steering pad at the bottom of the play screen (story-013): its diameter, its gap
## from the bottom edge, and how far right of the screen centre it sits (the paws pill is on its left).
## Owner change 2026-11-14: 200 -> 150 px (the pad took too much of the screen); knob, arrows and
## dead zone shrank with it.
@export var pad_diameter: float = 150.0
@export var pad_bottom_margin: float = 16.0
@export var pad_center_offset_x: float = 36.0
## Space kept between the bottom of the room and the top of the pad.
@export var pad_board_gap: float = 14.0
## The knob in the middle, and how far (px) it must move before it steers.
@export var pad_knob_diameter: float = 63.0
@export var pad_dead_zone: float = 14.0
## A press counts for the pad up to this share of its radius beyond its edge (easier for small fingers).
@export var pad_touch_slop: float = 0.15
## The four arrows: size, distance from the centre (share of the radius) and the lit colour.
@export var pad_arrow_size: float = 30.0
@export var pad_arrow_reach: float = 0.66
@export var pad_lit_color: Color = Color("FFC21A")
## Knob return speed when let go (share of the way back per second, higher is faster).
@export var pad_return_speed: float = 18.0

@export_group("Text")
## Fredoka (variable font); the weight axis picks SemiBold or Bold.
@export var font_file: Font
@export var weight_semibold: int = 600
@export var weight_bold: int = 700
@export var numeral_size: int = 40
@export var target_numeral_size: int = 32
@export var title_size: int = 56
@export var button_size: int = 32
## No HUD text is drawn under this size.
@export var min_text_size: int = 28

@export_group("Behaviour")
## A press that moves further than this (pixels) before release is a drag, not a Pause tap.
@export var pause_tap_slop: float = 20.0
## How fast the Cleaned fill catches up with the real value (higher = snappier).
@export var fill_smoothing: float = 12.0

## Low battery: seconds per pulse of the last bar (a sine, so about 1.25 Hz; never a flash) ...
@export var low_pulse_seconds: float = 0.8
## ... and how faint the last bar gets at the bottom of the sine (alpha).
@export_range(0.0, 1.0, 0.05) var low_pulse_min_alpha: float = 0.55

@export_group("Menu colours")
## The sky behind level select and the Garage.
@export var menu_sky: Color = Color("8ADBFF")
## Navigation buttons (levels, back, home, Garage).
@export var nav_blue: Color = Color("3D8BFF")
@export var retry_orange: Color = Color("FF8A1F")

@export_group("Menu layout")
## Smallest touch target side.
@export var touch_min: float = 96.0
@export var button_height: float = 112.0
@export var button_radius: int = 28
@export var hover_lighten: float = 0.12
@export var pressed_darken: float = 0.15
## Icons are at least 48 px; 56 is the default.
@export var icon_size: float = 56.0
@export var icon_outline: float = 3.0
@export_range(0.0, 1.0, 0.01) var icon_shadow_alpha: float = 0.18
## Icon shadow offset as a share of the icon size (down-right).
@export var icon_shadow_offset: Vector2 = Vector2(0.05, 0.07)
## Space between a button's edge and its icon, and between the icon and the label.
@export var icon_pad: float = 20.0
@export var icon_text_gap: float = 8.0
## An icon badge's radius as a multiple of the icon size.
@export var badge_ratio: float = 0.78
## Keyboard and gamepad focus ring: colour, width and the gap between it and the control's edge
## (outside it, or inside the outline for controls packed too tightly). A tap never shows it; the
## first key or gamepad press does.
@export var focus_ring_color: Color = Color("33264D")
@export var focus_ring_width: int = 4
@export var focus_ring_gap: int = 3
@export var panel_radius: int = 36
@export var panel_padding: int = 24
## Alpha of the Toy Ink veil behind the level-end card.
@export_range(0.0, 1.0, 0.05) var dim_alpha: float = 0.45
@export var card_header_size: int = 40
@export var results_panel_width: float = 468.0
@export var results_row_gap: int = 12
@export var results_stars_size: Vector2 = Vector2(420.0, 120.0)
@export var results_button_height: float = 132.0
## How much wider Retry is than a normal results button when there is no Next button.
@export var results_retry_stretch: float = 2.0

@export_group("Menu motion")
## Press squash: scale reached in `press_time` seconds.
@export var press_scale: float = 0.92
@export var press_time: float = 0.06
## Release overshoot: scale reached, and the total release time (overshoot then settle to 1.0).
@export var release_overshoot: float = 1.04
@export var release_time: float = 0.12
## Share of the release time spent going up to the overshoot (the rest settles back to 1.0).
@export_range(0.0, 1.0, 0.05) var release_overshoot_share: float = 0.6
## Appear: start scale, duration and the delay between neighbours.
@export var appear_from: float = 0.8
@export var appear_time: float = 0.22
@export var appear_stagger: float = 0.05

@export_group("Room cards")
## The room cards on the level select (story-015). Card height (well above the 96 px touch minimum)
## and the space between the card's edge, its picture and its text.
## 160 keeps all three room cards on a 540x960 screen without scrolling.
@export var room_card_height: float = 160.0
@export var room_card_pad: float = 24.0
## The picture of the room's floor and walls: side, wall thickness and corner radius.
@export var room_picture_size: float = 120.0
@export var room_picture_wall: float = 16.0
@export var room_picture_radius: int = 20
## The row under the room name (stars, stars still needed or "Coming soon"): its height, its icon
## size and the gap between icon and text.
@export var room_stats_height: float = 72.0
@export var room_stats_icon_size: float = 40.0
@export var room_stats_gap: float = 10.0
## The padlock over a locked room's picture (size) and the veil laid over that picture.
@export var room_lock_size: float = 64.0
@export var room_locked_veil: Color = Color(1.0, 1.0, 1.0, 0.45)
## How faint a "coming soon" card is (alpha of the whole card).
@export_range(0.0, 1.0, 0.05) var room_soon_alpha: float = 0.6
## Refused tap on a locked or coming-soon card: wobble angle (radians), seconds per swing and number
## of swings; the card's red ring (the only feedback under reduced motion) stays this many seconds.
@export var room_wobble_angle: float = 0.1
@export var room_wobble_step: float = 0.05
@export var room_wobble_swings: int = 3
@export var room_denied_flash_time: float = 0.5
## Unlock pop: scale reached, total time, share of the time spent growing (the rest settles back
## to 1.0) and the pause after the card has appeared.
@export var room_pop_scale: float = 1.18
@export var room_pop_time: float = 0.45
@export_range(0.0, 1.0, 0.05) var room_pop_up_share: float = 0.4
@export var room_pop_delay: float = 0.15

@export_group("Doors and switches")
## A door slab slides away over this many seconds when its switch is pressed (instant under reduced motion).
@export var door_open_seconds: float = 0.35
## A pressed switch plate sinks to this share of its size and dims to `switch_pressed_tint`, taking
## `switch_press_seconds` to do it.
@export_range(0.5, 1.0, 0.01) var switch_pressed_scale: float = 0.86
@export var switch_pressed_tint: Color = Color(0.68, 0.68, 0.74, 1.0)
@export var switch_press_seconds: float = 0.12
## Sparkles that pop over each door tile as it opens.
@export var door_sparkle_count: int = 3

@export_group("Hazards")
## A sock shrinks away over this many seconds when the bot is free of it (instant under reduced motion).
@export var sock_poof_seconds: float = 0.25
## Sparkles that pop over the tile as the sock goes.
@export var sock_poof_sparkle_count: int = 4

@export_group("Reward sequence")
## Pause before the first star, so the card has popped in.
@export var sequence_start_delay: float = 0.25
## Time between star stamps.
@export var star_interval: float = 0.35
## A star stamps from this scale down to 1.0 over `star_time`, then squashes by `star_squash` (a share) for `star_squash_time`.
@export var star_from: float = 1.6
@export var star_time: float = 0.18
@export var star_squash: float = 0.15
@export var star_squash_time: float = 0.1
## Burst particles: the first star's count, extra per later star, the hard cap (24), life, speed, size.
@export var burst_base: int = 8
@export var burst_step: int = 6
@export var burst_max: int = 24
@export var burst_lifetime: float = 0.45
@export var burst_speed: float = 240.0
@export var burst_particle_size: float = 7.0
## Each later star's burst is this much bigger (speed and size) per star.
@export var burst_growth: float = 0.25
## The slowest and smallest specks, as a share of `burst_speed` and `burst_particle_size`.
@export_range(0.0, 1.0, 0.05) var burst_speed_min_share: float = 0.6
@export_range(0.0, 1.0, 0.05) var burst_size_min_share: float = 0.7
## A burst is freed this long after its specks die.
@export var burst_free_delay: float = 0.2
## The score counts up over this long (ease-out cubic).
@export var count_up_time: float = 0.8
## Coin fountain: one coin per `coins_per_token` coins won, clamped to the min and max; start gap, arc-out time and radius, fan spread (radians), flight time, size.
@export var coins_per_token: int = 5
@export var coin_min: int = 6
@export var coin_max: int = 12
@export var coin_gap: float = 0.04
@export var coin_arc_time: float = 0.25
@export var coin_arc_radius: float = 130.0
@export var coin_arc_spread: float = 0.45
@export var coin_fly_time: float = 0.5
@export var coin_size: float = 40.0
## The coin counter pulses to this scale on each arrival, taking `counter_pulse_time` out and back.
@export var counter_pulse: float = 1.25
@export var counter_pulse_time: float = 0.12
## Results buttons go live this long after the card opens (also when the level ended mid-drag:
## a button only fires for a press that began after it went live).
@export var buttons_live_time: float = 0.5

const SHARED_PATH: String = "res://src/config/hud_theme.tres"

var _fonts: Dictionary[int, FontVariation] = {}


## The project's shared theme resource (loaded once; the engine caches it).
static func shared() -> HudTheme:
	return load(SHARED_PATH) as HudTheme


## A menu button box: the outlined rounded box, with the offset pill shadow when `raised`.
func make_button_box(fill: Color, raised: bool = true) -> StyleBoxFlat:
	var box: StyleBoxFlat = make_box(fill, true, button_radius)
	if raised:
		box.shadow_color = shadow_color
		box.shadow_size = 1
		box.shadow_offset = shadow_offset
	return box


## The keyboard and gamepad focus ring for a control whose corners have `radius`: a ring
## `focus_ring_gap` outside it, or with `inset` that far inside its outline (for controls whose
## neighbours are too close for an outside ring). Use it as the control's "focus" style; open
## screens with `grab_focus(true)` so it stays hidden until a key or gamepad press moves focus.
func make_focus_box(radius: int, inset: bool = false) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.draw_center = false
	box.border_color = focus_ring_color
	box.set_border_width_all(focus_ring_width)
	var reach: int = -(outline_width + focus_ring_gap) if inset else focus_ring_gap + focus_ring_width
	box.set_corner_radius_all(maxi(radius + reach, 0))
	box.set_expand_margin_all(float(reach))
	return box


## A Cream card with the Toy Ink outline and the standard padding (level-end card).
func make_panel_box() -> StyleBoxFlat:
	var box: StyleBoxFlat = make_box(cream, true, panel_radius)
	box.set_content_margin_all(float(panel_padding))
	return box


## The HUD font at `weight` (600 SemiBold, 700 Bold). Falls back to the engine default font
## when no font file is set.
func get_font(weight: int) -> Font:
	if font_file == null:
		return ThemeDB.fallback_font
	if not _fonts.has(weight):
		var variation: FontVariation = FontVariation.new()
		variation.base_font = font_file
		variation.variation_opentype = {WGHT_TAG: weight}
		_fonts[weight] = variation
	return _fonts[weight]


## A rounded box in `fill`; with `outlined` it gets the Toy Ink outline, without it is a plain shape.
## `radius` below 0 means the pill radius.
func make_box(fill: Color, outlined: bool = true, radius: int = -1) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(pill_radius if radius < 0 else radius)
	if outlined:
		box.border_color = toy_ink
		box.set_border_width_all(outline_width)
	return box
