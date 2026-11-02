class_name ComboMeter
extends RefCounted
## Pure combo + colour-chain logic. No scene or real-time dependency: the caller
## passes the current time (`now`, seconds) so tests can drive a fake clock.
## Implements: design/game-brief.md MVP feature 2; story-002-mess-pickup-combo.

## Pickups in the current combo. 0 when no combo is running.
var count: int = 0

var _config: ComboConfig
var _last_pickup_time: float = 0.0
var _streak_color: Color = Color.WHITE
var _streak: int = 0


func _init(p_config: ComboConfig) -> void:
	_config = p_config


## Resets the combo to 0 if more than `combo_window_seconds` passed since the last pickup.
## Call every frame so a display sees the reset; `register_pickup` also calls it.
func update(now: float) -> void:
	if count > 0 and now - _last_pickup_time > _config.combo_window_seconds:
		count = 0
		_streak = 0


## Records a pickup of `color` at time `now` and returns true when it completes a
## colour chain (`chain_length` consecutive same-colour pickups in the combo).
## After a chain the streak restarts, so a long same-colour run pays again every
## `chain_length` pickups.
func register_pickup(now: float, color: Color) -> bool:
	update(now)
	count += 1
	_last_pickup_time = now
	if _streak > 0 and color == _streak_color:
		_streak += 1
	else:
		_streak = 1
		_streak_color = color
	if _streak >= _config.chain_length:
		_streak = 0
		return true
	return false
