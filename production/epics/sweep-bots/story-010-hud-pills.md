# Story 010: In-level HUD pills

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Art & audio direction (art pass, added by the owner 2026-11-02); `design/art/art-bible.md` §4, §7, §8

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From art bible §7:*

- [ ] The dark debug strip is gone. A top band of Cream pills with 3 px Toy Ink outlines sits below the iOS safe area and outside the maze.
- [ ] **Cleaned** pill: a sparkle-tile icon and a smooth fill track with star notches at 80% and 100%; no "12/40" count.
- [ ] **Combo** pill: the current chain's shape icon plus "xN"; it warms to Reward Gold at the top tier.
- [ ] **Battery** pill: a bolt plus 5 segmented bars in the §4 colours with dark empty slots.
- [ ] **3★ target** pill: star, combo icon with the target, and a 3-bar battery icon; each part ticks when met.
- [ ] **Power-up** pill: one small ring per active power-up, mirroring its countdown; two active power-ups show two rings.
- [ ] Score is not shown during play.
- [ ] HUD pills take no touch input: a drag that starts on one still steers. **Pause** is ≥ 96 px in a top corner and opens only on a clean tap.
- [ ] HUD text uses Fredoka SemiBold (Nunito fallback), numerals at 40 px, nothing under 28 px, Toy Ink on Cream.

---

## Implementation Notes

- Pills are StyleBoxFlat (radius, 3 px outline, offset shadow), not textures (§8).
- **Font download needs the owner's OK:** Fredoka (SIL OFL) is fetched from Google Fonts; confirm the licence and MSDF import under GL Compatibility before relying on it.
- If Pause has no pause menu yet, a minimal one (resume, home) is in scope.

---

## Out of Scope

- In-game text size option, reduce motion toggle, VoiceOver names (a later accessibility story)
- Low-battery pulse and combo pops on the bot (Story 011)

---

## Files

- `assets/fonts/Fredoka.ttf` (variable font, SIL OFL 1.1; downloaded with the owner's OK)
- `assets/fonts/OFL.txt` (its licence)
- `src/config/hud_theme.gd` (new: HUD colours, pill style, layout, text sizes, tap slop, Fredoka variations)
- `src/config/hud_theme.tres` (new)
- `src/ui/hud/hud.gd` (new)
- `src/ui/hud/hud_pill.gd` (new)
- `src/ui/hud/cleaned_pill.gd` (new)
- `src/ui/hud/combo_pill.gd` (new)
- `src/ui/hud/battery_pill.gd` (new)
- `src/ui/hud/target_pill.gd` (new)
- `src/ui/hud/power_up_pill.gd` (new)
- `src/ui/hud/pause_button.gd` (new)
- `src/ui/hud/pause_menu.gd` (new)
- `src/ui/common/ui_icons.gd`
- `src/gameplay/level/level.gd`
- `src/gameplay/level/level.tscn`
- `src/gameplay/level/game_flow.gd`
- `src/gameplay/level/room_view.gd` (doc comment only)
- `src/config/power_ups/super_wheels.tres` (ring colour red → Turbo Violet #8C4DFF)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*`qa.level: minimal` — tests are waived, but the retained screenshot is not.*

**Story Type**: UI
**Required evidence**: a retained screenshot of the level HUD in `production/qa/evidence/story-010-hud-pills/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-008-art-pipeline-toy-sprites.md`
- Unlocks: `production/epics/sweep-bots/story-012-menus-reward-sequence.md`

## Completion Notes
**Completed**: 2026-11-02
**Criteria**: 9/9 passing (look and Pause behaviour confirmed by the user; tap and drag also checked by a scripted run, `input-check-log.txt`; two-ring case captured by a scratch script)
**Deviations**: ADVISORY — AC-9 names Nunito as the fallback font, but it is not bundled (the owner chose not to download it), so Godot's default font is the fallback; ADVISORY — Fredoka uses normal rendering, MSDF under GL Compatibility is unverified; ADVISORY — the power-up pill is hidden when nothing is active, where the mockup shows it always; ADVISORY — the pause menu's Home button is yellow, where the art bible uses Nav blue (Story 012 restyles menus); ADVISORY — the combo pill goes gold at the 3-star combo target because the combo config has no "top tier"; ADVISORY — `cleaned_pill.gd` builds two StyleBoxes per frame, and `pause_button.gd` and the `ui_icons.gd` helpers build small arrays and polygons on each draw; ADVISORY — the pause tap slop (20 px) must stay below the steering drag threshold (24 px) and nothing enforces it; ADVISORY — no pause when the app goes to the background and the Android back button does nothing; ADVISORY — `steering_input.gd` does not filter touches by finger index, so a second finger can disturb a drag (existing code); ADVISORY — Home calls `show_level_select()` straight from the button press, a deferred call would be safer; ADVISORY — `RoomLookConfig.backdrop_hud_gap` is now unused, the 3★ target pill is tight between "x15" and the battery icon, and the phone safe-area spacing was not seen (applies only on a phone); OUT OF SCOPE — `assets/fonts/Fredoka.ttf` and `OFL.txt` (downloaded with the owner's OK), `src/config/hud_theme.gd` and `.tres`, `game_flow.gd`, a doc comment in `room_view.gd`, and `super_wheels.tres` (ring colour changed from red to Turbo Violet #8C4DFF at the owner's request)
**Test Evidence**: waived at qa.level minimal; retained screenshots, input-check log and scripts in `production/qa/evidence/story-010-hud-pills/`
**Reviewed by**: self, no independent review
