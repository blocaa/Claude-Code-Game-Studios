class_name LevelEnd
extends Control
## End-of-level overlay. Win: the stars earned as big star shapes, the coins awarded, and
## Next / Retry / Levels buttons. Fail: a friendly "Battery empty" message, the stars kept
## (0 or 1) and a big Retry button plus Levels. Display only: it reports button presses as
## signals and never touches game state. Call `show_result` to open it.
## Implements: design/game-brief.md "Player goal & fail state"; story-005-levels-stars-scoring.

## Emitted when the player taps Retry.
signal retry_pressed
## Emitted when the player taps Next level (only offered after a win with a level after it).
signal next_pressed
## Emitted when the player taps Levels.
signal select_pressed

const DIM_COLOR: Color = Color(0.05, 0.05, 0.15, 0.6)
const PANEL_COLOR: Color = Color(0.98, 0.95, 0.85)
const PANEL_BORDER_COLOR: Color = Color(0.35, 0.3, 0.5)
const PANEL_WIDTH: float = 468.0
const PANEL_MARGIN: int = 24
const PANEL_CORNER_RADIUS: int = 36
const PANEL_BORDER_WIDTH: int = 8
const ROW_SEPARATION: int = 16
const TITLE_FONT_SIZE: int = 48
const INFO_FONT_SIZE: int = 28
const COINS_FONT_SIZE: int = 44
const TEXT_COLOR: Color = Color(0.2, 0.15, 0.3)
const COINS_COLOR: Color = Color(0.85, 0.5, 0.0)
const STARS_SIZE: Vector2 = Vector2(420.0, 130.0)
const NEXT_COLOR: Color = Color(0.25, 0.7, 0.35)
const RETRY_COLOR: Color = Color(0.95, 0.55, 0.15)
const SELECT_COLOR: Color = Color(0.3, 0.5, 0.85)

var _title: Label
var _stars: StarsDisplay
var _info: Label
var _coins: Label
var _next_button: BigButton
var _retry_button: BigButton


func _ready() -> void:
	visible = false
	var dim: ColorRect = ColorRect.new()
	dim.color = DIM_COLOR
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(PANEL_WIDTH, 0.0)
	var panel_box: StyleBoxFlat = StyleBoxFlat.new()
	panel_box.bg_color = PANEL_COLOR
	panel_box.border_color = PANEL_BORDER_COLOR
	panel_box.set_border_width_all(PANEL_BORDER_WIDTH)
	panel_box.set_corner_radius_all(PANEL_CORNER_RADIUS)
	panel_box.set_content_margin_all(float(PANEL_MARGIN))
	panel.add_theme_stylebox_override("panel", panel_box)
	center.add_child(panel)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.add_theme_constant_override("separation", ROW_SEPARATION)
	panel.add_child(rows)

	_title = _make_label(TITLE_FONT_SIZE, TEXT_COLOR)
	rows.add_child(_title)
	_stars = StarsDisplay.new()
	_stars.hollow_color = PANEL_COLOR
	_stars.custom_minimum_size = STARS_SIZE
	rows.add_child(_stars)
	_info = _make_label(INFO_FONT_SIZE, TEXT_COLOR)
	rows.add_child(_info)
	_coins = _make_label(COINS_FONT_SIZE, COINS_COLOR)
	rows.add_child(_coins)
	_next_button = BigButton.new(tr("Next level"), NEXT_COLOR)
	_next_button.pressed.connect(next_pressed.emit)
	rows.add_child(_next_button)
	_retry_button = BigButton.new(tr("Try again"), RETRY_COLOR)
	_retry_button.pressed.connect(retry_pressed.emit)
	rows.add_child(_retry_button)
	var select_button: BigButton = BigButton.new(tr("Levels"), SELECT_COLOR)
	select_button.pressed.connect(select_pressed.emit)
	rows.add_child(select_button)


## Opens the overlay for `result`. `has_next_level` shows the Next button after a win.
func show_result(result: LevelResult, has_next_level: bool) -> void:
	_stars.earned = result.stars
	_info.text = tr("Cleaned %d%%   Best combo x%d") % [roundi(result.cleaned_fraction * 100.0), result.best_combo]
	if result.won:
		_title.text = tr("Squeaky clean!")
		_info.text += "\n" + tr("Battery left: %d") % result.bars_left
		_coins.text = tr("+%d coins!") % result.coins
	else:
		_title.text = tr("Battery empty — try again!")
		_info.text += "\n" + (tr("You keep your star!") if result.stars > 0 else tr("Give it another go!"))
	_coins.visible = result.won
	_next_button.visible = result.won and has_next_level
	visible = true
	(_next_button if _next_button.visible else _retry_button).grab_focus()


func _make_label(font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
