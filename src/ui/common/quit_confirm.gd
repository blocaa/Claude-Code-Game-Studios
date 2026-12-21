class_name QuitConfirm
extends Control
## The "Quit Sweep Bots?" question shown when Back is pressed on the top screen: a dimmed screen
## with a Cream card and two big buttons, Stay (green, on top) and Quit. It blocks the screen under
## it while it shows. Display only: it reports the choice as a signal and never quits by itself.
## Implements: story-021-android-release (phone behaviour); BigButton style as `PauseMenu`.

## Emitted when Stay is pressed.
signal stay_pressed
## Emitted when Quit is pressed.
signal quit_pressed

const CARD_WIDTH: float = 400.0
const CARD_PADDING: int = 32
const BUTTON_GAP: int = 20
const DIM_ALPHA: float = 0.6

var _stay_button: BigButton


func _ready() -> void:
	var look: HudTheme = HudTheme.shared()
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(look.toy_ink, DIM_ALPHA)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(CARD_WIDTH, 0.0)
	card.add_theme_stylebox_override("panel", look.make_box(look.cream))
	center.add_child(card)
	var margin: MarginContainer = MarginContainer.new()
	for side: String in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, CARD_PADDING)
	card.add_child(margin)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", BUTTON_GAP)
	margin.add_child(column)
	var title: Label = Label.new()
	title.text = tr("Quit Sweep Bots?")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_override("font", look.get_font(look.weight_bold))
	title.add_theme_font_size_override("font_size", look.title_size)
	title.add_theme_color_override("font_color", look.toy_ink)
	column.add_child(title)
	_stay_button = _make_button(tr("Stay"), look.go_green, look, stay_pressed, &"play")
	column.add_child(_stay_button)
	column.add_child(_make_button(tr("Quit"), look.retry_orange, look, quit_pressed, &"back"))


## Shows the question, with Stay as the focused choice for a key or gamepad.
func open() -> void:
	visible = true
	_stay_button.grab_focus(true)


## Hides the question.
func close() -> void:
	visible = false


func _make_button(label: String, color: Color, look: HudTheme, pressed_signal: Signal, icon: StringName) -> BigButton:
	var button: BigButton = BigButton.new(label, color, look.toy_ink)
	button.icon_kind = icon
	button.add_theme_font_override("font", look.get_font(look.weight_semibold))
	button.pressed.connect(func() -> void: pressed_signal.emit())
	return button
