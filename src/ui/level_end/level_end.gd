class_name LevelEnd
extends Control
## End-of-level overlay on an opaque Cream card. Win or fail it plays a short reward sequence: the
## earned stars stamp in one by one (each with a burst), the score counts up, then coins
## fly out of the stars into a visible coin counter, which pulses on each arrival (about 2.3 s at
## most). A tap anywhere during the sequence jumps to its final state, and every press and release
## of that touch is swallowed (a phone sends each touch twice, as a touch and as an emulated mouse
## event, in either order), so it can never press a button. The Next / Retry / Levels buttons go
## live after `buttons_live_time`, and a button only fires for a press that began after it went
## live, so a drag still held when the level ended presses nothing. Display only: it reports presses as signals and
## never touches game state. Call `show_result` to open it.
## Implements: design/game-brief.md "Player goal & fail state"; story-005-levels-stars-scoring; story-012-menus-reward-sequence.

## Emitted when the player taps Retry.
signal retry_pressed
## Emitted when the player taps Next level (only offered after a win with a level after it).
signal next_pressed
## Emitted when the player taps Levels.
signal select_pressed

var _look: HudTheme
var _panel: PanelContainer
var _title: Label
var _stars: StarsDisplay
var _score: Label
var _combo: Label
var _coin_row: HBoxContainer
var _coin_icon: GlyphIcon
## The coin counter's number (the player's coins; counts up as flying coins arrive).
var _coins: Label
var _next_button: BigButton
var _retry_button: BigButton
var _select_button: BigButton
var _fx: Control

var _result: LevelResult
var _final_score: int = 0
var _running: bool = false
var _live: bool = false
var _fresh_touch: bool = false
## True from a skip tap's press until its release: the rest of that touch is swallowed.
var _swallowing: bool = false
var _serial: int = 0
var _seq: Tween
var _fx_tweens: Array[Tween] = []
var _bursts: Array[Node] = []
var _pulse: Tween
var _coins_before: int = 0
var _coins_final: int = 0
var _coin_total: int = 0
var _coins_arrived: int = 0


func _ready() -> void:
	_look = HudTheme.shared()
	visible = false
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(_look.toy_ink, _look.dim_alpha)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(_look.results_panel_width, 0.0)
	_panel.add_theme_stylebox_override("panel", _look.make_panel_box())
	center.add_child(_panel)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.add_theme_constant_override("separation", _look.results_row_gap)
	_panel.add_child(rows)

	_title = _make_label(_look.card_header_size, _look.weight_bold)
	rows.add_child(_title)
	_stars = StarsDisplay.new()
	_stars.hollow_color = _look.cream
	_stars.custom_minimum_size = _look.results_stars_size
	rows.add_child(_stars)
	_score = _add_stat_row(rows, &"sparkle", _look.numeral_size, _look.weight_bold)
	_combo = _add_stat_row(rows, &"bolt", _look.min_text_size, _look.weight_semibold)
	_coin_row = HBoxContainer.new()
	_coin_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_coin_row.add_theme_constant_override("separation", _look.results_row_gap)
	_coin_icon = GlyphIcon.new(&"coin", _look.icon_size)
	_coin_row.add_child(_coin_icon)
	_coins = _make_label(_look.numeral_size, _look.weight_bold)
	_coin_row.add_child(_coins)
	rows.add_child(_coin_row)
	MenuMotion.keep_pivot_centered(_coin_row)

	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", _look.results_row_gap)
	rows.add_child(buttons)
	_next_button = _make_button(buttons, tr("Next"), _look.go_green, &"play", next_pressed)
	_retry_button = _make_button(buttons, tr("Retry"), _look.retry_orange, &"retry", retry_pressed)
	_select_button = _make_button(buttons, tr("Levels"), _look.nav_blue, &"home", select_pressed)

	# Flying coins and anything else that must draw above the card.
	_fx = Control.new()
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fx)


## Opens the overlay for `result`. `has_next_level` shows the Next button after a win.
## `total_coins` is the player's coin total after this result (the counter counts up to it from
## `total_coins - result.coins`); -1 shows just the coins won.
func show_result(result: LevelResult, has_next_level: bool, total_coins: int = -1) -> void:
	_stop_sequence()
	_serial += 1
	_result = result
	_swallowing = false
	if result.won:
		_title.text = tr("Squeaky clean!")
	else:
		_title.text = tr("Caught by the cat!") if result.caught_out else tr("Battery empty!")
	_combo.text = tr("Best combo x%d") % result.best_combo
	_final_score = result.score
	_score.text = "0"
	_coins_final = total_coins if total_coins >= 0 else result.coins
	_coins_before = maxi(_coins_final - result.coins, 0)
	_coins.text = str(_coins_before)
	_coin_row.visible = result.won or result.coins > 0
	_coin_row.scale = Vector2.ONE
	_next_button.visible = result.won and has_next_level
	_retry_button.size_flags_stretch_ratio = 1.0 if _next_button.visible else _look.results_retry_stretch
	_stars.earned = result.stars
	_stars.revealed = 0
	_stars.reset_scales()
	_set_live(false)
	visible = true
	MenuMotion.appear(_panel, 0, _look)
	var index: int = 1
	for button: BigButton in [_next_button, _retry_button, _select_button]:
		if button.visible:
			MenuMotion.appear(button, index, _look)
			index += 1
	_start_sequence()
	var serial: int = _serial
	get_tree().create_timer(_look.buttons_live_time).timeout.connect(func() -> void:
		# A skip may already have made them live; going live again would drop a press under way.
		if serial == _serial and not _live:
			_set_live(true))
	# Hidden until a key or gamepad press moves focus: a tap never shows the ring.
	(_next_button if _next_button.visible else _retry_button).grab_focus(true)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var is_touch: bool = (event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) \
			or event is InputEventScreenTouch
	if not is_touch:
		return
	if _swallowing:
		get_viewport().set_input_as_handled()
		if not event.is_pressed():
			_swallowing = false
	elif _running and event.is_pressed():
		_finish_sequence()
		_swallowing = true
		get_viewport().set_input_as_handled()


func _start_sequence() -> void:
	_running = true
	_seq = create_tween().set_parallel(true)
	var start: float = _look.sequence_start_delay
	_seq.tween_method(_set_score, 0.0, float(_final_score), _look.count_up_time).set_delay(start) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for i: int in _result.stars:
		_seq.tween_callback(_stamp_star.bind(i)).set_delay(start + float(i) * _look.star_interval)
	var coins_start: float = start
	if _result.stars > 0:
		coins_start += float(_result.stars - 1) * _look.star_interval + _look.star_time
	var end: float = coins_start
	_coin_total = 0
	if _result.coins > 0:
		_coin_total = clampi(ceili(float(_result.coins) / float(_look.coins_per_token)), _look.coin_min, _look.coin_max)
		for i: int in _coin_total:
			_seq.tween_callback(_launch_coin.bind(i)).set_delay(coins_start + float(i) * _look.coin_gap)
		end = coins_start + float(_coin_total - 1) * _look.coin_gap + _look.coin_arc_time + _look.coin_fly_time
	_seq.tween_callback(func() -> void: _running = false).set_delay(maxf(end, start + _look.count_up_time))


func _stamp_star(index: int) -> void:
	_stars.revealed = index + 1
	_stars.set_star_scale(index, Vector2.ONE * _look.star_from)
	var tween: Tween = _track(create_tween())
	tween.tween_method(_set_star_uniform.bind(index), _look.star_from, 1.0, _look.star_time) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_burst.bind(index))
	tween.tween_method(_set_star_squash.bind(index), 1.0, 0.0, _look.star_squash_time) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _set_star_uniform(value: float, index: int) -> void:
	_stars.set_star_scale(index, Vector2.ONE * value)


func _set_star_squash(amount: float, index: int) -> void:
	_stars.set_star_scale(index, Vector2(1.0 + amount * _look.star_squash, 1.0 - amount * _look.star_squash))


## A one-shot burst of gold specks at star `index`; later stars burst bigger.
func _burst(index: int) -> void:
	var particles: CPUParticles2D = CPUParticles2D.new()
	particles.position = _stars.star_center(index)
	particles.amount = mini(_look.burst_base + _look.burst_step * index, _look.burst_max)
	particles.lifetime = _look.burst_lifetime
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.direction = Vector2.UP
	particles.spread = 180.0
	particles.gravity = Vector2.ZERO
	particles.initial_velocity_min = _look.burst_speed * _look.burst_speed_min_share
	particles.initial_velocity_max = _look.burst_speed * (1.0 + _look.burst_growth * float(index))
	particles.scale_amount_min = _look.burst_particle_size * _look.burst_size_min_share
	particles.scale_amount_max = _look.burst_particle_size * (1.0 + _look.burst_growth * float(index))
	particles.color = _look.reward_gold
	_stars.add_child(particles)
	particles.emitting = true
	_bursts.append(particles)
	get_tree().create_timer(_look.burst_lifetime + _look.burst_free_delay).timeout.connect(particles.queue_free)


func _launch_coin(index: int) -> void:
	var coin: GlyphIcon = GlyphIcon.new(&"coin", _look.coin_size)
	coin.size = Vector2.ONE * _look.coin_size
	var half: Vector2 = coin.size * 0.5
	var origin: Vector2 = _stars.global_position + _stars.size * 0.5 - _fx.global_position
	var angle: float = -PI * 0.5 + (float(index) - float(_coin_total - 1) * 0.5) * _look.coin_arc_spread
	var apex: Vector2 = origin + Vector2.from_angle(angle) * _look.coin_arc_radius
	var target: Vector2 = _coin_icon.global_position + _coin_icon.size * 0.5 - _fx.global_position
	coin.position = origin - half
	_fx.add_child(coin)
	var tween: Tween = _track(create_tween())
	tween.tween_property(coin, "position", apex - half, _look.coin_arc_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(coin, "position", target - half, _look.coin_fly_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_coin_arrived.bind(coin))


func _coin_arrived(coin: Control) -> void:
	coin.queue_free()
	_coins_arrived += 1
	_coins.text = str(_coins_before + roundi(float(_result.coins) * float(_coins_arrived) / float(_coin_total)))
	if _pulse != null and _pulse.is_valid():
		_pulse.kill()
	_pulse = create_tween()
	_pulse.tween_property(_coin_row, "scale", Vector2.ONE * _look.counter_pulse, _look.counter_pulse_time * 0.5) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pulse.tween_property(_coin_row, "scale", Vector2.ONE, _look.counter_pulse_time * 0.5) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _set_score(value: float) -> void:
	_score.text = str(roundi(value))


## Jumps the sequence to its final state (stars, score, coins) and lets the buttons go live.
func _finish_sequence() -> void:
	if not _running:
		return
	_stop_sequence()
	_stars.revealed = _result.stars
	_stars.reset_scales()
	_set_score(float(_final_score))
	_coins.text = str(_coins_final)
	_coin_row.scale = Vector2.ONE
	if not _live:
		_set_live(true)


func _stop_sequence() -> void:
	_running = false
	_coins_arrived = 0
	if _seq != null and _seq.is_valid():
		_seq.kill()
	for tween: Tween in _fx_tweens:
		if tween.is_valid():
			tween.kill()
	_fx_tweens.clear()
	if _pulse != null and _pulse.is_valid():
		_pulse.kill()
	for child: Node in _fx.get_children():
		child.queue_free()
	for burst: Node in _bursts:
		if is_instance_valid(burst):
			burst.queue_free()
	_bursts.clear()


func _track(tween: Tween) -> Tween:
	_fx_tweens.append(tween)
	return tween


## Buttons take touches only while live, and fire only for a press that began after they went live.
func _set_live(on: bool) -> void:
	_live = on
	_fresh_touch = false
	for button: BigButton in [_next_button, _retry_button, _select_button]:
		button.mouse_filter = Control.MOUSE_FILTER_STOP if on else Control.MOUSE_FILTER_IGNORE


func _emit_button(which: Signal) -> void:
	if _live and _fresh_touch:
		_fresh_touch = false
		which.emit()


func _make_button(parent: Control, label: String, color: Color, icon: StringName, which: Signal) -> BigButton:
	var button: BigButton = BigButton.new(label, color)
	button.icon_kind = icon
	button.icon_side = &"top"
	button.custom_minimum_size = Vector2(_look.touch_min, _look.results_button_height)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", _look.min_text_size)
	button.button_down.connect(func() -> void: _fresh_touch = _live)
	button.pressed.connect(_emit_button.bind(which))
	parent.add_child(button)
	return button


func _add_stat_row(parent: Control, kind: StringName, font_size: int, weight: int) -> Label:
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", _look.results_row_gap)
	row.add_child(GlyphIcon.new(kind, _look.icon_size if font_size >= _look.numeral_size else _look.touch_min * 0.5))
	var label: Label = _make_label(font_size, weight)
	row.add_child(label)
	parent.add_child(row)
	return label


func _make_label(font_size: int, weight: int) -> Label:
	var label: Label = Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.add_theme_font_override("font", _look.get_font(weight))
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", _look.toy_ink)
	return label
