# Story 018: Living Room (look, dog, 6 levels)

> **Epic**: Sweep Bots! MVP
> **Status**: Ready
> **Layer**: Feature
> **Type**: Visual/Feel
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-05

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Phase 2 items 3–4 (owner change 2026-11-05: a Living Room with 6 levels, bigger rooms, and a second pet)

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] The Living Room has its own `RoomLookConfig`: a warm wood or rug floor, neutral walls (art bible §4: walls ≤ 30% saturation), and wall furniture (sofa, TV, bookshelf, plant) drawn like the Kitchen appliances. It reads as a different room from the Kitchen at a glance.
- [ ] The floor keeps every mess colour, the bot's body colours, both pets and the hazards readable (art bible §4 contrast rules), checked on a screenshot of every mess type on the new floor.
- [ ] **Dog:** a second pet with its own sprite, silhouette and sound. It is faster than the cat but rests often (wanders, then naps for a few seconds), and a catch works the same way (two catches lose). Its speeds and timings come from a `PetConfig`.
- [ ] A level can place the cat, the dog or both (new layout letter for the dog).
- [ ] The Living Room has 6 levels (`living_01` … `living_06`), open-plan like story 014, starting a little bigger than Kitchen 6. The dog appears from Living 2, and socks or spills from Living 3 (story 017).
- [ ] Every Living Room level passes the level check script and fits the screen with the steering pad.
- [ ] The Living Room unlocks from the level select by stars (story 015) and plays from start to the level-end card.

---

## Implementation Notes

- New art follows the story 008 pipeline: SVG masters in `assets/art/source/`, exported by `tools/export_art.gd`.
- Reuse the pet code with a config for each animal rather than a second copy of the cat.

---

## Out of Scope

- New mess types or power-ups for this room

---

## Files

- `src/config/room_look_living.tres` (new), `assets/data/rooms/living_room.tres`
- `assets/data/levels/living_01.tres` … `living_06.tres` (new)
- `src/gameplay/hazards/pet.gd`, `src/config/pet_config.gd`, `src/config/pet_dog.tres` (new)
- `assets/art/source/` furniture, floor and dog SVGs; dog sound in `tools/make_sfx.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots (a Living Room level, the dog, every mess type on the floor) in `production/qa/evidence/story-018-living-room/` and the sign-off in `production/qa/evidence/story-018-living-room-evidence.md`
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-015-rooms-and-unlocks.md`, `production/epics/sweep-bots/story-017-socks-and-spills.md`
- Unlocks: story-019
