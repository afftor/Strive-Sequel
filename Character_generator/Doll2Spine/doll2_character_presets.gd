extends Reference

const ATTACHMENT_PREFIX = "characters/"
const KURO_LIPS_TEXTURE = "res://Character_generator/Doll2Spine/lips_kuro.png"
const SKIN_SLOTS = ["head", "face", "ears", "lips"]
const AUTHORED_EARS = [
	"character_kuro_ears", "character_cali_ears", "character_zephyra_ears",
	"character_mae_ears", "character_rouge_ears", "character_amelia_ears", "character_daisy_ears",
]
const ERDYNA_HIDDEN_SCALES = ["race_shoulder_left", "race_shoulder_right", "race_pelvis"]
# Skin picker value captured from the open Aire preview.
const SAVED_SKIN = {"aire": Color(173.0 / 255.0, 96.0 / 255.0, 73.0 / 255.0)}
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
	"mae": "tail_tanuk", "amelia": "tail_cat", "cali": "tail_wolf",
	"kuro": "tail_wolf", "zephyra": "tail_wolf", "rouge": ROUGE_TAIL,
}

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
		"height": height if height in MODIFIERS.HEIGHT_ORDER else MODIFIERS.HEIGHT_DEFAULT,
		"proportions": sizes,
		"axes": {
			"tits_size": "small" if id == "cali" else TITS.get(stats.get("tits_size", ""), "normal"),
			"pregnancy": PREGNANCY.get(stats.get("pregnancy_status", ""), "none"),
			"many_tits": ["none", "4", "6"][int(clamp(int(stats.get("multiple_tits", 0)), 0, 2))],
		},
	}


# Use the character folder as the authoritative spelling of the suffix: the
# export also contains short variants like _hel and old typos _lila/_zwphyra.
static func install(built, donor, imported, bone_map):
	var attachments = built.skin_map["default"].attachments
	var source_skin = {}
	for skin in donor.get("skins", []):
		if skin.name == "default":
			source_skin = skin.get("attachments", {})
			break
	for slot in donor.get("slots", []):
		if EXTRA_LAYERS.has(slot.name) and source_skin.has(slot.name) and !attachments.has(slot.name):
			built.slot_data.append({"name": slot.name, "bone": slot.bone})
			attachments[slot.name] = {}
	_install_updated_torsos(built, donor, source_skin, imported, bone_map, attachments)
	var folder_pattern = RegEx.new()
	folder_pattern.compile("^[3-9][0-9]_([a-z0-9]+)$")
	var names = {}
	var definitions = {}
	for slot in SLOT_GROUPS:
		if !attachments.has(slot):
			continue
		for key in source_skin.get(slot, {}):
			var source = source_skin[slot][key]
			var path = str(source.get("path", source.get("name", key)))
			var matched = folder_pattern.search(path.get_base_dir().to_lower())
			if matched == null or !imported.atlas.has(path):
				continue
			var id = matched.get_string(1)
			var copied = _retarget(source, bone_map)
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
			_copy_character_curves(built.skeleton, donor, slot, key, attachment_id, source, bone_map)
			if !names.has(id):
				names[id] = {}
			var group = SLOT_GROUPS[slot]
			var part_id = "character_%s_%s" % [id, group]
			if !definitions.has(part_id):
				definitions[part_id] = {"group": group, "display": id.capitalize(), "slots": {},
					"tags": ["beastkin"] if id == "mae" else [], "unpainted": true}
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
			"tails": TAILS.get(id, ""), "wings": "wings_fairy" if id in ["lilia", "lilith"] else "",
			"animal_body": "", "race_overlay": "", "face_markings": "", "freckles": ""}
		for group in SLOT_GROUPS.values():
			if names[id].has(group) or group != "tails":
				selection[group] = names[id].get(group, "")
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


static func _install_updated_torsos(built, donor, source_skin, imported, bone_map, attachments):
	var models = attachments.get("torso", {})
	for key in ["torso", "beastkin_torso", "torso__body_female_base"]:
		var source_key = "torso" if key == "torso__body_female_base" else key
		var original = source_skin.get("torso", {}).get(source_key, {})
		var path = original.get("path", original.get("name", source_key))
		if !models.has(key) or !imported.atlas.has(path):
			continue
		var mesh = _retarget(original, bone_map)
		var region = imported.atlas[path]
		if mesh.empty() or imported.pages.get(region.page, {}).get("texture") == null:
			continue
		mesh["path"] = ATTACHMENT_PREFIX + path
		models[key] = mesh
		built.atlas[mesh.path] = region
		built.pages[region.page] = imported.pages[region.page]
		# The old deform keys index a different vertex layout.
		for take in built.skeleton.animations.values():
			take.get("attachments", {}).get("default", {}).get("torso", {}).erase(key)
			take.get("deform", {}).get("default", {}).get("torso", {}).erase(key)
		_copy_character_curves(built.skeleton, donor, "torso", source_key, key, original, bone_map)


static func _install_kuro_lips(built, attachments):
	# The export omitted the mesh and atlas entry but the original texture
	# survives. The Heleviel mesh shares the same canvas and fully covers the
	# original Kuro lip pixels; reuse its weights, not its art.
	var lips = attachments.get("lips", {})
	var mesh = lips.get(ATTACHMENT_PREFIX + "36_heleviel/lips_hel", {}).duplicate(true)
	if mesh.empty():
		return false
	var texture = null
	if ResourceLoader.exists(KURO_LIPS_TEXTURE, "Texture"):
		texture = ResourceLoader.load(KURO_LIPS_TEXTURE, "Texture", true)
	else:
		var pixels = Image.new()
		if pixels.load(KURO_LIPS_TEXTURE) == OK:
			texture = ImageTexture.new()
			texture.create_from_image(pixels, Texture.FLAG_FILTER)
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
		# This export only moves setup positions, not the axes of its bones.
		# Position rebasing changes mesh vertices, but not additive deform keys.
		# Do not reuse those keys if a later rig actually changes a bind basis.
		var v = source.vertices
		var i = 0
		if v.size() != source.uvs.size():
			while i < v.size():
				var influences = int(v[i])
				i += 1
				for _j in range(influences):
					var basis = bone_map[int(v[i])][1]
					if !basis.x.is_equal_approx(Vector2.RIGHT) or !basis.y.is_equal_approx(Vector2.DOWN):
						return
					i += 4
		var take = normal_takes[take_name]
		if !take.has("attachments"):
			take["attachments"] = {}
		if !take.attachments.has("default"):
			take.attachments["default"] = {}
		var skin_tracks = take.attachments["default"]
		if !skin_tracks.has(slot):
			skin_tracks[slot] = {}
		skin_tracks[slot][attachment_id] = curve


