# Story 006: Garage paint and local save

> **Epic**: Sweep Bots! MVP
> **Status**: Ready
> **Layer**: Feature
> **Type**: UI
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: [set by /dev-story when implementation begins]

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 6

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md`, MVP feature 6 and Core loop:*

- [ ] A Garage screen shows the bot; body, bumper, sensor and decal layers can each be recoloured from a curated swatch set (no free-form colour entry).
- [ ] A few two-tone paint patterns (e.g. stripes, dots, stars) can be applied to the body.
- [ ] Swatches and patterns are large tap targets, usable one-finger in portrait, with no reading required.
- [ ] Some swatches/patterns cost coins earned from levels; buying deducts coins and can't go below 0.
- [ ] The chosen look is what the bot wears in levels.
- [ ] Coins, unlocked items, the current look and each level's best stars are saved locally to `user://` and restored after closing and relaunching the game.
- [ ] A missing or corrupt save file starts a fresh profile instead of crashing.
- [ ] Swatch list and prices come from a parts catalog config resource, not code.

---

## Implementation Notes

- Layered sprites recoloured via a palette shader (from the handoff plan); greybox art is fine.
- Save service behind a small interface so tests can use an in-memory store (no file I/O in unit tests).

---

## Out of Scope

- Sound packs, body shapes, extra parts, iCloud sync, accounts
- Spinning preview and tap-to-play sound (polish later)

---

## Files

- `src/ui/garage/garage.gd`, `src/ui/garage/garage.tscn`
- `src/gameplay/vacuum/vacuum_look.gd`, `assets/shaders/palette_swap.gdshader`
- `src/services/save_service.gd`
- `src/config/parts_catalog.gd` (+ `.tres` instance)
- `tests/unit/save/save_service_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*`qa.level: minimal` — tests are waived, but the UI screenshot is not.*

**Story Type**: UI
**Required evidence**: a retained screenshot of the Garage screen in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-005-levels-stars-scoring.md`
- Unlocks: None
