class_name MessType
extends Resource
## One kind of mess: its colour, its shape (so it reads without colour vision),
## its score value and its drawn size. One .tres instance per kind in src/config/mess_types/.
## Implements: design/game-brief.md MVP feature 2; story-002-mess-pickup-combo.

## Silhouettes used to tell mess types apart independent of colour (baked into `texture`).
enum Shape { CIRCLE, SQUARE, TRIANGLE, DIAMOND, STAR, HEXAGON }

## Stable identifier, e.g. &"pink_crumbs".
@export var id: StringName
## Human-readable name for HUD/debug.
@export var display_name: String
## Candy colour. Consecutive pickups with an equal colour build a colour chain.
@export var color: Color = Color.WHITE
## Silhouette drawn for this type.
@export var shape: Shape = Shape.CIRCLE
## Score awarded when the bot picks this type up.
@export var points: int = 10
## Drawn radius as a fraction of the tile size: the sprite is drawn in a square of twice this.
@export_range(0.1, 0.5) var radius_fraction: float = 0.28
## Sprite drawn for this type (exported from its SVG master by tools/export_art.gd; story-008).
@export var texture: Texture2D
