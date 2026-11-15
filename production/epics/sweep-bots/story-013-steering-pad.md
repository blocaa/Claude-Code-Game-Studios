# Story 013: Steering pad

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-14

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Phase 2 item 1 (owner change 2026-11-05: "it's not easy for kids to navigate ... put a circular navigator on the screen"); MVP feature 1 (swipe or joystick)

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] A round steering pad sits in a fixed spot at the bottom of the play screen in every level, with a knob in its middle and four drawn arrows (up, down, left, right). It is at least 200 px across at 540x960.
- [ ] Dragging the knob past a small dead zone steers the bot in the dominant direction (same four-way rule as swipes, via `SteeringInput.steer_from_vector`); the knob follows the finger inside the pad and the matching arrow lights up.
- [ ] Holding the knob keeps the heading; moving it to another side turns the bot; letting go springs the knob back to the middle and leaves the bot gliding as it does after a swipe.
- [ ] Tapping an arrow (without dragging) steers that way.
- [ ] Touches that start on the pad never also count as a swipe; swipes that start on the room still work, and keyboard steering still works.
- [ ] The room board, HUD pills and paws pill all stay fully visible with the pad on screen at 540x960 (the board may shrink or move up); nothing overlaps the pad.
- [ ] The pad is hidden while paused and on the level-end card, and ignores input there.
- [ ] The pad's size, dead zone and position come from config (theme or movement config), not literals in the pad script.

---

## Implementation Notes

- One pointer only: the pad owns a touch from press to release (track the touch index), and `SteeringInput` must skip events that the pad consumed.
- Draw it with the HUD style: Cloud White pad, Toy Ink 3 px outline, Sunny Yellow lit arrow, chunky filled shapes (art bible §7).
- Reduce motion: the knob still moves (it is input), but skip any spring overshoot.

---

## Out of Scope

- A choice of pad position (left/right handed) or turning the pad off (later settings)
- Analog speed; steering stays four-way and tile-based

---

## Files

- `src/ui/hud/steering_pad.gd` (new: the pad, its drawing and touch handling)
- `src/ui/hud/hud.gd` (pad and paws pill at the bottom; hide on pause and level end; bottom reserve)
- `src/config/hud_theme.gd` (Steering pad group: size, position, dead zone, colours)
- `src/gameplay/level/level.gd` (fits and scales the room between the HUD and the pad; exposes `steering`)
- `src/gameplay/level/room_view.gd` (backdrop sized for a scaled room)
- `src/gameplay/vacuum/steering_input.gd` (held heading, skips presses the pad owns)
- `src/gameplay/vacuum/vacuum.gd`, `src/gameplay/movement/grid_mover.gd` (held heading: turn at the next opening, no bump)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: retained screenshots of a level with the pad (idle and with a lit arrow) in `production/qa/evidence/story-013-steering-pad/`
**Status**: [x] Created (production/qa/evidence/story-013-steering-pad/)

---

## Dependencies

- Depends on: none (stories 001–012 are Complete)
- Unlocks: story-014 (open-plan layouts are tuned with the pad in place)

---

## Completion Notes
**Completed**: 2026-11-14
**Criteria**: 8/8 passing (behaviour criteria confirmed by the owner's play-test; layout criteria by retained screenshots)
**Deviations**: Advisory only — `steering_pad.gd` draws the knob highlight and arrow shade with fixed proportions (0.3, 0.18, 0.08, 0.12); drawing proportions, not gameplay values.
**Test Evidence**: production/qa/evidence/story-013-steering-pad/ (5 screenshots, check-log.txt, stamp.txt)
**Reviewed by**: self, no independent review

**Owner change 2026-11-14**: "The navigation is too big and taking up real estate" — the pad is now 150 px across (knob 63, arrows 30, dead zone 14), replacing AC-1's "at least 200 px". Evidence: `production/qa/evidence/owner-change-2026-11-14-smaller-pad/`.
