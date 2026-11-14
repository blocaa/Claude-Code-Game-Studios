# Story 019: Kids' Room (look and 6 levels)

> **Epic**: Sweep Bots! MVP
> **Status**: Ready
> **Layer**: Feature
> **Type**: Visual/Feel
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-05

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Phase 2 items 3–4 (owner change 2026-11-05: a Kids' Room with 6 levels that mixes the new challenges)

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] The Kids' Room has its own `RoomLookConfig`: a soft playmat or carpet floor, neutral walls, and wall furniture (bed, toy box, desk, bookshelf). It reads as a third distinct room.
- [ ] Every mess colour, body colour, both pets, the hazards, doors and switches stay readable on the new floor (art bible §4), checked on a screenshot.
- [ ] The Kids' Room has 6 levels (`kids_01` … `kids_06`), the biggest in the game but still open-plan (no dead end longer than 2 tiles). Across the six they use doors and switches, socks, spills, the cat and the dog, with no more than two new things introduced in any one level.
- [ ] Every Kids' Room level passes the level check script, fits the screen with the steering pad, and can be won with 3 stars.
- [ ] The Kids' Room unlocks by stars (story 015) and plays from start to the level-end card.
- [ ] With all three rooms built, the level select shows 18 levels and no "coming soon" card.

---

## Implementation Notes

- Same art pipeline as stories 008 and 018.

---

## Out of Scope

- A fourth room, new mess types or power-ups

---

## Files

- `src/config/room_look_kids.tres` (new), `assets/data/rooms/kids_room.tres`
- `assets/data/levels/kids_01.tres` … `kids_06.tres` (new)
- `assets/art/source/` furniture and floor SVGs

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots (a Kids' Room level, every mess type on the floor, the full level select) in `production/qa/evidence/story-019-kids-room/` and the sign-off in `production/qa/evidence/story-019-kids-room-evidence.md`
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-016-doors-and-switches.md`, `production/epics/sweep-bots/story-018-living-room.md`
- Unlocks: none
