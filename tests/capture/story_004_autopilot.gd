extends Node
## Test-only capture helper for story 004. Fully automatic; drives the maze demo so one
## recording shows: the battery full and draining while the bot patrols, the bot chasing
## the pet until it is caught (exactly one bar lost, the bot blinks), further contacts
## ignored during the invulnerability window, the bot driving to the dock and refilling
## to full, then a second patrol away from the dock until the battery is empty
## (`battery_empty` once, "Battery empty!", bot and pet frozen). Not game code.
## The scene shortens the drain on its own BatteryConfig copy and removes the power-ups
## (so the bot stays at base speed); the shipped .tres files are untouched. The pet keeps
## its shipped wander logic; only its seed is fixed here.
## Frame numbers are process frames (equal to drawn frames when recording; also advance headless).
## Run: godot --path . --write-movie <out>.png --fixed-fps 60 res://tests/capture/story_004_autopilot.tscn

enum Mode { PATROL, CHASE, TO_DOCK, DRAIN_OUT, DONE }

## Patrol loop. Outside TO_DOCK, paths are planned around the dock tile, so the only
## recharge in the recording is the deliberate one.
@export var patrol: Array[Vector2i] = [
	Vector2i(1, 5), Vector2i(7, 5), Vector2i(7, 1), Vector2i(5, 1),
	Vector2i(5, 3), Vector2i(3, 3), Vector2i(3, 1), Vector2i(1, 1),
]
## Seconds of patrolling (showing the drain) before the bot starts chasing the pet.
@export var chase_after_seconds: float = 4.0
## Pet wander seed for this recording.
@export var pet_seed: int = 1
## Frames to keep recording after the battery is empty, so the final state is visible.
@export var frames_after_empty: int = 90

var _mode: Mode = Mode.PATROL
var _bot_cell: Vector2i
var _patrol_index: int = 0
var _elapsed: float = 0.0
var _hit_just_now: bool = false
var _ignored_logged: bool = false
var _hits: int = 0
var _ignored_frames: int = 0
var _empty_count: int = 0
var _quit_at: int = -1

@onready var _demo: Node2D = $MazeDemo
@onready var _vacuum: Vacuum = $MazeDemo/Vacuum
@onready var _pet: Pet = $MazeDemo/Pet


## Sets the pet seed before the demo's _ready seeds the pet's RNG.
func _enter_tree() -> void:
	get_node("MazeDemo/Pet").rng_seed = pet_seed


func _ready() -> void:
	_bot_cell = _demo.start_cell
	var battery: Battery = _demo.battery
	_vacuum.cell_entered.connect(_on_cell_entered)
	battery.bars_changed.connect(func(bars: int) -> void:
		print("FRAME %d bars_changed bars=%d charge=%.2f bot=%s" % [_frame(), bars, battery.get_charge(), _bot_cell]))
	battery.caught.connect(_on_caught)
	_pet.caught_bot.connect(_on_pet_caught_bot)
	battery.recharge_started.connect(func() -> void:
		print("FRAME %d recharge_started bars=%d charge=%.2f" % [_frame(), battery.get_bars(), battery.get_charge()]))
	battery.fully_charged.connect(func() -> void:
		print("FRAME %d fully_charged bars=%d" % [_frame(), battery.get_bars()])
		if _mode == Mode.TO_DOCK:
			_set_mode(Mode.DRAIN_OUT))
	battery.battery_empty.connect(func() -> void:
		_empty_count += 1
		print("FRAME %d battery_empty count=%d bars=%d" % [_frame(), _empty_count, battery.get_bars()])
		_set_mode(Mode.DONE)
		_quit_at = _frame() + frames_after_empty)
	print("FRAME %d start bars=%d/%d drain=%.1fs/bar pet_seed=%d" % [
		_frame(), battery.get_bars(), battery.config.bar_count, battery.config.drain_seconds_per_bar, pet_seed])
	_steer()


func _process(delta: float) -> void:
	_elapsed += delta
	var battery: Battery = _demo.battery
	match _mode:
		Mode.PATROL:
			if _elapsed >= chase_after_seconds or _hits > 0:
				_set_mode(Mode.CHASE)
		Mode.CHASE:
			# Leave once a contact was seen being ignored (or the window ran out), so the
			# chase does not keep feeding the pet fresh catches.
			if _hits > 0 and (_ignored_logged or not battery.is_invulnerable()):
				_set_mode(Mode.TO_DOCK)
	if _quit_at >= 0 and _frame() >= _quit_at:
		print("FRAME %d done hits=%d ignored_contact_frames=%d battery_empty_count=%d -> %s" % [
			_frame(), _hits, _ignored_frames, _empty_count,
			"OK battery_empty fired exactly once" if _empty_count == 1 else "FAIL battery_empty count != 1"])
		get_tree().quit()


func _on_caught(bars_left: int) -> void:
	_hits += 1
	_hit_just_now = true
	_ignored_logged = false
	print("FRAME %d catch HIT bars_left=%d bot=%s" % [_frame(), bars_left, _bot_cell])


## Runs after the demo's handler (which calls catch_hit), so `_hit_just_now` tells a hit
## from a contact the battery ignored. Logs the first ignored contact per window.
func _on_pet_caught_bot() -> void:
	if _hit_just_now:
		_hit_just_now = false
		return
	_ignored_frames += 1
	if not _ignored_logged:
		_ignored_logged = true
		print("FRAME %d catch IGNORED (invulnerable=%s) bars=%d bot=%s" % [
			_frame(), _demo.battery.is_invulnerable(), _demo.battery.get_bars(), _bot_cell])


func _on_cell_entered(cell: Vector2i) -> void:
	_bot_cell = cell
	if cell == patrol[_patrol_index]:
		_patrol_index = (_patrol_index + 1) % patrol.size()
	_steer()


func _set_mode(mode: Mode) -> void:
	_mode = mode
	print("FRAME %d mode %s" % [_frame(), Mode.keys()[mode]])


## Requests the first step of the shortest floor path to the current target. Only called
## at tile centres, where a request applies to the tile the bot is on.
func _steer() -> void:
	var target: Vector2i = _bot_cell
	match _mode:
		Mode.PATROL, Mode.DRAIN_OUT:
			target = patrol[_patrol_index]
		Mode.CHASE:
			target = Vector2i((_pet.position / float(_demo.cell_size)).floor())
		Mode.TO_DOCK:
			target = _demo.dock_cell
	var avoid: Vector2i = _bot_cell if _mode == Mode.TO_DOCK else _demo.dock_cell
	var path: Array[Vector2i] = _shortest_path(_bot_cell, target, avoid)
	if not path.is_empty():
		_vacuum.request_heading(path[0] - _bot_cell)


## Shortest floor path from `from` to `to` that never steps onto `avoid`, excluding
## `from`, including `to`. Pass `from` as `avoid` to avoid nothing.
func _shortest_path(from: Vector2i, to: Vector2i, avoid: Vector2i) -> Array[Vector2i]:
	var came_from: Dictionary[Vector2i, Vector2i] = {from: from}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty() and not came_from.has(to):
		var here: Vector2i = queue.pop_front()
		for dir: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
			var next_cell: Vector2i = here + dir
			if not came_from.has(next_cell) and next_cell != avoid and not _demo._is_wall(next_cell):
				came_from[next_cell] = here
				queue.append(next_cell)
	var reversed: Array[Vector2i] = []
	var cursor: Vector2i = to
	while cursor != from:
		reversed.append(cursor)
		cursor = came_from[cursor]
	reversed.reverse()
	return reversed


func _frame() -> int:
	return Engine.get_process_frames()
