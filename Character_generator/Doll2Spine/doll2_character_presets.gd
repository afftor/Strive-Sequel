extends Reference

const ATTACHMENT_PREFIX = "characters/"
const KURO_LIPS_TEXTURE = "res://Character_generator/Doll2Spine/lips_kuro.png"
const SKIN_SLOTS = ["head", "face", "ears", "lips"]
const CHARACTER_MAP = preload("res://Character_generator/Doll2Spine/universal/doll_character_map.gd")
# Named meshes that now supply a regular cut. The stat in the game record
# defines its public ID on both rigs. Private ears have no public part ID.
const POOLED = {"ears": ["lilith", "heleviel", "erdyna", "hara", "zephyra", "kuro"], "tails": ["cali"]}
const REPLACED = {"ears": ["aire", "lilia", "lira", "cali", "rouge"], "tails": ["zephyra", "kuro"]}
const PRIVATE_EARS = {"character_amelia_ears": "amelia", "character_daisy_ears": "daisy"}
const AUTHORED_EARS = ["character_mae_ears", "character_amelia_ears", "character_daisy_ears"]
const ERDYNA_HIDDEN_SCALES = ["race_shoulder_left", "race_shoulder_right", "race_pelvis"]
# Skin picker value captured from the open Aire preview.
const SAVED_SKIN = {"aire": Color(173.0 / 255.0, 96.0 / 255.0, 73.0 / 255.0)}
const COLORS = preload("res://Character_generator/Doll2Spine/universal/doll_colors.gd")
const HAIR_CHANNELS = ["hair", "hair_back", "hair_assist"]
# Median opaque base + fringe RGB in the donor atlas. A swatch and a
# lightness reference only. An undyed mesh still draws its original texels.
const HAIR_SAMPLES = {
	"aire": "d5652b", "amelia": "9f4f2d", "ana": "fad29c", "cali": "a59997",
	"daisy": "6d432f", "erdyna": "69895f", "grasha": "3e3b37", "hara": "692435",
	"heleviel": "d4dedd", "jean": "efc997", "kuro": "2a2828", "lilia": "ea8d44",
	"lilith": "ae497e", "lira": "cea9c5", "mae": "936458", "rouge": "ca5114",
	"zephyra": "efe4e4",
}
const HAIR_FAMILIES = {}
const GAME_PRESETS = preload("res://assets/data/pregen_characters_data.gd")
const MODIFIERS = preload("res://Character_generator/Doll2Spine/universal/doll_modifiers.gd")
const TITS = {
	"flat": "flat", "small": "small", "average": "normal", "average_high": "normal",
	"average_narrow": "normal", "average_wide": "normal", "big": "large",
	"big_high": "large", "big_narrow": "large", "huge": "big", "huge_high": "big",
	"huge_narrow": "big", "masculine": "flat", "big_wide": "large", "huge_wide": "big",
}
const PREGNANCY = {"no": "none", "early": "mid", "heavy": "big"}
const SIZE_STATS = {
	"hair_length": "hair_base_length", "hair_back_length": "hair_back_length",
	"hair_assist_length": "hair_assist_length", "butt": "ass_size",
}
const ROUGE_TAIL = "tail_wolf_rouge"
const ROUGE_BONES = ["spine144", "spine145", "spine146", "spine147", "spine148",
	"spine149", "spine150", "spine151", "spine152", "spine153"]
const EXTRA_LAYERS = {"tail1_rouge": "tails", "tail2_rouge": "tails",
	"tatoo_hipL": "equip_leg_left", "tatoo_hipR": "equip_leg_right",
	"tatoo_shouldl": "equip_shoulder_left", "tatoo_shouldr": "equip_shoulder_right"}
const TAIL_SLOTS = ["tails", "tail1_rouge", "tail2_rouge"]
const SANTA_OUTFIT = "outfit_santa"
const SANTA_PATH = "characters/126_armory_set_santa/"
const ANA_OUTFIT = "outfit_ana"
const ANA_FOLDER = "127_armory_set_anastasia/"
const ANA_PATH = "characters/" + ANA_FOLDER
const HEL_OUTFIT = "outfit_hel"
const HEL_FOLDER = "134_hel_outfit/"
const HEL_PATH = "characters/" + HEL_FOLDER
const HARA_OUTFIT = "outfit_hara"
const HARA_FOLDER = "133_hara_outfit/"
const HARA_PATH = "characters/" + HARA_FOLDER
const ERDYNA_OUTFIT = "outfit_erdyna"
const ERDYNA_FOLDER = "132_erdyna_outfit/"
const ERDYNA_PATH = "characters/" + ERDYNA_FOLDER
const CALI_OUTFIT = "outfit_cali"
const CALI_FOLDER = "130_cali_outfit/"
const CALI_PATH = "characters/" + CALI_FOLDER
const AMELIA_OUTFIT = "outfit_amelia"
const AMELIA_FOLDER = "129_amelia_outfit/"
const AMELIA_PATH = "characters/" + AMELIA_FOLDER
const DAISY_OUTFIT = "outfit_daisy"
const DAISY_FOLDER = "131_daisy_outfit/"
const DAISY_PATH = "characters/" + DAISY_FOLDER
const AIRE_OUTFIT = "outfit_aire"
const AIRE_FOLDER = "128_aire_outfit/"
const AIRE_PATH = "characters/" + AIRE_FOLDER
const FROZEN_OUTFIT = "outfit_frozen"
const FROZEN_FOLDER = "127_armory_set_frozen/"
const FROZEN_PATH = "characters/127_armory_set_frozen/"
const SANTA_LIMBS = {"equip_hip_left": "HipL_up", "equip_hip_right": "HipR_up",
	"equip_shin_left": "ShinL", "equip_shin_right": "ShinR"}
const SLOT_GROUPS = {
	"head": "head", "face": "face", "eyes": "eyes", "eyebrows": "eyebrows",
	"ears": "ears", "lips": "lips", "noses": "nose",
	"hairs_base": "hair", "hairs_fringe": "hair",
	"hairs_back": "hair_back", "hairs_assist": "hair_assist",
	"horns": "horns", "equip_masks": "mask",
	"tails": "tails", "tail1_rouge": "tails", "tail2_rouge": "tails",
	"tatoo_hipL": "tattoo", "tatoo_hipR": "tattoo",
	"tatoo_shouldl": "tattoo", "tatoo_shouldr": "tattoo",
}
const TAILS = {
	"mae": "tail_tanuk", "amelia": "tail_cat", "rouge": ROUGE_TAIL,
}

static func character_id(unique):
	var id = str(unique).to_lower()
	return "ana" if id in ["anastasia", "anastasiabroken"] else id


# The salon and the quick picker must agree even when "none" is the
# same value as the stat that was hidden by the preset. Preview clients
# without a character's stats component always use the original look.
static func look_edits(character):
	var data = character.get("statlist") if character != null else null
	return data.named_look_edits if data != null and "named_look_edits" in data else {}


static func customize(character, stat, value, restore = false):
	var edits = look_edits(character)
	if restore:
		if !edits.has(stat):
			return
		value = edits[stat]
		edits.erase(stat)
	elif character.get_stat("unique") != null and character.get_stat("sex") != "male" and !edits.has(stat):
		if CHARACTER_MAP.FEEDS.has(stat) or stat.begins_with("body_color_") \
				or stat in ["eye_color", "freckles", "skin_coverage", "tattoo_crotch_style", "tattoo_crotch_color"]:
			edits[stat] = character.get_stat(stat)
	character.set_stat(stat, value)


# Never write the swatch into the character. The original palette keys also
# drive descriptions and colours borrowed by other body parts in old saves.
static func original_hair_code(id, stat):
	if !HAIR_SAMPLES.has(id) or !stat.begins_with("hair_") or !("_color_" in stat):
		return ""
	var layer = stat.split("_color_")[0]
	if !layer in ["hair_base", "hair_back", "hair_assist"]:
		return ""
	if HAIR_FAMILIES.empty():
		for entry in GAME_PRESETS.new().pregen_characters.values():
			HAIR_FAMILIES[character_id(entry.get("unique", ""))] = entry.get("hair_color", "")
	var tones = COLORS.hair_pair(HAIR_FAMILIES.get(id, ""), layer)
	return tones[1 if stat.ends_with("_2") else 0]


static func hair_colour(id, stat, value):
	var original = original_hair_code(id, stat)
	if original != "" and (value == original or value == "" or value == null):
		return Color(HAIR_SAMPLES[id])
	return COLORS.colour_of(stat, value)


static func game_appearance(id):
	var code = "anastasia" if id == "ana" else id
	var stats = {}
	for record in GAME_PRESETS.new().pregen_characters.values():
		if record.get("code", "") == code:
			stats = record
			break
	if stats.empty():
		return {}
	var sizes = {}
	for key in SIZE_STATS:
		sizes[key] = MODIFIERS.step_factor(key, stats.get(SIZE_STATS[key], ""))
	sizes["muscle_alpha"] = 100.0 if bool(stats.get("muscular", false)) else 0.0
	var height = str(stats.get("height", ""))
	if id == "ana":
		# Preview-only exception: one tier above the game's Anastasia.
		var tier = MODIFIERS.HEIGHT_ORDER.find(height)
		if tier >= 0:
			height = MODIFIERS.HEIGHT_ORDER[min(tier + 1, MODIFIERS.HEIGHT_ORDER.size() - 1)]
	return {
		"skin_code": str(stats.get("body_color_skin", stats.get("skin", ""))),
		"height": height if height in MODIFIERS.HEIGHT_ORDER else MODIFIERS.HEIGHT_DEFAULT,
		"proportions": sizes,
		"axes": {
			"tits_size": "small" if id == "cali" else TITS.get(stats.get("tits_size", ""), "normal"),
			"pregnancy": PREGNANCY.get(stats.get("pregnancy_status", ""), "none"),
			"legs": "orc" if str(stats.get("race", "")) in ["Orc", "Goblin"] else "default",
			"many_tits": ["none", "4", "6"][int(clamp(int(stats.get("multiple_tits", 0)), 0, 2))],
		},
	}


# Use the character folder as the authoritative spelling of the suffix: the
# export also contains short variants like _hel and old typos _lila/_zwphyra.
static func install(built, donor, imported, bone_map, body_map):
	var attachments = built.skin_map["default"].attachments
	var source_skin = {}
	for skin in donor.get("skins", []):
		if skin.name == "default":
			source_skin = skin.get("attachments", {})
			break
	for slot in donor.get("slots", []):
		if (EXTRA_LAYERS.has(slot.name) or SANTA_LIMBS.has(slot.name)) and source_skin.has(slot.name) and !attachments.has(slot.name):
			built.slot_data.append({"name": slot.name, "bone": slot.bone})
			attachments[slot.name] = {}
	# Keep the character export's torso weights and deformation channels together.
	# The separate idle4 attachment belongs to the base rig.
	for slot in ["torso", "face", "ears"]:
		for key in source_skin.get(slot, {}):
			if slot == "torso" and !key in ["torso", "beastkin_torso"]:
				continue
			var source = source_skin.get(slot, {}).get(key, {})
			if source.empty() or !attachments.get(slot, {}).has(key):
				continue
			var mesh = _retarget(source, body_map)
			if mesh.empty():
				continue
			var region = imported.atlas.get(source.get("path", ""), {})
			var page = imported.pages.get(region.get("page", ""), {})
			if page.get("texture") == null:
				continue
			mesh["path"] = ATTACHMENT_PREFIX + source.path
			built.atlas[mesh.path] = region
			built.pages[region.page] = page
			attachments[slot][key] = mesh
			_copy_character_curves(built.skeleton, donor, slot, key, key, source, body_map)
	var folder_pattern = RegEx.new()
	folder_pattern.compile("^[3-9][0-9]_([a-z0-9]+)$")
	var names = {}
	var definitions = {}
	var defaults = {}
	for record in GAME_PRESETS.new().pregen_characters.values():
		var code = record.get("code", "")
		defaults[code] = {}
		for stat in ["ears", "tail"]:
			if record.has(stat):
				defaults[code][CHARACTER_MAP.FEEDS[stat]] = CHARACTER_MAP.resolve(stat, record[stat])
	var santa = _install_santa(built, donor, source_skin, imported, bone_map, attachments)
	if !santa.empty():
		definitions[SANTA_OUTFIT] = {"group": "outfit", "display": "Santa", "slots": santa, "unpainted": true}
	var frozen = _install_santa(built, donor, source_skin, imported, bone_map, attachments, FROZEN_FOLDER)
	if !frozen.empty():
		definitions[FROZEN_OUTFIT] = {"group": "outfit", "display": "Frozen", "slots": frozen, "unpainted": true}
		built.skeleton["frozen_keys"] = _frozen_keys(donor, attachments)
	var ana = _install_santa(built, donor, source_skin, imported, bone_map, attachments, ANA_FOLDER, body_map)
	if !ana.empty():
		definitions[ANA_OUTFIT] = {"group": "outfit", "display": "Ana", "slots": ana, "unpainted": true}
	# Aire is fitted relative to the body, not the export canvas origin.
	var aire = _install_santa(built, donor, source_skin, imported, body_map, attachments, AIRE_FOLDER)
	if !aire.empty():
		definitions[AIRE_OUTFIT] = {"group": "outfit", "display": "Aire", "slots": aire, "unpainted": true}
	var daisy = _install_santa(built, donor, source_skin, imported, body_map, attachments, DAISY_FOLDER)
	if !daisy.empty():
		definitions[DAISY_OUTFIT] = {"group": "outfit", "display": "Daisy", "slots": daisy, "unpainted": true}
	var amelia = _install_santa(built, donor, source_skin, imported, body_map, attachments, AMELIA_FOLDER)
	if !amelia.empty():
		definitions[AMELIA_OUTFIT] = {"group": "outfit", "display": "Amelia", "slots": amelia, "unpainted": true}
	var cali = _install_santa(built, donor, source_skin, imported, body_map, attachments, CALI_FOLDER)
	if !cali.empty():
		definitions[CALI_OUTFIT] = {"group": "outfit", "display": "Cali", "slots": cali, "unpainted": true}
	var hel = _install_santa(built, donor, source_skin, imported, body_map, attachments, HEL_FOLDER)
	if !hel.empty():
		definitions[HEL_OUTFIT] = {"group": "outfit", "display": "Hel", "slots": hel, "unpainted": true}
	var hara = _install_santa(built, donor, source_skin, imported, body_map, attachments, HARA_FOLDER)
	if !hara.empty():
		definitions[HARA_OUTFIT] = {"group": "outfit", "display": "Hara", "slots": hara, "unpainted": true}
	var erdyna = _install_santa(built, donor, source_skin, imported, body_map, attachments, ERDYNA_FOLDER)
	if !erdyna.empty():
		definitions[ERDYNA_OUTFIT] = {"group": "outfit", "display": "Erdyna", "slots": erdyna, "unpainted": true}
	for slot in SLOT_GROUPS:
		if !attachments.has(slot):
			continue
		var slot_map = body_map if slot in ["tatoo_shouldl", "tatoo_shouldr"] else bone_map
		for key in source_skin.get(slot, {}):
			var source = source_skin[slot][key]
			var path = str(source.get("path", source.get("name", key)))
			var matched = folder_pattern.search(path.get_base_dir().to_lower())
			if matched == null or !imported.atlas.has(path):
				continue
			var id = matched.get_string(1)
			var group = SLOT_GROUPS[slot]
			var part_id = "character_%s_%s" % [id, group]
			var pooled = id in POOLED.get(group, [])
			if pooled:
				part_id = defaults[id][group]
			elif id in REPLACED.get(group, []):
				# A fresh export may still include the superseded named drawing.
				continue
			var copied = _retarget(source, slot_map)
			if copied.empty():
				continue
			var region = imported.atlas[path]
			var page = imported.pages.get(region.page, {})
			if page.get("texture") == null:
				continue
			var attachment_id = ATTACHMENT_PREFIX + key
			copied["path"] = ATTACHMENT_PREFIX + path
			built.atlas[copied.path] = region
			built.pages[region.page] = page
			attachments[slot][attachment_id] = copied
			_copy_character_curves(built.skeleton, donor, slot, key, attachment_id, source, slot_map)
			if !names.has(id):
				names[id] = {}
			if !definitions.has(part_id):
				definitions[part_id] = {"group": group, "display": part_id if pooled else id.capitalize(), "slots": {},
					"tags": ["beastkin"] if id == "mae" else [], "unpainted": !pooled and !(group in HAIR_CHANNELS)}
				if pooled:
					definitions[part_id]["donor"] = id
			definitions[part_id].slots[slot] = attachment_id
			names[id][group] = part_id

	if names.has("kuro") and !names.kuro.has("lips") and _install_kuro_lips(built, attachments):
		var part_id = "character_kuro_lips"
		names.kuro["lips"] = part_id
		definitions[part_id] = {"group": "lips", "display": "Kuro", "tags": [],
			"slots": {"lips": ATTACHMENT_PREFIX + "39_kuro/lips_kuro"}, "unpainted": true}
	var presets = {}
	for id in names:
		# Keep the authored head silhouette, but retain the shared eye whites.
		if !names[id].has("head") or !names[id].has("eyes"):
			continue
		definitions[names[id].head]["hides"] = ["head_skull"]
		if id == "erdyna":
			definitions[names[id].head].hides.append_array(ERDYNA_HIDDEN_SCALES)
		var selection = {"body": "body_female_beastkin" if id == "mae" else "body_female_base",
			"tails": TAILS.get(id, ""), "wings": "Wings_fairy" if id in ["lilia", "lilith"] else "",
			"animal_body": "", "race_overlay": "", "face_markings": "", "freckles": ""}
		for group in SLOT_GROUPS.values():
			if names[id].has(group) or group != "tails":
				selection[group] = names[id].get(group, "")
		for group in REPLACED:
			if id in REPLACED[group]:
				selection[group] = defaults[id][group]
		if id in ["zephyra", "cali"]:
			var other = "cali" if id == "zephyra" else "zephyra"
			if names.get(other, {}).has("face"):
				selection["face"] = names[other].face
		if id == "lilith" and names.has("lilia") and names.lilia.has("face"):
			selection["face"] = names.lilia.face
		if id == "erdyna":
			selection["race_overlay"] = "race_dragon"
			selection["tails"] = "tail_dragon"
		if selection.tails == ROUGE_TAIL and !definitions.has(ROUGE_TAIL):
			selection.tails = "tail_wolf"
		presets[id] = selection
	built["character_parts"] = definitions
	built["character_presets"] = presets


static func _install_santa(built, donor, source_skin, imported, bone_map, attachments, folder = "126_armory_set_santa/", shoulder_map = {}):
	var frozen = folder == FROZEN_FOLDER
	var ana = folder == ANA_FOLDER
	var hel = folder == HEL_FOLDER
	var hara = folder == HARA_FOLDER
	var erdyna = folder == ERDYNA_FOLDER
	var cali = folder == CALI_FOLDER
	var amelia = folder == AMELIA_FOLDER
	var aire = folder == AIRE_FOLDER
	var daisy = folder == DAISY_FOLDER
	var part_slots = {}
	var variants = {
		"equip_breasts": ["tits_size", {"flat": "tits_santa_0", "small": "tits_santa_small", "normal": "tits_santa_normal",
			"large": "tits_santa_large", "big": "tits_santa_big"}],
		"equip_pregnancy_up": ["pregnancy", {"mid": "pregnancy_mid_santa", "big": "pregnancy_big_santa"}],
		"equip_hand_left": ["hand_pose", {"1": "HandL1_santa", "2": "HandL2_santa", "3": "HandL3_santa"}],
		"equip_hand_right": ["hand_pose", {"1": "HandR1_santa", "2": "HandR2_santa", "3": "HandR3_santa"}],
		"equip_leg_left": ["body_fit", {"human": "legl_santa", "beastkin": "legl_santa_beastkin"}],
		"equip_leg_right": ["body_fit", {"human": "legr_santa", "beastkin": "legr_santa_beastkin"}],
		"equip_shin_left": ["body_fit", {"human": "shinl_santa", "beastkin": "shinl_santa_beastkin"}],
		"equip_shin_right": ["body_fit", {"human": "shinr_santa", "beastkin": "shinr_santa_beastkin"}],
	}
	if ana:
		variants["equip_pregnancy_up"] = ["pregnancy", {"mid": "pregnancy_anastasia_up_mid", "big": "pregnancy_anastasia_up_big"}]
		variants["equip_pregnancy_low"] = ["pregnancy", {"mid": "pregnancy_anastasia_low_mid", "big": "pregnancy_anastasia_low_big"}]
		for side in ["left", "right"]:
			var suffix = side.substr(0, 1)
			for limb in ["leg", "hip", "shin"]:
				var base = limb + suffix + "_anastasia"
				variants["equip_" + limb + "_" + side] = ["body_fit", {"human": base, "beastkin": base + "_beastkin"}]
	if daisy:
		variants["equip_belly"] = ["pregnancy", {"mid": "pregnansy_mid_daisy", "big": "pregnansy_big_daisy"}]
		variants["equip_breasts"] = ["tits_size", {"flat": "tits_flat_daisy", "small": "tits_small_daisy",
			"normal": "tits_normal_daisy", "large": "tits_large_daisy", "big": "tits_big_daisy"}]
		for side in ["left", "right"]:
			var suffix = side.substr(0, 1)
			variants["equip_leg_" + side] = ["body_fit", {"human": "leg" + suffix + "_daisy", "beastkin": "leg" + suffix + "_daisy_beastkin"}]
			variants["equip_shin_" + side] = ["body_fit", {"human": "shin" + suffix.to_upper() + "_daisy", "beastkin": "shin" + suffix + "_daisy_beastkin"}]
	if hel:
		variants["equip_belly"] = ["pregnancy", {"mid": "pregnancy_mid_hel", "big": "pregnancy_big_hel"}]
		variants["equip_breasts"] = ["tits_size", {"flat": "tits_small_hel", "small": "tits_small_hel",
			"normal": "tits_normal_hel", "large": "tits_large_hel", "big": "tits_big_hel"}]
		for side in ["left", "right"]:
			var cap = side.substr(0, 1).to_upper()
			for limb in ["leg", "shin"]:
				var base = limb + cap + "_hel"
				variants["equip_" + limb + "_" + side] = ["body_fit", {"human": base, "beastkin": base + "_beastkin"}]
			var gloves = {}
			for pose in ["1", "2", "3"]:
				gloves[pose] = "hand" + cap + pose + "_hel"
			variants["equip_hand_" + side] = ["hand_pose", gloves]
	if hara:
		variants["equip_belly"] = ["pregnancy", {"mid": "pregnansy_mid_hara", "big": "pregnansy_big_hara"}]
		variants["equip_breasts"] = ["tits_size", {"flat": "tits_flat_hara", "small": "tits_small_hara",
			"normal": "tits_normal_hara", "large": "tits_large_hara", "big": "tits_big_hara"}]
		for side in ["left", "right"]:
			var cap = side.substr(0, 1).to_upper()
			for limb in ["leg", "shin"]:
				var base = limb + cap + "_hara"
				variants["equip_" + limb + "_" + side] = ["body_fit", {"human": base, "beastkin": base + "_beastkin"}]
			var gloves = {}
			for pose in ["1", "2", "3"]:
				gloves[pose] = "hand" + cap + pose + "_hara"
			variants["equip_hand_" + side] = ["hand_pose", gloves]
	if erdyna:
		variants["equip_belly"] = ["pregnancy", {"mid": "pregnancy_mid_erdyna", "big": "pregnancy_big_erdyna"}]
		variants["equip_breasts"] = ["tits_size", {"flat": "tits_flat_erdyna", "small": "tits_small_erdyna",
			"normal": "tits_normal_erdyna", "large": "tits_large_erdyna", "big": "tits_big_erdyna"}]
		for side in ["left", "right"]:
			var cap = side.substr(0, 1).to_upper()
			for limb in ["leg", "shin"]:
				var base = limb + cap + "_erdyna"
				variants["equip_" + limb + "_" + side] = ["body_fit", {"human": base, "beastkin": base + "_beastkin"}]
			var gloves = {}
			for pose in ["1", "2", "3"]:
				gloves[pose] = "hand" + cap + pose + "_erdyna"
			variants["equip_hand_" + side] = ["hand_pose", gloves]
	if cali:
		variants["equip_belly"] = ["pregnancy", {"mid": "pregnancy_mid_cali", "big": "pregnancy_big_cali"}]
		variants["equip_breasts"] = ["tits_size", {"flat": "tits_flat_cali", "small": "tits_small_cali",
			"normal": "tits_cali_normal", "large": "tits_cali_large", "big": "tits_cali_big"}]
		for side in ["left", "right"]:
			var suffix = side.substr(0, 1)
			var leg = "leg" + suffix.to_upper() + "_cali"
			var hip = "hip" + suffix + "_cali_beastkin_down"
			var shin = "shin" + suffix + "_cali"
			variants["equip_leg_" + side] = ["body_fit", {"human": leg, "beastkin": leg}]
			variants["equip_hip_" + side] = ["body_fit", {"human": hip, "beastkin": hip}]
			variants["equip_shin_" + side] = ["body_fit", {"human": shin + "_down", "beastkin": shin + "_beastkin_down"}]
	if amelia:
		variants["equip_belly"] = ["pregnancy", {"mid": "pregnancy_mid_amelia", "big": "pregnancy_big_amelia"}]
		for side in ["left", "right"]:
			for limb in ["leg", "hip", "shin"]:
				var base = limb + side.substr(0, 1) + "_amelia"
				variants["equip_" + limb + "_" + side] = ["body_fit", {"human": base, "beastkin": base + "_beastkin"}]
	if aire:
		variants["equip_belly"] = ["pregnancy", {"mid": "pregnancy_mid_aire", "big": "pregnancy_big_aire"}]
		for side in ["left", "right"]:
			for limb in ["leg", "hip", "shin"]:
				var base = limb + side.substr(0, 1) + "_aire"
				var beastkin = base if limb == "hip" else base + "_beastkin"
				variants["equip_" + limb + "_" + side] = ["body_fit", {"human": base, "beastkin": beastkin}]
	for slot in source_skin:
		if !attachments.has(slot):
			continue
		var installed = {}
		for key in source_skin[slot]:
			var source = source_skin[slot][key]
			var path = source.get("path", source.get("name", key))
			if !(str(path) if ana or aire or daisy or amelia or cali or erdyna or hara or hel else str(key)).begins_with(folder):
				continue
			var region = imported.atlas.get(path, {})
			var page = imported.pages.get(region.get("page", ""), {})
			var bind_map = shoulder_map if ana and slot.begins_with("equip_shoulder_") else bone_map
			var mesh = _retarget(source, bind_map)
			if (cali or hara) and source.get("type", "region") == "region":
				mesh = source.duplicate(true)
			if mesh.empty() or page.get("texture") == null:
				continue
			var id = ATTACHMENT_PREFIX + folder + str(key).get_file() if ana or aire or daisy or amelia or cali or erdyna or hara or hel else ATTACHMENT_PREFIX + key
			mesh["path"] = ATTACHMENT_PREFIX + path
			attachments[slot][id] = mesh
			built.atlas[mesh.path] = region
			built.pages[region.page] = page
			installed[str(key).get_file()] = id
			_copy_character_curves(built.skeleton, donor, slot, key, id, source, bind_map)
		if installed.empty():
			continue
		if variants.has(slot):
			var spec = variants[slot]
			var choices = {}
			for value in spec[1]:
				var variant = spec[1][value].replace("_santa", "_frozen") if frozen else spec[1][value]
				if ana and slot in ["equip_breasts", "equip_hand_left", "equip_hand_right"]:
					variant = variant.to_lower().replace("_santa", "_anastasia")
				if amelia:
					variant = variant.replace("_santa", "_amelia")
				if aire:
					variant = variant.replace("_santa", "_aire")
				if installed.has(variant):
					choices[value] = installed[variant]
			part_slots[slot] = {"axis": spec[0], "options": choices}
		else:
			if ana:
				var defaults = {"equip_collar": "pendant_anastasia_trim", "equip_pelvis": "pelvis_anastasia", "equip_belly": "belly_anastasia"}
				if defaults.has(slot) and installed.has(defaults[slot]):
					part_slots[slot] = installed[defaults[slot]]
					continue
			for key in installed:
				if !frozen or !str(key).ends_with("_blowjob"):
					part_slots[slot] = installed[key]
					break
	return part_slots


static func _frozen_keys(donor, installed):
	var takes = {}
	for name in donor.get("animations", {}):
		var take = donor.animations[name]
		var result = {}
		var split = false
		for slot in take.get("slots", {}):
			if !str(slot).begins_with("equip_"):
				continue
			var frozen_keys = []
			var owns_slot = false
			for key in take.slots[slot].get("attachment", []):
				var id = str(key.get("name", ""))
				if id.begins_with(FROZEN_FOLDER) and installed.get(slot, {}).has(ATTACHMENT_PREFIX + id):
					frozen_keys.append({"time": key.get("time", 0.0), "name": ATTACHMENT_PREFIX + id})
					owns_slot = true
				elif !key.has("name"):
					frozen_keys.append({"time": key.get("time", 0.0), "name": ""})
			if owns_slot:
				result[slot] = frozen_keys
				split = split or str(slot).begins_with("equip_hip_") or str(slot).begins_with("equip_shin_")
		# Some takes omit their setup attachment keys but still author its deform.
		var tracks = take.get("attachments", {}).get("default", {})
		for slot in tracks:
			if !str(slot).begins_with("equip_hip_") or result.has(slot):
				continue
			for key in tracks[slot]:
				var id = ATTACHMENT_PREFIX + str(key)
				if id.begins_with(FROZEN_PATH) and installed.get(slot, {}).has(id):
					result[slot] = [{"time": 0.0, "name": id}]
					split = true
					break
		if split:
			for side in ["left", "right"]:
				result["equip_leg_" + side] = [{"time": 0.0, "name": ""}]
		if !result.empty():
			takes[name] = result
	return takes


static func load_page_texture(path):
	var texture = null
	if ResourceLoader.exists(path, "Texture"):
		texture = ResourceLoader.load(path, "Texture", true)
	# Exported games ship imported textures. In the editor a new Spine export
	# can repack regions before Godot has reimported the matching PNG.
	if !OS.has_feature("editor"):
		return texture
	var file = File.new()
	if texture is StreamTexture and file.get_modified_time(path) <= file.get_modified_time(texture.load_path):
		return texture
	if file.open(path, File.READ) != OK:
		return texture
	var data = file.get_buffer(file.get_len())
	file.close()
	var pixels = Image.new()
	if pixels.load_png_from_buffer(data) == OK:
		texture = ImageTexture.new()
		texture.create_from_image(pixels, Texture.FLAG_FILTER)
	return texture


static func _install_kuro_lips(built, attachments):
	# The export omitted the mesh and atlas entry but the original texture
	# survives. The Heleviel mesh shares the same canvas and fully covers the
	# original Kuro lip pixels; reuse its weights, not its art.
	var lips = attachments.get("lips", {})
	var mesh = lips.get(ATTACHMENT_PREFIX + "36_heleviel/lips_hel", {}).duplicate(true)
	if mesh.empty():
		return false
	var texture = load_page_texture(KURO_LIPS_TEXTURE)
	if texture == null or texture.get_size() != Vector2(872, 1514):
		return false
	var id = ATTACHMENT_PREFIX + "39_kuro/lips_kuro"
	var size = texture.get_size()
	mesh["path"] = id
	lips[id] = mesh
	built.pages[KURO_LIPS_TEXTURE] = {"texture": texture, "size": size}
	built.atlas[id] = {"page": KURO_LIPS_TEXTURE, "bounds": Rect2(Vector2.ZERO, size),
		"offset": Vector2.ZERO, "source_size": size, "rotate": false}
	return true


static func _retarget(mesh, bone_map):
	var result = mesh.duplicate(true)
	var vertices = result.get("vertices", [])
	if str(result.get("type", "")) != "mesh" or vertices.empty():
		return {}
	if vertices.size() == result.get("uvs", []).size():
		return result
	var i = 0
	while i < vertices.size():
		var count = int(vertices[i])
		i += 1
		if count < 1 or i + count * 4 > vertices.size():
			return {}
		for _j in range(count):
			var bind = bone_map.get(int(vertices[i]), [])
			if bind.empty():
				return {}
			vertices[i] = bind[0]
			var point = bind[1].xform(Vector2(vertices[i + 1], vertices[i + 2]))
			vertices[i + 1] = point.x
			vertices[i + 2] = point.y
			i += 4
	return result


static func _copy_character_curves(skeleton, donor, slot, key, attachment_id, source, bone_map):
	var frames_by_take = donor.get("animations", {})
	var normal_takes = skeleton.get("animations", {})
	for take_name in frames_by_take:
		if !normal_takes.has(take_name):
			continue
		var curve = frames_by_take[take_name].get("attachments", {}).get("default", {}).get(slot, {}).get(key, {})
		if curve.empty():
			continue
		var v = source.vertices
		var bases = []
		if v.size() != source.uvs.size():
			var i = 0
			while i < v.size():
				var influences = int(v[i])
				i += 1
				for _j in range(influences):
					var bind = bone_map.get(int(v[i]), [])
					if bind.empty():
						return
					bases.append(bind[1])
					i += 4
		if (slot in ["torso", "face", "ears"] or attachment_id.begins_with(ANA_PATH) or attachment_id.begins_with(AIRE_PATH) or attachment_id.begins_with(DAISY_PATH) or attachment_id.begins_with(AMELIA_PATH) or attachment_id.begins_with(CALI_PATH) or attachment_id.begins_with(ERDYNA_PATH) or attachment_id.begins_with(HARA_PATH) or attachment_id.begins_with(HEL_PATH)) and !bases.empty() and curve.has("deform"):
			curve = curve.duplicate(true)
			for frame in curve.deform:
				var values = frame.get("vertices", [])
				var first = int(frame.get("offset", 0))
				if values.empty():
					continue
				if first < 0 or first + values.size() > bases.size() * 2:
					return
				# The export stores these offsets per influence. Rebase the
				# vector only; translation was already applied to the mesh.
				var offset = first - first % 2
				var stop = first + values.size()
				var converted = []
				for channel in range(offset, stop + stop % 2, 2):
					var x = float(values[channel - first]) if channel >= first else 0.0
					var y = float(values[channel + 1 - first]) if channel + 1 >= first and channel + 1 < stop else 0.0
					var delta = bases[int(channel / 2)].basis_xform(Vector2(x, y))
					converted.append(delta.x)
					converted.append(delta.y)
				frame["offset"] = offset
				frame["vertices"] = converted
		else:
			for basis in bases:
				if !basis.x.is_equal_approx(Vector2.RIGHT) or !basis.y.is_equal_approx(Vector2.DOWN):
					return
		var take = normal_takes[take_name]
		if !take.has("attachments"):
			take["attachments"] = {}
		if !take.attachments.has("default"):
			take.attachments["default"] = {}
		var skin_tracks = take.attachments["default"]
		if !skin_tracks.has(slot):
			skin_tracks[slot] = {}
		skin_tracks[slot][attachment_id] = curve


