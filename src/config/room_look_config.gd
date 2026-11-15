class_name RoomLookConfig
extends Resource
## Colours and timings for how a room looks: floor tones, wall tint, the backdrop behind the maze,
## the clean-floor sparkles and the level-clear glow. One resource per room (Kitchen first).
## Floor colour, clean tone and wall tint are code tints over white / grey art, not extra textures.
## Implements: design/art/art-bible.md sections 2, 4, 6, 8; story-009-kitchen-room-look.

@export_group("Textures")
## Folder holding the env_* PNGs exported by tools/export_art.gd.
@export_dir var texture_dir: String = "res://assets/art/env/"
## File-name prefix of this room's four floor tiles in `texture_dir`: `<prefix>dirty_a.png`,
## `dirty_b`, `dirty_c` and `clean`. The Kitchen uses the sand tiles ("env_floor_"), the Living
## Room its wood planks ("env_floor_wood_", story-018-living-room).
@export var floor_prefix: String = "env_floor_"

@export_group("Floor")
## Dirty floor: Kitchen Oat (art bible section 4).
@export var floor_color: Color = Color("E2D8C4")
## The clean-tone target: Clean Sheen (art bible section 4).
@export var clean_color: Color = Color("F3FBF7")
## How far a cleaned tile moves from `floor_color` to `clean_color` (0..1). 0.8 is about 8% lighter
## in value, inside the 6-10% band the art bible allows.
@export_range(0.0, 1.0, 0.01) var clean_blend: float = 0.8

@export_group("Walls")
## Wall colour: cool slate (art bible section 4).
@export var wall_color: Color = Color("404D73")
## Grey the wall pieces are authored in (average of their face gradient). The tint is wall_color / this.
@export_range(0.3, 1.0, 0.01) var wall_base_gray: float = 0.62

@export_group("Backdrop")
## Colour behind and around the maze (art bible section 4 menu/backdrop sky).
@export var background_color: Color = Color("B8DEF2")
## Pixels of backdrop kept clear above the HUD text strip, which keeps its own look (story 010).
@export var backdrop_hud_gap: float = 8.0

@export_group("Sparkles")
## Half-size in pixels of the one sparkle shown when a tile turns clean.
@export var sparkle_size_px: float = 9.0
## Seconds a sparkle or glint lives.
@export var sparkle_life_seconds: float = 0.55
## Half-size of an occasional glint as a fraction of the cleaning sparkle.
@export_range(0.1, 1.0, 0.05) var glint_size_fraction: float = 0.6
## Average seconds between glints on cleaned tiles (the next gap is 0.5x to 1.5x this).
@export var glint_interval_seconds: float = 0.5
## Most sparkles and glints alive at once (keeps the draw count down).
@export_range(1, 32) var max_sparkles: int = 8
## Sparkle colour (white, art bible section 4).
@export var sparkle_color: Color = Color.WHITE

@export_group("Level clear")
## Multiplied over the whole floor when the level is won: warm, golden, bright.
@export var win_floor_tint: Color = Color(1.0, 0.97, 0.88)
## Colour of the golden glow washing in from the top-left on a win.
@export var win_glow_color: Color = Color(1.0, 0.82, 0.35)
## Peak strength of that glow (0..1).
@export_range(0.0, 1.0, 0.01) var win_glow_alpha: float = 0.18
## Seconds for the floor tint and glow to settle.
@export var win_tween_seconds: float = 0.6
## Sparkles thrown over the floor on a win.
@export_range(0, 32) var win_sparkle_count: int = 8
## Glints come this many times faster once the floor is clean.
@export_range(1.0, 10.0, 0.5) var win_glint_speedup: float = 3.0


## The tint that turns the grey wall art into `wall_color`.
func get_wall_tint() -> Color:
	return Color(wall_color.r / wall_base_gray, wall_color.g / wall_base_gray, wall_color.b / wall_base_gray)


## The cleaned-floor tone: `floor_color` moved `clean_blend` of the way to `clean_color`.
func get_clean_tone() -> Color:
	return floor_color.lerp(clean_color, clean_blend)
