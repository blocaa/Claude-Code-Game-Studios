# Story 014: Open-plan Kitchen (6 levels)

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Feature
> **Type**: Config/Data
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-14

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Phase 2 item 2 (owner change 2026-11-05: "open the rooms up" — wider paths, fewer walls and dead ends) and item 3 (6 levels per room, bigger rooms and more mess later)

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] The Kitchen has 6 levels (`kitchen_01` … `kitchen_06`), all `LevelData` `.tres` files that pass `validate()`.
- [ ] Kitchen 1–2 are open rooms: walls are short islands (counters) inside the outer wall, most floor tiles have 3 or 4 open neighbours, and there are no dead-end corridors longer than 1 tile.
- [ ] Each later level is a little harder than the one before: more floor (more mess) or a longer route, and Kitchen 5–6 use a tighter battery target; none has a dead end longer than 2 tiles.
- [ ] The existing ids `kitchen_01`–`kitchen_03` are kept, so saved best stars still apply; their layouts may change.
- [ ] Every level can be won with 3 stars: all mess reachable from the start, the dock reachable, the pet and power-ups on reachable floor (a check script walks each layout).
- [ ] Each level fits the play screen with the steering pad (story 013) at 540x960 without the tiles shrinking below a readable size (≥ 40 px).
- [ ] The level select lists all 6 Kitchen levels and each plays from start to the level-end card.

---

## Implementation Notes

- Data only: layouts, mess mix, seeds, appliances, star and battery targets. If `validate()` needs a new rule (dead ends), add it there.
- Keep appliance walls on the outer wall so the room still reads as a kitchen.

---

## Out of Scope

- Doors, switches, socks and spills (stories 016–017)
- Grouping levels by room on the level select (story 015)

---

## Files

- `assets/data/levels/kitchen_01.tres`, `kitchen_02.tres`, `kitchen_03.tres` (new open-plan layouts, same ids)
- `assets/data/levels/kitchen_04.tres`, `kitchen_05.tres`, `kitchen_06.tres` (new)
- `src/gameplay/level/game_flow.tscn` (level list: six Kitchens)
- `src/ui/level_select/level_select.gd` (level cards scroll; inset focus ring)
- `tools/check_levels.gd` (new: validate, dead ends, open floor, tile size, floor growth)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**: smoke check (advisory) — the level check script's output, plus a screenshot of each new layout in `production/qa/evidence/story-014-open-plan-kitchen/`
**Status**: [x] Created (production/qa/evidence/story-014-open-plan-kitchen/)

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-013-steering-pad.md` (screen space for the board)
- Unlocks: story-015

---

## Completion Notes
**Completed**: 2026-11-14
**Criteria**: 7/7 passing (open feel, difficulty order and 3-star winnability confirmed by the owner's play-test; the rest by the level check and retained screenshots)
**Deviations**: Advisory — `src/ui/level_select/level_select.gd` changed so the six level cards scroll (the story said only if the list was not data-driven; the owner chose scrolling over waiting for story 015). Out of scope for awareness — `src/config/hud_theme.gd` changed for the owner's 2026-11-14 request to shrink the steering pad from 200 to 150 px.
**Test Evidence**: production/qa/evidence/story-014-open-plan-kitchen/ (check-log.txt, 6 level screenshots + end cards, level-select scroll images, stamp.txt); no smoke report (waived at qa.level minimal). `00-` and `09-` images predate the scroll fix and the 150 px pad.
**Reviewed by**: self, no independent review
