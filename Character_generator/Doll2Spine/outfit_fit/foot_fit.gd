extends Reference

# Closed stockings use a shared full-leg drawing. With the split leg rig,
# the foot comes from a different drawing (ShinL/R) with its own skinning.
# Only use matching cuts; e.g. the paw, open-toe and lace profiles differ.
const CUTS = {
	"ShinL": ["legl_armor1", "legl_armor_latex", "legl_armor_gipure1", "legl_underwear2", "legl_armor_cloth"],
	"ShinR": ["legr_armor1", "legr_armor_latex", "legr_armor_gipure1", "legr_armor_underwear2", "legr_armor_cloth"]
}
const BOOTS = {"ShinL": "legl_armor_plate2", "ShinR": "legr_armor_plate2"}
const SANTA = preload("../doll2_character_presets.gd").SANTA_PATH
const SANTA_LEGS = {"ShinL": SANTA + "legl_santa", "ShinR": SANTA + "legr_santa"}
const SANTA_SHINS = {"ShinL": SANTA + "shinl_santa", "ShinR": SANTA + "shinr_santa"}
const CLAW_RIM = {"ShinL": Vector2(19, 24), "ShinR": Vector2(15, 22)}
# Already matching footwear can still clip at the outline. Match both
# drawings: the same latex cut name is also used on the female rig, and
# a closed boot and an open shoe can belong to the same clothing family.
# Leg drawing -> cut -> (side allowance, toe allowance) in drawing units.
const RIM_CUTS = {
	"legl_m": {"legl_armor_latex": Vector2(7, 13)},
	"legr_m": {"legr_armor_latex": Vector2(7, 13)},
	"00_body_nude_female/legr_orc": {"legr_armor_cloth_beastkin": Vector2(7, 0)},
	"00_body_nude_female/ShinR": {
		SANTA + "shinr_santa": Vector2(0, 7),
		"legr_armor_playboy": Vector2(0, 6)
	}
}
var _joins = []
var _rims = []
var _cache = {}


# Cross sections in the two source drawings. Align ankle centres, then
# follow the change of direction at the instep. Keep a small allowance
# around the mapped foot so the stocking contour remains outside the skin.
func _foot_uv(p, left, clawed):
	if clawed:
		# The orc shin has a wider toe fan and a longer forefoot. Both
		# stocking variants use the same drawing around the ankle and toes.
		var toe = smoothstep(1420.0, 1495.0, p.y) if left else smoothstep(1440.0, 1505.0, p.y)
		var y = p.y - 471.0
		if left:
			y += toe * (10.0 - max(0.0, 421.0 - p.x) * 0.46 - max(0.0, p.x - 422.0) * 0.35)
			y += 5.0 * smoothstep(1490.0, 1505.0, p.y)
			return Vector2(172.0 + (p.x - 423.0) * (1.18 + 0.16 * toe) - 16.0 * toe, y)
		y += toe * (7.0 - max(0.0, 451.0 - p.x) * 0.5 - max(0.0, p.x - 480.0) * 0.15)
		y += 4.0 * smoothstep(1490.0, 1505.0, p.y)
		var right = 671.0 + (p.x - 475.0) * (1.15 + 0.09 * toe) + 50.0 * toe
		right -= 6.0 * (1.0 - smoothstep(447.0, 462.0, p.x)) * smoothstep(1380.0, 1430.0, p.y) * (1.0 - toe)
		right += clamp(p.y - 1400.0, 0.0, 40.0) * 0.06
		right += 7.0 * smoothstep(470.0, 500.0, p.x) * smoothstep(1425.0, 1465.0, p.y) * (1.0 - smoothstep(1480.0, 1510.0, p.y))
		return Vector2(right, y)
	var x
	if left:
		x = 169.0 + (p.x - 423.0) * 1.18
		x -= clamp(p.y - 1440.0, 0.0, 50.0) * 0.12
	else:
		x = 673.0 + (p.x - 475.0) * 1.18
		x += clamp(p.y - 1400.0, 0.0, 40.0) * 0.135
		x += clamp(p.y - 1440.0, 0.0, 70.0) * 0.435
	return Vector2(x, p.y - 471.0)


func _art(mesh, i):
	return Vector2(mesh.uvs[i] * mesh.width, mesh.uvs[i+1] * mesh.height)


# Extrapolate the stocking's outer rim with the triangle requiring the
# least negative barycentric weight. Clamping it to skin would shrink it.
func _pin(q, uv, tri):
	var best = -INF
	var pin = []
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
		var score = min(min(s, t), 1.0 - s - t)
		if score > best:
			pin = [a, b, c, 1.0 - s - t, s, t]
			best = score
	return pin


func _bindings(shin, sock, left, clawed):
	var uv = PoolVector2Array()
	for i in range(0, shin.uvs.size(), 2):
		uv.append(_art(shin, i))
	var pins = []
	for i in range(0, sock.uvs.size(), 2):
		var p = _art(sock, i)
		if p.y <= 1230.0:
			continue
		var pin = _pin(_foot_uv(p, left, clawed), uv, shin.triangles)
		if !pin.empty():
			pins.append([i / 2, smoothstep(1230.0, 1360.0, p.y), pin])
	return pins


func _bind_rim(leg, shoe):
	if !leg or !shoe:
		return
	var body = leg.attachment._attachment_name
	var cut = shoe.attachment._attachment_name
	var side = leg.slot.name
	var profile = RIM_CUTS.get(body, {}).get(cut)
	# Both the split and the whole boot must clear the same clawed toes.
	if CLAW_RIM.has(side) and body == "00_body_nude_female/" + side + "_orc":
		if cut.trim_suffix("_beastkin") in [SANTA_LEGS[side], SANTA_SHINS[side]]:
			profile = CLAW_RIM[side] * (1.0 if cut.ends_with("_beastkin") else 0.8)
	if profile == null:
		return
	var mesh = shoe.attachment
	var bottom = -INF
	for i in range(0, mesh.uvs.size(), 2):
		bottom = max(bottom, _art(mesh, i).y)
	var ankle = []
	var toe = []
	var weights = []
	for i in range(0, mesh.uvs.size(), 2):
		var depth = bottom - _art(mesh, i).y
		if depth <= 15.0:
			toe.append(i / 2)
		elif depth >= 65.0 and depth <= 145.0:
			ankle.append(i / 2)
		var front = 1.0 - smoothstep(10.0, 70.0, depth)
		var width = profile.x * (1.0 - smoothstep(125.0, 185.0, depth))
		if profile.y == 0.0:
			width *= 1.0 - front # Ankle only. Preserve the pointed toe.
		if width > 0.0 or front * profile.y > 0.0:
			weights.append([i / 2, width, front * profile.y])
	if !ankle.empty() and !toe.empty():
		_rims.append([leg, shoe, ankle, toe, weights])


func bind(model):
	_joins.clear()
	_rims.clear()
	var parts = {}
	for rec in model.mesh_records:
		if !rec.slot.name in ["ShinL", "ShinR", "HipL_up", "HipR_up", "equip_leg_left", "equip_leg_right",
				"leg_left", "leg_right", "equip_shin_right", "equip_shin_left"]:
			continue
		# Animated draw order can change the mask without a rebuild.
		if rec.mod_texture == null and rec.attachment.has("triangles"):
			parts[rec.slot.name] = rec
	_bind_rim(parts.get("leg_right"), parts.get("equip_leg_right"))
	_bind_rim(parts.get("leg_left"), parts.get("equip_leg_left"))
	if model.doll_id != "female":
		return
	_bind_rim(parts.get("ShinR"), parts.get("equip_leg_right"))
	_bind_rim(parts.get("ShinR"), parts.get("equip_shin_right"))
	_bind_rim(parts.get("ShinL"), parts.get("equip_leg_left"))
	_bind_rim(parts.get("ShinL"), parts.get("equip_shin_left"))
	for side in CUTS:
		var shin = parts.get(side)
		var sock = parts.get("equip_leg_left" if side == "ShinL" else "equip_leg_right")
		if !shin or !sock:
			continue
		var body = shin.attachment._attachment_name
		var cut = sock.attachment._attachment_name
		var standard = "00_body_nude_female/" + side
		var clawed = body == standard + "_orc"
		if !clawed and body != standard:
			continue
		var profile = cut.trim_suffix("_beastkin") if clawed else cut
		var resized = model.height_tier != model.MODIFIERS.HEIGHT_DEFAULT or clawed
		var boot = profile == BOOTS[side] or (resized and cut == SANTA_LEGS[side])
		if !boot and !profile in CUTS[side]:
			continue
		# The same stocking can be worn on two unrelated shin meshes.
		var key = [body, cut]
		if !_cache.has(key):
			_cache[key] = _bindings(shin.attachment, sock.attachment, side == "ShinL", clawed)
		var hip = parts.get("HipL_up" if side == "ShinL" else "HipR_up") if clawed and !boot else null
		_joins.append([shin, sock, _cache[key], hip, boot])


# At a deep bend the two sides of the inner crease belong to different
# limbs. Let each follow its own silhouette, leaving the stocking welt free.
func _fit_crease(points, sock, limb, thigh, left, scale):
	if !limb.polygon.visible or !limb.clipping.empty():
		return points
	var hull = PoolVector2Array()
	var body = limb.polygon.polygon
	var count = int(limb.attachment.get("hull", 0))
	if count < 3 or count > body.size():
		return points
	for i in range(count):
		hull.append(body[i])
	for i in range(min(int(sock.get("hull", 0)), points.size())):
		var uv = _art(sock, 2 * i)
		if (uv.x < 423.0 if left else uv.x > 460.0):
			continue
		var y = uv.y
		var fade = smoothstep(940, 985, y) * (1.0 - smoothstep(1045, 1095, y)) if thigh else \
				smoothstep(1170, 1210, y) * (1.0 - smoothstep(1270, 1320, y))
		if fade <= 0 or !Geometry.is_point_in_polygon(points[i], hull):
			continue
		var delta = Vector2(INF, INF)
		for j in range(count):
			var d = Geometry.get_closest_point_to_segment_2d(points[i], hull[j], hull[(j + 1) % count]) - points[i]
			if d.length_squared() < delta.length_squared():
				delta = d
		points[i] += delta.normalized() * min(22.0 * scale, delta.length() + 3.0 * scale) * fade
	return points


# A triangle at the toe (stockings) or ankle (boots) can be folded before
# fitting. Use the drawing's winding there so the guard permits recovery.
func _toe_guard(mesh, original, points, boot = false):
	var tri = mesh.triangles
	var guard = null
	for i in range(0, tri.size(), 3):
		var a = int(tri[i])
		var b = int(tri[i + 1])
		var c = int(tri[i + 2])
		if mesh.uvs[2*a+1] * mesh.height < (1230.0 if boot else 1400.0):
			continue
		var before = (original[b] - original[a]).cross(original[c] - original[a])
		var after = (points[b] - points[a]).cross(points[c] - points[a])
		if before * after >= 0.0:
			continue
		var p = _art(mesh, 2*a)
		if after * (_art(mesh, 2*b) - p).cross(_art(mesh, 2*c) - p) > 0.0:
			if guard == null:
				guard = tri.duplicate()
			guard[i] = b # Skip just this face in the guard, not the rendered mesh.
	return tri if guard == null else guard


func _ready_pair(shin, sock):
	return shin.clipping.empty() and sock.clipping.empty() and \
			is_instance_valid(shin.polygon) and is_instance_valid(sock.polygon) and \
			shin.polygon.visible and sock.polygon.visible and min(shin.polygon.color.a, sock.polygon.color.a) > 0.001 and \
			shin.polygon.polygon.size() * 2 == shin.attachment.uvs.size() and sock.polygon.polygon.size() * 2 == sock.attachment.uvs.size()


func _centre(points, indices):
	var centre = Vector2.ZERO
	for i in indices:
		centre += points[i]
	return centre / indices.size()


# Work in the posed shoe's own axes, even with the ankle rotated.
func _fit_rim(model, pair):
	var shoe = pair[1]
	if !_ready_pair(pair[0], shoe):
		return
	var original = shoe.polygon.polygon
	var centre = _centre(original, pair[2])
	var axis = (_centre(original, pair[3]) - centre).normalized()
	var side = axis.tangent()
	var points = original
	var scale = model._display_scale()
	for entry in pair[4]:
		var i = entry[0]
		var width = clamp((original[i] - centre).dot(side) / (22.0 * scale), -1.0, 1.0)
		points[i] += (side * width * entry[1] + axis * entry[2]) * scale
	shoe.polygon.polygon = model._limit_mesh_folds(points, original, shoe.attachment.triangles)


func apply(model):
	for pair in _joins:
		var shin = pair[0]
		var sock = pair[1]
		if pair[4] and model.pose_transition_elapsed < model.POSE_TRANSITION_DURATION:
			continue
		if !_ready_pair(shin, sock):
			continue
		var foot = shin.polygon.polygon
		var original = sock.polygon.polygon
		var points = original
		var reach = 0.0
		for entry in pair[2]:
			var pin = entry[2]
			var target = foot[pin[0]] * pin[3] + foot[pin[1]] * pin[4] + foot[pin[2]] * pin[5]
			points[entry[0]] = original[entry[0]].linear_interpolate(target, entry[1])
			reach = max(reach, original[entry[0]].distance_squared_to(points[entry[0]]))
		if pair[3] != null:
			var left = shin.slot.name == "ShinL"
			points = _fit_crease(points, sock.attachment, pair[3], true, left, model._display_scale())
			points = _fit_crease(points, sock.attachment, shin, false, left, model._display_scale())
		# During a blend the full-leg garment can already be at the destination
		# while the shin is still travelling. Fade in over one foot length.
		if model.pose_transition_elapsed < model.POSE_TRANSITION_DURATION:
			var weight = 1.0 - smoothstep(115.0, 220.0, sqrt(reach) / model._display_scale())
			if weight <= 0.0:
				continue
			if weight < 1.0:
				for i in range(points.size()):
					points[i] = original[i].linear_interpolate(points[i], weight)
		var guard = sock.attachment.triangles
		if pair[3] != null or pair[4]:
			guard = _toe_guard(sock.attachment, original, points, pair[4])
		sock.polygon.polygon = model._limit_mesh_folds(points, original, guard)
	# Leave space around the toes only after locating the boot on the shin.
	if model.pose_transition_elapsed >= model.POSE_TRANSITION_DURATION:
		for pair in _rims:
			_fit_rim(model, pair)
