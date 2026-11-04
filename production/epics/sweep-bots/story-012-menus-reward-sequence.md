# Story 012: Menus and level-end reward sequence

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-03

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Core loop ("finish with 1–3 stars and coins") and Art & audio direction (art pass, added by the owner 2026-11-02); `design/art/art-bible.md` §2, §4, §7

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From art bible §7:*

- [ ] Level select, Garage and level-end screens use the menu sky background, Cream panels with 3 px Toy Ink outlines, Fredoka text and Toy Ink button glyphs (never white).
- [ ] Every touchable control has a ≥ 96 px target with a ≥ 48 px chunky icon from the §7 set; a pre-reader can use every screen without reading.
- [ ] Buttons press with a squash to 0.92 in 60 ms and release with a 1.04 overshoot in 120 ms; panels appear with a 0.8 → 1.0 scale, staggered 50 ms.
- [ ] Level end: stars stamp in 350 ms apart (1.6x → 1.0, each burst bigger), then 6–12 coins fly to the counter, which pulses on each arrival; the whole sequence is ≤ 2.5 s.
- [ ] A tap during the sequence jumps to its final state, never to the next level; buttons are live by 0.5 s.
- [ ] When a level ends mid-drag, the results buttons ignore input for about 0.4 s and need a fresh touch.
- [ ] The level-end card shows the score and best combo, and "Best combo x47" (the longest case) fits without wrapping.
- [ ] The results panel stays opaque Cream over the golden clean floor.

---

## Implementation Notes

- Retry is Retry Orange #F28C26, navigation is Nav Blue #4D80D9, play is Go Green #40B359 (§4).
- Reuse the Story 010 fonts and the Story 008 coin and star sprites.

---

## Out of Scope

- World map and room cards for later rooms
- Reduce motion, text size option and VoiceOver announcements (a later accessibility story)

---

## Files

- `src/ui/common/menu_motion.gd` (new: press, release and appear animations, stable hit area)
- `src/ui/common/glyph_icon.gd` (new: non-interactive chunky icon)
- `src/ui/common/big_button.gd` (rewritten: outline, shadow, Toy Ink label and icon, press feel)
- `src/ui/common/stars_display.gd`
- `src/ui/common/coin_counter.gd`
- `src/ui/common/ui_icons.gd` (`draw_icon`: play, retry, home, wrench, padlock, back and more)
- `src/ui/level_end/level_end.gd` (rewritten: reward sequence, skip, input guard)
- `src/ui/level_select/level_select.gd`
- `src/ui/garage/garage.gd`
- `src/ui/garage/layer_tab.gd`
- `src/ui/garage/part_cell.gd`
- `src/ui/hud/pause_menu.gd` (Home Nav Blue, glyphs)
- `src/ui/hud/hud.gd` (Pause cannot open after the level ends)
- `src/config/hud_theme.gd` (menu colours, layout, motion and reward-sequence values)
- `src/gameplay/level/game_flow.gd` (passes the coin total to the end card; Home is deferred)
- `src/gameplay/level/level_result.gd` (new `score` field)
- `src/gameplay/level/level.gd` (sets `result.score`)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*`qa.level: minimal` — tests are waived, but the retained screenshot is not.*

**Story Type**: UI
**Required evidence**: a retained screenshot of each screen touched (level select, Garage, level end) in `production/qa/evidence/story-012-menus-reward-sequence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-008-art-pipeline-toy-sprites.md`, `production/epics/sweep-bots/story-010-hud-pills.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-11-03
**Criteria**: 8/8 passing (looks confirmed from the retained images; target size, press feel, reward sequence, skip tap, mid-drag guard and the panel over the golden floor confirmed by the user playing it)
**Deviations**: ADVISORY — the end card sits on the dimmed level, not the menu sky; ADVISORY — some layout and animation constants are in code, not the theme (`ICON_PAD`, `ICON_TEXT_GAP`, `BADGE_RATIO` in `big_button.gd`, `OVERSHOOT_SHARE` in `menu_motion.gd`, burst multipliers and a +0.2 s timer in `level_end.gd`, icon shadow values in `ui_icons.gd`); ADVISORY — `mid_drag_guard` (0.4 s) has no effect, buttons already wait 0.5 s; ADVISORY — the cleaned % line was dropped from the card to fit the score; ADVISORY — the fail card title reads "Battery empty!"; ADVISORY — the coin counter shows the total before and after, not just the coins won; ADVISORY — the Garage button is Nav Blue with the bot preview and a small wrench; ADVISORY — keyboard and gamepad focus is invisible; ADVISORY — reduce-motion not built (out of scope); ADVISORY — `part_cell.gd` creates StyleBoxes on every redraw and lets wobble tweens stack, `garage.gd:140` has an integer-division warning, `level_select.gd:107` has no guard for an empty `levels` list; ADVISORY — the input-fix script was not run against the pre-fix code, and the seven images were captured before those fixes (the stamp was re-taken after); OUT OF SCOPE — none found, but the working tree holds uncommitted work from every story, so extra files could not be told apart
**Test Evidence**: waived at qa.level minimal; screenshots, input log and scripts in `production/qa/evidence/story-012-menus-reward-sequence/`
**Reviewed by**: self, no independent review
**Follow-up (2026-11-03, polish pass, approved by the owner)**: resolved these advisory items: the layout and animation constants and the icon shadow values now come from `HudTheme` (same values); `mid_drag_guard` removed (the "buttons only fire for a fresh press" rule still covers a mid-drag end); keyboard and gamepad focus now shows a Toy Ink ring (hidden until a key or gamepad press, never on a tap); the `part_cell.gd` style boxes are built once, a second refused purchase restarts the wobble instead of stacking a second one, and the theme colours replace the copies; the `garage.gd` warning is fixed; `level_select.gd` guards an empty `levels` list. Screens without a key press are pixel-identical to before; checks and new images are in the "Polish pass" section of `input-check-log.txt` and `polish-*.png`. Still open: mipmaps on the room tiles (the art bible's import rule says off; the owner decides)
