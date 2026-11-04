class_name BotPreview
extends Control
## Draws the bot wearing a `VacuumLook`, centred and sized to fit the control. With `show_stage`
## it sits on a rounded floor with a soft shadow (the Garage preview). Display only: it ignores
## the mouse.
## The bot sprite brings its own drop shadow; the stage adds the soft floor shadow beneath it.
## Implements: design/game-brief.md MVP feature 6; story-006-garage-save; story-008-art-pipeline-toy-sprites.

## Kitchen Sand floor and Toy Ink rim (art bible section 4), so the preview shows the bot on the floor it plays on.
const STAGE_COLOR: Color = Color("F0E2C8")
const STAGE_BORDER_COLOR: Color = Color(0.2, 0.149, 0.302)
const STAGE_BORDER_WIDTH: int = 6
const STAGE_CORNER_RADIUS: int = 32
const SHADOW_COLOR: Color = Color(0.2, 0.15, 0.3, 0.18)
const SHADOW_DROP: float = 0.95
const SHADOW_SQUASH: float = 0.25
const SHADOW_SPREAD: float = 1.05
## Share of the control's smaller side the bot may fill.
const FILL_FRACTION: float = 0.9

## Draw the rounded floor and shadow behind the bot.
@export var show_stage: bool = false

## The look to draw; nothing is drawn while it is null.
var look: VacuumLook:
	set(value):
		look = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if show_stage:
		var stage: StyleBoxFlat = StyleBoxFlat.new()
		stage.bg_color = STAGE_COLOR
		stage.border_color = STAGE_BORDER_COLOR
		stage.set_border_width_all(STAGE_BORDER_WIDTH)
		stage.set_corner_radius_all(STAGE_CORNER_RADIUS)
		draw_style_box(stage, Rect2(Vector2.ZERO, size))
	if look == null:
		return
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.5 * FILL_FRACTION / VacuumLook.EXTENT
	if show_stage:
		draw_set_transform(center + Vector2(0.0, radius * SHADOW_DROP), 0.0, Vector2(1.0, SHADOW_SQUASH))
		draw_circle(Vector2.ZERO, radius * SHADOW_SPREAD, SHADOW_COLOR)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	look.draw(self, center, radius)
