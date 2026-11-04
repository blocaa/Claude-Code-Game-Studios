class_name CatSitTail
extends Node2D
## A small tail the cat flicks while it sits after a catch. A child of the `Pet`, drawn behind its
## sprite; `BotFeel` shows it and swings its rotation. Presentation only.
## Implements: story-011-feel-pass; design/art/art-bible.md section 5 (the cat sits, tail flick).

var fill: Color = Color.WHITE
var ink: Color = Color.BLACK
## Tail length in px (the base is at this node's origin).
var length: float = 20.0


func _draw() -> void:
	var points: PackedVector2Array = PackedVector2Array([
		Vector2.ZERO, Vector2(length * 0.5, length * 0.25), Vector2(length * 0.75, -length * 0.25),
		Vector2(length * 0.55, -length * 0.7)])
	draw_polyline(points, ink, length * 0.34, true)
	draw_polyline(points, fill, length * 0.18, true)
