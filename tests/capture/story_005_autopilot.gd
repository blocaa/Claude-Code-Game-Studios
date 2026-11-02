extends Node
## Test-only capture helper for story 005. Fully automatic; plays the real game flow
## (GameFlow: level select -> level -> end overlay -> retry / level select) so one recording shows:
##   1. the level select with no best stars,
##   2. kitchen_01 cleared by a depth-first tour of every floor tile -> win overlay (stars + coins),
##   3. the level select again with kitchen_01's best stars filled in,
##   4. a copy of kitchen_02 with a very short battery -> fail overlay (under 80% cleaned, 0 stars),
##      Retry (a fresh level, battery full, nothing cleaned), failing again, back to the level select,
##   5. kitchen_02 and kitchen_03 played for real -> a win overlay each, and the final level select.
## The tour is the same on every level. `star_overrides` raises one level's combo target on a
## copy of its LevelData so the run shows both a 3-star and a 2-star win (a config override;
## the star rule itself is untouched).
## Frame numbers are process frames (Engine.get_process_frames; get_frames_drawn is 0 headless).
## Run: godot --path . --write-movie <out>.png --fixed-fps 60 --quit-after 30000 res://tests/capture/story_005_autopilot.tscn

## Frames to linger on each screen so a recording shows it.
@export var hold_frames: int = 90
## Drain for the deliberate fail, in seconds per bar (the shipped battery_config.tres is untouched).
@export var fail_drain_seconds_per_bar: float = 0.4
## Per level id: {"combo_target": int, "battery_bars_target": int} applied to a copy of that level.
## Default: kitchen_02's combo target is raised above what the tour reaches, so that win shows 2 stars.
@export var star_overrides: Dictionary = {&"kitchen_02": {"combo_target": 40}}
## Safety net: give up if one level does not end within this many frames.
@export var max_frames_per_level: int = 12000

var _tour: Array[Vector2i] = []
var _step: int = 0
var _vacuum: Vacuum
var _level: Level
var _deadline: int = 0
var _wins: int = 0
var _fails: int = 0
var _results: Dictionary[StringName, int] = {}

@onready var _flow: GameFlow = $GameFlow


func _ready() -> void:
	_flow.level_select_shown.connect(func() -> void: _log("level_select_shown best_stars=%s coins=%d" % [_flow.best_stars, _flow.coins]))
	_flow.level_started.connect(_on_level_started)
	_flow.level_ended.connect(_on_level_ended)
	_flow.best_stars_changed.connect(func(level_id: StringName, stars: int) -> void:
		_log("best_stars_changed id=%s stars=%d" % [level_id, stars]))
	_run()


func _process(_delta: float) -> void:
	if _deadline > 0 and Engine.get_process_frames() > _deadline:
		_log("TIMEOUT a level did not end within %d frames" % max_frames_per_level)
		get_tree().quit(1)


func _run() -> void:
	await _frames(1)
	_log("level_select_shown (first screen) best_stars=%s coins=%d" % [_flow.best_stars, _flow.coins])
	await _frames(hold_frames)

	# 2. kitchen_01 for real, then 3. back to the select screen to see the stars land.
	await _play(_flow.levels[0])
	await _frames(hold_frames)
	_flow.level_end.select_pressed.emit()
	await _frames(hold_frames)

	# 4. A deliberate fail on a short-battery copy of kitchen_02, then Retry, fail again, back out.
	var short_battery: BatteryConfig = BatteryConfig.new()
	short_battery.drain_seconds_per_bar = fail_drain_seconds_per_bar
	var failing: LevelData = _flow.levels[1].duplicate()
	failing.battery_config = short_battery
	await _play(failing)
	await _frames(hold_frames)
	_log("retry pressed")
	_flow.level_end.retry_pressed.emit()
	await _frames(2)
	_log("after retry: level=%s cleaned=%d/%d bars=%d (fresh start expected: 0 cleaned, full battery)" % [
		_flow.current_level.level_data.id,
		_flow.current_level.get_node("MessSpawner").progress.picked,
		_flow.current_level.get_node("MessSpawner").progress.total,
		_flow.current_level.battery.get_bars()])
	await _flow.level_ended
	await _frames(hold_frames)
	_flow.level_end.select_pressed.emit()
	await _frames(hold_frames)

	# 5. The other two levels, played for real.
	await _play(_flow.levels[1])
	await _frames(hold_frames)
	_flow.level_end.select_pressed.emit()
	await _frames(1)
	await _play(_flow.levels[2])
	await _frames(hold_frames)
	_flow.level_end.select_pressed.emit()
	await _frames(hold_frames)

	_log("SUMMARY wins=%d fails=%d stars=%s best_stars=%s coins=%d -> %s" % [
		_wins, _fails, _results, _flow.best_stars, _flow.coins,
		"OK" if _wins == 3 and _fails == 2 else "UNEXPECTED outcome counts"])
	get_tree().quit()


## Picks `level_data` on the level select (as a tap would) and waits for the level to end.
func _play(level_data: LevelData) -> void:
	var data: LevelData = level_data
	if star_overrides.has(level_data.id):
		data = level_data.duplicate()
		data.combo_target = star_overrides[level_data.id].get("combo_target", data.combo_target)
		data.battery_bars_target = star_overrides[level_data.id].get("battery_bars_target", data.battery_bars_target)
		_log("star_override id=%s %s (capture-only copy; shipped .tres unchanged)" % [level_data.id, star_overrides[level_data.id]])
	_flow.level_select.level_chosen.emit(data)
	await _flow.level_ended


func _on_level_started(level_data: LevelData) -> void:
	_level = _flow.current_level
	_vacuum = _level.vacuum
	_deadline = Engine.get_process_frames() + max_frames_per_level
	_log("level_started id=%s battery_drain=%.1fs/bar targets=combo x%d,bars %d pet_seed=%d mess_seed=%d" % [
		level_data.id, _level.battery.config.drain_seconds_per_bar, level_data.combo_target,
		level_data.battery_bars_target, level_data.pet_seed, level_data.mess_seed])
	_tour = _build_tour(level_data.find_cell(LevelData.START))
	_step = 0
	_vacuum.cell_entered.connect(_on_cell_entered)
	_request_next()


func _on_level_ended(result: LevelResult) -> void:
	_deadline = 0
	if result.won:
		_wins += 1
	else:
		_fails += 1
	_results[result.level_id] = result.stars
	_log("%s id=%s stars=%d cleaned=%d%% combo=%d bars=%d coins=%d" % [
		"level_won" if result.won else "level_failed", result.level_id, result.stars,
		roundi(result.cleaned_fraction * 100.0), result.best_combo, result.bars_left, result.coins])


func _on_cell_entered(_cell: Vector2i) -> void:
	_step += 1
	_request_next()


func _request_next() -> void:
	if _step + 1 < _tour.size():
		_vacuum.request_heading(_tour[_step + 1] - _tour[_step])


## Depth-first walk over the level's floor tiles, including the backtracking moves.
func _build_tour(start: Vector2i) -> Array[Vector2i]:
	var tour: Array[Vector2i] = [start]
	var visited: Dictionary[Vector2i, bool] = {start: true}
	var stack: Array[Vector2i] = [start]
	while not stack.is_empty():
		var here: Vector2i = stack.back()
		var next_cell: Vector2i = here
		for dir: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
			var candidate: Vector2i = here + dir
			if not visited.has(candidate) and not _level.is_wall(candidate):
				next_cell = candidate
				break
		if next_cell == here:
			stack.pop_back()
			if not stack.is_empty():
				tour.append(stack.back())
		else:
			visited[next_cell] = true
			stack.append(next_cell)
			tour.append(next_cell)
	return tour


func _frames(count: int) -> void:
	var target: int = Engine.get_process_frames() + count
	while Engine.get_process_frames() < target:
		await get_tree().process_frame


func _log(message: String) -> void:
	print("FRAME %d %s" % [Engine.get_process_frames(), message])
