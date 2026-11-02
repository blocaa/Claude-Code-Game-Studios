# Story 003: Super Wheels and Dual Brushes power-ups

> **Epic**: Sweep Bots! MVP
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: [set by /dev-story when implementation begins]

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 4

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md`, MVP feature 4:*

- [ ] A power-up pickup on a tile activates its effect when the bot enters the tile.
- [ ] **Super Wheels**: multiplies move speed while active (and allows quicker turns).
- [ ] **Dual Brushes**: also picks up mess on the tiles beside the bot's path while active (a wider strip).
- [ ] Each power-up lasts a configured duration (default 8–10 s), then the bot returns to base values exactly.
- [ ] Picking up the same power-up while it is active refreshes its timer; two different power-ups can run at once.
- [ ] A ring countdown on the bot shows the remaining time and empties as it runs out.
- [ ] Durations and multipliers come from a power-up config resource, not code.

---

## Implementation Notes

- A power-up timer/effect class with an injectable clock so expiry is testable without waiting.
- Effects modify the values Story 001 (speed) and Story 002 (pickup radius) read; they never rewrite base config.

---

## Out of Scope

- Super Suction, Mop Mode, Docking Charge, Pet Treat (out of scope in the brief)
- Story 007: power-up sound cue

---

## Files

- `src/gameplay/powerups/power_up.gd`, `src/gameplay/powerups/power_up_effects.gd`
- `src/ui/hud/power_up_ring.gd`
- `src/config/power_up_config.gd` (+ `.tres` instances)
- `tests/unit/powerups/powerups_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*`qa.level: minimal` — tests are advisory (waived), not blocking.*

**Story Type**: Logic
**Required evidence**: `tests/unit/powerups/powerups_test.gd` (advisory at this qa level)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-001-grid-steering.md`, `production/epics/sweep-bots/story-002-mess-pickup-combo.md`
- Unlocks: `production/epics/sweep-bots/story-007-placeholder-sound-set.md`
