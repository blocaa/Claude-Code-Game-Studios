class_name SaveService
extends RefCounted
## Loads, holds and saves the `PlayerProfile` through an injected `SaveStore` (a `user://` file in
## the game, an in-memory store in tests). Every change made through this service is saved at once.
## The save file is the one data boundary: `load_profile` validates everything in it and falls back
## to a fresh default profile (never a crash) when the file is missing, empty, not JSON, has the
## wrong types, a negative coin count, an unknown item id or a look wearing something not owned.
## File format (version 2), JSON:
##   {"version": 2, "coins": 0, "unlocked": ["body_grape"],
##    "look": {"body": "body_sunny", "bumper": ..., "sensor": ..., "decal": ..., "pattern": ..., "tone": ...},
##    "best_stars": {"kitchen_01": 3}, "sound_on": true, "rooms_seen": ["living_room"]}
## Version 1 files (the same without "rooms_seen") still load; the next save writes version 2.
## "sound_on" is optional (story-007): a missing field, or one that is not a true/false value, means
## sound on, so older saves still load and the rest of the save is never discarded over it.
## "rooms_seen" (story-015) lists the rooms whose unlock pop was shown. A version 1 file has none; in a
## version 2 file a missing field, or one that is not a list of non-empty text, means none seen, and the
## rest of the save is never discarded over it.
## Implements: design/game-brief.md MVP features 6 + 7; story-006-garage-save, story-007-placeholder-sound-set,
## story-015-rooms-and-unlocks.

## The `version` written to the save file.
const FORMAT_VERSION: int = 2
## The oldest `version` still loaded.
const OLDEST_FORMAT_VERSION: int = 1
## Largest believable coin total; anything above is treated as a corrupt file.
const MAX_COINS: int = 999999999
## Most stars a level can have.
const MAX_STARS: int = 3

## The profile in use. Replaced by `load_profile`.
var profile: PlayerProfile

var _store: SaveStore
var _catalog: PartsCatalog


## `store` is where the text lives; `catalog` is used to validate ids and to build the default look.
func _init(store: SaveStore, catalog: PartsCatalog) -> void:
	_store = store
	_catalog = catalog
	profile = PlayerProfile.create_default(catalog)


## Reads the store into `profile` and returns it. Anything wrong with the saved data gives a fresh
## default profile instead (a missing save is normal on the first launch and not reported).
func load_profile() -> PlayerProfile:
	var loaded: PlayerProfile = null
	if _store.exists():
		loaded = _parse(_store.read_text())
	profile = loaded if loaded != null else PlayerProfile.create_default(_catalog)
	return profile


## Writes `profile` to the store. Returns false when it could not be stored.
func save_profile() -> bool:
	var unlocked_ids: Array = []
	for item_id: StringName in profile.unlocked:
		unlocked_ids.append(String(item_id))
	unlocked_ids.sort()
	var look_ids: Dictionary = {}
	for layer: StringName in profile.look:
		look_ids[String(layer)] = String(profile.look[layer])
	var stars: Dictionary = {}
	for level_id: StringName in profile.best_stars:
		stars[String(level_id)] = profile.best_stars[level_id]
	var seen_ids: Array = []
	for room_id: StringName in profile.rooms_seen:
		seen_ids.append(String(room_id))
	seen_ids.sort()
	var data: Dictionary = {
		"version": FORMAT_VERSION,
		"coins": profile.coins,
		"unlocked": unlocked_ids,
		"look": look_ids,
		"best_stars": stars,
		"sound_on": profile.sound_on,
		"rooms_seen": seen_ids,
	}
	return _store.write_text(JSON.stringify(data, "\t"))


## Adds coins to the profile and saves.
func add_coins(amount: int) -> void:
	profile.add_coins(amount)
	save_profile()


## Buys an item and saves. Returns false and changes nothing when it is already owned or the
## coins do not cover `price`.
func try_buy(item_id: StringName, price: int) -> bool:
	if not profile.try_buy(item_id, price):
		return false
	save_profile()
	return true


## Turns the game's sound on or off in the profile and saves.
func set_sound_on(on: bool) -> void:
	profile.sound_on = on
	save_profile()


## Remembers that the unlock pop of room `room_id` was shown, and saves.
func mark_room_seen(room_id: StringName) -> void:
	profile.rooms_seen[room_id] = true
	save_profile()


## Makes the bot wear option `option_id` on `layer` and saves. Returns false and changes nothing
## when the catalog has no such option for that layer or the player does not own it yet.
func set_look_part(layer: StringName, option_id: StringName) -> bool:
	var option: PartOption = _catalog.find(layer, option_id)
	if option == null or not profile.owns(option.id, option.price):
		return false
	profile.look[layer] = option_id
	save_profile()
	return true


## Records a finished level (best stars, coins for new stars only) and saves. Returns the coins awarded.
func record_level_result(level_id: StringName, stars: int, coins_per_star: int) -> int:
	var awarded: int = profile.apply_level_result(level_id, stars, coins_per_star)
	save_profile()
	return awarded


## Turns saved text into a profile, or returns null (after a warning) when anything is invalid.
func _parse(text: String) -> PlayerProfile:
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		return _reject("not valid JSON")
	if not json.data is Dictionary:
		return _reject("the top level is not an object")
	var data: Dictionary = json.data
	if not _is_whole_number(data.get("version")) \
			or int(data["version"]) < OLDEST_FORMAT_VERSION or int(data["version"]) > FORMAT_VERSION:
		return _reject("unknown version")
	if not _is_whole_number(data.get("coins")) or int(data["coins"]) < 0 or int(data["coins"]) > MAX_COINS:
		return _reject("bad coin count")
	var result: PlayerProfile = PlayerProfile.new()
	result.coins = int(data["coins"])

	if not data.get("unlocked") is Array:
		return _reject("unlocked is not a list")
	for entry: Variant in data["unlocked"]:
		if not entry is String or _catalog.find_item(StringName(entry)) == null:
			return _reject("unknown unlocked item")
		result.unlocked[StringName(entry)] = true

	if not data.get("look") is Dictionary:
		return _reject("look is not an object")
	var look_ids: Dictionary = data["look"]
	for layer: StringName in PartsCatalog.LAYERS:
		var option_id: Variant = look_ids.get(String(layer))
		if not option_id is String:
			return _reject("look has no %s" % layer)
		var option: PartOption = _catalog.find(layer, StringName(option_id))
		if option == null or not result.owns(option.id, option.price):
			return _reject("look wears an unknown or locked %s" % layer)
		result.look[layer] = option.id

	if not data.get("best_stars") is Dictionary:
		return _reject("best_stars is not an object")
	var stars: Dictionary = data["best_stars"]
	for level_id: Variant in stars:
		var count: Variant = stars[level_id]
		if not level_id is String or String(level_id).is_empty() \
				or not _is_whole_number(count) or int(count) < 0 or int(count) > MAX_STARS:
			return _reject("bad best stars")
		result.best_stars[StringName(level_id)] = int(count)

	var sound_value: Variant = data.get("sound_on", true)
	result.sound_on = sound_value if sound_value is bool else true

	if int(data["version"]) >= 2:
		result.rooms_seen = _parse_rooms_seen(data.get("rooms_seen"))
	return result


## The set of room ids in `value`; empty when `value` is missing or not a list of non-empty text.
func _parse_rooms_seen(value: Variant) -> Dictionary[StringName, bool]:
	var seen: Dictionary[StringName, bool] = {}
	if not value is Array:
		return seen
	for entry: Variant in value:
		if not entry is String or String(entry).is_empty():
			return {}
		seen[StringName(entry)] = true
	return seen


func _reject(reason: String) -> PlayerProfile:
	push_warning("Save file ignored, starting a fresh profile: %s" % reason)
	return null


## True for a finite number with no fraction (JSON numbers arrive as floats).
func _is_whole_number(value: Variant) -> bool:
	if not (value is float or value is int):
		return false
	var number: float = value
	return is_finite(number) and number == floorf(number)
