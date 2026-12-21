class_name SoundConfig
extends Resource
## Tunable values for the sound effects: which stream plays for each game event, how loud, how the
## slurp's pitch climbs with the combo, and how often a wall bump may sound. Also the lobby music:
## its looping track, its volume and its fade times.
## Implements: design/game-brief.md MVP feature 7; story-007-placeholder-sound-set, story-018-living-room, story-020-lobby-music.

## Event ids the `AudioRouter` plays; the keys of `streams` and `volumes_db`.
const EVENT_POWER_ON: StringName = &"power_on"
const EVENT_BUMP: StringName = &"bump"
const EVENT_SLURP: StringName = &"slurp"
const EVENT_POWER_UP: StringName = &"power_up"
const EVENT_DOCK: StringName = &"dock"
const EVENT_DOOR_OPEN: StringName = &"door_open"
const EVENT_SOCK_TANGLE: StringName = &"sock_tangle"
const EVENT_SPILL_SLIDE: StringName = &"spill_slide"
const EVENT_LEVEL_CLEAR: StringName = &"level_clear"
## A pet wakes from a nap (the dog's yip, a warning that it moves again; story-018).
const EVENT_DOG_YIP: StringName = &"dog_yip"

## The sound played for each event id. An event without a stream is silent.
@export var streams: Dictionary[StringName, AudioStream] = {}
## Volume of each event in decibels (0 = as recorded). An event without an entry plays at 0 dB.
@export var volumes_db: Dictionary[StringName, float] = {}

@export_group("Slurp")
## Pitch scale added to the slurp for each combo step above the first pickup.
@export var slurp_pitch_step: float = 0.06
## Most combo steps that raise the pitch; the slurp stops climbing after this many.
@export var slurp_max_steps: int = 12

@export_group("Playback")
## Shortest time between two wall-bump sounds, in seconds.
@export var bump_cooldown_seconds: float = 0.25
## Sounds that can play at the same time; a new one cuts off the oldest when all are busy.
@export var max_voices: int = 8

@export_group("Music")
## The lobby music track; it must loop by itself (the WAV is imported with a forward loop). Empty means no music.
@export var music_stream: AudioStream
## Volume of the lobby music in decibels (0 = as recorded); keep it well below the effects.
@export var music_volume_db: float = -9.0
## Seconds the music takes to fade in when a lobby screen shows.
@export var music_fade_in_seconds: float = 1.5
## Seconds the music takes to fade out when a level starts.
@export var music_fade_out_seconds: float = 0.8


## The slurp's pitch scale for the combo count after a pickup: `1 + step * min(count - 1, max_steps)`.
## A count of 1 (or less) is the base pitch of 1.0.
func get_slurp_pitch(combo_count: int) -> float:
	return 1.0 + slurp_pitch_step * float(clampi(combo_count - 1, 0, slurp_max_steps))
