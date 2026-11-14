# Game Brief: Sweep Bots!

**One-sentence pitch:** Steer your own customized robot vacuum through messy-room mazes, slurp up colour-matched mess for sparkly combos, dodge the cat, and recharge at the dock.

## Core loop
- Pick a room, then steer the bot through the maze, slurping up all the mess.
- Chain same-colour pickups into combos, grab timed power-ups, and dodge pets.
- Finish with 1–3 stars and coins.
- Spend coins in the Garage on parts, paint and sound packs, then play the next room.

## Player goal & fail state — what "working" looks like
- **Goal:** clear all the mess in the room. Stars: 1★ at 80% cleaned, 2★ at 100%, 3★ at 100% plus the combo and battery target.
- **Fail:** the battery runs out (it drains slowly; docking mid-level recharges it), or the cat catches you twice. The first catch is a warning: the bot blinks and is safe for a moment, and the HUD shows the paws left. Catches cost no battery. (Owner change, 2026-11-03; the bot and cat were also slowed for young players.)

## MVP — what must exist to be the game
1. Grid steering: swipe or joystick, glide along tiles, auto-bump turn on walls.
2. Coloured mess pickup with a combo meter. Each colour has a distinct shape and the slurp pitch rises with the combo.
3. Battery, dock recharge, and one wandering pet hazard.
4. Super Wheels and Dual Brushes power-ups: timed, with a ring countdown, and values in config.
5. Data-driven `.tres` levels, stars and scoring: 3 Kitchen layouts.
6. Garage: swatch colour picker, a few paint patterns, and local save.
7. Original placeholder sound set: power-on, bump, slurp, power-up, dock and level clear.

## Phase 2 — owner change, 2026-11-05
The MVP is built (stories 001–012). The owner found steering hard for kids and wants rooms to advance through:
1. A fixed round steering pad at the bottom of the play screen (swipes still work).
2. Open-plan rooms: wider paths, fewer walls and dead ends, gentlest in early levels.
3. Three rooms of 6 levels each (18): Kitchen, Living Room, Kids' Room. Later rooms unlock with stars.
4. Later levels get harder with bigger rooms and more mess, socks (tangle) and spills (slide), a dog as a second pet, and doors opened by switches.
Stories 013–019 in `production/epics/sweep-bots/`.

## Out of scope — not building this
- Ads, age gate, parental gate and iOS export (after the vertical slice)
- A world map screen and rooms after the Kids' Room (launch target is 36 levels)
- Super Suction, Mop Mode, Docking Charge and Pet Treat power-ups
- Cables and other hazards beyond socks and spills
- Extra sound packs, accounts, social features, in-app purchases

## Build order
1. Steering, mess pickup and combos in one room. This is the riskiest, fun-defining part.
2. Super Wheels and Dual Brushes, to test whether power-ups feel good.
3. Battery, dock and pet.
4. Data-driven levels and stars (3 layouts).
5. Garage and save.
6. Sound pass.

---
**Who it's for / what they feel:** Kids and families who love robot vacuums, playing 60–120 s rounds with one finger. They should feel clever and satisfied as each room goes from messy to clean.

**Art & audio direction:** Bright candy-colour top-down art on muted pastel floors, with a shape and colour pair for every mess type. Original robot-vacuum-style sounds (no brand tones or names) and bubblegum chiptune. No brand logos.

**Reference game:** Pac-Man's maze-clearing loop. The MVP keeps clearing all the pickups while dodging a chaser, with no ghost AI or fruit.
