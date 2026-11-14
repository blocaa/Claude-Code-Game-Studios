# Story 017: Socks and spills

> **Epic**: Sweep Bots! MVP
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-05

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Phase 2 item 4 (owner change 2026-11-05: new hazards — socks that tangle the brush, spills that make the bot slide)

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] The layout legend gains a sock tile and a spill tile; neither holds mess.
- [ ] **Sock:** rolling onto it stops the bot for a short tangle (about 1 s, from config) with a dizzy face and a wiggle, then the sock is gone and the bot can move again. It costs no battery and is never a fail.
- [ ] **Spill:** a puddle; entering it makes the bot slide in its heading until it leaves the puddle or hits a wall, ignoring steering while it slides. Mess on the tiles it slides over is still picked up. Spills stay for the whole level.
- [ ] The tangle time, slide speed and any battery effect come from a `HazardConfig` resource, not the scripts.
- [ ] Both hazards have a distinct shape and colour that cannot be mistaken for mess or power-ups (art bible §4 and §6), and a sound.
- [ ] Super Wheels does not skip a tangle; the pet still catches the bot during a tangle (so a sock near the cat is risky, which is the point).
- [ ] The level check script treats spills as floor that may push the bot, and still finds every level winnable.

---

## Implementation Notes

- The slide reuses `GridMover`'s glide, with steering held off until the slide ends.
- Keep the hazard rules in a testable object separate from the visuals.

---

## Out of Scope

- Cables and other hazards from the original idea list

---

## Files

- `src/gameplay/hazards/hazard_config.gd` (new) and `src/config/hazard_config.tres`
- `src/gameplay/hazards/floor_hazards.gd` (new), `src/gameplay/level/level_data.gd`, `level.gd`
- `src/gameplay/movement/grid_mover.gd`, `src/gameplay/vacuum/vacuum.gd`
- `assets/art/source/hazard_sock.svg`, `hazard_spill.svg` (new), sound in `tools/make_sfx.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: unit test waived at qa.level minimal; retained screenshots of a tangle and a slide in `production/qa/evidence/story-017-socks-and-spills/`
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-014-open-plan-kitchen.md` (level check script)
- Unlocks: story-018, story-019
