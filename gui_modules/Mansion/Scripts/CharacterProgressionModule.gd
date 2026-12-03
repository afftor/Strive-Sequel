extends Panel
#warning-ignore-all:return_value_discarded


var category = 'all'
var person
var current_class
var selected_mastery = 'warfare'

var mastery_category = "combat"

var active_tab = "classes"
var popup_owner

func _ready():
	for i in $categories.get_children():
		i.connect("pressed",self,'class_category', [i.name])
	for i in $MasteryPanel/Categories.get_children():
		i.connect("pressed", self, 'pick_mastery_category', [i.name])
	$ClassPanel/HBoxContainer2/Unlock.connect('pressed', self, 'unlock_class')
	$ClassPanel/HBoxContainer2/Close.connect('pressed', self, 'close_class_panel')
	for ch in $categories.get_children():
		globals.connecttexttooltip(ch, tr("CAT_" + str(ch.name).to_upper() + "_DESC"))
	$CheckBox.connect("pressed", self, "checkbox_locked")
	$MasteryPanel/AddPoint.connect("pressed", self, 'add_mastery_prompt')
	$MasteryPanel/AddPoint2.connect("pressed", self, 'add_mastery_prompt_1')
	$MasteryPanel/SkillBookButton.connect("pressed", self, "SkillBookButtonPress")
	$MasteryPanel/ResetTrees.connect("pressed", self, "reset_trees_prompt")
	globals.connecttexttooltip($MasteryPanel/ResetTrees, tr("SKILLTREE_RESET_TIP"))

	input_handler.register_btn_source('class_fighter', self, 'tut_get_class_fighter')
	input_handler.register_btn_source('class_unlock', self, 'tut_get_unlock')
	input_handler.register_btn_source('mastery_leadership', self, 'tut_get_leadership')
	input_handler.register_btn_source('mastery_warfare', self, 'tut_get_warfare')
	input_handler.register_btn_source('mastery_add_point', self, 'tut_get_AddPoint')
	input_handler.register_btn_source('mastery_add_point2', self, 'tut_get_AddPoint2')
	input_handler.register_btn_source('mastery_add_point_highlight', self, null, self, "tut_get_AddPoint_highlight")
	input_handler.register_btn_source('mastery_tree_node', self, 'tut_get_tree_node')

func tut_get_class_fighter():
	for btn in $ScrollContainer/GridContainer.get_children():
		if btn.get_meta('class_code', '') == 'fighter':
			return btn

func tut_get_unlock():
	return $ClassPanel/HBoxContainer2/Unlock

func tut_get_leadership():
	return tut_get_school('leadership')

#the leveling lesson teaches on Warfare: its first node is the Draw Blood the combat lesson asks for
func tut_get_warfare():
	return tut_get_school('warfare')

func tut_get_school(mas):
	for btn in $MasteryPanel/Categories2.get_children():
		if btn.get_meta('mastery', '') == mas:
			return btn

func tut_get_AddPoint():
	return $MasteryPanel/AddPoint
func tut_get_AddPoint_highlight():
	var res_rect = tut_get_AddPoint().get_global_rect()
	res_rect.end = tut_get_AddPoint2().get_global_rect().end
	return res_rect
func tut_get_AddPoint2():
	return $MasteryPanel/AddPoint2
#the node a point would go to on the shown tree (the tutorial spends its first point there)
func tut_get_tree_node():
	var node_id = person.dyn_stats.tree_auto_pick(selected_mastery) if person != null else null
	for btn in $MasteryPanel/mastery/RowsViewport/TreeView.get_children():
		if btn.visible and btn.get_meta('tree_node', '') == node_id:
			return btn

func SkillBookButtonPress():
	if popup_owner != null and popup_owner.has_method("open_skill_loadout"):
		popup_owner.open_skill_loadout(person)


func close_tooltip():
	globals.closeclasstooltip()


func open(tempperson):
	person = tempperson
	current_class = null
	update()


func reset_popup_state():
	current_class = null
	category = "all"
	mastery_category = "combat"
	selected_mastery = "warfare"
	active_tab = "classes"
	$ClassPanel.hide()
	$MasteryPanel.hide()
	for button in $categories.get_children():
		button.pressed = button.name == category
	for button in $MasteryPanel/Categories.get_children():
		button.pressed = button.name == mastery_category
	reset_popup_scrolls()
	_apply_active_tab()


func reset_popup_scrolls():
	$ScrollContainer.scroll_vertical = 0
	$ClassPanel/scroll.scroll_vertical = 0
	$MasteryPanel/mastery/RowsViewport/VBoxContainer.rect_position.y = 0


func set_popup_owner(owner):
	popup_owner = owner
	_apply_active_tab()


func set_active_tab(tab):
	active_tab = tab
	_apply_active_tab()


func _apply_active_tab():
	var show_classes = active_tab == "classes"
	var show_class_browser = show_classes and !$ClassPanel.visible
	for node_name in ["Background", "categories", "ScrollContainer", "Label", "CheckBox"]:
		var node = get_node_or_null(node_name)
		if node != null:
			node.visible = show_class_browser
	if !show_classes:
		$ClassPanel.hide()
	$MasteryPanel.visible = !show_classes


func update():
	if person == null:
		 return
	$ClassPanel.hide()
	change_mastery_category(mastery_category)
	input_handler.ClearContainer($ScrollContainer/GridContainer)
	var array = []
	for i in classesdata.professions.values():
		if !ResourceScripts.game_globals.unlock_all_classes:
			if (!i.categories.has(category) && category != 'all') || !person.checkreqs(i.showupreqs, true) || person.has_profession(i.code):
				continue
			if !$CheckBox.pressed && (person.checkreqs(i.reqs, true) == false or person.is_noble_blocked(i.code)):
				continue
		array.append(i)
	
	array.sort_custom(self, 'sort_by_name')
	
	for i in array:
		var newbutton = input_handler.DuplicateContainerTemplate($ScrollContainer/GridContainer)
		newbutton.get_node('icon').texture = i.icon
		var name = i.name
		if !ResourceScripts.game_globals.unlock_all_classes:
			if i.has('altname') && person.checkreqs(i.altnamereqs):
				name = i.altname
			var f = person.checkreqs(i.reqs, true) and !person.is_noble_blocked(i.code)
			for prof in i.conflict_classes:
				f = f and !person.has_profession(prof)
			if  f == false:
				newbutton.texture_normal = load("res://assets/images/gui/universal/skill_frame_diabled.png")
				newbutton.texture_hover = load("res://assets/images/gui/universal/skill_frame_diabled.png")
				newbutton.texture_pressed = load("res://assets/images/gui/universal/skill_frame_diabled.png")
			#a noble class wears a gold frame; when it is out of reach the lock frame turns gold
			if i.tags.has('noble'):
				if f:
					newbutton.texture_normal = load("res://assets/Textures_v2/CLASS_INFO/skill_frames/skill_frame_gold_square.png")
				else:
					newbutton.self_modulate = Color(1.0, 0.8, 0.35, newbutton.self_modulate.a)
		newbutton.get_node('name').text = tr(name)
		newbutton.connect('pressed',self,"open_class", [i.code])
		newbutton.set_meta('class_code', i.code)
		globals.connectclasstooltip(newbutton, person, i.code)
		newbutton.connect('mouse_exited', self, 'close_tooltip')
	_apply_active_tab()
	_update_popup_footer()

func checkbox_locked():
	update()


func class_category(name):
	category = name
	set_active_tab("classes")
	for i in $categories.get_children():
		i.pressed = i.name == category
	update()


func sort_by_name(first,second):
	return first.name < second.name


func open_class(classcode):
	var tempclass = classesdata.professions[classcode]
	var class_locked = true
	if !ResourceScripts.game_globals.unlock_all_classes:
		class_locked = !person.checkreqs(tempclass.reqs, true) or person.is_noble_blocked(classcode)
	else:
		class_locked = false
	current_class = classcode
	set_active_tab("classes")
	$ClassPanel/scroll._open_panel(person, classcode)
	if person.has_profession(tempclass.code):
		$ClassPanel/HBoxContainer2/Unlock.hide()
	else:
		$ClassPanel/HBoxContainer2/Unlock.show()
	$ClassPanel/HBoxContainer2/Unlock.disabled = class_locked || (person.get_stat('base_exp') < person.get_next_class_exp())
	update_class_buttons(classcode)
	$ClassPanel.visible = true
	$MasteryPanel.hide()
	_apply_active_tab()


func close_class_panel():
	current_class = null
	$ClassPanel.hide()
	$ClassPanel/scroll.scroll_vertical = 0
	update_class_buttons("")
	_apply_active_tab()


func update_class_buttons(classcode):
	for button in $ScrollContainer/GridContainer.get_children():
		if button == $ScrollContainer/GridContainer.get_child($ScrollContainer/GridContainer.get_children().size()-1):
			continue
		button.pressed = (button.get_meta("class_code") == classcode)


func unlock_class():
	var args = {}
	args["current_class"] = current_class
	args["person"] = person
	input_handler.play_animation("class_aquired", args)
	$ClassPanel.hide()
	$MasteryPanel.show()
	gui_controller.windows_opened.clear()
	#the popup itself stays open behind the animation - keep it on the window stack, or
	#RMB/ESC would no longer close it
	_restore_popup_window()
	yield(get_tree().create_timer(0.2),"timeout")
	person.add_stat('base_exp', -person.get_next_class_exp())
	person.unlock_class(current_class)
	yield(get_tree().create_timer(0.2),"timeout")
	globals.text_log_add("char", person.translate(tr("CLASSNEWACQUIREDLOG") % tr(classesdata.professions[current_class].name)))
	update()

func change_mastery_category(cat):
	mastery_category = cat
	for i in $MasteryPanel/Categories.get_children():
		i.pressed = i.name == cat
	build_mastery_cat()


#the player's own picks of a school or a school list: the page changes over with play_mastery_switch;
#the rebuilds after learning or resetting go straight through change_mastery
func pick_mastery_category(cat):
	var old = selected_mastery
	var old_bg = $MasteryPanel/mastery/TextureRect.texture
	change_mastery_category(cat)
	if selected_mastery != old:
		play_mastery_switch(old, old_bg)


func pick_mastery(mas):
	var old = selected_mastery
	var old_bg = $MasteryPanel/mastery/TextureRect.texture
	change_mastery(mas)
	if mas != old:
		play_mastery_switch(old, old_bg)


const MASTERY_SWITCH_SHIFT = 28.0

#the old background fades out over the new one, the page comes in from the side of the school picked
func play_mastery_switch(old, old_bg):
	var order = Skilldata.masteries.keys()
	var dir = 1 if order.find(selected_mastery) > order.find(old) else -1
	var fade = $MasteryPanel/mastery/OldBackground
	if old_bg != null and old_bg != $MasteryPanel/mastery/TextureRect.texture:
		fade.texture = old_bg
		fade.show()
		_keys(fade, 'modulate', [[0, Color.white], [1, Color(1, 1, 1, 0)]], 0, 320)
		$MasteryPanel/TreeTween.interpolate_callback(fade, 0.32, 'hide')
	var view = $MasteryPanel/mastery/RowsViewport/TreeView
	var content = view if view.visible else $MasteryPanel/mastery/RowsViewport/VBoxContainer
	var y = content.rect_position.y
	_keys(content, 'rect_position', [[0, Vector2(MASTERY_SWITCH_SHIFT * dir, y)], [1, Vector2(0, y)]], 0, 280, Tween.TRANS_CUBIC)
	for path in ['RowsViewport', 'TierShade', 'Label']:
		_keys(get_node('MasteryPanel/mastery/' + path), 'modulate', [[0, Color(1, 1, 1, 0)], [1, Color.white]], 0, 240)


func get_mastery_pools(masdata):
	match masdata.type:
		'combat':
			return ['combat', 'universal']
		'spell':
			return ['magic', 'universal']
	return ['universal']


func get_invested_mastery_points(mas, pools):
	var invested_points = 0
	for pool in pools:
		invested_points += person.dyn_stats.masteries[mas][pool].size()
	return invested_points




func get_bonus_mastery_points(mas, invested_points):
	var mastery_level = int(person.get_stat('mastery_' + mas))
	return max(mastery_level - invested_points, 0)


func get_total_mastery_points(mas, invested_points):
	return invested_points + get_bonus_mastery_points(mas, invested_points)

func build_passive_mastery_bonus_tooltip(bonusstats, mul = 1):
	var lines = globals.build_desc_for_bonusstats(bonusstats, mul).strip_edges().split("\n")
	var result = []
	for line in lines:
		line = line.strip_edges()
		if line != "":
			result.append(line)
	return PoolStringArray(result).join("\n")

func build_mastery_cat():
	input_handler.ClearContainer($MasteryPanel/Categories2, ['button'])
	var tmp = null
	var change_mastery = false
	var lv_sum = {combat = 0, spell = 0}
	for mas in Skilldata.masteries:
		var masdata = Skilldata.masteries[mas]
		var text = ""
		var lv = person.get_stat('mastery_' + mas)
		lv_sum[masdata.type] += lv
		if masdata.type == mastery_category:
			if tmp == null:
				tmp = mas
			var button = input_handler.DuplicateContainerTemplate($MasteryPanel/Categories2, 'button')
			button.set_meta('mastery', mas)
			button.connect('pressed', self, 'pick_mastery', [mas])
			button.get_node('icon').texture = images.get_icon(masdata.icon)
			button.get_node('icon/Label').text = str(lv)
			if Skilldata.skill_trees.has(mas):
				text = "[center]" + tr("MASTERY" + mas.to_upper()) + "[/center]\n"
				text += tr("SKILLTREE_SCHOOL_" + mas.to_upper()) + "\n"
				text += globals._report_text("SKILLTREE_SPENT", [person.tree_points_spent(mas)]) + "\n"
				text += globals._report_text("SKILLTREE_FREE_POINTS", [person.tree_points_free(mas)])
				globals.connecttexttooltip(button, text)
				continue
			text += "[center]"+tr("MASTERY"+mas.to_upper()) + "[/center]\n"+tr("LVLBONUSPERPOINT")+":\n"
			text += build_passive_mastery_bonus_tooltip(masdata.passive) + '\n'
			if lv > 0:
				text += "[center]"+tr("LVLCURRENT")+":[/center]\n"
				text += build_passive_mastery_bonus_tooltip(masdata.passive, lv) + '\n'
			#add mastery tooltip
			var mastery_points_pools = get_mastery_pools(masdata)
			var invested_points = get_invested_mastery_points(mas, mastery_points_pools)
			var total_points = get_total_mastery_points(mas, invested_points)
			text += ("[center]"
				+
				tr("LVLTOTALPOINTS") + ": {color=yellow|%d}; " % [total_points]
				+
				tr("LVLINVESTED") + ": %d/%d" % [invested_points, variables.mastery_train_limit]
				+
				"[/center]\n\n"
				)
			globals.connecttexttooltip(button, text)
		else:
			if mas == selected_mastery:
				change_mastery = true
			continue
	if change_mastery:
		selected_mastery = tmp
	change_mastery(selected_mastery)
	for i in $MasteryPanel/Categories.get_children():
		i.get_node('Label').text = str(lv_sum[i.name])


var text
var text_1
func change_mastery(mas):
	_stop_tree_anim()
	selected_mastery = mas
	for node in $MasteryPanel/Categories2.get_children():
		if node.has_meta('mastery'):
			var cmastery = node.get_meta('mastery')
			node.pressed = (cmastery == selected_mastery)
	input_handler.ClearContainer($MasteryPanel/mastery/RowsViewport/VBoxContainer, ['HSeparator', 'container'])
	var masdata = Skilldata.masteries[mas]
	$MasteryPanel/mastery/Label.text = tr(masdata.name)
	$MasteryPanel/mastery/TextureRect.texture = images.get_background(masdata.background, true)
	match masdata.type:
		'combat':
			$MasteryPanel/AddPoint/TextureRect.texture = images.get_icon('mastery_point_combat')
		'spell':
			$MasteryPanel/AddPoint/TextureRect.texture = images.get_icon('mastery_point_magic')
	var lv = person.get_stat('mastery_' + mas)
	text = tr('ADD_MASTERY_CONFIRM')
	text_1 = tr("ADD_MASTERY_CONFIRM_UNIVERSAL")
	var is_tree = Skilldata.skill_trees.has(mas)
	set_tree_layout(is_tree)
	update_reset_button()
	if is_tree:
		text = tr('SKILLTREE_ADD_CONFIRM')
		text_1 = tr('SKILLTREE_ADD_CONFIRM_UNIVERSAL')
		show_skill_tree(mas)
	for lv_tmp in range(1, 0 if is_tree else masdata.maxlevel + 1):
		if lv_tmp > 1:
			input_handler.DuplicateContainerTemplate($MasteryPanel/mastery/RowsViewport/VBoxContainer, 'HSeparator')
		var panel = input_handler.DuplicateContainerTemplate($MasteryPanel/mastery/RowsViewport/VBoxContainer, 'container')
		panel.get_node('frame/lvl').text = input_handler.roman_number_converter(lv_tmp)
		if lv_tmp > lv:
			panel.modulate = Color(0.3, 0.3, 0.3, 0.72)
			panel.get_node('frame/lvl').self_modulate = Color(1.0, 1.0, 1.0, 0.8)
			panel.get_node('frame').self_modulate = Color(1.0, 1.0, 1.0, 0.0)
		else:
			panel.modulate = Color.white
			panel.get_node('frame/lvl').self_modulate = Color.white
		var key = 'level%d' % lv_tmp
		if !masdata.has(key):
			continue
		var lvdata = masdata[key]
		for s_id in lvdata.combat_skills:
			var sdata = Skilldata.get_template(s_id, person)
			var skill_icon = input_handler.DuplicateContainerTemplate(panel.get_node('container'), 'skill')
			skill_icon.get_node('icon').material = load("res://assets/masked_sprite.tres").duplicate(true)
			if lv_tmp <= lv:
				skill_icon.texture = images.get_icon('frame_skill_1')
			else:
				skill_icon.texture = images.get_icon('frame_skill')
			skill_icon.get_node('icon').texture = sdata.icon
			skill_icon.get_node('icon').material.set_shader_param('mask', images.get_icon('frame_skill_mask'))
			skill_icon.set_meta('display_only', true)
			if sdata.has('container'):
				globals.connecttexttooltip(skill_icon, tr(sdata.descript))
			else:
				globals.connectskilltooltip(skill_icon, s_id, person)
		for s_id in lvdata.explore_skills:
			var sdata = Skilldata.get_template(s_id, person)
			var skill_icon = input_handler.DuplicateContainerTemplate(panel.get_node('container'), 'skill')
			skill_icon.get_node('icon').material = load("res://assets/masked_sprite.tres").duplicate(true)
			if lv_tmp <= lv:
				skill_icon.texture = images.get_icon('frame_explore_1')
			else:
				skill_icon.texture = images.get_icon('frame_explore')
			skill_icon.get_node('icon').texture = sdata.icon
			skill_icon.get_node('icon').material.set_shader_param('mask', images.get_icon('frame_explore_mask'))
			skill_icon.set_meta('display_only', true)
			globals.connectskilltooltip(skill_icon, s_id, person)
		for tr_id in lvdata.traits:
			var trdata = Traitdata.traits[tr_id]
			var skill_icon = input_handler.DuplicateContainerTemplate(panel.get_node('container'), 'skill')
			skill_icon.get_node('icon').material = load("res://assets/masked_sprite.tres").duplicate(true)
			var frame_id = 'frame_trait'
			var frame_mask_id = 'frame_trait_mask'
			if trdata.has('tags') and trdata.tags.has('sex_action_unlock'):
				frame_id = 'frame_sex_skill'
				frame_mask_id = 'frame_sex_skill_mask'
			if lv_tmp <= lv:
				skill_icon.texture = images.get_icon(frame_id + '_1')
			else:
				skill_icon.texture = images.get_icon(frame_id)
			if trdata.icon is String:
				skill_icon.get_node('icon').texture = load(trdata.icon)
			else:
				skill_icon.get_node('icon').texture = trdata.icon
			skill_icon.get_node('icon').material.set_shader_param('mask', images.get_icon(frame_mask_id))
			globals.connecttexttooltip(skill_icon, tr(trdata.descript))
		for s_id in lvdata.action:
			var sdata = Skilldata.training_actions[s_id]
			var skill_icon = input_handler.DuplicateContainerTemplate(panel.get_node('container'), 'skill')
			skill_icon.get_node('icon').material = load("res://assets/masked_sprite.tres").duplicate(true)
			if lv_tmp <= lv:
				skill_icon.texture = images.get_icon('frame_train_1')
			else:
				skill_icon.texture = images.get_icon('frame_train')
			skill_icon.get_node('icon').texture = load(sdata.icon)
			skill_icon.get_node('icon').material.set_shader_param('mask', images.get_icon('frame_train_mask'))
			globals.connecttexttooltip(skill_icon, '[center]' + tr(sdata.name) + '[/center]\n' + tr(sdata.descript_mastery))
	if !is_tree:
		_fit_mastery_rows()
	var en_data = person.get_stat_value_data('mastery_%s_enable' % mas)
	if en_data.result:
		$MasteryPanel/blocked.visible = false
	else:
		$MasteryPanel/blocked.visible = true
		var src
		var src_val
		for rec in en_data.bonuses.set:
			if !rec.value:
				src = rec.src_type
				src_val = rec.src_value
				break
		$MasteryPanel/blocked/Label.text = tr('MASTERYBLOCKSRC') % globals.get_tr_src(src, src_val)
	
	$MasteryPanel/AddPoint.disabled = !person.can_upgrade_mastery(mas)
	$MasteryPanel/AddPoint2.disabled = !person.can_upgrade_mastery(mas, true)
	if popup_owner != null and is_instance_valid(popup_owner) and popup_owner.has_method("update_invest_buttons"):
		popup_owner.update_invest_buttons()

#skill tree page: tiers are the rows, a node sits in its editor column; links run from requirement to node
const TREE_TIER_COLUMN = 60
const TREE_LINK_SPACING = 5.0

#the shown tree's pieces by id, for the learn animations
var tree_buttons = {}
var tree_tiers = {}
var tree_separators = {}
var tree_centers = {}

func show_skill_tree(mas):
	var view = $MasteryPanel/mastery/RowsViewport/TreeView
	var tree = Skilldata.skill_trees[mas]
	input_handler.ClearContainer(view, ['tier', 'node', 'separator'])
	tree_buttons = {}
	tree_tiers = {}
	tree_separators = {}
	var area = $MasteryPanel/mastery/RowsViewport.rect_size
	var row_h = area.y / tree.tiers
	var cols = 1
	for node_id in tree.nodes:
		cols = max(cols, tree.nodes[node_id].col + 1)
	var col_w = (area.x - TREE_TIER_COLUMN) / cols
	var spent = person.tree_points_spent(mas)
	#open tiers are parted by the level separators of the old pages, and one more marks where the shade
	#over the locked tiers begins
	var shade_from = null
	for t in range(tree.tiers):
		var tier = input_handler.DuplicateContainerTemplate(view, 'tier')
		tier.rect_position = Vector2(0, row_h * t + (row_h - tier.rect_size.y) * 0.5)
		tier.get_node('lvl').text = input_handler.roman_number_converter(t + 1)
		var tier_open = spent >= tree.gate * t
		tier.modulate = Color.white if tier_open else Color(0.45, 0.45, 0.45)
		tree_tiers[t] = tier
		#the hidden ones are there for the animations that draw them in and out
		if t > 0:
			var separator = input_handler.DuplicateContainerTemplate(view, 'separator')
			separator.rect_size.x = area.x
			separator.rect_position = Vector2(0, row_h * t - separator.rect_size.y * 0.5)
			separator.visible = shade_from == null
			tree_separators[t] = separator
		if !tier_open and shade_from == null:
			shade_from = row_h * t
		tier.mouse_filter = Control.MOUSE_FILTER_STOP
		globals.connecttexttooltip(tier, globals._report_text("SKILLTREE_TIER", [input_handler.roman_number_converter(t + 1), tree.gate * t]))
	var centers = {}
	for node_id in tree.nodes:
		var node = tree.nodes[node_id]
		var button = input_handler.DuplicateContainerTemplate(view, 'node')
		centers[node_id] = Vector2(TREE_TIER_COLUMN + col_w * (node.col + 0.5), row_h * (node.tier + 0.42))
		button.rect_position = centers[node_id] - button.rect_size * 0.5
		button.set_meta('base_pos', button.rect_position)
		setup_tree_node(button, mas, node_id)
		button.connect('pressed', self, 'learn_tree_node', [node_id])
		tree_buttons[node_id] = button
	tree_centers = centers
	var links = []
	var half = view.get_node('node').rect_size * 0.5
	for node_id in tree.nodes:
		for rec in tree.nodes[node_id].req:
			if !centers.has(rec.node):
				continue
			#from the point of the required node's frame nearest to this node, to the point of this node's
			#frame nearest to it
			var from_round = tree_node_frame(tree.nodes[rec.node]) != 'frame_skill'
			var to_round = tree_node_frame(tree.nodes[node_id]) != 'frame_skill'
			var from = tree_frame_point(centers[rec.node], half, from_round, centers[node_id])
			var to = tree_frame_point(centers[node_id], half, to_round, centers[rec.node])
			#one line per required rank, side by side; each rank learned in the required node lights one
			var have = person.get_tree_rank(rec.node)
			var across = (to - from).normalized().tangent()
			for i in range(rec.rank):
				var shift = across * TREE_LINK_SPACING * (i - (rec.rank - 1) * 0.5)
				links.push_back([from + shift, to + shift, i < have, tree_link_key(rec.node, node_id, i)])
	view.set_links(links)
	#the tree's own points, which ranks cost; mastery points become them through the footer buttons
	var free = person.tree_points_free(mas)
	var free_label = $MasteryPanel/mastery/TreePoints
	free_label.text = globals._report_text("SKILLTREE_FREE_POINTS", [free])
	free_label.modulate = Color.white if free > 0 else Color(0.6, 0.6, 0.6)
	globals.connecttexttooltip(free_label, tr("SKILLTREE_FREE_POINTS_TIP"))
	#the shade covers the page down under its frame; its y is counted from the tree's top
	var shade = $MasteryPanel/mastery/TierShade
	if shade_from != null:
		shade_from += $MasteryPanel/mastery/RowsViewport.rect_position.y - shade.rect_position.y
	shade.set_shade_from(shade_from)


func setup_tree_node(button, mas, node_id):
	var node = Skilldata.skill_trees[mas].nodes[node_id]
	var rank = person.get_tree_rank(node_id)
	var check = person.tree_learn_check(mas, node_id)
	var frame = tree_node_frame(node)
	button.texture_normal = images.get_icon(frame + ('_1' if rank > 0 else ''))
	var icon = button.get_node('icon')
	icon.material = load("res://assets/masked_sprite.tres").duplicate(true)
	icon.material.set_shader_param('mask', images.get_icon(frame + '_mask'))
	icon.texture = tree_node_icon(mas, node)
	button.get_node('flash').texture = images.get_icon(frame + '_mask')
	button.get_node('rank').text = "%d/%d" % [rank, node.ranks]
	button.get_node('rank').visible = rank > 0 or check == ''
	#a node locked by tier, requirements or points still takes the click, to show what it lacks
	button.disabled = !(check in ['', 'tier', 'req', 'points'])
	if check == '' or rank > 0:
		button.modulate = Color.white
	else:
		button.modulate = Color(0.45, 0.45, 0.45)
	button.set_meta('tree_node', node_id)
	globals.connecttreenodetooltip(button, person, mas, node_id, icon.texture)


func tree_node_frame(node):
	var fx = node.fx
	if node.kind == 'passive':
		return 'frame_trait'
	if fx.has('explore'):
		return 'frame_explore'
	if fx.has('action'):
		return 'frame_train'
	if fx.has('trait'):
		return 'frame_sex_skill' if Traitdata.traits[fx.trait].tags.has('sex_action_unlock') else 'frame_trait'
	return 'frame_skill'


#the point of a node's frame nearest to `toward`: the square frame of a skill, a round one for the rest
func tree_frame_point(center, half, round_frame, toward):
	if round_frame:
		return center + (toward - center).normalized() * half.x
	return Vector2(clamp(toward.x, center.x - half.x, center.x + half.x), clamp(toward.y, center.y - half.y, center.y + half.y))


func tree_node_icon(mas, node):
	var fx = node.fx
	for key in ['skill', 'explore']:
		if fx.has(key) and Skilldata.Skilllist.has(fx[key]):
			return input_handler.loadimage(Skilldata.Skilllist[fx[key]].icon, 'icons')
	if node.icon != '':
		return load(node.icon)
	if fx.has('trait'):
		var trait_icon = Traitdata.traits[fx.trait].icon
		return load(trait_icon) if trait_icon is String else trait_icon
	return images.get_icon(Skilldata.masteries[mas].icon)


func tree_link_key(req_node, node_id, index):
	return "%s>%s>%d" % [req_node, node_id, index]


func learn_tree_node(node_id):
	var check = person.tree_learn_check(selected_mastery, node_id)
	if check != '':
		if check in ['tier', 'req', 'points']:
			play_tree_deny(node_id)
		return
	var before = tree_state()
	if !person.learn_tree_node(selected_mastery, node_id):
		return
	input_handler.PlaySound("itemget2")
	build_mastery_cat()
	_update_popup_footer()
	var button = tree_buttons.get(node_id)
	if button != null:
		globals.refreshtreenodetooltip(button, person, selected_mastery, node_id, button.get_node('icon').texture)
	play_tree_learn(node_id, before)


#one Reset for the whole page: every skill tree gives its bought points back
func reset_trees_prompt():
	input_handler.get_spec_node(input_handler.NODE_YESNOPANEL, [self, 'reset_trees', tr("SKILLTREE_RESET_CONFIRM")])


func reset_trees():
	var before = tree_state() if Skilldata.skill_trees.has(selected_mastery) else null
	for school in Skilldata.skill_trees:
		person.reset_tree(school)
	build_mastery_cat()
	_update_popup_footer()
	if before != null:
		play_tree_reset(before)


#Learn animations of the tree page (the "Bright" set of the mockup). learn_tree_node and reset_trees rebuild
#the page at once, then these play from a snapshot of the state before onto the new buttons. A rebuild drops
#whatever is still running, so the next click simply starts its own.

const TREE_DIM = Color(0.45, 0.45, 0.45)
const TREE_FLASH = Color(1, 0.92, 0.68, 0.9)
const TREE_FLASH_OUT = Color(1, 0.92, 0.68, 0)
#the rank number's gold font pushed to white
const TREE_RANK_WHITE = Color(1.03, 1.14, 2.0)
const TREE_TIER_GLOW = Color(2.0, 1.9, 1.5)
const TREE_DENY_RED = Color(1.6, 0.55, 0.45)
const TREE_DENY_TIER = Color(1.3, 0.45, 0.38)
const TREE_DENY_POINTS = Color(1.35, 0.55, 0.5)

#footer counters touched by the animations, put back when they stop
var tree_anim_footer = []


func tree_state():
	var tree = Skilldata.skill_trees[selected_mastery]
	var res = {ranks = {}, open = {}, locked = null, points = {},
		shade = $MasteryPanel/mastery/TierShade.shade_from}
	for node_id in tree.nodes:
		var rank = person.get_tree_rank(node_id)
		res.ranks[node_id] = rank
		if rank > 0 or person.tree_learn_check(selected_mastery, node_id) == '':
			res.open[node_id] = true
	var spent = person.tree_points_spent(selected_mastery)
	for t in range(tree.tiers):
		if spent < tree.gate * t:
			res.locked = t
			break
	for pool in ['combat', 'magic', 'universal']:
		res.points[pool] = person.get_stat('mastery_point_' + pool)
	return res


func play_tree_learn(node_id, before):
	var button = tree_buttons.get(node_id)
	if button == null:
		return
	var now = tree_state()
	var rank = now.ranks[node_id]
	var one = Vector2.ONE
	_keys(button, 'rect_scale', [[0, one], [0.3, one * 0.9], [0.7, one * 1.08], [1, one]], 0, 260)
	if rank == 1:
		_keys(button.get_node('flash'), 'modulate', [[0, TREE_FLASH_OUT], [0.25, TREE_FLASH], [1, TREE_FLASH_OUT]], 90, 300)
	var ring = button.get_node('ring')
	ring.texture = button.texture_normal
	ring.self_modulate = Color.white
	_keys(ring, 'modulate', [[0, Color(1, 1, 1, 0.9)], [1, Color(1, 1, 1, 0)]], 60, 500, Tween.TRANS_CUBIC)
	_keys(ring, 'rect_scale', [[0, one], [1, one * 1.55]], 60, 500, Tween.TRANS_CUBIC)
	$MasteryPanel/mastery/RowsViewport/TreeFx.add_sparks(tree_centers[node_id], 80)
	var rank_label = button.get_node('rank')
	_keys(rank_label, 'rect_scale', [[0, one * 1.6], [1, one]], 120, 300, Tween.TRANS_BACK)
	_keys(rank_label, 'self_modulate', [[0, TREE_RANK_WHITE], [1, Color.white]], 120, 300)
	for pool in now.points:
		if now.points[pool] < before.points[pool]:
			var counter = _footer_points(pool)
			if counter != null:
				_keys(counter, 'rect_scale', [[0, one], [0.35, one * 1.18], [1, one]], 0, 300)
	#this rank's line in every link where the node is the requirement
	var view = $MasteryPanel/mastery/RowsViewport/TreeView
	var nodes = Skilldata.skill_trees[selected_mastery].nodes
	for other in nodes:
		for rec in nodes[other].req:
			if rec.node == node_id and rank <= rec.rank:
				var key = tree_link_key(node_id, other, rank - 1)
				view.play(key, 'fill', 220, 350)
				view.play_comet(key, 220, 350)
	var crossed = before.locked != now.locked
	if crossed:
		_play_tier_open(before, now)
	_play_opened(before, now, node_id, crossed, 560)
	var free_label = $MasteryPanel/mastery/TreePoints
	_keys(free_label, 'rect_scale', [[0, one], [0.35, one * 1.12], [1, one]], 0, 300)


#nodes the change made learnable light up one after another; those of a tier that just opened wait for it
func _play_opened(before, now, skip_id, crossed, delay_from):
	var nodes = Skilldata.skill_trees[selected_mastery].nodes
	var one = Vector2.ONE
	var index = 0
	for other in nodes:
		if other == skip_id or before.open.has(other) or !now.open.has(other):
			continue
		var delay = 700 + index * 60 if crossed and nodes[other].tier == before.locked else delay_from + index * 70
		var opened = tree_buttons.get(other)
		if opened != null:
			_keys(opened, 'modulate', [[0, TREE_DIM], [0.6, Color(1.25, 1.25, 1.25)], [1, Color.white]], delay, 300)
			_keys(opened, 'rect_scale', [[0, one * 0.92], [0.6, one * 1.05], [1, one]], delay, 300)
		index += 1


#a mastery point put into the shown tree from the footer (CharacterProgressionPopup): the tree gets
#Skilldata.TREE_POINTS_PER_LEVEL points to spend
func invest_point(pool):
	if person == null or active_tab != 'masteries' or !person.can_invest_tree_point(selected_mastery, pool):
		return
	var before = tree_state()
	person.invest_tree_point(selected_mastery, pool)
	input_handler.PlaySound("button_click")
	build_mastery_cat()
	_update_popup_footer()
	play_tree_invest(before)


func play_tree_invest(before):
	var now = tree_state()
	var one = Vector2.ONE
	for pool in now.points:
		if now.points[pool] < before.points[pool]:
			var counter = _footer_points(pool)
			if counter != null:
				_keys(counter, 'rect_scale', [[0, one], [0.35, one * 1.18], [1, one]], 0, 300)
	var free_label = $MasteryPanel/mastery/TreePoints
	_keys(free_label, 'rect_scale', [[0, one], [0.35, one * 1.3], [1, one]], 0, 360, Tween.TRANS_BACK)
	_keys(free_label, 'modulate', [[0, TREE_TIER_GLOW], [1, Color.white]], 0, 500)
	_play_opened(before, now, '', false, 150)


#the shade slides down off the tier, its line draws in and its numeral lights up
func _play_tier_open(before, now):
	_slide_shade(before.shade, now.shade, 300, 550)
	for t in tree_separators:
		var shown = now.locked == null or t <= now.locked
		var was = before.locked == null or t <= before.locked
		if shown and !was:
			_keys(tree_separators[t], 'rect_scale', [[0, Vector2(0, 1)], [1, Vector2.ONE]], 450, 400, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	var tier = tree_tiers.get(before.locked)
	if tier != null:
		_keys(tier, 'modulate', [[0, TREE_DIM], [0.4, TREE_TIER_GLOW], [1, Color.white]], 450, 500)
		_keys(tier, 'rect_scale', [[0, Vector2.ONE], [0.4, Vector2.ONE * 1.25], [1, Vector2.ONE]], 450, 500)


#a node that cannot be learned shakes, and what it lacks flashes red: its tier numeral, each required node
#short of its rank with that link's unlit lines, the point counters
func play_tree_deny(node_id):
	var button = tree_buttons.get(node_id)
	if button == null:
		return
	var mas = selected_mastery
	var tree = Skilldata.skill_trees[mas]
	var node = tree.nodes[node_id]
	var base = button.get_meta('base_pos')
	var shake = []
	for rec in [[0, 0], [0.25, -5], [0.5, 5], [0.75, -3], [1, 0]]:
		shake.push_back([rec[0], base + Vector2(rec[1], 0)])
	_keys(button, 'rect_position', shake, 0, 320, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	var tier = tree_tiers.get(node.tier)
	if tier != null and person.tree_points_spent(mas) < tree.gate * node.tier:
		_keys(tier, 'modulate', [[0, TREE_DIM], [0.3, TREE_DENY_TIER], [1, TREE_DIM]], 0, 600)
	var view = $MasteryPanel/mastery/RowsViewport/TreeView
	for rec in node.req:
		var have = person.get_tree_rank(rec.node)
		var req_button = tree_buttons.get(rec.node)
		if have >= rec.rank or req_button == null:
			continue
		var ring = req_button.get_node('ring')
		ring.texture = images.get_icon(tree_node_frame(tree.nodes[rec.node]))
		#the ring sits in its node's dim modulate, so the red is lifted to come out the same
		var dim = req_button.modulate
		ring.self_modulate = Color(TREE_DENY_RED.r / dim.r, TREE_DENY_RED.g / dim.g, TREE_DENY_RED.b / dim.b)
		_keys(ring, 'modulate', [[0, Color(1, 1, 1, 0)], [0.3, Color.white], [1, Color(1, 1, 1, 0)]], 0, 600)
		_keys(ring, 'rect_scale', [[0, Vector2.ONE], [0.3, Vector2.ONE * 1.12], [1, Vector2.ONE]], 0, 600)
		for i in range(have, rec.rank):
			view.play(tree_link_key(rec.node, node_id, i), 'deny', 0, 600)
	#no points left in the tree: its counter flashes red, and a mastery point that could go in pops as the hint
	if person.tree_points_free(mas) <= 0:
		var free_label = $MasteryPanel/mastery/TreePoints
		_keys(free_label, 'modulate', [[0, free_label.modulate], [0.3, TREE_DENY_POINTS], [1, free_label.modulate]], 0, 600)
		_keys(free_label, 'rect_scale', [[0, Vector2.ONE], [0.3, Vector2.ONE * 1.12], [1, Vector2.ONE]], 0, 320)
		for pool in ['combat', 'magic', 'universal']:
			var counter = _footer_points(pool)
			if counter != null and person.can_invest_tree_point(mas, pool):
				_keys(counter, 'rect_scale', [[0, Vector2.ONE], [0.35, Vector2.ONE * 1.25], [1, Vector2.ONE]], 150, 400, Tween.TRANS_BACK)


#learned nodes flicker out from the bottom up, their lines run back, the extra tier lines fold and the shade
#comes back up
func play_tree_reset(before):
	var learned = []
	for node_id in before.ranks:
		if before.ranks[node_id] > 0 and tree_buttons.has(node_id):
			learned.push_back(node_id)
	learned.sort_custom(self, '_lower_on_page')
	for i in range(learned.size()):
		var button = tree_buttons[learned[i]]
		var rest = button.modulate
		_keys(button, 'modulate', [[0, Color(rest.r * 1.4, rest.g * 1.4, rest.b * 1.4)], [1, rest]], i * 30, 260)
	var view = $MasteryPanel/mastery/RowsViewport/TreeView
	var nodes = Skilldata.skill_trees[selected_mastery].nodes
	for node_id in nodes:
		for rec in nodes[node_id].req:
			for i in range(min(before.ranks.get(rec.node, 0), rec.rank)):
				view.play(tree_link_key(rec.node, node_id, i), 'unfill', 0, 260)
	var tween = $MasteryPanel/TreeTween
	for t in tree_separators:
		var separator = tree_separators[t]
		var was = before.locked == null or t <= before.locked
		if was and !separator.visible:
			separator.visible = true
			_keys(separator, 'rect_scale', [[0, Vector2.ONE], [1, Vector2(0, 1)]], 0, 300, Tween.TRANS_QUAD, Tween.EASE_IN)
			tween.interpolate_callback(separator, 0.3, 'hide')
	_slide_shade(before.shade, $MasteryPanel/mastery/TierShade.shade_from, 80, 420)
	tween.start()


func _lower_on_page(a, b):
	return tree_centers[a].y > tree_centers[b].y


func _slide_shade(from, to, delay_ms, dur_ms):
	var shade = $MasteryPanel/mastery/TierShade
	var tween = $MasteryPanel/TreeTween
	tween.remove(shade)
	var start = shade.off_page_y() if from == null else from
	var end = shade.off_page_y() if to == null else to
	shade.set_shade_from(start)
	tween.interpolate_method(shade, 'set_shade_from', start, end, dur_ms / 1000.0, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT, delay_ms / 1000.0)
	if to == null:
		tween.interpolate_callback(shade, (delay_ms + dur_ms) / 1000.0, 'set_shade_from')
	tween.start()


#a property through keyframes [[offset 0..1, value], ...]; the first value is set at once, so a delayed
#animation already shows its start
func _keys(obj, prop, frames, delay_ms, dur_ms, trans = Tween.TRANS_QUAD, easing = Tween.EASE_OUT):
	var tween = $MasteryPanel/TreeTween
	tween.remove(obj, prop)
	obj.set(prop, frames[0][1])
	for i in range(1, frames.size()):
		var a = frames[i - 1]
		var b = frames[i]
		tween.interpolate_property(obj, prop, a[1], b[1], (b[0] - a[0]) * dur_ms / 1000.0, trans, easing, (delay_ms + a[0] * dur_ms) / 1000.0)
	tween.start()


func _footer_points(pool):
	if popup_owner == null or !is_instance_valid(popup_owner) or !popup_owner.has_method('get_footer_points'):
		return null
	var counter = popup_owner.get_footer_points(pool)
	if counter == null:
		return null
	if !tree_anim_footer.has(counter):
		if !counter.has_meta('base_pos'):
			counter.set_meta('base_pos', counter.rect_position)
		counter.rect_pivot_offset = counter.rect_size * 0.5
		tree_anim_footer.push_back(counter)
	return counter


func _stop_tree_anim():
	var tween = $MasteryPanel/TreeTween
	tween.stop_all()
	tween.remove_all()
	for counter in tree_anim_footer:
		if is_instance_valid(counter):
			counter.rect_scale = Vector2.ONE
			counter.modulate = Color.white
			counter.rect_position = counter.get_meta('base_pos')
	tree_anim_footer.clear()
	$MasteryPanel/mastery/RowsViewport/TreeView.stop_fx()
	$MasteryPanel/mastery/RowsViewport/TreeFx.stop()
	#and whatever a school switch left half way
	$MasteryPanel/mastery/OldBackground.hide()
	for path in ['RowsViewport', 'TierShade', 'Label']:
		get_node('MasteryPanel/mastery/' + path).modulate = Color.white
	$MasteryPanel/mastery/RowsViewport/TreeView.rect_position = Vector2.ZERO
	$MasteryPanel/mastery/RowsViewport/VBoxContainer.rect_position.x = 0
	$MasteryPanel/mastery/TreePoints.rect_scale = Vector2.ONE


func update_reset_button():
	var spent = false
	for school in Skilldata.skill_trees:
		if person.tree_points_spent(school) > 0:
			spent = true
			break
	$MasteryPanel/ResetTrees.disabled = !spent


#a tree is learned by clicking its nodes: its page has no Upgrade buttons and the tree takes their room.
#Masteries still on levels keep them
const MASTERY_BOTTOM_LEVELS = -113
const MASTERY_BOTTOM_TREE = -12

func set_tree_layout(is_tree):
	$MasteryPanel/mastery/RowsViewport/VBoxContainer.visible = !is_tree
	$MasteryPanel/mastery/RowsViewport/TreeView.visible = is_tree
	$MasteryPanel/mastery/TierShade.visible = is_tree
	$MasteryPanel/mastery/TreePoints.visible = is_tree
	for node_name in ['AddPoint', 'AddPoint2', 'TextureRect4']:
		get_node('MasteryPanel/' + node_name).visible = !is_tree
	var bottom = MASTERY_BOTTOM_TREE if is_tree else MASTERY_BOTTOM_LEVELS
	$MasteryPanel/mastery.margin_bottom = bottom
	$MasteryPanel/blocked.margin_bottom = bottom


func _fit_mastery_rows():
	var viewport = $MasteryPanel/mastery/RowsViewport
	var list = viewport.get_node("VBoxContainer")
	list.set("custom_constants/separation", 0)
	var rows = []
	var separators = []
	for child in list.get_children():
		if !child.visible:
			continue
		if child.has_node("frame") and child.has_node("container"):
			rows.append(child)
		elif child is HSeparator:
			separators.append(child)
	if rows.empty():
		return
	var separator_height = 4
	for separator in separators:
		separator.rect_min_size.y = separator_height
	var available_height = viewport.rect_size.y
	if available_height <= 0:
		available_height = $MasteryPanel/mastery.rect_size.y - viewport.margin_top + viewport.margin_bottom
	var available_row_space = int(available_height) - separators.size() * separator_height
	var row_space = max(available_row_space, rows.size())
	var base_height = int(floor(float(row_space) / rows.size()))
	var remainder = row_space - base_height * rows.size()
	for index in range(rows.size()):
		var row_height = base_height + (1 if index < remainder else 0)
		_set_mastery_row_height(rows[index], row_height)
	list.rect_position.y = 0


func _set_mastery_row_height(row, row_height):
	row.rect_min_size.y = row_height
	var content_height = 68
	var top = floor((row_height - content_height) * 0.5)
	var frame = row.get_node("frame")
	frame.margin_top = top
	frame.margin_bottom = top + content_height
	var content = row.get_node("container")
	content.margin_top = top
	content.margin_bottom = top + content_height

func add_mastery_prompt():
	input_handler.get_spec_node(input_handler.NODE_YESNOPANEL, [self, 'add_mastery', text])


func add_mastery():
	person.upgrade_mastery(selected_mastery)
	build_mastery_cat()
	var args = {}
	args["mastery"] = selected_mastery
	args["person"] = person
	input_handler.play_animation("mastery_aquired", args)
	_update_popup_footer()


func add_mastery_prompt_1():
	input_handler.get_spec_node(input_handler.NODE_YESNOPANEL, [self, 'add_mastery_1', text_1])


func add_mastery_1():
	person.upgrade_mastery(selected_mastery, true)
	build_mastery_cat()
	var args = {}
	args["mastery"] = selected_mastery
	args["person"] = person
	input_handler.play_animation("mastery_aquired", args)
	_update_popup_footer()


func _restore_popup_window():
	if popup_owner == null or !is_instance_valid(popup_owner) or !popup_owner.visible:
		return
	if !gui_controller.windows_opened.has(popup_owner):
		gui_controller.windows_opened.append(popup_owner)


func _update_popup_footer():
	if popup_owner != null and popup_owner.has_method("update_footer"):
		popup_owner.update_footer()
