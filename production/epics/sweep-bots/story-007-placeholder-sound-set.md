# Story 007: Original placeholder sound set

> **Epic**: Sweep Bots! MVP
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: [set by /dev-story when implementation begins]

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature 7

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md`, MVP feature 7 and Art & audio direction:*

- [ ] Sounds play for: power-on (level start), wall bump, dirt slurp, power-up pickup, docking, and level clear.
- [ ] The slurp's pitch rises with the current combo count and resets when the combo resets.
- [ ] Every sound is original (generated or made for this game); none samples or imitates a real brand's tones, and no brand names appear in file names.
- [ ] Sounds are triggered by gameplay signals, not by gameplay code calling audio directly.
- [ ] A sound on/off setting mutes all game audio.
- [ ] Sound-to-event mapping and pitch step per combo come from config, not code.

---

## Implementation Notes

- An audio router listens to the signals from Stories 001–005 and plays from an event→stream config.
- Placeholder synth tones are fine; the full sound packs come later.

---

## Out of Scope

- Extra sound packs (Classic Beeps, Retro Arcade, etc.), music, battery-low and "uh-oh" stuck sounds

---

## Files

- `src/audio/audio_router.gd`
- `src/config/sound_config.gd` (+ `.tres` instance)
- `assets/audio/sfx/*.wav`
- `production/qa/evidence/placeholder-sound-set-evidence.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*`qa.level: minimal` — tests are waived, but the retained screenshot is not.*

**Story Type**: Visual/Feel
**Required evidence**: a retained screenshot in `production/qa/evidence/` + sign-off in `production/qa/evidence/placeholder-sound-set-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-002-mess-pickup-combo.md`, `production/epics/sweep-bots/story-003-power-ups.md`
- Unlocks: None
