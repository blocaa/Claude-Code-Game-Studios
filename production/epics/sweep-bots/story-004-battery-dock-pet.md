# Story 004: Battery, dock recharge, and pet hazard

> **Epic**: Sweep Bots! MVP
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: [set by /dev-story when implementation begins]

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 3

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md`, MVP feature 3 and Player goal & fail state:*

- [ ] The battery starts full (a configured number of bars) and drains slowly over time while the bot is moving.
- [ ] A pet catching the bot costs exactly one battery bar and is never an instant fail; a short invulnerability window prevents one catch from costing several bars.
- [ ] Reaching the dock tile recharges the battery mid-level (to full, at a configured rate).
- [ ] When the battery reaches 0 the run ends as a fail, and a `battery_empty` signal is emitted once.
- [ ] One wandering pet moves around the maze on the grid with simple, non-aggressive wandering (it never traps the bot permanently).
- [ ] The battery level is visible on the HUD as bars.
- [ ] Drain rate, bar count, recharge rate, catch cost and pet speed come from config, not code.

---

## Implementation Notes

- Battery is a plain logic class with an injectable clock; pet wander uses a seeded RNG so tests are deterministic.
- Kid-friendly: being caught should read as a bump/"uh-oh", not a punishment.

---

## Out of Scope

- Other hazards (socks, cables, spills), Pet Treat role reversal
- Story 005: level fail/win screens and stars

---

## Files

- `src/gameplay/battery/battery.gd`
- `src/gameplay/dock/dock.gd`
- `src/gameplay/hazards/pet.gd`, `src/gameplay/hazards/pet.tscn`
- `src/ui/hud/battery_bars.gd`
- `src/config/battery_config.gd`, `src/config/pet_config.gd` (+ `.tres` instances)
- `tests/unit/battery/battery_pet_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*`qa.level: minimal` — tests are advisory (waived), not blocking.*

**Story Type**: Logic
**Required evidence**: `tests/unit/battery/battery_pet_test.gd` (advisory at this qa level)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-001-grid-steering.md`
- Unlocks: `production/epics/sweep-bots/story-005-levels-stars-scoring.md`
