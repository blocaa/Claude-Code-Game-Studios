# Story 016: Doors and switches

> **Epic**: Sweep Bots! MVP
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-05

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Phase 2 item 4 (owner change 2026-11-05: later levels add doors that open when the bot rolls over a switch tile)

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] The layout legend gains door and switch tiles in up to 3 colour pairs (e.g. `1`/`a`, `2`/`b`, `3`/`c`); `validate()` rejects a door with no switch of its colour, or a switch with no door.
- [ ] A closed door blocks the bot and the pets like a wall (the bot auto-bumps off it as it does off walls); there is no mess on door tiles until they open.
- [ ] Rolling onto a switch opens every door of its colour at once, with a short slide-open animation and a sound; the switch shows pressed. Doors stay open for the rest of the level.
- [ ] Doors and switches are told apart by shape as well as colour: each pair shares a drawn symbol (e.g. circle, triangle, square), so colour is never the only cue.
- [ ] Star targets count only mess that can be reached once every door is open; the level check script (story 014) understands doors.
- [ ] At least one Kitchen, Living Room or Kids' Room level uses a door (Kitchen 6 or a later room).

---

## Implementation Notes

- Keep the door state in a small, testable object (cell -> open) that `GridMover` asks through the same "is this cell blocked" query as walls.
- Pets path around closed doors; once open, a door is floor.

---

## Out of Scope

- Doors that close again, timed switches, keys

---

## Files

- `src/gameplay/level/level_data.gd` (legend, validation)
- `src/gameplay/level/door_state.gd` (new), `src/gameplay/level/level.gd`, `room_view.gd`
- `src/gameplay/movement/grid_mover.gd`, `src/gameplay/hazards/pet.gd` (blocked check)
- `assets/art/source/env_door_*.svg`, `env_switch_*.svg` (new art)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: unit test waived at qa.level minimal; a retained screenshot of a door closed and open in `production/qa/evidence/story-016-doors-and-switches/`
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-014-open-plan-kitchen.md` (level check script)
- Unlocks: story-019
