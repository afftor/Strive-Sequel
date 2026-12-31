extends Reference

# One instance per preview. The preview owns the skeleton, animation clocks,
# IK solver and mesh buffers. Here we fit the same body to that solved pose
# in both the game and the control view. Never retain a frame's pose or rows.
const MODIFIERS = preload("universal/doll_modifiers.gd")
const PRESETS = preload("doll2_character_presets.gd")
const NAMED_HEAD_OFFSET = Vector2(-3, 5)
# Additional world-space shift of the whole head, in Spine units.
const NAMED_HEAD_SHIFT_X = 8.0
const HAND_GRIP_TAKES = {
	"handjobside1": {"bone8": "hand_l"},
	"handjobside2": {"bone16": "hand_r"},
	"simult_handjob": {"bone8": "hand_l", "bone16": "hand_r"},
}

# The export keeps every ear cut in one slot, but its two rig groups need
# different layering. Cuts skinned to the upper ear_lt/ear_rt pair sit behind
# the base hair; side ears on ear_l/ear_r retain the JSON order above it.
# The split is identical in the female and male skeletons.
const UPPER_EAR_PARTS = [
	"ears_cat",
	"ears_fox_n1", "ears_fox_n2", "ears_fox_n3", "ears_fox_n4", "ears_fox_n5", "ears_fox_n6",
	"ears_mouse",
	"ears_rabbit", "ears_rabbit2", "ears_rabbit3",
	"ears_tanuk",
	"ears_wolf",
]
const FRINGE_BACK_EAR_PARTS = ["ears_human"]
# Base cuts with no fringe piece whose sides hang over the ear roots: the side
# ears go behind the base hair instead of sitting on top of it.
const EARS_BEHIND_HAIR_PARTS = ["hair_base_parting"]

# These broad back-hair meshes do not gain enough visible length from their
# authored bone weights alone.  The back-hair slider therefore scales their
# already-skinned world geometry as well: its full +/-30% on Y and half of that
# on X.  Scaling about the middle of the top edge keeps the roots planted while
# the extra length grows downwards.
const HAIR_BACK_MESH_SCALE_PARTS = [
	"hair_back_wawe", "hair_back_straight", "hair_back_bobcut",
]
const HAIR_BACK_MESH_SLOT = "hairs_back"
const ANIMAL_LOWER_BODIES = ["arachna_body", "scylla_body", "lamia_body", "kentaur_body"]
const ANIMAL_BACK_HEM_START = 115.0
const ANIMAL_BACK_HEM_CENTRE = 65.0
const ANIMAL_BACK_HEM_SHOULDER = 60.0
const ANIMAL_BACK_HEM_WIDTH = 235.0
const ANIMAL_BACK_HEM_DROP = 220.0
const ANIMAL_BACK_HAIR_LENGTH_SCALE = 1.10
const ANIMAL_BACK_HAIR_MOTION_SCALE = 1.0 / 3.0

# A flat chest draws no breasts, so the nipples a piercing goes through are the
# torso's own, drawn under the torso's clothing.  The piercing goes down there
# with them: at its export place above the breasts it would sit on top of a top
# the nipples are under, and clear of the sheer one they are seen through.
const FLAT_CHEST_DRAW_ORDER_FIXES = [{"slot": "piercing_nipple_1_0", "before": "equip_torso"}]

# A belly that size pushes what hangs under it forward instead of hiding it.
const PREGNANT_DRAW_ORDER_FIXES = [
	{"slot": "dick", "after": "pregnancy_belly"},
	{"slot": "testicle", "after": "pregnancy_belly"},
]

var model
var ears = EarFit.new()
var animal_back_hair_rest_key = []
var animal_back_hair_rest = PoolVector2Array()


func _init(preview):
	model = preview


# Rig-specific rules. The joint follows its widened parent, but the limb
# attached there keeps its own thickness. Resolve the rig aliases just once.
func bind_rig():
	animal_back_hair_rest_key.clear()
	animal_back_hair_rest = PoolVector2Array()
	var rules = {}
	var rig = model.contract.CONTRACT_ID
	var pelvis = MODIFIERS.rig_bone("spine1", rig)
	for authored_name in MODIFIERS.BUTT_SCALE_COMPENSATION_BONES:
		var child = MODIFIERS.rig_bone(authored_name, rig)
		if child != "":
			rules[child] = {"parent": pelvis, "axis": "y", "key": "butt"}
	for child in MODIFIERS.SHOULDER_WIDTH_BASIS_COMPENSATION:
		var parent = MODIFIERS.rig_bone(MODIFIERS.SHOULDER_WIDTH_BASIS_COMPENSATION[child], rig)
		rules[child] = {"parent": parent, "axis": "x", "key": "shoulders"}
	return rules


# Proportions and contact points. Record the authored grip after the animation
# timelines have run. Thickness must wait until IK has solved the reach.
func before_ik(layer_factors, layer_turns, keyed):
	var grips = _authored_hand_grips()
	_apply_bone_modifiers(layer_factors, layer_turns, keyed)
	return grips


func after_ik(authored_grips):
	_apply_post_ik_visual_scales()
	_apply_hand_grip_offsets(authored_grips)
	_apply_beastkin_mouth_offset()
	_apply_world_position_modifiers()
	if !model.active_named_preset.empty() and model.bones.has("head"):
		_apply_named_head_shift()


func _apply_bone_modifiers(layer_factors = {}, layer_turns = {}, resolve = false):
	# Every active modifier contributes a multiplier and they compose, so no
	# modifier can silently discard another one acting on the same bone.
	var factors = MODIFIERS.bone_factors(model.proportions, model.height_tier, model.contract.CONTRACT_ID)
	var offsets = MODIFIERS.bone_offsets(model.proportions, model.contract.CONTRACT_ID)
	# A part with no art - the shy glance - moves bones instead of drawing, and
	# adds to the face sliders rather than replacing them.  Read from where the
	# glide has got to rather than from the selections, so the eyes travel.
	for bone_name in model.pose_offsets.keys():
		var rig_name = MODIFIERS.rig_bone(bone_name, model.contract.CONTRACT_ID)
		if rig_name == "":
			continue
		offsets[rig_name] = offsets.get(rig_name, Vector2.ZERO) + model.pose_offsets[bone_name]
	# A part may carry its own bone tweaks; they multiply into the tier's rather
	# than replacing them, so height still reads correctly while it is worn.
	var part_bones = model.CATALOGUE.compose_bones(model.selections)
	for bone_name in part_bones.keys():
		var current = factors.get(bone_name, Vector2.ONE)
		factors[bone_name] = Vector2(current.x * part_bones[bone_name].x, current.y * part_bones[bone_name].y)
	# A layer pose stretches the hair chains on top of all of that, for the one
	# layer being solved.
	for bone_name in layer_factors.keys():
		var current = factors.get(bone_name, Vector2.ONE)
		factors[bone_name] = Vector2(current.x * layer_factors[bone_name].x, current.y * layer_factors[bone_name].y)
	var touched = {}
	for bone_name in factors.keys():
		touched[bone_name] = true
	for bone_name in offsets.keys():
		touched[bone_name] = true
	for bone_name in layer_turns.keys():
		touched[bone_name] = true
	for bone_name in touched.keys():
		if !model.bones.has(bone_name):
			continue
		var bone = model.bones[bone_name]
		var factor = factors.get(bone_name, Vector2.ONE)
		var offset = offsets.get(bone_name, Vector2.ZERO)
		model._set_bone_local(
			bone_name,
			float(bone.local_x) + offset.x, float(bone.local_y) + offset.y,
			float(bone.local_rotation) + float(layer_turns.get(bone_name, 0.0)),
			float(bone.local_scale_x) * factor.x,
			float(bone.local_scale_y) * factor.y,
			float(bone.local_shear_x), float(bone.local_shear_y)
		)
	# `resolve` is the timelines' re-derive, left to happen here along with this one.
	if resolve or !touched.empty():
		model._resolve_bone_hierarchy()


# IK must never use a cosmetic thickness as reach.  Rebuild the final hierarchy
# once after every native and synthetic IK solve.  Every segment receives the
# slider in its own local Y; `_set_bone_world` strips the parent's copy from both
# position and basis before composing the next segment.
func _apply_post_ik_visual_scales():
	model.post_ik_visual_scales = MODIFIERS.post_ik_visual_factors(model.proportions, model.contract.CONTRACT_ID)
	if model.post_ik_visual_scales.empty():
		return
	model.applying_post_ik_visual_scales = true
	for definition in model.skeleton.get("bones", []):
		var name = str(definition.get("name", ""))
		if !model.bones.has(name):
			continue
		var bone = model.bones[name]
		var factor = model.post_ik_visual_scales.get(name, Vector2.ONE)
		model._set_bone_world(
			name,
			float(bone.local_x), float(bone.local_y), float(bone.local_rotation),
			float(bone.local_scale_x) * factor.x,
			float(bone.local_scale_y) * factor.y,
			float(bone.local_shear_x), float(bone.local_shear_y)
		)
	model.applying_post_ik_visual_scales = false


func _apply_world_position_modifiers():
	# IK and its descendant updates rebuild from local transforms. Apply the
	# final world-space height offsets afterwards so those passes cannot erase them.
	var world_offsets = MODIFIERS.bone_world_offsets(model.proportions, model.contract.CONTRACT_ID)
	if !world_offsets.empty():
		for bone_name in world_offsets.keys():
			if !model.bones.has(bone_name):
				continue
			var bone = model.bones[bone_name]
			bone.x = float(bone.x) + world_offsets[bone_name].x
			bone.y = float(bone.y) + world_offsets[bone_name].y
			model.bones[bone_name] = bone
		model._update_ik_descendants(world_offsets.keys())


func _authored_hand_grips():
	var grips = {}
	if model.doll_id != "female":
		return grips
	var authored_world = {}
	for name in model.animation_states:
		if !model.animation_states[name]:
			continue
		var take = model.composed_info.get(name, {}).get("owners", {}).get("arms", name)
		var anchors = HAND_GRIP_TAKES.get(take, {})
		for anchor in anchors:
			var hand = anchors[anchor]
			if !model.bones.has(anchor) or !model.bones.has(hand):
				continue
			# Track the middle of the palm, so a length change moves the grip
			# even if the wrist itself stays put. Ignore visual thickness.
			var palm = Vector2(float(model.bones[hand].definition.get("length", 0.0)) * 0.5, 0.0)
			grips[anchor] = [hand, palm, _authored_bone_transform(hand, authored_world).xform(palm)]
	return grips


# At this point the blended animation has set local transforms, but the
# proportions have not touched them. Only walk the ancestor chains we need.
func _authored_bone_transform(name, cache):
	if !cache.has(name):
		var bone = model.bones[name]
		var angle_x = deg2rad(float(bone.local_rotation) + float(bone.local_shear_x))
		var angle_y = deg2rad(float(bone.local_rotation) + 90.0 + float(bone.local_shear_y))
		var local = Transform2D(
			Vector2(cos(angle_x), sin(angle_x)) * float(bone.local_scale_x),
			Vector2(cos(angle_y), sin(angle_y)) * float(bone.local_scale_y),
			Vector2(float(bone.local_x), float(bone.local_y)))
		if !str(bone.parent_name).empty():
			local = _authored_bone_transform(bone.parent_name, cache) * local
		cache[name] = local
	return cache[name]


func _apply_hand_grip_offsets(grips):
	var moved = []
	for name in grips:
		var grip = grips[name]
		var hand = model._bone_transform(model.bones[grip[0]])
		var offset = hand.xform(grip[1]) - grip[2]
		var role = "hand_left" if grip[0] == "hand_l" else "hand_right"
		offset += hand.basis_xform(model.hand_grip_offsets.get(role, Vector2.ZERO))
		if offset.length_squared() <= 0.000001:
			continue
		var bone = model.bones[name]
		var position = model._world_to_bone_parent(name, Vector2(bone.x, bone.y) + offset)
		model._set_bone_world(name, position.x, position.y, bone.local_rotation,
			bone.local_scale_x, bone.local_scale_y, bone.local_shear_x, bone.local_shear_y)
		moved.append(name)
	if !moved.empty():
		model._update_ik_descendants(moved)


# Head and mouth. Only a full named preset shifts the skeleton. Individual
# parts from that atlas still need the local offset on meshes and masks.
func _named_head_selected():
	return !model.active_named_preset.empty() or str(model.composed.get("head", "")).begins_with(PRESETS.ATTACHMENT_PREFIX)


func _head_has_mouth_contact():
	# Direct and composed mouth poses need the authored partner contact.
	for take in model.animation_states:
		if !model.animation_states[take]:
			continue
		var head_take = model.composed_info.get(take, {}).get("owners", {}).get("head", take)
		if head_take in ["blowjob", "deepthroat"]:
			return true
	return false


func head_shift():
	var target = 0.0 if _head_has_mouth_contact() else NAMED_HEAD_SHIFT_X
	if model.pose_transition_elapsed >= model.POSE_TRANSITION_DURATION:
		return target
	return lerp(model.pose_transition_head_shift, target, smoothstep(0.0, model.POSE_TRANSITION_DURATION, model.pose_transition_elapsed))


func _apply_named_head_shift():
	var dx = head_shift()
	if dx == 0.0:
		return
	# Harpy wings are weighted to both hair and shoulders. Keep their original pose.
	if model.selections.get("wings", "") == "wings_harpia":
		model.layer_poses["wings"] = model._snapshot_pose()
	# Move the solved subtree together. Re-solving from local coordinates here
	# would discard the separate beastkin mouth adjustment.
	model.bones.head.x += dx
	for child in model._descendants_below(["head"]):
		model.bones[child].x += dx


# Apply after all hierarchy/IK passes so limb sliders cannot erase the offset.
# Spine's world Y points up. Moving the root once also moves lips2/lips3 and
# every closed/open/emotion mouth skinned to them, without changing the export.
func _apply_beastkin_mouth_offset():
	if !model.CATALOGUE.has_tag(str(model.selections.get("body", "")), "beastkin") or !model.bones.has("lips"):
		return
	var mouth = model.bones["lips"]
	mouth.y = float(mouth.y) + 5.0
	model.bones["lips"] = mouth
	model._update_ik_descendants(["lips"])


func offset_mouth_clip(points, slot):
	if str(slot.name) in ["minet", model.BLOWJOB_MOUTH_MASK] and _named_head_selected():
		var shift = Vector2(-3, -3) * model._display_scale()
		for i in range(points.size()):
			points[i] += shift
	return points


func _head_offset(slot_name, attachment):
	var offset = Vector2.ZERO
	var named_head = _named_head_selected()
	if named_head and (slot_name in ["head", "head_skull", "face", "ears", "eyebrows", "eyes", "sclera", "noses", "lips", "lips_say", "blush", "freckles", "horns", "equip_head", "equip_masks", "hair_accessory"] or slot_name.begins_with("hairs_") or slot_name.begins_with("eyes_") or slot_name.begins_with("face_")):
		offset += NAMED_HEAD_OFFSET
	if named_head and slot_name == model.SAY_LIPS_SLOT:
		offset += Vector2(0, -9)
		# Poses key the open mouth, while speech only fades it over the resting lips.
		var open_part = str(attachment.get("_attachment_name", "")).get_file()
		if open_part == model.SAY_DEFAULT_LIPS_PART and !_head_has_mouth_contact():
			var posed = model.animation_attachments.has(model.SAY_LIPS_SLOT)
			match model.selections.get("head"):
				"character_amelia_head":
					offset += Vector2(1, 4 if posed else 6)
				"character_heleviel_head":
					if posed:
						offset += Vector2(1.7, 1.6)
	if slot_name == "sclera":
		offset.y += -5 if named_head else 1
	return offset


# Suppress the human fallback on beastkin without changing the saved cut.
func hide_human_ears():
	return model.selections.get("ears", "") in ["", "ears_human"] and model.CATALOGUE.has_tag(model.selections.get("body", ""), "beastkin")


func fit_ears():
	var units = model._display_scale()
	ears.apply(model.bones.get("head"), units, NAMED_HEAD_OFFSET * units if _named_head_selected() else Vector2.ZERO)


# The atlas identifies skin, fur and painted details independently of the
# skeleton. Reused ears and tails can be dyed even on an ordinary head.
func colour_channel(slot, path, channel):
	if slot.name == "ears" and model.selections.get("ears", "") == "ears_elven2" and _named_head_selected():
		channel = "skin"
	if str(path).begins_with(PRESETS.ATTACHMENT_PREFIX):
		# A pooled fur mesh keeps the original artwork on its owner and
		# takes the wearer's dye elsewhere. Pointed ears follow the skin.
		if slot.name in PRESETS.TAIL_SLOTS:
			var donor = model.CATALOGUE.part(model.selections.get("tails", "")).get("donor", "")
			channel = "" if donor.empty() or donor == model.active_named_preset else "tail"
		elif slot.name == "ears":
			var ear_part = model.selections.get("ears", "")
			if ear_part in UPPER_EAR_PARTS:
				channel = "" if model.CATALOGUE.part(ear_part).get("donor", "") == model.active_named_preset else "ears"
			elif !(ear_part in PRESETS.AUTHORED_EARS):
				channel = "skin"
		elif slot.name in PRESETS.SKIN_SLOTS:
			channel = "skin"
	var grasha_detail = str(path).begins_with("characters/48_grasha/")
	if grasha_detail and slot.name in ["eyebrows", "noses"]:
		channel = ""
	return channel


func apply_details(material, slot, path):
	if material == null:
		return
	if str(path).begins_with(PRESETS.ATTACHMENT_PREFIX) and slot.name.begins_with("hairs_"):
		# Calibrate every layer from the same head, retaining darker back hair.
		var owner = str(path).get_base_dir().get_file().get_slice("_", 1)
		if PRESETS.HAIR_SAMPLES.has(owner):
			var sample = Color(PRESETS.HAIR_SAMPLES[owner])
			var lightness = (max(sample.r, max(sample.g, sample.b)) + min(sample.r, min(sample.g, sample.b))) * 0.5
			material.set_shader_param("hair_midpoint", clamp(lightness, 0.10, 0.92))
		# These decorations share the hair texture rather than a separate slot.
		if owner == "lilith" and slot.name == "hairs_base":
			material.set_shader_param("hair_detail", 1)
		elif owner == "zephyra" and slot.name == "hairs_fringe":
			material.set_shader_param("hair_detail", 4)
		elif owner == "lilia" and slot.name == "hairs_base":
			material.set_shader_param("hair_detail", 2)
		elif owner == "grasha":
			material.set_shader_param("hair_detail", 3)
	if str(path).begins_with("characters/48_grasha/") and slot.name in ["ears", "lips", "face", "head"]:
		var detail_mode = {"ears": 1, "lips": 2, "face": 3, "head": 4}
		material.set_shader_param("grasha_detail", detail_mode[slot.name])
	if slot.name == "ears" and str(path).begins_with("characters/43_hara/"):
		material.set_shader_param("hara_earrings", true)
	if str(path).begins_with("characters/35_erdyna/") and slot.name in ["head", "face"]:
		material.set_shader_param("erdyna_cheek_scales", true)


func solid_coverage(channel, pattern, slot_name):
	var manual_mae_chest = !model.mae_chest_uses_fur and model.active_named_preset == "mae" and slot_name in model.COVERAGE.pattern("fur_tanuki_belly").get("solid_slots", [])
	if channel.get("coverage", false) and (manual_mae_chest or (model.mae_chest_uses_fur and slot_name in pattern.get("solid_slots", []) and model._coverage_available())):
		var color = model.mae_chest_color
		if !manual_mae_chest:
			var colors = model.coverage_colors if !model.coverage_colors.empty() else model.COVERAGE.default_colors(model.coverage_id)
			color = colors[0]
		return color
	return null


# Draw order. The caller supplies a copy of the catalogue order. Additional
# pose and outfit layers are interleaved by the preview in their original order.
func body_order(order):
	order = _apply_selected_ear_draw_order(order)
	if model.chest_is_flat():
		order = model._apply_draw_order_fixes(order, FLAT_CHEST_DRAW_ORDER_FIXES)
	if order.find("penis") > order.find("breasts") and order.find("semen_body") > order.find("penis"):
		order = model._apply_draw_order_fixes(order, [{"slot": "semen_body", "before": "penis"}])
	if model.composed.has("pregnancy_belly"):
		for fix in PREGNANT_DRAW_ORDER_FIXES:
			if order.find(fix.slot) < order.find(fix.after):
				order = model._apply_draw_order_fixes(order, [fix])
	if !model.posed_genitals.empty() and model.composed.has("dick") and str(model.selections.get("genitals", "")).empty():
		var covering_slot = "equip_pregnancy_low" if model.composed.has("equip_pregnancy_low") else "equip_pelvis"
		if order.find("dick") < order.find(covering_slot):
			order = model._apply_draw_order_fixes(order, [{"slot": "dick", "after": covering_slot}])
	return order


func _apply_selected_ear_draw_order(order):
	var ear_part = str(model.selections.get("ears", ""))
	var anchor = ""
	# Without substantial hair to cover the seam, a swinging root can
	# paint over the face. The two new fox cuts already sit behind the hair.
	var bare = model.selections.get("hair", "") in ["", "hair_base_slave"]
	if EarFit.CUTS.has(ear_part) and (bare or UPPER_EAR_PARTS.has(ear_part)):
		anchor = "head_skull"
	elif UPPER_EAR_PARTS.has(ear_part):
		anchor = "hairs_base"
	elif EARS_BEHIND_HAIR_PARTS.has(str(model.selections.get("hair", ""))):
		anchor = "hairs_base"
	elif FRINGE_BACK_EAR_PARTS.has(ear_part):
		# Human ears stay between the base hair and its fringe. Enforce this on
		# animated draw orders too, where the export may move the ears forward.
		anchor = "hairs_fringe"
	else:
		return order
	var from = order.find("ears")
	var hair = order.find(anchor)
	if from < 0 or hair < 0:
		return order
	order.remove(from)
	hair = order.find(anchor)
	order.insert(hair, "ears")
	return order


func detail_order(order):
	if model.selections.get("mask", "") == "character_heleviel_mask":
		order = model._apply_draw_order_fixes(order, [{"slot": "equip_masks", "before": "hairs_fringe"}])
	for slot_name in PRESETS.EXTRA_LAYERS:
		if !model.composed.has(slot_name):
			continue
		if !order.has(slot_name):
			order.append(slot_name)
		order = model._apply_draw_order_fixes(order, [{"slot": slot_name, "before": PRESETS.EXTRA_LAYERS[slot_name]}])
	for cap in ["L", "R"]:
		if _tattoo_uses_split_hip(cap):
			var anchor = "Hip" + cap
			if order.find(anchor + "_muscle") > order.find(anchor):
				anchor += "_muscle"
			model._apply_draw_order_fixes(order, [{"slot": "tatoo_hip" + cap, "after": anchor}])
	return order


func is_grasha():
	return model.active_named_preset == "grasha" or model.selections.get("head", "") == "character_grasha_head"


func finish_leg_order(order):
	if !is_grasha() or model._anatomy_animation_active():
		return
	var idle = false
	for name in model._ordered_active_animations():
		if str(name) in ["idle1", "idle2", "idle3", "idle4"]:
			idle = true
	if !idle:
		return
	var left = ["leg_left", "legl_muscle", "HipL", "HipL_muscle", "HipL_up", "HipL_muscle_up", "ShinL",
		"ShinL_muscle", "race_leg_left", "tatoo_hipL", "equip_leg_left", "equip_hip_left", "equip_shin_left"]
	var right = ["leg_right", "legr_muscle", "HipR", "HipR_muscle", "HipR_up", "HipR_muscle_up", "ShinR",
		"ShinR_muscle", "race_leg_right", "tatoo_hipR", "equip_leg_right", "equip_hip_right", "equip_shin_right"]
	var anchor = ""
	var block = []
	for name in order:
		if anchor.empty() and name in left:
			anchor = name
		if name in right:
			block.append(name)
	for name in block:
		model._apply_draw_order_fixes(order, [{"slot": name, "before": anchor}])


func animal_back_order(order):
	if !has_animal_lower_body():
		return order
	var lower = "animal_body"
	if model.composed.has("animal_frontbody") and order.has("animal_frontbody"):
		# The spider's extra lower-body layer also belongs behind the cape/hair.
		model._apply_draw_order_fixes(order, [{"slot": "animal_frontbody", "after": lower}])
		lower = "animal_frontbody"
	var rear_slots = ["equip_back"]
	var hair = str(model.animation_attachments.get(HAIR_BACK_MESH_SLOT, model.composed.get(HAIR_BACK_MESH_SLOT, "")))
	if _is_verylong_back_hair(hair):
		rear_slots.push_front(HAIR_BACK_MESH_SLOT)
	var first_human = order.size()
	for slot in ["torso", "pelvis", "head", "arm_left", "arm_right", "hand_left", "hand_right", "shoulder_left", "shoulder_right"]:
		var index = order.find(slot)
		if index >= 0:
			first_human = min(first_human, index)
	for slot in rear_slots:
		var index = order.find(slot)
		if index >= 0 and (index <= order.find(lower) or index >= first_human):
			# Reinsert the pair only when a key moves it outside its proper
			# interval. Otherwise retain the authored order of the back gear.
			var fixes = []
			for i in range(rear_slots.size() - 1, -1, -1):
				fixes.append({"slot": rear_slots[i], "after": lower})
			return model._apply_draw_order_fixes(order, fixes)
	return order


# Split hips need matching tattoo weights as well as matching layer order.
func fit_hip_tattoo(attachment, slot_name):
	var left = slot_name.ends_with("L")
	if _tattoo_uses_split_hip("L" if left else "R"):
		_bind_tattoo_to_split_hip(attachment, left)


func _tattoo_uses_split_hip(cap):
	if !model.OUTFIT.PARTS.whole_stockings(model):
		return false
	var side = "left" if cap == "L" else "right"
	return model._body_slot_visible("Hip" + cap) and !model._body_slot_visible("leg_" + side)


func _bind_tattoo_to_split_hip(attachment, left):
	var from = "spine46" if left else "bone"
	var to = "spine135" if left else "spine128"
	var from_index = model.bone_names_by_index.find(from)
	var to_index = model.bone_names_by_index.find(to)
	if from_index < 0 or to_index < 0:
		return
	var vertices = attachment.get("vertices", [])
	if vertices.size() == attachment.get("uvs", []).size():
		return
	var by_name = {}
	for bone in model.skeleton.get("bones", []):
		by_name[bone.name] = bone
	var cache = {}
	var remap = model.SOURCE._setup_transform(to, by_name, cache).affine_inverse() * model.SOURCE._setup_transform(from, by_name, cache)
	var result = vertices.duplicate()
	var i = 0
	while i < result.size():
		var count = int(result[i])
		i += 1
		for _influence in range(count):
			if int(result[i]) == from_index:
				var position = remap.xform(Vector2(result[i + 1], result[i + 2]))
				result[i] = to_index
				result[i + 1] = position.x
				result[i + 2] = position.y
			i += 4
	attachment["vertices"] = result


# Fit after skinning and before clipping. Keep the display-space head
# adjustment on headgear too. Wings and tails scale about their real joints.
func fit_mesh(points, slot, attachment, path):
	var slot_name = str(slot.name)
	var offset = _head_offset(slot_name, attachment)
	if offset != Vector2.ZERO:
		for i in range(points.size()):
			points[i] += offset * model._display_scale()
	match slot_name:
		"hairs_back", "hairs_fringe":
			points = _fit_hair(points, slot, path)
		"wings":
			return _scale_about_bone(points, "spine4", model.wings_scale)
		"ass", "ass_eq":
			return _scale_seat(points)
		_:
			if slot_name in PRESETS.TAIL_SLOTS:
				return _scale_about_bone(points, str(attachment.get("_tail_pivot", "")), model.tail_scale)
	if slot_name == HAIR_BACK_MESH_SLOT or slot_name == "equip_back":
		return _tuck_animal_back_hem(points, slot, attachment)
	return points


func _fit_hair(points, slot, named_path):
	if slot.name == "hairs_back" and named_path in ["characters/41_lilia/hair_back_lila", "characters/42_lilith/hair_back_lilith"]:
		var lift = 25.0 * model._display_scale()
		for i in range(points.size()):
			points[i] = points[i] - Vector2(0.0, lift)
	if slot.name == "hairs_fringe" and named_path in ["characters/45_mae/fringe_mae", "characters/38_jean/fringe_jean"] and !points.empty():
		var top = points[0].y
		var left = points[0].x
		var right = left
		for point in points:
			top = min(top, point.y)
			left = min(left, point.x)
			right = max(right, point.x)
		var pivot = Vector2((left + right) * 0.5, top)
		for i in range(points.size()):
			points[i] = pivot + (points[i] - pivot) * 0.95
	return _scale_back_hair_mesh(points, slot)


func tail_scale_anchor(attachment):
	var vertices = attachment.get("vertices", [])
	if vertices.size() < 5 or vertices.size() == attachment.get("uvs", []).size():
		return "spine1"
	var parents = model._bone_parents()
	var name = str(model.bone_names_by_index[int(vertices[1])])
	# The chains start at different joints. Use the root of the bound chain,
	# not the hip centre, so the tail stays attached at each size.
	while !name.empty() and name != "spine1":
		var parent = str(parents.get(name, ""))
		if parent == "spine1":
			return name
		name = parent
	return "spine1"


func _scale_about_bone(points, anchor, factor):
	if is_equal_approx(factor, 1.0) or !model.bones.has(anchor):
		return points
	var origin = model._world_point(model.bones[anchor], Vector2.ZERO)
	var scaled = PoolVector2Array()
	for point in points:
		scaled.append(origin + (point - origin) * factor)
	return scaled


func _scale_seat(points):
	# Scale Human/Beastkin ass meshes and their clothing about the mesh centre;
	# Legs maps the two halves of its range to -15% / +25%.
	if points.empty():
		return points
	var limits = MODIFIERS.MODIFIERS["legs"].range
	var neutral = float(limits.default)
	var value = clamp(float(model.proportions.get("legs", neutral)), float(limits.minimum), float(limits.maximum))
	if is_equal_approx(value, neutral):
		return points
	var span = float(limits.maximum) - neutral if value > neutral else neutral - float(limits.minimum)
	var amplitude = 0.25 if value > neutral else 0.15
	var factor = 1.0 + amplitude * (value - neutral) / span
	var minimum = points[0]
	var maximum = points[0]
	for point in points:
		minimum.x = min(minimum.x, point.x)
		minimum.y = min(minimum.y, point.y)
		maximum.x = max(maximum.x, point.x)
		maximum.y = max(maximum.y, point.y)
	var pivot = (minimum + maximum) * 0.5
	var scaled = PoolVector2Array()
	scaled.resize(points.size())
	for i in range(points.size()):
		scaled[i] = pivot + (points[i] - pivot) * factor
	return scaled


# Back hair and cape on human and non-human lower bodies.
# Extra world-axis scale for the three broad back-hair meshes.  Bone length is
# deliberately left in place, so this transform compounds with the skinned pose
# instead of replacing it.  The top edge is the pivot on Y; expressing the
# result around it is the same scale-plus-downward-offset operation without
# depending on where the export placed the mesh origin.
func _scale_back_hair_mesh(points, slot):
	if str(slot.get("name", "")) != HAIR_BACK_MESH_SLOT:
		return points
	if !(str(model.selections.get("hair_back", "")) in HAIR_BACK_MESH_SCALE_PARTS):
		return points
	var scale_y = float(model.proportions.get("hair_back_length", 1.0))
	if is_equal_approx(scale_y, 1.0) or points.empty():
		return points
	var scale_x = 1.0 + (scale_y - 1.0) * 0.5
	var minimum = Vector2(1e9, 1e9)
	var maximum = Vector2(-1e9, -1e9)
	for point in points:
		minimum.x = min(minimum.x, point.x)
		minimum.y = min(minimum.y, point.y)
		maximum.x = max(maximum.x, point.x)
	var pivot = Vector2((minimum.x + maximum.x) * 0.5, minimum.y)
	var scaled = PoolVector2Array()
	scaled.resize(points.size())
	for i in range(points.size()):
		var relative = points[i] - pivot
		scaled[i] = pivot + Vector2(relative.x * scale_x, relative.y * scale_y)
	return scaled


func has_animal_lower_body():
	return model.composed.get("animal_body", "") in ANIMAL_LOWER_BODIES


func _is_verylong_back_hair(attachment_name):
	return attachment_name.get_file() in ["hair_back_verylong1", "hair_back_verylong_wave"]


# Keep the upper mesh and its UVs. Compress only the hanging part into a hem
# that is high at the middle of the waist and drops towards either flank.
# Do the fit in the posed waist frame, so it follows twists and height changes.
func _tuck_animal_back_hem(points, slot, attachment):
	var slot_name = str(slot.get("name", ""))
	var key = str(attachment.get("_attachment_name", ""))
	var verylong_hair = slot_name == HAIR_BACK_MESH_SLOT and _is_verylong_back_hair(key)
	if slot_name != "equip_back" and !verylong_hair:
		return points
	if points.empty() or !has_animal_lower_body():
		return points
	var pose = model._pose_for(slot)
	if !pose.has("spine1"):
		return points
	var waist = _animal_waist_frame(pose)
	var local = _animal_local_hem(points, waist, verylong_hair)
	var rest = _animal_hair_hem_rest(slot, attachment) if verylong_hair else PoolVector2Array()
	var damp = rest.size() == local.size()
	var fitted = PoolVector2Array()
	fitted.resize(local.size())
	for i in range(local.size()):
		var p = local[i]
		if damp:
			# Full damping below the waist, fading out into the untucked hair.
			# Both meshes are in waist space, so body motion is not attenuated.
			var weight = 1.0 - smoothstep(ANIMAL_BACK_HEM_CENTRE, ANIMAL_BACK_HEM_START, rest[i].x)
			p = rest[i].linear_interpolate(p, lerp(1.0, ANIMAL_BACK_HAIR_MOTION_SCALE, weight))
		fitted[i] = waist.xform(p)
	return fitted


func _animal_waist_frame(pose):
	var bone = pose["spine1"]
	var scale = model._display_scale()
	return Transform2D(Vector2(bone.a, -bone.c) * scale, Vector2(bone.b, -bone.d) * scale, Vector2(bone.x, -bone.y) * scale)


func _animal_local_hem(points, waist, verylong_hair):
	var to_waist = waist.affine_inverse()
	var lower = ANIMAL_BACK_HEM_START
	var local = PoolVector2Array()
	for point in points:
		var p = to_waist.xform(point)
		lower = min(lower, p.x)
		local.append(p)
	if lower >= ANIMAL_BACK_HEM_CENTRE:
		return local
	for i in range(local.size()):
		var p = local[i]
		var flank = clamp(inverse_lerp(ANIMAL_BACK_HEM_SHOULDER, ANIMAL_BACK_HEM_WIDTH, abs(p.y)), 0.0, 1.0)
		var hem = ANIMAL_BACK_HEM_CENTRE - ANIMAL_BACK_HEM_DROP * flank * flank
		if p.x < ANIMAL_BACK_HEM_START and lower < hem:
			p.x = lerp(hem, ANIMAL_BACK_HEM_START, inverse_lerp(lower, ANIMAL_BACK_HEM_START, p.x))
		# Grow only the hanging length from the already-fitted waist line.
		if verylong_hair and p.x < ANIMAL_BACK_HEM_CENTRE:
			p.x = lerp(ANIMAL_BACK_HEM_CENTRE, p.x, ANIMAL_BACK_HAIR_LENGTH_SCALE)
		local[i] = p
	return local


# A neutral reference already wearing the same height and hair-length modifiers.
# Cache it per shape instead of solving another rig on every animated frame.
func _animal_hair_hem_rest(slot, attachment):
	var key = [str(attachment.get("_attachment_name", "")), model.height_tier, hash(model.proportions), hash(model.selections)]
	if key == animal_back_hair_rest_key:
		return animal_back_hair_rest
	if !model.setup_pose.has("spine1"):
		return PoolVector2Array()
	var animated_bones = model.bones
	var animated_offsets = model.pose_offsets
	model.bones = model.setup_pose.duplicate(true)
	model.pose_offsets = {}
	var layers = MODIFIERS.layer_factors(model.proportions, model._bone_parents(), model.contract.CONTRACT_ID, model.selections)
	var turns = MODIFIERS.layer_turns(slot.name, model.proportions, model.selections, model.contract.CONTRACT_ID)
	_apply_bone_modifiers(layers.get(slot.name, {}), turns)
	var rest_points = model._mesh_points(attachment.vertices, attachment.uvs.size(), [], model.bones)
	animal_back_hair_rest = _animal_local_hem(rest_points, _animal_waist_frame(model.bones), true)
	animal_back_hair_rest_key = key
	model.bones = animated_bones
	model.pose_offsets = animated_offsets
	return animal_back_hair_rest


# The shin and overlying stockings share a frame-local cache and sample
# the same visible thigh, including alternate and muscular limb slots.
func skinning_rows(slot_name, rows, key):
	# All attachments in Shin slots, including orc/beastkin and muscle overlays,
	# share a mesh-only correction. The skeleton and all other meshes keep the
	# full Legs factor. Cache separately so correction never leaks into Hip/ass.
	if slot_name.to_lower().begins_with("shin"):
		var corrected_key = "shin_mesh/" + key
		if !rows.has(corrected_key):
			rows[corrected_key] = _compensate_shin_skinning_rows(rows[key])
		return rows[corrected_key]
	return rows[key]


func _compensate_shin_skinning_rows(source_rows):
	var value = float(model.proportions.get("legs", 1.0))
	if is_equal_approx(value, 1.0):
		return source_rows
	var factors = MODIFIERS.post_ik_visual_factors({"legs": value}, model.contract.CONTRACT_ID)
	var corrected = source_rows.duplicate(true)
	for i in range(model.bone_names_by_index.size()):
		var factor = factors.get(model.bone_names_by_index[i], Vector2.ONE)
		# Reduce the deviation from neutral by 30%, not the whole size.
		# Undo only Legs' contribution to each weighted vertex's local basis;
		# keep the animated joint positions and unrelated modifiers untouched.
		var ratio_x = (1.0 + (factor.x - 1.0) * 0.7) / factor.x if factor.x != 0.0 else 1.0
		var ratio_y = (1.0 + (factor.y - 1.0) * 0.7) / factor.y if factor.y != 0.0 else 1.0
		corrected[i][0] *= ratio_x
		corrected[i][2] *= ratio_x
		corrected[i][1] *= ratio_y
		corrected[i][3] *= ratio_y
	return corrected


func neutral_leg_rows(pose, legs, cache):
	# Split legs and their equipment use the main solved pose.
	var key = "neutral_leg_rows"
	if pose == model.bones and cache.has(key):
		return cache[key]
	var rows = model._pose_table(pose)
	var factors = MODIFIERS.post_ik_visual_factors({"legs": legs}, model.contract.CONTRACT_ID)
	for i in range(model.bone_names_by_index.size()):
		var factor = factors.get(model.bone_names_by_index[i], Vector2.ONE)
		rows[i][0] /= factor.x
		rows[i][2] /= factor.x
		rows[i][1] /= factor.y
		rows[i][3] /= factor.y
	if pose == model.bones:
		cache[key] = rows
	return rows


# Keep the knee overlap on the same deformation field as the adjoining Hip.
# A uniform Shin scale cannot do this: Hip vertices have different bone weights.
# Preserve the neutral artwork offset, transfer the nearest Hip surface motion,
# then fade back to the ordinary compensated Shin over the upper calf.
func align_shin_knee(points, slot, attachment, deform, pose, rows):
	var name = str(slot.get("name", "")).to_lower()
	if !name.begins_with("shin") or is_equal_approx(float(model.proportions.get("legs", 1.0)), 1.0):
		return points
	var hip_name = "HipL" if name.begins_with("shinl") else "HipR" if name.begins_with("shinr") else ""
	var knee_name = "spine136" if hip_name == "HipL" else "spine129"
	if hip_name.empty() or !pose.has(knee_name):
		return points
	if rows == null:
		rows = {}
	var key = "knee_surface/" + hip_name
	if !rows.has(key):
		var hip_slot = {}
		var hip = {}
		# Some takes replace Hip with Hip_up. Resolve the visible attachment,
		# including the selected race, instead of using a hidden setup mesh.
		for candidate_name in [hip_name, hip_name + "_up"]:
			for candidate in model.slot_data:
				if str(candidate.get("name", "")) != candidate_name:
					continue
				var resolved = model._resolve_attachment(candidate)
				if !resolved.get("vertices", []).empty() and !resolved.get("triangles", []).empty():
					hip_slot = candidate
					hip = resolved
				break
			if !hip.empty():
				break
		if hip.get("vertices", []).empty() or hip.get("triangles", []).empty():
			rows[key] = {}
		else:
			var legs = float(model.proportions.get("legs", 1.0))
			var neutral = neutral_leg_rows(pose, legs, rows)
			var hip_deform = model._attachment_deform(hip_slot, hip)
			# The thigh may have a separate layer pose. Sample its actual drawn
			# deformation field while keeping the shin's own neutral baseline.
			var hip_pose = model._pose_for(hip_slot)
			var hip_full = model._skinning_rows(hip_slot, rows)
			var hip_neutral = neutral_leg_rows(hip_pose, legs, rows)
			var knee = neutral[model.bone_names_by_index.find(knee_name)]
			var scale = model._display_scale()
			var knee_transform = Transform2D(Vector2(knee[0], -knee[2]) * scale, Vector2(knee[1], -knee[3]) * scale, Vector2(knee[4], -knee[5]) * scale)
			var reference = model._mesh_points(hip.vertices, hip.get("uvs", []).size(), hip_deform, hip_pose, hip_neutral)
			# Every shin vertex searches the same triangles on this frame.
			var bounds = []
			for i in range(0, hip.triangles.size(), 3):
				var a = reference[int(hip.triangles[i])]
				var b = reference[int(hip.triangles[i + 1])]
				var c = reference[int(hip.triangles[i + 2])]
				bounds.append(Rect2(a, Vector2.ZERO).expand(b).expand(c))
			rows[key] = {
				"slot": hip_slot.name,
				"attachment": hip.get("_attachment_name", ""),
				"rows": neutral,
				"neutral": reference,
				"drawn": model._mesh_points(hip.vertices, hip.get("uvs", []).size(), hip_deform, hip_pose, hip_full),
				"triangles": hip.triangles,
				"bounds": bounds,
				"knee_inverse": knee_transform.affine_inverse(),
				"length": float(pose[knee_name].definition.get("length", 250.0)),
			}
	var surface = rows[key]
	if surface.empty():
		return points
	var baseline = model._mesh_points(attachment.vertices, attachment.get("uvs", []).size(), deform, pose, surface.rows)
	var result = PoolVector2Array(points)
	for i in range(points.size()):
		var along = surface.knee_inverse.xform(baseline[i]).x
		var blend = clamp((along - surface.length * 0.08) / (surface.length * 0.27), 0.0, 1.0)
		if blend >= 1.0:
			continue
		blend = blend * blend * (3.0 - 2.0 * blend)
		var joined = baseline[i] + _nearest_mesh_motion(baseline[i], surface)
		result[i] = joined.linear_interpolate(points[i], blend)
	return result


func _nearest_mesh_motion(point, surface):
	var neutral = surface.neutral
	var drawn = surface.drawn
	var triangles = surface.triangles
	var nearest_distance = INF
	var motion = Vector2.ZERO
	for index in range(surface.bounds.size()):
		# A triangle outside the current search radius cannot improve the
		# result. Pad for float rounding and Rect2's exclusive right/bottom.
		if nearest_distance < INF and !surface.bounds[index].grow(sqrt(nearest_distance) + 0.01).has_point(point):
			continue
		var i = index * 3
		var ia = int(triangles[i])
		var ib = int(triangles[i + 1])
		var ic = int(triangles[i + 2])
		var a = neutral[ia]
		var b = neutral[ib]
		var c = neutral[ic]
		var determinant = (b - a).cross(c - a)
		if abs(determinant) > 0.000001:
			var wb = (point - a).cross(c - a) / determinant
			var wc = (b - a).cross(point - a) / determinant
			if wb >= 0.0 and wc >= 0.0 and wb + wc <= 1.0:
				return (drawn[ia] - a) * (1.0 - wb - wc) + (drawn[ib] - b) * wb + (drawn[ic] - c) * wc
		for edge in [[ia, ib], [ib, ic], [ic, ia]]:
			var start = neutral[edge[0]]
			var end = neutral[edge[1]]
			var segment = end - start
			var amount = clamp((point - start).dot(segment) / segment.length_squared(), 0.0, 1.0) if segment.length_squared() > 0.000001 else 0.0
			var distance = point.distance_squared_to(start + segment * amount)
			if distance < nearest_distance:
				nearest_distance = distance
				motion = (drawn[edge[0]] - start).linear_interpolate(drawn[edge[1]] - end, amount)
	return motion


# Ear seams are bound once per rebuild, then placed on the current head
# and hair contours after all their polygons have been updated.
class EarFit:
	# Temporary fit for the character atlas only. Each mesh contains BOTH ears.
	# Path, vertex count and two pairs of seam vertices are from Doll_characters.
	# A repeated index means the mesh already has a vertex at the root centre.
	# Slope is the horizontal reach per unit of rise, zero for temple mounts.
	const CUTS = {
		"ears_fox_n5": {path = "characters/46_zephyra/ears_zephyra", count = 48, roots = [17, 17, 10, 10], slope = 1.0},
		"ears_fox_n6": {path = "characters/39_kuro/ears_kuro", count = 40, roots = [13, 13, 8, 8], slope = 1.0},
		"character_mae_ears": {path = "characters/45_mae/ears_mae", count = 41, roots = [25, 25, 20, 20], slope = 1.0},
		"character_amelia_ears": {path = "characters/32_amelia/ears_amelia", count = 40, roots = [17, 17, 12, 12], slope = 1.0},
		"character_daisy_ears": {path = "characters/33_daisy/ears_daisy", count = 59, roots = [29, 30, 25, 25], slope = 0.72},
		"ears_elven3": {path = "characters/42_lilith/ears_lilith", count = 37, roots = [20, 20, 24, 25], slope = 0.0},
		"ears_elven4": {path = "characters/36_heleviel/ears_hel", count = 30, roots = [20, 21, 24, 25], slope = 0.0},
		"ears_elven5": {path = "characters/35_erdyna/ears_erdyna", count = 18, roots = [3, 3, 4, 4], slope = 0.0, fringe_limit = 30.0},
		"ears_goblin2": {path = "characters/43_hara/ears_hara", count = 35, roots = [20, 20, 25, 25], slope = 0.0},
		"character_grasha_ears": {path = "characters/48_grasha/ears_grasha", count = 32, roots = [6, 7, 9, 10], slope = 0.0},
	}
	const PUSH = preload("res://Character_generator/Doll2Spine/universal/doll_push.gd")

	var offsets = {}
	var _ears
	var _surfaces = []
	var _cut
	var _sides = []


	func bind(records, part):
		offsets.clear()
		_ears = null
		_surfaces.clear()
		_sides.clear()
		_cut = CUTS.get(part)
		if _cut == null:
			return
		for record in records:
			if record.inset:
				continue
			var attachment = record.attachment
			match record.slot.name:
				"ears":
					if attachment.get("path") != _cut.path or attachment.get("uvs", []).size() != 2 * _cut.count:
						return
					_ears = record
					# Use the unrotated attachment UVs. Screen x changes with tilt and push.
					for i in range(_cut.count):
						_sides.append(0 if attachment.uvs[2 * i] < 0.5 else 1)
				"head", "head_skull", "hairs_base", "hairs_fringe":
					if int(attachment.get("hull", 0)) >= 3:
						_surfaces.append(record)


	# Called only after skinning has replaced the polygons for this pose. Translate
	# each half rigidly so the authored tip motion, bend and texture stay intact.
	func apply(head, scale, shift):
		if _ears == null:
			return
		offsets.clear()
		if head == null or !is_instance_valid(_ears.polygon) or !_ears.clipping.empty():
			return
		var points = _ears.polygon.polygon
		if points.size() != _sides.size():
			return
		# Spine's head X points up. Measure in right/down axes about the skull,
		# removing the current head rotation, scale, shear and named-face offset.
		var frame = Transform2D(Vector2(-head.b, head.d) * scale,
			Vector2(-head.a, head.c) * scale, Vector2(head.x, -head.y) * scale + shift)
		if is_zero_approx(frame.x.cross(frame.y)):
			return
		frame.origin += frame.basis_xform(Vector2(6, -112))
		var inverse = frame.affine_inverse()
		var local = inverse.xform(points)
		var upper = _cut.slope > 0.0
		var mount = PUSH.EARS_ANIMAL if upper else PUSH.EARS_POINTED
		var roots = _cut.roots
		var deltas = []
		for side in [0, 1]:
			var sign_x = -1.0 if side == 0 else 1.0
			var root = (local[roots[2 * side]] + local[roots[2 * side + 1]]) * 0.5
			var direction = Vector2(sign_x * _cut.slope, -1).normalized() if upper else Vector2(sign_x, 0)
			var start = Vector2.ZERO if upper else Vector2(0, 40)
			var skull = 0.0
			var hair = 0.0
			var fringe = 0.0
			for record in _surfaces:
				if !is_instance_valid(record.polygon) or !record.polygon.visible or !record.clipping.empty():
					continue
				var edge = _reach(inverse.xform(record.polygon.polygon), int(record.attachment.hull), start, direction)
				if record.slot.name.begins_with("hairs_"):
					hair = max(hair, edge)
					if record.slot.name == "hairs_fringe":
						fringe = edge
				else:
					skull = max(skull, edge)
			if skull <= 0.0:
				return
			# Keep a seam under the opaque contour. Long locks and accessories
			# must not pull the root away from the skull, especially at the temple.
			var volume = clamp(hair - skull, 0.0, 24.0 if upper else 13.0)
			# Erdyna's short tips can disappear completely under a wide fringe.
			# Base hair is drawn behind them and does not need this allowance.
			if _cut.has("fringe_limit"):
				volume = max(volume, min(fringe - skull, _cut.fringe_limit))
			var distance = skull + volume - 12.0 - (root - start).dot(direction)
			if !upper and volume > 0.0:
				# On a downstroke the inner corner can swing past the fringe
				# over the eyes. Only move it out as far as the hair can cover.
				var nearest = INF
				for i in range(local.size()):
					if _sides[i] == side:
						nearest = min(nearest, local[i].x * sign_x)
				var clearance = skull + volume - 20.0 - nearest
				distance += clamp(clearance - distance, 0.0, volume * 0.35)
			distance = clamp(distance, -34.0, 18.0 if upper else 32.0)
			deltas.append(frame.basis_xform(direction * distance))
		for i in range(points.size()):
			points[i] += deltas[_sides[i]]
		_ears.polygon.polygon = points
		for side in [0, 1]:
			offsets[mount[side]] = deltas[side] + shift


	# Spine stores the ordered outline first, followed by the interior vertices.
	func _reach(points, hull, start, direction):
		if hull > points.size():
			return 0.0
		var farthest = 0.0
		var previous = points[hull - 1]
		for i in range(hull):
			var hit = Geometry.segment_intersects_segment_2d(start, start + direction * 200.0, previous, points[i])
			if hit != null:
				farthest = max(farthest, (hit - start).dot(direction))
			previous = points[i]
		return farthest
