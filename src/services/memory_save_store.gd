class_name MemorySaveStore
extends SaveStore
## A `SaveStore` that keeps the text in memory. Used by tests and capture helpers; set `text`
## directly to plant a (possibly corrupt) save.
## Implements: story-006-garage-save.

## The stored text.
var text: String = ""
## False until something was stored or planted.
var has_text: bool = false


func exists() -> bool:
	return has_text


func read_text() -> String:
	return text


func write_text(new_text: String) -> bool:
	text = new_text
	has_text = true
	return true
