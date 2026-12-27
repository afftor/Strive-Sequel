extends Reference

const PROFILES = preload("contacts.gd")
const MAX_PULL = 12.0
const RADIUS = 78.0
# These cuts already use both edges while blending poses. The radii are
# in drawing units. Other cuts share the pull only after the blend ends.
const RETURN_RADIUS = {
	"torso_armor_waitress": 102.0, "pelvis_armor_cloth": 112.0, "torso_underwear2": 120.0
}
# On continuous side panels the upper edge belongs to the cups. Fade the
# correction back to the authored waist weights between these art-space rows.
const UNDERBUST = {"torso_underwear2": Vector2(605, 710)}
var _joins = []
var _blend_joins = []
var _insert = false
var _layers = []
var _crossing = []
var _cache = {}
var _panel = null
var _cup = null
var _weights = []


# Reproject art coordinates onto the selected cut. No persistent vertex IDs.
func _pin(q, uv, tri):
	for i in range(0, tri.size(), 3):
		var a = int(tri[i])
		var b = int(tri[i+1])
		var c = int(tri[i+2])
		var x = uv[b] - uv[a]
		var y = uv[c] - uv[a]
		var det = x.cross(y)
		if abs(det) < 0.00001:
			continue
		var s = (q - uv[a]).cross(y) / det
		var t = x.cross(q - uv[a]) / det
		if min(min(s, t), 1.0 - s - t) >= -0.0001:
			return [a, b, c, 1.0 - s - t, s, t]
	return []


func _art(mesh):
	var uv = PoolVector2Array()
	for i in range(0, mesh.uvs.size(), 2):
		uv.append(Vector2(mesh.uvs[i] * mesh.width, mesh.uvs[i+1] * mesh.height))
	return uv


func _bind(upper, lower, strips, radius = RADIUS):
	var a = _art(upper)
	var b = _art(lower)
	var result = []
	for strip in strips:
		var band = []
		for p in strip:
			var q = Vector2(p[0], p[2])
			var u = _pin(Vector2(p[0], p[1]), a, upper.triangles)
			var v = _pin(q, b, lower.triangles)
			if u.empty() or v.empty():
				continue
			var weights = []
			for i in range(b.size()):
				var d = b[i].distance_to(q)
				if d < radius:
					weights.append([i, 1.0 - smoothstep(24.0, radius, d)])
			band.append([u, v, weights, abs(p[2] - p[1])])
		if band.size() >= 2:
			result.append(band)
	return [result, b]


func _bindings(upper, lower, strips):
	var reverse = []
	for strip in strips:
		var band = []
		for p in strip:
			band.push_front([p[0], p[2], p[1]])
		reverse.append(band)
	return [_bind(upper, lower, strips), _bind(lower, upper, reverse, RETURN_RADIUS.get(lower._attachment_name, 110.0))]


func bind(model):
	_joins.clear()
	_blend_joins.clear()
	_panel = null
	_cup = null
	_weights.clear()
	_layers.clear()
	_crossing.clear()
	if model.doll_id != "female":
		return
	_insert = model.axis_values.get("pregnancy", "none") != "none"
	var parts = {}
	for rec in model.mesh_records:
		if _insert and rec.slot.name in ["equip_belly", "equip_pregnancy_up"]:
			if rec.mod_texture == null and rec.attachment.has("triangles"):
				_layers.append(rec)
			continue
		if !rec.slot.name in ["equip_torso", "equip_breasts", "equip_pelvis",
				"equip_arm_left", "equip_arm_right", "equip_shoulder_left", "equip_shoulder_right"]:
			continue
		# A draw-order key can add or remove clipping without rebuilding.
		# Bind the original triangles here and check the current mask in apply.
		if rec.mod_texture == null and rec.attachment.has("triangles"):
			parts[rec.attachment._attachment_name] = rec
	_bind_contacts(model, parts, PROFILES.CONTACTS, true)
	_bind_contacts(model, parts, PROFILES.SETTLED, false)


func _bind_contacts(model, parts, contacts, blend):
	for lower in parts:
		for upper in contacts.get(lower, {}):
			if !parts.has(upper):
				continue
			# The belly insert has its own waist seam. Keep the underbust
			# correction away from the belt and lower insert.
			if _insert and parts[lower].slot.name == "equip_pelvis":
				continue
			if UNDERBUST.has(lower) and parts[upper].slot.name == "equip_breasts":
				_panel = parts[lower]
				_cup = parts[upper]
				if !_insert:
					_bind_panel(model, _panel.attachment, UNDERBUST[lower])
			var key = [upper, lower]
			if !_cache.has(key):
				_cache[key] = _bindings(parts[upper].attachment, parts[lower].attachment, contacts[lower][upper])
			var directions = _cache[key]
			var forward = [parts[upper], parts[lower], directions[0]]
			var reverse = [parts[lower], parts[upper], directions[1]]
			if blend and !_insert:
				_blend_joins.append(forward)
				if RETURN_RADIUS.has(lower):
					_blend_joins.append(reverse)
			# Moving Hara's transparent cups exposes a second outline.
			# Fit the panel to the authored cups, as for the maternity insert.
			var keep_cups = _insert or model.active_named_preset == "hara"
			if keep_cups and (UNDERBUST.has(lower) or UNDERBUST.has(upper)):
				if _insert and UNDERBUST.has(lower):
					_bind_insert(directions[0], UNDERBUST[lower])
				_joins.append(forward if UNDERBUST.has(lower) else reverse)
				continue
			if !_insert or parts[lower].slot.name != "equip_torso":
				_joins.append(forward)
			if !_insert or parts[upper].slot.name != "equip_torso":
				_joins.append(reverse)


# The transparent cups already fit the skin. At a continuous underbust,
# bind the panel and its matching whole/split maternity inserts to the
# same crossing, otherwise the three drawings produce separate borders.
func _bind_insert(binding, fade):
	var center = _panel.attachment.width * 0.5
	var anchor = Vector2.ZERO
	var supports = []
	for strip in binding[0]:
		for pin in strip:
			var q = _point(binding[1], pin[1])
			if q.y < fade.x - 40.0 or abs(q.x - center) > 80.0:
				continue
			supports.append([pin[0], q])
			if abs(q.x - center) < 5.0:
				anchor = q
				_crossing = [supports, pin[1], pin[0]]
	if _crossing.empty():
		return
	for sample in supports:
		sample[1] -= anchor
	_layers.append(_panel)
	for rec in _layers:
		var uv = _art(rec.attachment)
		var local = []
		for i in range(uv.size()):
			# Keep the shoulder straps and the lower join at the waist fixed.
			var weight = smoothstep(505.0, 568.0, uv[i].y) * (1.0 - smoothstep(fade.x, fade.y, uv[i].y))
			weight *= 1.0 - smoothstep(65.0, 97.0, abs(uv[i].x - center))
			if weight > 0:
				local.append([i, uv[i] - anchor, weight])
		_weights.append(local)


func _fit_insert(model):
	if _crossing.empty():
		return
	for rec in _layers + [_cup]:
		if !is_instance_valid(rec.polygon) or !rec.polygon.visible or rec.polygon.color.a <= 0.001 \
				or !rec.clipping.empty() or rec.polygon.polygon.size() != rec.uvs.size():
			return
	var parent = model._pose_for(_panel.slot).get("spine3")
	if parent == null:
		return
	var scale = model._display_scale()
	var up = Vector2(parent.a, -parent.c).normalized()
	var origin = _point(_panel.polygon.polygon, _crossing[1])
	var gap = (_point(_cup.polygon.polygon, _crossing[2]) - origin).dot(up) + 3.0 * scale
	gap = clamp(gap, 0.0, 3.0 * MAX_PULL * scale)
	origin += up * gap
	# A moving cup can lift one side higher than the crossing. Taper
	# its extra lift laterally instead of lifting the entire panel again.
	var lifts = []
	for support in _crossing[0]:
		var height = (_point(_cup.polygon.polygon, support[0]) - origin).dot(up) / scale + support[1].y + 1.5
		if height > 0.0:
			lifts.append([support[1].x, min(height, MAX_PULL)])
	var frame = Transform2D(-up.tangent() * scale, -up * scale, origin)
	for k in range(_layers.size()):
		var rec = _layers[k]
		var original = rec.polygon.polygon
		var points = original
		for entry in _weights[k]:
			var extra = 0.0
			for lift in lifts:
				extra = max(extra, lift[1] - 0.42 * abs(entry[1].x - lift[0]))
			var target = frame.xform(entry[1]) + up * (extra * scale)
			points[entry[0]] = original[entry[0]].linear_interpolate(target, entry[2])
		rec.polygon.polygon = model._limit_mesh_folds(points, original, rec.attachment.triangles)


func _bind_panel(model, mesh, fade):
	# Only the two sternum controls have the waist translation at this seam.
	# The central crossing on spine3 must not move with the sides.
	var v = mesh.vertices
	if v.size() == mesh.uvs.size():
		return
	var cursor = 0
	for i in range(0, mesh.uvs.size(), 2):
		var count = int(v[cursor])
		cursor += 1
		var weight = 0.0
		for _joint in range(count):
			if model.bone_names_by_index[int(v[cursor])] in ["sternum_l", "sternum_r"]:
				weight += v[cursor + 3]
			cursor += 4
		weight *= 1.0 - smoothstep(fade.x, fade.y, mesh.uvs[i + 1] * mesh.height)
		if weight > 0.0:
			_weights.append([i / 2, weight])


func _fit_panel(model):
	var drop = -float(model.proportions.get("waist_height", 0.0))
	if drop <= 0.0 or _weights.empty():
		return
	for rec in [_panel, _cup]:
		if !is_instance_valid(rec.polygon) or !rec.polygon.visible or rec.polygon.color.a <= 0.001 \
				or !rec.clipping.empty() or rec.polygon.polygon.size() != rec.uvs.size():
			return
	# Undo just the negative local-X slider offset in its animated parent
	# frame. Keep waist width, rotation, breathing and the garment's deform.
	var parent = model._pose_for(_panel.slot).get("spine3")
	if parent == null:
		return
	var lift = Vector2(parent.a, -parent.c) * (drop * model._display_scale())
	var original = _panel.polygon.polygon
	var points = original
	for entry in _weights:
		points[entry[0]] += lift * entry[1]
	_panel.polygon.polygon = model._limit_mesh_folds(points, original, _panel.attachment.triangles)


func _point(points, pin):
	return points[pin[0]] * pin[3] + points[pin[1]] * pin[4] + points[pin[2]] * pin[5]


# Blend the normal directions from neighbouring pins. Picking only the
# strongest direction makes adjacent vertices on a V-shaped edge diverge.
func _close(band, up, down, scale, shifts, settled, waist):
	var a = PoolVector2Array()
	var b = PoolVector2Array()
	for pin in band:
		a.append(_point(up, pin[0]))
		b.append(_point(down, pin[1]))
	for i in range(band.size()):
		var l = max(0, i - 1)
		var r = min(i + 1, band.size() - 1)
		var first = a[r] - a[l]
		var second = b[r] - b[l]
		if first.dot(second) <= 0:
			continue
		var normal = -(first + second).normalized().tangent()
		var gap = (b[i] - a[i]).dot(normal) / scale
		# An antialiased, almost butt-jointed edge needs a little overlap.
		# At the belt, also line up the ends of the trim along the seam.
		var tight = settled and (waist or _insert) and band[i][3] < 7.0
		if tight:
			gap += 3.0
		var lift = -normal * clamp(gap * 1.15, 0.0, MAX_PULL)
		if tight and waist:
			var tangent = normal.tangent()
			var slide = (a[i] - b[i]).dot(tangent) / scale
			lift += tangent * clamp(slide * 0.65, -8.0, 8.0)
		if lift.length_squared() <= (0.25 if settled else 0.0):
			continue
		lift *= scale
		for pair in band[i][2]:
			var delta = lift * pair[1]
			var amount = delta.length_squared()
			if !shifts.has(pair[0]):
				shifts[pair[0]] = [Vector2.ZERO, 0.0]
			var acc = shifts[pair[0]]
			acc[0] += delta * amount
			acc[1] = max(acc[1], amount)


func _constrain(model, down, shifts, art, tri):
	var proposed = down
	for i in shifts:
		proposed[i] += shifts[i][0].normalized() * sqrt(shifts[i][1])
	# Preserve already folded faces. An extra pull can increase their area
	# even if it would not introduce a new inversion.
	for i in range(0, tri.size(), 3):
		var a = int(tri[i])
		var b = int(tri[i+1])
		var c = int(tri[i+2])
		var initial = (art[b] - art[a]).cross(art[c] - art[a])
		if initial * (down[b] - down[a]).cross(down[c] - down[a]) < 0:
			proposed[a] = down[a]
			proposed[b] = down[b]
			proposed[c] = down[c]
	proposed = model._limit_mesh_folds(proposed, down, tri)
	# Limit differential motion, independent of the size of the doll.
	var factor = 1.0
	for i in range(tri.size()):
		var a = int(tri[i])
		var b = int(tri[i - 2 if i % 3 == 2 else i + 1])
		var extra = proposed[a].distance_to(proposed[b]) - down[a].distance_to(down[b])
		if extra > 0.0:
			var budget = min(5.0 * model._display_scale(), 0.32 * down[a].distance_to(down[b]))
			factor = min(factor, budget / extra)
	if factor < 1.0:
		for i in shifts:
			proposed[i] = down[i].linear_interpolate(proposed[i], factor)
	return proposed


func _solve(model, join, settled):
	var upper = join[0]
	var lower = join[1]
	# Underwear 2's cups follow their authored skinning. The waist panel
	# can close the seam against them, but must never pull them along.
	if lower.slot.name == "equip_breasts" and str(lower.attachment._attachment_name).begins_with("tits_underwear2_"):
		return false
	if !upper.clipping.empty() or !lower.clipping.empty():
		return false
	if !is_instance_valid(upper.polygon) or !is_instance_valid(lower.polygon):
		return false
	if min(upper.polygon.color.a, lower.polygon.color.a) <= 0.001 or !upper.polygon.visible or !lower.polygon.visible:
		return false
	var up = upper.polygon.polygon
	var down = lower.polygon.polygon
	if up.size() != upper.uvs.size() or down.size() != lower.uvs.size():
		return false
	var waist = lower.slot.name == "equip_pelvis" or upper.slot.name == "equip_pelvis"
	var shifts = {}
	for band in join[2][0]:
		_close(band, up, down, model._display_scale(), shifts, settled, waist)
	if shifts.empty():
		return false
	lower.polygon.polygon = _constrain(model, down, shifts, join[2][1], lower.attachment.triangles)
	return true


func apply(model):
	if _panel != null and !_insert:
		_fit_panel(model)
	if model.pose_transition_elapsed < model.POSE_TRANSITION_DURATION:
		for join in _blend_joins:
			_solve(model, join, false)
		return
	# A short edge can exhaust one side's stretch budget. Share remaining
	# separation across both pieces using the actual constrained positions.
	for _pass in range(3):
		var moved = false
		for join in _joins:
			if _solve(model, join, true):
				moved = true
		if !moved:
			break
	if _insert:
		_fit_insert(model)
