extends Reference

# A local strain limiter for the cloth pulled aside by the raised-leg poses.
# The incoming points already include skin weights, authored deforms and fitting.
# Each frame starts from those points so corrections cannot accumulate.
const STRETCH = 1.55
const MIN_AREA = 0.12
const PASSES = 12


func _raised(model):
	for take in model.animation_states:
		if model.animation_states[take]:
			var lower = model.composed_info.get(take, {}).get("owners", {}).get("lower", take)
			if lower in model.ASS_ANIMATIONS or lower == "sex_standing":
				return true
	return false


func _bind(model, attachment):
	var rest = model._mesh_points(attachment.vertices, attachment.uvs.size(), [], model.setup_pose)
	var scale = model._display_scale()
	var top = INF
	for i in range(rest.size()):
		rest[i] /= scale
		top = min(top, rest[i].y)
	# Protect the waist seam. Give the hem more freedom than the belt.
	var mobility = []
	for p in rest:
		var depth = p.y - top
		var t = clamp((depth - 20.0) / 65.0, 0.0, 1.0)
		mobility.append(0.0 if depth < 20.0 else 0.05 + 0.95 * t * t)
	var seen = {}
	var edges = []
	var faces = []
	var triangles = attachment.triangles
	for i in range(0, triangles.size(), 3):
		var a = int(triangles[i])
		var b = int(triangles[i + 1])
		var c = int(triangles[i + 2])
		var area = (rest[b] - rest[a]).cross(rest[c] - rest[a])
		if abs(area) > 0.001:
			faces.append([a, b, c, area * MIN_AREA])
		for pair in [[a,b], [b,c], [c,a]]:
			var left = min(pair[0], pair[1])
			var right = max(pair[0], pair[1])
			var id = left * rest.size() + right
			var total = mobility[left] + mobility[right]
			if seen.has(id) or total <= 0.0:
				continue
			seen[id] = true
			var limit = max(8.0, rest[left].distance_to(rest[right]) * STRETCH)
			edges.append([left, right, limit, mobility[left] / total, mobility[right] / total])
	return [mobility, edges, faces]


func apply(model, points, slot, attachment):
	if model.doll_id != "female" or slot.name != "equip_pelvis" or !_raised(model):
		return points
	if points.empty() or attachment.get("uvs", []).size() != points.size() * 2 \
			or attachment.get("triangles", []).empty() or model.setup_pose.empty():
		return points
	# _resolve_attachment returns an instance-local copy per rebuild. Only cache
	# unscaled constraints there, never posed coordinates on the shared export.
	if !attachment.has("_pelvis_fit"):
		attachment["_pelvis_fit"] = _bind(model, attachment)
	var binding = attachment._pelvis_fit
	var mobility = binding[0]
	var scale = model._display_scale()
	for _pass in range(PASSES):
		var changed = false
		for edge in binding[1]:
			var delta = points[edge[1]] - points[edge[0]]
			var limit = edge[2] * scale
			if delta.length_squared() <= limit * limit:
				continue
			var correction = delta * (1.0 - limit / delta.length())
			points[edge[0]] += correction * edge[3]
			points[edge[1]] -= correction * edge[4]
			changed = changed or correction.length_squared() > 0.001
		# Project the signed area of compressed or inverted faces along its
		# gradients. This respects the original winding, including mirrored art.
		for face in binding[2]:
			var a = face[0]
			var b = face[1]
			var c = face[2]
			var area = (points[b] - points[a]).cross(points[c] - points[a])
			var deficit = face[3] * scale * scale - area
			if deficit * face[3] <= 0.0:
				continue
			var ga = (points[b] - points[c]).tangent()
			var gb = (points[c] - points[a]).tangent()
			var gc = (points[a] - points[b]).tangent()
			var norm = ga.length_squared() * mobility[a] + gb.length_squared() * mobility[b] + gc.length_squared() * mobility[c]
			if norm <= 0.0001:
				continue
			var step = deficit / norm
			points[a] += ga * (step * mobility[a])
			points[b] += gb * (step * mobility[b])
			points[c] += gc * (step * mobility[c])
			changed = changed or abs(deficit) > 0.01
		if !changed:
			break
	return points
