class_name BackInput
extends Node
## Turns "go back" into one signal: the Android Back button (`NOTIFICATION_WM_GO_BACK_REQUEST`, sent
## to every node because the project keeps `quit_on_go_back` off) and the Escape key (`ui_cancel`)
## on desktop. It keeps listening while the tree is paused, so Back works from the pause menu too.
## `GameFlow` owns it and decides what Back does on each screen; gameplay code never sees it.
## Implements: story-021-android-release (phone behaviour).

## Emitted once for each Back button press or Escape press.
signal back_requested


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		back_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		back_requested.emit()
