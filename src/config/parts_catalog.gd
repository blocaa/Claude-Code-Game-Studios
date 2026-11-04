class_name PartsCatalog
extends Resource
## The curated list of everything the Garage can paint: swatches for the body, bumper, sensor and
## decal layers, the second-tone colours, and the body patterns, each with its price in coins.
## The player can only pick what is listed here (no free-form colour entry).
## Implements: design/game-brief.md MVP feature 6; story-006-garage-save.

## Layer ids. A look maps each of these to the id of one `PartOption`.
const LAYER_BODY: StringName = &"body"
const LAYER_BUMPER: StringName = &"bumper"
const LAYER_SENSOR: StringName = &"sensor"
const LAYER_DECAL: StringName = &"decal"
## The body pattern (stripes, dots, ...).
const LAYER_PATTERN: StringName = &"pattern"
## The second colour the pattern is painted in.
const LAYER_TONE: StringName = &"tone"
## Every layer of a look.
const LAYERS: Array[StringName] = [LAYER_BODY, LAYER_BUMPER, LAYER_SENSOR, LAYER_DECAL, LAYER_PATTERN, LAYER_TONE]

@export var bodies: Array[PartOption] = []
@export var bumpers: Array[PartOption] = []
@export var sensors: Array[PartOption] = []
@export var decals: Array[PartOption] = []
@export var patterns: Array[PartOption] = []
## Second-tone colours for the body pattern.
@export var tones: Array[PartOption] = []
## The look a new profile starts with: layer id -> option id. Every option must be free.
@export var default_look: Dictionary = {}


## The options of `layer` in display order; empty for an unknown layer.
func get_options(layer: StringName) -> Array[PartOption]:
	match layer:
		LAYER_BODY:
			return bodies
		LAYER_BUMPER:
			return bumpers
		LAYER_SENSOR:
			return sensors
		LAYER_DECAL:
			return decals
		LAYER_PATTERN:
			return patterns
		LAYER_TONE:
			return tones
	return []


## The option with `option_id` in `layer`, or null when there is none.
func find(layer: StringName, option_id: StringName) -> PartOption:
	for option: PartOption in get_options(layer):
		if option.id == option_id:
			return option
	return null


## The option with `option_id` in any layer, or null when there is none.
func find_item(option_id: StringName) -> PartOption:
	for layer: StringName in LAYERS:
		var option: PartOption = find(layer, option_id)
		if option != null:
			return option
	return null


## A fresh copy of the starting look (layer id -> option id).
func get_default_look() -> Dictionary[StringName, StringName]:
	var look: Dictionary[StringName, StringName] = {}
	for layer: StringName in LAYERS:
		look[layer] = StringName(default_look[layer])
	return look
