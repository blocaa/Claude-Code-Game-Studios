class_name FileSaveStore
extends SaveStore
## A `SaveStore` backed by one file (by default under `user://`). Writes go to a temporary file
## first and are renamed over the real one, so a crash mid-save cannot leave a half-written save.
## Implements: story-006-garage-save.

## The default save location.
const DEFAULT_PATH: String = "user://sweepbots_profile.json"
## Appended to the path for the temporary file.
const TEMP_SUFFIX: String = ".tmp"

## The save file path.
var path: String


func _init(p_path: String = DEFAULT_PATH) -> void:
	path = p_path


func exists() -> bool:
	return FileAccess.file_exists(path)


func read_text() -> String:
	return FileAccess.get_file_as_string(path)


func write_text(text: String) -> bool:
	var temp_path: String = path + TEMP_SUFFIX
	var file: FileAccess = FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_warning("Could not open %s for saving (code %d)" % [temp_path, FileAccess.get_open_error()])
		return false
	var stored: bool = file.store_string(text)
	file.close()
	if not stored:
		push_warning("Could not write the save to %s" % temp_path)
		return false
	var renamed: Error = DirAccess.rename_absolute(temp_path, path)
	if renamed != OK:
		push_warning("Could not move the save into place at %s (code %d)" % [path, renamed])
		return false
	return true
