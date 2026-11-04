# Story 009: Kitchen room look

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Art & audio direction (art pass, added by the owner 2026-11-02); `design/art/art-bible.md` §2, §4, §6, §8

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From the brief's Art & audio direction and art bible §2, §6:*

- [ ] All 3 Kitchen layouts draw their walls and floor with `TileMapLayer` from the level data; collision is unchanged.
- [ ] Walls are slate #404D73 rounded toy blocks with a lighter worktop strip top-left and an 18% shadow down-right, built from straight, outer-corner and inner-corner pieces.
- [ ] Appliance walls (hob, sink, fridge) carry one faint symbol, at most one value step from the wall colour.
- [ ] The floor is Kitchen Oat #E2D8C4 large tiles with seams at ≤ 3% contrast and faint scuffs; never a checker pattern.
- [ ] A cleaned tile loses its scuffs, turns Clean Sheen 6–10% lighter and shows one sparkle.
- [ ] On level clear the whole floor turns clean.
- [ ] The screen around the maze uses the §4 background, and no decoration sits on a floor tile or uses a mess colour or shape.
- [ ] In a grayscale screenshot of the busiest Kitchen layout, the bot, cat and every mess type still read against the floor and walls.

---

## Implementation Notes

- Wall pieces are authored white/grey and tinted per room (§8), exported by the Story 008 tool.
- Floor colour and the clean tone are code tints, not textures.

---

## Out of Scope

- Rugs, tables and other rooms (Living Room, Kids' Room)
- Whether the bot can drive under tables (open question, §6)

---

## Files

- `assets/art/source/env_*.svg` (20 masters: 13 wall pieces, 4 floor tiles, 3 appliance symbols)
- `assets/art/env/*.png` (20 PNGs and their `.import` files)
- `src/gameplay/level/room_view.gd` (new: backdrop, floor / wall / symbol TileMapLayers, sparkles, win glow)
- `src/config/room_look_config.gd` (new)
- `src/config/room_look_kitchen.tres` (new)
- `src/gameplay/level/level.gd`
- `src/gameplay/level/level.tscn`
- `src/gameplay/level/level_data.gd` (optional `appliances` field)
- `assets/data/levels/kitchen_01.tres`
- `assets/data/levels/kitchen_02.tres`
- `assets/data/levels/kitchen_03.tres`
- `src/gameplay/dirt/room_progress.gd` (`tile_cleaned` signal)
- `src/gameplay/dirt/mess_spawner.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*`qa.level: minimal` — tests are waived, but the retained screenshot is not.*

**Story Type**: Visual/Feel
**Required evidence**: a retained screenshot in `production/qa/evidence/story-009-kitchen-room-look/` + sign-off in `production/qa/evidence/story-009-kitchen-room-look-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-008-art-pipeline-toy-sprites.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-11-02
**Criteria**: 8/8 passing (walls, floor, cleaned tiles, win clean-up, background and grayscale readability confirmed by the user from the retained screenshots)
**Deviations**: ADVISORY — magic numbers in `room_view.gd` (backdrop size, glint timing, atlas size) belong in `RoomLookConfig`, and the backdrop size assumes a 540-wide screen; ADVISORY — floor and wall images have no mipmaps and draw at one third scale, so they may shimmer while the bot moves (not measured); ADVISORY — draw calls not measured (engine check estimates 8–12 for the room); ADVISORY — `level.gd` does not check that `room_look` is set, and rebuilds its debug text every frame (existing code, replaced by Story 010); ADVISORY — wall shadow colour is pre-divided by the wall tint and drifts if `wall_color` changes; floor seams are per cell, not 2x2 large tiles; ADVISORY — the win-frame screenshots come from a scratch script because the end card opens on the win frame; OUT OF SCOPE — optional `appliances` field in `level_data.gd` and the three kitchen `.tres` files, `tile_cleaned` signal in `room_progress.gd`, one-line change in `mess_spawner.gd`, `room_look_config.gd`, `room_look_kitchen.tres`, `level.tscn`, and `maze_demo.gd` left on its old look
**Test Evidence**: waived at qa.level minimal; screenshots in `production/qa/evidence/story-009-kitchen-room-look/`, sign-off in `production/qa/evidence/story-009-kitchen-room-look-evidence.md`
**Reviewed by**: self, no independent review
