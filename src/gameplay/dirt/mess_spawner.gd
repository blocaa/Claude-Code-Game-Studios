class_name MessSpawner
extends Node2D
## Owns the mess items in a room, resolves pickups, and wires them to the combo
## meter and the cleaned-% tracker. Connect `Vacuum.cell_entered` to `collect_at`.
## Implements: design/game-brief.md MVP feature 2; story-002-mess-pickup-combo.

## Emitted on every pickup with the combo count after that pickup (Story 007 uses it for slurp pitch).
signal mess_picked_up(mess_type: MessType, combo_count: int)
## Emitted when a pickup completes a colour chain, after the bonus was scored.
signal chain_bonus_triggered(chain_cell: Vector2i, bonus_points: int)
## Emitted once when the last mess item is picked up.
signal room_cleared

@export var combo_config: ComboConfig
## Pixel size of one maze tile.
@export var cell_size: int = 48

## Combo state, readable by a HUD.
var combo: ComboMeter
## Cleaned-% and score state, readable by a HUD.
var progress: RoomProgress

var _items: Dictionary[Vector2i, MessItem] = {}
var _elapsed: float = 0.0


func _ready() -> void:
	combo = ComboMeter.new(combo_config)
	progress = RoomProgress.new()
	progress.room_cleared.connect(room_cleared.emit)


func _process(delta: float) -> void:
	_elapsed += delta
	combo.update(_elapsed)


## Places one mess item of `mess_type` on `cell`.
func spawn(mess_type: MessType, cell: Vector2i) -> void:
	var item: MessItem = MessItem.new()
	item.setup(mess_type, cell, cell_size)
	add_child(item)
	_items[cell] = item
	progress.add_mess()


## Picks up the mess on `cell`, if any: removes and scores it, updates the combo,
## and emits the pickup (and chain / room-cleared) signals.
func collect_at(cell: Vector2i) -> void:
	var item: MessItem = _items.get(cell)
	if item == null:
		return
	_items.erase(cell)
	item.queue_free()
	var mess_type: MessType = item.mess_type
	progress.add_score(mess_type.points)
	if combo.register_pickup(_elapsed, mess_type.color):
		progress.add_score(combo_config.chain_bonus_points)
		_spawn_sparkles(item.position, mess_type.color)
		chain_bonus_triggered.emit(cell, combo_config.chain_bonus_points)
	mess_picked_up.emit(mess_type, combo.count)
	progress.record_pickup()


func _spawn_sparkles(at: Vector2, color: Color) -> void:
	var sparkles: CPUParticles2D = CPUParticles2D.new()
	sparkles.position = at
	sparkles.one_shot = true
	sparkles.explosiveness = 1.0
	sparkles.amount = combo_config.sparkle_count
	sparkles.lifetime = combo_config.sparkle_lifetime_seconds
	sparkles.spread = 180.0
	sparkles.gravity = Vector2.ZERO
	sparkles.initial_velocity_min = combo_config.sparkle_speed * 0.5
	sparkles.initial_velocity_max = combo_config.sparkle_speed
	sparkles.scale_amount_min = combo_config.sparkle_scale * 0.6
	sparkles.scale_amount_max = combo_config.sparkle_scale
	sparkles.color = color.lightened(0.4)
	sparkles.finished.connect(sparkles.queue_free)
	add_child(sparkles)
	sparkles.emitting = true
