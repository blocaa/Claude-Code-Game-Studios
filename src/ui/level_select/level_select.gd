class_name LevelSelect
extends Control
## Simple level select: one big card per level showing its name and best stars (drawn star
## shapes, 0..3). Tapping a card requests that level. Display only: it reads what it is given
## and reports the tap as a signal. Call `show_levels` to fill it and open it.
## Implements: design/game-brief.md MVP feature 5; story-005-levels-stars-scoring.

## Emitted when the player taps a level's card.
signal level_chosen(level_data: LevelData)

const BACKGROUND_COLOR: Color = Color(0.72, 0.87, 0.95)
const CARD_COLOR: Color = Color(0.98, 0.95, 0.85)
const TEXT_COLOR: Color = Color(0.2, 0.15, 0.3)
const COINS_COLOR: Color = Color(0.85, 0.5, 0.0)
const SCREEN_MARGIN: int = 24
const CARD_HEIGHT: float = 140.0
const CARD_SEPARATION: int = 20
const CARD_TEXT_SIZE: int = 44
const CARD_TEXT_PADDING: int = 12
const CARD_STARS_SIZE: Vector2 = Vector2(210.0, 70.0)
const CARD_STARS_MARGIN: float = 20.0
const TITLE_FONT_SIZE: int = 64
const SUBTITLE_FONT_SIZE: int = 36
const COINS_FONT_SIZE: int = 40

var _cards: VBoxContainer
var _coins: Label


func _ready() -> void:
	var background: ColorRect = ColorRect.new()
	background.color = BACKGROUND_COLOR
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, SCREEN_MARGIN)
	add_child(margin)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.add_theme_constant_override("separation", CARD_SEPARATION)
	margin.add_child(rows)
	rows.add_child(_make_label(tr("Sweep Bots!"), TITLE_FONT_SIZE, TEXT_COLOR))
	rows.add_child(_make_label(tr("Pick a room to clean"), SUBTITLE_FONT_SIZE, TEXT_COLOR))
	_cards = VBoxContainer.new()
	_cards.add_theme_constant_override("separation", CARD_SEPARATION)
	rows.add_child(_cards)
	_coins = _make_label("", COINS_FONT_SIZE, COINS_COLOR)
	rows.add_child(_coins)


## Rebuilds the cards for `levels` with each level's entry of `best_stars` (missing = 0
## stars), shows the `coins` total, and opens the screen.
func show_levels(levels: Array[LevelData], best_stars: Dictionary[StringName, int], coins: int) -> void:
	for old_card: Node in _cards.get_children():
		_cards.remove_child(old_card)
		old_card.queue_free()
	for level_data: LevelData in levels:
		_cards.add_child(_make_card(level_data, best_stars.get(level_data.id, 0)))
	_coins.text = tr("Coins: %d") % coins
	visible = true
	(_cards.get_child(0) as Button).grab_focus()


func _make_card(level_data: LevelData, stars: int) -> BigButton:
	var card: BigButton = BigButton.new(level_data.display_name, CARD_COLOR, TEXT_COLOR)
	card.custom_minimum_size = Vector2(0.0, CARD_HEIGHT)
	card.alignment = HORIZONTAL_ALIGNMENT_LEFT
	card.add_theme_font_size_override("font_size", CARD_TEXT_SIZE)
	card.add_theme_constant_override("h_separation", CARD_TEXT_PADDING)
	card.pressed.connect(level_chosen.emit.bind(level_data))
	var stars_display: StarsDisplay = StarsDisplay.new()
	stars_display.hollow_color = CARD_COLOR
	stars_display.earned = stars
	stars_display.anchor_left = 1.0
	stars_display.anchor_right = 1.0
	stars_display.anchor_top = 0.5
	stars_display.anchor_bottom = 0.5
	stars_display.offset_left = -(CARD_STARS_SIZE.x + CARD_STARS_MARGIN)
	stars_display.offset_right = -CARD_STARS_MARGIN
	stars_display.offset_top = -CARD_STARS_SIZE.y * 0.5
	stars_display.offset_bottom = CARD_STARS_SIZE.y * 0.5
	card.add_child(stars_display)
	return card


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
