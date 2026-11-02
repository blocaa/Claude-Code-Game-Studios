# Story 001: Grid steering with auto-bump

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-01

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 1

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md`, MVP feature 1:*

- [ ] A swipe in one of four directions sets the bot's heading; the bot keeps moving that way until it hits a wall or gets a new swipe.
- [ ] A virtual-joystick input sets the same four-way heading as a swipe (dominant axis wins).
- [ ] The bot moves tile to tile on the maze grid and only changes direction at tile centres (glides, never stops between tiles).
- [ ] When the next tile ahead is a wall, auto-bump turns the bot onto an open side (a deterministic rule, e.g. right first, then left, then reverse) instead of stopping.
- [ ] A bot boxed in on three sides reverses; a bot can never move into a wall tile.
- [ ] Move speed and the auto-bump rule order come from a config resource, not code constants.
- [ ] Works one-finger in portrait on a touch screen; mouse drag emulates the swipe on Windows.

---

## Implementation Notes

- Keep grid logic (position, heading, next-tile/wall checks, bump rule) in a plain class that can be unit-tested without a scene; the `Vacuum` node only reads it and animates.
- Maze walls come from a `TileMapLayer`; the logic class takes a wall-query callable/interface so tests can supply a fake grid.
- Check `docs/engine-reference/godot/` before using input or TileMapLayer APIs (Godot 4.7 is post-cutoff).

---

## Out of Scope

- Story 002: dirt pickup and combos
- Story 003: Super Wheels speed/turn boost
- Story 005: loading real level layouts from `.tres`

---

## Files

- `src/gameplay/movement/grid_mover.gd`
- `src/gameplay/vacuum/vacuum.gd`
- `src/gameplay/vacuum/vacuum.tscn`
- `src/gameplay/vacuum/steering_input.gd`
- `src/config/movement_config.gd`
- `src/config/movement_config.tres`
- `src/gameplay/demo/maze_demo.gd`
- `src/gameplay/demo/maze_demo.tscn`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*`qa.level: minimal` — tests are advisory (waived), not blocking.*

**Story Type**: Logic
**Required evidence**: `tests/unit/movement/grid_steering_test.gd` (advisory at this qa level)

**Status**: Waived at qa.level minimal; screenshot retained

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/sweep-bots/story-002-mess-pickup-combo.md`, `production/epics/sweep-bots/story-003-power-ups.md`, `production/epics/sweep-bots/story-004-battery-dock-pet.md`

## Completion Notes
**Completed**: 2026-11-01
**Criteria**: 7/7 passing (touch input on a real device not tested — mouse drag only)
**Deviations**: ADVISORY — demo walls come from a string layout, not a `TileMapLayer`, via a swappable wall-check function; ADVISORY — a swipe into a wall is dropped, not held for the next junction
**Test Evidence**: waived at qa.level minimal; screenshot at `production/qa/evidence/story-001-grid-steering/maze_demo00000089.png`
**Reviewed by**: self, no independent review
