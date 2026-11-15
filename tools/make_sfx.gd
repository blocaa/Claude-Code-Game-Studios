extends SceneTree
## Generates the placeholder sound effects as 16-bit PCM mono .wav files in assets/audio/sfx/.
## Every sound is synthesised here from plain sine / square / triangle tones, short envelopes,
## chirps and arpeggios (no samples, no imitation of any real product's tones). Re-run it after
## changing a recipe, then re-import so Godot picks up the files:
##   godot --headless --path . -s res://tools/make_sfx.gd
##   godot --headless --path . --import
## Implements: design/game-brief.md MVP feature 7; story-007-placeholder-sound-set, story-018-living-room.

enum Wave { SINE, SQUARE, TRIANGLE }

const MIX_RATE: int = 22050
const OUT_DIR: String = "res://assets/audio/sfx/"
## Attack ramp at the start of every tone, in seconds (avoids clicks).
const ATTACK_SECONDS: float = 0.004
## Peak level written to the file (1.0 = full scale), leaving headroom for layered tones.
const PEAK: float = 0.85

# Note frequencies in Hz (equal temperament, A4 = 440).
const C5: float = 523.25
const E5: float = 659.25
const G5: float = 783.99
const C6: float = 1046.5
const E6: float = 1318.5


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	_write("power_on", _power_on())
	_write("bump", _bump())
	_write("slurp", _slurp())
	_write("power_up", _power_up())
	_write("dock", _dock())
	_write("door_open", _door_open())
	_write("sock_tangle", _sock_tangle())
	_write("spill_slide", _spill_slide())
	_write("dog_yip", _dog_yip())
	_write("level_clear", _level_clear())
	quit()


## Rising whirr, then two short beeps: the bot waking up.
func _power_on() -> PackedFloat32Array:
	var buf: PackedFloat32Array = PackedFloat32Array()
	_add(buf, 0.0, Wave.SINE, 180.0, 720.0, 0.30, 0.55, 0.6)
	_add(buf, 0.32, Wave.SQUARE, 880.0, 880.0, 0.07, 0.28, 1.0)
	_add(buf, 0.42, Wave.SQUARE, 1175.0, 1175.0, 0.11, 0.28, 1.5)
	return buf


## Low, short thud with a falling pitch.
func _bump() -> PackedFloat32Array:
	var buf: PackedFloat32Array = PackedFloat32Array()
	_add(buf, 0.0, Wave.SQUARE, 200.0, 70.0, 0.14, 0.4, 2.0)
	_add(buf, 0.0, Wave.TRIANGLE, 120.0, 50.0, 0.16, 0.6, 2.0)
	return buf


## Quick rising chirp; the router raises its pitch with the combo.
func _slurp() -> PackedFloat32Array:
	var buf: PackedFloat32Array = PackedFloat32Array()
	_add(buf, 0.0, Wave.SINE, 380.0, 760.0, 0.11, 0.6, 1.5)
	_add(buf, 0.0, Wave.TRIANGLE, 760.0, 1140.0, 0.11, 0.18, 1.5)
	return buf


## Fast bright arpeggio up to a held top note.
func _power_up() -> PackedFloat32Array:
	var buf: PackedFloat32Array = PackedFloat32Array()
	var notes: Array[float] = [C5, E5, G5, C6, E6]
	for i: int in notes.size():
		_add(buf, 0.06 * float(i), Wave.SQUARE, notes[i], notes[i], 0.09, 0.28, 1.5)
	_add(buf, 0.30, Wave.TRIANGLE, 1568.0, 1568.0, 0.25, 0.4, 1.5)
	return buf


## Rising glide that settles into two soft beeps: the bot clicking onto its charger.
func _dock() -> PackedFloat32Array:
	var buf: PackedFloat32Array = PackedFloat32Array()
	_add(buf, 0.0, Wave.TRIANGLE, 330.0, 660.0, 0.18, 0.55, 1.0)
	_add(buf, 0.20, Wave.SINE, 880.0, 880.0, 0.12, 0.5, 1.5)
	_add(buf, 0.32, Wave.SINE, 1175.0, 1175.0, 0.22, 0.5, 1.5)
	return buf


## Short wooden clack, then a bright rising chime: a door sliding open.
func _door_open() -> PackedFloat32Array:
	var buf: PackedFloat32Array = PackedFloat32Array()
	_add(buf, 0.0, Wave.SQUARE, 320.0, 140.0, 0.06, 0.35, 2.0)
	_add(buf, 0.04, Wave.SINE, 520.0, 1040.0, 0.16, 0.5, 1.2)
	_add(buf, 0.14, Wave.TRIANGLE, E6, E6, 0.16, 0.3, 1.5)
	_add(buf, 0.20, Wave.SINE, 1568.0, 1568.0, 0.22, 0.28, 1.5)
	return buf


## Soft thud, then a wobbling boing that settles: the bot caught in a sock.
func _sock_tangle() -> PackedFloat32Array:
	var buf: PackedFloat32Array = PackedFloat32Array()
	_add(buf, 0.0, Wave.TRIANGLE, 170.0, 70.0, 0.12, 0.6, 2.0)
	_add(buf, 0.05, Wave.SINE, 230.0, 460.0, 0.11, 0.5, 1.2)
	_add(buf, 0.16, Wave.SINE, 460.0, 210.0, 0.12, 0.42, 1.2)
	_add(buf, 0.28, Wave.SINE, 210.0, 380.0, 0.11, 0.32, 1.2)
	_add(buf, 0.39, Wave.SINE, 380.0, 190.0, 0.14, 0.24, 1.4)
	return buf


## A quick slippery whoop: the pitch dips, then swoops up.
func _spill_slide() -> PackedFloat32Array:
	var buf: PackedFloat32Array = PackedFloat32Array()
	_add(buf, 0.0, Wave.SINE, 900.0, 320.0, 0.13, 0.5, 0.8)
	_add(buf, 0.13, Wave.SINE, 320.0, 1150.0, 0.2, 0.5, 1.2)
	_add(buf, 0.13, Wave.TRIANGLE, 640.0, 2300.0, 0.2, 0.14, 1.5)
	return buf


## Two short, friendly rising yips: the dog waking from a nap (story-018).
func _dog_yip() -> PackedFloat32Array:
	var buf: PackedFloat32Array = PackedFloat32Array()
	_add(buf, 0.0, Wave.SINE, 620.0, 980.0, 0.075, 0.55, 1.2)
	_add(buf, 0.0, Wave.TRIANGLE, 1240.0, 1960.0, 0.075, 0.15, 1.5)
	_add(buf, 0.12, Wave.SINE, 780.0, 1250.0, 0.10, 0.55, 1.4)
	_add(buf, 0.12, Wave.TRIANGLE, 1560.0, 2500.0, 0.10, 0.14, 1.6)
	return buf


## Quick arpeggio then a held chord.
func _level_clear() -> PackedFloat32Array:
	var buf: PackedFloat32Array = PackedFloat32Array()
	var notes: Array[float] = [C5, E5, G5, C6]
	for i: int in notes.size():
		_add(buf, 0.10 * float(i), Wave.SQUARE, notes[i], notes[i], 0.14, 0.26, 1.5)
	for note: float in notes:
		_add(buf, 0.45, Wave.TRIANGLE, note, note, 0.75, 0.22, 1.2)
	_add(buf, 0.45, Wave.SINE, 2093.0, 2093.0, 0.5, 0.1, 1.5)
	return buf


## Mixes one tone into `buf` starting `start_seconds` in. The pitch glides linearly from `from_hz`
## to `to_hz`; the level falls as (1 - progress)^`decay_power` after a short attack.
func _add(buf: PackedFloat32Array, start_seconds: float, wave: Wave, from_hz: float, to_hz: float,
		duration: float, amplitude: float, decay_power: float) -> void:
	var first: int = roundi(start_seconds * float(MIX_RATE))
	var count: int = roundi(duration * float(MIX_RATE))
	if buf.size() < first + count:
		buf.resize(first + count)
	var phase: float = 0.0
	for i: int in count:
		var progress: float = float(i) / float(count)
		var seconds: float = float(i) / float(MIX_RATE)
		var envelope: float = minf(seconds / ATTACK_SECONDS, 1.0) * pow(1.0 - progress, decay_power)
		buf[first + i] += _oscillate(wave, phase) * amplitude * envelope
		phase += lerpf(from_hz, to_hz, progress) / float(MIX_RATE)


## One sample of `wave` at `phase` (in cycles; only the fraction matters).
func _oscillate(wave: Wave, phase: float) -> float:
	var fraction: float = fposmod(phase, 1.0)
	match wave:
		Wave.SQUARE:
			return 1.0 if fraction < 0.5 else -1.0
		Wave.TRIANGLE:
			return 4.0 * absf(fraction - 0.5) - 1.0
		_:
			return sin(TAU * fraction)


func _write(sound_name: String, buf: PackedFloat32Array) -> void:
	var data: PackedByteArray = PackedByteArray()
	data.resize(buf.size() * 2)
	for i: int in buf.size():
		data.encode_s16(i * 2, roundi(clampf(buf[i], -1.0, 1.0) * PEAK * 32767.0))
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	var path: String = OUT_DIR + sound_name + ".wav"
	var error: Error = wav.save_to_wav(path)
	print("%s -> %s (%d samples, %.2f s)" % [path, error_string(error), buf.size(), float(buf.size()) / float(MIX_RATE)])
