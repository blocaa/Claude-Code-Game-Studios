class_name Dock
extends Node2D
## The charging dock: a pad sprite on one floor tile. While the bot's current tile is the
## dock tile the battery recharges; leaving the tile stops it. The bot's tile changes at
## each `Vacuum.cell_entered`, so one pass covers one tile of travel.
## The pad (cream with a Toy Ink rim and Go Green bolt) is a sprite; the charging pulse ring is
## drawn in code (art bible section 8).
## Implements: design/game-brief.md MVP feature 3; story-004-battery-dock-pet; story-008-art-pipeline-toy-sprites.

## Emitted when the bot arrives on the dock tile.
signal bot_docked
## Emitted when the bot leaves the dock tile.
signal bot_undocked

## Pad sprite size as a fraction of the tile size.
const PAD_FRACTION: float = 0.86
## Pad sprite, exported from assets/art/source/dock_pad_cream.svg by tools/export_art.gd.
const PAD_TEXTURE: Texture2D = preload("res://assets/art/dock/dock_pad_cream.png")
## Pulse ring colour: Go Green, the same as the bolt (art bible section 4).
const PULSE_COLOR: Color = Color(0.251, 0.702, 0.349)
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
	draw_texture_rect(PAD_TEXTURE, Rect2(-half, -half, half * 2.0, half * 2.0), false)
	if _docked:
		var phase: float = fmod(_pulse_time, PULSE_SECONDS) / PULSE_SECONDS
		draw_arc(Vector2.ZERO, half * (0.6 + 0.6 * phase), 0.0, TAU, PULSE_ARC_POINTS,
				Color(PULSE_COLOR, 1.0 - phase), float(_cell_size) * PULSE_WIDTH_FRACTION)
