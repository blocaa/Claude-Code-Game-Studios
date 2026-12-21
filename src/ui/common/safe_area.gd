class_name SafeArea
extends RefCounted
## Where a phone's camera cutout, rounded corners and gesture bar sit, in viewport pixels (the
## 540x960 canvas the game draws on, scaled to the window by the stretch settings). The HUD, the
## menu screens and the steering pad keep their important parts inside what is left.
## Insets are a Vector4 of (left, top, right, bottom). On desktop and web they are all zero, so
## nothing moves there. Padding and limits come from `PhoneConfig`.
## Implements: story-021-android-release (phone behaviour).


## The current insets of `viewport`. Zero unless the game runs on an Android or iOS phone, or
## `PhoneConfig.preview_insets` is set (desktop and web only).
static func get_insets(viewport: Viewport) -> Vector4:
	var config: PhoneConfig = PhoneConfig.shared()
	if not OS.has_feature("mobile"):
		return _pad(config.preview_insets, config)
	var window: Rect2i = Rect2i(DisplayServer.window_get_position(), DisplayServer.window_get_size())
	return from_screen(DisplayServer.get_display_safe_area(), window, viewport.get_visible_rect().size, config)


## The insets for a window at `window` (screen pixels) whose safe part of the screen is `safe` (screen
## pixels), drawn on a viewport of `viewport_size`. Each edge's gap is scaled from window pixels to
## viewport pixels, padded and limited by `config`.
static func from_screen(safe: Rect2i, window: Rect2i, viewport_size: Vector2, config: PhoneConfig) -> Vector4:
	if window.size.x <= 0 or window.size.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		return Vector4.ZERO
	var scale: Vector2 = viewport_size / Vector2(window.size)
	var raw: Vector4 = Vector4(
			float(maxi(safe.position.x - window.position.x, 0)) * scale.x,
			float(maxi(safe.position.y - window.position.y, 0)) * scale.y,
			float(maxi(window.end.x - safe.end.x, 0)) * scale.x,
			float(maxi(window.end.y - safe.end.y, 0)) * scale.y)
	return _pad(raw, config)


## `raw` with the padding added to each edge that has a gap, each edge limited to `max_inset`.
static func _pad(raw: Vector4, config: PhoneConfig) -> Vector4:
	var padded: Vector4 = Vector4.ZERO
	for edge: int in 4:
		if raw[edge] > 0.0:
			padded[edge] = minf(raw[edge] + config.safe_area_padding, config.max_inset)
	return padded
