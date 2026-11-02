extends Node
## Test-only capture helper for story 002: drives the maze demo along a fixed
## depth-first tour of every floor cell so pickups, combos, chain bonuses and the
## room clear can be recorded with --write-movie. Not game code.
## Run: godot --path . --write-movie <out>.png --quit-after 3000 res://tests/capture/story_002_autopilot.tscn

## Frames to keep recording after the room clears, so the final readout is visible.
@export var frames_after_clear: int = 45

var _tour: Array[Vector2i] = []
var _step: int = 0
var _quit_at: int = -1

@onready var _demo: Node2D = $MazeDemo
@onready var _vacuum: Vacuum = $MazeDemo/Vacuum
@onready var _spawner: MessSpawner = $MazeDemo/MessSpawner


func _ready() -> void:
	_tour = _build_tour(_demo.start_cell)
	_vacuum.cell_entered.connect(_on_cell_entered)
	_spawner.mess_picked_up.connect(func(mess_type: MessType, combo_count: int) -> void:
		print("FRAME %d pickup %s combo=%d" % [Engine.get_frames_drawn(), mess_type.id, combo_count]))
	_spawner.chain_bonus_triggered.connect(func(_cell: Vector2i, bonus: int) -> void:
		print("FRAME %d chain_bonus +%d" % [Engine.get_frames_drawn(), bonus]))
	_spawner.room_cleared.connect(func() -> void:
		print("FRAME %d room_cleared" % Engine.get_frames_drawn())
		_quit_at = Engine.get_frames_drawn() + frames_after_clear)
	_request_next()


func _process(_delta: float) -> void:
	if _quit_at >= 0 and Engine.get_frames_drawn() >= _quit_at:
		get_tree().quit()


func _on_cell_entered(_cell: Vector2i) -> void:
	_step += 1
	_request_next()


func _request_next() -> void:
	if _step + 1 < _tour.size():
		_vacuum.request_heading(_tour[_step + 1] - _tour[_step])


## Depth-first walk over the demo's floor cells, including the backtracking moves.
func _build_tour(start: Vector2i) -> Array[Vector2i]:
	var tour: Array[Vector2i] = [start]
	var visited: Dictionary[Vector2i, bool] = {start: true}
	var stack: Array[Vector2i] = [start]
	while not stack.is_empty():
		var here: Vector2i = stack.back()
		var next_cell: Vector2i = here
		for dir: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
			var candidate: Vector2i = here + dir
			if not visited.has(candidate) and not _demo._is_wall(candidate):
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
