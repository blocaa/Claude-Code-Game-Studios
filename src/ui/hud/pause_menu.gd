class_name PauseMenu
extends Control
## The minimal pause menu: a dimmed screen with a Cream card, "Resume" and "Home". It keeps
## running while the tree is paused. Opening and closing the pause is the `Hud`'s job.
## Implements: story-010-hud-pills (minimal pause menu); BigButton style.

## Emitted when Resume is pressed.
signal resume_pressed
## Emitted when Home is pressed.
signal home_pressed

const CARD_WIDTH: float = 400.0
const CARD_PADDING: int = 32
const BUTTON_GAP: int = 20
const DIM_ALPHA: float = 0.6


## Builds the menu with the shared HUD look.
func setup(look: HudTheme) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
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
	title.text = tr("Paused")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", look.get_font(look.weight_bold))
	title.add_theme_font_size_override("font_size", look.title_size)
	title.add_theme_color_override("font_color", look.toy_ink)
	column.add_child(title)
	column.add_child(_make_button(tr("Resume"), look.go_green, look, resume_pressed, &"play"))
	column.add_child(_make_button(tr("Home"), look.nav_blue, look, home_pressed, &"home"))


func _make_button(label: String, color: Color, look: HudTheme, pressed_signal: Signal, icon: StringName) -> BigButton:
	var button: BigButton = BigButton.new(label, color, look.toy_ink)
	button.icon_kind = icon
	button.add_theme_font_override("font", look.get_font(look.weight_semibold))
	button.pressed.connect(func() -> void: pressed_signal.emit())
	return button
