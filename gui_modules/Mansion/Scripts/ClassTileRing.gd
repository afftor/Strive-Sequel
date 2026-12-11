extends Control
#Outline over a class tile on the class board: blue round a class the hovered one asks for (dashed when any
#one class of its group will do), gold round the class whose card is open.

const NEED = Color(0.5, 0.78, 1.0)
const PIN = Color(1.0, 0.83, 0.42)
const WIDTH = 3.0
const DASH = 7.0

var mode = ''


func set_mode(new_mode):
	if new_mode == mode:
		return
	mode = new_mode
	visible = mode != ''
	update()


func _draw():
	if mode == '':
		return
	var color = PIN if mode == 'pin' else NEED
	var rect = Rect2(Vector2.ZERO, rect_size).grow(-WIDTH * 0.5)
	for i in range(1, 4):
		draw_rect(rect.grow(WIDTH * 0.5 + i * 1.5), Color(color.r, color.g, color.b, 0.3 - i * 0.08), false, 1.5)
	if mode != 'any':
		draw_rect(rect, color, false, WIDTH)
		return
	var corners = [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	for i in range(4):
		var from = corners[i]
		var to = corners[(i + 1) % 4]
		var length = from.distance_to(to)
		var step = (to - from) / length
		var at = 0.0
		while at < length:
			draw_line(from + step * at, from + step * min(at + DASH, length), color, WIDTH)
			at += DASH * 2.0
