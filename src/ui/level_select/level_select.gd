class_name LevelSelect
extends Control
## Simple level select: one big card per level showing its name and best stars (drawn star
## shapes, 0..3). Tapping a card requests that level. Display only: it reads what it is given
## and reports the tap as a signal. Call `show_levels` to fill it and open it.
## Look: menu sky, Cream cards with Toy Ink outlines, a Go Green play badge per card, a Nav Blue
## Garage button with a wrench; no reading is needed to use it (art bible section 7).
## Implements: design/game-brief.md MVP feature 5; story-005-levels-stars-scoring; story-012-menus-reward-sequence.

## Emitted when the player taps a level's card.
signal level_chosen(level_data: LevelData)
## Emitted when the player taps the Garage button (story-006).
signal garage_pressed
## Emitted when the player taps the sound button, with the state they ask for (story-007). The
## screen does not change its icon by itself; the owner confirms with `show_sound`.
signal sound_toggled(sound_on: bool)

const SCREEN_MARGIN: int = 24
const CARD_HEIGHT: float = 140.0
const CARD_SEPARATION: int = 20
const CARD_TEXT_PADDING: int = 12
const CARD_STARS_SIZE: Vector2 = Vector2(170.0, 60.0)
const CARD_STARS_MARGIN: float = 16.0
const GARAGE_BOT_SIZE: float = 110.0
const GARAGE_BOT_MARGIN: float = 16.0

## The big Garage button (shows the player's bot); readable by capture helpers.
var garage_button: BigButton
## The big sound on/off button; readable by capture helpers.
var sound_button: SoundToggle

var _look: HudTheme
var _garage_bot: BotPreview
var _cards: VBoxContainer
var _coins: CoinCounter


func _ready() -> void:
	_look = HudTheme.shared()
	var background: ColorRect = ColorRect.new()
	background.color = _look.menu_sky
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
	var title_row: HBoxContainer = HBoxContainer.new()
	rows.add_child(title_row)
	var title: Label = Label.new()
	title.text = tr("Sweep Bots!")
	title.add_theme_font_override("font", _look.get_font(_look.weight_bold))
	title.add_theme_font_size_override("font_size", _look.title_size)
	title.add_theme_color_override("font_color", _look.toy_ink)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_row.add_child(title)
	sound_button = SoundToggle.new()
	sound_button.pressed.connect(func() -> void: sound_toggled.emit(not sound_button.sound_on))
	title_row.add_child(sound_button)
	_cards = VBoxContainer.new()
	_cards.add_theme_constant_override("separation", CARD_SEPARATION)
	rows.add_child(_cards)
	# Icon only (a wrench on the right); the player's bot sits on the left.
	garage_button = BigButton.new("", _look.nav_blue)
	garage_button.icon_kind = &"wrench"
	garage_button.icon_side = &"right"
	garage_button.custom_minimum_size = Vector2(0.0, CARD_HEIGHT)
	garage_button.pressed.connect(garage_pressed.emit)
	_garage_bot = BotPreview.new()
	_garage_bot.anchor_top = 0.5
	_garage_bot.anchor_bottom = 0.5
	_garage_bot.offset_left = GARAGE_BOT_MARGIN
	_garage_bot.offset_right = GARAGE_BOT_MARGIN + GARAGE_BOT_SIZE
	_garage_bot.offset_top = -GARAGE_BOT_SIZE * 0.5
	_garage_bot.offset_bottom = GARAGE_BOT_SIZE * 0.5
	garage_button.add_child(_garage_bot)
	rows.add_child(garage_button)
	_coins = CoinCounter.new()
	_coins.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rows.add_child(_coins)


## Rebuilds the cards for `levels` with each level's entry of `best_stars` (missing = 0
## stars), shows the `coins` total and the bot wearing `look` on the Garage button, shows the sound
## button as `sound_on`, and opens the screen.
func show_levels(levels: Array[LevelData], best_stars: Dictionary[StringName, int], coins: int,
		look: VacuumLook = null, sound_on: bool = true) -> void:
	_garage_bot.look = look
	show_sound(sound_on)
	for old_card: Node in _cards.get_children():
		_cards.remove_child(old_card)
		old_card.queue_free()
	var index: int = 0
	for level_data: LevelData in levels:
		var card: BigButton = _make_card(level_data, best_stars.get(level_data.id, 0))
		_cards.add_child(card)
		MenuMotion.appear(card, index, _look)
		index += 1
	MenuMotion.appear(garage_button, index, _look)
	_coins.amount = coins
	visible = true
	# Hidden until a key or gamepad press moves focus: a tap never shows the ring.
	if _cards.get_child_count() > 0:
		(_cards.get_child(0) as Button).grab_focus(true)
	else:
		garage_button.grab_focus(true)


## Shows the sound button as on or off.
func show_sound(sound_on: bool) -> void:
	sound_button.sound_on = sound_on


func _make_card(level_data: LevelData, stars: int) -> BigButton:
	var card: BigButton = BigButton.new(level_data.display_name, _look.cream, _look.toy_ink)
	card.icon_kind = &"play"
	card.icon_badge = _look.go_green
	card.custom_minimum_size = Vector2(0.0, CARD_HEIGHT)
	card.alignment = HORIZONTAL_ALIGNMENT_LEFT
	card.clip_text = true
	card.add_theme_constant_override("h_separation", CARD_TEXT_PADDING)
	card.pressed.connect(level_chosen.emit.bind(level_data))
	var stars_display: StarsDisplay = StarsDisplay.new()
	stars_display.hollow_color = _look.cream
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
