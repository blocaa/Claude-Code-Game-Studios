class_name PetConfig
extends Resource
## Tunable values for one wandering pet animal: how fast it walks, how it wanders, how close
## counts as a catch, how big its sprite is drawn, and whether (and how long) it naps.
## One `Pet` script serves every animal; each animal is one instance of this config
## (`pet_config.tres` = the cat, never naps; `pet_dog.tres` = the dog, faster but naps often).
## Implements: design/game-brief.md MVP feature 3 + Phase 2 item 3; story-004-battery-dock-pet, story-018-living-room.

## Walk speed in tiles per second. Keep it slower than the bot (2.6): cat 1.9, dog 2.3.
@export_range(0.1, 12.0, 0.1, "or_greater") var move_speed_tiles_per_second: float = 1.9

## Chance (0..1) of turning back at a tile centre when it could walk on. It always
## turns back at a dead end. 0 never reverses by choice.
@export_range(0.0, 1.0, 0.01) var reverse_chance: float = 0.1

## The pet catches the bot when their centres are closer than this many tiles.
@export_range(0.1, 2.0, 0.05) var catch_distance_tiles: float = 0.6

## Half the drawn sprite size as a fraction of the tile size (0.5 = the sprite spans one tile).
@export_range(0.1, 1.0) var radius_fraction: float = 0.5

## The animal's sprite (exported by tools/export_art.gd; story-008): the cat is matte lilac with
## pointed ears and a curled tail, the dog is caramel with floppy ears and a short tail.
@export var texture: Texture2D

@export_group("Naps")
## Seconds the pet wanders before it lies down for a nap. 0 = it never naps (the cat).
@export_range(0.0, 60.0, 0.1, "or_greater") var wander_seconds: float = 0.0
## Random spread on each wander time: every wander lasts `wander_seconds` +/- up to this much.
@export_range(0.0, 10.0, 0.1) var wander_spread_seconds: float = 0.0
## Seconds one nap lasts. While napping the pet stands still, but it still catches a bot that
## drives into it (the catch rule is distance only).
@export_range(0.1, 30.0, 0.1, "or_greater") var nap_seconds: float = 2.5
## Random spread on each nap: every nap lasts `nap_seconds` +/- up to this much.
@export_range(0.0, 10.0, 0.1) var nap_spread_seconds: float = 0.0
## Shortest wander or nap once the spread is applied, so a large spread never gives a zero-length state.
@export_range(0.1, 10.0, 0.1) var min_state_seconds: float = 0.5
## Sprite drawn while napping (e.g. closed eyes). Null draws `texture` instead.
@export var nap_texture: Texture2D
## Tint of the sprite while napping (slightly dimmed so a sleeping pet reads as resting).
@export var nap_tint: Color = Color(0.85, 0.85, 0.92)
## Ink of the two "z" marks drawn above a napping pet (art bible Toy Ink).
@export var nap_mark_color: Color = Color("33264D")
## Halo under the "z" marks so they read on any floor.
@export var nap_mark_outline_color: Color = Color.WHITE


## True when this animal takes naps (`wander_seconds` above 0).
func naps() -> bool:
	return wander_seconds > 0.0
