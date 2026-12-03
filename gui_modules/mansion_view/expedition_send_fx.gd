extends Control
#The march played when a party is sent. A snapshot of the window taken before the send covers the live,
#already rebuilt window and is uncovered piece by piece while the party drops onto a strip of the dungeon,
#marches off it and turns up in the Underway panel. Timings follow the «Марш» mockup.

signal finished

const MARCH = 760.0
const SIZE = 66.0
const BG_SIZE = Vector2(1100, 619)

var tracks = []
var t = 0.0
var total = 0.0
var playing = false
var plan = {}
#[{name, start, done}]: fired once as the clock passes them, dropped if the march is skipped
var sounds = []
const SOUNDS = [['page', 0.1], ['battle_start', 1.25], ['door_open', 2.2]]


func _ready():
	set_process(false)


func clear_made():
	input_handler.ClearContainer($Snap, ['Piece'])
	input_handler.ClearContainer($Movers, ['Flyer', 'Puff'])


#### building ####

func track(kind, node, start, length, args = {}, curve = 'out'):
	var entry = {kind = kind, node = node, start = start, length = length, curve = curve}
	for key in args:
		entry[key] = args[key]
	tracks.append(entry)
	total = max(total, start + length)


func fade(node, start, length, from = 0.0, to = 1.0, curve = 'out'):
	track('alpha', node, start, length, {from = from, to = to}, curve)


func local(rect):
	return Rect2(rect.position - rect_global_position, rect.size)


#plan: snapshot, scale, crops [{rect, start, length}], send_rect, team_rect, members [{texture, from}],
#background, caption, count_label, maps_rect, underway, underway_home, underway_was_visible, card, people, bar
func play(value):
	finish_now()
	plan = value
	tracks = []
	total = 0.0
	t = 0.0
	sounds = []
	for entry in SOUNDS:
		sounds.append({name = entry[0], start = entry[1], done = false})
	clear_made()
	for crop in plan.crops:
		var piece = input_handler.DuplicateContainerTemplate($Snap, 'Piece')
		var atlas = AtlasTexture.new()
		atlas.atlas = plan.snapshot
		atlas.region = Rect2(crop.rect.position * plan.scale, crop.rect.size * plan.scale)
		piece.texture = atlas
		var r = local(crop.rect)
		piece.rect_position = r.position
		piece.rect_size = r.size
		fade(piece, crop.start, crop.length, 1.0, 0.0)
	var glow = $Glow
	var send_rect = local(plan.send_rect)
	glow.rect_position = send_rect.position
	glow.rect_size = send_rect.size
	glow.show()
	fade(glow, 0.0, 0.1)
	fade(glow, 0.1, 0.3, 1.0, 0.0)
	var team = local(plan.team_rect)
	var dim = $Dim
	dim.rect_position = team.position + Vector2(2, 460)
	dim.rect_size = Vector2(team.size.x - 4, team.size.y - 462)
	dim.show()
	fade(dim, 0.1, 0.25, 0.0, 0.8)
	fade(dim, 2.2, 0.3, 0.8, 0.0)
	var strip_rect = Rect2(team.position + Vector2(10, 492), Vector2(team.size.x - 20, 204))
	var strip = $Strip
	strip.rect_position = strip_rect.position
	strip.rect_size = strip_rect.size
	strip.rect_pivot_offset = strip_rect.size / 2
	strip.rect_scale = Vector2.ONE
	strip.show()
	var bg = $Strip/Bg
	bg.texture = plan.background
	bg.rect_size = BG_SIZE
	var bg_y = -(BG_SIZE.y - strip_rect.size.y) * 0.55
	$Strip/Caption.text = plan.caption
	$Strip/Caption.rect_size.x = strip_rect.size.x - 22
	track('clip', strip, 0.1, 0.4, {width = strip_rect.size.x}, 'inout')
	fade($Strip/Caption, 0.45, 0.3)
	track('pos_x', bg, 1.25, 1.0, {from = 0.0, to = -160.0, y = bg_y}, 'lin')
	track('scale_y', strip, 2.25, 0.25, {}, 'inout')
	if is_instance_valid(plan.get('count_label')):
		var label = plan.count_label
		label.rect_pivot_offset = label.rect_size / 2
		track('pop', label, 0.25, 0.28, {}, 'back')
	var n = plan.members.size()
	var edge = strip_rect.end.x - 40
	#dust first, so the portraits draw over it
	for k in range(n):
		var base = Rect2(strip_rect.position.x + 40 + (n - 1 - k) * 74, strip_rect.end.y - 86, SIZE, SIZE)
		for m in [0.15, 0.45, 0.75]:
			var x = base.position.x + m * MARCH - 8
			if x > edge - 40:
				continue
			var puff = input_handler.DuplicateContainerTemplate($Movers, 'Puff')
			puff.rect_position = Vector2(x, base.end.y - 16)
			puff.rect_pivot_offset = puff.rect_size / 2
			track('puff', puff, 1.25 + m, 0.5, {x = x})
	for k in range(n):
		var member = plan.members[k]
		var flyer = input_handler.DuplicateContainerTemplate($Movers, 'Flyer')
		flyer.texture = member.texture
		var base = Rect2(strip_rect.position.x + 40 + (n - 1 - k) * 74, strip_rect.end.y - 86, SIZE, SIZE)
		var t0 = 0.35 + k * 0.055
		track('arc', flyer, t0, 0.45, {from = local(member.from), to = base, lift = 60.0}, 'inout')
		track('march', flyer, 1.25, 1.0, {base = base, k = k, edge = edge}, 'lin')
	if plan.underway_was_visible:
		if is_instance_valid(plan.get('card')):
			fade(plan.card, 1.95, 0.3)
	else:
		track('slide', plan.underway, 1.95, 0.3, {home = plan.underway_home})
	if is_instance_valid(plan.get('people')):
		fade(plan.people, 2.3, 0.25)
	if is_instance_valid(plan.get('bar')):
		var shine = $Shine
		var bar = local(plan.bar.get_global_rect())
		shine.rect_size = Vector2(70, bar.size.y + 8)
		shine.show()
		track('shine', shine, 2.55, 0.55, {bar = bar}, 'inout')
	tracks.sort_custom(self, "by_start")
	#earliest track wins the resting state of anything several tracks touch
	for i in range(tracks.size() - 1, -1, -1):
		apply(tracks[i], ease_of(tracks[i].curve, 0.0))
	show()
	playing = true
	set_process(true)


func by_start(a, b):
	return a.start < b.start


#### running ####

func ease_of(kind, p):
	match kind:
		'lin':
			return p
		'inout':
			return 4.0 * p * p * p if p < 0.5 else 1.0 - pow(-2.0 * p + 2.0, 3) / 2.0
		'back':
			var c = 1.70158
			return 1.0 + (c + 1.0) * pow(p - 1.0, 3) + c * pow(p - 1.0, 2)
		_:
			return 1.0 - pow(1.0 - p, 3)


func arc(a, b, e, lift):
	var c = Vector2((a.position.x + b.position.x) / 2.0, min(a.position.y, b.position.y) - lift)
	var u = 1.0 - e
	var pos = u * u * a.position + 2.0 * u * e * c + e * e * b.position
	return Rect2(pos, a.size.linear_interpolate(b.size, e))


func apply(entry, e):
	var node = entry.node
	if !is_instance_valid(node):
		return
	match entry.kind:
		'alpha':
			node.modulate.a = lerp(entry.from, entry.to, e)
		'clip':
			node.rect_size.x = entry.width * e
		'pos_x':
			node.rect_position = Vector2(lerp(entry.from, entry.to, e), entry.y)
		'scale_y':
			node.rect_scale = Vector2(1, 1.0 - e)
		'pop':
			node.rect_scale = Vector2.ONE * lerp(1.35, 1.0, e)
		'arc':
			var r = arc(entry.from, entry.to, e, entry.lift)
			node.rect_position = r.position
			node.rect_size = r.size
		'march':
			var dx = e * MARCH
			var bob = abs(sin((e * 7.0 + entry.k * 0.45) * PI)) * 9.0
			node.rect_position = entry.base.position + Vector2(dx, -bob)
			node.modulate.a = clamp((entry.edge - (entry.base.position.x + dx)) / 110.0, 0.0, 1.0)
		'puff':
			node.modulate.a = sin(e * PI) * 0.7
			node.rect_scale = Vector2.ONE * lerp(0.4, 1.7, e)
			node.rect_position.x = entry.x - e * 18.0
		'slide':
			node.modulate.a = clamp(e * 1.6, 0.0, 1.0)
			node.rect_position = entry.home + Vector2(0, (1.0 - e) * 120.0)
		'shine':
			node.modulate.a = sin(e * PI)
			node.rect_position = Vector2(lerp(entry.bar.position.x, entry.bar.end.x - node.rect_size.x, e), entry.bar.position.y - 4)


func _process(delta):
	t += delta
	for entry in tracks:
		if t < entry.start:
			continue
		apply(entry, ease_of(entry.curve, clamp((t - entry.start) / entry.length, 0.0, 1.0)))
	for entry in sounds:
		if !entry.done and t >= entry.start:
			entry.done = true
			input_handler.PlaySound(entry.name)
	if t >= total + 0.25:
		finish_now()


#Left click skips; the right click and Esc reach the panel's _custom_gui_controller_close, which skips too
func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
		accept_event()
		finish_now()


#the live nodes go back to exactly where they rest, however far the march got
func finish_now():
	if !playing:
		return
	playing = false
	set_process(false)
	tracks = []
	sounds = []
	clear_made()
	if is_instance_valid(plan.get('underway')):
		plan.underway.rect_position = plan.underway_home
		plan.underway.modulate.a = 1.0
	for key in ['card', 'people']:
		if is_instance_valid(plan.get(key)):
			plan[key].modulate.a = 1.0
	if is_instance_valid(plan.get('count_label')):
		plan.count_label.rect_scale = Vector2.ONE
	$Strip.rect_scale = Vector2.ONE
	for node in [$Glow, $Dim, $Strip, $Shine]:
		node.hide()
		node.modulate.a = 1.0
	plan = {}
	hide()
	emit_signal("finished")
