class_name AudioRouter
extends Node
## Plays the game's sound effects in response to gameplay signals; gameplay code never calls it.
## `watch` connects it to a `GameFlow`: the flow's `level_started` plays the power-on sound and
## hooks the new level's signals (wall bump, mess pickup, power-up pickup, docking, a door opening, a sock tangle, a spill slide, a pet waking from a nap, level won).
## Which stream, volume, slurp pitch step and bump cooldown all come from the `SoundConfig`.
## Sound on/off is one global switch: the Master audio bus is muted, and while it is muted no
## player is started, so ALL game audio is silent, not just these effects.
## The lobby music is one looping track on its own player. It plays while the level select (room cards
## or a room's levels) or the Garage shows, and moving between those screens does not restart it. A
## level start fades it out; the level select showing again fades it back in; sound off stops it. Its
## volume and fade times come from the `SoundConfig`. In the web build the browser keeps audio locked
## until the first tap, so the first tap restarts the track with a fresh fade-in.
## When the app goes to the background on a phone (`NOTIFICATION_APPLICATION_PAUSED`, or losing focus
## there) the music and every effect are paused where they are, and they carry on from the same spot
## when the app returns. That pause is separate from the sound on/off switch (the muted bus), so a
## sound that was off stays off and one that was on comes back on.
## Implements: design/game-brief.md MVP feature 7; story-007-placeholder-sound-set, story-016-doors-and-switches, story-017-socks-and-spills, story-018-living-room, story-020-lobby-music, story-021-android-release.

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
## The one player of the lobby music (created in `_ready`).
var _music_player: AudioStreamPlayer
var _music_tween: Tween
## True while the level select or the Garage is showing (the screens the lobby music belongs to).
var _lobby_showing: bool = false
## Sum of `_process` deltas; the bump cooldown runs on it (deterministic when recording).
var _clock: float = 0.0
var _last_bump_time: float = -INF
## True while the app is in the background: the music and the effects are paused and nothing new starts.
var _suspended: bool = false
## True when the music should have been brought in line with the screen while suspended; done on return.
var _music_stale: bool = false


func _ready() -> void:
	for i: int in config.max_voices:
		var voice: AudioStreamPlayer = AudioStreamPlayer.new()
		voice.bus = MASTER_BUS
		add_child(voice)
		_voices.append(voice)
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = MASTER_BUS
	_music_player.stream = config.music_stream
	add_child(_music_player)
	# Browsers keep audio locked until the first tap; `_input` retries the music then (web only).
	set_process_input(OS.has_feature("web"))


func _process(delta: float) -> void:
	_clock += delta


## The app was sent to the background or brought back. Focus changes count only on a phone: on desktop
## and web, clicking another window must not silence the game.
func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			_set_suspended(true)
		NOTIFICATION_APPLICATION_RESUMED:
			_set_suspended(false)
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			if OS.has_feature("mobile"):
				_set_suspended(true)
		NOTIFICATION_APPLICATION_FOCUS_IN:
			if OS.has_feature("mobile"):
				_set_suspended(false)


## Starts listening to `flow`: every level it starts gets wired up.
func watch(flow: GameFlow) -> void:
	_flow = flow
	flow.level_started.connect(_on_level_started)
	flow.level_select_shown.connect(_set_lobby_showing.bind(true))
	flow.garage_shown.connect(_set_lobby_showing.bind(true))


## Turns all game audio on or off (mutes the Master bus). Off also stops the lobby music; on brings
## it back (with its fade-in) when a lobby screen is showing.
func set_sound_on(on: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index(MASTER_BUS), not on)
	_update_music()


## True unless sound was turned off.
func is_sound_on() -> bool:
	return not AudioServer.is_bus_mute(AudioServer.get_bus_index(MASTER_BUS))


## True while the app is in the background and the audio is paused.
func is_suspended() -> bool:
	return _suspended


## The first tap, click or key in the web build unlocks browser audio: the music then restarts from
## its beginning with a fresh fade-in (it may have "played" silently, and its fade-in run out, while
## the browser kept audio locked). Touch and mouse count on the RELEASE, because iOS Safari only
## unlocks Web Audio on touchend / click, not on touchstart / mousedown; a key counts on the press.
## Runs once.
func _input(event: InputEvent) -> void:
	var touched: bool = event is InputEventScreenTouch and not (event as InputEventScreenTouch).pressed
	var clicked: bool = event is InputEventMouseButton and not (event as InputEventMouseButton).pressed
	var typed: bool = event is InputEventKey and (event as InputEventKey).pressed
	if not (touched or clicked or typed):
		return
	set_process_input(false)
	if _music_player.playing:
		_music_player.stop()
		_update_music()


## Pauses (or continues) the music and every effect voice where they are. The sound switch is not
## touched. Anything that changed the music's plan meanwhile is applied on return.
func _set_suspended(suspended: bool) -> void:
	if _suspended == suspended:
		return
	_suspended = suspended
	_music_player.stream_paused = suspended
	for voice: AudioStreamPlayer in _voices:
		voice.stream_paused = suspended
	if not suspended and _music_stale:
		_update_music()


func _on_level_started(_level_data: LevelData) -> void:
	_set_lobby_showing(false)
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


func _set_lobby_showing(showing: bool) -> void:
	_lobby_showing = showing
	_update_music()


## Brings the music in line with the screen and the sound switch: it plays (fading in) while a lobby
## screen shows and sound is on, and fades out then stops otherwise (stops at once when sound is off).
## A track that already plays keeps its position, so moving between lobby screens never restarts it.
func _update_music() -> void:
	if _suspended:
		_music_stale = true
		return
	_music_stale = false
	if _music_tween != null:
		_music_tween.kill()
	if not is_sound_on():
		_music_player.stop()
		return
	if _lobby_showing and config.music_stream != null:
		if not _music_player.playing:
			_music_player.volume_linear = 0.0
			_music_player.play()
		_music_tween = create_tween()
		_music_tween.tween_property(_music_player, "volume_linear", db_to_linear(config.music_volume_db),
				config.music_fade_in_seconds)
	elif _music_player.playing:
		_music_tween = create_tween()
		_music_tween.tween_property(_music_player, "volume_linear", 0.0, config.music_fade_out_seconds)
		_music_tween.tween_callback(_music_player.stop)


## Plays `event` at `pitch_scale` on a free voice (or the oldest one when all are busy).
func _play(event: StringName, pitch_scale: float = 1.0) -> void:
	var stream: AudioStream = config.streams.get(event)
	var muted: bool = not is_sound_on()
	sound_triggered.emit(event, pitch_scale, muted)
	if stream == null or muted or _suspended:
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
