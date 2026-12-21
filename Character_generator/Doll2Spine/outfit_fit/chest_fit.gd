extends Reference

# Art-space lining windows for closed tops. Only opt in cuts whose torso
# actually continues under the front panel. Open necklines must stay open.
const LININGS = {
	"torso_armor_latex": Rect2(402, 445, 76, 170),
}

# These opaque cuts enclose the lower edge of the Small drawing. The
# high-sided cuts also cover the outer arc and the bridge between cups.
const PRESETS = preload("../doll2_character_presets.gd")
const LOWER_RIM = [
	"tits_gipure1_small", "tits_gipure2_small", "tits_underwear1_small",
	"tits_cloth2_small", "tits_plate_small", "tits_plate2_small", "tits_smith_small",
	"tits_playboy_small", "tits_small_latex", "tits_small_tentackle"
]
const FULL_RIM = [PRESETS.SANTA_PATH + "tits_santa_small", PRESETS.FROZEN_PATH + "tits_frozen_small"]

var _lining
var _torso
var _skin
var _front
var _rim = []


func bind(model):
	# model_root owns the extra draw and is replaced on each rebuild.
	_lining = null
	_torso = null
	_skin = null
	_front = null
	_rim.clear()
	if model.doll_id != "female":
		return
	var fitted = model.composed.get("breasts") == "tits_small" and model.composed.has("equip_breasts")
	if !fitted and !LININGS.has(model.composed.get("equip_torso")):
		return
	for rec in model.mesh_records:
		match rec.slot.name:
			"equip_torso": _torso = rec
			"breasts": _skin = rec
			"equip_breasts": _front = rec
	if !_skin or !_front or _front.mod_texture != null:
		return
	if fitted and _skin.mod_texture == null:
		_bind_rim(_skin.attachment, _front.attachment._attachment_name)
	if !_torso or _torso.mod_texture != null:
		return
	var mesh = _torso.attachment
	var window = LININGS.get(mesh._attachment_name)
	if window == null or mesh.get("uvs", []).size() != _torso.uvs.size() * 2:
		return

	# Re-use complete triangles from the back layer so the texture, weights
	# and authored deformation match exactly, even across changes in pose.
	var faces = []
	var indices = []
	for face in _torso.triangles:
		var bounds = Rect2()
		for i in face:
			var p = Vector2(mesh.uvs[2*i] * mesh.width, mesh.uvs[2*i+1] * mesh.height)
			bounds = Rect2(p, Vector2.ZERO) if i == face[0] else bounds.expand(p)
		if window.intersects(bounds):
			faces.append(face)
			for i in face:
				indices.append(i)
	if faces.empty():
		return
	mesh["_lining_triangles"] = indices
	_lining = Polygon2D.new()
	_lining.name = "ChestLining"
	_lining.texture = _torso.polygon.texture
	_lining.uv = _torso.uvs
	_lining.polygons = faces
	_lining.hide()
	model.model_root.add_child(_lining)


# The Small skin extends past several opaque cups, even at rest. Tuck only
# its outer rim under the fabric. Leave the open centre and neckline alone.
func _bind_rim(mesh, cut):
	var full = cut in FULL_RIM
	if !full and !cut in LOWER_RIM:
		return
	var count = int(mesh.get("hull", 0))
	if mesh._attachment_name != "tits_small" or count < 3 or count * 2 > mesh.uvs.size():
		return
	for i in range(count):
		var side = abs(mesh.uvs[2*i] - 0.5) * mesh.width
		var y = mesh.uvs[2*i+1] * mesh.height
		var inset = 6.0 * smoothstep(450.0 if full else 510.0, 568.0, y)
		if !full:
			inset *= smoothstep(10.0, 28.0, side)
		if inset > 0.0:
			_rim.append([i, (i + count - 1) % count, (i + 1) % count, inset])


func _fit_rim(model):
	for rec in [_skin, _front]:
		if !rec.clipping.empty() or !rec.polygon.visible or rec.polygon.color.a < 0.999:
			return
	if _front.polygon.get_index() <= _skin.polygon.get_index():
		return
	var original = _skin.polygon.polygon
	if original.size() != _skin.uvs.size():
		return
	# Follow the animated contour, including turns, without moving either
	# clothing panel or accumulating offsets on the shared source mesh.
	var points = original
	var scale = model._display_scale()
	for entry in _rim:
		var edge = original[entry[2]] - original[entry[1]]
		points[entry[0]] -= edge.normalized().tangent() * (entry[3] * scale)
	_skin.polygon.polygon = model._limit_mesh_folds(points, original, _skin.attachment.triangles)


func apply(model):
	if !_rim.empty() and model.pose_transition_elapsed >= model.POSE_TRANSITION_DURATION:
		_fit_rim(model)
	if !is_instance_valid(_lining):
		return
	for rec in [_torso, _skin, _front]:
		if !rec.clipping.empty() or !rec.polygon.visible or rec.polygon.color.a < 0.999:
			_lining.hide()
			return
	var source = _torso.polygon
	var skin_index = _skin.polygon.get_index()
	if source.get_index() >= skin_index or _front.polygon.get_index() <= skin_index:
		_lining.hide()
		return
	# Animation keys can reorder existing polygons without rebuilding them.
	# Place the lining directly after the body and below the front panel.
	if _lining.get_index() != skin_index + 1:
		var position = skin_index if _lining.get_index() < skin_index else skin_index + 1
		model.model_root.move_child(_lining, position)
	_lining.transform = source.transform
	_lining.color = source.color
	_lining.material = source.material
	_lining.polygon = source.polygon
	_lining.show()


# Build a reference for the garment edges only: carry breast weights with their
# torso parent, without changing the bones or the animated garment interior.
static func fit_edges(model, points, attachment, deform, pose, rows, cache, sides_only):
	var hull = int(attachment.get("hull", 0))
	if hull < 3 or hull > points.size():
		return points
	var name = str(attachment.get("_attachment_name", ""))
	if sides_only:
		name += "/side_seams"
	if !model.flat_chest_edge_weights.has(name):
		var rest = model._mesh_points(attachment.vertices, attachment.uvs.size(), [], model.setup_pose)
		var scale = model._display_scale()
		var weights = PoolRealArray()
		var left = INF
		var right = -INF
		if sides_only:
			for i in range(hull):
				left = min(left, rest[i].x)
				right = max(right, rest[i].x)
		var centre = (left + right) * 0.5 if sides_only else 0.0
		var half_width = (right - left) * 0.5 if sides_only else 0.0
		for i in range(rest.size()):
			# On Small only the side seams hug the torso. Keep the cups and
			# their authored lower hem moving with the breast.
			if sides_only:
				weights.append(smoothstep(0.65, 0.91, abs(rest[i].x - centre) / max(half_width, 1.0)))
				continue
			if i < hull:
				weights.append(1.0)
				continue
			var depth = INF
			for j in range(hull):
				var start = rest[j]
				var segment = rest[(j + 1) % hull] - start
				var length_squared = segment.length_squared()
				var along = clamp((rest[i] - start).dot(segment) / length_squared, 0.0, 1.0) if length_squared > 0.0 else 0.0
				depth = min(depth, rest[i].distance_squared_to(start + segment * along))
			# Blend out over a thin band, keeping the original dynamics inside it.
			weights.append(1.0 - smoothstep(3.0, 26.0, sqrt(depth) / scale))
		model.flat_chest_edge_weights[name] = weights
	if cache == null:
		cache = {}
	if !cache.has("flat_chest_rows"):
		cache["flat_chest_rows"] = _flat_chest_gear_rows(model, pose, model._pose_table(pose) if rows == null else rows)
	var anchored = model._mesh_points(attachment.vertices, attachment.uvs.size(), [] if sides_only else deform, pose, cache["flat_chest_rows"])
	var weights = model.flat_chest_edge_weights[name]
	var result = PoolVector2Array()
	for i in range(points.size()):
		result.append(points[i].linear_interpolate(anchored[i], weights[i]))
	return model._limit_mesh_folds(result, anchored, attachment.triangles)


static func _flat_chest_gear_rows(model, pose, source_rows):
	var corrected = source_rows.duplicate()
	var torso_motion = {}
	for name in model.setup_pose_names:
		if !name.begins_with("nipple"):
			continue
		var setup = model.setup_pose[name]
		var anchor = str(setup.parent_name)
		while anchor.begins_with("nipple"):
			anchor = str(model.setup_pose[anchor].parent_name)
		if !pose.has(anchor):
			continue
		if !torso_motion.has(anchor):
			torso_motion[anchor] = model._bone_transform(pose[anchor]) * model._bone_transform(model.setup_pose[anchor]).affine_inverse()
		var fitted = torso_motion[anchor] * model._bone_transform(setup)
		corrected[int(setup.index)] = [fitted.x.x, fitted.y.x, fitted.x.y, fitted.y.y, fitted.origin.x, fitted.origin.y]
	return corrected
