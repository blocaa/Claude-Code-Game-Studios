class_name SoundToggle
extends BigButton
## A big square sound on/off button drawn as a loudspeaker (with sound waves when on, crossed out
## in red when off): no reading needed. Display only: it shows `sound_on` and reports a tap
## through `pressed`; whoever owns the setting flips `sound_on`.
## Implements: design/game-brief.md MVP feature 7; story-007-placeholder-sound-set.

const BUTTON_COLOR: Color = Color(1.0, 1.0, 1.0)
const ICON_COLOR: Color = Color(0.2, 0.15, 0.3)
const ICON_COLOR_OFF: Color = Color(0.5, 0.47, 0.55)
## Side of the (square) touch target in pixels; at least 96.
const TOUCH_SIZE: float = 112.0
## Icon size as a share of the touch target.
const ICON_FRACTION: float = 0.62

## Whether the sound is currently on (what the icon shows).
var sound_on: bool = true:
	set(value):
		sound_on = value
		queue_redraw()


func _init() -> void:
	super(tr("Sound"), BUTTON_COLOR)
	text = ""
	tooltip_text = tr("Sound")
	custom_minimum_size = Vector2(TOUCH_SIZE, TOUCH_SIZE)


func _draw() -> void:
	UiIcons.draw_speaker(self, size * 0.5, minf(size.x, size.y) * ICON_FRACTION,
			ICON_COLOR if sound_on else ICON_COLOR_OFF, sound_on)
