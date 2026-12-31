extends "res://gui_modules/Universal/Scripts/tooltip_main.gd"

const MASKED_SPRITE = preload("res://assets/masked_sprite.tres")

var person = null
var classdata = null

onready var _main = $VBoxContainer
onready var _icon = $VBoxContainer/HBoxContainer/TextureRect2/ClassIcon
onready var _name = $VBoxContainer/Label
onready var _stat_container = $VBoxContainer/StatContainer
onready var _mastery_container = $VBoxContainer/MasteryContainer
onready var _skill_container = $VBoxContainer/SkillContainer
onready var _trait_container = $VBoxContainer/TraitsContainer
onready var _requirements_container = $VBoxContainer/ReqsContainer
onready var _bonus_panel = $VBoxContainer/BonusText
onready var _bonus_text = $VBoxContainer/BonusText/RichTextLabel


func showup(node, new_person, class_id):
	if !_setup(node):
		return
	person = new_person
	classdata = classesdata.professions[class_id]


func _open_panel(new_person, class_id):
	person = new_person
	classdata = classesdata.professions[class_id]
	_rebuild()
	visible = true
	set_process(false)


func update():
	_rebuild()
	_bonus_panel.visible = false
	yield(get_tree(), "idle_frame")
	if !weakref(parentnode).get_ref():
		emit_signal("update_completed")
		return
	rect_size.y = _main.rect_size.y + 20
	var parent_rect = input_handler.get_real_global_rect(parentnode, true)
	var screen = get_viewport().get_visible_rect()
	var pos = Vector2(parent_rect.position.x, parent_rect.end.y + 10)
	set_global_position(pos)
	if get_rect().end.x >= screen.size.x:
		rect_global_position.x -= get_rect().end.x - screen.size.x
	if get_rect().end.y >= screen.size.y:
		rect_global_position.y = parent_rect.position.y - (get_rect().size.y+10)
	if get_rect().end.y >= screen.size.y or get_rect().position.y < 0:
		#move to left or right from node
		pos.y = (screen.size.y - get_rect().size.y) / 2
		var offset_l = parent_rect.position.x
		var offset_r = screen.size.x - parent_rect.end.x
		if offset_l > offset_r:
			pos.x = parent_rect.position.x - 10 - get_rect().size.x
		else:
			pos.x = parent_rect.end.x + 10
		set_global_position(pos)
#	if rect_global_position.x + rect_size.x > screen.size.x:
#		rect_global_position.x = max(0, screen.size.x - rect_size.x)
#	if rect_global_position.y + rect_size.y > screen.size.y:
#		rect_global_position.y = parent_rect.position.y - rect_size.y - 10
#	if rect_global_position.y < 0:
#		rect_global_position.y = 0
	emit_signal("update_completed")


func _rebuild():
	_icon.texture = classdata.icon
	_name.text = tr("CLASS_LABEL") +": "  + tr(ResourceScripts.descriptions.get_class_name(classdata, person))
	_fill_stat_container()
	_fill_mastery_container()
	_fill_skill_container()
	_fill_trait_container()
	_fill_requirements_container()
	_fill_bonus_text()


func _fill_stat_container():
	var tmp = ""
	tmp = ResourceScripts.descriptions.get_class_bonuses(person, classdata)
	_stat_container.visible = !tmp.empty()
	_stat_container.get_node("RichTextLabel").bbcode_text = "[center]" + globals.TextEncoder(tmp) + "[/center]"


func _get_mastery_pools(mastery_data):
	match mastery_data.type:
		'combat':
			return ['combat', 'universal']
		'spell':
			return ['magic', 'universal']
	return ['universal']


func _get_invested_mastery_points(mastery_id, pools):
	var invested_points = 0
	for pool in pools:
		invested_points += person.dyn_stats.masteries[mastery_id][pool].size()
	return invested_points


func _get_bonus_mastery_points(mastery_id, invested_points):
	var mastery_level = int(person.get_stat('mastery_' + mastery_id))
	return max(mastery_level - invested_points, 0)


func _get_total_mastery_points(mastery_id, invested_points):
	return invested_points + _get_bonus_mastery_points(mastery_id, invested_points)


func _build_passive_mastery_bonus_tooltip(bonusstats, mul = 1):
	var lines = globals.build_desc_for_bonusstats(bonusstats, mul).strip_edges().split("\n")
	var result = []
	for line in lines:
		line = line.strip_edges()
		if line != "":
			result.append(line)
	return PoolStringArray(result).join("\n")


func _build_mastery_tooltip_text(mastery_id, amount):
	var text = "[center]%s +%d[/center]\n" % [tr(statdata.statdata['mastery_' + mastery_id].name), amount]
	if Skilldata.skill_trees.has(mastery_id):
		var points = amount * Skilldata.TREE_POINTS_PER_LEVEL
		var grant = tr("SKILLTREE_CLASS_POINTS")
		if grant == "SKILLTREE_CLASS_POINTS":
			grant = "+" + tr("MASTERYPOINTS")
		text += "[center]{color=green|" + (grant % points) + "}[/center]\n"
		return text + globals.skill_tree_summary(person, mastery_id)
	var mastery_data = Skilldata.masteries[mastery_id]
	text += tr("LVLBONUSPERPOINT") + ":\n"
	text += _build_passive_mastery_bonus_tooltip(mastery_data.passive) + "\n"
	var pools = _get_mastery_pools(mastery_data)
	var invested_points = _get_invested_mastery_points(mastery_id, pools)
	var total_points = _get_total_mastery_points(mastery_id, invested_points)
	text += "[center]"
	text += tr("LVLTOTALPOINTS") + ": {color=yellow|%d}; " % total_points
	text += tr("LVLINVESTED") + ": %d/%d" % [invested_points, variables.mastery_train_limit]
	text += "[/center]"
	return text


#All class mastery gains share one panel: a title, then one row of icons (mastery points first,
#then mastery levels) with the amount drawn over each icon's corner. Names move to the hover tooltip.
func _add_mastery_panel(stats):
	var panel = input_handler.DuplicateContainerTemplate(_mastery_container, 'Panel')
	var row = panel.get_node('HBoxContainer')
	var frame_template = row.get_node('frame')
	var label_template = row.get_node('statname')
	frame_template.hide()
	label_template.hide()
	row.alignment = BoxContainer.ALIGN_CENTER
	row.add_constant_override("separation", 30)
	var badge_font = label_template.get_font("font").duplicate()
	if badge_font is DynamicFont:
		badge_font.size = 26
		badge_font.outline_size = 3
		badge_font.outline_color = Color(0, 0, 0)
	for stat in stats:
		var amount = classdata.statchanges[stat]
		var frame = frame_template.duplicate()
		frame.show()
		frame.mouse_filter = Control.MOUSE_FILTER_STOP
		frame.get_node('icon').mouse_filter = Control.MOUSE_FILTER_IGNORE
		if stat.begins_with("mastery_point_"):
			frame.texture = images.get_icon('frame_trait')
			frame.get_node('icon').texture = images.get_icon(stat)
			globals.connecttexttooltip(frame, "%s +%d" % [tr(statdata.statdata[stat].name), amount])
		else:
			var mastery_id = stat.trim_prefix("mastery_")
			frame.texture = images.get_icon('frame_skill')
			frame.get_node('icon').texture = images.get_icon(Skilldata.masteries[mastery_id].icon)
			globals.connecttexttooltip(frame, person.translate(_build_mastery_tooltip_text(mastery_id, amount)))
		row.add_child(frame)
		var label = label_template.duplicate()
		label.show()
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_font_override("font", badge_font)
		label.align = Label.ALIGN_RIGHT
		label.valign = Label.VALIGN_BOTTOM
		label.text = "+%d" % amount
		frame.add_child(label)
		label.set_anchors_and_margins_preset(Control.PRESET_WIDE)
		#the line box keeps room for descenders, push it so the digits sit on the icon's corner
		label.margin_right = 6
		label.margin_bottom = 7
	var box = VBoxContainer.new()
	panel.remove_child(row)
	panel.add_child(box)
	var title = Label.new()
	title.text = tr("CLASS_MASTERIES_LABEL")
	title.align = Label.ALIGN_CENTER
	box.add_child(title)
	box.add_child(row)


func _fill_mastery_container():
	input_handler.ClearContainer(_mastery_container, ['Panel'])
	var stats = []
	for stat in classdata.statchanges:
		if stat.begins_with("mastery_point_"):
			stats.append(stat)
	for stat in classdata.statchanges:
		if stat.begins_with("mastery_") and !stat.begins_with("mastery_point_"):
			stats.append(stat)
	if !stats.empty():
		_add_mastery_panel(stats)
	_mastery_container.visible = !stats.empty()


func _fill_skill_container():
	input_handler.ClearContainer(_skill_container, ['Panel'])
	var has_rows = false
	for skill_id in classdata.skills:
		has_rows = true
		var skill = Skilldata.get_template(skill_id, person)
		var panel = input_handler.DuplicateContainerTemplate(_skill_container, 'Panel')
		panel.get_node('HBoxContainer/frame').texture = images.get_icon('frame_explore')
		panel.get_node('HBoxContainer/frame/icon').texture = skill.icon
		panel.get_node('HBoxContainer/frame/icon').material = MASKED_SPRITE.duplicate(true)
		panel.get_node('HBoxContainer/frame/icon').material.set_shader_param("mask", images.get_icon('frame_explore_mask'))
		panel.get_node('HBoxContainer/skillname').text = "%s: %s" % [tr("CLASS_SOCIAL_SKILL_LABEL"), tr(skill.name)]
		if skill.has("container"):
			globals.connecttexttooltip(panel, tr(skill.descript))
		else:
			globals.connectskilltooltip(panel, skill_id, person)
	if classdata.has('exploreskills'):
		for skill_id in classdata.exploreskills:
			has_rows = true
			var skill = Skilldata.get_template(skill_id, person)
			var panel = input_handler.DuplicateContainerTemplate(_skill_container, 'Panel')
			panel.get_node('HBoxContainer/frame').texture = images.get_icon('frame_explore_1')
			panel.get_node('HBoxContainer/frame/icon').texture = skill.icon
			panel.get_node('HBoxContainer/frame/icon').material = MASKED_SPRITE.duplicate(true)
			panel.get_node('HBoxContainer/frame/icon').material.set_shader_param("mask", images.get_icon('frame_explore_mask'))
			panel.get_node('HBoxContainer/skillname').text = "%s: %s" % [tr("CLASS_SOCIAL_SKILL_LABEL"), tr(skill.name)]
			if skill.has("container"):
				globals.connecttexttooltip(panel, tr(skill.descript))
			else:
				globals.connectskilltooltip(panel, skill_id, person)
	for skill_id in classdata.combatskills:
		has_rows = true
		var skill = Skilldata.get_template(skill_id, person)
		var panel = input_handler.DuplicateContainerTemplate(_skill_container, 'Panel')
		panel.get_node('HBoxContainer/frame').texture = images.get_icon('frame_skill')
		panel.get_node('HBoxContainer/frame/icon').texture = skill.icon
		panel.get_node('HBoxContainer/frame/icon').material = MASKED_SPRITE.duplicate(true)
		panel.get_node('HBoxContainer/frame/icon').material.set_shader_param("mask", images.get_icon('frame_skill_mask'))
		panel.get_node('HBoxContainer/skillname').text = "%s: %s" % [tr("CLASS_COMBAT_SKILL_LABEL"), tr(skill.name)]
		if skill.has("container"):
			globals.connecttexttooltip(panel, tr(skill.descript))
		else:
			globals.connectskilltooltip(panel, skill_id, person)
	_skill_container.visible = has_rows




func _fill_trait_container():
	var tmp = ""
	tmp = ResourceScripts.descriptions.get_class_traits(person, classdata)
	_trait_container.visible = !tmp.empty()
	_trait_container.get_node("RichTextLabel").bbcode_text = globals.TextEncoder(tmp)


func _fill_requirements_container():
	var tmp = ""
	tmp = ResourceScripts.descriptions.get_class_reqs(person, classdata)
	_requirements_container.visible = !tmp.empty()
	_requirements_container.get_node("VBoxContainer/RichTextLabel").bbcode_text = "[center]" + globals.TextEncoder(tmp) + "[/center]"


func _fill_bonus_text():
	var text = ""
	if classdata.has("descript") and classdata.descript != "":
		text += tr(classdata.descript)
	var extra = _build_extra_bonus_text()
	if extra != "":
		if text != "":
			text += "\n\n"
		text += extra
	_bonus_panel.visible = text != ""
	_bonus_text.bbcode_text = person.translate(globals.TextEncoder(text))


func _build_extra_bonus_text():
	var lines = []
	if classdata.has("tags") and classdata.tags.has("stable_fame"):
		lines.append(tr("TAGSTABLE_FAME"))
	if classdata.has("tags") and classdata.tags.has("noble"):
		if person != null and person.is_noble_blocked(classdata.code):
			lines.append("{color=red|%s}" % tr("TAGNOBLE"))
		else:
			lines.append(tr("TAGNOBLE"))
	return PoolStringArray(lines).join("\n").strip_edges()


func _build_trait_tooltip(trait):
	var text = "[center]%s[/center]\n%s" % [tr(trait.name), tr(trait.descript)]
	if trait.has("bonusstats"):
		var bonus_text = person.translate(globals.build_desc_for_bonusstats(trait.bonusstats).strip_edges())
		if bonus_text != "":
			text += "\n" + bonus_text
	return text
