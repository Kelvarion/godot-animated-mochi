extends Control
## Draws the frames of the clip that plays: wind-up, impact, the frames in which the hitbox is on, and where the clip is now.

const INK := Color("22303a")
const SOFT := Color("22303a2e")
const RED := Color("e0452b")
const AMBER := Color("a85c00")

var foe: CreatureEnemy


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if foe == null or foe.clip == "":
		return
	var font := get_theme_default_font()
	var info: Dictionary = foe.data[foe.clip]
	var frames := float(info["frames"])
	var y := 40.0
	var step := size.x / frames
	draw_rect(Rect2(0, y, size.x, 10), SOFT)
	for i in int(frames) + 1:
		var tall := i % 10 == 0
		draw_rect(Rect2(i * step - 0.5, y + 14, 1, 8 if tall else 4), INK if tall else SOFT)
	if foe.clip == "attack":
		var from: float = info["impact_frame"]
		var to: float = info["active_frames"][1] + 1
		draw_rect(Rect2(from * step, y, (to - from) * step, 10), RED)
		_mark(font, from * step, "strike, hitbox on: %d to %d" % [from, info["active_frames"][1]], RED)
	elif foe.clip == "hit":
		_mark(font, info["peak_recoil_frame"] * step, "farthest recoil: %d" % info["peak_recoil_frame"], AMBER)
	elif foe.clip == "death":
		_mark(font, info["floor_contact_frame"] * step, "meets the floor: %d" % info["floor_contact_frame"], AMBER)
	var x := clampf(foe.frame() * step, 0.0, size.x)
	draw_rect(Rect2(0, y, x, 10), Color(INK, 0.35))
	draw_circle(Vector2(x, y + 5), 9, INK)
	var text := "%s   frame %d of %d" % [foe.clip, int(foe.frame()), int(frames)]
	draw_string(font, Vector2(0, 16), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, INK)


func _mark(font: Font, x: float, text: String, colour: Color) -> void:
	draw_rect(Rect2(x - 1, 24, 2, 26), colour)
	var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	draw_string(font, Vector2(clampf(x + 8, 210.0, size.x - wide), 34), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, colour)
