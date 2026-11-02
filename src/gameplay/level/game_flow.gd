class_name GameFlow
extends Node
## Ties the level screens together: level select -> level -> end overlay -> retry / next /
## level select. Holds the in-memory best stars per level and the coin total (Story 006 will
## persist them). A win or a 1-star fail raises a level's best stars if the new count is higher;
## coins come from the result (a win awards `stars * coins_per_star`).
## This is the entry scene's script (game_flow.tscn).
## Implements: design/game-brief.md MVP feature 5; story-005-levels-stars-scoring.

## Emitted whenever the level select is opened.
signal level_select_shown
## Emitted after a level was built and is running (also on a retry).
signal level_started(level_data: LevelData)
## Emitted when a level ended, after best stars and coins were updated and the overlay opened.
signal level_ended(result: LevelResult)
## Emitted when a level's best stars went up.
signal best_stars_changed(level_id: StringName, stars: int)

## The playable levels, in order (the level select lists them like this).
@export var levels: Array[LevelData] = []
## The scene built for a level; it must be a `Level`.
@export var level_scene: PackedScene

## Best stars per `LevelData.id` (a level never played has no entry).
var best_stars: Dictionary[StringName, int] = {}
## Coins collected so far.
var coins: int = 0
## The running level; null on the level select.
var current_level: Level
## The level select screen.
@onready var level_select: LevelSelect = $UiLayer/LevelSelect
## The end-of-level overlay.
@onready var level_end: LevelEnd = $UiLayer/LevelEnd

var _current_data: LevelData


func _ready() -> void:
	level_select.level_chosen.connect(start_level)
	level_end.retry_pressed.connect(retry)
	level_end.next_pressed.connect(_start_next_level)
	level_end.select_pressed.connect(show_level_select)
	show_level_select()


## Closes any running level and opens the level select with the current best stars and coins.
func show_level_select() -> void:
	_remove_level()
	level_end.visible = false
	level_select.show_levels(levels, best_stars, coins)
	level_select_shown.emit()


## Replaces any running level with a fresh one built from `level_data`.
func start_level(level_data: LevelData) -> void:
	_remove_level()
	_current_data = level_data
	current_level = level_scene.instantiate() as Level
	current_level.level_data = level_data
	current_level.level_won.connect(_on_level_finished)
	current_level.level_failed.connect(_on_level_finished)
	add_child(current_level)
	level_select.visible = false
	level_end.visible = false
	level_started.emit(level_data)


## Starts the current level again from scratch.
func retry() -> void:
	start_level(_current_data)


func _start_next_level() -> void:
	start_level(_next_level_after(_current_data.id))


func _on_level_finished(result: LevelResult) -> void:
	if result.stars > best_stars.get(result.level_id, 0):
		best_stars[result.level_id] = result.stars
		best_stars_changed.emit(result.level_id, result.stars)
	coins += result.coins
	level_end.show_result(result, _next_level_after(result.level_id) != null)
	level_ended.emit(result)


## The level listed after `level_id`, or null when it is the last one.
func _next_level_after(level_id: StringName) -> LevelData:
	for i: int in levels.size():
		if levels[i].id == level_id:
			return levels[i + 1] if i + 1 < levels.size() else null
	return null


func _remove_level() -> void:
	if current_level != null:
		remove_child(current_level)
		current_level.queue_free()
		current_level = null
