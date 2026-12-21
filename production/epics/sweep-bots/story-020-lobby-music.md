# Story 020: Lobby music

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief "Art & audio direction" ("bubblegum chiptune"); owner playtest feedback 2026-11-22 ("there should be lobby music that plays while you wait to select a game")

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] An original, looping "bubblegum chiptune" lobby track (about 20–40 s, no audible seam at the loop point), generated in the project by a tool script the same way `tools/make_sfx.gd` makes the sound effects, and saved under `assets/audio/music/`. No downloaded or brand music (owner decision 2026-11-22).
- [ ] The track plays on the room cards, a room's level list and the Garage, and keeps playing without restarting while the player moves between those screens.
- [ ] Starting a level fades the music out and no lobby music plays during a level. It fades back in when the level select shows again (from the level-end card or Home).
- [ ] The existing sound on/off button mutes and unmutes the music too, and the choice is remembered in the save. With sound off, nothing plays.
- [ ] The music sits under the sound effects. Its volume and fade times come from the sound config, not code.
- [ ] In the web build the music starts after the first tap (the browser autoplay rule) with no errors; the web build is re-exported and checked.

---

## Implementation Notes

- Route music through the existing audio router (screen changes via `GameFlow` signals); gameplay code never calls it.
- Loop the stream natively so there is no gap at the loop point.

---

## Out of Scope

- Music during levels, a separate music volume slider, more than one track

---

## Files

- `tools/make_music.gd` (new: composes the original 32 s chiptune loop)
- `assets/audio/music/lobby_loop.wav`, `lobby_loop.wav.import` (new; forward loop over the whole clip)
- `src/audio/audio_router.gd` (music player: plays on menus and Garage, fades out in levels, follows the sound button; web first-tap restart on release)
- `src/config/sound_config.gd`, `src/config/sound_config.tres` (music stream, volume -9 dB, fade in 1.5 s, fade out 0.8 s)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: tests waived at `qa.level: minimal`; a run result (the music starts on the menus, stops in a level, returns after, mutes with the sound button), confirmed by the owner listening
**Status**: Evidence retained: `production/qa/evidence/story-020-lobby-music/` (scripted run log and stamp); owner listened and confirmed 2026-12-21

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-007-placeholder-sound-set.md`, `production/epics/sweep-bots/story-015-rooms-and-unlocks.md`
- Unlocks: none

## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 6/6 passing (none deferred)
**Deviations**: None. Owner confirmed by listening: loop, screen-to-screen playback, fades, sound button and volume. The web build was checked in a desktop browser pane only; iPhone Safari and Android phones are untested.
**Test Evidence**: waived at qa.level minimal; run log and stamp in `production/qa/evidence/story-020-lobby-music/`
**Reviewed by**: self, no independent review
