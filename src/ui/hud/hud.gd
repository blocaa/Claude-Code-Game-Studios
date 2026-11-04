class_name Hud
extends CanvasLayer
## The in-level HUD: a top band of Cream pills (Cleaned, Combo, Battery, 3-star target,
## power-ups), a pet-catches pill under the maze, the Pause button and the pause menu. It is a
## child of the `Level` and only reads it: it listens to the level's gameplay signals and polls its state; gameplay never calls
## the HUD. Score is not shown during play (it lives on the level-end card).
## Implements: story-010-hud-pills; design/art/art-bible.md sections 4, 7 and 8.

## Emitted when Home is chosen in the pause menu (the tree is already unpaused).
signal home_requested

## The shared HUD look. Required.
@export var look: HudTheme

var _level: Level
var _cleaned: CleanedPill
var _combo: ComboPill
var _battery: BatteryPill
var _target: TargetPill
var _power_ups: PowerUpPill
var _catches: CatchPill
var _pause_button: PauseButton
var _pause_menu: PauseMenu
var _paused_by_hud: bool = false
## Set when the level is won or lost; Pause no longer opens (a finger already on it when the level
## ended could otherwise open the pause menu under the end card).
var _level_over: bool = false


func _ready() -> void:
	_level = get_parent() as Level
	if _level == null:
		return
	# Children get ready before their parent, so wait until the level has built its state.
	_level.ready.connect(_bind, CONNECT_ONE_SHOT)


func _exit_tree() -> void:
	if _paused_by_hud:
		get_tree().paused = false


## How far the whole HUD (and the maze below it) is pushed down so it clears a phone's notch:
## the platform's safe-area top inset (in canvas pixels) beyond the HUD's own top margin.
## 0 on desktop, where the safe area is not a notch.
func get_safe_shift() -> float:
	if not (OS.has_feature("ios") or OS.has_feature("android")):
		return 0.0
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var window_height: int = DisplayServer.window_get_size().y
	if window_height <= 0:
		return 0.0
	var screen_top: int = DisplayServer.screen_get_position(DisplayServer.window_get_current_screen()).y
	var inset: float = float(safe.position.y - screen_top) * get_viewport().get_visible_rect().size.y / float(window_height)
	return clampf(inset - look.row1_top, 0.0, 200.0)


func _bind() -> void:
	if _level.battery == null:
		return
	_cleaned = _add_pill(CleanedPill.new()) as CleanedPill
	_combo = _add_pill(ComboPill.new()) as ComboPill
	_battery = _add_pill(BatteryPill.new()) as BatteryPill
	_target = _add_pill(TargetPill.new()) as TargetPill
	_power_ups = _add_pill(PowerUpPill.new()) as PowerUpPill
	_catches = _add_pill(CatchPill.new()) as CatchPill
	_pause_button = _add_pill(PauseButton.new()) as PauseButton
	_pause_button.tapped.connect(_open_pause)
	var mess_types: Array[MessType] = _level.level_data.mess_types
	if not mess_types.is_empty():
		_set_icon(mess_types[0])
	_level.mess_spawner.mess_picked_up.connect(func(mess_type: MessType, _count: int) -> void: _set_icon(mess_type))
	var hide_pause: Callable = func(_result: LevelResult) -> void:
		_level_over = true
		_pause_button.visible = false
	_level.level_won.connect(hide_pause)
	_level.level_failed.connect(hide_pause)
	_pause_menu = PauseMenu.new()
	add_child(_pause_menu)
	_pause_menu.setup(look)
	_pause_menu.resume_pressed.connect(_close_pause)
	_pause_menu.home_pressed.connect(_on_home_pressed)
	get_viewport().size_changed.connect(_layout)
	_layout()


func _add_pill(pill: HudPill) -> HudPill:
	add_child(pill)
	pill.setup(look, _level)
	return pill


func _set_icon(mess_type: MessType) -> void:
	_combo.icon = mess_type.texture
	_target.icon = mess_type.texture


## Row 1: Pause (left), Cleaned, power-ups (right). Row 2: Combo, Battery, 3-star target.
## Catches left: centred just under the maze (the top rows have no room left for it).
func _layout() -> void:
	var width: float = get_viewport().get_visible_rect().size.x
	var shift: float = get_safe_shift()
	var margin: float = look.screen_margin
	var gap: float = look.pill_gap
	var top1: float = look.row1_top + shift
	_place(_pause_button, margin, top1, look.pause_size, look.row1_height)
	var cleaned_left: float = margin + look.pause_size + gap
	var cleaned_right: float = width - margin - look.power_up_pill_width - gap
	_place(_cleaned, cleaned_left, top1, cleaned_right - cleaned_left, look.row1_height)
	_place(_power_ups, width - margin - look.power_up_pill_width, top1, look.power_up_pill_width, look.row1_height)
	var top2: float = look.row2_top + shift
	var x: float = margin
	_place(_combo, x, top2, look.combo_pill_width, look.row2_height)
	x += look.combo_pill_width + gap
	_place(_battery, x, top2, look.battery_pill_width, look.row2_height)
	x += look.battery_pill_width + gap
	_place(_target, x, top2, width - margin - x, look.row2_height)
	var maze_bottom: float = _level.position.y + float(_level.level_data.get_size().y * _level.cell_size)
	_place(_catches, (width - look.catch_pill_width) * 0.5, maze_bottom + look.catch_pill_gap, look.catch_pill_width, look.catch_pill_height)
	_pause_button.pivot_offset = _pause_button.size * 0.5


func _place(pill: Control, x: float, y: float, w: float, h: float) -> void:
	pill.position = Vector2(x, y)
	pill.size = Vector2(w, h)


func _open_pause() -> void:
	if _paused_by_hud or _level_over:
		return
	_paused_by_hud = true
	get_tree().paused = true
	_pause_menu.visible = true


func _close_pause() -> void:
	_pause_menu.visible = false
	_paused_by_hud = false
	get_tree().paused = false


func _on_home_pressed() -> void:
	_close_pause()
	home_requested.emit()
