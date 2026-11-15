class_name AudioRouter
extends Node
## Plays the game's sound effects in response to gameplay signals; gameplay code never calls it.
## `watch` connects it to a `GameFlow`: the flow's `level_started` plays the power-on sound and
## hooks the new level's signals (wall bump, mess pickup, power-up pickup, docking, a door opening, a sock tangle, a spill slide, a pet waking from a nap, level won).
## Which stream, volume, slurp pitch step and bump cooldown all come from the `SoundConfig`.
## Sound on/off is one global switch: the Master audio bus is muted, and while it is muted no
## player is started, so ALL game audio is silent, not just these effects.
## Implements: design/game-brief.md MVP feature 7; story-007-placeholder-sound-set, story-016-doors-and-switches, story-017-socks-and-spills, story-018-living-room.

## Emitted for every sound the router decides on. `muted` is true when sound is off and nothing
## was played. Display and capture helpers can listen; nothing in the game depends on it.
signal sound_triggered(event: StringName, pitch_scale: float, muted: bool)

## The audio bus all effects play on (and that the on/off switch mutes).
const MASTER_BUS: StringName = &"Master"

## Event -> stream map, volumes, slurp pitch rule and bump cooldown. Required.
@export var config: SoundConfig

var _flow: GameFlow
var _voices: Array[AudioStreamPlayer] = []
var _next_voice: int = 0
## Sum of `_process` deltas; the bump cooldown runs on it (deterministic when recording).
var _clock: float = 0.0
var _last_bump_time: float = -INF


func _ready() -> void:
	for i: int in config.max_voices:
		var voice: AudioStreamPlayer = AudioStreamPlayer.new()
		voice.bus = MASTER_BUS
		add_child(voice)
		_voices.append(voice)


func _process(delta: float) -> void:
	_clock += delta


## Starts listening to `flow`: every level it starts gets wired up.
func watch(flow: GameFlow) -> void:
	_flow = flow
	flow.level_started.connect(_on_level_started)


## Turns all game audio on or off (mutes the Master bus).
func set_sound_on(on: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index(MASTER_BUS), not on)


## True unless sound was turned off.
func is_sound_on() -> bool:
	return not AudioServer.is_bus_mute(AudioServer.get_bus_index(MASTER_BUS))


func _on_level_started(_level_data: LevelData) -> void:
	var level: Level = _flow.current_level
	level.vacuum.bumped.connect(_on_bumped)
	level.mess_spawner.mess_picked_up.connect(_on_mess_picked_up)
	level.power_up_effects.power_up_started.connect(_on_power_up)
	level.power_up_effects.power_up_refreshed.connect(_on_power_up)
	level.dock.bot_docked.connect(_play.bind(SoundConfig.EVENT_DOCK))
	level.door_opened.connect(_on_door_opened)
	level.sock_tangled.connect(_on_sock_tangled)
	level.spill_slid.connect(_on_spill_slid)
	level.pet_woke_up.connect(_on_pet_woke_up)
	level.level_won.connect(_on_level_won)
	_play(SoundConfig.EVENT_POWER_ON)


func _on_bumped() -> void:
	if _clock - _last_bump_time < config.bump_cooldown_seconds:
		return
	_last_bump_time = _clock
	_play(SoundConfig.EVENT_BUMP)


func _on_mess_picked_up(_mess_type: MessType, combo_count: int) -> void:
	_play(SoundConfig.EVENT_SLURP, config.get_slurp_pitch(combo_count))


func _on_power_up(_power_up: PowerUpConfig) -> void:
	_play(SoundConfig.EVENT_POWER_UP)


func _on_door_opened(_colour_index: int, _cells: Array[Vector2i]) -> void:
	_play(SoundConfig.EVENT_DOOR_OPEN)


func _on_sock_tangled(_cell: Vector2i) -> void:
	_play(SoundConfig.EVENT_SOCK_TANGLE)


func _on_spill_slid(_cell: Vector2i) -> void:
	_play(SoundConfig.EVENT_SPILL_SLIDE)


## Only the dog naps, so a wake-up is its yip.
func _on_pet_woke_up(_pet: Pet) -> void:
	_play(SoundConfig.EVENT_DOG_YIP)


func _on_level_won(_result: LevelResult) -> void:
	_play(SoundConfig.EVENT_LEVEL_CLEAR)


## Plays `event` at `pitch_scale` on a free voice (or the oldest one when all are busy).
func _play(event: StringName, pitch_scale: float = 1.0) -> void:
	var stream: AudioStream = config.streams.get(event)
	var muted: bool = not is_sound_on()
	sound_triggered.emit(event, pitch_scale, muted)
	if stream == null or muted:
		return
	var voice: AudioStreamPlayer = _voices[_next_voice]
	for candidate: AudioStreamPlayer in _voices:
		if not candidate.playing:
			voice = candidate
			break
	_next_voice = (_voices.find(voice) + 1) % _voices.size()
	voice.stream = stream
	voice.volume_db = config.volumes_db.get(event, 0.0)
	voice.pitch_scale = pitch_scale
	voice.play()
