extends tooltip_main

const CHARGE_ICONS = {
	chg_strength = preload("res://assets/images/gui/gui icons/icon_physics.png"),
	chg_dexterity = preload("res://assets/images/iconstraits/l_hand2.png"),
	chg_persuasion = preload("res://assets/images/iconstraits/l_communicative.png"),
	chg_wisdom = preload("res://assets/images/gui/gui icons/icon_wits.png"),
}

export var show_charges = true
var person

func _init():
	init_timer = 0.01

func showup(node, t_person):
	if _setup(node):
		person = t_person


func update():
	if person != null:
		$exp.text = str(floor(person.get_stat('base_exp')))
#		$productivity/Label.text = str(person.get_stat('productivity')) + "%"
		var text = "[center]" + person.get_full_name() + "[/center]"
		input_handler.ClearContainer($TextureRect/professions)
		if person.get_prof_number() > 5:
			$TextureRect/professions.columns = 10
			$TextureRect/professions/Button.rect_min_size = Vector2(45,45)
			$TextureRect/professions/Button/ProfIcon.rect_size = Vector2(34,34)
			$TextureRect/professions/Button/Label.hide()
		else:
			$TextureRect/professions.columns = 5
			$TextureRect/professions/Button.rect_min_size = Vector2(90,90)
			$TextureRect/professions/Button/ProfIcon.rect_size = Vector2(78,78)
#			$TextureRect/professions/Button/Label.show()

		for i in person.get_professions():
			var newnode = input_handler.DuplicateContainerTemplate($TextureRect/professions)
			var prof = classesdata.professions[i]
			var name = ResourceScripts.descriptions.get_class_name(prof, person)
			newnode.get_node("Label").text = name
			newnode.get_node("ProfIcon").texture = prof.icon
		globals.build_attrs_for_char(self, person)
		$RichTextLabel.bbcode_text = text

		for i in ['hp','mp','lust']:
			get_node("base_stats/"+ i ).max_value = person.get_stat(i+'max')
			get_node("base_stats/"+ i ).value = person.get_stat(i)
			get_node("base_stats/"+ i + '/Label').text = str(floor(person.get_stat(i))) + "/" + str(floor(person.get_stat(i+'max')))
		get_node("base_stats/lust").visible = person.has_lust_meter()
		
		var slavename = "CHARTYPE" + person.get_stat('slave_class').to_upper()
		if person.get_stat('sex') != 'male':
			slavename += "F"
		text = tr('TYPE_LABEL' + ': ' + "[color=yellow]") + person.translate(slavename) + "[/color]\n"
		if person.is_players_character == true:
			var task_id = person.get_work()
			var occupation = ""
			#'travel' is a work value like any other - ch_leveling.remove_from_task guards on it -
			#but it never gets an entry in tasks_progresses, and indexing it threw and took the rest
			#of the tooltip with it. Anyone on the road was hovered to a half-built card.
			if task_id == 'travel':
				occupation = tr("TASKTRAVEL")
			elif ResourceScripts.game_res.tasks_progresses.has(task_id):
				occupation = tr(ResourceScripts.game_res.tasks_progresses[task_id].name)
			if occupation == "":
				occupation = "Occupation: None"
			text += occupation + "\n"

		$growth.text = ResourceScripts.descriptions.factor_descripts[int(floor(person.get_stat('growth_factor')))]
		$growth.set("custom_colors/font_color", variables.hexcolordict['factor'+str(int(floor(person.get_stat('growth_factor'))))])
		for i in ['physics','wits','charm']:
			var color = set_color(person.get_stat(i+"_bonus"))
			get_node(i).text = globals.base_stat_value_text(person, i)
			get_node(i).set("custom_colors/font_color", color)
			get_node(i+'2').text = globals.base_stat_cap_text(person, i)
			get_node(i+'2').set("custom_colors/font_color", color)

		text = "[center]" + statdata.statdata.productivity.name + "[/center]\n" + statdata.statdata.productivity.descript + "\nTotal Productivity: " + str(floor(person.get_stat('productivity')))
		for i in variables.productivity_mods:
			if person.get_stat(i) > 1:
				text += "\n{color=green|" + str(round(person.get_stat(i)*100)) + " - " + statdata.statdata[i].name + "}"
			elif person.get_stat(i) < 1:
				text += "\n{color=red|" + str(round(person.get_stat(i)*100)) + " - " + statdata.statdata[i].name + "}"
			else:
				text += "\n" + str(round(person.get_stat(i)*100)) + " - " + statdata.statdata[i].name
#		globals.connecttexttooltip($productivity, globals.TextEncoder(text))
		
		globals.build_buffs_for_char(person, $buffscontainer, 'mansion')
		globals.ensure_trait_templates($traitscontainer, 44)
		globals.build_traitlist_for_char(person, $traitscontainer)
		#idk about showing buffs here - where this scene is shown anyway? 
		input_handler.GetTweenNode(self).stop_all()
		self.modulate.a = 1
#		show()
		_build_charges()
		_place_tooltip(input_handler.get_real_global_rect(parentnode, true))
		set_process(true)
		for i in $factors.get_children():
			if person == ResourceScripts.game_party.get_master() && i.name in ["tame_factor", "authority_factor"]:
				i.hide()
			else:
				i.show()
			if i.name in ['base_exp']:
				# i.get_node("Label").text = str(floor(person.get_stat(i.name)))
				continue
			if input_handler.globalsettings.factors_as_words:
				i.get_node("Label").text = ResourceScripts.descriptions.factor_descripts[int(floor(person.get_stat(i.name)))]
				i.get_node("Label").set("custom_colors/font_color", variables.hexcolordict['factor'+str(int(floor(person.get_stat(i.name))))]) 
			else:
				i.get_node("Label").text = str(floor(person.get_stat(i.name)))
				i.get_node("Label").set("custom_colors/font_color", variables.hexcolordict['factor'+str(int(floor(person.get_stat(i.name))))])
	else:
		hide()
	emit_signal("update_completed")


func _build_charges():
	var rows = $Charges/Margin/Rows
	input_handler.ClearContainer(rows, ["Row", "Rule"])
	if !show_charges:
		$Charges.hide()
		return
	var has_rows = false
	for stat in CHARGE_ICONS:
		var capacity = int(person.get_stat(stat + "_max"))
		if capacity <= 0:
			continue
		# The character stores spent charges, while the tooltip shows what's left.
		var remaining = max(0, capacity - int(person.get_stat(stat)))
		if has_rows:
			input_handler.DuplicateContainerTemplate(rows, "Rule")
		var row = input_handler.DuplicateContainerTemplate(rows, "Row")
		row.get_node("Icon").texture = CHARGE_ICONS[stat]
		row.get_node("Title").text = globals.get_stat_name(stat)
		row.get_node("Value").text = "%d/%d" % [remaining, capacity]
		if remaining == 0:
			row.get_node("Value").add_color_override("font_color", Color(variables.hexcolordict.red))
			row.get_node("Icon").self_modulate.a = 0.5
		has_rows = true
	$Charges.visible = has_rows
	$Charges.rect_size = $Charges.get_combined_minimum_size()


func _place_tooltip(anchor):
	var screen = get_viewport().get_visible_rect().size
	var left = anchor.position.x - 10
	var right = screen.x - anchor.end.x - 10
	var width = rect_size.x
	# Wide selection rows only leave room for the card on either side.
	var above = $Charges.visible and max(left, right) < width + $Charges.rect_size.x
	if $Charges.visible and !above:
		width += $Charges.rect_size.x
	var flip = right < width and left > right
	var x = left - rect_size.x if flip else anchor.end.x + 10
	# The buffs and traits extend below the card.
	var y = min(anchor.position.y, screen.y - rect_size.y - 125)
	if above:
		$Charges.rect_position = Vector2(rect_size.x - $Charges.rect_size.x, -$Charges.rect_size.y)
		y = max(y, $Charges.rect_size.y)
	else:
		$Charges.rect_position = Vector2(-$Charges.rect_size.x if flip else rect_size.x, 0)
	set_global_position(Vector2(clamp(x, 0, screen.x - rect_size.x), max(0, y)))


func set_color(value):
	var color = Color(0.87,0.87,0.87,1)
	if value > 0:
		color = Color(0.31,0.99,0.51,1)
	elif value < 0:
		color = Color(0.99,0.31,0.36,1)
	return color
