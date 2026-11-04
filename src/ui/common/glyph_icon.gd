class_name GlyphIcon
extends Control
## A non-interactive chunky icon from the art bible section 7 set (see `UiIcons.draw_icon`),
## drawn in Toy Ink with a 3 px outline, a top-left highlight and a soft shadow.
## Implements: story-012-menus-reward-sequence.

## Which icon: play, retry, home, wrench, padlock, back, pause, star, coin, bolt, sparkle, speaker.
var kind: StringName = &"":
	set(value):
		kind = value
		queue_redraw()

var _look: HudTheme


## `p_px` is the icon's side in pixels (at least 48 to meet the art bible).
func _init(p_kind: StringName = &"", p_px: float = 56.0) -> void:
	_look = HudTheme.shared()
	kind = p_kind
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(p_px, p_px)


func _draw() -> void:
	UiIcons.draw_icon(self, kind, size * 0.5, minf(size.x, size.y), _look.toy_ink, _look.icon_outline)
