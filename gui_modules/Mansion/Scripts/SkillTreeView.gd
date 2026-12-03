extends Control
#Skill tree area of the mastery page: CharacterProgressionModule places the node buttons (copies of the
#"node" template) and hands the requirement links here; this only draws the links under the buttons.
#The shade over locked tiers is SkillTreeShade, under the whole tree.

#a thin core over a soft dark underlay keeps a link readable on any background; a lit one also glows
const SHADOW = Color(0, 0, 0, 0.35)
const SHADOW_WIDTH = 4.0
const GLOW = Color(1.0, 0.82, 0.4, 0.18)
const GLOW_WIDTH = 6.0
const LIT = Color(1.0, 0.87, 0.52, 0.95)
const LIT_WIDTH = 1.6
const DIM = Color(0.62, 0.6, 0.64, 0.55)
const DIM_WIDTH = 1.2
const DENY = Color(1.0, 0.42, 0.35, 0.95)
const COMET = Color(1.0, 0.95, 0.77)
const COMET_GLOW = Color(1.0, 0.84, 0.43)

#[from, to, lit, key] in this control's space; key is "<required node>><node>><line index>"
var links = []
#running link animations, key -> [kind, start ms, duration ms]: 'fill' draws a newly lit line in from its start,
#'unfill' takes a line that went out back to its start, 'deny' flashes an unlit line red
var fx = {}
#key -> [start ms, duration ms]: a spark running along the line as it lights
var comets = {}
#ms of frame time, the same time the page's Tween runs on, so lines keep step with the buttons
var clock = 0.0


func _ready():
	set_process(false)


func set_links(new_links):
	links = new_links
	stop_fx()


func stop_fx():
	fx.clear()
	comets.clear()
	set_process(false)
	update()


func play(key, kind, delay_ms, dur_ms):
	fx[key] = [kind, clock + delay_ms, dur_ms]
	set_process(true)


func play_comet(key, delay_ms, dur_ms):
	comets[key] = [clock + delay_ms, dur_ms]
	set_process(true)


func _process(delta):
	clock += delta * 1000.0
	var now = clock
	for key in fx.keys():
		if now >= fx[key][1] + fx[key][2]:
			fx.erase(key)
	for key in comets.keys():
		if now >= comets[key][0] + comets[key][1]:
			comets.erase(key)
	update()
	if fx.empty() and comets.empty():
		set_process(false)


func _progress(start, dur, now):
	return clamp(float(now - start) / dur, 0.0, 1.0)


func _smooth(t):
	return t * t * (3.0 - 2.0 * t)


#how much of the line, from its start, is drawn lit
func _lit_part(rec, now):
	if fx.has(rec[3]):
		var anim = fx[rec[3]]
		var t = _progress(anim[1], anim[2], now)
		match anim[0]:
			'fill':
				return _smooth(t)
			'unfill':
				return 1.0 - t * t
	return 1.0 if rec[2] else 0.0


#layer by layer, so a link beside another never covers its neighbour's core
func _draw():
	var now = clock
	var parts = []
	for rec in links:
		parts.push_back(_lit_part(rec, now))
		draw_line(rec[0], rec[1], SHADOW, SHADOW_WIDTH, true)
	for i in range(links.size()):
		if parts[i] > 0.0:
			var rec = links[i]
			draw_line(rec[0], rec[0].linear_interpolate(rec[1], parts[i]), GLOW, GLOW_WIDTH, true)
	for i in range(links.size()):
		var rec = links[i]
		var mid = rec[0].linear_interpolate(rec[1], parts[i])
		if parts[i] < 1.0:
			var color = DIM
			var width = DIM_WIDTH
			if fx.has(rec[3]) and fx[rec[3]][0] == 'deny':
				var t = _progress(fx[rec[3]][1], fx[rec[3]][2], now)
				var k = t / 0.3 if t < 0.3 else 1.0 - (t - 0.3) / 0.7
				color = DIM.linear_interpolate(DENY, k)
				width = lerp(DIM_WIDTH, LIT_WIDTH, k)
			draw_line(mid, rec[1], color, width, true)
		if parts[i] > 0.0:
			draw_line(rec[0], mid, LIT, LIT_WIDTH, true)
	for rec in links:
		if comets.has(rec[3]):
			_draw_comet(rec, now)


#appears at the start, runs the line with its lighting and fades at the end
func _draw_comet(rec, now):
	var anim = comets[rec[3]]
	if now < anim[0]:
		return
	var t = _smooth(_progress(anim[0], anim[1], now))
	var along = clamp((t - 0.05) / 0.85, 0.0, 1.0)
	var alpha = 1.0
	if t < 0.05:
		alpha = t / 0.05
	elif t > 0.9:
		alpha = (1.0 - t) / 0.1
	var pos = rec[0].linear_interpolate(rec[1], along)
	draw_circle(pos, 6.0, Color(COMET_GLOW.r, COMET_GLOW.g, COMET_GLOW.b, 0.3 * alpha))
	draw_circle(pos, 3.2, Color(COMET.r, COMET.g, COMET.b, alpha))
