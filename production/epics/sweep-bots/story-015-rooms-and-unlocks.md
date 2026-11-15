# Story 015: Rooms and unlocks

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-14

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Phase 2 item 3 (owner change 2026-11-05: "different maps where you advance, like kitchen, living room etc"; 3 rooms × 6 levels, later rooms unlock with stars)

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] A room is data: a `RoomData` `.tres` with an id, a display name, its `RoomLookConfig`, its ordered levels and the stars needed to unlock it. Kitchen (0★), Living Room and Kids' Room exist; the star gates live in the room files (starting values: Living Room 10★, Kids' Room 25★).
- [ ] The level select shows the rooms in order as big cards, each with a picture of the room's floor and walls, its name, and the stars earned out of the stars possible. Tapping an unlocked room shows its levels.
- [ ] A locked room shows a padlock and "★ N" (the stars still needed, as a number beside a drawn star); tapping it wobbles and does nothing else.
- [ ] A room unlocks when the player's total best stars reach its gate; the next visit to the level select shows a short unlock pop on that card, once.
- [ ] A level plays with its room's look (floor, walls, backdrop): the room look comes from the `RoomData`, not from the level scene.
- [ ] Rooms without built levels yet (Living Room, Kids' Room until stories 018–019) show as "coming soon" rather than empty.
- [ ] Best stars, coins and the Garage look keep working across rooms, and old saves (Kitchen only) load with no change.
- [ ] Back from a room's levels returns to the room cards; back from a level returns to that room's levels.

---

## Implementation Notes

- Unlock state is derived (total best stars vs gate), so the save file needs no new field beyond an "unlock pop shown" set; bump the save version only if that set is added, and keep loading version 1.
- Room cards follow the art bible §7 rules: ≥ 96 px targets, chunky icons, digits beside icons.

---

## Out of Scope

- The Living Room and Kids' Room looks and levels (stories 018–019)
- A scrolling world map with a path between rooms

---

## Files

- `src/config/room_data.gd` (new: RoomData)
- `assets/data/rooms/kitchen.tres`, `living_room.tres`, `kids_room.tres` (new: gates 0 / 10 / 25 stars)
- `src/ui/level_select/level_select.gd` (room cards and a room's level list, Back button)
- `src/ui/level_select/room_card.gd` (new: open / locked / coming-soon card, wobble, unlock pop)
- `src/gameplay/level/game_flow.gd`, `src/gameplay/level/game_flow.tscn` (rooms, derived unlocks, navigation, room look per level)
- `src/services/player_profile.gd`, `src/services/save_service.gd` (save version 2 with rooms_seen; loads version 1)
- `src/config/hud_theme.gd` (Room cards group)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: test waived at qa.level minimal; retained screenshots of the room cards (one locked, one unlocked, the unlock pop) and a room's level list in `production/qa/evidence/story-015-rooms-and-unlocks/`, and a save round-trip check
**Status**: [x] Created (production/qa/evidence/story-015-rooms-and-unlocks/)

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-014-open-plan-kitchen.md` (6 Kitchen levels)
- Unlocks: story-018, story-019

---

## Completion Notes
**Completed**: 2026-11-14
**Criteria**: 8/8 passing (behaviour confirmed by the owner's play-test; looks by retained screenshots; the room-look source and save round trip by scripted checks)
**Deviations**: Advisory — `src/config/hud_theme.gd` holds the new "Room cards" group (not in the original Files list); a refused tap also flashes a red ring (feedback under reduce-motion); the Living Room's unlock pop fires on its "Coming soon" card and will not repeat when story 018 adds levels; Kids' Room (25★) cannot unlock until the Living Room has levels (Kitchen alone gives 18★). Save format bumped to version 2 (`rooms_seen`), version 1 still loads.
**Test Evidence**: production/qa/evidence/story-015-rooms-and-unlocks/ (8 screenshots, check-log.txt with save round trip, stamp.txt); integration test waived at qa.level minimal.
**Reviewed by**: self, no independent review
