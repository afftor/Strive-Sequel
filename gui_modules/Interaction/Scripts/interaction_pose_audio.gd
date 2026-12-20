extends Node

# Each WAV's strongest transient is partway through the recording (seconds).
const STROKES = [
	[preload("res://assets/sounds/sounds/interaction_penetration_a.wav"), 0.065],
	[preload("res://assets/sounds/sounds/interaction_penetration_b.wav"), 0.068],
]
# Schlicks (Freesound 685032, CC0), takes 07, 04 and 12.
const ORAL = [
	[preload("res://assets/sounds/sounds/interaction_oral_a.wav"), 0.075],
	[preload("res://assets/sounds/sounds/interaction_oral_b.wav"), 0.075],
	[preload("res://assets/sounds/sounds/interaction_oral_c.wav"), 0.075],
]
# The mouth and lower body reach the same key. When there's just one
# contact per cycle, alternate the two sounds on that shared beat.
enum Contact { LOWER, MOUTH, SHARED }
const SPURTS = [
	[preload("res://assets/sounds/sounds/interaction_orgasm_b.wav"), 0.100],
	[preload("res://assets/sounds/sounds/interaction_orgasm_c.wav"), 0.1035],
]
# The contact keys in the 15-frame Spine takes are frames 4 and (double only) 8.
const CONTACT = 4.0 / 15.0
const SPURT_VISIBLE = 1.0 / 30.0
const PITCH_VARIATION = 0.08
# Even the fastest pitch must leave enough audio before the earliest peak.
const STROKE_LEAD = 0.065 / (1.0 + PITCH_VARIATION)
const SPURT_LEAD = 0.100 / (1.0 + PITCH_VARIATION)

var model = null
var rng = RandomNumberGenerator.new()
var voices = []
var next_voice = 0
var next_lower = 0
var next_mouth = 0
var shared_mouth = false
var spurt = 0
var output_delay = 0.0
var covered = 0.0
var pending = null


func _ready():
	rng.randomize()
	next_lower = rng.randi_range(0, STROKES.size() - 1)
	next_mouth = rng.randi_range(0, ORAL.size() - 1)
	shared_mouth = rng.randi_range(0, 1) == 1
	spurt = rng.randi_range(0, 1)
	# The two offset contacts can overlap during the accelerated finish.
	for _i in range(4):
		var voice = AudioStreamPlayer.new()
		voice.bus = "Sound"
		add_child(voice)
		voices.append(voice)


func watch(value):
	if is_instance_valid(model) and model == value:
		return
	stop()
	if is_instance_valid(model):
		model.disconnect("motion_advanced", self, "_advance")
		model.disconnect("tree_exiting", self, "stop")
	model = value
	if model != null:
		output_delay = clamp(AudioServer.get_output_latency(), 0.0, 0.1)
		model.connect("motion_advanced", self, "_advance")
		model.connect("tree_exiting", self, "stop")


func stop():
	covered = 0.0
	pending = null
	for voice in voices:
		voice.stop()


func _advance(pose, step, delta):
	if delta <= 0.0:
		return
	var clock = model._cum_schedule() if model.cum_enabled else null
	if clock != null:
		# One soft accent on the partner's first pulse. The receiver's own
		# contractions share the motion clock but have no emission sound.
		var until = clock.peak_start + SPURT_VISIBLE - clock.elapsed
		var trigger = output_delay + SPURT_LEAD
		if until >= 0.0 and until <= trigger and until + delta > trigger and model.has_partner_finish():
			_play(SPURTS[spurt], until, 1.0)
			spurt = 1 - spurt
		if clock.master.empty() or clock.elapsed >= clock.peak_start:
			covered = 0.0
			pending = null
			return

	# Grinding reuses the missionary take without a penetrating partner.
	if pose.empty():
		return
	var info = model.composed_info[pose]
	var roles = info.slots.values()
	var mouth = "mouth" in roles
	var lower = "vaginal" in roles or "anal" in roles
	if !mouth and !lower:
		return
	var duration = float(model.animation_durations[pose])
	var lead = output_delay + STROKE_LEAD
	var now
	var future
	if clock != null:
		# Use the same acceleration and braking as the renderer. Never interpret
		# the held pose's tremor or the subsequent breathing as new strokes.
		now = model._cum_master_position(clock, clock.elapsed)
		step = now - model._cum_master_position(clock, max(0.0, clock.elapsed - delta))
		future = model._cum_master_position(clock, min(clock.peak_start, clock.elapsed + lead))
	else:
		now = float(model.animation_times[pose])
		future = now + model._pose_start_delta(pose, lead, false) * model.pose_speed
	if pending != null:
		_retime_stroke(step, delta, lead, future - now)
	# Track the part already sounded in animation seconds. A slider slowdown
	# can move the forecast backwards, but must not replay a pending contact.
	var previous = now - step + covered
	covered = max(previous, future) - now
	if future <= previous:
		return
	var double = info.owners.lower == "double_pen"
	var first = Contact.LOWER
	if mouth:
		first = Contact.SHARED if lower and !double else Contact.MOUTH
	_contact(CONTACT, duration, previous, now, future, lead, first, 1.0 if double or mouth else 3.0)
	if double:
		_contact(2.0 * CONTACT, duration, previous, now, future, lead, Contact.LOWER, 1.0)


func _contact(phase, duration, previous, now, future, lead, kind, gain_db):
	var target = future - fposmod(future - duration * phase, duration)
	if target <= previous or target < now - 0.02:
		return
	var until = lead * (target - now) / max(0.00001, future - now)
	var clip = _next_contact_clip(kind)
	var voice = _play(clip, until, gain_db)
	if !model.cum_enabled:
		pending = {"voice": voice, "peak": clip[1], "distance": target - now, "until": until}


func _next_contact_clip(kind):
	if kind == Contact.SHARED:
		shared_mouth = !shared_mouth
		kind = Contact.MOUTH if shared_mouth else Contact.LOWER
	if kind == Contact.MOUTH:
		var oral = ORAL[next_mouth]
		# A nonzero random step gives each other recording an equal chance.
		next_mouth = (next_mouth + rng.randi_range(1, ORAL.size() - 1)) % ORAL.size()
		return oral
	var stroke = STROKES[next_lower]
	next_lower = (next_lower + 1) % STROKES.size()
	return stroke


# A slider jump can move the contact while the quiet lead-in is playing.
# Keep the same sample and pitch. Once the accent is buffered it is too late.
func _retime_stroke(step, delta, lead, travel):
	pending.distance -= step
	pending.until -= delta
	if pending.until <= output_delay + AudioServer.get_time_to_next_mix() + 0.010:
		pending = null
		return
	var until = lead * pending.distance / max(0.00001, travel)
	if abs(until - pending.until) < 0.012:
		return
	if until > lead:
		if pending.until != INF:
			pending.voice.stop()
			pending.until = INF
	else:
		_start(pending.voice, pending.peak, until)
		pending.until = until


func _play(clip, until, gain_db):
	var voice = voices[next_voice]
	next_voice = (next_voice + 1) % voices.size()
	voice.stream = clip[0]
	voice.pitch_scale = rng.randf_range(1.0 - PITCH_VARIATION, 1.0 + PITCH_VARIATION)
	voice.volume_db = gain_db
	_start(voice, clip[1], until)
	return voice


func _start(voice, peak, until):
	# Skip only the leading audio that would put the accent past its frame.
	var delay = output_delay + max(0.0, AudioServer.get_time_to_next_mix())
	voice.play(clamp(peak - (until - delay) * voice.pitch_scale, 0.0, peak - 0.010))
