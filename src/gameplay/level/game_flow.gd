class_name GameFlow
extends Node
## Ties the screens together: room cards -> a room's levels -> level -> end overlay -> retry / next /
## the room's levels, and room cards <-> Garage. A room is unlocked when the total of all best stars
## reaches its `stars_to_unlock` (derived, never saved); a room unlocked since the player last saw the
## room cards pops once, and is then remembered as seen in the profile. The player's profile (coins, unlocks, look, best
## stars) lives in a `SaveService`, loaded from `save_path` when the flow starts and saved after
## every win or fail, purchase and look change. A finished level raises its best stars if the new
## count is higher, and pays coins for NEW stars only: `max(0, stars - previous best) * coins_per_star`.
## It also owns the sound on/off setting (kept in the profile) and hands it to the `AudioRouter`.
## This is the entry scene's script (game_flow.tscn).
## Implements: design/game-brief.md MVP features 5 + 6 + 7 + Phase 2 item 3; story-005-levels-stars-scoring, story-006-garage-save,
## story-007-placeholder-sound-set, story-015-rooms-and-unlocks.

## Emitted whenever the level select is opened (the room cards or a room's levels).
signal level_select_shown
## Emitted after a level was built and is running (also on a retry).
signal level_started(level_data: LevelData)
## Emitted when a level ended, after best stars and coins were updated and the overlay opened.
signal level_ended(result: LevelResult)
## Emitted when a level's best stars went up.
signal best_stars_changed(level_id: StringName, stars: int)
## Emitted when the Garage was opened.
signal garage_shown

## The rooms, in the order the room cards list them. Each holds its levels and its look.
@export var rooms: Array[RoomData] = []
## The scene built for a level; it must be a `Level`.
@export var level_scene: PackedScene
## The parts catalog the profile's look refers to.
@export var catalog: PartsCatalog
## Where the profile is saved. Set it before the flow enters the tree. Empty keeps the profile in
## memory only (capture helpers that must never touch the player's real save).
@export var save_path: String = FileSaveStore.DEFAULT_PATH

## Loads and saves the player's profile.
var save_service: SaveService
## Every room's levels, in room order then level order. Read-only, derived from `rooms`.
var levels: Array[LevelData]:
	get:
		var all_levels: Array[LevelData] = []
		for room: RoomData in rooms:
			all_levels.append_array(room.levels)
		return all_levels
## Best stars per `LevelData.id` (a level never played has no entry). Read-only view of the profile.
var best_stars: Dictionary[StringName, int]:
	get:
		return save_service.profile.best_stars
## Coins collected and not spent. Read-only view of the profile.
var coins: int:
	get:
		return save_service.profile.coins
## True unless the player turned the sound off. Read-only view of the profile.
var sound_on: bool:
	get:
		return save_service.profile.sound_on
## The running level; null on the level select.
var current_level: Level
## The level select screen.
@onready var level_select: LevelSelect = $UiLayer/LevelSelect
## The end-of-level overlay.
@onready var level_end: LevelEnd = $UiLayer/LevelEnd
## The Garage screen.
@onready var garage: Garage = $UiLayer/Garage
## Plays the sound effects from the signals of the levels this flow starts (story-007).
@onready var audio_router: AudioRouter = $AudioRouter

var _current_data: LevelData
## The room of the level being played (or last shown); null when the level belongs to no room.
var _current_room: RoomData


func _ready() -> void:
	var store: SaveStore = MemorySaveStore.new() if save_path.is_empty() else FileSaveStore.new(save_path)
	save_service = SaveService.new(store, catalog)
	save_service.load_profile()
	audio_router.watch(self)
	audio_router.set_sound_on(sound_on)
	level_select.sound_toggled.connect(set_sound_on)
	level_select.level_chosen.connect(start_level)
	level_select.room_chosen.connect(show_room_levels)
	level_select.back_pressed.connect(show_room_select)
	level_select.garage_pressed.connect(show_garage)
	level_end.retry_pressed.connect(retry)
	level_end.next_pressed.connect(_start_next_level)
	level_end.select_pressed.connect(_show_current_room_levels)
	garage.closed.connect(show_room_select)
	show_room_select()


## Closes any running level and opens the level select on the room cards (its first screen).
func show_level_select() -> void:
	show_room_select()


## Closes any running level and opens the room cards with the current best stars and coins. A room
## that unlocked since the cards were last shown pops once and is saved as seen.
func show_room_select() -> void:
	_remove_level()
	level_end.visible = false
	garage.visible = false
	var popping: Array[RoomData] = []
	for room: RoomData in rooms:
		if room.stars_to_unlock > 0 and room.is_unlocked(best_stars) \
				and not save_service.profile.rooms_seen.has(room.id):
			popping.append(room)
	level_select.show_rooms(rooms, best_stars, coins, _current_look(), sound_on, popping)
	for room: RoomData in popping:
		save_service.mark_room_seen(room.id)
	level_select_shown.emit()


## Closes any running level and opens the level list of `room` (an unlocked room; the cards only
## offer those).
func show_room_levels(room: RoomData) -> void:
	_remove_level()
	_current_room = room
	level_end.visible = false
	garage.visible = false
	level_select.show_room_levels(room, best_stars, coins, sound_on)
	level_select_shown.emit()


## Turns all game sound on or off, remembers the choice in the saved profile and updates the
## level select's sound button.
func set_sound_on(on: bool) -> void:
	save_service.set_sound_on(on)
	audio_router.set_sound_on(on)
	level_select.show_sound(on)


## Opens the Garage on the player's profile.
func show_garage() -> void:
	_remove_level()
	level_select.visible = false
	level_end.visible = false
	garage.open(save_service)
	garage_shown.emit()


## Replaces any running level with a fresh one built from `level_data`; the bot wears the saved look.
func start_level(level_data: LevelData) -> void:
	_remove_level()
	_current_data = level_data
	current_level = level_scene.instantiate() as Level
	current_level.level_data = level_data
	current_level.look = _current_look()
	_current_room = _room_of(level_data.id)
	if _current_room != null:
		current_level.room_look = _current_room.look
	current_level.level_won.connect(_on_level_finished)
	current_level.level_failed.connect(_on_level_finished)
	add_child(current_level)
	# Deferred: Home fires from a button inside this level, which must finish its press before the
	# level is freed.
	current_level.hud.home_requested.connect(_show_current_room_levels, CONNECT_DEFERRED)
	level_select.visible = false
	level_end.visible = false
	garage.visible = false
	level_started.emit(level_data)


## Starts the current level again from scratch.
func retry() -> void:
	start_level(_current_data)


func _start_next_level() -> void:
	start_level(_next_level_after(_current_data.id))


func _on_level_finished(result: LevelResult) -> void:
	var previous_best: int = best_stars.get(result.level_id, 0)
	result.coins = save_service.record_level_result(result.level_id, result.stars, _current_data.coins_per_star)
	if result.stars > previous_best:
		best_stars_changed.emit(result.level_id, result.stars)
	level_end.show_result(result, _next_level_after(result.level_id) != null, coins)
	level_ended.emit(result)


func _current_look() -> VacuumLook:
	return VacuumLook.from_layers(save_service.profile.look, catalog)


## Opens the level list of the room being played; the room cards when the level has no room.
func _show_current_room_levels() -> void:
	if _current_room == null:
		show_room_select()
	else:
		show_room_levels(_current_room)


## The room that lists the level `level_id`, or null.
func _room_of(level_id: StringName) -> RoomData:
	for room: RoomData in rooms:
		for level_data: LevelData in room.levels:
			if level_data.id == level_id:
				return room
	return null


## The level listed after `level_id` in its own room, or null when it is the room's last one (or
## belongs to no room).
func _next_level_after(level_id: StringName) -> LevelData:
	var room: RoomData = _room_of(level_id)
	if room == null:
		return null
	for i: int in room.levels.size():
		if room.levels[i].id == level_id:
			return room.levels[i + 1] if i + 1 < room.levels.size() else null
	return null


func _remove_level() -> void:
	if current_level != null:
		remove_child(current_level)
		current_level.queue_free()
		current_level = null
