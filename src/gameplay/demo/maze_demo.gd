extends Node2D
## Throwaway playable demo for story-001: hand-built maze, the vacuum, and steering input.
## Not the level system (story 005). Launch: godot --path . res://src/gameplay/demo/maze_demo.tscn

@export var cell_size: int = 48
@export var start_cell: Vector2i = Vector2i(1, 1)
## '#' = wall, anything else = floor. Cells outside the grid count as walls.
@export var layout: PackedStringArray = [
	"#########",
	"#...#...#",
	"#.#.#.#.#",
	"#.#...#.#",
	"#.#####.#",
	"#.......#",
	"#.##.##.#",
	"#.#...#.#",
	"#.#.#.#.#",
	"#...#...#",
	"#########",
]

## Mess types scattered over the floor, assigned in runs along the row-major floor order.
@export var mess_types: Array[MessType] = []
## Floor cells per run of one mess type (long enough to show colour chains).
@export var run_length: int = 3

@onready var _vacuum: Vacuum = $Vacuum
@onready var _steering: SteeringInput = $SteeringInput
@onready var _spawner: MessSpawner = $MessSpawner
@onready var _readout: Label = $Hud/Readout

var _cleared: bool = false


func _ready() -> void:
	_vacuum.cell_size = cell_size
	_vacuum.setup(start_cell, _is_wall)
	_steering.heading_requested.connect(_vacuum.request_heading)
	_spawner.cell_size = cell_size
	var floor_index: int = 0
	for y: int in layout.size():
		for x: int in layout[y].length():
			var cell: Vector2i = Vector2i(x, y)
			if _is_wall(cell) or cell == start_cell:
				continue
			_spawner.spawn(mess_types[floori(float(floor_index) / float(run_length)) % mess_types.size()], cell)
			floor_index += 1
	_vacuum.cell_entered.connect(_spawner.collect_at)
	_spawner.room_cleared.connect(func() -> void: _cleared = true)


func _process(_delta: float) -> void:
	var cleaned_percent: int = roundi(_spawner.progress.get_cleaned_fraction() * 100.0)
	_readout.text = "Combo x%d\nCleaned %d%% (%d/%d)\nScore %d%s" % [
		_spawner.combo.count,
		cleaned_percent,
		_spawner.progress.picked,
		_spawner.progress.total,
		_spawner.progress.score,
		"\nROOM CLEARED!" if _cleared else "",
	]


func _is_wall(c: Vector2i) -> bool:
	if c.y < 0 or c.y >= layout.size() or c.x < 0 or c.x >= layout[c.y].length():
		return true
	return layout[c.y][c.x] == "#"


func _draw() -> void:
	for y: int in layout.size():
		for x: int in layout[y].length():
			var color: Color = Color(0.25, 0.3, 0.45) if layout[y][x] == "#" else Color(0.85, 0.85, 0.8)
			draw_rect(Rect2(x * cell_size, y * cell_size, cell_size, cell_size), color)
