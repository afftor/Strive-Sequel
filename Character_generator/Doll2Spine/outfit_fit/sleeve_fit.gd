extends Reference

const PRESETS = preload("../doll2_character_presets.gd")
var _gloves = []

# Matched upper and lower pieces cut from the same art canvas. The seam
# moves with the forearm, while the wrist retains its authored weights.
const PROFILES = {
	"arml1_armor_plate2": {"upper": "shoulderl_armor_plate3", "overlap": 2.0},
	"armr1_armor_plate2": {"upper": "shoulderr_armor_plate3", "overlap": 2.0},
}


# Frozen draws the entire closed hand, including the knuckles. The separate
# palm and finger overlays have a different silhouette in gripping poses.
func bind(model):
	_gloves.clear()
	if model.selections.get("outfit", "") != PRESETS.FROZEN_OUTFIT:
		return
	var parts = {}
	for rec in model.mesh_records:
		if rec.slot.name in ["hand_left", "hand_right", "fingL", "fingR", "equip_hand_left", "equip_hand_right"]:
			parts[rec.slot.name] = rec
	for side in ["left", "right"]:
		var glove = parts.get("equip_hand_" + side)
		if !glove or glove.mod_texture != null or !glove.attachment._attachment_name.begins_with(PRESETS.FROZEN_PATH):
			continue
		for slot in ["hand_" + side, "fingL" if side == "left" else "fingR"]:
			if parts.has(slot) and parts[slot].mod_texture == null:
				_gloves.append([glove, parts[slot].polygon])


func cover_hands(model):
	for pair in _gloves:
		var glove = pair[0]
		if !is_instance_valid(glove.polygon) or !is_instance_valid(pair[1]):
			continue
		# A mask or alpha key can change without a rebuild. Do not modify
		# the skinned vertices or the colours written by the animation.
		var covered = model.pose_transition_elapsed >= model.POSE_TRANSITION_DURATION and glove.clipping.empty() \
				and glove.polygon.visible and glove.polygon.color.a >= 0.999
		pair[1].self_modulate.a = 0.0 if covered else 1.0


# The difference of (setup point - original art point) at both edges
# measures the displacement introduced when the two pieces were rigged.
func _edge(model, mesh, bottom):
	var uv = mesh.uvs
	var best = 0
	for i in range(2, uv.size(), 2):
		if (bottom and uv[i + 1] > uv[best + 1]) or (!bottom and uv[i + 1] < uv[best + 1]):
			best = i
	var art = Vector2(uv[best] * mesh.width, uv[best + 1] * mesh.height)
	var rest = model._mesh_points(mesh.vertices, uv.size(), [], model.setup_pose)
	return rest[best / 2] / model._display_scale() - art


func _bind(model, upper_slot, lower, profile, bone):
	var skin = model.skin_map[model.SKIN_NAME].attachments
	var upper = skin.get(upper_slot, {}).get(profile.upper)
	if upper == null or upper.get("uvs", []).empty() or lower.get("uvs", []).empty():
		return {}
	var shift = _edge(model, upper, true) - _edge(model, lower, false)
	shift.y -= profile.overlap
	# A replacement cut with a different canvas needs its own profile.
	if shift.length() > 20.0:
		return {}
	var setup = model._bone_transform(model.setup_pose[bone])
	var local = setup.affine_inverse().basis_xform(shift * Vector2(1, -1))
	var top = 1.0
	for i in range(1, lower.uvs.size(), 2):
		top = min(top, lower.uvs[i])
	var band = []
	for i in range(1, lower.uvs.size(), 2):
		var depth = (lower.uvs[i] - top) * lower.height
		if depth < 125.0:
			band.append([i / 2, 1.0 - smoothstep(40.0, 125.0, depth)])
	return {"delta": local, "band": band, "width": model.setup_pose_shoulders}


func apply(model, points, slot, attachment):
	if model.doll_id != "male" or !slot.name in ["equip_arm_left", "equip_arm_right"]:
		return points
	var profile = PROFILES.get(attachment.get("_attachment_name", ""))
	if profile == null:
		return points
	var left = slot.name == "equip_arm_left"
	var upper_slot = "equip_shoulder_left" if left else "equip_shoulder_right"
	var upper_name = model.animation_attachments.get(upper_slot, model.composed.get(upper_slot))
	if upper_name != profile.upper or upper_slot in model.hidden_slots or model.part_hidden_slots.has(upper_slot):
		return points
	var forearm = "forearm_l" if left else "forearm_r"
	var shoulder = "shoulder_l" if left else "shoulder_r"
	var pose = model._pose_for(slot)
	if !pose.has(shoulder) or !pose.has(forearm) or !model.setup_pose.has(forearm):
		return points
	# A bent elbow already covers the join. Fade out before the arm folds.
	var near = model._bone_transform(pose[shoulder]).x.normalized()
	var far = model._bone_transform(pose[forearm])
	var strength = smoothstep(0.55, 0.95, near.dot(far.x.normalized()))
	if strength <= 0.0:
		return points
	# _resolve_attachment duplicates each selected mesh for this model.
	var binding = attachment.get("_sleeve_bind")
	if binding == null or binding.get("width") != model.setup_pose_shoulders:
		binding = _bind(model, upper_slot, attachment, profile, forearm)
		attachment["_sleeve_bind"] = binding
	if binding.empty():
		return points
	var delta = far.basis_xform(binding.delta) * Vector2(1, -1) * (strength * model._display_scale())
	var adjusted = points
	for pair in binding.band:
		adjusted[pair[0]] += delta * pair[1]
	return model._limit_mesh_folds(adjusted, points, attachment.triangles)
