extends Reference

# Seam profile in art coordinates. The lower edge retains the exported weights.
const PROFILES = {
	"pelvis_armor_waitress": {
		"upper": "torso_armor_waitress", "center": "spine1",
		"left": "pelvisl_1", "right": "pelvisr_1",
		"pivot": 430.0, "span": 90.0, "top": 776.0, "bottom": 815.0, "overlap": 3.0
	}
}


func _bind(model, mesh, profile):
	var rest = model._mesh_points(mesh.vertices, mesh.uvs.size(), [], model.setup_pose)
	var result = []
	var scale = model._display_scale()
	var inverse = {}
	for bone in [profile.center, profile.left, profile.right]:
		if !model.setup_pose.has(bone):
			return []
		inverse[bone] = model._bone_transform(model.setup_pose[bone]).affine_inverse()
	for i in range(rest.size()):
		var x = mesh.uvs[2*i] * mesh.width - profile.pivot
		var y = mesh.uvs[2*i+1] * mesh.height
		var weight = clamp((profile.bottom - y) / (profile.bottom - profile.top), 0.0, 1.0)
		if weight > 0.0:
			var point = rest[i] * Vector2(1, -1) / scale + Vector2(0, profile.overlap)
			var side = profile.left if x < 0 else profile.right
			result.append([i, weight, side, clamp(abs(x) / profile.span, 0.0, 1.0),
				inverse[profile.center].xform(point), inverse[side].xform(point)])
	return result


func apply(model, points, slot, mesh):
	var profile = PROFILES.get(mesh.get("_attachment_name", ""))
	if profile == null or model.doll_id != "female" or model.axis_values.get("pregnancy", "none") != "none":
		return points
	var upper = "equip_torso"
	if model.animation_attachments.get(upper, model.composed.get(upper)) != profile.upper \
			or model.part_hidden_slots.has(upper) or upper in model.hidden_slots \
			or model._anatomy_animation_active() or !model._attachment_deform(slot, mesh).empty():
		return points
	if !mesh.has("_waist"):
		mesh["_waist"] = _bind(model, mesh, profile)
	var adjusted = points
	for b in mesh._waist:
		var center = model._world_point(model.bones[profile.center], b[4])
		var side = model._world_point(model.bones[b[2]], b[5])
		adjusted[b[0]] = points[b[0]].linear_interpolate(center.linear_interpolate(side, b[3]), b[1])
	return model._limit_mesh_folds(adjusted, points, mesh.triangles)


# The two tips of the Cloth 3 skirt meet the bodice at the sternum controls.
# The export weights one to spine1 and the other to the pelvis. Bind just
# the top band in setup space, fading back to the skirt above the hip cutouts.
static func prepare(model, attachment):
	if model.doll_id != "female" or attachment._attachment_name != "pelvis_armor_cloth" \
			or model.composed.get("equip_torso") != "torso_armor_cloth" or model.axis_values.get("pregnancy", "none") != "none":
		return
	var uvs = attachment.get("uvs", [])
	if uvs.empty() or !model.setup_pose.has("sternum_l") or !model.setup_pose.has("sternum_r"):
		return
	var rest = model._mesh_points(attachment.vertices, uvs.size(), [], model.setup_pose)
	var units = model._display_scale()
	var top = 1.0
	for i in range(1, uvs.size(), 2):
		top = min(top, uvs[i])
	var band = []
	for i in range(rest.size()):
		var depth = (uvs[2 * i + 1] - top) * attachment.height
		if depth >= 65.0:
			continue
		var bone = "sternum_l" if uvs[2 * i] < 0.5 else "sternum_r"
		var point = rest[i] * Vector2(1, -1) / units
		# Keep four artwork pixels of overlap under the inked edge.
		point.y += 4.0
		var local = model._bone_transform(model.setup_pose[bone]).affine_inverse().xform(point)
		band.append([i, bone, local, 1.0 - smoothstep(20.0, 65.0, depth)])
	attachment["_cloth_waist"] = band


static func fit_cloth(model, points, attachment, deform, pose):
	if !attachment.has("_cloth_waist") or !deform.empty() or model._anatomy_animation_active():
		return points
	var original = points
	var units = model._display_scale()
	for bind in attachment._cloth_waist:
		var target = model._world_point(pose[bind[1]], bind[2], units)
		points[bind[0]] = points[bind[0]].linear_interpolate(target, bind[3])
	return model._limit_mesh_folds(points, original, attachment.triangles)
