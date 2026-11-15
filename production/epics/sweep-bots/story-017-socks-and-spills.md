# Story 017: Socks and spills

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-14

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

- `src/gameplay/hazards/hazard_config.gd` (new), `src/config/hazard_config.tres` (new)
- `src/gameplay/hazards/floor_hazards.gd` (new: sock/spill rules)
- `src/gameplay/level/level_data.gd` (legend x sock, ~ spill)
- `src/gameplay/level/level.gd`, `level.tscn` (hazard wiring, signals, no hazards after a win)
- `src/gameplay/movement/grid_mover.gd` (slide and lock)
- `src/gameplay/vacuum/vacuum.gd` (tangle, slide)
- `src/gameplay/level/room_view.gd` (sock and puddle sprites, sock poof)
- `src/vfx/bot_feel.gd` (dizzy eyes and wiggle)
- `src/config/hud_theme.gd` (Hazards group)
- `src/config/sound_config.gd`, `sound_config.tres`, `src/audio/audio_router.gd`, `tools/make_sfx.gd`, `assets/audio/sfx/sock_tangle.wav`, `spill_slide.wav` (two sounds)
- `assets/art/source/env_hazard_sock.svg`, `env_hazard_spill.svg`, `bot_eyes_dizzy.svg` (+ exported PNGs)
- `tools/check_levels.gd` (socks and spills per level)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: unit test waived at qa.level minimal; retained screenshots of a tangle and a slide in `production/qa/evidence/story-017-socks-and-spills/`
**Status**: [x] Created (production/qa/evidence/story-017-socks-and-spills/)

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-014-open-plan-kitchen.md` (level check script)
- Unlocks: story-018, story-019

---

## Completion Notes
**Completed**: 2026-11-14
**Criteria**: 7/7 passing (tangle, slide, Super Wheels and pet catch confirmed by scripted runs on a test copy of Kitchen 1; looks by retained screenshots and the owner's pass); how the hazards FEEL is DEFERRED to a playtest of stories 018-019, since no shipped level uses them yet (owner accepted the scripted run)
**Deviations**: Advisory — art files are `env_hazard_sock.svg` / `env_hazard_spill.svg` (art bible naming has no "hazard" folder), not the story's `hazard_*`; files beyond the story's list changed (owner-approved): `bot_eyes_dizzy.svg`, `bot_feel.gd`, `hud_theme.gd` (Hazards group), `sound_config.gd/.tres`, `audio_router.gd`, `tools/make_sfx.gd`, `room_view.gd`, `level.tscn`, `tools/check_levels.gd`; the sock poofs when the tangle ends rather than when touched; no shipped level uses socks or spills yet.
**Test Evidence**: production/qa/evidence/story-017-socks-and-spills/ (5 screenshots, check-log.txt with probes, stamp.txt); unit test waived at qa.level minimal.
**Reviewed by**: self, no independent review
