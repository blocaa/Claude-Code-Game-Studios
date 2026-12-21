extends SceneTree
## Generates the lobby music: one original, seamlessly looping "bubblegum chiptune" track written as a
## 16-bit PCM mono .wav in assets/audio/music/. It is composed here from plain band-limited pulse and
## triangle tones plus noise hats (no samples, no known melody). C major, 120 BPM, 4/4, 16 bars
## (32 s). The lead is a bright 25% pulse, the bass a triangle (root, octave, fifth, octave), a short
## square chord pluck sits on the off-beats of beats 2 and 4, and quiet noise hats tick on every eighth.
## Looping: the track is exactly 16 bars long, every note (and hat) fades to zero inside its own
## slot and nothing rings past the end, so the last sample (silence) flows straight into the first
## (silence) and the rhythm stays on the beat. The last bar sits on G and the first on C, so the
## chords also resolve across the loop point. Re-run it after changing the music, then re-import so
## Godot picks up the file (the WAV's forward loop over the whole clip is set in its .import file):
##   godot --headless --path . -s res://tools/make_music.gd
##   godot --headless --path . --import
## Implements: design/game-brief.md "Art & audio direction"; story-020-lobby-music.

enum Wave { PULSE, TRIANGLE }

const MIX_RATE: int = 22050
const OUT_PATH: String = "res://assets/audio/music/lobby_loop.wav"
const BPM: float = 120.0
const SLOTS_PER_BAR: int = 8
## Peak level written to the file (1.0 = full scale): 0.5 is about -6 dBFS, since it sits under the sound effects.
const PEAK: float = 0.5
## Silence at the end of every note, in seconds, so notes do not run into each other.
const NOTE_GAP: float = 0.02
## Attack ramp at the start of every tone, in seconds (avoids clicks).
const ATTACK_SECONDS: float = 0.006
## Release ramp at the end of every tone, in seconds (it reaches zero exactly at the note's end).
const RELEASE_SECONDS: float = 0.045

const LEAD_DUTY: float = 0.25
const LEAD_HARMONICS: int = 6
const LEAD_AMPLITUDE: float = 0.30
const LEAD_DECAY: float = 1.1
const BASS_AMPLITUDE: float = 0.40
const BASS_DECAY: float = 0.9
const PLUCK_AMPLITUDE: float = 0.075
const PLUCK_DECAY: float = 12.0
const PLUCK_SECONDS: float = 0.16
const PLUCK_HARMONICS: int = 5
const HAT_AMPLITUDE: float = 0.045
const HAT_SECONDS: float = 0.04
const HAT_SEED: int = 20261122

const NOTE_OFFSETS: Dictionary[String, int] = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}

## One chord per bar: C Am F G | C Em F G | F G Em Am | F G C G (the last G leads back to the first C).
const CHORDS: Array[String] = ["C", "Am", "F", "G", "C", "Em", "F", "G", "F", "G", "Em", "Am", "F", "G", "C", "G"]
## Bass notes per chord: root, octave, fifth.
const BASS: Dictionary[String, Array] = {
	"C": ["C3", "C4", "G3"],
	"Am": ["A2", "A3", "E3"],
	"F": ["F2", "F3", "C3"],
	"G": ["G2", "G3", "D3"],
	"Em": ["E3", "E4", "B3"],
}
## Chord pluck notes per chord.
const PLUCK: Dictionary[String, Array] = {
	"C": ["C4", "E4", "G4"],
	"Am": ["A3", "C4", "E4"],
	"F": ["A3", "C4", "F4"],
	"G": ["B3", "D4", "G4"],
	"Em": ["B3", "E4", "G4"],
}
## The lead melody, one string per bar of eight eighth-note slots: a note name starts a note,
## "-" holds it, "." is a rest.
const MELODY: Array[String] = [
	"E5 - G5 - E5 G5 C6 -",
	"A5 - G5 - E5 C5 E5 -",
	"F5 A5 C6 - A5 - F5 -",
	"G5 - D5 G5 B5 - D6 -",
	"E5 - G5 - E5 G5 C6 -",
	"B5 - G5 E5 - G5 B5 -",
	"A5 - C6 - A5 - F5 A5",
	"G5 - B5 - G5 - - .",
	"C6 - C6 A5 - F5 A5 -",
	"D6 - D6 B5 - G5 B5 -",
	"E6 - D6 C6 - B5 G5 -",
	"A5 - C6 - E6 - C6 A5",
	"A5 - F5 - A5 C6 A5 -",
	"B5 - G5 - B5 D6 B5 -",
	"C6 - E6 - D6 - C6 G5",
	"B5 - A5 G5 - . D5 .",
]

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init() -> void:
	_rng.seed = HAT_SEED
	var slot_seconds: float = 60.0 / BPM / 2.0
	var total_slots: int = CHORDS.size() * SLOTS_PER_BAR
	var buf: PackedFloat32Array = PackedFloat32Array()
	buf.resize(roundi(float(total_slots) * slot_seconds * float(MIX_RATE)))
	if MELODY.size() != CHORDS.size():
		push_error("MELODY and CHORDS must have one entry per bar")
		quit(1)
		return
	_add_lead(buf, slot_seconds, total_slots)
	for bar: int in CHORDS.size():
		var bar_start: float = float(bar * SLOTS_PER_BAR) * slot_seconds
		_add_bass_and_pluck(buf, bar_start, slot_seconds, CHORDS[bar])
	for slot: int in total_slots:
		var accent: float = 1.0 if slot % 2 == 1 else 0.55
		_add_hat(buf, float(slot) * slot_seconds, HAT_AMPLITUDE * accent)
	DirAccess.make_dir_recursive_absolute(OUT_PATH.get_base_dir())
	_write(buf)
	quit()


## Mixes the whole lead line, reading `MELODY` slot by slot.
func _add_lead(buf: PackedFloat32Array, slot_seconds: float, total_slots: int) -> void:
	var held_note: String = ""
	var held_start: int = 0
	var slot: int = 0
	for bar_text: String in MELODY:
		var tokens: PackedStringArray = bar_text.split(" ", false)
		if tokens.size() != SLOTS_PER_BAR:
			push_error("Melody bar needs %d slots: %s" % [SLOTS_PER_BAR, bar_text])
			quit(1)
			return
		for token: String in tokens:
			if token != "-":
				_end_lead_note(buf, held_note, held_start, slot, slot_seconds)
				held_note = "" if token == "." else token
				held_start = slot
			slot += 1
	_end_lead_note(buf, held_note, held_start, total_slots, slot_seconds)


## Plays the held lead note `note` from slot `start_slot` up to (not including) `end_slot`; "" is a rest.
func _end_lead_note(buf: PackedFloat32Array, note: String, start_slot: int, end_slot: int, slot_seconds: float) -> void:
	if note.is_empty():
		return
	var duration: float = float(end_slot - start_slot) * slot_seconds - NOTE_GAP
	_add_tone(buf, float(start_slot) * slot_seconds, Wave.PULSE, _hz(note), duration,
			LEAD_AMPLITUDE, LEAD_DECAY, LEAD_DUTY, LEAD_HARMONICS)


## Mixes one bar of bass (a quarter note per beat: root, octave, fifth, octave) and the two chord plucks.
func _add_bass_and_pluck(buf: PackedFloat32Array, bar_start: float, slot_seconds: float, chord: String) -> void:
	var bass: Array = BASS[chord]
	var order: Array[int] = [0, 1, 2, 1]
	for beat: int in order.size():
		_add_tone(buf, bar_start + float(beat * 2) * slot_seconds, Wave.TRIANGLE, _hz(bass[order[beat]]),
				2.0 * slot_seconds - NOTE_GAP, BASS_AMPLITUDE, BASS_DECAY, 0.5, 0)
	for slot: int in [3, 7]:
		for note: String in PLUCK[chord]:
			_add_tone(buf, bar_start + float(slot) * slot_seconds, Wave.PULSE, _hz(note), PLUCK_SECONDS,
					PLUCK_AMPLITUDE, PLUCK_DECAY, 0.5, PLUCK_HARMONICS)


## Mixes one tone into `buf` from `start_seconds`, lasting `duration`. The level ramps up over
## ATTACK_SECONDS, decays as exp(-`decay_rate` * t) and ramps down to exactly zero at the end.
## `harmonics` and `duty` shape the pulse wave (band-limited, so it does not alias).
func _add_tone(buf: PackedFloat32Array, start_seconds: float, wave: Wave, hz: float, duration: float,
		amplitude: float, decay_rate: float, duty: float, harmonics: int) -> void:
	var first: int = roundi(start_seconds * float(MIX_RATE))
	var count: int = mini(roundi(duration * float(MIX_RATE)), buf.size() - first)
	var release: float = minf(RELEASE_SECONDS, duration * 0.5)
	var gains: PackedFloat32Array = PackedFloat32Array()
	for k: int in range(1, harmonics + 1):
		gains.append(sin(PI * float(k) * duty) / float(k))
	for i: int in count:
		var seconds: float = float(i) / float(MIX_RATE)
		var envelope: float = minf(seconds / ATTACK_SECONDS, 1.0) * exp(-decay_rate * seconds) \
				* clampf((duration - seconds) / release, 0.0, 1.0)
		var phase: float = hz * seconds
		var sample: float
		if wave == Wave.TRIANGLE:
			sample = 4.0 * absf(fposmod(phase, 1.0) - 0.5) - 1.0
		else:
			sample = 0.0
			for k: int in gains.size():
				sample += gains[k] * cos(TAU * float(k + 1) * (phase - duty * 0.5))
			sample *= 4.0 / PI
		buf[first + i] += sample * amplitude * envelope


## Mixes one short high-passed noise tick (a closed hi-hat) into `buf`.
func _add_hat(buf: PackedFloat32Array, start_seconds: float, amplitude: float) -> void:
	var first: int = roundi(start_seconds * float(MIX_RATE))
	var count: int = mini(roundi(HAT_SECONDS * float(MIX_RATE)), buf.size() - first)
	var previous: float = 0.0
	for i: int in count:
		var progress: float = float(i) / float(count)
		var noise: float = _rng.randf_range(-1.0, 1.0)
		var envelope: float = minf(float(i) / (0.001 * float(MIX_RATE)), 1.0) * pow(1.0 - progress, 3.0)
		buf[first + i] += (noise - previous) * 0.5 * amplitude * envelope
		previous = noise


## Frequency in Hz of a note name such as "C5" (a natural note letter and an octave; A4 = 440).
func _hz(note: String) -> float:
	var midi: int = 12 * (int(note.substr(1)) + 1) + NOTE_OFFSETS[note[0]]
	return 440.0 * pow(2.0, float(midi - 69) / 12.0)


## Scales `buf` to PEAK, writes it as a 16-bit mono WAV and prints the loop-seam numbers.
func _write(buf: PackedFloat32Array) -> void:
	var loudest: float = 0.0
	for sample: float in buf:
		loudest = maxf(loudest, absf(sample))
	var scale: float = PEAK / loudest
	var data: PackedByteArray = PackedByteArray()
	data.resize(buf.size() * 2)
	var max_jump: int = 0
	var previous: int = 0
	var first: int = 0
	var last: int = 0
	for i: int in buf.size():
		var value: int = roundi(clampf(buf[i] * scale, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, value)
		if i == 0:
			first = value
		else:
			max_jump = maxi(max_jump, absi(value - previous))
		previous = value
		last = value
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	var error: Error = wav.save_to_wav(OUT_PATH)
	print("%s -> %s (%d samples, %.2f s, peak %.1f dBFS)" % [OUT_PATH, error_string(error), buf.size(),
			float(buf.size()) / float(MIX_RATE), linear_to_db(PEAK)])
	print("loop seam: first sample %d, last sample %d, largest sample-to-sample jump %d (of 32767)" % [first, last, max_jump])
