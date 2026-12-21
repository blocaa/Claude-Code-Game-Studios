class_name LevelSelect
extends Control
## The level select, in two modes. Rooms (`show_rooms`): one big `RoomCard` per room, with the Garage
## button; tapping an open room requests it, tapping a locked or coming-soon room only wobbles the card.
## One room's levels (`show_room_levels`): the room's name as the title, one big card per level showing
## its name and best stars (drawn star shapes, 0..3), and a Back button instead of the Garage button.
## Tapping a level card requests that level. Display only: it reads what it is given and reports taps
## as signals. On a phone its edges keep clear of a camera cutout and the gesture bar (`SafeArea`).
## Look: menu sky, Cream cards with Toy Ink outlines, a Go Green play badge per level card, a Nav Blue
## Garage (or Back) button; no reading is needed to use it (art bible section 7).
## Implements: design/game-brief.md MVP feature 5 + Phase 2 item 3; story-005-levels-stars-scoring;
## story-012-menus-reward-sequence; story-015-rooms-and-unlocks; story-021-android-release.

## Emitted when the player taps a level's card.
signal level_chosen(level_data: LevelData)
## Emitted when the player taps an open room's card (a room with levels the player may play).
signal room_chosen(room: RoomData)
## Emitted when the player taps Back on a room's levels.
signal back_pressed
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

## Skips the wobble of a refused room card and the unlock pop (the red ring still shows).
@export var reduce_motion: bool = false

## The big Garage button (shows the player's bot), on the room cards; readable by capture helpers.
var garage_button: BigButton
## The Back button, on a room's levels; readable by capture helpers.
var back_button: BigButton
## The big sound on/off button; readable by capture helpers.
var sound_button: SoundToggle
## True while the room cards show, false while one room's levels show (read by `GameFlow` for the back button).
var showing_rooms: bool = true

var _look: HudTheme
var _margin_box: MarginContainer
var _garage_bot: BotPreview
var _title: Label
var _scroll: ScrollContainer
var _cards: VBoxContainer
var _coins: CoinCounter


func _ready() -> void:
	_look = HudTheme.shared()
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
	rows.add_theme_constant_override("separation", CARD_SEPARATION)
	_margin_box.add_child(rows)
	var title_row: HBoxContainer = HBoxContainer.new()
	rows.add_child(title_row)
	_title = Label.new()
	_title.add_theme_font_override("font", _look.get_font(_look.weight_bold))
	_title.add_theme_font_size_override("font_size", _look.title_size)
	_title.add_theme_color_override("font_color", _look.toy_ink)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_row.add_child(_title)
	sound_button = SoundToggle.new()
	sound_button.pressed.connect(func() -> void: sound_toggled.emit(not sound_button.sound_on))
	title_row.add_child(sound_button)
	# The cards scroll (a finger drag or the wheel) between the title and the Garage / Back button,
	# which stay on screen however many cards there are (story-014: six Kitchen levels).
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.follow_focus = true
	rows.add_child(_scroll)
	_cards = VBoxContainer.new()
	_cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards.add_theme_constant_override("separation", CARD_SEPARATION)
	_scroll.add_child(_cards)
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
	back_button = BigButton.new("", _look.nav_blue)
	back_button.icon_kind = &"back"
	back_button.custom_minimum_size = Vector2(0.0, CARD_HEIGHT)
	back_button.pressed.connect(back_pressed.emit)
	rows.add_child(back_button)
	_coins = CoinCounter.new()
	_coins.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rows.add_child(_coins)


## Shows the room cards: one per room in `rooms`, with stars from `best_stars` (a level never played
## has no entry), the `coins` total, the bot wearing `look` on the Garage button and the sound button
## as `sound_on`, and opens the screen. A room in `popping` plays its unlock pop.
func show_rooms(rooms: Array[RoomData], best_stars: Dictionary[StringName, int], coins: int,
		look: VacuumLook = null, sound_on: bool = true, popping: Array[RoomData] = []) -> void:
	_title.text = tr("Sweep Bots!")
	_garage_bot.look = look
	_open_screen(true, coins, sound_on)
	var index: int = 0
	for room: RoomData in rooms:
		var card: RoomCard = RoomCard.new(room, best_stars)
		card.pressed.connect(_on_room_pressed.bind(card))
		_cards.add_child(card)
		MenuMotion.appear(card, index, _look)
		if popping.has(room):
			card.pop(float(index) * _look.appear_stagger + _look.appear_time + _look.room_pop_delay, reduce_motion)
		index += 1
	MenuMotion.appear(garage_button, index, _look)
	_focus_first_card(garage_button)


## Shows the levels of `room` as cards with their best stars from `best_stars` (missing = 0 stars),
## the room's name as the title, the `coins` total and the sound button as `sound_on`, and opens the screen.
func show_room_levels(room: RoomData, best_stars: Dictionary[StringName, int], coins: int,
		sound_on: bool = true) -> void:
	_title.text = room.display_name
	_open_screen(false, coins, sound_on)
	var index: int = 0
	for level_data: LevelData in room.levels:
		var card: BigButton = _make_card(level_data, best_stars.get(level_data.id, 0))
		_cards.add_child(card)
		MenuMotion.appear(card, index, _look)
		index += 1
	MenuMotion.appear(back_button, index, _look)
	_focus_first_card(back_button)


## Keeps the screen's content inside the phone's safe area: each edge is `SCREEN_MARGIN`, or the
## camera cutout / gesture bar gap when that is bigger. Runs on its own when the window changes size.
func apply_safe_area() -> void:
	var insets: Vector4 = SafeArea.get_insets(get_viewport())
	_margin_box.add_theme_constant_override("margin_left", maxi(SCREEN_MARGIN, ceili(insets.x)))
	_margin_box.add_theme_constant_override("margin_top", maxi(SCREEN_MARGIN, ceili(insets.y)))
	_margin_box.add_theme_constant_override("margin_right", maxi(SCREEN_MARGIN, ceili(insets.z)))
	_margin_box.add_theme_constant_override("margin_bottom", maxi(SCREEN_MARGIN, ceili(insets.w)))


## Shows the sound button as on or off.
func show_sound(sound_on: bool) -> void:
	sound_button.sound_on = sound_on


## Clears the cards, shows the Garage button (rooms) or the Back button (a room's levels), and opens.
func _open_screen(rooms_mode: bool, coins: int, sound_on: bool) -> void:
	show_sound(sound_on)
	for old_card: Node in _cards.get_children():
		_cards.remove_child(old_card)
		old_card.queue_free()
	_scroll.scroll_vertical = 0
	showing_rooms = rooms_mode
	garage_button.visible = rooms_mode
	back_button.visible = not rooms_mode
	_coins.amount = coins
	visible = true


## Hidden until a key or gamepad press moves focus: a tap never shows the ring.
func _focus_first_card(fallback: Button) -> void:
	if _cards.get_child_count() > 0:
		(_cards.get_child(0) as Button).grab_focus(true)
	else:
		fallback.grab_focus(true)


func _on_room_pressed(card: RoomCard) -> void:
	if card.state == RoomCard.State.OPEN:
		room_chosen.emit(card.room)
	else:
		card.deny(reduce_motion)


func _make_card(level_data: LevelData, stars: int) -> BigButton:
	var card: BigButton = BigButton.new(level_data.display_name, _look.cream, _look.toy_ink)
	card.icon_kind = &"play"
	card.icon_badge = _look.go_green
	card.custom_minimum_size = Vector2(0.0, CARD_HEIGHT)
	card.alignment = HORIZONTAL_ALIGNMENT_LEFT
	card.clip_text = true
	card.add_theme_constant_override("h_separation", CARD_TEXT_PADDING)
	# Inset ring: the scroll area clips anything drawn outside the card.
	card.add_theme_stylebox_override("focus", _look.make_focus_box(_look.button_radius, true))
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
