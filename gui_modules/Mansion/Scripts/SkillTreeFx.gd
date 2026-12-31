extends Control
#Sparks that rise from a skill tree node when it is learned. Lies over the tree, so they fly above the node
#buttons; the links view under the buttons cannot draw them.

const SPARK = preload("res://assets/Textures_v2/ANIMATIONS/Growth factor/stargold_glow_growthfactor.png")
const COUNT = 7
const DUR = 620.0
const STAGGER = 12
const SIZE = 20.0

#[center, start ms]
var bursts = []
#ms of frame time, as the page's Tween counts it
var clock = 0.0


func _ready():
	set_process(false)


func add_sparks(center, delay_ms):
	bursts.push_back([center, clock + delay_ms])
	set_process(true)


func stop():
	bursts.clear()
	set_process(false)
	update()


func _process(delta):
	clock += delta * 1000.0
	var now = clock
	var left = []
	for rec in bursts:
		if now < rec[1] + STAGGER * (COUNT - 1) + DUR:
			left.push_back(rec)
	bursts = left
	update()
	if bursts.empty():
		set_process(false)


#a fan of sparks upward: out to half way while growing in, then on up and away while fading
func _draw():
	var now = clock
	for rec in bursts:
		for i in range(COUNT):
			var t = (now - rec[1] - i * STAGGER) / DUR
			if t <= 0.0 or t >= 1.0:
				continue
			var e = 1.0 - pow(1.0 - t, 3)
			var angle = -PI * 0.5 + (i - 3) * 0.42
			var dist = 34.0 + (i % 3) * 9.0
			var full = Vector2(cos(angle), sin(angle)) * dist
			var pos
			var scale
			var alpha
			if e < 0.3:
				var k = e / 0.3
				pos = full * 0.5 * k
				scale = lerp(0.6, 1.0, k)
				alpha = k
			else:
				var k = (e - 0.3) / 0.7
				pos = (full * 0.5).linear_interpolate(full + Vector2(0, -14), k)
				scale = lerp(1.0, 0.4, k)
				alpha = 1.0 - k
			var size = Vector2(SIZE, SIZE) * scale
			draw_texture_rect(SPARK, Rect2(rec[0] + pos - size * 0.5, size), false, Color(1, 1, 1, alpha))
