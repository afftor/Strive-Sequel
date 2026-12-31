extends ColorRect
#The dark round the edges of the screen while the dungeon is on show. It hangs in FloorGrid straight
#after Backdrops, so it lies over the sunken picture and under every room card, and it is stretched
#each frame over whatever part of the grid the viewport shows, whatever the zoom and pan. How strong
#it is follows the backdrop's depth (mansion_backdrop.go_to_depth), which is what fades it in and out.

#the shader's strength at the bottom of the dungeon
export(float, 0.0, 1.0, 0.01) var full_strength = 0.85

var grid = null
var backdrop = null


func _ready():
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	grid = get_parent()
	backdrop = grid.get_node_or_null("Backdrops") if grid != null else null
	if backdrop == null or !backdrop.has_method("go_to_depth") or !(material is ShaderMaterial):
		set_process(false)


func _process(_delta):
	var depth = float(backdrop.depth)
	visible = depth > 0.001 and backdrop.is_visible_in_tree()
	if !visible:
		return
	material.set_shader_param("strength", full_strength * depth)
	var scale = grid.rect_scale
	if scale.x <= 0.0 or scale.y <= 0.0:
		return
	var view = grid.get_parent()
	var place = -grid.rect_position / scale
	var size = view.rect_size / scale
	if rect_position != place:
		rect_position = place
	if rect_size != size:
		rect_size = size
