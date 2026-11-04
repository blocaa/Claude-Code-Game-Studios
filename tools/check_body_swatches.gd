extends SceneTree
## Checks every body swatch in src/config/parts_catalog.tres against the art bible section 5 rule:
## "No body swatch may sit within 10% value of any room floor, or close to cat lilac #8C7FA0."
## Run:  godot --headless --path . -s res://tools/check_body_swatches.gd
## Prints one line per swatch and exits with code 1 if any swatch fails (0 if all pass).
##
## Definitions used (the art bible does not define them, so they are fixed here):
## - "Value" is perceived lightness, CIE L* (0-100), computed from the sRGB colour: each channel is
##   linearised with the sRGB transfer curve, relative luminance is Y = 0.2126 R + 0.7152 G + 0.0722 B
##   (D65 white), and L* = 116 * f(Y) - 16 with the standard CIE f. Plain HSV value (max channel) is
##   NOT used: it rates a saturated yellow, orange or pink as bright as a pale floor even though they
##   read clearly darker against it, and under it the approved mockup's own bot colours would fail.
##   HSV V is still printed for reference.
## - "Within 10% value of a floor" means |L*(swatch) - L*(floor)| < 10, i.e. 10% of the 0-100 L* scale.
## - "Close to cat lilac" means a CIE76 colour difference dE*ab < 25 from #8C7FA0 (CIELAB, D65),
##   i.e. the two would read as the same colour family at a glance; 25 is far above the ~2.3 just-
##   noticeable difference on purpose, because the bot and cat must never be confused in play.
## - The floors checked are Kitchen Oat #E2D8C4 (the art bible's Kitchen floor, the only room so far)
##   and the current greybox floor #D9D9CC (src/gameplay/level/level.gd, replaced in story 009).
## Implements: design/art/art-bible.md section 5 ("Custom colours must always read");
## story-008-art-pipeline-toy-sprites.

const CATALOG_PATH: String = "res://src/config/parts_catalog.tres"
## Floors to keep away from, by name.
const FLOORS: Dictionary[String, Color] = {
	"Kitchen Oat #E2D8C4": Color(0.886275, 0.847059, 0.768627),
	"greybox floor #D9D9CC": Color(0.85, 0.85, 0.8),
}
const CAT_LILAC: Color = Color(0.54902, 0.498039, 0.627451)
## Minimum L* distance from every floor (10% of the 0-100 L* scale).
const MIN_FLOOR_LIGHTNESS_GAP: float = 10.0
## A swatch closer than this CIE76 dE*ab to the cat lilac counts as "close to cat lilac".
const MIN_CAT_DELTA_E: float = 25.0
## D65 reference white for XYZ -> Lab.
const WHITE_X: float = 0.95047
const WHITE_Z: float = 1.08883


func _init() -> void:
	var catalog: PartsCatalog = load(CATALOG_PATH) as PartsCatalog
	if catalog == null:
		push_error("Cannot load %s" % CATALOG_PATH)
		quit(1)
		return
	var cat_lab: Vector3 = to_lab(CAT_LILAC)
	print("Floors: %s" % ", ".join(FLOORS.keys().map(func(n: String) -> String:
		return "%s L*=%.1f" % [n, to_lab(FLOORS[n]).x])))
	print("Cat lilac #8C7FA0 Lab=(%.1f, %.1f, %.1f)" % [cat_lab.x, cat_lab.y, cat_lab.z])
	var failures: int = 0
	for option: PartOption in catalog.bodies:
		var lab: Vector3 = to_lab(option.color)
		var problems: PackedStringArray = PackedStringArray()
		var gaps: PackedStringArray = PackedStringArray()
		for floor_name: String in FLOORS:
			var gap: float = absf(lab.x - to_lab(FLOORS[floor_name]).x)
			gaps.append("%.1f" % gap)
			if gap < MIN_FLOOR_LIGHTNESS_GAP:
				problems.append("within %.1f L* of %s" % [gap, floor_name])
		var cat_delta: float = lab.distance_to(cat_lab)
		if cat_delta < MIN_CAT_DELTA_E:
			problems.append("dE %.1f from cat lilac" % cat_delta)
		if not problems.is_empty():
			failures += 1
		print("%-14s #%s  L*=%5.1f  HSV V=%.2f  floor gaps L*=[%s]  cat dE=%5.1f  %s" % [
			option.id, option.color.to_html(false).to_upper(), lab.x, option.color.v, ", ".join(gaps),
			cat_delta, "PASS" if problems.is_empty() else "FAIL: " + "; ".join(problems)])
	print("%d of %d body swatches fail" % [failures, catalog.bodies.size()])
	quit(1 if failures > 0 else 0)


## CIELAB (L*, a*, b*) of an sRGB colour, D65 white.
static func to_lab(color: Color) -> Vector3:
	var r: float = _linear(color.r)
	var g: float = _linear(color.g)
	var b: float = _linear(color.b)
	var x: float = (0.4124 * r + 0.3576 * g + 0.1805 * b) / WHITE_X
	var y: float = 0.2126 * r + 0.7152 * g + 0.0722 * b
	var z: float = (0.0193 * r + 0.1192 * g + 0.9505 * b) / WHITE_Z
	var fx: float = _lab_f(x)
	var fy: float = _lab_f(y)
	var fz: float = _lab_f(z)
	return Vector3(116.0 * fy - 16.0, 500.0 * (fx - fy), 200.0 * (fy - fz))


static func _linear(channel: float) -> float:
	if channel <= 0.04045:
		return channel / 12.92
	return pow((channel + 0.055) / 1.055, 2.4)


static func _lab_f(t: float) -> float:
	if t > 216.0 / 24389.0:
		return pow(t, 1.0 / 3.0)
	return (24389.0 / 27.0 * t + 16.0) / 116.0
