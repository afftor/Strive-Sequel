extends Reference

# Stable read API over the generated Doll 2 catalogue.
#
# Everything that renders or edits the doll talks to this file, never to
# doll2_catalogue_gen.gd directly: the generated file's shape may change with the
# next export, these functions may not.
#
# A selection is {group id: part id} plus {axis id: value}.  `compose` turns that
# into {slot name: attachment name}, which is all a renderer needs.

const DOLLS = preload("res://Character_generator/Doll2Spine/doll2_dolls.gd")
const MODS = preload("res://Character_generator/Doll2Spine/doll2_mods.gd")
const SOURCE = preload("res://Character_generator/Doll2Spine/doll2_source.gd")

# Which doll every call below reads.  There is one generated catalogue per
# skeleton and they are not interchangeable, so switching doll drops the merged
# view and rebuilds it from the new one.
const _ACTIVE = {"id": DOLLS.DEFAULT_DOLL}


static func use(doll_id):
	if !DOLLS.DOLLS.has(doll_id) or _ACTIVE.id == doll_id:
		return
	_ACTIVE.id = doll_id
	_MERGED.ready = false


static func doll_order():
	return DOLLS.ORDER


static func doll_label(doll_id):
	return str(DOLLS.doll(doll_id).label)


# The generated catalogue of the active doll.
static func _gen():
	return DOLLS.DOLLS[_ACTIVE.id].catalogue

# Modder-added parts are merged in on first use, so every reader below sees them
# without knowing they exist.  GDScript 3.5 has no static variables; a const
# container is the usual stand-in, because `const` freezes the reference rather
# than the contents.
const _MERGED = {"ready": false, "parts": {}, "group_parts": {}, "textures": {},
	"problems": [], "sources": [], "character_presets": {}}


static func _merge():
	if _MERGED.ready:
		return
	_MERGED.ready = true
	_MERGED.parts = _gen().PARTS.duplicate()
	_MERGED.group_parts = {}
	for group_id in _gen().GROUPS.keys():
		_MERGED.group_parts[group_id] = _gen().GROUPS[group_id].parts.duplicate()
	_MERGED.character_presets = {}
	_add_shared_collar()
	if _ACTIVE.id == "male":
		_register_character_parts(SOURCE.of("male"))

	var collected = MODS.collect()
	_MERGED.problems = collected.problems
	_MERGED.sources = collected.sources
	if collected.parts.empty():
		return
	var resolved = MODS.resolve(_MERGED.parts, collected.parts)
	_MERGED.problems += resolved.problems
	MODS.validate(resolved.parts, resolved.textures, _gen().SLOT_ORDER, _MERGED.problems, _gen().GROUP_ORDER, _MERGED.parts.keys())
	_MERGED.textures = resolved.textures

	var ids = resolved.parts.keys()
	ids.sort()
	for part_id in ids:
		var part = resolved.parts[part_id]
		var group_id = str(part.get("group", ""))
		if !_MERGED.group_parts.has(group_id):
			_MERGED.problems.append("`%s`: group `%s` does not exist" % [part_id, group_id])
			continue
		var replaced = _MERGED.parts.has(part_id)
		_MERGED.parts[part_id] = part
		if !replaced:
			_MERGED.group_parts[group_id].append(part_id)
	for group_id in _MERGED.group_parts.keys():
		_MERGED.group_parts[group_id].sort()
	for problem in _MERGED.problems:
		push_warning("Doll2 mods: " + problem)


static func _add_shared_collar():
	var part_id = SOURCE.PLAYBOY_COLLAR
	if _ACTIVE.id != "male" or _MERGED.parts.has(part_id) or !_MERGED.group_parts.has("collar"):
		return
	var attachments = SOURCE.of("male").get("skin_map", {}).get("default", {}).get("attachments", {})
	var part = DOLLS.doll("female").catalogue.PARTS.get(part_id, {})
	if !part.empty() and attachments.get(SOURCE.COLLAR_SLOT, {}).has(part_id):
		_MERGED.parts[part_id] = part
		_MERGED.group_parts["collar"].append(part_id)
		_MERGED.group_parts["collar"].sort()


# Re-reads mod definitions, so a mod can be edited and picked up without
# restarting.  Also the way to reload after switching doll by hand.
static func reload_mods():
	_MERGED.ready = false
	_merge()


static func mod_problems():
	_merge()
	return _MERGED.problems


static func mod_sources():
	_merge()
	return _MERGED.sources


static func source():
	return _gen().SOURCE


static func slot_order():
	return _gen().SLOT_ORDER


# Slot order with the catalogue's draw-order corrections applied.  Renderers walk
# this, not SLOT_ORDER, or tattoos end up painted over the armour.
static func draw_order():
	return _gen().DRAW_ORDER


# The draw order corrections as `{"slot": x, "before": y}` or
# `{"slot": x, "after": y}` rules.  A renderer needs these when an animation
# reorders the slots itself: the baked DRAW_ORDER no longer applies, but the
# rule behind it still does.
static func draw_order_fixes():
	return _gen().DRAW_ORDER_FIXES


static func group_order():
	return _gen().GROUP_ORDER


static func group(group_id):
	return _gen().GROUPS.get(group_id, {})


static func parts(group_id):
	_merge()
	if group_id in ["ears", "tails", "outfit"] and _ACTIVE.id == "female":
		character_presets()
	return _MERGED.group_parts.get(group_id, [])


static func part(part_id):
	_merge()
	if !_MERGED.parts.has(part_id) and (str(part_id).begins_with("character_") or str(part_id).begins_with("ears_")
			or str(part_id).begins_with("tail_") or part_id in [SOURCE.CHARACTERS.SANTA_OUTFIT, SOURCE.CHARACTERS.FROZEN_OUTFIT, SOURCE.CHARACTERS.ANA_OUTFIT, SOURCE.CHARACTERS.AIRE_OUTFIT, SOURCE.CHARACTERS.DAISY_OUTFIT, SOURCE.CHARACTERS.AMELIA_OUTFIT, SOURCE.CHARACTERS.CALI_OUTFIT, SOURCE.CHARACTERS.ERDYNA_OUTFIT, SOURCE.CHARACTERS.HARA_OUTFIT, SOURCE.CHARACTERS.HEL_OUTFIT, SOURCE.CHARACTERS.ROUGE_TAIL]):
		character_presets()
	return _MERGED.parts.get(part_id, {})


static func display(part_id):
	return part(part_id).get("display", part_id)


# Images a modded part paints over the base meshes: {slot name: image path}.
# Empty for everything that ships with the game.
static func part_textures(part_id):
	_merge()
	return _MERGED.textures.get(part_id, {})


static func axes():
	return _gen().AXES


static func presets():
	return _gen().PRESETS


static func character_presets():
	if _ACTIVE.id != "female":
		return {}
	_merge()
	if _MERGED.character_presets.empty():
		var built = SOURCE.of("female", true)
		_MERGED.character_presets = built.get("character_presets", {})
		_register_character_parts(built)
	return _MERGED.character_presets


static func _register_character_parts(built):
	var character_parts = built.get("character_parts", {})
	for part_id in character_parts:
		var selection_part = character_parts[part_id]
		if _MERGED.group_parts.has(selection_part.group) and !_MERGED.parts.has(part_id):
			_MERGED.parts[part_id] = selection_part
			if !SOURCE.CHARACTERS.PRIVATE_EARS.has(part_id):
				_MERGED.group_parts[selection_part.group].append(part_id)
	for group in ["ears", "tails"]:
		if _MERGED.group_parts.has(group):
			_MERGED.group_parts[group].sort()


static func color_channels():
	return _gen().COLOR_CHANNELS


# Hue bands the gear art is coded in, in degrees, and the half-width of a band.
static func zone_hues():
	return _gen().ZONE_HUES


static func zone_distance():
	return _gen().ZONE_DISTANCE


static func zone_defaults():
	return _gen().ZONE_DEFAULTS


# Which colour channel paints a slot, "" when the slot is never recoloured.
static func slot_channel(slot_name):
	return str(_gen().SLOT_COLORS.get(slot_name, ""))


# The channel whose picker belongs next to this group's control, "" when the
# group has none of its own (several groups share the skin channel).
static func channels_for_group(group_id):
	var result = []
	for channel_id in _gen().COLOR_CHANNELS.keys():
		if _gen().COLOR_CHANNELS[channel_id].anchor == group_id:
			result.append(channel_id)
	return result


static func default_selections():
	var result = {}
	for group_id in _gen().GROUP_ORDER:
		result[group_id] = _gen().GROUPS[group_id].get("default", "")
	return result


static func default_axes():
	var result = {}
	for axis in _gen().AXES.keys():
		result[axis] = _gen().AXES[axis].default
	return result


# First part of a group carrying a tag, "" when the group has none.  Used to keep
# a beastkin body and a beastkin head together without hardcoding either name.
static func first_part_with_tag(group_id, tag):
	for part_id in parts(group_id):
		if has_tag(part_id, tag):
			return part_id
	return ""


static func has_tag(part_id, tag):
	return tag in part(part_id).get("tags", [])


# The attachment nearest the size asked for, walking outwards along the axis's
# own order of values, or "" when the axis is not a ladder or has nothing to
# offer.  The smaller neighbour is tried first: a top cut for a smaller chest
# sits close on a flatter one, where the larger cut would hang off it.
#
# `nearest_slots` narrows the rule to the slots it was meant for: a missing piece
# is a gap in one set's wardrobe, while the same size missing from the body is
# the body saying it draws nothing there.
static func _nearest_option(definition, options, wanted, slot_name):
	if !bool(definition.get("nearest", false)):
		return ""
	var only = definition.get("nearest_slots", [])
	if !only.empty() and !(slot_name in only):
		return ""
	var order = definition.get("values", [])
	var at = order.find(wanted)
	if at == -1:
		return ""
	for step in range(1, order.size()):
		for index in [at - step, at + step]:
			if index >= 0 and index < order.size() and options.has(order[index]):
				return str(options[order[index]])
	return ""


# Parts that replace a body region hide its slots even when an animation has
# an attachment key there. Keep the setup and the renderer on the same list.
static func hidden_by_parts(selections):
	var result = {}
	for group_id in _gen().GROUP_ORDER:
		var part_id = str(selections.get(group_id, ""))
		if part_id.empty():
			continue
		for slot_name in part(part_id).get("hides", []):
			result[slot_name] = true
	# The character export also dresses the split legs used in animated poses.
	for slot_name in SOURCE.CHARACTERS.SANTA_LIMBS:
		if result.has(SOURCE.CHARACTERS.SANTA_LIMBS[slot_name]):
			result[slot_name] = true
	# Maidu has a legacy full belly layer alongside its split maternity top.
	# An animal lower body needs only the upper piece, never the full layer.
	if str(selections.get("outfit", "")) == "outfit_maid":
		var lower = part(str(selections.get("animal_body", "")))
		if lower.get("hides", []).has("equip_pregnancy_low"):
			result["equip_belly"] = true
	return result


# Selections plus axis values -> {slot name: attachment name}.
# Groups are applied in GROUP_ORDER, so a later group (an outfit) may replace a
# slot an earlier one (the body) filled.  A part that declares a slot but has no
# attachment for the current axis value clears it: an outfit with no maternity
# piece must show nothing there, not the previous selection's mesh.
# `hidden_slots` are worn but not shown - the chest and the crotch of a bare
# character's underwear - and are left out of the result.
static func compose(selections, axis_values, hidden_slots = []):
	var result = {}
	# the part the chest is dressed in, which the nipple piercing asks about below
	var chest_cover = ""
	for slot_name in _gen().FIXED_SLOTS.keys():
		result[slot_name] = _gen().FIXED_SLOTS[slot_name]
	for group_id in _gen().GROUP_ORDER:
		var part_id = str(selections.get(group_id, ""))
		var chosen = part(part_id)
		if part_id.empty() or chosen.empty():
			continue
		if !bindings_met(part_id, selections):
			continue
		# `outfit_legs` replaces the lower half instead of being painted over the
		# full outfit.  Clear every slot owned by the lower group first, then apply
		# the selected part below.  A missing piece therefore stays empty rather
		# than leaking through from `outfit` (notably the pet suit's maternity lower).
		if group_id == "outfit_legs":
			for lower_slot in _gen().GROUPS[group_id].slots:
				result.erase(lower_slot)
			for lower_slot in SOURCE.CHARACTERS.SANTA_LIMBS:
				result.erase(lower_slot)
			# Maternity outfits also carry the legacy unsplit belly mesh.  It is
			# harmless while both halves come from one set, but in a mixed outfit it
			# redraws the upper set across the lower seam.  Keep only the authored
			# split: `_up` from outfit and `_low` from outfit_legs.
			if str(axis_values.get("pregnancy", "none")) != "none":
				result.erase("equip_belly")
		var slots = chosen.slots
		for slot_name in slots.keys():
			var value = slots[slot_name]
			if typeof(value) != TYPE_DICTIONARY:
				result[slot_name] = value
				continue
			var axis_name = str(value.axis)
			var definition = _gen().AXES.get(axis_name, {})
			var body_tag = str(definition.get("body_tag", ""))
			var axis_value = str(axis_values.get(axis_name, ""))
			if !body_tag.empty():
				var body_part = str(selections.get("body", ""))
				axis_value = body_tag if has_tag(body_part, body_tag) else str(definition.get("default", ""))
			var leg_gear = str(slot_name).begins_with("equip_leg_") or str(slot_name).begins_with("equip_shin_") or str(slot_name).begins_with("equip_hip_")
			if leg_gear and axis_name == "body_fit" and selections.get("head", "") == "character_grasha_head" and value.options.has("beastkin"):
				axis_value = "beastkin"
			if value.options.has(axis_value):
				result[slot_name] = value.options[axis_value]
			else:
				# An axis marked `nearest` means the part is expected to cover this
				# slot at every size, so a size it was never cut for wears the
				# closest one instead.  Everything else keeps clearing the slot:
				# an outfit with no maternity piece must show nothing there.
				var stand_in = _nearest_option(definition, value.options, axis_value, slot_name)
				if stand_in.empty():
					result.erase(slot_name)
				else:
					result[slot_name] = stand_in
		if slots.has("equip_breasts") and result.has("equip_breasts"):
			chest_cover = part_id
	# Cali's scarf is part of the outfit, not an independent collar choice.
	if selections.get("outfit", "") == SOURCE.CHARACTERS.CALI_OUTFIT:
		var scarf = part(SOURCE.CHARACTERS.CALI_OUTFIT).get("slots", {}).get("equip_collar", "")
		if !scarf.empty():
			result["equip_collar"] = scarf
	# A part can replace another one rather than sit on top of it: an animal lower
	# body takes the place of the legs, so those slots are cleared after everything
	# has been composed - the old doll hid its `l_body` node group for exactly this.
	for slot_name in hidden_by_parts(selections):
		result.erase(slot_name)
	# Beastkin palms have their own silhouette and must stay visible as authored.
	# Human gloves were cut around the human hands and otherwise cover or clip the
	# Beastkin claws.  This rule lives after every outfit layer so neither a full
	# set nor the independent hands selection can put them back on either sex.
	if has_tag(str(selections.get("body", "")), "beastkin"):
		for hand in ["equip_hand_left", "equip_hand_right"]:
			var glove = str(result.get(hand, ""))
			if glove.begins_with(SOURCE.CHARACTERS.ERDYNA_PATH) or glove.begins_with(SOURCE.CHARACTERS.HARA_PATH) or glove.begins_with(SOURCE.CHARACTERS.HEL_PATH):
				result[hand] = glove + "_beastkin"
			else:
				result.erase(hand)
	# What is worn but not shown goes before anything below asks what is drawn:
	# the chest of a bare character's underwear covers no piercing.
	for slot_name in hidden_slots:
		result.erase(slot_name)
	# A nipple piercing belongs under the breast clothing, never over it. Test
	# the composed slot rather than the outfit selection: not every outfit has a
	# breast piece for every size.  A sheer piece is the exception: the nipples
	# are seen through it, and so is what goes through them.
	if result.has("equip_breasts") and !has_tag(chest_cover, "see_through"):
		result.erase("piercing_nipple_1_0")
	return result


# The slots that end up drawn by a part nobody is allowed to recolour, as
# {slot: true}.  Walked in the same order as `compose`, so a slot a later part
# takes over is painted or not according to that part rather than the one
# underneath it.
static func unpainted_slots(selections):
	var result = {}
	for group_id in _gen().GROUP_ORDER:
		var part_id = str(selections.get(group_id, ""))
		var chosen = part(part_id)
		if part_id.empty() or chosen.empty():
			continue
		if !bindings_met(part_id, selections):
			continue
		var unpainted = bool(chosen.get("unpainted", false))
		var fixed_colours = chosen.get("unpainted_slots", [])
		for slot_name in chosen.slots.keys():
			if unpainted or slot_name in fixed_colours:
				result[slot_name] = true
			else:
				result.erase(slot_name)
	return result


# Which slots a selection paints with a modder's own image, in the same layering
# order as `compose`, so a later part's image wins exactly where its mesh does.
# Always empty until a mod is installed.
static func compose_textures(selections):
	var result = {}
	for group_id in _gen().GROUP_ORDER:
		var part_id = str(selections.get(group_id, ""))
		if part_id.empty():
			continue
		var chosen = part(part_id)
		if chosen.empty() or !bindings_met(part_id, selections):
			continue
		var textures = part_textures(part_id)
		for slot_name in chosen.slots.keys():
			result.erase(slot_name)
		for slot_name in textures.keys():
			result[slot_name] = textures[slot_name]
	return result


# Which hue-coded colour zones a part's art actually uses, as indices into
# ZONE_HUES.  Measured from the art by the build, so the UI can offer exactly the
# colours a part can take instead of a picker per zone on every row.
static func part_zones(part_id):
	var chosen = part(part_id)
	return [] if bool(chosen.get("unpainted", false)) else chosen.get("zones", [])


# The zones the whole selection can paint for one channel, so a channel's pickers
# match whatever is worn right now.
static func channel_zones(channel_id, selections):
	var channel = _gen().COLOR_CHANNELS.get(channel_id, {})
	if !channel.get("zones", false):
		return []
	var used = {}
	for group_id in _gen().GROUP_ORDER:
		var part_id = str(selections.get(group_id, ""))
		if part_id.empty():
			continue
		var touches = false
		for slot_name in part(part_id).get("slots", {}).keys():
			if slot_channel(slot_name) == channel_id:
				touches = true
				break
		if !touches:
			continue
		for index in part_zones(part_id):
			used[index] = true
	var result = used.keys()
	result.sort()
	return result


# What a part needs alongside it: group ids ("any hair") or exact part ids.
static func part_bindings(part_id):
	return part(part_id).get("binds", [])


# Whether a part can be worn with the rest of the selection.  A hair ornament
# with no hair, or a codpiece with no outfit, would otherwise hang in the air.
static func bindings_met(part_id, selections):
	for anchor in part_bindings(part_id):
		if selections.has(anchor):
			# A group: satisfied by any part chosen in it.
			if str(selections[anchor]).empty():
				return false
			continue
		# A specific part: it has to be the one selected in its own group.
		var anchor_group = str(part(anchor).get("group", ""))
		if anchor_group.empty() or str(selections.get(anchor_group, "")) != anchor:
			return false
	return true


# Bone tweaks the selected parts ask for, multiplied together: {bone: Vector2}.
# These compose with the height tier rather than replacing it, so a part that
# enlarges a bone still gets shorter on a small character.  Empty until a part
# declares any - nothing in the base catalogue does.
static func compose_bones(selections):
	var result = {}
	for group_id in _gen().GROUP_ORDER:
		var part_id = str(selections.get(group_id, ""))
		if !bindings_met(part_id, selections):
			continue
		var chosen = part(part_id)
		for bone_name in chosen.get("bones", {}).keys():
			var factor = chosen.bones[bone_name]
			var current = result.get(bone_name, Vector2.ONE)
			result[bone_name] = Vector2(current.x * factor.x, current.y * factor.y)
	return result


# Bone position offsets the selected parts ask for, added together:
# {bone: Vector2}, in the female rig's bone names.  Only the artless parts from
# POSE_PARTS carry any - a glance moves the pupils rather than drawing new eyes.
static func compose_bone_offsets(selections):
	var result = {}
	for group_id in _gen().GROUP_ORDER:
		var part_id = str(selections.get(group_id, ""))
		if part_id.empty() or !bindings_met(part_id, selections):
			continue
		var offsets = part(part_id).get("offsets", {})
		for bone_name in offsets.keys():
			var pair = offsets[bone_name]
			result[bone_name] = result.get(bone_name, Vector2.ZERO) + Vector2(float(pair[0]), float(pair[1]))
	return result


# Applies a preset over a copy of the given selections and returns it.
static func apply_preset(selections, preset_id):
	var result = selections.duplicate()
	for group_id in _gen().PRESETS.get(preset_id, {}).keys():
		result[group_id] = _gen().PRESETS[preset_id][group_id]
	return result
