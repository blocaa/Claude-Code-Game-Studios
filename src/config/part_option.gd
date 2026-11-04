class_name PartOption
extends Resource
## One entry of the parts catalog: a colour swatch for a bot layer, or a two-tone body pattern.
## `id` must be unique across the whole catalog (it is the key in saved unlocks), so prefix it
## with the layer, e.g. `body_cherry`. A `price` of 0 means free from the start.
## Implements: design/game-brief.md MVP feature 6; story-006-garage-save.

## What a pattern draws on the body, in the second tone colour. Used by the pattern layer only.
enum PatternKind { NONE, STRIPES, DOTS, STARS, CHECKER }

## Unique id, stored in the save file.
@export var id: StringName = &""
## The swatch colour (ignored by pattern options; they use the chosen second tone).
@export var color: Color = Color.WHITE
## Coins to unlock. 0 = free.
@export_range(0, 9999) var price: int = 0
## Pattern options only: what is drawn.
@export var pattern_kind: PatternKind = PatternKind.NONE
## Pattern options only: stripes = number of tone stripes, dots / stars = how many fit across the
## bot, checker = squares per side.
@export_range(1, 12) var pattern_count: int = 2
