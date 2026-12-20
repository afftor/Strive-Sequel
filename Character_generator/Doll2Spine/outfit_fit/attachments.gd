extends Reference

# Santa swaps pieces on the standard slot timelines. Frozen also has tracks
# imported from its own rig, keyed separately for each region of a composed pose.
const PRESETS = preload("../doll2_character_presets.gd")


static func owns_keys(attachment_name):
	return attachment_name.begins_with(PRESETS.SANTA_PATH) or attachment_name.begins_with(PRESETS.FROZEN_PATH)


static func resolve(model, slot_name, setup):
	if setup.begins_with(PRESETS.FROZEN_PATH):
		return _frozen_attachment(model, slot_name, setup)
	return _santa_attachment(model, slot_name, setup)


static func sample_frozen_keys(model, result, animation_name, time):
	var takes = model.skeleton.get("frozen_keys", {})
	var owners = model.composed_info.get(animation_name, {}).get("owners", {})
	for role in ["lower", "arms", "torso"]:
		var take = owners.get(role, animation_name)
		var at = time
		if take != animation_name:
			var duration = float(model.animation_durations.get(animation_name, 0.0))
			if duration > 0.0:
				at *= float(model.animation_durations.get(take, duration)) / duration
		for slot in takes.get(take, {}):
			var is_lower = str(slot).begins_with("equip_hip_") or str(slot).begins_with("equip_shin_") or str(slot).begins_with("equip_leg_") or slot == "equip_pelvis"
			var is_arms = str(slot).begins_with("equip_hand_") or str(slot).begins_with("equip_arm_") or str(slot).begins_with("equip_shoulder_")
			if (is_lower and role != "lower") or (is_arms and role != "arms") or (!is_lower and !is_arms and role != "torso"):
				continue
			for key in takes[take][slot]:
				if float(key.get("time", 0.0)) <= at:
					result["frozen:" + str(slot)] = key.name


static func whole_stockings(model):
	for name in model._ordered_active_animations():
		var lower = str(model.composed_info.get(name, {}).get("owners", {}).get("lower", name))
		if lower in ["sex_standing", "blowjob", "handjob1", "handjob2", "simult_handjob",
				"handjobside1", "handjobside2", "titjob"]:
			return true
	return false


# A split body can still wear the whole boot when the take actually
# reshapes it. The body pose alone says nothing about the available cut.
static func _santa_whole_leg(model, slot):
	if str(model.animation_attachments.get(slot, "")).begins_with(PRESETS.SANTA_PATH):
		return true
	if model._body_slot_visible(slot.trim_prefix("equip_")):
		return true
	var cut = str(model.composed.get(slot, ""))
	for name in model._ordered_active_animations():
		var tracks = model._animation_data(name).get("attachments", {}).get(model.SKIN_NAME, {})
		if !tracks.get(slot, {}).get(cut, {}).get("deform", []).empty():
			return true
	return false


static func _split_limb_visible(model, slot):
	var limb = PRESETS.SANTA_LIMBS[slot]
	return model._body_slot_visible(limb) or (limb.ends_with("_up") and model._body_slot_visible(limb.trim_suffix("_up")))


static func _santa_attachment(model, slot_name, attachment_name):
	if slot_name in ["equip_hand_left", "equip_hand_right"]:
		if model.CATALOGUE.has_tag(model.selections.get("body", ""), "beastkin"):
			return ""
		var palm = "hand_left" if slot_name == "equip_hand_left" else "hand_right"
		if model.animation_attachments.has(palm) and str(model.animation_attachments[palm]).empty():
			return ""
		var animated_glove = str(model.animation_attachments.get(slot_name, ""))
		if animated_glove.begins_with(PRESETS.SANTA_PATH):
			attachment_name = animated_glove
	if PRESETS.SANTA_LIMBS.has(slot_name):
		var whole_slot = "equip_leg_left" if slot_name.ends_with("_left") else "equip_leg_right"
		if _santa_whole_leg(model, whole_slot) or !_split_limb_visible(model, slot_name):
			return ""
	if slot_name in ["equip_leg_left", "equip_leg_right"]:
		var authored_leg = str(model.animation_attachments.get(slot_name, ""))
		if authored_leg.begins_with(PRESETS.SANTA_PATH):
			var available = model.skin_map.get(model.SKIN_NAME, {}).get("attachments", {}).get(slot_name, {})
			if model._body_fit.is_grasha() or model.CATALOGUE.has_tag(model.selections.get("body", ""), "beastkin"):
				var beast = authored_leg + "_beastkin"
				if authored_leg.ends_with("_down"):
					beast = authored_leg.replace("_down", "_beastkin_down")
				if available.has(beast):
					authored_leg = beast
			if available.has(authored_leg):
				attachment_name = authored_leg
		elif !_santa_whole_leg(model, slot_name):
			return ""
	return attachment_name


# Frozen uses bare hands for these grips, including borrowed arm tracks.
# The standalone test_combo keeps its authored gloves.
static func frozen_bare_hands(model):
	for animation_name in model._ordered_active_animations():
		var owner = str(model.composed_info.get(animation_name, {}).get("owners", {}).get("arms", animation_name))
		if "handjob" in owner or "handjob" in str(animation_name):
			return true
	return false


static func _frozen_attachment(model, slot, setup):
	var choices = model.skin_map.get(model.SKIN_NAME, {}).get("attachments", {}).get(slot, {})
	var keyed = "frozen:" + slot
	var selected = str(model.animation_attachments.get(keyed, setup))
	if selected.empty():
		return ""
	var beast = model.CATALOGUE.has_tag(model.selections.get("body", ""), "beastkin")
	var left = slot.ends_with("_left")
	var side = "left" if left else "right"
	var cap = "L" if left else "R"
	if slot.begins_with("equip_hand_"):
		if frozen_bare_hands(model):
			return ""
		var palm = "hand_" + side
		if model.animation_attachments.has(palm):
			var hand = str(model.animation_attachments[palm])
			if hand.empty():
				return ""
			if !model.animation_attachments.has(keyed):
				for pose in ["1", "2", "3"]:
					if hand.to_lower().ends_with(cap.to_lower() + pose):
						selected = PRESETS.FROZEN_PATH + "Hand" + cap + pose + "_frozen"
						break
	elif slot.begins_with("equip_hip_") or slot.begins_with("equip_shin_") or slot.begins_with("equip_leg_"):
		beast = beast or model._body_fit.is_grasha()
		# When the donor has no leg keys, follow the wearer's visible cuts.
		var whole = model._body_slot_visible("leg_" + side) and !model.animation_attachments.has("frozen:equip_leg_" + side)
		if slot.begins_with("equip_leg_") != whole:
			return ""
		if !whole and !_split_limb_visible(model, slot):
			return ""
	var base = selected.substr(0, selected.length() - 9) if selected.ends_with("_beastkin") else selected
	var fit = base + "_beastkin" if beast else base
	if choices.has(fit):
		return fit
	return selected if choices.has(selected) else setup
