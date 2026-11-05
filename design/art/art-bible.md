# Art Bible: Sweep Bots!

> **Status**: Approved (by the owner, section by section, 2026-11-02)
> **Owned By**: art-director
> **Last Updated**: 2026-11-02
> **Art Director Sign-Off (AD-ART-BIBLE)**: SKIPPED 2026-11-02 — solo mode

`/art-bible` writes these nine sections in this order and replaces each
section's `[To be designed]` line as that section is approved. A section still
holding its placeholder is incomplete; a later run fills only those.

## 1. Visual Identity Statement

**Rule:** *Mess pops, clean calms, the bot shines.* When a choice is unclear,
pick whatever makes the mess more tempting to collect, the cleaned floor more
rewarding to see, and the player's robot the most polished thing on screen.

**Principles**

- **Mess pops, room recedes.** Pickups are the only fully saturated, glossy
  things in the play space. Floors, walls and furniture stay muted pastel and
  matte. Every mess type keeps its shape-and-colour pair, so colour is never
  the only cue.
  - *Test:* when the contrast or saturation between a pickup and its
    surroundings is unclear, make the pickup brighter and glossier and tone the
    surroundings down.
  - *Serves:* pitch, "slurp up colour-matched mess".
- **Clean is the payoff.** A cleaned tile looks visibly fresher than a dirty
  one: a soft sheen, a short sparkle trail, a lighter floor tone. The room's
  change from messy to clean is the main thing the player sees and is rewarded
  by.
  - *Test:* when deciding where to spend effects or detail, spend it on making
    progress readable, not on background decoration.
  - *Serves:* "satisfied as each room goes from messy to clean".
- **Chunky glossy toy.** The vacuum, cat, dock and UI use big rounded shapes,
  one soft highlight and thick clean edges, so a child can read them at a
  glance on a phone. The cat is soft and cheeky, never threatening.
  - *Test:* when choosing between fine detail and a bolder, rounder outline,
    choose the outline.
  - *Serves:* "your own customized robot vacuum"; kids playing one-finger
    rounds.

**From the references, take** the polish layer: glossy highlights,
squash-and-stretch feedback, burst particles, rewards that get bigger as
combos build, and chunky touch-sized UI.

**Avoid:** candy, jewel or fruit-shaped pickups, slash or splatter trails,
striped or wooden board frames, the references' mascot styles, logo lettering
and screen layouts. Our shapes come only from household mess and robot-vacuum
hardware.

## 2. Mood & Atmosphere

**Global:** one key light, top-left, in every state. Highlights sit top-left
and a soft Toy Ink shadow falls down-right. States differ in temperature,
contrast and energy; the light direction never changes.

**Home / level select**: *"Which room shall we clean?"*
- Light: warm, soft morning light, low contrast. Sky backdrop, cream cards.
- Descriptors: sunny, cosy, inviting, tidy.
- Energy: low to medium. Idle loops only (gentle bob, a glint on starred cards).
- Mood carrier: the room cards. Uncleared rooms show scattered mess; cleared
  rooms gleam with their stars.

**Garage**: *"This bot is mine."*
- Light: cooler, dimmer workshop backdrop with one warm spotlight pool on the
  bot. The highest local contrast in the game, all of it on the bot.
- Descriptors: showroom, proud, crafty, shiny.
- Energy: medium, focused. Bursts only on buy or apply.
- Mood carrier: the spotlight stage; a gloss highlight sweeps across the bot on
  every paint change.

**In-level play**: *"Busy, clever, satisfying."*
- Light: even, flat daylight over the whole maze, no dark corners. Room tone
  follows the §4 temperature rules. Low contrast in the room, high on the mess
  and the bot.
- Descriptors: bright, bustling, tactile, playful.
- Energy: high and rising. Burst size, sparkle density and slurp pitch climb
  with the combo.
- Mood carrier: the clean trail; tiles behind the bot turn lighter and glint.
- Power-up active: the bot gets a rim glow in the power-up's colour.
- Low battery: the HUD battery pulses and the bot shows worried eyes (§7).
  The room never darkens or turns red.

**Level clear**: *"Ta-da! Look how clean!"*
- Light: the warmest, brightest state. The whole floor snaps to its clean tone
  with a golden glow from the top-left. The overlay behind the results panel is
  warm, not dark.
- Descriptors: triumphant, sparkling, golden, generous.
- Energy: peak, then settle. Stars stamp in, coins fountain, then the panel
  goes calm.
- Mood carrier: the stars stamping in one at a time, each with a bigger burst.

**Battery empty**: *"Uh-oh! So close. Again?"*
- Light: cool, soft, low contrast. The room desaturates about 40% under a light
  Toy Ink veil (about 35% opacity). No red flood, no vignette, no screen shake.
- Descriptors: gentle, sheepish, comic, hopeful.
- Energy: a short dip (1 s or less), then the eye goes to the warm Retry button.
- Mood carrier: the bot's sleepy power-down: a droopy squash, eyes turn to
  "zz". A kept 1★ still glows gold.

**Distinctness:** Home warm and soft · Garage cool with a spotlight · Play
neutral, even, bright · Clear warm, golden, peak energy · Battery empty cool,
dim, soft.

## 3. Shape Language

**Silhouette rule:** every archetype is recognisable as a flat Toy Ink
silhouette at 24 px (one tile on a phone thumbnail). One shape family and one
distinguishing trait each.

- **Bot (hero):** a circle about 90% of a tile, the largest and glossiest thing
  in play. *Trait:* a front bumper arc and sensor "eyes" facing the way it
  moves, the only directional shape in play. Side-brush tufts at the front
  corners.
- **Cat (hazard):** a soft bean-shaped body with a curled tail. *Trait:* two
  rounded-triangle ears, the only points on any moving shape. No claws, teeth
  or slit pupils; big round eyes.
- **Dock (safe spot):** a rounded-square pad, always attached to a wall, never
  moving. *Trait:* a lightning-bolt icon and a slow pulse ring.
- **Mess (secondary):** small primitives, 25–35% of a tile, each with a 2 px
  Toy Ink outline and one gloss dot. The existing pairs stay: crumbs circles,
  glitter diamonds, popcorn stars, dust bunnies hexagons, toy bricks rounded
  squares (colour change in §4).
  - Popcorn is drawn as a puffy five-lobe star, so it never reads as the crisp
    UI rating star.
  - Crumbs are small solid dots, so they stay clearly different from coins.
- **Coin:** a larger rimmed disc with a stamped mark. *Trait:* a looping
  spin-flip (horizontal squash). The only rimmed circle in play.
- **Power-ups:** vacuum-hardware icons inside a white halo, bobbing. Super
  Wheels is a treaded wheel; Dual Brushes is two crossed brush pinwheels.
  *Trait:* the halo and the bob; mess never bobs.

**Environment geometry**
- Everything sits on the grid as rectangles. Walls are thick and low with
  rounded outer corners (radius about 20% of a tile). No diagonals, no sharp
  corners: walls read as soft toy blocks.
- Furniture is matte rounded rectangles seen from above, one value step from
  the floor.
- Figure and ground: straight edges mean "room"; curves and primitives mean
  "play" (anything collected or moving).

**UI shape grammar** (UI echoes the toy, not the maze)
- Pill buttons and rounded-square panels with a 3 px Toy Ink outline, one
  top-left highlight and a shadow down-right. Buttons squash on press and
  overshoot on appear.
- One fixed meaning per shape: circles mean time (power-up ring); segmented
  rounded bars mean energy (battery); crisp five-point stars mean rating only.
- No UI element uses a mess shape as decoration.

**Visual weight, highest to lowest:** bot, cat, mess and power-ups, dock,
furniture, walls, floor. The HUD sits in compact pills at the screen edges,
outside the maze.

## 4. Color System

**Primary palette**

| Name | Hex | Meaning |
|---|---|---|
| Toy Ink | #33264D | Every outline, all text, shadows at 18% opacity. Structure. |
| Cloud White | #FFFFFF | UI panels, pills and cards (replaces Cream #FAF2D9; the code name `cream` is kept). Clean, "tidy". |
| Kitchen Sand | #F0E2C8 | Dirty floor. Room base colour, set per room (replaces Kitchen Oat #E2D8C4). |
| Clean White | #FFFFFF + white sparkles | Cleaned floor (replaces Clean Sheen #F3FBF7). Progress. |
| Warm Taupe | #B3A595 | Kitchen walls: raised toy blocks with a darker front face (replaces slate #404D73). |

*Owner change, 2026-11-04: the owner found the old look muddy ("the colours don't pop").
Research on young children's colour preference (bright, light, warm colours draw
4–7-year-olds more than dark or muted ones; very loud saturation does not help) led to a
lighter floor, white cards, a brighter sky and stronger buttons. The owner tried orange
walls, chose neutral warm taupe instead, and chose 2D with depth (raised blocks) over 3D.*
| Reward Gold | #FFC21A, rim #B86B00 | Coins, stars, top combo tier. Earned. |
| Danger Red | #F23326 | Last battery bar, denied purchase. HUD only. |
| Go Green | #40B359 | Play/Next button, full battery. HUD and UI only. |

**Mess set** (play space only, saturated and glossy)
- Pink crumbs #FF59A6, circle
- Blue glitter #3373FF, diamond
- Yellow popcorn #FFE01A, puffy star
- Green dust bunny #33BF4D, hexagon
- Toy brick: three stripes of #FF59A6, #FFE01A and #3373FF on a rounded square
  (replaces plain purple #A64DE6, which clashed with the cat, was the weakest
  hue under protan and tritan vision, and blocked violet for Super Wheels).
  *Open (gameplay):* which colour a striped brick counts as for a same-colour
  combo chain; `MessType.color` holds one value.
- Coin: Reward Gold with its rim.

**Semantic rules**
- Danger: red only for the last battery bar and denied purchases. Never in the
  play space.
- Reward: gold only for things the player earns.
- Battery: #33CC4D, then amber #FF8C1A (replaces #FFB31A, which nearly matched
  Reward Gold; joins the Retry orange #F28C26 in one "careful" family), then
  #F23326, with bars disappearing as it drains.
- Power-ups: one colour per power-up, identical on its halo, HUD ring and the
  bot's rim glow. Dual Brushes cyan #1AD9F2. Super Wheels Turbo Violet #8C4DFF
  (replaces red #F22633, so red means only danger).
- Clean and progress: shown by a lighter floor and white sparkles, never by a
  hue.
- Cat: matte lilac-grey #8C7FA0 (replaces #805999); pink #FF99BF only on the
  nose and inner ears.
- Dock: Cream pad with a Toy Ink rim, Go Green bolt and pulse (replaces the
  green pad #33B866, a tile-sized green block beside green dust bunnies).

**Per-room temperature**
- Floors: saturation ≤ 20%, value ≥ 82%. Walls: neutral, saturation ≤ 30%,
  and set apart from the floor by their darker front face and shadow, not by a
  dark value (the old ≤ 45% rule was dropped on 2026-11-04). A cleaned tile is
  about 6% lighter and pure white.
- Kitchen: warm sand floor framed by warm taupe walls #B3A595.
- Later rooms alternate temperature (e.g. sage Living Room, sky-blue Kids'
  Room). No floor takes a mess hue as its main hue.
- §2 mood states shift temperature with full-screen overlays only; the palette
  stays the same.

**UI palette and divergence**
- Menus and play backdrop: Sky #8ADBFF (was #B8DEF2), Cloud White cards, Toy
  Ink text.
- Buttons: Go Green #2FCB5A (was #40B359), Retry Orange #FF8A1F (was
  #F28C26), Nav Blue #3D8BFF (was #4D80D9). Focus ring: Toy Ink (story 012).
- No button is filled with a mess-set colour, so no button looks like a
  pickup. Garage swatches are the one exception.

**Colourblind safety**

| Pair | Can fail for | Backup |
|---|---|---|
| Pink crumbs / Danger Red | protan, deutan | Separate layers (play space vs HUD); circle vs empty bar with "!" icon; low-battery chirp |
| Green dust / battery green / dock | anyone, at a glance | Hexagon vs bar count; dock bolt icon, wall-attached, chime |
| Battery green / amber / red | deutan, protan | Bars disappear; 1-bar icon pulses; beep at amber and red |
| Popcorn / coin | anyone at 24 px; tritan | Puffy star vs rimmed spinning disc; coin "ching" |
| Blue glitter / Turbo Violet / Dual Brushes cyan | tritan, protan | Diamond vs halo, icon and bob; power-up jingle |
| Combo chain colour | anyone | Combo meter shows the chain's shape icon, not only its colour |

**Check:** view every screenshot through deutan, protan and tritan simulation.
The Toy Ink outline on every pickup is what keeps popcorn visible on an oat
floor; without it, it fails.

## 5. Character Design Direction

**Bot archetype:** a chunky, proud toy robot vacuum: a circle with a front
bumper arc, a sensor dome with two LED eyes, and side-brush tufts. It turns to
face the way it moves.

**Custom colours must always read**
- Layers bottom to top: body, pattern (tone colour), bumper, dome, decal.
  Three fixed overlays sit on top of every combination: a 3 px Toy Ink
  outline, one white highlight at the top-left, an 18% Toy Ink shadow
  down-right.
- Eyes are never recoloured: white LEDs with Toy Ink pupils. They carry both
  feeling and direction.
- A 2 px Toy Ink inner line separates the bumper and dome from the body, so
  they still read as parts when all three share a colour.
- Patterns stay on the body, never on the bumper or dome. Pattern stars have
  rounded points (not the rating star); pattern dots have no outline (not
  crumbs).
- No body swatch may sit within 10% value of any room floor, or close to cat
  lilac #8C7FA0. *To check:* the current body swatches in
  `src/config/parts_catalog.tres` against this rule.
- *Owner change, 2026-11-05 (more colours):* 4 bought colours per part, one
  more row of four on each Garage tab (12 per part). Body: Teal #1FB5AD, Lime
  #8BD13A, Coral #FF6F61, Berry #C2187A. Bumper: Orange, Purple, Teal, Lime.
  Eyes: Blue, Green, Teal, Coral. Bolt: Gold, Orange, Teal, Lime. Pattern
  colour: Orange, Teal, Lime, Coral. 10–35 coins. No lilac or sand-light
  body colours were added.

**Telling things apart** (shape and motion, never colour alone)
- Bot: biggest and glossiest, eyes point forward, glides tile to tile.
- Cat: matte, ears and tail, wanders with pauses and sits.
- Dock: never moves, fixed to a wall, bolt icon and pulse ring.
- Mess: small, outlined, completely still.
- Power-ups: white halo and a bob. Coins: rimmed disc with a spin-flip.

**Expression** (squash and stretch plus the eyes, 0.1–0.3 s)
- Pickup: a small squash pulse; eyes go ^ ^ on combo steps.
- Bump: squashes flat against the wall, eyes squint.
- Cat catch: the bot hops back and wobbles with wide O eyes. The cat sits,
  ears up, tail flicks, "oops". It never pounces or swipes.
- Dock: settles with a squash, eyes close happily, the bolt pulses.
- Power-up: a stretch pop; eyes and rim glow take the power-up's colour. On
  expiry the glow flickers off and the bot blinks.
- Battery empty: droopy squash with "zz" eyes (§2).
- Win: a spin and a hop, eyes ^ ^.

**Detail at 48 px / 24 px**
- Survives at 24 px: silhouette, outline, bumper arc, eye direction, cat ears,
  dock bolt.
- 48 px only: patterns, decal, brush tufts, cat nose.
- Never drawn: seams, buttons, whiskers, any text on the bot.

## 6. Environment Design Language

**Architecture: a toy-block family home**
- Collision sets the look. Anything that blocks the bot is a raised wall
  block with a front face: counters, cabinets, fridge, oven, island. Anything
  the bot drives over is flat and stays one value step off the floor: rugs,
  mats. Nothing in between.
- Walls are warm taupe #B3A595 toy blocks (was slate #404D73): a lighter
  worktop strip along the top-left edge, a darker front face (1/6 of a tile)
  wherever floor lies below the block, and the 18% shadow down-right. The
  front face is what makes the 2D maze read as raised (owner choice
  2026-11-04: 2D with depth, not 3D).
- An appliance is a wall block with one faint symbol (hob rings, sink, fridge
  handle), at most one value step from the wall colour.
- Tidy home: everything square and lined up. The mess is the only disorder.
- *Open (gameplay):* whether the bot can drive under tables. The art follows
  collision, so a table is drawn either as a wall or as a floor footprint.

**Texture: flat vector with a soft gradient**
- Why: it stays sharp when 540x960 is scaled 2x or 3x, it is cheap in GL
  Compatibility, and it fits the glossy toy look. Pixel art breaks at
  non-integer scales and on round shapes; a painted look adds noise that hides
  the mess.
- Floors: flat colour with tile seams at ≤ 3% contrast, in large squares or
  planks. Never a checker floor (a checker-pattern bot would vanish on it).
- Gradients follow the top-left light only, ≤ 8% value range. No noise or
  grain.

**Decoration density**
- Never put a small object on a floor tile; it would read as mess.
- Decoration goes on wall tops and outside the maze edge, at most one per four
  wall tiles.
- At most one rug per room: rectangular, saturation ≤ 20%.
- Decoration never uses a mess colour or a mess shape.

**Storytelling: messy to clean**
- Kitchen cues: counters, hob, sink, fridge, a sand tile floor.
- Dirty tile: Kitchen Sand with faint scuff marks (≤ 6%). Cleaned tile: scuffs
  gone, pure Clean White, one sparkle, then an occasional glint.
- Level clear: the whole floor turns clean (§2).

**Characters read against the room**
- Floor texture ≤ 3% contrast and raised walls with a front face; characters have a 3 px
  outline and mid values (cat about 63%), so they read against both.
- Test the busiest level in grayscale and as a 24 px thumbnail. If a
  character's edge gets lost, remove room detail; never make the character
  heavier.

## 7. UI/HUD Visual Direction

**Diegetic vs screen-space**
- On the bot: power-up countdown rings (circle = time), combo step pops ("x5"
  rising from the bot, 0.4 s), the sparkle trail, and worried eyes at low
  battery. Nothing else goes on the bot.
- Screen-edge pills replace the debug text. They sit in a top band below the
  iOS safe area (the bottom ~45% is thumb territory). Cream, 3 px Toy Ink
  outline, outside the maze:
  - **Cleaned:** sparkle-tile icon plus a smooth (unsegmented) fill track with
    star notches at 80% (1★) and 100% (2★). Never a "12/40" count.
  - **Combo:** the chain's shape icon plus "x5"; the pill warms to Reward Gold
    at the top tier.
  - **Battery:** a bolt plus 5 segmented bars (§4 colours), Toy Ink outlines
    and dark empty slots (amber and green alone fail 3:1 on Cream).
  - **3★ target:** a crisp star plus the combo icon "x15" plus a 3-bar battery
    icon; each ticks when met.
  - **Power-ups:** each active timer is mirrored as a small ring in a pill; two
    active power-ups show two rings side by side.
- HUD pills take no touch input; drags pass through to steering. The one
  touchable control in play is **Pause**, ≥ 96 px in a top corner, triggered
  only by a clean tap (a drag that starts on it still steers).
- The dark grey strip goes. **Score is shown only on the level-end card**, not
  during play.

**Typography**
- Display font **Fredoka** (SIL OFL, variable 300–700); fallback **Nunito**
  (OFL). Godot's default font for debug only. *To confirm:* licences before
  bundling, and MSDF import in GL Compatibility (technical-artist).
- Weights: SemiBold 600 for labels and numbers, Bold 700 for titles.
- Sizes (logical px): title 56 · card header 40 · HUD numerals 40 · button
  labels 32 · **minimum 28**.
- Text always sits on solid Cream with Toy Ink fill, never bare over the maze.
  Button glyphs and text are Toy Ink, not white (white is ~2.5–2.7:1 on Go
  Green and Retry Orange; Toy Ink is ~5:1).
- In-game text size option 100–150% (stands in for iOS Dynamic Type); every
  layout must survive 150%.

**Iconography**
- Filled and chunky: 3 px Toy Ink outline (2 px under 32 px), one white
  highlight at the top-left, 18% shadow down-right.
- Icons are at least 48 px inside a target of at least 96 px. The 96 px rule
  applies to everything that can be touched; readout pills may be smaller.
- No mess shapes in icons. Set: play, retry arrow, home, wrench (Garage),
  padlock, coin, star, bolt, speaker, back arrow, pause.

**No reading required (pre-readers)**
- Applies to every interactive element and every in-level readout: meaning
  comes from icon, colour and shape.
- Allowed text: digits (prices, %, combo) always next to an icon; an optional
  small label under a results button; decorative titles ("Clean!") that only
  repeat what the stars show. Words only on parent-facing screens (settings).
- *Owner change, 2026-11-05 (Garage clarity):* each Garage tab also carries
  one short word (Body, Bumper, Eyes, Bolt, Pattern) under a close-up of its
  part. The picture still carries the meaning; the word helps early readers
  and parents. Every Garage choice is a close-up of the bot already wearing
  it, and the big bot rings and points at the part being changed.

**Animation feel**
- Press: squash to 0.92 in 60 ms (ease-out), release with a 1.04 overshoot back
  to 1.0 in 120 ms (back-out).
- Appear: scale 0.8 → 1.0 in 220 ms (back-out), staggered 50 ms. The hit area
  is the final size from the first frame; only the visuals animate.
- Count-ups: 0.6–1.0 s, ease-out cubic.
- Star stamp: 1.6x → 1.0 in 180 ms (ease-in slam), squash bounce and burst;
  350 ms apart, each burst bigger.
- Coin fountain: 6–12 coins arc out, then fly to the counter in 0.5 s
  (ease-in), 40 ms apart; the counter pulses on each arrival.
- The whole stars-plus-coins sequence is ≤ 2.5 s. A tap anywhere jumps to the
  final state, never straight to the next level. Buttons are live by 0.5 s.
- When a level ends mid-drag, results buttons ignore input for ~0.4 s and need
  a fresh touch-down.
- Combo bursts have a capped spread and never draw over the HUD.
- On level clear the results panel stays opaque Cream over the golden floor.
- Low battery: the last bar pulses on a 0.8 s sine (≤ 2 Hz, no flashing), with
  worried bot eyes and a beep.
- Reduce motion follows the iOS setting plus an in-game toggle: 150 ms fades
  replace scale and movement, the stamp becomes a fade plus a static glow, the
  fountain becomes a count-up only, pulses become a steady "!" badge.

**Accessibility**
- Every button has an accessible name for VoiceOver (Godot AccessKit);
  results are announced ("2 stars, 14 coins").

**Decided conflicts (2026-11-02, by the owner)**
- Minimum text size and placement: ux-designer's 28 px on solid Cream panels
  chosen over art-director's 18 px outlined text over play.
- Score: moved off the in-level HUD to the level-end card.
- Low battery: worried bot eyes added (amends §2's "only the HUD pulses").

## 8. Asset Standards

*Engine: Godot 4.7.2, GL Compatibility (GLES3 on iOS), 2D only. `project.yaml`
has no `performance` keys, so every budget here is a recommendation. Items
marked (unverified) are not covered by `docs/engine-reference/godot/`; test on
device.*

**Formats** (one SVG master per asset in `assets/art/source/`, excluded from
import with `.gdignore`; the shipped file is a PNG exported at 3x unless marked
"code")
- PNG: bot layers, mess, cat, dock, power-ups, coins, UI icons, wall terrain
  pieces (straight, outer corner, inner corner; authored white/grey, tinted per
  room), appliance symbol overlays, white sparkle and dot particle sprites
  (tinted in code), a white 9-slice highlight for panels.
- Code: floor colour and clean tone (tint), panels and pills (StyleBoxFlat:
  radius, 3 px outline, offset shadow), rings, pulses, rim glow. Animation is
  code (scale, rotation, part swaps); no frame sheets. The coin spin-flip is
  `scale.x`.
- Walls and floor are laid out with `TileMapLayer`.

**Naming**
- Folders `assets/art/{bot,mess,cat,dock,powerup,coin,env,ui,vfx}/`.
- Files `[category]_[name]_[variant].png`, snake_case (e.g.
  `bot_body_round_mask`, `bot_eyes_sleepy`, `ui_icon_wrench`). Size suffix only
  when a second size exists. No brand, product or font names.

**Resolution** (author at 1x logical, tile = 48 px)
- Bot, cat, dock, icons 48 · power-up 40 · coin 24 · mess 16. Strokes in
  logical px (3 px; 2 px on mess).
- Export at 3x (iPhones run about 2.2–2.4x on a 540-wide canvas). The rating
  star and combo pops scale up when animating: export those at 4x.
- Max texture size 2048×2048 (GLES3 minimum, unverified; iPhones likely allow
  4096).

**Customisable bot**
- Body, pattern, bumper, dome and decal are separate white masks tinted with
  `self_modulate`; the ≤ 8% top-left gradient is baked into each mask as grey.
- Outline, highlight, shadow and eyes are separate untinted full-colour files;
  one eyes file per expression.
- One mask per shape, never one file per colour. No palette shader (a custom
  material per item breaks batching). Code-drawn shapes stay for placeholders
  only.

**Import and export**
- PNG: 8-bit sRGB RGBA, straight alpha, 1 logical px transparent padding,
  artboards on whole pixels, pivot at the centre.
- Texture import: Compress **Lossless**; mipmaps off (on only for room-card
  thumbnails); filter Linear. ETC2/ASTC VRAM compression bands the ≤ 8%
  gradients and fringes 3 px outlines; use it only on a large backdrop if
  memory runs short.
- Atlas: one per family (bot parts, mess/pickups, icons), packed by the
  technical artist; none at authoring time.

**Fonts**
- Fredoka with MSDF import, `msdf_pixel_range` ≥ 8 (twice the largest
  outline); `FontVariation` for weights 600 and 700. MSDF under Compatibility
  and with variable fonts: unverified, test on device.

**Particles**
- `CPUParticles2D` (GPUParticles2D on iOS Compatibility unverified). ≤ 24 per
  burst, ≤ 150 on screen; halved or disabled under reduce motion.

**Budgets (replace poly budgets in 2D)**
- Texture memory ≤ 64 MB (a 2048² RGBA8 texture is 16 MB; mipmaps add 33%).
- Draw calls ≤ 100 per frame; a batch breaks on texture, material, clip or
  z-layer changes.
- At most 2 full-screen overlays at once (overdraw).
- `_draw()` shapes cost vertices; keep them to placeholders, rings and pulses.

**Audio**
- Short pitched SFX: WAV, `edit/loop_mode` Disabled, `compress/mode` Disabled
  (PCM). *Follow-up:* the six current `assets/audio/sfx/*.wav.import` files use
  `loop_mode=0` and `compress/mode=2` (read as Detect-from-WAV and QOA,
  unverified) and should be switched.

**LOD**
- One size per asset; §5 makes the 24 px read come from the design.
- Below about 32 px on screen, hide the pattern and decal layers (no extra
  files). Add a `_thumb` variant only if an asset fails the 24 px test.

**Decided conflict (2026-11-02, by the owner):** ship PNGs exported at 3x from
the SVG masters (art-director) rather than importing SVG directly
(technical-artist), because SVG masks and filters may not survive import.

## 9. Reference Direction

Each reference answers a different question: **Candy Crush** = how rewards
build up · **Fruit Ninja** = what the moment of contact feels like · **WALL-E**
= how the bot shows feeling · **Mini Motorways** = how the board stays
readable.

**Candy Crush Saga (King)**
- Take: how rewards build up. Each combo tier gets a bigger burst and a
  brighter glow; each piece has one fixed gloss highlight; the level-end payoff
  plays out in stages (feeds §7 star stamp and coin fountain).
- Avoid: candy or jewel shapes, striped "special" pieces, the board frame, the
  map path, the mascots, spoken praise words, the logo lettering.

**Fruit Ninja (Halfbrick)**
- Take: the moment of contact. The pickup takes a scale punch of about one
  frame, then breaks into fragments in its own colour that arc out and fade in
  about 0.3 s. Burst colour always matches the mess colour.
- Avoid: slash trails, juice splatter and stains, the wood-plank background,
  blades, fruit halves.
- *Unsure:* the timings are from memory, not measured; treat them as our own
  targets.

**WALL-E (Pixar, 2008)**
- Take: feeling with no mouth. Eye shape, a tilt and squash do all the acting
  (backs §5's never-recoloured LED eyes).
- Avoid: WALL-E's boxy treads and binocular head, EVE's egg body and visor,
  rust, weathering, anything melancholy.

**Mini Motorways (Dinosaur Polo Club)**
- Take: a muted flat ground with saturated moving pieces; the map gives way to
  what matters and a whole grid reads in one glance (backs §1 "mess pops, room
  recedes" and the §6 value bands).
- Avoid: its thin lines and outline-free minimalism, its road and map layouts,
  its colour assignments.

**Pac-Man: gameplay reference only, not a visual one.**
- Its black void, neon thin-line walls and hard pixel look go against §2–§6.
- Guardrails: the cat never reads as a ghost (no wavy hem, no dome-and-skirt
  outline); mess never sits in evenly spaced rows like pellets, it is
  scattered in clusters.
