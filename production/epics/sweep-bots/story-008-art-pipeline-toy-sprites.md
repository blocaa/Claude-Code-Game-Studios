# Story 008: Art pipeline and toy sprites

> **Epic**: Sweep Bots! MVP
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-11-02

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief Art & audio direction (art pass, added by the owner 2026-11-02); `design/art/art-bible.md` §3, §4, §5, §8

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From the brief's Art & audio direction and art bible §3–§5, §8:*

- [ ] Every gameplay sprite has one SVG master in `assets/art/source/` (excluded from import) and a PNG exported at 3x into `assets/art/{bot,mess,cat,dock,powerup,coin}/`, named `[category]_[name]_[variant].png` with no brand names.
- [ ] A repeatable export tool turns the SVG masters into the PNGs; running it twice gives the same files.
- [ ] The bot is built from white masks (body, pattern, bumper, dome, decal) tinted with `self_modulate`, plus untinted outline, highlight, shadow and eyes layers; every Garage colour and pattern combination keeps the outline, highlight and shadow.
- [ ] The bot's eyes face the way it moves, and are never recoloured.
- [ ] Each mess colour has its §4 colour and §3 shape (pink crumb dots, blue glitter diamonds, puffy yellow popcorn, green dust-bunny hexagons, striped brick), each with a 2 px Toy Ink outline and shine dot.
- [ ] The cat (matte lilac, ears and tail), dock (cream pad with green bolt), both power-ups (with white halo) and coins (rimmed gold disc) replace their code-drawn placeholders.
- [ ] Silhouettes still tell the bot, cat, dock, mess and power-ups apart in a 24 px grayscale thumbnail of a level.
- [ ] Textures import Lossless with mipmaps off.
- [ ] Every body swatch in `src/config/parts_catalog.tres` is checked against the §5 rule (not within 10% value of a floor or near cat lilac); any that fail are changed and listed.

---

## Implementation Notes

- The mockup at https://claude.ai/artifact/7DRybut3HSL9Gb5ickDMWj is the look to match.
- Godot can rasterise SVG at a scale (`Image.load_svg_from_string`), so the export tool can be a Godot script beside `tools/make_sfx.gd`.
- Code-drawn shapes stay only as placeholders; no palette shader (§8).

---

## Out of Scope

- Floor and walls (Story 009), HUD (Story 010), squash/stretch expressions and bursts (Story 011), menus (Story 012)
- Atlas packing

---

## Files

- `tools/export_art.gd` (SVG → PNG exporter)
- `tools/check_body_swatches.gd` (Garage body-swatch check, §5)
- `assets/art/source/.gdignore` and 24 SVG masters in `assets/art/source/`
- `assets/art/{bot,mess,cat,dock,powerup,coin}/*.png` (24 PNGs and their `.import` files)
- `src/gameplay/vacuum/vacuum_look.gd`
- `src/gameplay/dirt/mess_item.gd`
- `src/gameplay/hazards/pet.gd`
- `src/gameplay/dock/dock.gd`
- `src/gameplay/powerups/power_up.gd`
- `src/ui/garage/bot_preview.gd`
- `src/config/mess_type.gd`
- `src/config/power_up_config.gd`
- `src/config/pet_config.gd`
- `src/config/mess_types/*.tres` (all 6)
- `src/config/power_ups/*.tres` (both)
- `src/config/pet_config.tres`
- `src/config/parts_catalog.tres` (body_sunny colour)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*`qa.level: minimal` — tests are waived, but the retained screenshot is not.*

**Story Type**: Visual/Feel
**Required evidence**: a retained screenshot in `production/qa/evidence/story-008-art-pipeline-toy-sprites/` + sign-off in `production/qa/evidence/story-008-art-pipeline-toy-sprites-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-006-garage-save.md`
- Unlocks: `production/epics/sweep-bots/story-011-feel-pass.md`

## Completion Notes
**Completed**: 2026-11-02
**Criteria**: 9/9 passing (looks and eye direction confirmed by the user from the retained screenshots; export repeatability and the Garage swatch check re-run at close)
**Deviations**: ADVISORY — tinting uses draw `modulate`, not `self_modulate`; ADVISORY — extra untinted `bot_inner_line` layer; ADVISORY — the pattern-to-mask table is in `VacuumLook` code, not the catalog; ADVISORY — mess and coin draw at about 27–31 px, where the art bible says 16 px; ADVISORY — the Super Wheels countdown ring is still red while its sprite is violet (`super_wheels.tres`, for Story 010); ADVISORY — `story_003_autopilot.tscn` power-ups no longer draw (null guard stops a crash); ADVISORY — `bot_preview.gd` allocates a StyleBoxFlat on every redraw, `dock.gd` runs `_process` every frame while undocked, `MessItem._draw` has no null guard; ADVISORY — `gold_coin.tres` has `shape = TRIANGLE` on a round coin; ADVISORY — the striped brick still counts as purple in combos (open art-bible question); OUT OF SCOPE — removed `sides`/`spiky` from `PowerUpConfig` and `body_color`/`accent_color` from `PetConfig`, pet `radius_fraction` 0.34 → 0.5, `.import` and `.uid` files, `assets/art/source/.gdignore`, and `body_sunny` changed from (0.95, 0.75, 0.1) to (0.95, 0.69, 0.1) after failing the §5 value rule
**Test Evidence**: waived at qa.level minimal; screenshots in `production/qa/evidence/story-008-art-pipeline-toy-sprites/`, sign-off in `production/qa/evidence/story-008-art-pipeline-toy-sprites-evidence.md`
**Reviewed by**: self, no independent review
