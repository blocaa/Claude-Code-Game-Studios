class_name Dock
extends Node2D
## The charging dock: a drawn pad on one floor tile. While the bot's current tile is the
## dock tile the battery recharges; leaving the tile stops it. The bot's tile changes at
## each `Vacuum.cell_entered`, so one pass covers one tile of travel.
## Implements: design/game-brief.md MVP feature 3; story-004-battery-dock-pet.

## Emitted when the bot arrives on the dock tile.
signal bot_docked
## Emitted when the bot leaves the dock tile.
signal bot_undocked

## Pad size as a fraction of the tile size.
const PAD_FRACTION: float = 0.86
## Pad border width as a fraction of the tile size (wide: lines draw without a feather).
const BORDER_FRACTION: float = 0.09
const PAD_COLOR: Color = Color(0.2, 0.72, 0.4)
const BORDER_COLOR: Color = Color(0.08, 0.32, 0.16)
const BOLT_COLOR: Color = Color(1.0, 0.95, 0.35)
## Lightning bolt outline in pad-radius units (pad centre = origin, y down).
const BOLT_POINTS: PackedVector2Array = [
	Vector2(0.15, -0.8), Vector2(-0.45, 0.1), Vector2(-0.05, 0.1),
	Vector2(-0.2, 0.8), Vector2(0.45, -0.15), Vector2(0.05, -0.15),
]
## Charging pulse: seconds per pulse and the ring width as a fraction of the tile size.
const PULSE_SECONDS: float = 0.5
const PULSE_WIDTH_FRACTION: float = 0.08
const PULSE_ARC_POINTS: int = 32

## The maze tile the dock sits on.
var cell: Vector2i

var _cell_size: int = 48
var _battery: Battery
var _docked: bool = false
var _pulse_time: float = 0.0


## Places the dock on `p_cell` and starts tracking `vacuum`'s tile. Keep it off the
## start tile: docking is detected only when the bot enters a tile.
func setup(p_cell: Vector2i, cell_size: int, vacuum: Vacuum, battery: Battery) -> void:
	cell = p_cell
	_cell_size = cell_size
	_battery = battery
	position = (Vector2(p_cell) + Vector2(0.5, 0.5)) * float(cell_size)
	vacuum.cell_entered.connect(_on_bot_cell_entered)
	queue_redraw()


func _process(delta: float) -> void:
	if _docked:
		_pulse_time += delta
		queue_redraw()


func _on_bot_cell_entered(bot_cell: Vector2i) -> void:
	var docked: bool = bot_cell == cell
	if docked == _docked:
		return
	_docked = docked
	_pulse_time = 0.0
	_battery.set_on_dock(docked)
	if docked:
		bot_docked.emit()
	else:
		bot_undocked.emit()
	queue_redraw()


func _draw() -> void:
	var half: float = float(_cell_size) * PAD_FRACTION * 0.5
	var border: float = float(_cell_size) * BORDER_FRACTION
	draw_rect(Rect2(-half, -half, half * 2.0, half * 2.0), BORDER_COLOR)
	draw_rect(Rect2(-half + border, -half + border, (half - border) * 2.0, (half - border) * 2.0), PAD_COLOR)
	var bolt: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in BOLT_POINTS:
		bolt.append(point * (half - border))
	draw_colored_polygon(bolt, BOLT_COLOR)
	if _docked:
		var phase: float = fmod(_pulse_time, PULSE_SECONDS) / PULSE_SECONDS
		draw_arc(Vector2.ZERO, half * (0.6 + 0.6 * phase), 0.0, TAU, PULSE_ARC_POINTS,
				Color(BOLT_COLOR, 1.0 - phase), float(_cell_size) * PULSE_WIDTH_FRACTION)
