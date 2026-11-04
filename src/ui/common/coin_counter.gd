class_name CoinCounter
extends Control
## A drawn coin followed by a number: how many coins the player has. Display only: set `amount`
## and size the control; it ignores the mouse.
## Implements: story-006-garage-save (Garage).

const MIN_SIZE: Vector2 = Vector2(200.0, 64.0)
const COIN_RADIUS: float = 26.0
const COIN_MARGIN: float = 4.0
const TEXT_GAP: float = 14.0
const FONT_SIZE: int = 40
const TEXT_COLOR: Color = Color("33264D")

## The number shown.
var amount: int = 0:
	set(value):
		amount = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = MIN_SIZE


func _draw() -> void:
	var middle: float = size.y * 0.5
	UiIcons.draw_coin(self, Vector2(COIN_MARGIN + COIN_RADIUS, middle), COIN_RADIUS)
	var font: Font = HudTheme.shared().get_font(HudTheme.shared().weight_bold)
	var baseline: float = middle + (font.get_ascent(FONT_SIZE) - font.get_descent(FONT_SIZE)) * 0.5
	draw_string(font, Vector2(COIN_MARGIN + COIN_RADIUS * 2.0 + TEXT_GAP, baseline), str(amount),
			HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, TEXT_COLOR)
