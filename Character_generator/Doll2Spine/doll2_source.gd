extends Reference

# The half of a doll that is the same for every doll wearing the same rig: the
# parsed Spine export, its skins, its atlas regions and how long each animation
# runs.
#
# Reading it costs 3.1 MB of JSON (2.1 for the male rig) and about a tenth of a
# second, and it used to be paid once per doll on screen.  Eight scenes embed
# `Doll2View` and two more build one in code - the portrait booth and the option
# pictures - and none of those screens are ever freed, so the game ended up
# holding ten private copies of identical numbers, ~24 MB apiece.
#
# What is deliberately *not* here is everything a doll does with that data: the
# solved bones, the composed selections, the meshes, their materials, the colours
# and the pose.  Those differ from screen to screen - one shows a bust, another a
# naked body, a third a head for a portrait - and stay on the instance, which is
# what makes sharing the rest safe.  Nothing in here is written to after it is
# built: `_resolve_attachment` duplicates an attachment before it annotates it,
# `_draw_ordered_slots` builds its own array, and the pose is solved into `bones`,
# which the instance owns.
#
# A `const` dictionary is the GDScript 3 way of writing a static: it belongs to
# the script rather than to any instance, and it lives as long as the script is
# loaded - the whole session.

const DOLLS = preload("res://Character_generator/Doll2Spine/doll2_dolls.gd")
const CHARACTERS = preload("res://Character_generator/Doll2Spine/doll2_character_presets.gd")
const CHARACTER_EXPORT = {"json": DOLLS.BASE + "Doll_characters.json",
	"atlas": DOLLS.BASE + "Doll_characters.atlas", "pages": {}, "load_pages": true}
const CHARACTER_FILES = [DOLLS.BASE + "Doll_characters.png", DOLLS.BASE + "Doll_characters_2.png"]

const PLAYBOY_COLLAR = "collar_playboy"
const COLLAR_SLOT = "equip_collar"
const FRECKLES_REGION = "11_freckles/f2"

const LOADED = {}
const LOADED_SIGNATURES = {}
const FEMALE_CHARACTERS = "female_characters"
# Survives forget(): an explicit rebuild must read the pages from disk too.
const READ_ATLASES = {}


# Everything the rig brings with it, parsed on first ask and handed out after
# that.  An export that cannot be read gives an empty dictionary rather than a
# half-built one, and is not remembered, so a fixed file is picked up on the
# next try.
static func of(doll_id, include_characters = false):
	var key = str(doll_id)
	var with_characters = key == "female" and include_characters
	var cache_key = FEMALE_CHARACTERS if with_characters else key
	var source = DOLLS.doll(key)
	var signature = _source_signature(source)
	if with_characters or key == "male":
		signature = [signature, _source_signature(CHARACTER_EXPORT, CHARACTER_FILES)].hash()
	if key == "male":
		signature = [signature, _source_signature(DOLLS.doll("female"))].hash()
	if LOADED.has(cache_key) and LOADED_SIGNATURES.get(cache_key, -1) == signature:
		return LOADED[cache_key]
	# Spine exports are replaced while the editor stays open. Drop the parsed
	# source when any JSON, atlas or page changed, otherwise a reloaded preview
	# keeps displaying the old imported texture for the rest of the session.
	LOADED.erase(cache_key)
	LOADED_SIGNATURES.erase(cache_key)
	if source == null or source.empty():
		push_error("Doll2 source: `%s` is not a doll this project ships" % key)
		return {}
	var skeleton = _read_skeleton(source)
	if skeleton.empty():
		return {}
	var built = {
		"skeleton": skeleton,
		"slot_data": skeleton.get("slots", []),
		"skin_map": {},
		"atlas": {},
		"pages": {},
		"animation_durations": {},
	}
	for skin in skeleton.get("skins", []):
		built.skin_map[skin.get("name", "")] = skin
	_read_atlas(source, built)
	if with_characters:
		_add_character_export(built)
	elif key == "male":
		_share_female_accessories(built)
	for animation_name in skeleton.get("animations", {}).keys():
		built.animation_durations[animation_name] = _animation_duration(skeleton, animation_name)
	LOADED[cache_key] = built
	LOADED_SIGNATURES[cache_key] = signature
	return built


static func _add_character_export(built):
	var file = File.new()
	if !file.file_exists(CHARACTER_EXPORT.json) or !file.file_exists(CHARACTER_EXPORT.atlas):
		return
	var donor = _read_skeleton(CHARACTER_EXPORT)
	if donor.empty() or !built.skin_map.has("default"):
		return
	var imported = {"atlas": {}, "pages": {}}
	_read_atlas(CHARACTER_EXPORT, imported)
	var target = {}
	var indices = {}
	var definitions = {}
	var source_pose = {}
	var target_pose = {}
	var map = {}
	for index in range(built.skeleton.bones.size()):
		var bone = built.skeleton.bones[index]
		target[bone.name] = bone
		indices[bone.name] = index
	var donor_bones = donor.get("bones", [])
	for bone in donor_bones:
		definitions[bone.name] = bone
	# The character export can have a different canvas origin. Bind its
	# shoulder tattoos at the base rig's origin so they follow the arms.
	# Other character art was fitted with its original placement.
	var body_pose = {}
	var body_map = {}
	if definitions.has("root") and target.has("root"):
		var body_root = _setup_transform("root", definitions, source_pose)
		body_root.origin = _setup_transform("root", target, target_pose).origin
		body_pose["root"] = body_root
	for index in range(donor_bones.size()):
		var name = donor_bones[index].name
		if !indices.has(name) and name in CHARACTERS.ROUGE_BONES:
			var added = donor_bones[index].duplicate(true)
			if indices.has(added.get("parent", "")):
				indices[name] = built.skeleton.bones.size()
				target[name] = added
				built.skeleton.bones.append(added)
				for take in built.skeleton.animations:
					var tracks = donor.get("animations", {}).get(take, {}).get("bones", {})
					if tracks.has(name):
						var animation = built.skeleton.animations[take]
						if !animation.has("bones"):
							animation["bones"] = {}
						animation.bones[name] = tracks[name]
		# Amelia's setup helpers are identity transforms on the existing leg chain.
		# Resolve them to their parent without adding bones to the game rig.
		if !indices.has(name) and name.begins_with("amelia_") and "_bind_" in name:
			var parent = str(donor_bones[index].get("parent", ""))
			if indices.has(parent):
				indices[name] = indices[parent]
				target[name] = target[parent]
				target_pose[name] = _setup_transform(parent, target, target_pose)
		if !indices.has(name):
			continue
		var source_bind = _setup_transform(name, definitions, source_pose)
		var target_bind = _setup_transform(name, target, target_pose)
		var remap = Transform2D.IDENTITY if source_bind == target_bind else target_bind.affine_inverse() * source_bind
		map[index] = [indices[name], remap]
		var body_bind = _setup_transform(name, definitions, body_pose)
		var body_remap = Transform2D.IDENTITY if body_bind == target_bind else target_bind.affine_inverse() * body_bind
		body_map[index] = [indices[name], body_remap]
	CHARACTERS.install(built, donor, imported, map, body_map)
	_sync_character_slot_timelines(built.skeleton, donor)


static func _sync_character_slot_timelines(target, donor):
	var authored_slots = []
	var ass_setup = ""
	for slot in donor.get("slots", []):
		authored_slots.append(slot.name)
		if slot.name == "ass":
			ass_setup = str(slot.get("attachment", ""))
	# Cali uses the character export's layer positions even in poses where
	# the base doll keeps its own draw order. Do not copy attachment keys.
	target["cali_order_slots"] = authored_slots
	for name in donor.get("animations", {}):
		if target.animations.has(name) and donor.animations[name].has("drawOrder"):
			target.animations[name]["cali_order"] = donor.animations[name].drawOrder
	var updated_orders = ["anal_missionary", "double_pen", "sex_fingers", "sex_fingers_anal", "sex_missionary", "test_combo"]
	for name in updated_orders + ["blowjob", "deepthroat"]:
		if !target.animations.has(name) or !donor.get("animations", {}).has(name):
			continue
		var source = donor.animations[name]
		var take = target.animations[name]
		if name in updated_orders or name == "deepthroat":
			take["drawOrder"] = source.get("drawOrder", []).duplicate(true)
			take["draw_order_source_slots"] = authored_slots
		var keys = source.get("slots", {}).get("ass", {}).get("attachment", [])
		if keys.empty() and !ass_setup.empty():
			# No keyed attachment: Spine uses the setup attachment. The
			# engine keeps it gated to the poses that render this layer.
			keys = [{"name": ass_setup}]
		if !take.has("slots"):
			take["slots"] = {}
		if !take.slots.has("ass"):
			take.slots["ass"] = {}
		take.slots.ass["attachment"] = keys.duplicate(true)


static func _share_female_accessories(built):
	var donor = of("female", true)
	if donor.empty():
		return
	_share_pooled_parts(donor, built)
	# An older male export may carry stale bounds for the shared PNG. Keep
	# the head-weighted male mesh, but read the region from the owning atlas.
	if str(built.atlas.get(FRECKLES_REGION, {}).get("page", "")).begins_with("Doll2_spine4.2_female"):
		_share_region(donor, built, FRECKLES_REGION)

	var collars = built.skin_map.get("default", {}).get("attachments", {}).get(COLLAR_SLOT, {})
	if collars.empty() or collars.has(PLAYBOY_COLLAR):
		return
	var target_bones = built.skeleton.get("bones", [])
	var neck_index = -1
	for index in range(target_bones.size()):
		if target_bones[index].get("name", "") == "neck":
			neck_index = index
			break
	if neck_index == -1:
		return
	var bow = donor.skin_map.get("default", {}).get("attachments", {}).get(COLLAR_SLOT, {}).get(PLAYBOY_COLLAR, {})
	if bow.get("type", "") != "mesh":
		return
	var rebound = _bind_bow_to_neck(donor.skeleton.get("bones", []), bow, neck_index)
	if !rebound.empty() and _share_region(donor, built, str(bow.get("path", PLAYBOY_COLLAR))):
		collars[PLAYBOY_COLLAR] = rebound


static func _share_pooled_parts(donor, built):
	# The rigs have different origins. Keep the local weights on each
	# corresponding bone, so the part follows the receiving skeleton.
	var indices = {}
	for i in range(built.skeleton.bones.size()):
		indices[built.skeleton.bones[i].name] = i
	var bone_map = {}
	for i in range(donor.skeleton.bones.size()):
		var name = donor.skeleton.bones[i].name
		if indices.has(name):
			bone_map[i] = [indices[name], Transform2D.IDENTITY]
	var target = built.skin_map["default"].attachments
	var parts = donor.get("character_parts", {})
	built["character_parts"] = {}
	for id in parts:
		var part = parts[id]
		var slot = "ears" if part.group == "ears" else "tails"
		if id in [CHARACTERS.SANTA_OUTFIT, CHARACTERS.FROZEN_OUTFIT]:
			# Only the hats fit both rigs. Keep the male suit and its dye zones.
			slot = "equip_head"
			var suit = DOLLS.doll("male").catalogue.PARTS.outfit_waiter.duplicate(true)
			suit.display = part.display
			var cloth = Color("be202a") if id == CHARACTERS.SANTA_OUTFIT else Color("4988cc")
			suit["zone_defaults"] = [cloth, Color("d4d6dc")]
			built.character_parts[id] = suit
		elif !part.has("donor"):
			continue
		if !target.has(slot) or !part.slots.has(slot):
			continue
		var key = part.slots[slot]
		var mesh = donor.skin_map["default"].attachments[slot][key]
		var rebound = CHARACTERS._retarget(mesh, bone_map)
		if !rebound.empty() and _share_region(donor, built, mesh.path):
			target[slot][key] = rebound
			if slot == "equip_head":
				built.character_parts[id].slots[slot] = key
				built.character_parts[id]["unpainted_slots"] = [slot]
			else:
				built.character_parts[id] = part


static func _share_region(donor, built, path):
	if !donor.atlas.has(path):
		return false
	var region = donor.atlas[path]
	var page = donor.pages.get(region.page, {})
	if page.get("texture") == null:
		return false
	built.atlas[path] = region
	built.pages[region.page] = page
	return true


static func _bind_bow_to_neck(donor_bones, bow, neck_index):
	# The rigs share the neck's setup frame, not the collarbone layout.
	# Bake the shape in that frame rather than copying female weight indices.
	var definitions = {}
	for definition in donor_bones:
		definitions[definition.name] = definition
	if !definitions.has("neck"):
		return {}
	var transforms = {}
	var neck_inverse = _setup_transform("neck", definitions, transforms).affine_inverse()
	var original = bow.get("vertices", [])
	var uv_count = bow.get("uvs", []).size()
	if uv_count == 0 or original.size() <= uv_count:
		return {}
	var vertices = []
	var cursor = 0
	while cursor < original.size():
		var influences = int(original[cursor])
		cursor += 1
		if influences <= 0 or cursor + influences * 4 > original.size():
			return {}
		var point = Vector2.ZERO
		for _index in range(influences):
			var bone_index = int(original[cursor])
			if bone_index < 0 or bone_index >= donor_bones.size():
				return {}
			var transform = _setup_transform(donor_bones[bone_index].name, definitions, transforms)
			var local = Vector2(original[cursor + 1], original[cursor + 2])
			point += transform.xform(local) * float(original[cursor + 3])
			cursor += 4
		point = neck_inverse.xform(point)
		vertices.append_array([1, neck_index, point.x, point.y, 1.0])
	if vertices.size() != (uv_count / 2) * 5:
		return {}
	var attachment = bow.duplicate()
	attachment["vertices"] = vertices
	return attachment


static func _setup_transform(name, definitions, transforms):
	if !transforms.has(name):
		var bone = definitions[name]
		var rotation = float(bone.get("rotation", 0.0))
		var x_axis = Vector2.RIGHT.rotated(deg2rad(rotation + float(bone.get("shearX", 0.0)))) * float(bone.get("scaleX", 1.0))
		var y_axis = Vector2.DOWN.rotated(deg2rad(rotation + float(bone.get("shearY", 0.0)))) * float(bone.get("scaleY", 1.0))
		var transform = Transform2D(x_axis, y_axis, Vector2(bone.get("x", 0.0), bone.get("y", 0.0)))
		var parent = str(bone.get("parent", ""))
		if !parent.empty():
			transform = _setup_transform(parent, definitions, transforms) * transform
		transforms[name] = transform
	return transforms[name]


# Whether a rig has been read already - the preview panel says so out loud when
# it reloads, and a test can tell a cache hit from a cache miss.
static func is_loaded(doll_id, include_characters = false):
	return LOADED.has(FEMALE_CHARACTERS if doll_id == "female" and include_characters else str(doll_id))


# Drop what is held. Only a tool that rewrites an export needs this; a game
# session never does.
static func forget():
	LOADED.clear()
	LOADED_SIGNATURES.clear()


static func _source_signature(source, extra_paths = []):
	if source == null or source.empty():
		return -1
	var paths = [str(source.get("json", "")), str(source.get("atlas", ""))]
	paths.append_array(extra_paths)
	for texture in source.get("pages", {}).values():
		if texture is Resource and !texture.resource_path.empty():
			paths.append(texture.resource_path)
	var stamps = []
	var file = File.new()
	for path in paths:
		stamps.append([path, file.get_modified_time(path)])
	return stamps.hash()


static func _read_skeleton(source):
	var file = File.new()
	if file.open(source.json, File.READ) != OK:
		push_error("Doll2 source: Spine JSON was not found")
		return {}
	var parsed = JSON.parse(file.get_as_text())
	file.close()
	if parsed.error != OK:
		push_error("Doll2 source: cannot parse Spine JSON: " + parsed.error_string)
		return {}
	return parsed.result


# The atlas is a flat text file: a page, then its regions, each with bounds,
# offsets and whether it was packed rotated.
static func _read_atlas(source, built):
	var file = File.new()
	if file.open(source.atlas, File.READ) != OK:
		push_error("Doll2 source: Spine atlas was not found")
		return
	var pages = built.pages
	var atlas = built.atlas
	# The first read in a game can use the pages already held by DOLLS. Keep
	# the editor, late file replacements and subsequent reads on the reload path.
	var refresh = Engine.editor_hint or READ_ATLASES.has(source.atlas)
	READ_ATLASES[source.atlas] = true
	var started = OS.get_unix_time() - int(OS.get_ticks_msec() / 1000.0) - 1
	var current_page = ""
	var current_region = ""
	for raw_line in file.get_as_text().split("\n"):
		var line = raw_line.strip_edges()
		if line.empty():
			current_region = ""
			continue
		if line.find(":") == -1:
			if line.ends_with(".png"):
				current_page = line
				var texture = source.pages.get(current_page)
				if texture == null and source.get("load_pages", false):
					var page_path = source.atlas.get_base_dir().plus_file(current_page.get_file())
					# The external Spine export may be newer than Godot's .stex.
					# Use the PNG beside the atlas so their packing always agrees.
					if !OS.has_feature("standalone") and File.new().file_exists(page_path):
						var pixels = Image.new()
						if pixels.load(page_path) == OK:
							texture = ImageTexture.new()
							texture.create_from_image(pixels, Texture.FLAG_FILTER)
					if texture == null and ResourceLoader.exists(page_path, "Texture"):
						texture = ResourceLoader.load(page_path, "Texture", true)
				elif texture is Resource and !texture.resource_path.empty():
					if refresh or file.get_modified_time(texture.resource_path) >= started:
						texture = ResourceLoader.load(texture.resource_path, "Texture", true)
				pages[current_page] = {"texture": texture, "size": Vector2.ZERO}
			else:
				current_region = line
				atlas[current_region] = {"page": current_page, "bounds": Rect2(), "offset": Vector2.ZERO, "source_size": Vector2.ZERO, "rotate": false}
			continue
		var split = line.split(":", false, 1)
		if split.size() != 2:
			continue
		var key = split[0].strip_edges()
		var value = split[1].strip_edges()
		if current_region.empty():
			if key == "size" and pages.has(current_page):
				var page_data = pages[current_page]
				page_data["size"] = _atlas_vector(value)
				pages[current_page] = page_data
		elif atlas.has(current_region):
			if key == "bounds":
				var values = _atlas_floats(value)
				if values.size() == 4:
					var bounds_data = atlas[current_region]
					bounds_data["bounds"] = Rect2(values[0], values[1], values[2], values[3])
					atlas[current_region] = bounds_data
			elif key == "offsets":
				var offset_values = _atlas_floats(value)
				if offset_values.size() == 4:
					var offset_data = atlas[current_region]
					offset_data["offset"] = Vector2(offset_values[0], offset_values[1])
					offset_data["source_size"] = Vector2(offset_values[2], offset_values[3])
					atlas[current_region] = offset_data
			elif key == "rotate":
				var rotation_data = atlas[current_region]
				rotation_data["rotate"] = value == "90" or value == "true"
				atlas[current_region] = rotation_data
	file.close()


static func _atlas_floats(value):
	var result = []
	for part in value.split(","):
		result.append(float(part.strip_edges()))
	return result


static func _atlas_vector(value):
	var values = _atlas_floats(value)
	return Vector2(values[0], values[1]) if values.size() == 2 else Vector2.ZERO


# How long an animation runs: the last keyframe on any timeline it carries.
# Some short facial animations (notably `say`) only animate slot colours, so
# ignoring slot timelines leaves them permanently stuck on their first frame.
static func _animation_duration(skeleton, animation_name):
	var duration = 0.0
	var animation = skeleton.get("animations", {}).get(animation_name, {})
	for bone_channels in animation.get("bones", {}).values():
		for frames in bone_channels.values():
			for frame in frames:
				duration = max(duration, float(frame.get("time", 0.0)))
	for slot_channels in animation.get("slots", {}).values():
		for frames in slot_channels.values():
			for frame in frames:
				duration = max(duration, float(frame.get("time", 0.0)))
	for skin_timelines in animation.get("attachments", {}).values():
		for slot_timelines in skin_timelines.values():
			for attachment_timelines in slot_timelines.values():
				for frames in attachment_timelines.values():
					for frame in frames:
						duration = max(duration, float(frame.get("time", 0.0)))
	for frame in animation.get("drawOrder", []):
		duration = max(duration, float(frame.get("time", 0.0)))
	for frame in animation.get("events", []):
		duration = max(duration, float(frame.get("time", 0.0)))
	return duration
