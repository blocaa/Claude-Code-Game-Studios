class_name MenuMotion
extends RefCounted
## Shared menu animation: the press squash / release overshoot every touchable control gets, and
## the "appear" scale-in for panels and buttons. All numbers come from `HudTheme` (Menu motion).
## Controls scale around their centre; `stable_rect` keeps the touch area at its final size while
## they are scaled, so a button is hit-testable at full size from the first frame of its appear.
## Implements: story-012-menus-reward-sequence; design/art/art-bible.md section 7 (animation feel).

const META_TWEEN: StringName = &"_menu_motion_tween"
const META_PIVOT: StringName = &"_menu_motion_pivot"


## Gives `button` the press squash (down) and release overshoot (up).
static func hook_press(button: BaseButton, look: HudTheme) -> void:
	keep_pivot_centered(button)
	button.button_down.connect(_on_down.bind(button, look))
	button.button_up.connect(_on_up.bind(button, look))


## Keeps `control`'s scale pivot at its centre, also when it is resized later.
static func keep_pivot_centered(control: Control) -> void:
	if control.has_meta(META_PIVOT):
		return
	control.set_meta(META_PIVOT, true)
	control.resized.connect(func() -> void: control.pivot_offset = control.size * 0.5)
	control.pivot_offset = control.size * 0.5


## Scales `control` in from `appear_from` to 1.0 (back-out), starting `index * appear_stagger`
## seconds from now. The control must be in the tree.
static func appear(control: Control, index: int, look: HudTheme) -> void:
	keep_pivot_centered(control)
	var tween: Tween = _fresh_tween(control)
	control.scale = Vector2.ONE * look.appear_from
	tween.tween_property(control, "scale", Vector2.ONE, look.appear_time) \
			.set_delay(float(index) * look.appear_stagger).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The control's final-size touch area in its own (scaled) local coordinates. Use it from `_has_point`.
static func stable_rect(control: Control) -> Rect2:
	var inverse: Vector2 = Vector2(1.0 / maxf(control.scale.x, 0.01), 1.0 / maxf(control.scale.y, 0.01))
	var pivot: Vector2 = control.pivot_offset
	return Rect2(pivot - pivot * inverse, control.size * inverse)


static func _on_down(button: BaseButton, look: HudTheme) -> void:
	var tween: Tween = _fresh_tween(button)
	tween.tween_property(button, "scale", Vector2.ONE * look.press_scale, look.press_time) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


static func _on_up(button: BaseButton, look: HudTheme) -> void:
	var tween: Tween = _fresh_tween(button)
	tween.tween_property(button, "scale", Vector2.ONE * look.release_overshoot, look.release_time * look.release_overshoot_share) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", Vector2.ONE, look.release_time * (1.0 - look.release_overshoot_share)) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)


static func _fresh_tween(control: Control) -> Tween:
	if control.has_meta(META_TWEEN):
		var old: Variant = control.get_meta(META_TWEEN)
		if old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
	var tween: Tween = control.create_tween()
	control.set_meta(META_TWEEN, tween)
	return tween
