extends Reference

# The preview passes the current draw order by reference, before and after
# its body, accessory and tattoo rules. Never reorder the shared catalogue.
const ATTACHMENTS = preload("attachments.gd")
const ARM_GEAR_LAYERS = {
	"equip_arm_left": ["arm_left", "race_arm_left"],
	"equip_arm_right": ["arm_right", "race_arm_right"],
	"equip_shoulder_left": ["shoulder_left", "shoulderl_muscle", "race_shoulder_left"],
	"equip_shoulder_right": ["shoulder_right", "shoulderr_muscle", "race_shoulder_right"],
}


static func keep_winter_gear_above_skin(model, order):
	var leg_blocks = {}
	for side in ["left", "right"]:
		var cap = "L" if side == "left" else "R"
		var hand = "equip_hand_" + side
		var anchors = ["hand_" + side, "fing" + cap, "arm_" + side, "equip_arm_" + side]
		_winter_slot_above(model, order, hand, anchors)
		anchors = ["leg_" + side, "leg" + cap.to_lower() + "_muscle", "tatoo_hip" + cap,
			"Hip" + cap, "Hip" + cap + "_muscle", "Hip" + cap + "_up", "Hip" + cap + "_muscle_up",
			"Shin" + cap, "Shin" + cap + "_muscle"]
		for gear in ["equip_hip_", "equip_shin_", "equip_leg_"]:
			if _winter_slot_above(model, order, gear + side, anchors):
				anchors.append(gear + side)
		if ("equip_leg_" + side) in anchors or ("equip_shin_" + side) in anchors:
			anchors.append("race_leg_" + side)
			leg_blocks[side] = anchors
	# The standing Frozen cut uses the opposite hip bone. Keep its original
	# Spine stacking: right thigh, right shin, then the left leg layers.
	if str(model.animation_attachments.get("frozen:equip_hip_right", "")).ends_with("_blowjob"):
		model._apply_draw_order_fixes(order, [{"slot": "equip_shin_right", "before": "equip_hip_left"}])
		model._apply_draw_order_fixes(order, [{"slot": "equip_hip_right", "before": "equip_shin_right"}])
		return
	if leg_blocks.has("left") and leg_blocks.has("right"):
		var front = -1
		for slot_name in leg_blocks.left:
			front = max(front, order.find(slot_name))
		if front < 0:
			return
		var anchor = order[front]
		var right_block = []
		for slot_name in order:
			if slot_name in leg_blocks.right:
				right_block.append(slot_name)
		for slot_name in right_block:
			order.erase(slot_name)
		var at = order.find(anchor) + 1
		for slot_name in right_block:
			order.insert(at, slot_name)
			at += 1


static func _winter_slot_above(model, order, slot_name, anchors):
	var piece = str(model.composed.get(slot_name, ""))
	if !ATTACHMENTS.owns_keys(piece):
		return false
	var top = -1
	for anchor in anchors:
		top = max(top, order.find(anchor))
	if top < 0:
		return false
	var anchor = order[top]
	if !order.has(slot_name):
		order.append(slot_name)
	model._apply_draw_order_fixes(order, [{"slot": slot_name, "after": anchor}])
	return true


# Handjob keys can bring the arm forward while leaving its sleeve behind.
static func keep_sleeves_above_arms(model, order):
	for gear_slot in ARM_GEAR_LAYERS:
		if !model.composed.has(gear_slot):
			continue
		var front = order.find(gear_slot)
		var anchor = ""
		for skin_slot in ARM_GEAR_LAYERS[gear_slot]:
			if model.part_hidden_slots.has(skin_slot) or str(model.animation_attachments.get(skin_slot, model.composed.get(skin_slot, ""))).empty():
				continue
			var index = order.find(skin_slot)
			if index > front:
				front = index
				anchor = skin_slot
		if !anchor.empty():
			model._apply_draw_order_fixes(order, [{"slot": gear_slot, "after": anchor}])
