extends Panel


onready var Info = $ExploreSlaveInfoModule
onready var SummaryModule = $ExploreSlaveSummaryModule
onready var BodyModule = $SlaveBodyModule
onready var traitlist = $ScrollContainer/HBoxContainer
onready var traitlist2 = $ScrollContainer2/HBoxContainer
var submodules = []
var from_dialogue = false

var selected_char
var pending_sale

func _ready():
	gui_controller.add_close_button(self)
	$PurchaseButton.connect("pressed", self, "hire_sell")
	var base_stats_container = SummaryModule.get_node("VBoxContainer2/TextureRect2")
	for i in SummaryModule.get_node("base_stats").get_children():
		globals.connecttexttooltip(i, statdata.statdata[i.name].descript)
	for i in SummaryModule.get_node("factors").get_children():
		globals.connecttexttooltip(i, statdata.statdata[i.name].descript)
	globals.connecttexttooltip(SummaryModule.get_node("VBoxContainer2/TextureRect2/Exp"), statdata.statdata["base_exp"].descript)
	SummaryModule.get_node("VBoxContainer2/TextureRect4/NextClassExp").hint_tooltip = tr("NEXTCLASSEXP")# + str(person.get_next_class_exp())
	input_handler.connect('PortraitUpdate', self, 'refresh_portrait')

	for i in base_stats_container.get_children():
		if i.name == "Exp":
			continue
		globals.connecttexttooltip(i, statdata.statdata[i.name].descript)
	input_handler.register_btn_source('slave_info_close_button', self, 'tut_get_close_button')

func tut_get_close_button():
	return $CloseButton


func update_purchase_btn():
	var city = gui_controller.exploration_city
	$PurchaseButton/Label.text = tr(city.hiremode.to_upper() + "_LABEL")
	if city.hiremode == "sell" and city.person_to_hire != null and city.is_subordinate(city.person_to_hire):
		$PurchaseButton/Label.text = tr("SLAVE_MARKET_RELINQUISH")
	if city.hiremode == "sell":
		$PurchaseButton.disabled = !ResourceScripts.slave_quests.can_sell(city.person_to_hire)
	else:
		$PurchaseButton.disabled = ((gui_controller.exploration_city.person_to_hire.calculate_price(true)) > ResourceScripts.game_res.money)


func hire_sell():
	if gui_controller.exploration_city.hiremode == "hire":
		hire_character()
	else:
		sell_slave()


func refresh_portrait(): #see CharInfoMainModule - swap the picture, do not redraw the screen
	if !is_visible_in_tree() or selected_char == null:
		return
	SummaryModule.get_node('Portrait').texture = selected_char.get_icon()


func show_summary(person = selected_char):
	if !is_visible_in_tree():
		return
	selected_char = person
	if !from_dialogue:
		$PurchaseButton.visible = true
		$Price.visible = true
		$TextureRect.visible = true
		if gui_controller.exploration_city.hiremode == "sell":
			$Price.text = str(gui_controller.exploration_city.market_sale_price(person))
			$ExploreSlaveInfoModule/Panel/obedlabel.visible = true
		else:
			$Price.text = str(round(person.calculate_price(true)))
			$ExploreSlaveInfoModule/Panel/obedlabel.visible = false
		update_purchase_btn()
	else:
		$PurchaseButton.visible = false
		$Price.visible = false
		$TextureRect.visible = false
#	get_parent().submodules.append(self)
	# input_handler.ClearContainer(BodyModule.get_node("professions"))
	globals.build_attrs_for_char($ExploreSlaveSummaryModule, person)
	SummaryModule.get_node("Name/name").text = person.get_short_name()
	SummaryModule.get_node("VBoxContainer2/TextureRect3/BaseExp").text = str(floor(person.get_stat("base_exp")))
	SummaryModule.get_node("VBoxContainer2/TextureRect4/NextClassExp").text = str(person.get_next_class_exp())

	for i in SummaryModule.get_node("base_stats").get_children():
		i.max_value = person.get_stat(i.name+'max')
		if i.name == 'lust': 
			i.visible = person.has_lust_meter()
		i.value = person.get_stat(i.name)
		i.get_node("Label").text = str(floor(i.value)) + "/" + str(floor(i.max_value))
	
	for i in SummaryModule.get_node("factors").get_children():
		# if i.name in ['food_consumption', 'base_exp']:
		if i.name in ['base_exp', 'food_consumption']:
			# i.get_node("Label").text = str(floor(person.get_stat(i.name)))
			continue
		if input_handler.globalsettings.factors_as_words:
			i.get_node("Label").text = ResourceScripts.descriptions.factor_descripts[int(floor(person.get_stat(i.name)))]
			i.get_node("Label").set("custom_colors/font_color", variables.hexcolordict['factor'+str(int(floor(person.get_stat(i.name))))])
		else:
			i.get_node("Label").text = str(floor(person.get_stat(i.name)))
			i.get_node("Label").set("custom_colors/font_color", Color(1,1,1))
	
	for i in ['physics','wits','charm','sexuals']:
		var color = set_color(person.get_stat(i+'_bonus'))
		SummaryModule.get_node("VBoxContainer2/TextureRect3/" + i).set("custom_colors/font_color", color)
		SummaryModule.get_node("VBoxContainer2/TextureRect3/" + i).text = globals.base_stat_value_text(person, i)
		SummaryModule.get_node("VBoxContainer2/TextureRect4/" + i + '2').text = globals.base_stat_cap_text(person, i)
	
	# $factors/base_exp/Label.hint_tooltip = tr("NEXTCLASSEXP") + str(person.get_next_class_exp())
	# for i in person.xp_module.professions:
	# 	var newnode = input_handler.DuplicateContainerTemplate(BodyModule.get_node("professions"))
	# 	var prof = classesdata.professions[i]
	# 	var name = ResourceScripts.descriptions.get_class_name(prof, person)
	# 	newnode.get_node("Label").text = name
	# 	newnode.get_node("TextureRect").rect_size = Vector2(86,86)
	# 	newnode.get_node("TextureRect").texture = prof.icon
	# 	var temptext = "[center]"+ResourceScripts.descriptions.get_class_name(prof,person) + "[/center]\n"+ResourceScripts.descriptions.get_class_bonuses(person, prof) + ResourceScripts.descriptions.get_class_traits(person, prof)
	# 	temptext += "\n\n{color=aqua|" + tr("CLASSRIGHTCLICKDETAILS") + "}"
	# 	globals.connecttexttooltip(newnode, temptext)
	Info.update(person, from_dialogue)
	BodyModule.update(person)
	update_traitlist(person)


func update_traitlist(person):
	globals.build_traitlist_for_char(person, traitlist)
	globals.build_training_traitlist(person, traitlist2)



func set_color(value):
	var color = Color(0.98,0.88,0.51,1)
	if value > 0:
		color = Color(0.31,0.99,0.51,1)
	elif value < 0:
		color = Color(0.99,0.31,0.36,1)
	return color


func _on_Button_pressed():
	# var person = get_parent().person_to_hire
	for i in get_parent().submodules:
		print(i.name)


func hire_character():
	input_handler.active_location = ResourceScripts.world_gen.get_location_from_code(gui_controller.exploration_city.selected_location)
	var person = gui_controller.exploration_city.person_to_hire
	#Running out of beds no longer refuses the purchase - the bed count is what the household
	#pays for later, not a gate on acquiring somebody. Whoever has nowhere to sleep is housed
	#by autohouse_character when a bed frees up, and until then pays the slept_rough penalty.
	if ResourceScripts.game_res.money < person.calculate_price(true):
		input_handler.SystemMessage("Not enough money")
		return
	ResourceScripts.game_res.money -= person.calculate_price(true)
	input_handler.PlaySound("money_spend")
	ResourceScripts.slave_quests.mark_bought(person)
	person.set_stat('is_hirable', false)
	person.recruit() #ResourceScripts.game_party.add_slave(person)
	person.travel.location = gui_controller.exploration_city.selected_location
	person.remove_from_task()
	hide()

	if input_handler.scene_characters.has(person):
		input_handler.scene_characters.erase(person)
		input_handler.get_spec_node(input_handler.NODE_DIALOGUE).update_scene_characters()

	if input_handler.active_faction.has('slaves'):
		input_handler.active_faction.slaves.erase(person.id)
	if gui_controller.exploration_city.active_faction.slaves.has(person.id):
		gui_controller.exploration_city.active_faction.slaves.erase(person.id)


	# if input_handler.exploration_node.get_node("ExploreHireModule").is_visible_in_tree() == true:
	# 	input_handler.exploration_node.faction_hire()

	if person.get_stat('hire_scene') != '':
		input_handler.active_character = person
		input_handler.scene_characters.append(person)
		input_handler.interactive_message(person.get_stat('hire_scene'), '', {})
	gui_controller.exploration_city.faction_hire(true, gui_controller.exploration_city.current_pressed_area_btn, gui_controller.exploration_city.active_faction, gui_controller.exploration_city.market_mode)

func sell_slave():
	var selectedperson = gui_controller.exploration_city.person_to_hire
	if !ResourceScripts.slave_quests.can_sell(selectedperson):
		return
	pending_sale = selectedperson
	var text = ''
	if selectedperson.get_stat('unique') != null:
		text += "This is a unique character. "
	var verb = tr("SLAVE_MARKET_RELINQUISH") if gui_controller.exploration_city.is_subordinate(selectedperson) else tr("SELL")
	text += verb + " [name]?"
	input_handler.get_spec_node(input_handler.NODE_YESNOPANEL, [self, 'sell_slave_confirm', selectedperson.translate(text)])


func sell_slave_confirm():
	var selectedperson = pending_sale
	pending_sale = null
	var city = gui_controller.exploration_city
	var slave_quests = ResourceScripts.slave_quests
	if city.hiremode != 'sell' or city.person_to_hire != selectedperson or !slave_quests.can_sell(selectedperson):
		return
	var price = city.market_sale_price(selectedperson)
	var relinquished = city.is_subordinate(selectedperson)
	ResourceScripts.game_res.money += price
	ResourceScripts.game_party.add_fate(selectedperson.id, tr("SIBLINGMODULEFATEREMOVED"))
	ResourceScripts.game_party.remove_slave(selectedperson)
	city.active_faction.slaves.append(selectedperson.id)
#	selectedperson.is_players_character = false
	input_handler.PlaySound("money_spend")
#	input_handler.slave_list_node.rebuild()
	city.sell_slave()
	self.hide()
	var bought = 1 if slave_quests.was_bought(selectedperson) else 0
	slave_quests.forget_bought(selectedperson)
	if !relinquished:
		slave_quests.on_slave_sold(1, price, bought)

