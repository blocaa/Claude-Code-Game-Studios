class_name PhoneConfig
extends Resource
## Tunable values for how the game sits on a phone screen: the room kept clear around a camera
## cutout, rounded corner or gesture bar. Read by `SafeArea`.
## Implements: story-021-android-release (phone behaviour).

const SHARED_PATH: String = "res://src/config/phone_config.tres"

## Viewport pixels added to every screen edge that has a cutout or bar, so a button never touches it.
## An edge with no cutout (and every edge on desktop and web) gets nothing.
@export var safe_area_padding: float = 8.0
## No edge is ever pushed in by more than this many viewport pixels (a bad reading from a phone
## cannot squeeze the screens).
@export var max_inset: float = 200.0
## Preview aid for desktop and web only (ignored on a phone): pretend the screen has these insets, in
## viewport pixels, as (left, top, right, bottom), to see how the screens clear a notch or gesture bar.
## Keep it at zero in the shipped game.
@export var preview_insets: Vector4 = Vector4.ZERO


## The project's shared phone settings (loaded once; the engine caches it).
static func shared() -> PhoneConfig:
	return load(SHARED_PATH) as PhoneConfig
