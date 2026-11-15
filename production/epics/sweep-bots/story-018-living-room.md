# Story 018: Living Room (look, dog, 6 levels)

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Feature
> **Type**: Visual/Feel
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-14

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

- `src/config/pet_config.gd`, `src/gameplay/hazards/pet.gd` (naps; one pet script, one config per animal)
- `src/config/pet_dog.tres` (new: the dog, 2.3 tiles/s, naps)
- `src/gameplay/level/level_data.gd` (dog letter G, pet rules, furniture kinds)
- `src/gameplay/level/level.gd`, `level.tscn` (pets list, dog spawn, pet_woke_up)
- `src/gameplay/level/room_view.gd` (furniture kinds, floor prefix, symbol atlas fix)
- `src/config/room_look_config.gd` (floor_prefix), `src/config/room_look_living.tres` (new)
- `src/vfx/bot_feel.gd` (catch hop away from the nearest pet)
- `src/config/sound_config.gd`, `sound_config.tres`, `src/audio/audio_router.gd`, `tools/make_sfx.gd`, `assets/audio/sfx/dog_yip.wav` (dog yip)
- `tools/check_levels.gd` (living levels, cat/dog counts)
- `assets/data/rooms/living_room.tres`, `assets/data/levels/living_01.tres` … `living_06.tres` (new)
- `assets/art/source/cat_dog_body_tan.svg`, `cat_dog_nap_tan.svg`, `env_floor_wood_*.svg`, `env_symbol_{sofa,tv,bookshelf,plant}.svg` (+ exported PNGs)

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

---

## Completion Notes
**Completed**: 2026-11-14
**Criteria**: 7/7 passing (none deferred)
**Deviations**: Floors are 99–112 tiles, not 118 (13×13 cap with the pad; no grain per the art bible). Dog art is named `cat_dog_*` to match the art bible's family list.
**Test Evidence**: `production/qa/evidence/story-018-living-room/` (16 screenshots), signed off in `production/qa/evidence/story-018-living-room-evidence.md`; logic tests waived at qa.level minimal
**Reviewed by**: self, no independent review
