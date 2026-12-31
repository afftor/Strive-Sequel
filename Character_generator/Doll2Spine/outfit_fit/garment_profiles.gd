extends Reference

# Profiles follow the active drawing, including animation swaps.
const PRESETS = preload("../doll2_character_presets.gd")
const UNDERWEAR_STOCKINGS = ["legl_underwear2", "legl_underwear2_beastkin", "legr_armor_underwear2", "legr_armor_underwear2_beastkin"]
const MAID_RIGHT = ["legr_armor1", "legr_armor1_beastkin"]
const SIDE_SEAMS_ONLY = ["tits_slave_small"]
const FROZEN_GLOVE_WIDTH = 0.97
const FROZEN_DROP = {
	"equip_pelvis": 7.0,
	"equip_shin": 5.0, "equip_hip": 5.0,
}
const SANTA_DROP = {
	"equip_breasts": 3.0,
	"equip_leg_left": 4.0, "equip_leg_right": 4.0,
}


static func adjust_cut(model, points, slot_name, path):
	if slot_name == "equip_pelvis" and path == PRESETS.AIRE_PATH + "pelvis_aire":
		var offset = Vector2(-3, 5) * model._display_scale()
		for i in range(points.size()):
			points[i] += offset
		return points
	var drop = 0.0
	if path.begins_with(PRESETS.FROZEN_PATH):
		if slot_name.begins_with("equip_shin_"):
			drop = FROZEN_DROP.equip_shin
		elif slot_name.begins_with("equip_hip_"):
			drop = FROZEN_DROP.equip_hip
		elif slot_name == "equip_pelvis":
			drop = FROZEN_DROP.equip_pelvis
		if slot_name.begins_with("equip_hand_") and !points.empty():
			var lo = points[0].x
			var hi = lo
			for p in points:
				lo = min(lo, p.x)
				hi = max(hi, p.x)
			var centre = (lo + hi) * 0.5
			for i in range(points.size()):
				points[i].x = lerp(centre, points[i].x, FROZEN_GLOVE_WIDTH)
	elif path.begins_with(PRESETS.SANTA_PATH):
		drop = SANTA_DROP.get(slot_name, 0.0)
	if drop != 0.0:
		var offset = Vector2(0.0, drop) * model._display_scale()
		for i in range(points.size()):
			points[i] += offset
	return points
