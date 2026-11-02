extends Node
## Test-only capture helper for story 003: drives the maze demo through a fixed
## waypoint route so a recording shows Super Wheels (faster bot, ring), Dual Brushes
## picked up while Super Wheels still runs (two rings), Dual Brushes sweeping mess
## beside the path, and both rings emptying and expiring. Not game code.
## The scene shortens the power-up durations on its own config copies; the shipped
## .tres files are untouched.
## Frame numbers are process frames (equal to drawn frames when recording; also advance headless).
## Run: godot --path . --write-movie <out>.png --quit-after 3000 res://tests/capture/story_003_autopilot.tscn

## Cells to visit in order; the route between two of them is the shortest floor path.
## (1,3) Super Wheels pickup, (4,7) Dual Brushes pickup (see maze_demo.tscn).
@export var waypoints: Array[Vector2i] = [
	Vector2i(1, 3), Vector2i(1, 9), Vector2i(3, 9), Vector2i(3, 7), Vector2i(4, 7),
	Vector2i(7, 7), Vector2i(7, 1), Vector2i(5, 1), Vector2i(5, 3), Vector2i(3, 3),
	Vector2i(3, 1), Vector2i(1, 1), Vector2i(1, 6), Vector2i(7, 6),
]
## Frames to keep recording after the last power-up expires, so the final state is visible.
@export var frames_after_last_expiry: int = 60

var _path: Array[Vector2i] = []
var _step: int = 0
var _bot_cell: Vector2i
var _expired_count: int = 0
var _quit_at: int = -1

@onready var _demo: Node2D = $MazeDemo
@onready var _vacuum: Vacuum = $MazeDemo/Vacuum
@onready var _spawner: MessSpawner = $MazeDemo/MessSpawner
@onready var _powerups: PowerUpSpawner = $MazeDemo/PowerUpSpawner


## Tracks the bot's cell in _enter_tree so this handler runs before the demo's own
## cell_entered handler; pickup log lines then carry the cell being entered.
func _enter_tree() -> void:
	get_node("MazeDemo/Vacuum").cell_entered.connect(_on_cell_entered)


func _ready() -> void:
	_bot_cell = _demo.start_cell
	_path = _build_path(_demo.start_cell)
	_spawner.mess_picked_up.connect(func(mess_type: MessType, combo_count: int) -> void:
		print("FRAME %d pickup %s combo=%d bot=%s" % [Engine.get_process_frames(), mess_type.id, combo_count, _bot_cell]))
	_powerups.effects.power_up_started.connect(func(config: PowerUpConfig) -> void:
		print("FRAME %d power_up_started %s duration=%.1f speed_x=%.2f reach=%d bot=%s" % [
			Engine.get_process_frames(), config.id, config.duration_seconds,
			_powerups.effects.get_speed_multiplier(), _powerups.effects.get_pickup_reach(), _bot_cell]))
	_powerups.effects.power_up_refreshed.connect(func(config: PowerUpConfig) -> void:
		print("FRAME %d power_up_refreshed %s" % [Engine.get_process_frames(), config.id]))
	_powerups.effects.power_up_expired.connect(func(config: PowerUpConfig) -> void:
		_expired_count += 1
		print("FRAME %d power_up_expired %s speed_x=%.2f reach=%d" % [
			Engine.get_process_frames(), config.id,
			_powerups.effects.get_speed_multiplier(), _powerups.effects.get_pickup_reach()])
		if _expired_count == _demo.power_ups.size():
			_quit_at = Engine.get_process_frames() + frames_after_last_expiry)
	_request_next()


func _process(_delta: float) -> void:
	if _quit_at >= 0 and Engine.get_process_frames() >= _quit_at:
		print("FRAME %d done" % Engine.get_process_frames())
		get_tree().quit()


func _on_cell_entered(cell: Vector2i) -> void:
	_bot_cell = cell
	_step += 1
	_request_next()


func _request_next() -> void:
	if _step + 1 < _path.size():
		_vacuum.request_heading(_path[_step + 1] - _path[_step])


## Joins the waypoints (starting from `start`) with breadth-first shortest floor paths.
func _build_path(start: Vector2i) -> Array[Vector2i]:
	var path: Array[Vector2i] = [start]
	for target: Vector2i in waypoints:
		path.append_array(_shortest_path(path.back(), target))
	return path


## Shortest floor path from `from` to `to`, excluding `from`, including `to`.
func _shortest_path(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var came_from: Dictionary[Vector2i, Vector2i] = {from: from}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty() and not came_from.has(to):
		var here: Vector2i = queue.pop_front()
		for dir: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
			var next_cell: Vector2i = here + dir
			if not came_from.has(next_cell) and not _demo._is_wall(next_cell):
				came_from[next_cell] = here
				queue.append(next_cell)
	var reversed: Array[Vector2i] = []
	var cursor: Vector2i = to
	while cursor != from:
		reversed.append(cursor)
		cursor = came_from[cursor]
	reversed.reverse()
	return reversed
