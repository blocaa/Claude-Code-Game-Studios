# Story 004: Battery, dock recharge, and pet hazard

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 3

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md`, MVP feature 3 and Player goal & fail state:*

- [ ] The battery starts full (a configured number of bars) and drains slowly over time while the bot is moving.
- [ ] A pet catching the bot costs exactly one battery bar and is never an instant fail; a short invulnerability window prevents one catch from costing several bars.
- [ ] Reaching the dock tile recharges the battery mid-level (to full, at a configured rate).
- [ ] When the battery reaches 0 the run ends as a fail, and a `battery_empty` signal is emitted once.
- [ ] One wandering pet moves around the maze on the grid with simple, non-aggressive wandering (it never traps the bot permanently).
- [ ] The battery level is visible on the HUD as bars.
- [ ] Drain rate, bar count, recharge rate, catch cost and pet speed come from config, not code.

---

## Implementation Notes

- Battery is a plain logic class with an injectable clock; pet wander uses a seeded RNG so tests are deterministic.
- Kid-friendly: being caught should read as a bump/"uh-oh", not a punishment.

---

## Out of Scope

- Other hazards (socks, cables, spills), Pet Treat role reversal
- Story 005: level fail/win screens and stars

---

## Files

- `src/config/battery_config.gd`
- `src/config/battery_config.tres`
- `src/config/pet_config.gd`
- `src/config/pet_config.tres`
- `src/gameplay/battery/battery.gd`
- `src/gameplay/dock/dock.gd`
- `src/gameplay/hazards/pet.gd`
- `src/gameplay/hazards/pet.tscn`
- `src/ui/hud/battery_bars.gd`
- `src/gameplay/vacuum/vacuum.gd`
- `src/gameplay/demo/maze_demo.gd`
- `src/gameplay/demo/maze_demo.tscn`
- `tests/capture/story_004_autopilot.gd` (test-only capture helper)
- `tests/capture/story_004_autopilot.tscn` (test-only capture helper)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*`qa.level: minimal` — tests are advisory (waived), not blocking.*

**Story Type**: Logic
**Required evidence**: `tests/unit/battery/battery_pet_test.gd` (advisory at this qa level)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-001-grid-steering.md`
- Unlocks: `production/epics/sweep-bots/story-005-levels-stars-scoring.md`

## Completion Notes
**Completed**: 2026-11-02
**Criteria**: 7/7 passing
**Deviations**: ADVISORY — dock refill has no margin (5 bars x 0.05 s = 0.25 s, one tile at base speed), so an empty bot on Super Wheels will not fully refill in one pass; consider about 0.03 s per bar; ADVISORY — a safe-window value of 0 would stop it blocking repeat catches; ADVISORY — battery HUD should ignore mouse input and some drawing redraws every frame; ADVISORY — cat whiskers are thin under Godot 4.7 and cat, dock and bar drawing sizes and colours are constants in code; ADVISORY — capture script path-finding errors if the cat stands on the dock during the chase (not hit with seed 1, test-only); ADVISORY — readout line with both power-up timers may run past the right edge; ACCEPTED BY USER — catch counts within 0.6 of a tile, dock refills in one pass with no pause, bot and cat freeze on empty as a stand-in for the story 005 fail screen; OUT OF SCOPE — `.godot/global_script_class_cache.cfg` and new `.uid` files
**Test Evidence**: waived at qa.level minimal; autopilot frames and log in `production/qa/evidence/story-004-battery-dock-pet/`
**Reviewed by**: self, no independent review
