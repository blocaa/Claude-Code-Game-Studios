extends Node2D
## Throwaway playable demo for story-001: hand-built maze, the vacuum, and steering input.
## Story 004 adds the battery (HUD bars), the dock and one wandering pet.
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
	"#.......#",
	"#.......#",
	"#.#.#.#.#",
	"#...#...#",
	"#########",
]

## Mess types scattered over the floor, assigned in runs along the row-major floor order.
@export var mess_types: Array[MessType] = []
## Floor cells per run of one mess type (long enough to show colour chains).
@export var run_length: int = 3

## Power-up pickups (story-003) and the floor cell each sits on, index for index.
## Keep them off the start cell.
@export var power_ups: Array[PowerUpConfig] = []
@export var power_up_cells: Array[Vector2i] = []

## Battery tuning (story-004).
@export var battery_config: BatteryConfig
## The dock tile. Keep it off the start tile (docking is detected on entering a tile).
@export var dock_cell: Vector2i = Vector2i(7, 9)
## Floor tile the pet starts wandering from.
@export var pet_start_cell: Vector2i = Vector2i(7, 5)

@onready var _vacuum: Vacuum = $Vacuum
@onready var _steering: SteeringInput = $SteeringInput
@onready var _spawner: MessSpawner = $MessSpawner
@onready var _powerups: PowerUpSpawner = $PowerUpSpawner
@onready var _ring: PowerUpRing = $Vacuum/PowerUpRing
@onready var _readout: Label = $Hud/Readout
@onready var _dock: Dock = $Dock
@onready var _pet: Pet = $Pet
@onready var _battery_bars: BatteryBars = $Hud/BatteryBars
@onready var _empty_label: Label = $Hud/BatteryEmptyLabel

## Battery state, readable by the HUD and capture helpers.
var battery: Battery

var _cleared: bool = false
## Clock for the battery: accumulated `_process` delta (deterministic when recording).
var _elapsed: float = 0.0


func _ready() -> void:
	_vacuum.cell_size = cell_size
	_vacuum.setup(start_cell, _is_wall)
	_steering.heading_requested.connect(_vacuum.request_heading)
	_spawner.cell_size = cell_size
	_powerups.cell_size = cell_size
	_ring.cell_size = cell_size
	_ring.effects = _powerups.effects
	for i: int in power_ups.size():
		_powerups.spawn(power_ups[i], power_up_cells[i])
	var floor_index: int = 0
	for y: int in layout.size():
		for x: int in layout[y].length():
			var cell: Vector2i = Vector2i(x, y)
			if _is_wall(cell) or cell == start_cell or cell == dock_cell or power_up_cells.has(cell):
				continue
			_spawner.spawn(mess_types[floori(float(floor_index) / float(run_length)) % mess_types.size()], cell)
			floor_index += 1
	_vacuum.cell_entered.connect(_on_cell_entered)
	_spawner.room_cleared.connect(func() -> void: _cleared = true)
	battery = Battery.new(battery_config)
	battery.battery_empty.connect(_on_battery_empty)
	_battery_bars.battery = battery
	_dock.setup(dock_cell, cell_size, _vacuum, battery)
	_pet.cell_size = cell_size
	_pet.setup(pet_start_cell, _is_wall, _vacuum)
	_pet.caught_bot.connect(func() -> void: battery.catch_hit(_elapsed))


func _process(delta: float) -> void:
	_elapsed += delta
	battery.update(_elapsed, _vacuum.is_moving())
	_vacuum.speed_multiplier = _powerups.effects.get_speed_multiplier()
	var uh_oh: bool = battery.is_invulnerable() and not battery.is_empty()
	var blink_dim: bool = uh_oh and floori(_elapsed / battery_config.blink_interval_seconds) % 2 == 0
	_vacuum.modulate.a = battery_config.blink_dim_alpha if blink_dim else 1.0
	var cleaned_percent: int = roundi(_spawner.progress.get_cleaned_fraction() * 100.0)
	_readout.text = "Battery %d/%d%s\nCombo x%d\nCleaned %d%% (%d/%d)\nScore %d%s%s" % [
		battery.get_bars(),
		battery_config.bar_count,
		"  Uh-oh!" if uh_oh else "",
		_spawner.combo.count,
		cleaned_percent,
		_spawner.progress.picked,
		_spawner.progress.total,
		_spawner.progress.score,
		_active_power_ups_text(),
		"\nROOM CLEARED!" if _cleared else "",
	]


## Stand-in for Story 005's fail flow: the run is over, so the bot and the pet stop.
func _on_battery_empty() -> void:
	_vacuum.set_physics_process(false)
	_pet.set_physics_process(false)
	_empty_label.visible = true


## Power-ups first, so a fresh Dual Brushes pickup already sweeps the tile it was picked up on.
func _on_cell_entered(cell: Vector2i) -> void:
	_powerups.collect_at(cell)
	_spawner.collect_at(cell)
	var reach: int = _powerups.effects.get_pickup_reach()
	if reach > 0:
		_spawner.collect_beside(cell, _vacuum.get_heading(), reach, _is_wall)


## One readout line listing each active power-up and its seconds left; empty when none is active.
func _active_power_ups_text() -> String:
	var parts: PackedStringArray = PackedStringArray()
	for config: PowerUpConfig in _powerups.effects.get_active_configs():
		var seconds_left: float = _powerups.effects.get_remaining_fraction(config.id) * config.duration_seconds
		parts.append("%s %.1fs" % [config.display_name, seconds_left])
	return "" if parts.is_empty() else "\n" + "  ".join(parts)


func _is_wall(c: Vector2i) -> bool:
	if c.y < 0 or c.y >= layout.size() or c.x < 0 or c.x >= layout[c.y].length():
		return true
	return layout[c.y][c.x] == "#"


func _draw() -> void:
	for y: int in layout.size():
		for x: int in layout[y].length():
			var color: Color = Color(0.25, 0.3, 0.45) if layout[y][x] == "#" else Color(0.85, 0.85, 0.8)
			draw_rect(Rect2(x * cell_size, y * cell_size, cell_size, cell_size), color)
