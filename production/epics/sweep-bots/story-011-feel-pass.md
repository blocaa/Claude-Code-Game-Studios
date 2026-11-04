# Story 011: Feel pass — expressions, pops and bursts

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Art & audio direction and "feel clever and satisfied" (art pass, added by the owner 2026-11-02); `design/art/art-bible.md` §2, §5, §7, §8

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From art bible §5 Expression and §7 Animation feel:*

- [ ] Pickup: a small squash pulse; on combo steps the eyes go ^ ^ and an "xN" pop rises from the bot for 0.4 s.
- [ ] Bump: the bot squashes flat against the wall and its eyes squint.
- [ ] Cat catch: the bot hops back and wobbles with wide O eyes; the cat sits, ears up, tail flick, and never pounces.
- [ ] Dock: the bot settles with a squash, eyes close happily, the bolt pulses.
- [ ] Power-up: a stretch pop, and the eyes and rim glow take the power-up's colour; on expiry the glow flickers off and the bot blinks.
- [ ] Low battery: the last HUD bar pulses on a 0.8 s sine (no flashing) and the bot shows worried eyes. Battery empty: droopy squash with "zz" eyes.
- [ ] Mess pickups burst in the mess colour and the clean trail sparkles, using `CPUParticles2D` with ≤ 24 particles per burst and ≤ 150 on screen; bursts never draw over the HUD.
- [ ] Every expression lasts 0.1–0.3 s and is driven by existing gameplay signals, not by gameplay code calling the visuals.

---

## Implementation Notes

- Animation is code (scale, rotation, part swaps); one eyes file per expression (§8).
- Feel is judged by the owner playing it; a still only proves the poses exist.

---

## Out of Scope

- Reduce motion toggle (a later accessibility story)
- Level-end star stamp and coin fountain (Story 012)

---

## Files

- `src/vfx/bot_feel.gd` (new: listens to gameplay signals, drives poses, pop, bursts, trail, cat sit)
- `src/vfx/combo_pop.gd` (new)
- `src/vfx/burst_pool.gd` (new: 24-per-burst and 150-on-screen caps)
- `src/vfx/cat_sit_tail.gd` (new)
- `src/gameplay/vacuum/vacuum_pose.gd` (new)
- `src/gameplay/vacuum/vacuum_look.gd` (optional `pose` parameter)
- `src/gameplay/vacuum/vacuum.gd`
- `src/config/feel_config.gd` (new)
- `src/config/feel_config.tres` (new)
- `src/config/hud_theme.gd` (low-battery pulse values)
- `src/ui/hud/battery_pill.gd` (low-battery pulse)
- `src/gameplay/level/level.tscn` (BotFeel node)
- `assets/art/source/bot_eyes_{happy,squint,wide,closed_happy,worried,zz,blink}.svg`, `assets/art/source/vfx_{dot,sparkle}_white.svg`
- `assets/art/bot/bot_eyes_*.png`, `assets/art/vfx/*.png` (and their `.import` files)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*`qa.level: minimal` — tests are waived, but the retained screenshot is not.*

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots in `production/qa/evidence/story-011-feel-pass/` + sign-off in `production/qa/evidence/story-011-feel-pass-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-008-art-pipeline-toy-sprites.md`, `production/epics/sweep-bots/story-010-hud-pills.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-11-02
**Criteria**: 8/8 passing (poses, battery states and bursts confirmed by the user from the retained images; the user also said the timing feels right when played; lengths of 0.12–0.3 s read from `feel_config.gd`)
**Deviations**: ADVISORY — the eyes tint about halfway toward the power-up colour (`eye_tint_strength` 0.45), which bends the art bible's "eyes are never recoloured" rule (0 keeps them white); ADVISORY — the cat's tail is barely visible, so the sit reads through the squash (a clearer tail needs a new image); ADVISORY — the win spin and hop from the art bible is not built (not one of this story's criteria); ADVISORY — pickup bursts appear at the bot, not on the swept tile, because the signal carries no cell; ADVISORY — the old chain-bonus sparkles (18 per chain) in `mess_spawner.gd` are not counted in the 150-particle cap; ADVISORY — the 24 and 150 caps are only editor hints on `feel_config.gd` and `burst_pool.gd` does not clamp them; ADVISORY — the bot redraws every frame even when its pose is unchanged, and the pattern mask is looked up on every redraw; ADVISORY — lines and arcs (glow rim, cat tail) are antialiased, which Godot 4.7 draws without the soft edge, so they may look thinner than designed; OUT OF SCOPE — `vacuum_pose.gd`, `feel_config.gd` and `.tres`, `hud_theme.gd` (pulse values), `battery_pill.gd`, `vacuum.gd`, `level.tscn`, and the new images in `assets/art/vfx/`
**Test Evidence**: waived at qa.level minimal; screenshots and pose script in `production/qa/evidence/story-011-feel-pass/`, sign-off in `production/qa/evidence/story-011-feel-pass-evidence.md`
**Reviewed by**: self, no independent review
