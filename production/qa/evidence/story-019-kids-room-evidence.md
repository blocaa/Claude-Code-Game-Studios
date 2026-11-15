# Evidence: Story 019 — Kids' Room (look and 6 levels)

**Story**: `production/epics/sweep-bots/story-019-kids-room.md`
**Type**: Visual/Feel
**Screenshots**: `production/qa/evidence/story-019-kids-room/`

## How to check

Open the images in the folder above. Tick a row as `[x] Approved` only when you have
looked at it yourself. Leave it unticked, or write what is wrong in Notes, if it is not right.

## What the images show

- `01-room-cards-all-three-rooms.png`: the room cards with all three rooms open (an in-memory profile at 27 stars); the Kids' Room card shows 0 / 18 and there is no "Coming soon" card
- `02-kids-room-level-list.png`: the Kids' Room level list (top: Kids' Room 1–3)
- `03-` … `08-kids_0N-start.png`: each Kids level at the start
- `09-` … `14-kids_0N-end-card.png`: each level played by the test bot to the level-end card with the pets active (the bot does not dodge, so a "Caught by the cat/dog" card also counts as reaching the end)
- No `15-`: the numbering mirrors story 018, where 15 was the last end card; there are only six end cards here (09–14), and 16 starts the close-ups
- `16-` … `19-closeup-*-2x.png`: Kids' Room 6 at the start, cut into four quarters and zoomed 2x: every mess type, the bot, the cat, the dog, socks, puddles, all three door colours and their switches on the carpet
- `20-` … `25-kids_0N-solver-win-card.png`: each level won with 3 stars by the solver bot (pets frozen, so it only shows that a 3-star clean is possible: 100% clean, combo and battery targets met)
- `26-` … `31-level-select-<room>-{top,bottom}.png`: each room's level list, top and scrolled to the bottom: 6 + 6 + 6 = 18 levels
- `check-log.txt`: level check output, both bot runs and the level-select counts; `*-script.gd.txt`: the capture scripts

## Sign-off

| # | Check | Sign-off |
|---|-------|----------|
| 1 | The Kids' Room reads as a third distinct room: soft sky-blue carpet with faint puzzle-mat seams, lilac walls, peach surroundings, and faint bed, toy box, desk and bookshelf symbols on the walls | [x] Approved |
| 2 | Every mess type, the bot, the cat, the dog, the socks, the puddles and the doors/switches stay easy to see on the carpet | [x] Approved |
| 3 | The level select shows all 18 levels (6 per room) and no "Coming soon" card | [x] Approved |

**Signed off by**: Blal Mangat (owner)
**Date**: 2026-11-15
**Notes**: Owner also played Kids' Room levels with live pets: they play to the end card and 3 stars feels winnable.
