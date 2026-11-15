class_name PlayerProfile
extends RefCounted
## Everything that is saved about the player: coins, unlocked paid items, the look the bot wears,
## the best stars per level and the rooms whose unlock pop was shown. Plain data plus the rules for changing it; it does no I/O (see
## `SaveService`). Coins never go below 0.
## Implements: design/game-brief.md MVP feature 6 + "Core loop"; story-006-garage-save.

## Coins collected and not yet spent.
var coins: int = 0
## Ids of paid items that were bought (used as a set).
var unlocked: Dictionary[StringName, bool] = {}
## The current look: layer id -> option id (see `PartsCatalog`).
var look: Dictionary[StringName, StringName] = {}
## Best stars per `LevelData.id` (a level never played has no entry).
var best_stars: Dictionary[StringName, int] = {}
## False when the player turned the game's sound off (story-007). New profiles start with sound on.
var sound_on: bool = true
## Ids of rooms whose unlock pop was already shown (used as a set; story-015).
var rooms_seen: Dictionary[StringName, bool] = {}


## A new player: no coins, nothing unlocked, the catalog's default look.
static func create_default(catalog: PartsCatalog) -> PlayerProfile:
	var profile: PlayerProfile = PlayerProfile.new()
	profile.look = catalog.get_default_look()
	return profile


## Adds `amount` coins (a negative amount takes coins away); the total never drops below 0.
func add_coins(amount: int) -> void:
	coins = maxi(0, coins + amount)


## True when the item can be used: free (`price` 0) or already bought.
func owns(item_id: StringName, price: int) -> bool:
	return price <= 0 or unlocked.has(item_id)


## Buys an item for `price` coins. Returns false and changes nothing when the item is already
## owned (free or bought) or the coins do not cover the price.
func try_buy(item_id: StringName, price: int) -> bool:
	if owns(item_id, price) or coins < price:
		return false
	coins -= price
	unlocked[item_id] = true
	return true


## Records a finished level. Coins are paid only for NEW stars: `max(0, stars - previous best)`
## times `coins_per_star`, wins and fails alike (a fail keeps at most 1 star, so it can only pay
## for a first star). Returns the coins awarded.
func apply_level_result(level_id: StringName, stars: int, coins_per_star: int) -> int:
	var new_stars: int = maxi(0, stars - best_stars.get(level_id, 0))
	if new_stars == 0:
		return 0
	best_stars[level_id] = stars
	var awarded: int = new_stars * maxi(0, coins_per_star)
	add_coins(awarded)
	return awarded
