# Evidence: Story 007 — Original placeholder sound set

**Story**: `production/epics/sweep-bots/story-007-placeholder-sound-set.md`
**Type**: Visual/Feel
**Screenshots and log**: `production/qa/evidence/story-007-placeholder-sound-set/`
**Recording of the capture run**: `production/qa/evidence/story-007-placeholder-sound-set/capture-audio.wav`

## How to check

Listen to `capture-audio.wav` (about 16 s), or play the game with the sound on and
the sound button on the level select switched on. Tick a row below as `[x] Approved`
only when you have heard it yourself. Leave a row unticked, or write what is wrong in
Notes, if it is not right.

## What the capture run played

- Level start: `power_on` once
- Five slurps in a combo at pitch 1.00, 1.06, 1.12, 1.18, 1.24, then a slurp back at 1.00 after the combo reset
- One wall `bump` (a second one inside the 0.25 s cooldown is dropped)
- One `power_up`, one `dock` and one `level_clear`
- While muted: nothing plays

## Sign-off

| # | Check | Sign-off |
|---|-------|----------|
| 1 | All six sounds are heard at the right moments: power-on at level start, bump on a wall, slurp on each mess pickup, power-up on pickup, dock on reaching the dock, level clear on a win | [x] Approved |
| 2 | The slurp rises in pitch as the combo grows and drops back to the base pitch after the combo resets | [x] Approved |
| 3 | The sounds are original: none sounds like a real brand's jingle or tone, and none uses a sample | [x] Approved |
| 4 | The sound button on the level select mutes all game audio when off and restores it when on, including after closing and reopening the game | [x] Approved |

**Signed off by**: Blal Mangat
**Date**: 2026-11-02
**Notes**: Signed in chat on 2026-11-02 after listening: all four checks answered "Yes — passes".
