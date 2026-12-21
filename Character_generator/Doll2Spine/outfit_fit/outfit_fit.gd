extends Reference

# Shared rules run in both views. The control omits the additional per-doll
# passes (fit, bind and apply), but keeps all static clothing rules.
const PARTS = preload("attachments.gd")
const LAYERS = preload("layers.gd")
const WAIST = preload("waist_fit.gd")
const CHEST = preload("chest_fit.gd")
const LEGS = preload("leg_fit.gd")
const PROFILES = preload("garment_profiles.gd")

# One set of bindings per doll. Only the art-space profiles are shared.
var _sleeves = preload("sleeve_fit.gd").new()
var _pelvis = preload("pelvis_fit.gd").new()
var _waist = WAIST.new()
var _seams = preload("seam_fit.gd").new()
var _chest = CHEST.new()
var _feet = preload("foot_fit.gd").new()


# Called on the original skinned vertices, before size offsets, UVs and clipping.
static func fit_geometry(model, points, slot, attachment, deform, pose, rows, cache):
	match slot.name:
		"equip_pelvis":
			return WAIST.fit_cloth(model, points, attachment, deform, pose)
		"equip_breasts":
			if model.doll_id == "female":
				var flat = model.chest_is_flat()
				if flat or attachment.get("_attachment_name", "") in PROFILES.SIDE_SEAMS_ONLY:
					return CHEST.fit_edges(model, points, attachment, deform, pose, rows, cache, !flat)
		"equip_leg_left", "equip_leg_right":
			return LEGS.fit(model, points, slot, attachment, deform, pose, cache)
	return points


# Local adjustments use the original mesh before any clipping.
func fit(model, points, slot, attachment):
	if slot.name == "equip_pelvis":
		points = _waist.apply(model, points, slot, attachment)
		return _pelvis.apply(model, points, slot, attachment)
	return _sleeves.apply(model, points, slot, attachment)


# Bind once to a newly built root. The lining is a child of that root.
func bind(model):
	_sleeves.bind(model)
	_seams.bind(model)
	_chest.bind(model)
	_feet.bind(model)


# Resolve contacts only when all participating layers have been skinned.
func apply(model):
	_sleeves.cover_hands(model)
	_seams.apply(model)
	_feet.apply(model)
	_chest.apply(model)
