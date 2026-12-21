class_name Garage
extends Control
## The Garage: a big preview of the bot, a tab per layer (body, bumper, sensor, decal, pattern)
## and a grid of large choices below. Tapping an owned choice puts it on the bot at once; tapping a
## locked one buys it if the coins cover it (then wears it), else the cell wobbles and the coins stay
## as they are. Colours come only from the `PartsCatalog`. No reading is needed, though words help:
## each tab is a close-up of its part with the part's name under it, the big bot rings and points at
## the part the open tab changes, every choice is a close-up of the bot already wearing it, and
## prices are a number beside a drawn coin (owner change 2026-11-05, Garage clarity).
## All state lives in the `SaveService` given to `open`; every purchase or choice is saved there.
## On a phone its edges keep clear of a camera cutout and the gesture bar (`SafeArea`).
## Implements: design/game-brief.md MVP feature 6; story-006-garage-save; story-021-android-release.

## Emitted after the bot's look changed; `layers` is the new look (layer id -> option id).
signal look_changed(layers: Dictionary)
## Emitted after an item was bought.
signal item_bought(item_id: StringName)
## Emitted when a purchase was refused for lack of coins.
signal purchase_refused(item_id: StringName)
## Emitted when the player taps Back.
signal closed

const SCREEN_MARGIN: int = 16
const TAB_SEPARATION: int = 6
const ROW_SEPARATION: int = 12
const GRID_COLUMNS: int = 4
const GRID_SEPARATION: int = 12
## Tall enough for a big bot, short enough that three rows of four choices fit without scrolling.
const PREVIEW_HEIGHT: float = 164.0
const SECTION_GAP: int = 16
## The tabs, left to right; each lists the layers it shows (a tab is named by its first layer).
const TABS: Array = [
	[PartsCatalog.LAYER_BODY],
	[PartsCatalog.LAYER_BUMPER],
	[PartsCatalog.LAYER_SENSOR],
	[PartsCatalog.LAYER_DECAL],
	[PartsCatalog.LAYER_PATTERN, PartsCatalog.LAYER_TONE],
]

## The parts catalog (swatches, patterns, prices).
@export var catalog: PartsCatalog
## Skips the wobble on a refused purchase (the price chip still flashes red).
@export var reduce_motion: bool = false

## The Back button, readable by capture helpers.
var back_button: BigButton

var _look: HudTheme = HudTheme.shared()
var _margin_box: MarginContainer
var _service: SaveService
var _layer: StringName = PartsCatalog.LAYER_BODY
var _counter: CoinCounter
var _preview: BotPreview
var _tabs: Dictionary[StringName, LayerTab] = {}
var _sections: VBoxContainer
var _cells: Dictionary[StringName, PartCell] = {}


func _ready() -> void:
	visible = false
	var background: ColorRect = ColorRect.new()
	background.color = _look.menu_sky
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	_margin_box = MarginContainer.new()
	_margin_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_margin_box)
	apply_safe_area()
	get_viewport().size_changed.connect(apply_safe_area)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.add_theme_constant_override("separation", ROW_SEPARATION)
	_margin_box.add_child(rows)

	_counter = CoinCounter.new()
	rows.add_child(_counter)
	_preview = BotPreview.new()
	_preview.show_stage = true
	_preview.reduce_motion = reduce_motion
	_preview.custom_minimum_size = Vector2(0.0, PREVIEW_HEIGHT)
	rows.add_child(_preview)
	var tab_row: HBoxContainer = HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", TAB_SEPARATION)
	rows.add_child(tab_row)
	for tab_layers: Array in TABS:
		var tab: LayerTab = LayerTab.new(tab_layers[0])
		tab.pressed.connect(show_layer.bind(tab.layer))
		tab_row.add_child(tab)
		_tabs[tab.layer] = tab
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows.add_child(scroll)
	_sections = VBoxContainer.new()
	_sections.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sections.add_theme_constant_override("separation", SECTION_GAP)
	scroll.add_child(_sections)
	back_button = BigButton.new("", _look.nav_blue)
	back_button.icon_kind = &"back"
	back_button.pressed.connect(close)
	rows.add_child(back_button)


## Keeps the screen's content inside the phone's safe area: each edge is `SCREEN_MARGIN`, or the
## camera cutout / gesture bar gap when that is bigger. Runs on its own when the window changes size.
func apply_safe_area() -> void:
	var insets: Vector4 = SafeArea.get_insets(get_viewport())
	_margin_box.add_theme_constant_override("margin_left", maxi(SCREEN_MARGIN, ceili(insets.x)))
	_margin_box.add_theme_constant_override("margin_top", maxi(SCREEN_MARGIN, ceili(insets.y)))
	_margin_box.add_theme_constant_override("margin_right", maxi(SCREEN_MARGIN, ceili(insets.z)))
	_margin_box.add_theme_constant_override("margin_bottom", maxi(SCREEN_MARGIN, ceili(insets.w)))


## Opens the Garage on the body tab, showing and editing the profile held by `service`.
func open(service: SaveService) -> void:
	_service = service
	visible = true
	show_layer(PartsCatalog.LAYER_BODY)
	var index: int = 0
	for tab: LayerTab in _tabs.values():
		MenuMotion.appear(tab, index, _look)
		index += 1
	MenuMotion.appear(back_button, index, _look)


## Closes the Garage and emits `closed`.
func close() -> void:
	visible = false
	closed.emit()


## Opens the tab named by `tab_layer` (body, bumper, sensor, decal or pattern).
func show_layer(tab_layer: StringName) -> void:
	_layer = tab_layer
	for old_section: Node in _sections.get_children():
		_sections.remove_child(old_section)
		old_section.queue_free()
	_cells.clear()
	for tab_layers: Array in TABS:
		if tab_layers[0] != tab_layer:
			continue
		for section_layer: StringName in tab_layers:
			var grid: GridContainer = GridContainer.new()
			grid.columns = GRID_COLUMNS
			grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			grid.add_theme_constant_override("h_separation", GRID_SEPARATION)
			grid.add_theme_constant_override("v_separation", GRID_SEPARATION)
			for option: PartOption in catalog.get_options(section_layer):
				var cell: PartCell = PartCell.new(section_layer, option)
				cell.pressed.connect(_on_cell_pressed.bind(cell))
				grid.add_child(cell)
				_cells[option.id] = cell
			_sections.add_child(grid)
	_refresh()
	var cell_index: int = 0
	for cell: PartCell in _cells.values():
		MenuMotion.appear(cell, mini(floori(float(cell_index) / GRID_COLUMNS) + cell_index % GRID_COLUMNS, 6), _look)
		cell_index += 1
	# Hidden until a key or gamepad press moves focus: a tap never shows the ring.
	_tabs[tab_layer].grab_focus(true)


## The cell showing `item_id` on the open tab, or null (capture helpers press these like a tap).
func get_cell(item_id: StringName) -> PartCell:
	return _cells.get(item_id)


func _on_cell_pressed(cell: PartCell) -> void:
	var profile: PlayerProfile = _service.profile
	if not profile.owns(cell.option.id, cell.option.price):
		if not _service.try_buy(cell.option.id, cell.option.price):
			cell.flash_denied(reduce_motion)
			purchase_refused.emit(cell.option.id)
			return
		item_bought.emit(cell.option.id)
	if _service.set_look_part(cell.layer, cell.option.id):
		_refresh()
		look_changed.emit(profile.look)


## Redraws everything that depends on the profile: coins, preview, tab icons and the open cells.
func _refresh() -> void:
	var profile: PlayerProfile = _service.profile
	var current: VacuumLook = VacuumLook.from_layers(profile.look, catalog)
	_counter.amount = profile.coins
	_preview.look = current
	_preview.highlight_layer = _layer
	for tab_layer: StringName in _tabs:
		_tabs[tab_layer].icon_look = current.make_icon(tab_layer)
		_tabs[tab_layer].selected = tab_layer == _layer
	for cell: PartCell in _cells.values():
		var bot: VacuumLook
		if cell.layer == PartsCatalog.LAYER_PATTERN:
			bot = current.with_pattern(cell.option.pattern_kind, cell.option.pattern_count)
		else:
			bot = current.with_part(cell.layer, cell.option.color)
		cell.set_state(profile.owns(cell.option.id, cell.option.price),
				profile.look[cell.layer] == cell.option.id, bot)
