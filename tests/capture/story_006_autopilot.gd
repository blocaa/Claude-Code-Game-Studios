extends Node
## Test-only capture helper for story 006 (Garage paint and local save). Fully automatic; drives
## the real GameFlow and Garage the way taps would, and holds each screen so a recording shows it:
##   1. a fresh profile -> the level select with the Garage button,
##   2. the Garage with the default look (after granting starting coins, capture-only),
##   3. an owned body swatch picked, 4. a locked swatch bought, 5. an unaffordable one refused,
##   6. a body pattern bought and worn (and a second unaffordable one refused at 0 coins),
##   7. back to the level select, kitchen_01 running with the bot wearing the look, then the
##      new-stars coin rule through GameFlow's real end-of-level path (results injected),
##   8. a "relaunch": a brand-new GameFlow loads the same file; coins, unlocks, look and best stars
##      must match, and the Garage shows the restored look,
##   9. a corrupt file and a missing file -> a fresh default profile, no crash; plus bad saves
##      planted in a MemorySaveStore (wrong types, negative coins, unknown ids, ...).
## It saves to its own file (`save_path`, deleted at start), never the player's real save.
## Frame numbers are process frames (Engine.get_process_frames; get_frames_drawn is 0 headless).
## Run: godot --path . --write-movie <out>.png --fixed-fps 60 --quit-after 4000 res://tests/capture/story_006_autopilot.tscn

const FLOW_SCENE: PackedScene = preload("res://src/gameplay/level/game_flow.tscn")
const CATALOG: PartsCatalog = preload("res://src/config/parts_catalog.tres")

## The capture's own save file; deleted when the helper starts.
@export var save_path: String = "user://story_006_capture_profile.json"
## Frames to linger on each screen so a recording shows it (at least 60).
@export var hold_frames: int = 90
## Coins granted to the fresh profile so the shop can be shown (capture-only).
@export var starting_coins: int = 50
## Frames kitchen_01 runs with the bot wearing the look (~2 s at 60 fps).
@export var level_frames: int = 120

var _flow: GameFlow
var _failures: PackedStringArray = PackedStringArray()


func _init() -> void:
	for path: String in [save_path, save_path + FileSaveStore.TEMP_SUFFIX]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _ready() -> void:
	_launch()
	_run()


func _run() -> void:
	await _frames(1)
	# 1. Fresh profile, level select with the Garage button.
	var profile: PlayerProfile = _flow.save_service.profile
	_check(profile.coins == 0 and profile.unlocked.is_empty() and profile.best_stars.is_empty()
			and profile.look == CATALOG.get_default_look(), "fresh profile is the default")
	_check(_flow.level_select.visible and _flow.level_select.garage_button.visible, "level select shows the Garage button")
	_log("level_select fresh profile coins=%d look=%s" % [profile.coins, profile.look])
	await _frames(hold_frames)

	# 2. Starting coins (capture-only), then open the Garage as a tap would.
	_flow.save_service.add_coins(starting_coins)
	_log("capture-only: granted %d starting coins -> coins=%d" % [starting_coins, profile.coins])
	_flow.level_select.garage_button.pressed.emit()
	await _frames(1)
	_check(_flow.garage.visible, "Garage opened")
	_log("garage open (default look) look=%s" % [profile.look])
	await _frames(hold_frames)

	# 3. An owned (free) body swatch.
	_tap(&"body_cherry")
	_check(profile.look[PartsCatalog.LAYER_BODY] == &"body_cherry" and profile.coins == starting_coins,
			"free swatch applied, coins unchanged")
	_log("picked free body_cherry -> look body=%s coins=%d" % [profile.look[PartsCatalog.LAYER_BODY], profile.coins])
	await _frames(hold_frames)

	# 4. Buy a locked swatch.
	var grape: PartOption = CATALOG.find(PartsCatalog.LAYER_BODY, &"body_grape")
	var before: int = profile.coins
	_tap(&"body_grape")
	_check(profile.coins == before - grape.price and profile.unlocked.has(&"body_grape")
			and profile.look[PartsCatalog.LAYER_BODY] == &"body_grape", "locked swatch bought and applied")
	_log("bought body_grape price=%d coins %d -> %d unlocked=%s" % [grape.price, before, profile.coins, profile.unlocked.keys()])
	await _frames(hold_frames)

	# 5. Something the coins do not cover.
	var midnight: PartOption = CATALOG.find(PartsCatalog.LAYER_BODY, &"body_midnight")
	before = profile.coins
	_tap(&"body_midnight")
	_check(profile.coins == before and not profile.unlocked.has(&"body_midnight")
			and profile.look[PartsCatalog.LAYER_BODY] == &"body_grape", "unaffordable swatch refused")
	_check(not _flow.save_service.try_buy(&"body_midnight", 1000000) and profile.coins == before, "huge price refused")
	_log("refused body_midnight price=%d coins stay %d (never below 0)" % [midnight.price, profile.coins])
	await _frames(hold_frames)

	# 6. A body pattern: open the pattern tab, buy stars, then try checker with what is left.
	_flow.garage.show_layer(PartsCatalog.LAYER_PATTERN)
	await _frames(hold_frames / 2)
	var stars: PartOption = CATALOG.find(PartsCatalog.LAYER_PATTERN, &"pattern_stars")
	before = profile.coins
	_tap(&"pattern_stars")
	_check(profile.look[PartsCatalog.LAYER_PATTERN] == &"pattern_stars" and profile.coins == before - stars.price,
			"pattern bought and applied")
	_log("bought pattern_stars price=%d coins %d -> %d" % [stars.price, before, profile.coins])
	_tap(&"pattern_checker")
	_check(profile.coins >= 0 and profile.look[PartsCatalog.LAYER_PATTERN] == &"pattern_stars", "checker refused, coins >= 0")
	_log("refused pattern_checker at coins=%d" % profile.coins)
	await _frames(hold_frames)

	# 7. Back to the level select, then kitchen_01 with the look on.
	_flow.garage.back_button.pressed.emit()
	await _frames(1)
	_check(_flow.level_select.visible and not _flow.garage.visible, "Back returns to the level select")
	_log("back on level select; Garage button shows the bot")
	await _frames(hold_frames)
	_flow.level_select.level_chosen.emit(_flow.levels[0])
	await _frames(2)
	var vacuum: Vacuum = _flow.current_level.vacuum
	vacuum.request_heading(Vector2i.RIGHT)
	var expected: VacuumLook = VacuumLook.from_layers(profile.look, CATALOG)
	_check(vacuum.look.body_color == expected.body_color and vacuum.look.pattern_kind == expected.pattern_kind,
			"bot in the level wears the saved look")
	_log("kitchen_01 running; vacuum look body=%s pattern_kind=%d tone=%s" % [
		vacuum.look.body_color, vacuum.look.pattern_kind, vacuum.look.tone_color])
	await _frames(level_frames)
	_log("kitchen_01 after %d frames: bot moving=%s tile=%s" % [level_frames, vacuum.is_moving(), vacuum.get_tile_position()])
	await _check_coin_rule()
	_flow.level_end.select_pressed.emit()
	await _frames(hold_frames)

	# 8. Relaunch from the same file.
	var saved: Dictionary = _snapshot(profile)
	_log("saved snapshot %s" % saved)
	_launch()
	await _frames(1)
	var restored: Dictionary = _snapshot(_flow.save_service.profile)
	_log("relaunched snapshot %s" % restored)
	_check(restored == saved, "relaunch restores coins, unlocks, look and best stars")
	await _frames(hold_frames)
	_flow.level_select.garage_button.pressed.emit()
	await _frames(1)
	_log("garage after relaunch shows the restored look")
	await _frames(hold_frames)

	# 9. Corrupt and missing files, then bad saves in memory.
	var file: FileAccess = FileAccess.open(save_path, FileAccess.WRITE)
	file.store_string("}{ not a save, just garbage ~~~")
	file.close()
	_log("corrupt case: overwrote the save with garbage, relaunching")
	_launch()
	await _frames(1)
	_check(_snapshot(_flow.save_service.profile) == _snapshot(PlayerProfile.create_default(CATALOG)),
			"corrupt file gives a fresh default profile")
	_log("corrupt case -> fresh profile coins=%d unlocked=%d best_stars=%s" % [
		_flow.save_service.profile.coins, _flow.save_service.profile.unlocked.size(), _flow.save_service.profile.best_stars])
	await _frames(hold_frames)
	DirAccess.remove_absolute(save_path)
	_launch()
	await _frames(1)
	_check(_snapshot(_flow.save_service.profile) == _snapshot(PlayerProfile.create_default(CATALOG)),
			"missing file gives a fresh default profile")
	_log("missing-file case -> fresh profile coins=%d" % _flow.save_service.profile.coins)
	_check_bad_saves()
	await _frames(hold_frames)

	_log("SUMMARY checks_failed=%d %s -> %s" % [_failures.size(), _failures, "OK" if _failures.is_empty() else "FAILED"])
	get_tree().quit(0 if _failures.is_empty() else 1)


## Coins for new stars only, through GameFlow's real end-of-level path (results are injected).
func _check_coin_rule() -> void:
	var level_id: StringName = _flow.levels[0].id
	var per_star: int = _flow.levels[0].coins_per_star
	for case: Array in [[true, 2, 2 * per_star], [true, 2, 0], [true, 3, per_star], [true, 1, 0]]:
		var before: int = _flow.coins
		var result: LevelResult = _fake_result(level_id, case[0], case[1])
		_flow.current_level.level_won.emit(result)
		_check(result.coins == case[2] and _flow.coins == before + case[2], "win %d stars pays %d" % [case[1], case[2]])
		_log("injected win id=%s stars=%d -> awarded %d coins=%d best=%d coins_line=\"%s\"" % [
			level_id, case[1], result.coins, _flow.coins, _flow.best_stars[level_id],
			_flow.level_end._coins.text if _flow.level_end._coins.visible else "(hidden)"])
		await _frames(hold_frames if case[2] == 0 or case[1] == 2 else 2)
	# A fail that raises a never-played level from 0 to 1 star pays for that star; a repeat pays nothing.
	_flow.level_select.level_chosen.emit(_flow.levels[1])
	await _frames(2)
	var fail_id: StringName = _flow.levels[1].id
	for paid: int in [_flow.levels[1].coins_per_star, 0]:
		var before_fail: int = _flow.coins
		var failed: LevelResult = _fake_result(fail_id, false, 1)
		_flow.current_level.level_failed.emit(failed)
		_check(failed.coins == paid and _flow.coins == before_fail + paid, "1-star fail pays %d" % paid)
		_log("injected fail id=%s stars=1 -> awarded %d coins=%d coins_line=\"%s\"" % [
			fail_id, failed.coins, _flow.coins, _flow.level_end._coins.text if _flow.level_end._coins.visible else "(hidden)"])
		await _frames(hold_frames / 2)


func _fake_result(level_id: StringName, won: bool, stars: int) -> LevelResult:
	var result: LevelResult = LevelResult.new()
	result.level_id = level_id
	result.won = won
	result.stars = stars
	result.cleaned_fraction = 1.0 if won else 0.5
	result.bars_left = 3 if won else 0
	return result


## Each planted save must be rejected for a fresh default profile.
func _check_bad_saves() -> void:
	var good: Dictionary = {"version": 1, "coins": 5, "unlocked": [], "look": {}, "best_stars": {}}
	for layer: StringName in PartsCatalog.LAYERS:
		good["look"][String(layer)] = String(CATALOG.get_default_look()[layer])
	var bad: Dictionary[String, String] = {
		"empty": "",
		"not json": "{",
		"array top": "[]",
		"coins as text": JSON.stringify(_with(good, "coins", "lots")),
		"negative coins": JSON.stringify(_with(good, "coins", -5)),
		"fraction coins": JSON.stringify(_with(good, "coins", 2.5)),
		"wrong version": JSON.stringify(_with(good, "version", 99)),
		"unknown unlock": JSON.stringify(_with(good, "unlocked", ["body_rainbow_unicorn"])),
		"unlocked not list": JSON.stringify(_with(good, "unlocked", "body_grape")),
		"unknown look id": JSON.stringify(_with(good, "look", _with(good["look"], "body", "body_nope"))),
		"locked look": JSON.stringify(_with(good, "look", _with(good["look"], "body", "body_midnight"))),
		"stars too high": JSON.stringify(_with(good, "best_stars", {"kitchen_01": 7})),
	}
	var default_snapshot: Dictionary = _snapshot(PlayerProfile.create_default(CATALOG))
	var rejected: int = 0
	for label: String in bad:
		var store: MemorySaveStore = MemorySaveStore.new()
		store.write_text(bad[label])
		if _snapshot(SaveService.new(store, CATALOG).load_profile()) == default_snapshot:
			rejected += 1
		else:
			_failures.append("bad save accepted: " + label)
	var control: MemorySaveStore = MemorySaveStore.new()
	control.write_text(JSON.stringify(good))
	_check(SaveService.new(control, CATALOG).load_profile().coins == 5, "a valid in-memory save loads")
	_log("bad saves rejected %d/%d (each -> fresh default), valid control save loads" % [rejected, bad.size()])


func _with(source: Dictionary, key: String, value: Variant) -> Dictionary:
	var copy: Dictionary = source.duplicate(true)
	copy[key] = value
	return copy


## (Re)starts the game: frees any running GameFlow and builds a new one on the capture save file.
func _launch() -> void:
	if _flow != null:
		remove_child(_flow)
		_flow.queue_free()
	_flow = FLOW_SCENE.instantiate() as GameFlow
	_flow.save_path = save_path
	add_child(_flow)


func _tap(item_id: StringName) -> void:
	_flow.garage.get_cell(item_id).pressed.emit()


func _snapshot(profile: PlayerProfile) -> Dictionary:
	var unlocked: Array = profile.unlocked.keys()
	unlocked.sort()
	return {"coins": profile.coins, "unlocked": unlocked, "look": profile.look.duplicate(), "best_stars": profile.best_stars.duplicate()}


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
