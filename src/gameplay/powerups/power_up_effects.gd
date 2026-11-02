class_name PowerUpEffects
extends RefCounted
## Pure power-up timer/effect logic. No scene or real-time dependency: the caller
## passes the current time (`now`, seconds) so tests can drive a fake clock.
## Effects are read as multipliers/additions on top of base values; this class
## never touches MovementConfig or MessType, so an expired power-up leaves the
## base values exactly as they were.
## Implements: design/game-brief.md MVP feature 4; story-003-power-ups.

## Emitted when a power-up that was not running becomes active.
signal power_up_started(config: PowerUpConfig)
## Emitted when a power-up that is already running is picked up again (its timer restarted).
signal power_up_refreshed(config: PowerUpConfig)
## Emitted when a power-up's time runs out, after it was removed from the active set.
signal power_up_expired(config: PowerUpConfig)

var _active: Dictionary[StringName, PowerUpConfig] = {}
var _expires_at: Dictionary[StringName, float] = {}
var _now: float = 0.0


## Expires every power-up whose time is up at `now`. Call every frame so readers
## (speed, reach, rings) never see a stale power-up; `activate` also calls it.
func update(now: float) -> void:
	_now = now
	for id: StringName in _active.keys():
		if now >= _expires_at[id]:
			var config: PowerUpConfig = _active[id]
			_active.erase(id)
			_expires_at.erase(id)
			power_up_expired.emit(config)


## Starts `config` at time `now`, lasting `config.duration_seconds`. If it is already
## active its timer restarts from full. Different power-ups run side by side.
func activate(config: PowerUpConfig, now: float) -> void:
	update(now)
	var was_active: bool = _active.has(config.id)
	_active[config.id] = config
	_expires_at[config.id] = now + config.duration_seconds
	if was_active:
		power_up_refreshed.emit(config)
	else:
		power_up_started.emit(config)


## True while the power-up with this id is running (as of the last `update`/`activate` time).
func is_active(id: StringName) -> bool:
	return _active.has(id)


## Remaining time of the power-up as a fraction: 1.0 just after pickup, 0.0 when
## expired or not active. Measured at the last `update`/`activate` time.
func get_remaining_fraction(id: StringName) -> float:
	if not _active.has(id):
		return 0.0
	return clampf((_expires_at[id] - _now) / _active[id].duration_seconds, 0.0, 1.0)


## Combined move-speed multiplier of all active power-ups; exactly 1.0 when none is active.
func get_speed_multiplier() -> float:
	var multiplier: float = 1.0
	for config: PowerUpConfig in _active.values():
		multiplier *= config.speed_multiplier
	return multiplier


## Extra tiles picked up on each side of the path: the largest reach among active
## power-ups, 0 when none is active.
func get_pickup_reach() -> int:
	var reach: int = 0
	for config: PowerUpConfig in _active.values():
		reach = maxi(reach, config.pickup_reach)
	return reach


## The configs of the running power-ups, oldest pickup first (a refresh keeps its place).
func get_active_configs() -> Array[PowerUpConfig]:
	var configs: Array[PowerUpConfig] = []
	configs.assign(_active.values())
	return configs
