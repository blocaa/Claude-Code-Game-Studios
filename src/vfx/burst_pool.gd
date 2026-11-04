class_name BurstPool
extends RefCounted
## Spawns one-shot CPUParticles2D bursts and keeps their total under a hard cap: no burst is bigger
## than `max_per_burst`, and a burst is trimmed (or skipped) so the live particles never pass
## `max_on_screen`. Particles fade out over their lifetime and each node frees itself when it ends.
## Implements: story-011-feel-pass; design/art/art-bible.md section 8 (<= 24 per burst, <= 150 on screen).

var max_on_screen: int
var max_per_burst: int

var _live: Array[CPUParticles2D] = []
var _fade: Gradient = Gradient.new()


func _init(p_max_on_screen: int, p_max_per_burst: int) -> void:
	max_on_screen = p_max_on_screen
	max_per_burst = p_max_per_burst
	_fade.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	_fade.set_color(1, Color(1.0, 1.0, 1.0, 0.0))


## Particles in the bursts that are still alive.
func live_count() -> int:
	var total: int = 0
	for i: int in range(_live.size() - 1, -1, -1):
		if is_instance_valid(_live[i]) and not _live[i].is_queued_for_deletion():
			total += _live[i].amount
		else:
			_live.remove_at(i)
	return total


## Starts a burst of up to `amount` particles of `texture` tinted `color` at `at` (in `parent`'s space).
## `direction` (when not zero) and `spread_degrees` aim it. Returns the node, or null when the cap
## left no room.
func spawn(parent: Node2D, at: Vector2, color: Color, texture: Texture2D, amount: int, lifetime: float,
		speed_min: float, speed_max: float, particle_scale: float, direction: Vector2 = Vector2.ZERO,
		spread_degrees: float = 180.0) -> CPUParticles2D:
	var count: int = mini(mini(amount, max_per_burst), max_on_screen - live_count())
	if count <= 0:
		return null
	var burst: CPUParticles2D = CPUParticles2D.new()
	burst.position = at
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.amount = count
	burst.lifetime = lifetime
	burst.texture = texture
	burst.direction = direction if direction != Vector2.ZERO else Vector2.UP
	burst.spread = spread_degrees
	burst.gravity = Vector2.ZERO
	burst.initial_velocity_min = speed_min
	burst.initial_velocity_max = speed_max
	burst.scale_amount_min = particle_scale * 0.6
	burst.scale_amount_max = particle_scale
	burst.color = color
	burst.color_ramp = _fade
	burst.finished.connect(burst.queue_free)
	parent.add_child(burst)
	burst.emitting = true
	_live.append(burst)
	return burst
