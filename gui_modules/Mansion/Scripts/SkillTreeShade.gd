extends Control
#Shade over the tiers of the shown skill tree that are not open yet, from the first locked tier down under the
#page frame, with a soft edge. Lies between the page background and the tree; CharacterProgressionModule
#tells it where the locked tiers begin.

const SHADE = Color(0, 0, 0, 0.5)
#height of the fade at the top of the shade, centred on the tier boundary
const EDGE = 48.0

#y in this control's space where the locked tiers begin; null shades nothing
var shade_from = null


#the y at which the shade has left the page, for sliding it out and in
func off_page_y():
	return rect_size.y + EDGE


func set_shade_from(y = null):
	shade_from = y
	update()


func _draw():
	if shade_from == null:
		return
	var top = shade_from - EDGE * 0.5
	var solid = shade_from + EDGE * 0.5
	var width = rect_size.x
	var clear = Color(SHADE.r, SHADE.g, SHADE.b, 0.0)
	draw_polygon(
		PoolVector2Array([Vector2(0, top), Vector2(width, top), Vector2(width, solid), Vector2(0, solid)]),
		PoolColorArray([clear, clear, SHADE, SHADE]))
	draw_rect(Rect2(0, solid, width, max(0.0, rect_size.y - solid)), SHADE)
