extends SceneTree
## Rasterises every SVG master in assets/art/source/ into a PNG in assets/art/<family>/, where the
## family is the file-name prefix before the first underscore (bot_outline.svg -> bot/bot_outline.png).
## The masters are authored at 1x logical size; the PNG is exported at 3x (4x for the assets that scale
## up while animating: the rating star and combo pops, see SCALE_OVERRIDES). Output is deterministic:
## running it twice writes byte-identical files. Re-run it after editing a master, then re-import so
## Godot picks the PNGs up:
##   godot --headless --path . -s res://tools/export_art.gd
##   godot --headless --path . --import
## Exits with code 1 if any master fails to rasterise or has an unknown family prefix.
## Implements: design/game-brief.md Art & audio direction; design/art/art-bible.md section 8;
## story-008-art-pipeline-toy-sprites.

const SOURCE_DIR: String = "res://assets/art/source/"
const OUT_DIR: String = "res://assets/art/"
## Output folders an asset's name prefix may select (art bible section 8, Naming).
const FAMILIES: PackedStringArray = ["bot", "mess", "cat", "dock", "powerup", "coin", "env", "ui", "vfx"]
## Export scale for everything not listed in SCALE_OVERRIDES.
const DEFAULT_SCALE: float = 3.0
## File-name (without extension) -> export scale, for assets that are scaled up in play.
const SCALE_OVERRIDES: Dictionary = {
	"ui_star_rating": 4.0,
	"vfx_combo_pop": 4.0,
}


func _init() -> void:
	var failures: int = 0
	var exported: int = 0
	var names: PackedStringArray = _list_masters()
	for file_name: String in names:
		if _export_one(file_name):
			exported += 1
		else:
			failures += 1
	print("export_art: %d exported, %d failed (of %d masters)" % [exported, failures, names.size()])
	quit(1 if failures > 0 or names.is_empty() else 0)


## The names of all *.svg files in the source folder, sorted so the output order is stable.
func _list_masters() -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	var dir: DirAccess = DirAccess.open(SOURCE_DIR)
	if dir == null:
		push_error("Cannot open %s" % SOURCE_DIR)
		return names
	for file_name: String in dir.get_files():
		if file_name.get_extension().to_lower() == "svg":
			names.append(file_name)
	names.sort()
	return names


func _export_one(file_name: String) -> bool:
	var base: String = file_name.get_basename()
	var family: String = base.get_slice("_", 0)
	if not FAMILIES.has(family):
		push_error("%s: unknown family prefix '%s' (expected one of %s)" % [file_name, family, FAMILIES])
		return false
	var svg: String = FileAccess.get_file_as_string(SOURCE_DIR + file_name)
	if svg.is_empty():
		push_error("%s: cannot read the file or it is empty" % file_name)
		return false
	var scale: float = SCALE_OVERRIDES.get(base, DEFAULT_SCALE)
	var image: Image = Image.new()
	var err: Error = image.load_svg_from_string(svg, scale)
	if err != OK or image.is_empty():
		push_error("%s: SVG rasterising failed (%s)" % [file_name, error_string(err)])
		return false
	var out_dir: String = OUT_DIR + family
	DirAccess.make_dir_recursive_absolute(out_dir)
	var out_path: String = "%s/%s.png" % [out_dir, base]
	err = image.save_png(out_path)
	if err != OK:
		push_error("%s: cannot write %s (%s)" % [file_name, out_path, error_string(err)])
		return false
	print("  %s -> %s (%dx%d, %.0fx)" % [file_name, out_path, image.get_width(), image.get_height(), scale])
	return true
