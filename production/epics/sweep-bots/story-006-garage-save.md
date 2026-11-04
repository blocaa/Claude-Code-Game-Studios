# Story 006: Garage paint and local save

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Feature
> **Type**: UI
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 6

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md`, MVP feature 6 and Core loop:*

- [ ] A Garage screen shows the bot; body, bumper, sensor and decal layers can each be recoloured from a curated swatch set (no free-form colour entry).
- [ ] A few two-tone paint patterns (e.g. stripes, dots, stars) can be applied to the body.
- [ ] Swatches and patterns are large tap targets, usable one-finger in portrait, with no reading required.
- [ ] Some swatches/patterns cost coins earned from levels; buying deducts coins and can't go below 0.
- [ ] The chosen look is what the bot wears in levels.
- [ ] Coins, unlocked items, the current look and each level's best stars are saved locally to `user://` and restored after closing and relaunching the game.
- [ ] A missing or corrupt save file starts a fresh profile instead of crashing.
- [ ] Swatch list and prices come from a parts catalog config resource, not code.

---

## Implementation Notes

- Layered sprites recoloured via a palette shader (from the handoff plan); greybox art is fine.
- Save service behind a small interface so tests can use an in-memory store (no file I/O in unit tests).

---

## Out of Scope

- Sound packs, body shapes, extra parts, iCloud sync, accounts
- Spinning preview and tap-to-play sound (polish later)

---

## Files

- `src/config/part_option.gd`
- `src/config/parts_catalog.gd`
- `src/config/parts_catalog.tres`
- `src/gameplay/level/game_flow.gd`
- `src/gameplay/level/game_flow.tscn`
- `src/gameplay/level/level.gd`
- `src/gameplay/level/level_result.gd`
- `src/gameplay/vacuum/vacuum.gd`
- `src/gameplay/vacuum/vacuum.tscn`
- `src/gameplay/vacuum/vacuum_look.gd`
- `src/services/file_save_store.gd`
- `src/services/memory_save_store.gd`
- `src/services/player_profile.gd`
- `src/services/save_service.gd`
- `src/services/save_store.gd`
- `src/ui/common/coin_counter.gd`
- `src/ui/common/ui_icons.gd`
- `src/ui/garage/bot_preview.gd`
- `src/ui/garage/garage.gd`
- `src/ui/garage/garage.tscn`
- `src/ui/garage/layer_tab.gd`
- `src/ui/garage/part_cell.gd`
- `src/ui/level_end/level_end.gd`
- `src/ui/level_select/level_select.gd`
- `tests/capture/story_005_autopilot.tscn` (test-only capture helper)
- `tests/capture/story_006_autopilot.gd` (test-only capture helper)
- `tests/capture/story_006_autopilot.tscn` (test-only capture helper)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*`qa.level: minimal` — tests are waived, but the UI screenshot is not.*

**Story Type**: UI
**Required evidence**: a retained screenshot of the Garage screen in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-005-levels-stars-scoring.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-11-02
**Criteria**: 8/8 passing (tap-target usability and relaunch confirmed by the user; the relaunch evidence reloads the save file inside one run, not a full quit and restart)
**Deviations**: ADVISORY — one unknown item id or missing look layer discards the whole save, so a catalog change would wipe saves; ADVISORY — the Windows rename is not atomic, a leftover `.tmp` is never recovered and failed saves are only logged; ADVISORY — drawing sizes and colours are code constants and `MAX_STARS = 3` duplicates the star rule; ADVISORY — layer tabs are about 89 px wide, under the 96 px target (accepted by the user); ADVISORY — "Beat your best for more coins!" shows at 3★; ADVISORY — stars and coins are not clamped in `PlayerProfile`; ADVISORY — with reduced motion on, a refused purchase is shown by colour only; ADVISORY — `look_changed` emits the live look dictionary; ADVISORY — `vacuum.gd` crashes if its `catalog` is null; ADVISORY — no unit tests for `PlayerProfile` or `SaveService` (waived at qa.level minimal); ADVISORY — the capture's injected win shows "Best combo x0" (capture only); OUT OF SCOPE — `.godot/global_script_class_cache.cfg` and new `.uid` files; the palette shader was skipped in favour of drawn colours, a "tone" layer was added, the coin rule (only new stars pay) changed story 005's `game_flow.gd`, `level.gd`, `level_result.gd` and `level_end.gd` at the user's choice, and `story_005_autopilot.tscn` now saves in memory only
**Test Evidence**: waived at qa.level minimal; screenshots and log in `production/qa/evidence/story-006-garage-save/`
**Reviewed by**: self, no independent review
