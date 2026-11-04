class_name ComboPop
extends Node2D
## The "xN" pop: a Cream bubble with Toy Ink text (Fredoka via `HudTheme`) that grows in, rises and
## fades over `FeelConfig.pop_seconds`, then frees itself. It lives in the level layer, below the HUD.
## Implements: story-011-feel-pass; design/art/art-bible.md section 7 (combo step pops).

var _theme: HudTheme
var _config: FeelConfig
var _text: String = ""
var _text_size: int = 32
var _box_size: Vector2 = Vector2.ZERO
var _age: float = 0.0
var _start: Vector2 = Vector2.ZERO
var _rise: float = 0.0
var _started: bool = false


## Prepares the bubble for combo `count`. Call before `begin`.
func setup(count: int, theme: HudTheme, config: FeelConfig) -> void:
	_theme = theme
	_config = config
	_text_size = maxi(config.pop_text_size, theme.min_text_size)
	set_count(count)
	modulate.a = 0.0


## Changes the number shown (several pickups in one frame share one pop).
func set_count(count: int) -> void:
	_text = "x%d" % count
	var font: Font = _theme.get_font(_theme.weight_bold)
	_box_size = font.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, _text_size) \
			+ _config.pop_padding * 2.0
	queue_redraw()


## Half the bubble's width and height, in px.
func get_half_size() -> Vector2:
	return _box_size * 0.5


## Starts the rise from `start` (this node's parent space) going up by `rise` px.
func begin(start: Vector2, rise: float) -> void:
	_start = start
	_rise = rise
	_started = true
	position = start


func _process(delta: float) -> void:
	if not _started:
		return
	_age += delta
	var p: float = clampf(_age / _config.pop_seconds, 0.0, 1.0)
	position = _start + Vector2(0.0, -_rise * (1.0 - (1.0 - p) * (1.0 - p)))
	var grow: float = clampf(_age / _config.pop_scale_in_seconds, 0.0, 1.0)
	scale = Vector2.ONE * lerpf(_config.pop_start_scale, 1.0, grow)
	modulate.a = 1.0 - p * p
	if _age >= _config.pop_seconds:
		queue_free()


func _draw() -> void:
	if _theme == null:
		return
	var rect: Rect2 = Rect2(-_box_size * 0.5, _box_size)
	draw_style_box(_theme.make_box(_theme.cream, true, int(_config.pop_corner_radius)), rect)
	var font: Font = _theme.get_font(_theme.weight_bold)
	var baseline: float = -font.get_height(_text_size) * 0.5 + font.get_ascent(_text_size)
	draw_string(font, Vector2(-_box_size.x * 0.5 + _config.pop_padding.x, baseline), _text,
			HORIZONTAL_ALIGNMENT_LEFT, -1.0, _text_size, _theme.toy_ink)
