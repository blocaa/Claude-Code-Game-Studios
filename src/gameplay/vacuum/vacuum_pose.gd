class_name VacuumPose
extends RefCounted
## A momentary pose for the bot, passed to `VacuumLook.draw`: squash/stretch, a visual offset, a wobble,
## the eyes image, an optional power-up rim glow and a bolt pulse. Presentation only; the default
## values draw the plain bot, so the Garage preview and tab icons simply pass no pose.
## Written by `BotFeel` (src/vfx/bot_feel.gd), which listens to gameplay signals.
## Implements: story-011-feel-pass; design/art/art-bible.md section 5 (Expression).

## Eyes image to draw. Null draws the neutral eyes.
var eyes: Texture2D = null
## Scale in the bot's own frame (x across, y along its heading). (1, 1) is the resting shape.
var scale: Vector2 = Vector2.ONE
## Visual offset from the bot's tile position, in pixels (e.g. the hop back after a cat catch).
var offset: Vector2 = Vector2.ZERO
## Extra rotation in radians added to the bot's heading (the wobble).
var spin: float = 0.0
## Rim glow colour; alpha 0 means no glow.
var glow_color: Color = Color(1.0, 1.0, 1.0, 0.0)
## Glow disc radius, as a multiple of the body radius.
var glow_radius_scale: float = 1.12
## Glow rim width, as a multiple of the body radius.
var glow_width_scale: float = 0.16
## Alpha of the soft disc behind the rim, as a share of the glow colour's alpha.
var glow_fill_alpha: float = 0.3
## Colour the eyes image is multiplied by (white = untouched).
var eye_tint: Color = Color.WHITE
## Scale of the bolt decal around the bot's centre (1 = resting).
var decal_scale: float = 1.0
