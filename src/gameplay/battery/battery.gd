class_name Battery
extends RefCounted
## Pure battery logic: slow drain while moving, recharge on the dock, a bar lost per
## pet catch with an invulnerability window, and a one-time empty latch. No scene or
## real-time dependency: the caller passes the current time (`now`, seconds) so tests
## can drive a fake clock.
## Charge is a float measured in bars. A bar counts as present until it is fully drained.
## Implements: design/game-brief.md MVP feature 3 + "Player goal & fail state"; story-004-battery-dock-pet.

## Emitted when the number of (partly or fully) charged bars changes.
signal bars_changed(bars: int)
## Emitted when a pet catch cost bars, with the bars left after it.
signal caught(bars_left: int)
## Emitted when the bot arrives on the dock with a battery that is not full.
signal recharge_started
## Emitted when a dock recharge reaches full.
signal fully_charged
## Emitted exactly once, when the charge reaches 0. The battery then stays empty.
signal battery_empty

## The tuning this battery runs on. Readable by the HUD (bar count, warning thresholds).
var config: BatteryConfig

var _charge: float
var _empty: bool = false
var _on_dock: bool = false
var _now: float = 0.0
var _invulnerable_until: float = -INF


## Starts full: `config.bar_count` bars.
func _init(p_config: BatteryConfig) -> void:
	config = p_config
	_charge = float(p_config.bar_count)


## Advances the clock to `now`: recharges while on the dock, otherwise drains while
## `is_moving`. Does nothing once empty. Call every frame.
func update(now: float, is_moving: bool) -> void:
	var delta: float = maxf(now - _now, 0.0)
	_now = now
	if _empty or delta == 0.0:
		return
	if _on_dock:
		if _charge < float(config.bar_count):
			_set_charge(_charge + delta / config.recharge_seconds_per_bar)
			if _charge >= float(config.bar_count):
				fully_charged.emit()
	elif is_moving:
		_set_charge(_charge - delta / config.drain_seconds_per_bar)
		_latch_if_empty()


## Tells the battery whether the bot is on the dock tile. Recharge runs only while true.
func set_on_dock(on_dock: bool) -> void:
	if on_dock and not _on_dock and not _empty and _charge < float(config.bar_count):
		recharge_started.emit()
	_on_dock = on_dock


## A pet caught the bot at `now`. Costs `config.catch_cost_bars` and starts the
## invulnerability window, then returns true. Inside the window, or once empty, it
## costs nothing and returns false, so one catch never costs several bars.
func catch_hit(now: float) -> bool:
	if _empty or now < _invulnerable_until:
		return false
	_invulnerable_until = now + config.invulnerability_seconds
	_set_charge(_charge - float(config.catch_cost_bars))
	caught.emit(get_bars())
	_latch_if_empty()
	return true


## Bars still holding charge (a partly drained bar counts), 0..`config.bar_count`.
func get_bars() -> int:
	return ceili(_charge)


## Exact charge in bars, 0.0..`config.bar_count`. For drawing partly drained bars.
func get_charge() -> float:
	return _charge


## True once the charge has reached 0. Stays true.
func is_empty() -> bool:
	return _empty


## True while a recent catch protects the bot (as of the last `update` time).
func is_invulnerable() -> bool:
	return _now < _invulnerable_until


func _set_charge(value: float) -> void:
	var old_bars: int = get_bars()
	_charge = clampf(value, 0.0, float(config.bar_count))
	if get_bars() != old_bars:
		bars_changed.emit(get_bars())


func _latch_if_empty() -> void:
	if _charge <= 0.0 and not _empty:
		_empty = true
		battery_empty.emit()
