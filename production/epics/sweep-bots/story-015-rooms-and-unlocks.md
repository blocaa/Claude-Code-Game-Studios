# Story 015: Rooms and unlocks

> **Epic**: Sweep Bots! MVP
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-05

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

- `src/config/room_data.gd` (new), `assets/data/rooms/kitchen.tres`, `living_room.tres`, `kids_room.tres` (new)
- `src/ui/level_select/level_select.gd`, `src/ui/level_select/room_card.gd` (new)
- `src/gameplay/level/game_flow.gd`, `src/gameplay/level/level.gd` / `room_view.gd` (room look from `RoomData`)
- `src/services/player_profile.gd`, `save_service.gd` (unlock pop set, if added)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: test waived at qa.level minimal; retained screenshots of the room cards (one locked, one unlocked, the unlock pop) and a room's level list in `production/qa/evidence/story-015-rooms-and-unlocks/`, and a save round-trip check
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-014-open-plan-kitchen.md` (6 Kitchen levels)
- Unlocks: story-018, story-019
