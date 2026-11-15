# Story 016: Doors and switches

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-14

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

- `src/gameplay/level/level_data.gd` (legend 1/2/3 doors, a/b/c switches; validate pairs and open-in-order reachability)
- `src/gameplay/level/door_state.gd` (new: door open state, door_opened signal)
- `src/gameplay/level/level.gd` (blocked query = walls + closed doors; bot presses switches)
- `src/gameplay/level/room_view.gd` (door/switch sprites, slide-open, pressed switch)
- `src/config/hud_theme.gd` (Doors and switches group)
- `src/config/sound_config.gd`, `src/config/sound_config.tres`, `src/audio/audio_router.gd`, `tools/make_sfx.gd`, `assets/audio/sfx/door_open.wav` (door-open sound)
- `assets/art/source/env_door_{circle,triangle,square}.svg`, `env_switch_{circle,triangle,square}.svg` (+ exported PNGs in `assets/art/env/`)
- `assets/data/levels/kitchen_06.tres` (one door pair sealing a 10-tile pocket)
- `tools/check_levels.gd` (reports door colours per level)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: unit test waived at qa.level minimal; a retained screenshot of a door closed and open in `production/qa/evidence/story-016-doors-and-switches/`
**Status**: [x] Created (production/qa/evidence/story-016-doors-and-switches/)

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-014-open-plan-kitchen.md` (level check script)
- Unlocks: story-019

---

## Completion Notes
**Completed**: 2026-11-14
**Criteria**: 6/6 passing (door/switch play and readability confirmed by the owner's play-test; rules by `validate()` probes; looks by retained screenshots)
**Deviations**: Advisory — a door-open sound was added (`tools/make_sfx.gd`, `sound_config.gd/.tres`, `audio_router.gd`, `assets/audio/sfx/door_open.wav`, owner-approved); `hud_theme.gd` gained a "Doors and switches" group; one draw-order literal (`2`) in `room_view.gd`; door and switch look alike apart from size and a darker base strip (owner chose to leave them). Kitchen 6 (`kitchen_06.tres`) now has one door pair sealing a 10-tile pocket.
**Test Evidence**: production/qa/evidence/story-016-doors-and-switches/ (7 screenshots, check-log.txt with probes, stamp.txt); unit test waived at qa.level minimal.
**Reviewed by**: self, no independent review
