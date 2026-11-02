# Story 005: Data-driven levels, stars and scoring (3 Kitchen layouts)

> **Epic**: Sweep Bots! MVP
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: [set by /dev-story when implementation begins]

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 5

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md`, MVP feature 5 and Player goal & fail state:*

- [ ] A level is a `.tres` resource holding layout, mess mix, power-up and pet placements, dock tile, and star targets; adding a level needs no code.
- [ ] Three Kitchen layouts exist and each loads and is playable end to end.
- [ ] Stars: 1★ at ≥ 80% cleaned, 2★ at 100%, 3★ at 100% plus the level's combo and battery targets.
- [ ] Clearing all mess ends the level as a win and shows the stars earned and coins awarded.
- [ ] Battery empty (Story 004) ends the level as a fail; the player keeps 1★ if they had already cleaned ≥ 80%, else 0★, and can retry.
- [ ] A simple level select lists the 3 levels and shows each one's best stars.
- [ ] Coins per level and star thresholds come from the level resource / config, not code.

---

## Implementation Notes

- Star calculation is a pure function (cleaned %, best combo, battery left, targets) → stars; unit-test it alongside the integration test.
- The integration test loads a level resource, simulates pickups and battery drain, and checks the end result.

---

## Out of Scope

- World map, other worlds
- Story 006: persisting best stars and coins to disk

---

## Files

- `src/gameplay/level/level_data.gd`, `src/gameplay/level/level.gd`, `src/gameplay/level/level.tscn`
- `src/gameplay/level/star_rating.gd`
- `src/ui/level_select/level_select.gd`, `src/ui/level_end/level_end.gd`
- `assets/data/levels/kitchen_01.tres` … `kitchen_03.tres`
- `tests/integration/levels/level_stars_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*`qa.level: minimal` — tests are advisory (waived), not blocking.*

**Story Type**: Integration
**Required evidence**: `tests/integration/levels/level_stars_test.gd` OR a playtest doc (advisory at this qa level)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-002-mess-pickup-combo.md`, `production/epics/sweep-bots/story-004-battery-dock-pet.md`
- Unlocks: `production/epics/sweep-bots/story-006-garage-save.md`
