extends Reference

const PROFILES = preload("garment_profiles.gd")


# These takes omit an early key present in double_pen/test_combo. Borrow the
# right stocking's motion only over the slipping intervals and ease back
# to the original curves. Composed poses can retime the lower-body region.
static func match_stocking_motion(model, sampled, animation_name, skin_name, attachment_name, time):
	if !attachment_name in PROFILES.MAID_RIGHT:
		return
	var take = str(model.composed_info.get(animation_name, {}).get("owners", {}).get("lower", animation_name))
	if sampled.empty() or !(take in ["anal_missionary", "sex_missionary", "sex_fingers", "sex_fingers_anal"]):
		return
	if take != animation_name:
		var duration = float(model.animation_durations.get(animation_name, 0.0))
		if duration <= 0.0:
			return
		time *= float(model.animation_durations.get(take, duration)) / duration
	var amount = smoothstep(0.0, 0.025, time) * (1.0 - smoothstep(0.105, 0.1333, time))
	if attachment_name == "legr_armor1_beastkin":
		amount = max(amount, smoothstep(0.325, 0.39, time) * (1.0 - smoothstep(0.443, 0.5, time)))
	if amount <= 0.0:
		return
	var tracks = model._animation_data("double_pen").get("attachments", {}).get(skin_name, {}).get("equip_leg_right", {})
	var reference = tracks.get(attachment_name, {}).get("deform", [])
	if reference.empty():
		return
	var fitted = model._sample_deform_timeline(reference, time, sampled.size())
	for i in range(sampled.size()):
		sampled[i] = lerp(float(sampled[i]), float(fitted[i]), amount)


# Gear on the old leg chain and the split body use different weights. Transfer
# the visible body's slider displacement at the garment's neutral position.
# Spine's animation deform and the original clearance remain in the baseline.
# A fold may intentionally reverse triangles where the shin overlaps the thigh.
# Keep Spine's draw order and deformation there, including rigid knee details.
static func fit(model, points, slot, attachment, deform, pose, cache):
	if model.doll_id != "female":
		return points
	var legs = float(model.proportions.get("legs", 1.0))
	var scaled = !is_equal_approx(legs, 1.0)
	var fitted_knee = attachment.get("_attachment_name", "") in PROFILES.UNDERWEAR_STOCKINGS
	if (!scaled and !fitted_knee) or !model._anatomy_animation_active():
		return points
	if cache == null:
		cache = {}
	var side = "L" if slot.name == "equip_leg_left" else "R"
	var key = "split_gear/" + side
	if !cache.has(key):
		cache[key] = _split_leg_motion_field(model, side, legs, cache)
	var field = cache[key]
	if scaled:
		points = _fit_split_leg_gear(model, points, attachment, deform, pose, cache, legs, field)
	if fitted_knee:
		points = _fit_underwear_knee(model, points, side, attachment, pose, field.get("boundary", []))
	return points


static func _fit_split_leg_gear(model, points, attachment, deform, pose, cache, legs, field):
	if field.empty():
		return points
	var baseline = model._mesh_points(attachment.vertices, attachment.get("uvs", []).size(), deform, pose, model._body_fit.neutral_leg_rows(pose, legs, cache))
	var scale = model._display_scale()
	var result = PoolVector2Array(points)
	for i in range(baseline.size()):
		var sample = _leg_motion_at(baseline[i], field)
		# Keep the outfit's own scaling on loose edges away from the leg.
		var blend = smoothstep(35.0 * scale, 80.0 * scale, float(sample[1]))
		result[i] = (baseline[i] + sample[0]).linear_interpolate(points[i], blend)
	return model._limit_mesh_folds(result, baseline, attachment.triangles)


static func _fit_underwear_knee(model, points, side, attachment, pose, boundary):
	var knee = pose.get("spine136" if side == "L" else "spine129", {})
	var hull = int(attachment.get("hull", 0))
	if knee.empty() or hull < 3 or hull > points.size():
		return points
	if boundary.empty():
		return points
	var scale = model._display_scale()
	var joint = model._world_point(knee, Vector2.ZERO, scale)
	var contour = PoolVector2Array()
	for i in range(hull):
		contour.append(points[i])
	var edge_pushes = PoolVector2Array()
	edge_pushes.resize(hull)
	var needs_fit = false
	var radius = 60.0 * scale
	var minimum_gap = 0.25 * scale
	var maximum_gap = 18.0 * scale
	for edge in boundary:
		var start = edge[0] + edge[3]
		var end = edge[0] + edge[1] + edge[4]
		if joint.distance_to(Geometry.get_closest_point_to_segment_2d(joint, start, end)) > radius:
			continue
		var steps = max(1, int(ceil(start.distance_to(end) / (5.0 * scale))))
		for i in range(steps + 1):
			var sample = start.linear_interpolate(end, float(i) / steps)
			if sample.distance_to(joint) > radius or Geometry.is_point_in_polygon(sample, contour):
				continue
			var nearest = Vector2.ZERO
			var distance = INF
			var seam = 0
			for j in range(hull):
				var point = Geometry.get_closest_point_to_segment_2d(sample, contour[j], contour[(j + 1) % hull])
				var gap = sample.distance_squared_to(point)
				if gap < distance:
					distance = gap
					nearest = point
					seam = j
			# Follow only near misses at the knee, not the intentional
			# upper seam of the stocking or geometry on the other leg.
			if distance > minimum_gap * minimum_gap and distance < maximum_gap * maximum_gap:
				var other = (seam + 1) % hull
				var length = contour[seam].distance_to(contour[other])
				var t = clamp(contour[seam].distance_to(nearest) / length, 0.0, 1.0) if length > 0.0001 else 0.0
				var a = 1.0 - t
				# Move the endpoints of the segment that actually missed the
				# skin, even when a long edge has no vertex near the crease.
				var push = (sample - nearest) * 1.23 / (a * a + t * t)
				for endpoint in [[seam, a], [other, t]]:
					var index = endpoint[0]
					var candidate = push * endpoint[1]
					if candidate.length_squared() > maximum_gap * maximum_gap:
						candidate = candidate.normalized() * maximum_gap
					if candidate.length_squared() > edge_pushes[index].length_squared():
						edge_pushes[index] = candidate
						needs_fit = true
	if !needs_fit:
		return points
	var result = PoolVector2Array()
	for i in range(points.size()):
		var vertex = points[i]
		var push = Vector2.ZERO
		if i < hull:
			push = edge_pushes[i]
		else:
			for j in range(hull):
				if edge_pushes[j] == Vector2.ZERO:
					continue
				var fade = 1.0 - smoothstep(6.0, 42.0, vertex.distance_to(contour[j]) / scale)
				var candidate = edge_pushes[j] * fade
				if candidate.length_squared() > push.length_squared():
					push = candidate
		var knee_weight = 1.0 - smoothstep(65.0, 125.0, vertex.distance_to(joint) / scale)
		result.append(vertex + push * knee_weight)
	return model._limit_mesh_folds(result, points, attachment.triangles)


static func _split_leg_motion_field(model, side, legs, cache):
	var parts = {}
	var hip_name = "Hip" + side
	var shin_name = "Shin" + side
	for slot in model.slot_data:
		var name = str(slot.name)
		if name in [hip_name, hip_name + "_up", shin_name]:
			parts[name] = slot
	var triangles = []
	var boundary = []
	for candidates in [[hip_name, hip_name + "_up"], [shin_name]]:
		for name in candidates:
			if !parts.has(name):
				continue
			var slot = parts[name]
			var mesh = model._resolve_attachment(slot)
			if mesh.get("vertices", []).empty() or mesh.get("triangles", []).empty():
				continue
			var pose = model._pose_for(slot)
			var deform = model._attachment_deform(slot, mesh)
			var count = mesh.get("uvs", []).size()
			var neutral = model._mesh_points(mesh.vertices, count, deform, pose, model._body_fit.neutral_leg_rows(pose, legs, cache))
			var drawn = model._mesh_points(mesh.vertices, count, deform, pose, model._skinning_rows(slot, cache))
			drawn = model._body_fit.align_shin_knee(drawn, slot, mesh, deform, pose, cache)
			_append_leg_motion(neutral, drawn, mesh.triangles, triangles, boundary)
			break
	return {} if triangles.empty() else {"triangles": triangles, "boundary": boundary}


static func _append_leg_motion(neutral, drawn, indices, triangles, boundary):
	var edges = {}
	for i in range(0, indices.size(), 3):
		var ia = int(indices[i])
		var ib = int(indices[i + 1])
		var ic = int(indices[i + 2])
		var a = neutral[ia]
		var b = neutral[ib]
		var c = neutral[ic]
		var ab = b - a
		var ac = c - a
		var area = ab.cross(ac)
		if abs(area) > 0.000001:
			var bounds = Rect2(a, Vector2.ZERO).expand(b).expand(c)
			triangles.append([bounds, a, ab, ac, 1.0 / area, drawn[ia] - a, drawn[ib] - b, drawn[ic] - c])
		for pair in [[ia, ib], [ib, ic], [ic, ia]]:
			var edge = Vector2(min(pair[0], pair[1]), max(pair[0], pair[1]))
			edges[edge] = edges.get(edge, 0) + 1
	for edge in edges:
		if edges[edge] != 1:
			continue
		var from = int(edge.x)
		var to = int(edge.y)
		var delta = neutral[to] - neutral[from]
		boundary.append([neutral[from], delta, delta.length_squared(), drawn[from] - neutral[from], drawn[to] - neutral[to]])


static func _leg_motion_at(point, field):
	for face in field.triangles:
		if !face[0].has_point(point):
			continue
		var relative = point - face[1]
		var b = relative.cross(face[3]) * face[4]
		var c = face[2].cross(relative) * face[4]
		if b >= 0.0 and c >= 0.0 and b + c <= 1.0:
			return [face[5] * (1.0 - b - c) + face[6] * b + face[7] * c, 0.0]
	var distance = INF
	var motion = Vector2.ZERO
	for edge in field.boundary:
		var relative = point - edge[0]
		var along = clamp(relative.dot(edge[1]) / edge[2], 0.0, 1.0) if edge[2] > 0.000001 else 0.0
		var gap = (relative - edge[1] * along).length_squared()
		if gap < distance:
			distance = gap
			motion = edge[3].linear_interpolate(edge[4], along)
	return [motion, sqrt(distance)]
