extends Node
## Test-only capture helper for story 007 (placeholder sound set). Fully automatic; drives the real
## GameFlow and logs every sound the AudioRouter decides on (event, pitch_scale, muted):
##   1. fresh profile -> level select with the sound button ON,
##   2. tap the button OFF (held on screen), relaunch from the same save file -> still OFF,
##   3. a level played while muted -> every sound is muted and no player is started,
##   4. tap the button ON, relaunch -> still ON,
##   5. a level with sound: power-on, a combo of 5 pickups (slurp pitch strictly rises from the
##      base), the combo times out and the next slurp is back at the base pitch, the bot drives
##      into a wall (bump; a second bump inside the cooldown is dropped), a power-up pickup, docking,
##      and a win (level clear). Arrivals are staged by emitting `Vacuum.cell_entered` for a tile,
##      which goes through the level's real pickup / dock handlers,
##   6. old and odd saves: a save without "sound_on" or with a non-bool one still loads (sound on,
##      rest of the save kept).
## It saves to its own file (`save_path`, deleted at start), never the player's real save.
## Frame numbers are process frames (Engine.get_process_frames; get_frames_drawn is 0 headless).
## Run: godot --path . --write-movie <out>.png --fixed-fps 60 --quit-after 3000 res://tests/capture/story_007_autopilot.tscn
## Headless: godot --headless --path . --fixed-fps 60 res://tests/capture/story_007_autopilot.tscn

const FLOW_SCENE: PackedScene = preload("res://src/gameplay/level/game_flow.tscn")
const CATALOG: PartsCatalog = preload("res://src/config/parts_catalog.tres")
const SLURPS_IN_COMBO: int = 5

## The capture's own save file; deleted when the helper starts.
@export var save_path: String = "user://story_007_capture_profile.json"
## Frames to linger on each screen so a recording shows it (at least 60).
@export var hold_frames: int = 90
## Most frames any wait may take before the check fails.
@export var wait_cap_frames: int = 600

var _flow: GameFlow
var _router: AudioRouter
var _failures: PackedStringArray = PackedStringArray()
## Every sound decision: {event, pitch, muted}.
var _sounds: Array[Dictionary] = []


func _init() -> void:
	for path: String in [save_path, save_path + FileSaveStore.TEMP_SUFFIX]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _ready() -> void:
	_run()


func _run() -> void:
	# 1. Fresh profile: the sound button shows ON.
	_launch()
	await _frames(1)
	var button: SoundToggle = _flow.level_select.sound_button
	_check(_flow.level_select.visible and button.visible and button.sound_on and _router.is_sound_on(), "fresh profile: sound button ON")
	_check(button.size.x >= 96.0 and button.size.y >= 96.0, "sound button is at least 96 px (%s)" % button.size)
	_log("level_select sound button ON size=%s sound_on=%s" % [button.size, _flow.sound_on])
	await _frames(hold_frames)

	# 2. Tap it OFF; it is saved and survives a relaunch.
	button.pressed.emit()
	await _frames(1)
	_check(not button.sound_on and not _flow.sound_on and not _router.is_sound_on(), "tap: sound OFF (button, profile, bus)")
	_check(_saved_sound_on() == false, "tap OFF is written to the save file")
	_log("tapped sound button -> OFF; saved sound_on=%s" % _saved_sound_on())
	await _frames(hold_frames)
	_launch()
	await _frames(1)
	_check(not _flow.level_select.sound_button.sound_on and not _router.is_sound_on(), "relaunch: sound still OFF")
	_log("relaunched: button on=%s bus muted=%s" % [_flow.level_select.sound_button.sound_on, not _router.is_sound_on()])
	await _frames(hold_frames)

	# 3. A level while muted: sounds are decided but nothing is played.
	var first: int = _sounds.size()
	_flow.level_select.level_chosen.emit(_flow.levels[0])
	await _frames(2)
	var level: Level = _flow.current_level
	var cells: Array[Vector2i] = _combo_cells(level)
	for i: int in 2:
		level.vacuum.cell_entered.emit(cells[i])
	level.vacuum.bumped.emit()
	var muted_events: Array[Dictionary] = _sounds.slice(first)
	_check(muted_events.size() >= 4 and muted_events.all(func(s: Dictionary) -> bool: return s["muted"]),
			"muted: power_on, 2 slurps and a bump are all muted (%d sounds)" % muted_events.size())
	_check(_playing_count() == 0, "muted: no player is playing")
	await _frames(hold_frames / 2)
	_flow.show_level_select()
	await _frames(1)

	# 4. Tap it back ON; it is saved and survives a relaunch.
	_flow.level_select.sound_button.pressed.emit()
	await _frames(1)
	_check(_flow.level_select.sound_button.sound_on and _flow.sound_on and _router.is_sound_on(), "tap: sound ON (button, profile, bus)")
	_check(_saved_sound_on() == true, "tap ON is written to the save file")
	_log("tapped sound button -> ON; saved sound_on=%s" % _saved_sound_on())
	await _frames(hold_frames / 2)
	_launch()
	await _frames(1)
	_check(_flow.level_select.sound_button.sound_on and _router.is_sound_on(), "relaunch: sound still ON")
	await _frames(hold_frames / 2)

	# 5. A level with sound.
	first = _sounds.size()
	_flow.level_select.level_chosen.emit(_flow.levels[0])
	await _frames(2)
	level = _flow.current_level
	_check(_count_since(first, &"power_on", false) == 1, "level start plays power_on once")
	await _frames(hold_frames / 2)

	# 5a. Five pickups in a row: the slurp climbs from the base pitch.
	cells = _combo_cells(level)
	first = _sounds.size()
	for i: int in SLURPS_IN_COMBO:
		level.vacuum.cell_entered.emit(cells[i])
		if i == 0:
			_check(_playing_count() > 0, "a slurp is playing right after the first pickup")
		await _frames(6)
	var pitches: Array[float] = _slurp_pitches_since(first)
	var rising: bool = pitches.size() == SLURPS_IN_COMBO and is_equal_approx(pitches[0], 1.0)
	for i: int in range(1, pitches.size()):
		rising = rising and pitches[i] > pitches[i - 1]
	_check(rising, "slurp pitch starts at 1.0 and strictly rises over %d pickups: %s" % [SLURPS_IN_COMBO, pitches])
	var config: SoundConfig = _router.config
	_check(is_equal_approx(config.get_slurp_pitch(1000), 1.0 + config.slurp_pitch_step * float(config.slurp_max_steps)),
			"slurp pitch is capped at %d steps" % config.slurp_max_steps)

	# 5b. The combo times out; the next slurp is back at the base pitch.
	_check(await _wait_until(func() -> bool: return level.mess_spawner.combo.count == 0), "combo resets after its window")
	first = _sounds.size()
	level.vacuum.cell_entered.emit(cells[SLURPS_IN_COMBO])
	pitches = _slurp_pitches_since(first)
	_check(pitches.size() == 1 and is_equal_approx(pitches[0], 1.0), "slurp after the combo reset is back at the base pitch: %s" % [pitches])
	await _frames(hold_frames / 2)

	# 5c. The bot drives into a wall for real; a second bump inside the cooldown is dropped.
	first = _sounds.size()
	level.vacuum.request_heading(Vector2i.RIGHT)
	var bumped: bool = await _wait_until(func() -> bool: return _count_since(first, &"bump", false) > 0)
	_check(bumped, "driving into a wall plays bump")
	level.vacuum.set_physics_process(false)
	var bumps: int = _count_since(first, &"bump", false)
	level.vacuum.bumped.emit()
	_check(_count_since(first, &"bump", false) == bumps, "a second bump inside the cooldown is dropped")
	await _frames(hold_frames / 2)

	# 5d. Power-up pickup.
	first = _sounds.size()
	var power_up_cells: Dictionary[Vector2i, PowerUpConfig] = level.level_data.get_power_up_cells()
	level.vacuum.cell_entered.emit(power_up_cells.keys()[0])
	_check(_count_since(first, &"power_up", false) == 1, "power-up pickup plays power_up once")
	await _frames(hold_frames / 2)

	# 5e. Docking.
	first = _sounds.size()
	level.vacuum.cell_entered.emit(level.dock.cell)
	_check(_count_since(first, &"dock", false) == 1, "reaching the dock plays dock once")
	await _frames(hold_frames / 2)

	# 5f. Win: every remaining piece of mess is picked up.
	first = _sounds.size()
	var plan: Dictionary[Vector2i, MessType] = level.level_data.build_mess_plan()
	for cell: Vector2i in plan:
		level.vacuum.cell_entered.emit(cell)
	_check(_count_since(first, &"level_clear", false) == 1, "winning plays level_clear once")
	_check(_flow.level_end.visible, "the end-of-level overlay is open")
	await _frames(hold_frames)

	# 6. Old and odd saves keep loading.
	_check_save_compat()

	_log("SUMMARY checks_failed=%d %s -> %s" % [_failures.size(), _failures, "OK" if _failures.is_empty() else "FAILED"])
	get_tree().quit(0 if _failures.is_empty() else 1)


## Mess tiles outside row 1 (the row the bot drives along), in layout order.
func _combo_cells(level: Level) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for cell: Vector2i in level.level_data.build_mess_plan():
		if cell.y != 1:
			cells.append(cell)
	return cells


## A save without `sound_on`, with a wrong-typed one and with a real one, in memory.
func _check_save_compat() -> void:
	var good: Dictionary = {"version": 1, "coins": 5, "unlocked": [], "look": {}, "best_stars": {"kitchen_01": 2}}
	for layer: StringName in PartsCatalog.LAYERS:
		good["look"][String(layer)] = String(CATALOG.get_default_look()[layer])
	var cases: Dictionary[String, Variant] = {"missing": null, "text": "yes", "number": 0, "null": null, "true": true, "false": false}
	var expected_on: Dictionary[String, bool] = {"missing": true, "text": true, "number": true, "null": true, "true": true, "false": false}
	for label: String in cases:
		var data: Dictionary = good.duplicate(true)
		if label != "missing":
			data["sound_on"] = cases[label]
		var store: MemorySaveStore = MemorySaveStore.new()
		store.write_text(JSON.stringify(data))
		var profile: PlayerProfile = SaveService.new(store, CATALOG).load_profile()
		var kept: bool = profile.coins == 5 and profile.best_stars.get(&"kitchen_01", 0) == 2
		_check(kept and profile.sound_on == expected_on[label], "save with sound_on %s: sound_on=%s, rest of the save kept" % [label, profile.sound_on])
	_log("save compat: missing / text / number / null -> on, true -> on, false -> off; coins and stars kept")


## (Re)starts the game: frees any running GameFlow and builds a new one on the capture save file.
func _launch() -> void:
	if _flow != null:
		remove_child(_flow)
		_flow.queue_free()
	_flow = FLOW_SCENE.instantiate() as GameFlow
	_flow.save_path = save_path
	add_child(_flow)
	_router = _flow.audio_router
	_router.sound_triggered.connect(_on_sound)


func _on_sound(event: StringName, pitch_scale: float, muted: bool) -> void:
	_sounds.append({"event": event, "pitch": pitch_scale, "muted": muted})
	_log("SOUND event=%s pitch_scale=%.3f muted=%s" % [event, pitch_scale, muted])


func _count_since(first: int, event: StringName, muted: bool) -> int:
	var count: int = 0
	for sound: Dictionary in _sounds.slice(first):
		if sound["event"] == event and sound["muted"] == muted:
			count += 1
	return count


func _slurp_pitches_since(first: int) -> Array[float]:
	var pitches: Array[float] = []
	for sound: Dictionary in _sounds.slice(first):
		if sound["event"] == SoundConfig.EVENT_SLURP and not sound["muted"]:
			pitches.append(sound["pitch"])
	return pitches


func _playing_count() -> int:
	var count: int = 0
	for child: Node in _router.get_children():
		if child is AudioStreamPlayer and (child as AudioStreamPlayer).playing:
			count += 1
	return count


## The "sound_on" value in the capture's save file, or null when absent.
func _saved_sound_on() -> Variant:
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(save_path)) != OK or not json.data is Dictionary:
		return null
	return (json.data as Dictionary).get("sound_on")


func _wait_until(condition: Callable) -> bool:
	for i: int in wait_cap_frames:
		if condition.call():
			return true
		await get_tree().process_frame
	return condition.call()


func _check(condition: bool, label: String) -> void:
	if not condition:
		_failures.append(label)
	_log("CHECK %s: %s" % ["PASS" if condition else "FAIL", label])


func _frames(count: int) -> void:
	var target: int = Engine.get_process_frames() + count
	while Engine.get_process_frames() < target:
		await get_tree().process_frame


func _log(message: String) -> void:
	print("FRAME %d %s" % [Engine.get_process_frames(), message])
