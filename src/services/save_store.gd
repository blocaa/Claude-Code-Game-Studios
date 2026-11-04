class_name SaveStore
extends RefCounted
## Where the save text lives. This base class is the interface `SaveService` talks to; it holds
## nothing. `FileSaveStore` keeps the text in a `user://` file, `MemorySaveStore` in memory
## (for tests, so they do no file I/O).
## Implements: story-006-garage-save.


## True when there is saved text to read.
func exists() -> bool:
	return false


## The saved text; empty when there is none.
func read_text() -> String:
	return ""


## Replaces the saved text. Returns false when it could not be stored.
func write_text(_text: String) -> bool:
	return false
