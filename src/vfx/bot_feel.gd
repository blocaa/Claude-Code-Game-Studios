class_name BotFeel
extends Node2D
## The feel pass for one level: squash/stretch pulses, eye swaps, the power-up rim glow, the combo
## pop, mess bursts, the sparkle trail and the cat's sit. A child of the `Level`, like the `Hud`:
## it only LISTENS to the level's gameplay signals (bump, pickup, battery, dock, power-up, pet
## catch) and writes a `VacuumPose` the bot draws with. Gameplay code never calls it.
## Squash/stretch transitions last 0.1 to 0.3 s; the persistent states (worried eyes, zz eyes,
## droop, power-up glow, bolt pulse while docked) last as long as their cause.
## Low battery means the bars are at or below `BatteryConfig.amber_at_bars` (the HUD's amber state).
## Eye priority: a momentary expression, then zz (battery empty), then worried (low), then neutral.
## A sock tangle (story-017) shows dizzy eyes and a wiggle for as long as the bot is tangled; the wiggle
## is skipped under the level's `reduce_motion`.
## Implements: story-011-feel-pass, story-017-socks-and-spills; design/art/art-bible.md sections 5, 7 and 8.

const EYES_NEUTRAL: Texture2D = preload("res://assets/art/bot/bot_eyes_neutral.png")
const EYES_HAPPY: Texture2D = preload("res://assets/art/bot/bot_eyes_happy.png")
const EYES_SQUINT: Texture2D = preload("res://assets/art/bot/bot_eyes_squint.png")
const EYES_WIDE: Texture2D = preload("res://assets/art/bot/bot_eyes_wide.png")
const EYES_CLOSED_HAPPY: Texture2D = preload("res://assets/art/bot/bot_eyes_closed_happy.png")
const EYES_WORRIED: Texture2D = preload("res://assets/art/bot/bot_eyes_worried.png")
const EYES_ZZ: Texture2D = preload("res://assets/art/bot/bot_eyes_zz.png")
const EYES_DIZZY: Texture2D = preload("res://assets/art/bot/bot_eyes_dizzy.png")
const EYES_BLINK: Texture2D = preload("res://assets/art/bot/bot_eyes_blink.png")
const DOT: Texture2D = preload("res://assets/art/vfx/vfx_dot_white.png")
const SPARKLE: Texture2D = preload("res://assets/art/vfx/vfx_sparkle_white.png")

## Tuning. Required.
@export var config: FeelConfig
## The HUD look, for the pop's colours/font and to keep the pop clear of the HUD band. Falls back
## to a default `HudTheme` when unset.
@export var hud_theme: HudTheme

var _level: Level
var _vacuum: Vacuum
var _battery: Battery
var _pet: Pet
var _tail: CatSitTail
var _bursts: BurstPool
var _pose: VacuumPose = VacuumPose.new()
var _clock: float = 0.0

# The current one-shot pulse.
var _pulse_t: float = 0.0
var _pulse_dur: float = 0.0
var _pulse_amp: Vector2 = Vector2.ZERO
var _hop_dir: Vector2 = Vector2.ZERO
var _hop_px: float = 0.0
var _wobble: float = 0.0
var _wobble_cycles: float = 0.0
var _bump_lockout: float = 0.0

# Eyes.
var _eyes_tex: Texture2D
var _eyes_left: float = 0.0

# The sock tangle wiggle: seconds since the tangle began.
var _tangle_t: float = 0.0

# Persistent states.
var _low: bool = false
var _empty: bool = false
var _docked: bool = false
var _droop: float = 0.0
var _active: Array[PowerUpConfig] = []
var _glow_color: Color = Color.WHITE
var _glow_amount: float = 0.0
var _flicker_left: float = 0.0

var _pop: ComboPop
var _pop_frame: int = -1

# The cat's sit.
var _sit_t: float = INF
var _sit_active: bool = false
var _sit_rest_until: float = 0.0


func _ready() -> void:
	_level = get_parent() as Level
	if _level == null or config == null:
		return
	# The level builds its battery in its own _ready, which runs after its children's.
	if not _level.is_node_ready():
		await _level.ready
	if _level.battery == null:
		return
	if hud_theme == null:
		hud_theme = HudTheme.new()
	_vacuum = _level.vacuum
	_battery = _level.battery
	_pet = _level.get_node_or_null("Pet") as Pet
	_bursts = BurstPool.new(config.max_particles_on_screen, config.max_burst_particles)
	_pose.glow_radius_scale = config.glow_radius_scale
	_pose.glow_width_scale = config.glow_width_scale
	_pose.glow_fill_alpha = config.glow_fill_alpha
	_vacuum.pose = _pose
	_low = _battery.get_bars() <= _battery.config.amber_at_bars and not _battery.is_empty()
	_empty = _battery.is_empty()
	_vacuum.bumped.connect(_on_bumped)
	_level.sock_tangled.connect(func(_cell: Vector2i) -> void: _tangle_t = 0.0)
	_vacuum.cell_entered.connect(_on_cell_entered)
	_level.mess_spawner.mess_picked_up.connect(_on_mess_picked_up)
	_battery.bars_changed.connect(_on_bars_changed)
	_battery.caught.connect(_on_battery_caught)
	_battery.battery_empty.connect(_on_battery_empty)
	_level.dock.bot_docked.connect(_on_docked)
	_level.dock.bot_undocked.connect(_on_undocked)
	_level.power_up_effects.power_up_started.connect(_on_power_up_started)
	_level.power_up_effects.power_up_refreshed.connect(_on_power_up_refreshed)
	_level.power_up_effects.power_up_expired.connect(_on_power_up_expired)
	if _pet != null:
		_pet.caught_bot.connect(_on_pet_caught_bot)
		_tail = CatSitTail.new()
		_tail.z_index = -1
		_tail.visible = false
		_tail.fill = config.cat_tail_color
		_tail.ink = config.cat_tail_ink
		_tail.length = float(_pet.cell_size) * _pet.config.radius_fraction * 0.9
		_tail.position = Vector2(0.55, 0.45) * float(_pet.cell_size) * _pet.config.radius_fraction
		_pet.add_child(_tail)


func _process(delta: float) -> void:
	if _vacuum == null:
		return
	_clock += delta
	_bump_lockout = maxf(_bump_lockout - delta, 0.0)
	_update_pose(delta)
	_update_cat(delta)


# --- Signal handlers -------------------------------------------------------------------------

func _on_bumped() -> void:
	if _bump_lockout > 0.0:
		return
	_bump_lockout = config.bump_seconds + config.bump_rest_seconds
	_start_pulse(config.bump_amp, config.bump_seconds)
	_show_eyes(EYES_SQUINT, config.eyes_hold_seconds)


func _on_cell_entered(_cell: Vector2i) -> void:
	# The sparkle trail: a few small white dots dropped just behind the bot, drifting back.
	if config.trail_amount <= 0:
		return
	var heading: Vector2 = Vector2(_vacuum.get_heading())
	var behind: Vector2 = _vacuum.position - heading * float(_level.cell_size) * 0.35
	_bursts.spawn(self, behind, config.trail_color, SPARKLE, config.trail_amount, config.trail_lifetime,
			config.trail_speed * 0.5, config.trail_speed, config.trail_scale, -heading, 60.0)


func _on_mess_picked_up(mess_type: MessType, combo_count: int) -> void:
	if combo_count >= config.combo_step_min:
		_start_pulse(config.combo_amp, config.combo_seconds)
		_show_eyes(EYES_HAPPY, config.eyes_hold_seconds)
		_show_pop(combo_count)
	else:
		_start_pulse(config.pickup_amp, config.pickup_seconds)
	_bursts.spawn(self, _vacuum.position, mess_type.color, DOT, config.burst_amount, config.burst_lifetime,
			config.burst_speed_min, config.burst_speed_max, config.burst_scale)


func _on_bars_changed(bars: int) -> void:
	_low = bars <= _battery.config.amber_at_bars and not _empty


func _on_battery_empty() -> void:
	_empty = true
	_low = false


func _on_battery_caught(_bars_left: int) -> void:
	# Hop away from whichever pet caught the bot: the nearest one (story-018: the cat, the dog or both).
	var away: Vector2 = Vector2.DOWN
	var catcher: Pet = _nearest_pet()
	if catcher != null and _vacuum.position.distance_to(catcher.position) > 0.01:
		away = (_vacuum.position - catcher.position).normalized()
	_start_pulse(config.catch_amp, config.catch_seconds)
	_hop_dir = away
	_hop_px = config.catch_hop_tiles * float(_level.cell_size)
	_wobble = deg_to_rad(config.catch_wobble_degrees)
	_wobble_cycles = config.catch_wobble_cycles
	_show_eyes(EYES_WIDE, config.eyes_hold_seconds)


## The level's pet closest to the bot, or null when it has none.
func _nearest_pet() -> Pet:
	var nearest: Pet = null
	for pet: Pet in _level.pets:
		if nearest == null or _vacuum.position.distance_to(pet.position) < _vacuum.position.distance_to(nearest.position):
			nearest = pet
	return nearest


func _on_docked() -> void:
	_docked = true
	_start_pulse(config.dock_amp, config.dock_seconds)
	_show_eyes(EYES_CLOSED_HAPPY, config.eyes_hold_seconds)


func _on_undocked() -> void:
	_docked = false


func _on_power_up_started(power_up: PowerUpConfig) -> void:
	_active.append(power_up)
	_power_up_pop(power_up)


func _on_power_up_refreshed(power_up: PowerUpConfig) -> void:
	_power_up_pop(power_up)


func _on_power_up_expired(power_up: PowerUpConfig) -> void:
	for i: int in range(_active.size() - 1, -1, -1):
		if _active[i].id == power_up.id:
			_active.remove_at(i)
	if _active.is_empty():
		# The glow flickers off and the bot blinks.
		_flicker_left = config.flicker_seconds
		_show_eyes(EYES_BLINK, config.blink_seconds)
	else:
		_glow_color = _active.back().color


func _on_pet_caught_bot() -> void:
	# caught_bot fires every frame the two overlap; one sit at a time, then a short rest.
	if _pet == null or _sit_active or _clock < _sit_rest_until:
		return
	_sit_active = true
	_sit_t = 0.0
	_tail.visible = true


# --- Pose --------------------------------------------------------------------------------------

func _power_up_pop(power_up: PowerUpConfig) -> void:
	_glow_color = power_up.color
	_glow_amount = 1.0
	_flicker_left = 0.0
	_start_pulse(config.power_up_amp, config.power_up_seconds)
	_show_eyes(EYES_HAPPY, config.eyes_hold_seconds)


func _start_pulse(amp: Vector2, seconds: float) -> void:
	_pulse_amp = amp
	_pulse_dur = maxf(seconds, 0.001)
	_pulse_t = 0.0
	_hop_px = 0.0
	_wobble = 0.0


func _show_eyes(texture: Texture2D, seconds: float) -> void:
	_eyes_tex = texture
	_eyes_left = seconds


func _update_pose(delta: float) -> void:
	var squash: Vector2 = Vector2.ONE
	var offset: Vector2 = Vector2.ZERO
	var spin: float = 0.0
	if _pulse_t < _pulse_dur:
		_pulse_t = minf(_pulse_t + delta, _pulse_dur)
		var p: float = _pulse_t / _pulse_dur
		var w: float = sin(PI * p)
		squash += _pulse_amp * w
		offset = _hop_dir * _hop_px * w
		spin = _wobble * sin(TAU * _wobble_cycles * p) * (1.0 - p)
	_droop = move_toward(_droop, 1.0 if _empty else 0.0, delta / maxf(config.droop_seconds, 0.001))
	squash += config.droop_amp * _droop

	var tangled: bool = _vacuum.is_tangled()
	if tangled:
		_tangle_t += delta
		if not _level.reduce_motion:
			spin += deg_to_rad(_level.hazard_config.tangle_wiggle_degrees) * sin(TAU * _level.hazard_config.tangle_wiggle_hz * _tangle_t)

	_eyes_left = maxf(_eyes_left - delta, 0.0)
	var eyes: Texture2D = EYES_NEUTRAL
	if tangled:
		eyes = EYES_DIZZY
	elif _eyes_left > 0.0:
		eyes = _eyes_tex
	elif _empty:
		eyes = EYES_ZZ
	elif _low:
		eyes = EYES_WORRIED

	if _flicker_left > 0.0:
		_flicker_left = maxf(_flicker_left - delta, 0.0)
		var step: float = config.flicker_seconds / float(config.flicker_count * 2)
		var phase: int = floori((config.flicker_seconds - _flicker_left) / step)
		_glow_amount = 1.0 if phase % 2 == 0 else config.flicker_dim_alpha
		if _flicker_left <= 0.0:
			_glow_amount = 0.0
	elif _active.is_empty():
		_glow_amount = 0.0

	var bolt: float = 1.0
	if _docked:
		bolt += config.bolt_pulse_amount * (0.5 + 0.5 * sin(TAU * _clock / config.bolt_pulse_seconds))

	_pose.scale = squash
	_pose.offset = offset
	_pose.spin = spin
	_pose.eyes = eyes
	_pose.glow_color = Color(_glow_color, _glow_amount)
	_pose.eye_tint = Color.WHITE.lerp(_glow_color, config.eye_tint_strength * _glow_amount)
	_pose.decal_scale = bolt
	_vacuum.queue_redraw()


# --- Combo pop ---------------------------------------------------------------------------------

func _show_pop(count: int) -> void:
	var frame: int = Engine.get_process_frames()
	if _pop != null and is_instance_valid(_pop) and _pop_frame == frame:
		_pop.set_count(count)
		return
	var pop: ComboPop = ComboPop.new()
	add_child(pop)
	pop.setup(count, hud_theme, config)
	var half: Vector2 = pop.get_half_size()
	var cell: float = float(_level.cell_size)
	var rise: float = config.pop_rise_tiles * cell
	var spread: float = clampf(float((count % 3) - 1) * config.pop_spread_px, -config.pop_max_spread_px, config.pop_max_spread_px)
	var spot: Vector2 = to_global(_vacuum.position + Vector2(spread, -cell * config.pop_start_tiles))
	# Keep the whole rise on screen and below the HUD band (which is drawn above the level anyway).
	var screen: Vector2 = get_viewport_rect().size
	spot.x = clampf(spot.x, half.x + config.pop_screen_margin, screen.x - half.x - config.pop_screen_margin)
	var hud_bottom: float = hud_theme.row2_top + hud_theme.row2_height + hud_theme.pill_gap + _level.hud.get_safe_shift()
	spot.y = maxf(spot.y, hud_bottom + half.y + rise)
	pop.begin(to_local(spot), rise)
	_pop = pop
	_pop_frame = frame


# --- The cat's sit -----------------------------------------------------------------------------

func _update_cat(delta: float) -> void:
	if _pet == null or not _sit_active:
		return
	_sit_t += delta
	if _sit_t >= config.cat_sit_seconds:
		_sit_active = false
		_sit_rest_until = _clock + config.cat_cooldown_seconds
		_pet.scale = Vector2.ONE
		_tail.visible = false
		return
	var sit_in: float = maxf(config.cat_sit_in_seconds, 0.001)
	var k: float = minf(clampf(_sit_t / sit_in, 0.0, 1.0), clampf((config.cat_sit_seconds - _sit_t) / sit_in, 0.0, 1.0))
	k = smoothstep(0.0, 1.0, k)
	var perk: float = 0.0
	if _sit_t > sit_in:
		perk = sin(PI * clampf((_sit_t - sit_in) / maxf(config.cat_perk_seconds, 0.001), 0.0, 1.0))
	_pet.scale = Vector2.ONE + config.cat_sit_amp * k + config.cat_perk_amp * perk
	_tail.rotation = deg_to_rad(config.cat_tail_flick_degrees) * sin(TAU * config.cat_tail_flick_hz * _sit_t) * k
