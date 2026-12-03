extends Control

# GUI Blocks
onready var GuildPanelContainer = $GuildsPanel/GuildsPanelContainer/GuildSelection
onready var AreaActions = $AreaMenu/ScrollContainer/VBoxContainer
onready var SlaveMarketList = $SlaveMarket/SlaveList/ScrollContainer/VBoxContainer
onready var nav = $NavigationModule

#var active_area
var active_faction
var active_location

var selected_location
var selected_area

var market_mode
var hiremode
var person_to_hire
var selectedquest

var city_options = {
	#location_purchase = "EXPLORBUYDUNGEON",
	quest_board = "EXPLORENOTICEBOARD",
	settlement_management = "EXPLORESETTLEMENTMANAGEMENT",
}

var faction_actions = {
	hire = "EXPLOREHIRE",
	sellslaves = "EXPLORESELLCHR",
	quests = "EXPLOREQUESTS",
	upgrade = "EXPLOREUPGRADES",
	services = "EXPLORESERVICE",
	guild_shop = "EXPLOREGUILDSHOP",
}


func _ready():
	# ResourceScripts.game_world.make_world()
	# open_city("aliron")
	gui_controller.add_close_button($BuyLocation)
	gui_controller.add_close_button($GuildShop)
	$GuildShop.connect("visibility_changed", self, "_on_guild_shop_visibility_changed")
	gui_controller.add_close_button($QuestBoard)
	gui_controller.add_close_button($SlaveMarket)
	# a portrait is taken a few frames after it is asked for, so the shop is told
	# when one lands instead of showing the race icon until the next click
	input_handler.connect('portrait_taken', self, '_on_portrait_taken')
	$GuildShop/Label.text = tr("REPUTATION_SHOP_LABEL")
	
	selected_location = 'aliron'
	selected_area = ResourceScripts.game_world.areas.plains
	
	$SlaveMarket/PurchaseButton.connect("pressed", self, "show_full_info")
	var action_button = $SlaveMarket.get_node_or_null("ActionButton")
	if action_button != null:
		action_button.connect("pressed", self, "market_action_pressed")
	$SlaveMarket/HireMode.connect("pressed", self, "change_mode", ["hire"])
	$SlaveMarket/SellMode.connect("pressed", self, "change_mode", ["sell"])
	var quests_mode = $SlaveMarket.get_node_or_null("QuestsMode")
	if quests_mode != null:
		quests_mode.connect("pressed", self, "change_mode", ["quests"])
	var upgrades_mode = $SlaveMarket.get_node_or_null("UpgradesMode")
	if upgrades_mode != null:
		upgrades_mode.connect("pressed", self, "change_mode", ["upgrades"])
	build_market_sort_headers()
	$BuyLocation/LocationInfo/PurchaseLocation.connect("pressed", self, "purchase_location")
	$TestButton.connect("pressed", self, "test")
	$TestButton.visible = gui_controller.mansion.in_test_mode
	$JournalButton.connect("pressed", self, "open_journal")
	$SelectWorkers.connect("pressed", self, "select_workers")
	$SelectWorkers.text = tr("SELECT_WORKERS_LABEL")
	gui_controller.win_btn_connections_handler(true, $MansionJournalModule, $JournalButton)
	gui_controller.windows_opened.clear()
	#input_handler.connect("update_itemlist", $AreaShop, 'update_sell_list')
	input_handler.connect("clear_cashed", self, 'clear_cashed')
	input_handler.register_btn_source('quest_board', self, 'tut_get_quest_board')
	input_handler.register_btn_source('slave_market_btn', self, 'tut_get_slave_market')
	input_handler.register_btn_source('market_hire_tab', self, 'tut_get_market_hire_tab')
	nav.tut_register_travel_btn()
	nav.tut_register_wolves_btn()

func tut_get_quest_board():
	for btn in AreaActions.get_children():
		if btn.get_node("Label").text == tr(city_options['quest_board']):
			return btn

func tut_get_slave_market():
	for btn in AreaActions.get_children():
		if btn.visible and btn.has_meta("faction_code") and btn.get_meta("faction_code") == "slavemarket":
			return btn

func tut_get_market_hire_tab():
	return $SlaveMarket/HireMode if $SlaveMarket.visible else null

func clear_cashed():
	active_location = null
	active_faction = null
#	selected_location = 'aliron'
#	selected_area = ResourceScripts.game_world.areas.plains


func test():
	for win in gui_controller.windows_opened:
		print(win.name)



func open_journal():
#	globals.common_effects( [{code = 'update_city'}])
	if !$MansionJournalModule.visible:
		ResourceScripts.core_animations.UnfadeAnimation($MansionJournalModule, 0.5)
		$MansionJournalModule.visible = true
		$MansionJournalModule.open()
	else:
		ResourceScripts.core_animations.FadeAnimation($MansionJournalModule, 0.5)
		yield(get_tree().create_timer(0.5), "timeout")
		$MansionJournalModule.visible = false
	
	gui_controller.windows_opened.append($MansionJournalModule) if $MansionJournalModule.visible else gui_controller.windows_opened.erase($MansionJournalModule)


func open_city(city = null):
	if gui_controller.dialogue == null or !gui_controller.dialogue.is_visible() and !gui_controller.dialogue.doing_transition:
		self.raise()
	if gui_controller.clock != null:
		gui_controller.clock.raise()
	
	input_handler.exploration_node = self
	gui_controller.nav_panel = $NavigationModule
	gui_controller.nav_panel.build_accessible_locations()
	gui_controller.nav_panel.update_buttons()
	if city != null:
		selected_location = city
		active_location = ResourceScripts.world_gen.get_location_from_code(selected_location)
		selected_area = ResourceScripts.game_world.areas[ResourceScripts.game_world.location_links[selected_location].area]
	self.current_pressed_area_btn = null
	$SelectWorkers.show()
	
	if selected_area.has('capital_background_noise'):
		input_handler.PlayBackgroundSound(selected_area.capital_background_noise)
	if selected_area.has('capital_background_music'):
		input_handler.SetMusic(selected_area.capital_background_music, true)
	if selected_area.has("capital_dynamic_background"):
		get_node("VideoPlayer").open(selected_area.capital_dynamic_background)
	get_node("back").texture = images.get_background(selected_area.capital_background + '_1')
	previous_guild = ''
	rebuild_area_buttons()
#	var guilds = []
#	var area_actions = []
#	for i in selected_area.factions.values():
#		if !globals.checkreqs(i.conditions): continue
#		if i.code in ["slavemarket", "exotic_slave_trader","beastkin_slave_trader", "aliron_church", "elvish_slave_trader"]:
#			area_actions.append(i)
#		else:
#			guilds.append(i)
#	build_guilds_panel(guilds)
#	build_area_menu(area_actions)
	if $GuildBG.is_visible():
		ResourceScripts.core_animations.FadeAnimation($GuildBG, 0.3)
		yield(get_tree().create_timer(0.3), "timeout")
		$GuildBG.hide()

func rebuild_area_buttons():
	var guilds = []
	var area_actions = []
	for i in selected_area.factions.values():
		if !globals.checkreqs(i.conditions): continue
		if i.code in ["slavemarket", "exotic_slave_trader","beastkin_slave_trader", "aliron_church", "elvish_slave_trader"]:
			area_actions.append(i)
		else:
			guilds.append(i)
	build_guilds_panel(guilds)
	build_area_menu(area_actions)


func build_guilds_panel(guilds):
	input_handler.ClearContainer(GuildPanelContainer)
	var newbutton
	var counter = 0
	guilds.sort_custom(self, 'sort_factions')
	for guild in guilds:
		counter += 1
		var newseparator = $GuildsPanel/VSeparator.duplicate()
		newbutton = input_handler.DuplicateContainerTemplate(GuildPanelContainer)
		newbutton.text = guild.name
		newbutton.connect("pressed", self, "enter_guild", [guild])
		newbutton.set_meta("guild_name", guild.name)
		GuildPanelContainer.add_child(newseparator)
		newseparator.visible = counter != guilds.size()
	$GuildsPanel.visible = (counter > 0)


func sort_factions(first, second):
	if variables.guild_order.has(first.code):
		if variables.guild_order.has(second.code):
			return variables.guild_order.find(first.code) < variables.guild_order.find(second.code)
		else:
			return true


func build_area_menu(area_actions):
	input_handler.ClearContainer(AreaActions)
	var newbutton
	var has_exotic_slaver = false
	#Settlement Management heads the menu in every capital, whatever order a save keeps the options in -
	#an older save has it appended after the rest (game_world.fix_serialization)
	var options = selected_area.capital_options.duplicate()
	if options.has('settlement_management'):
		options.erase('settlement_management')
		options.push_front('settlement_management')
	for option in options:
		if !city_options.has(option):
			continue
		#waits until the capital's part of the story is over
		if option == 'settlement_management' and !ResourceScripts.game_world.settlement_management_open(selected_area.capital_code):
			continue
		newbutton = input_handler.DuplicateContainerTemplate(AreaActions)
		newbutton.get_node("Label").text = tr(city_options[option])
		newbutton.connect("toggled", self, option, [newbutton])
		newbutton.connect("toggled", self, 'reset_active_location')
		var font = input_handler.font_size_calculator(newbutton.get_node("Label"))
		newbutton.get_node("Label").set("custom_fonts/font", font)
	for action in area_actions:
		if action.code == "slavemarket":
			newbutton = input_handler.DuplicateContainerTemplate(AreaActions)
			newbutton.set_meta("faction_code", action.code)
			newbutton.connect("toggled", self, "open_slave_market", [newbutton, action])
			newbutton.connect("toggled", self, 'reset_active_location')
			var font = input_handler.font_size_calculator(newbutton.get_node("Label"))
			newbutton.get_node("Label").set("custom_fonts/font", font)
		elif (
			(action.code == 'exotic_slave_trader')
			&& int(ResourceScripts.game_globals.date) % 7 == 0
			&& int(ResourceScripts.game_globals.date) % 14 != 0
			&& ResourceScripts.game_globals.hour >= 1
			&& ResourceScripts.game_globals.hour <= 3
		):
			has_exotic_slaver = true
			newbutton = input_handler.DuplicateContainerTemplate(AreaActions)
			newbutton.connect("toggled", self, "faction_hire", [newbutton, action])
			newbutton.connect("toggled", self, 'reset_active_location')
			newbutton.texture_normal = load("res://assets/Textures_v2/CITY/Buttons/buttonviolet.png")
			newbutton.texture_hover = load("res://assets/Textures_v2/CITY/Buttons/buttonviolet_hover.png")
			newbutton.texture_pressed = load("res://assets/Textures_v2/CITY/Buttons/buttonviolet_pressed.png")
		elif action.code == 'exotic_slave_trader':
			continue
		elif action.code == 'elvish_slave_trader' or action.code == 'beastkin_slave_trader':
			has_exotic_slaver = true
			newbutton = input_handler.DuplicateContainerTemplate(AreaActions)
			newbutton.connect("toggled", self, "faction_hire", [newbutton, action])
			newbutton.connect("toggled", self, 'reset_active_location')
		# elif action.code == 'aliron_church':
		# 	newbutton = input_handler.DuplicateContainerTemplate(AreaActions)
		# 	newbutton.connect("pressed", self, "enter_church", [newbutton, action])
		# newbutton = input_handler.DuplicateContainerTemplate(AreaActions)
		newbutton.get_node("Label").text = tr(action.name)
		var font = input_handler.font_size_calculator(newbutton.get_node("Label"))
		newbutton.get_node("Label").set("custom_fonts/font", font)
	newbutton = input_handler.DuplicateContainerTemplate(AreaActions)
	newbutton.get_node("Label").text = tr("EXPLORESHOP")
	newbutton.connect("toggled", self, "open_shop", [newbutton, "area"])
	newbutton.connect("toggled", self, 'reset_active_location')
	if has_exotic_slaver:
		newbutton.get_parent().move_child(newbutton, newbutton.get_position_in_parent()-1)
	if worlddata.fixed_location_options.has(selected_location):
		for i in worlddata.fixed_location_options[selected_location]:
			if globals.checkreqs(i.reqs) == false:
				continue
			newbutton = input_handler.DuplicateContainerTemplate(AreaActions)
			newbutton.get_node("Label").text = tr(i.text)
			var font = input_handler.font_size_calculator(newbutton.get_node("Label"))
			newbutton.get_node("Label").set("custom_fonts/font", font)
			newbutton.connect("pressed", globals, 'common_effects', [i.args])
			newbutton.connect("pressed", self, 'reset_active_location')
			newbutton.connect("pressed", self, "rebuild_area_buttons")
			# newbutton.modulate = Color(0.5, 0.8, 0.5)
			newbutton.texture_normal = load("res://assets/Textures_v2/CITY/Buttons/buttonviolet.png")
			newbutton.texture_hover = load("res://assets/Textures_v2/CITY/Buttons/buttonviolet_hover.png")
			newbutton.texture_pressed = load("res://assets/Textures_v2/CITY/Buttons/buttonviolet_pressed.png")
			newbutton.toggle_mode = false
	elif selected_area.has("events"):
		for i in selected_area.events:
			if globals.checkreqs(i.reqs) == false:
				continue
			newbutton = input_handler.DuplicateContainerTemplate(AreaActions)
			newbutton.get_node("Label").text = tr(i.text)
			var font = input_handler.font_size_calculator(newbutton.get_node("Label"))
			newbutton.get_node("Label").set("custom_fonts/font", font)
			if i.args.keys().has("oneshot") && !i.args.oneshot:
				newbutton.connect("pressed", self, 'reset_active_location')
				newbutton.connect("pressed", input_handler, "interactive_message", [i.code, '', i.args])
			else:
				newbutton.connect("pressed", input_handler, "interactive_message", [i.code, 'area_oneshot_event', i.args])
				newbutton.connect("pressed", self, 'reset_active_location')
				newbutton.connect("pressed", self, "open_city", [selected_location])
			# newbutton.modulate = Color(0.5, 0.8, 0.5)
			newbutton.texture_normal = load("res://assets/Textures_v2/CITY/Buttons/buttonviolet.png")
			newbutton.texture_hover = load("res://assets/Textures_v2/CITY/Buttons/buttonviolet_hover.png")
			newbutton.texture_pressed = load("res://assets/Textures_v2/CITY/Buttons/buttonviolet_pressed.png")
			newbutton.toggle_mode = false

#The city's work on the mansion screen, the same page the navigation strip opens for it.
func select_workers():
	nav.open_location_work(selected_location)


var action_type
var active_skill
var previous_guild = ''


func update_guild_actions(guild):
	input_handler.ClearContainer(AreaActions)
	hide_guild_panels()
	var newbutton
	var factiondata = worlddata.factiondata[active_faction.code]
	if factiondata.has('events'):
		for i in factiondata.events:
			var events = scenedata.dialogue_inits[i]
			var event
			for k in events:
				if globals.checkreqs(k.reqs) == true:
					event = k
					break
			if event == null:
				continue
			newbutton = input_handler.DuplicateContainerTemplate(AreaActions)
			newbutton.get_node("Label").text = tr(event.name)
			newbutton.connect(
				"pressed",
				input_handler,
				"interactive_dialogue_start",
				[event.target, event.target_option]
			)
			newbutton.connect(
				"pressed",
				gui_controller,
				"close_all_closeable_windows"
			)
			newbutton.texture_normal = load(
				"res://assets/Textures_v2/CITY/Buttons/buttonmagenta.png"
			)
			newbutton.texture_pressed = load(
				"res://assets/Textures_v2/CITY/Buttons/buttonmagenta_pressed.png"
			)
			newbutton.texture_hover = load(
				"res://assets/Textures_v2/CITY/Buttons/buttonmagenta_hover.png"
			)
	for i in guild.actions:
		newbutton = input_handler.DuplicateContainerTemplate(AreaActions)
		newbutton.get_node("Label").text = tr(faction_actions[i])
		newbutton.connect("toggled", self, "faction_" + i, [newbutton, guild])
		newbutton.texture_normal = load("res://assets/Textures_v2/CITY/Buttons/buttonviolet.png")
		newbutton.texture_pressed = load(
			"res://assets/Textures_v2/CITY/Buttons/buttonviolet_pressed.png"
		)
		newbutton.texture_hover = load(
			"res://assets/Textures_v2/CITY/Buttons/buttonviolet_hover.png"
		)
	for a in guild.bonus_actions:
		var check = true
		for r in a.reqs:
			check = globals.valuecheck(r)
			if !check:
				break
		if !check:
			continue
		newbutton = input_handler.DuplicateContainerTemplate(AreaActions)
		newbutton.get_node("Label").text = tr(a.name)
		newbutton.connect("toggled", self, "faction_" + a.code, [newbutton, guild])
		newbutton.texture_normal = load("res://assets/Textures_v2/CITY/Buttons/buttonviolet.png")
		newbutton.texture_pressed = load(
			"res://assets/Textures_v2/CITY/Buttons/buttonviolet_pressed.png"
		)
		newbutton.texture_hover = load(
			"res://assets/Textures_v2/CITY/Buttons/buttonviolet_hover.png"
		)
	newbutton = input_handler.DuplicateContainerTemplate(AreaActions)
	newbutton.get_node("Label").text = tr("DIALOGUELEAVE")
	newbutton.connect("pressed", self, "open_city", [selected_location])


func hide_guild_panels():
	for nd in [$FactionDetails, $DisassembleModule, $GuildShop, $SlaveMarket]:
		nd.hide()


func enter_guild(guild):
	self.current_pressed_area_btn = null
	if guild != null:
		if (
			previous_guild == guild.name
			&& get_tree().get_root().get_node_or_null("dialogue")
			&& ! get_tree().get_root().get_node("dialogue").is_visible()
		):
			previous_guild = ''
			update_guild_buttons('')
			open_city(selected_location)
			return
		previous_guild = guild.name
		update_guild_buttons(guild.name)
		input_handler.active_area = ResourceScripts.game_world.areas[guild.area]
		active_faction = guild
		market_mode = "guild_slaves"
		input_handler.active_faction = guild
		update_guild_actions(guild)
		$SelectWorkers.hide()

		# Visuals
		$GuildBG.texture = images.get_background(guild.background)
	if get_tree().get_root().get_node_or_null("dialogue") && ! get_tree().get_root().get_node("dialogue").is_visible():
		unfade($GuildBG)
	if gui_controller.is_dialogue_just_started():
		unfade($GuildBG)


func unfade(window, time = 0.5):
	window.set("modulate", Color(1, 1, 1, 0))
	window.show()
	ResourceScripts.core_animations.UnfadeAnimation(window, time)
	yield(get_tree().create_timer(time), "timeout")
	window.set("modulate", Color(1, 1, 1, 1))


func fade(window, time = 0.5):
	# window.set("modulate", Color(1, 1, 1, 1))
	ResourceScripts.core_animations.FadeAnimation(window, time)
	yield(get_tree().create_timer(0.5), "timeout")
	window.hide()
	# window.set("modulate", Color(1, 1, 1, 0))

func faction_disassemble(pressed, pressed_button, guild):
	hide_guild_panels()
	if $FactionDetails.is_visible():
		$FactionDetails.hide()
	gui_controller.win_btn_connections_handler(pressed, $DisassembleModule, pressed_button)
	self.current_pressed_area_btn = pressed_button

	if pressed && !$DisassembleModule.is_visible():
		unfade($DisassembleModule, 0.3)
		$DisassembleModule.open()
	elif !pressed && $DisassembleModule.is_visible():
		fade($DisassembleModule, 0.3)


func faction_guild_shop(pressed, pressed_button, guild):
	hide_guild_panels()
	$GuildShop/NumberSelection2/ItemIcon.texture = null
	$GuildShop/NumberSelection2.hide()
	gui_controller.win_btn_connections_handler(pressed, $GuildShop, pressed_button)
	active_faction = guild
	input_handler.active_faction = guild
	self.current_pressed_area_btn = pressed_button
	input_handler.ClearContainer($GuildShop/ScrollContainer/VBoxContainer)
	for item in guild.reputation_shop.items:
		if guild.reputation_shop.items[item][0] <= 0:
			continue
		var item_ref
		if Items.itemlist.has(item):
			item_ref =  Items.itemlist[item]
		else:
			item_ref = Items.materiallist[item]
		var newbutton = input_handler.DuplicateContainerTemplate($GuildShop/ScrollContainer/VBoxContainer)
		newbutton.get_node("Title").text = item_ref.name
		newbutton.get_node("Type").text = tr("ITEM_LABEL")
		newbutton.get_node("Icon").texture = item_ref.icon
		newbutton.get_node("Price").text = "x " + str(guild.reputation_shop.items[item][1])
		newbutton.get_node("Amount").show()
		newbutton.get_node("Amount").text = str(guild.reputation_shop.items[item][0])
		newbutton.connect("pressed", self, "buy_item", [item_ref, guild.reputation_shop.items[item][1], guild.reputation_shop.items[item][0]])
		newbutton.connect("pressed", self, "guild_shop_item_selected", [newbutton])
		if Items.itemlist.has(item):
			globals.connecttempitemtooltip(newbutton, item_ref, 'geartemplate')
		else:
			globals.connectmaterialtooltip(newbutton, item_ref)

	for cls in guild.reputation_shop.classes:
		if ResourceScripts.game_progress.unlocked_classes.has(cls):
			continue
		var newbutton = input_handler.DuplicateContainerTemplate($GuildShop/ScrollContainer/VBoxContainer)
		newbutton.get_node("Title").text = str(classesdata.professions[cls].name)
		newbutton.get_node("Type").text = tr("CLASS_LABEL")
		newbutton.get_node("Price").text = "x " + str(guild.reputation_shop.classes[cls])
		newbutton.get_node("Icon").texture = classesdata.professions[cls].icon
		newbutton.connect("pressed", self, "buy_item", [cls, guild.reputation_shop.classes[cls], 1, "class"])
		newbutton.connect("pressed", self, "guild_shop_item_selected", [newbutton])
		var person = ResourceScripts.game_party.get_master()
#		var prof = classesdata.professions[cls]
#		var name = ResourceScripts.descriptions.get_class_name(prof, person)
		newbutton.connect('signal_RMB_release', gui_controller, 'show_class_info', [cls, person])
#		var temptext = "[center]"+ResourceScripts.descriptions.get_class_name(prof,person) + "[/center]\n"+ResourceScripts.descriptions.get_class_bonuses(person, prof) + ResourceScripts.descriptions.get_class_traits(person, prof)
#		var social_skills = ''
#		var combat_skills = ''
#		if classesdata.professions[cls].has("skills") && !classesdata.professions[cls].skills.empty():
#			temptext += "\n" + tr("SOCIAL_SKILLS") + " - "
#			for skill in classesdata.professions[cls].skills:
#				social_skills += Skilldata.Skilllist[skill].name + ", "
#			social_skills = social_skills.substr(0, social_skills.length() - 2)
#		temptext += social_skills
#		if classesdata.professions[cls].has("combatskills") && !classesdata.professions[cls].combatskills.empty():
#			temptext += "\n" + tr("COMBAT_SKILLS") + " - "
#			for skill in classesdata.professions[cls].combatskills:
#				combat_skills += Skilldata.Skilllist[skill].name + ", "
#			combat_skills = combat_skills.trim_suffix(', ')
#		temptext += combat_skills
#		temptext += "\n\n{color=aqua|" + tr("CLASSRIGHTCLICKDETAILS") + "}"
#		globals.connecttexttooltip(newbutton, temptext, true)
		globals.connectclasstooltip(newbutton, person, cls)
	$GuildShop/FactionPoints.text = "x " + str(active_faction.reputation)
	$GuildShop/GuildName.text = str(active_faction.name)
	if pressed && !$GuildShop.is_visible():
		unfade($GuildShop, 0.3)
	elif !pressed && $GuildShop.is_visible():
		fade($GuildShop, 0.3)


#leaving the shop by any route must take its purchase popups with it: the yes/no panel
#lives on its own layer, and confirming it would reopen the shop behind an unpressed
#button that the close button can no longer toggle off
func _on_guild_shop_visibility_changed():
	if $GuildShop.is_visible_in_tree():
		return
	$GuildShop/NumberSelection2.hide()
	var layer = get_tree().get_root().get_node_or_null(ResourceScripts.node_data[input_handler.NODE_YESNOPANEL].name + '_layer')
	if layer == null:
		return
	var panel = layer.get_node_or_null(ResourceScripts.node_data[input_handler.NODE_YESNOPANEL].name)
	if panel != null && panel.visible && panel.targetnode == self && panel.left_fn == 'confirm_buy_item':
		panel.hide()


func guild_shop_item_selected(button):
	for ch in $GuildShop/ScrollContainer/VBoxContainer.get_children():
		ch.pressed = button == ch


var hide_elems_arr = ["HSlider", "ItemAmount"]#, "TextureRect2","ItemPrice"]


func buy_item(item_ref, price, amount, type = "item"):
	var item_name = ''
	var item_icon = null
	if type == "class":
		item_name = classesdata.professions[item_ref].name
		if ResourceScripts.game_progress.unlocked_classes.has(item_ref):
			$GuildShop/NumberSelection2.show()
			$GuildShop/NumberSelection2/ItemPrice.text = tr("UNLOCKED_LABEL")
			$GuildShop/NumberSelection2/Button.disabled = true
			return
	if type == "item":
		item_name = item_ref.name
		item_icon = item_ref.icon
	elif type == "class":
		amount = 0
		if classesdata.professions.has(item_ref):
			item_icon = classesdata.professions[item_ref].icon
	item_to_buy = item_ref
	for node in $GuildShop/NumberSelection2.get_children():
		if node.name in hide_elems_arr:
			node.visible = type == "item"
	$GuildShop/NumberSelection2.open(
		self,
		'buy_item_confirm',
		item_name,
		price,
		amount,
		10 * amount,
		true,
		item_icon
	)


func buy_item_confirm(amount):
	items_amount = amount
	var item_name = ''
	var price = 0
	if typeof(item_to_buy) == TYPE_DICTIONARY:
		item_name = item_to_buy.name
		price = active_faction.reputation_shop.items[item_to_buy.code][1] * amount
	if typeof(item_to_buy) == TYPE_STRING:
		item_name = classesdata.professions[item_to_buy].name
		price = active_faction.reputation_shop.classes[item_to_buy]
	var text = tr("SPEND_REP_QUESTION_LABEL") + " {color=yellow|" + str(price) + "} " +   tr("REP_POINTS_LABEL") + str(item_name)  + "?"
	input_handler.get_spec_node(input_handler.NODE_YESNOPANEL,
	[
		self,
		'confirm_buy_item',
		text
	])


var item_to_buy
var items_amount


func confirm_buy_item():
	if typeof(item_to_buy) == TYPE_STRING:
		globals.common_effects([{code = "unlock_class", name = item_to_buy}])
		input_handler.get_spec_node(input_handler.NODE_TEXTTOOLTIP).hide()
		active_faction.reputation -= active_faction.reputation_shop.classes[item_to_buy]
		faction_guild_shop(true, current_pressed_area_btn, active_faction)
		return
	if typeof(item_to_buy) == TYPE_OBJECT:
		globals.AddItemToInventory(item_to_buy)
		input_handler.get_spec_node(input_handler.NODE_ITEMTOOLTIP).hide()
	else:
		if Items.materiallist.has(item_to_buy.code):
			ResourceScripts.game_res.set_material(item_to_buy.code, '+', active_faction.reputation_shop.items[item_to_buy.code][0] * items_amount)
			# active_faction.reputation_shop.items[item_to_buy.code][0] -= items_amount
		elif Items.itemlist.has(item_to_buy.code):
			# active_faction.reputation_shop.items[item_to_buy.code][0] -= items_amount
			match item_to_buy.type:
				'usable':
					globals.AddItemToInventory(globals.CreateUsableItem(item_to_buy.code, items_amount))
				'gear':
					globals.AddItemToInventory(globals.CreateGearItemShop(item_to_buy.code, {}))
	#the selection panel is torn down by faction_guild_shop below, so launch from it first
	ResourceScripts.core_animations.ItemFlight(item_to_buy, $GuildShop/NumberSelection2/ItemIcon, {amount = items_amount})
	active_faction.reputation -= active_faction.reputation_shop.items[item_to_buy.code][1] * items_amount
	faction_guild_shop(true, current_pressed_area_btn, active_faction)


func faction_upgrade(pressed, pressed_button, guild):
	hide_guild_panels()
	gui_controller.win_btn_connections_handler(pressed, $FactionDetails, pressed_button)
	active_faction = guild
	self.current_pressed_area_btn = pressed_button
	# $FactionDetails.visible = pressed
	input_handler.ClearContainer($FactionDetails/Scroll/VBoxContainer)
	#the panel is shared with Settlement Management, which writes its own title
	$FactionDetails/Label.text = tr("UPGRADES_LABEL")
	$FactionDetails/RichTextLabel.text = tr("UPGRADES_INFO")
	$FactionDetails/FactionPoints.text = tr("FACTION_POINTS") + ": " + str(active_faction.totalreputation)
	$FactionDetails/UnspentPoints.text = tr("UNSPENT_POINTS") + ": " + str(active_faction.reputation)

	var check = true
	for i in worlddata.guild_upgrades.values():
		if i.reqs != []:
			for r in i.reqs:
				check = globals.valuecheck(r)
				if !check:
					break
		if !check:
			continue
		var newnode = input_handler.DuplicateContainerTemplate($FactionDetails/Scroll/VBoxContainer)
		var text = tr(i.name) + ": " + tr(i.descript)
		var currentupgradelevel
		if active_faction.upgrades.has(i.code):
			currentupgradelevel = active_faction.upgrades[i.code]
		else:
			currentupgradelevel = 0
		if currentupgradelevel < i.maxlevel:
			# text += "\n\nPrice: " + str(i.cost[currentupgradelevel]) + " faction points."
			if active_faction.reputation < i.cost[currentupgradelevel]:
				newnode.get_node("confirm").disabled = true

		else:
			newnode.hide()
			continue
		newnode.get_node("text").bbcode_text = text
		newnode.get_node("Price").text = (
			tr("COST_LABEL") + ": "
			+ str(i.cost[currentupgradelevel])
			+ " " + tr("POINTS_LABEL")
		)
		newnode.get_node("confirm").connect(
			'pressed', self, "unlock_upgrade", [i, currentupgradelevel]
		)
	if pressed && !$FactionDetails.is_visible():
		unfade($FactionDetails, 0.3)
	elif pressed && $FactionDetails.is_visible():
		return
	else:
		fade($FactionDetails, 0.3)


func unlock_upgrade(upgrade, level):
	if active_faction.upgrades.has(upgrade.code):
		active_faction.upgrades[upgrade.code] += 1
	else:
		active_faction.upgrades[upgrade.code] = 1
	active_faction.reputation -= upgrade.cost[level]
	var effect = upgrade.effects
	for i in effect:
		if i.code == 'slavelevel':
			for typedata in active_faction.hireable_characters:
				typedata.slavelevel = input_handler.math(i.operant, typedata.slavelevel, i.value)
		else:
			var value = get_indexed('active_faction:' + i.code)
			value = input_handler.math(i.operant, value, i.value)
			set_indexed('active_faction:' + i.code, value)
			if i.code == 'slavenumber':
				for typedata in active_faction.hireable_characters:
					typedata.slavenumber[1] = input_handler.math(i.operant, typedata.slavenumber[1], i.value)
	update_guild_actions(active_faction)
	faction_upgrade(true, current_pressed_area_btn, active_faction)


func double_clicked(event):
	if event is InputEventMouseButton and event.doubleclick:
		show_full_info(person_to_hire)


func show_full_info(person = null):
	var FullSlaveInfo = input_handler.get_spec_node(input_handler.NODE_EXPLORE_SLAVEINFO)
	if ! gui_controller.windows_opened.has(FullSlaveInfo):
		gui_controller.windows_opened.append(FullSlaveInfo)
	gui_controller.explore_slaveinfo = FullSlaveInfo
	FullSlaveInfo.show()
	FullSlaveInfo.from_dialogue = false
	if person == null:
		FullSlaveInfo.show_summary(person_to_hire)
	else:
		FullSlaveInfo.show_summary(person)
	# FullSlaveInfo.update_purchase_btn()


func faction_hire(pressed, pressed_button, area, mode = "guild_slaves", play_anim = true):
	person_to_hire = null
	$SlaveMarket/HireMode.pressed = true
	$SlaveMarket/SellMode.pressed = false
	market_mode = mode
	hide_guild_panels()
	gui_controller.win_btn_connections_handler(pressed, $SlaveMarket, pressed_button)
	active_faction = area
	self.current_pressed_area_btn = pressed_button
	$SlaveMarket/HireMode.visible = market_mode != "guild_slaves"
	$SlaveMarket/SellMode.visible = market_mode != "guild_slaves"
	reset_quests_mode()
	hiremode = 'hire'
	input_handler.ClearContainer($SlaveMarket/SlaveList/ScrollContainer/VBoxContainer)
	for i in active_faction.slaves:
		var tchar = characters_pool.get_char_by_id(i)
		var newbutton = input_handler.DuplicateContainerTemplate(
			$SlaveMarket/SlaveList/ScrollContainer/VBoxContainer
		)
		fill_market_row(newbutton, tchar, tchar.calculate_price(true))
	var rows = apply_market_sort()
	if !active_faction.slaves.empty():
		$SlaveMarket/HireMode.disabled = false
		show_slave_info(rows[0].get_meta("person"))
	else:
		$SlaveMarket/HireMode.disabled = true
		if market_mode != "guild_slaves":
			change_mode('sell')
		else:
			show_market_empty()
#		current_pressed_area_btn.pressed = false
#		$SlaveMarket.hide()
#		input_handler.SystemMessage(tr("NOSLAVESINMARKET"))
#		gui_controller.win_btn_connections_handler(false, $SlaveMarket, pressed_button)
#		return
	if !play_anim:
		$SlaveMarket.visible = true
		return
	if pressed:
		unfade($SlaveMarket, 0.3)
		$JournalButton.disabled = true
	else:
		$JournalButton.disabled = false
		input_handler.get_spec_node(input_handler.NODE_SLAVETOOLTIP).hide()
		fade($SlaveMarket, 0.3)


func change_mode(mode):
	hiremode = mode
	if mode == "hire":
		faction_hire(true, current_pressed_area_btn, active_faction, "city_slaves", false)
	elif mode == "quests":
		show_slave_quests()
	elif mode == "upgrades":
		show_upgrades()
	else:
		sell_slave()


func open_slave_market(pressed, pressed_button, area):
	faction_hire(pressed, pressed_button, area, "city_slaves")
	if pressed and $SlaveMarket.get_node_or_null("QuestsPanel") != null:
		change_mode("quests")


func show_slave_quests():
	show_market_panel("QuestsPanel", "QuestsMode", 'quests')


func show_upgrades():
	show_market_panel("UpgradesPanel", "UpgradesMode", 'upgrades')


const MARKET_PANELS = {QuestsPanel = "QuestsMode", UpgradesPanel = "UpgradesMode"}

func show_market_panel(panel_name, tab_name, mode):
	var panel = $SlaveMarket.get_node_or_null(panel_name)
	if panel == null:
		return
	hiremode = mode
	person_to_hire = null
	$SlaveMarket/HireMode.pressed = false
	$SlaveMarket/SellMode.pressed = false
	for other in MARKET_PANELS:
		var tab = $SlaveMarket.get_node_or_null(MARKET_PANELS[other])
		if tab != null:
			tab.pressed = other == panel_name
		var other_panel = $SlaveMarket.get_node_or_null(other)
		if other_panel != null and other != panel_name:
			other_panel.hide()
	var slave_tooltip = get_tree().get_root().get_node_or_null("slavetooltip")
	if slave_tooltip != null:
		slave_tooltip.hide()
	$SlaveMarket/PurchaseButton.hide()
	var action_button = $SlaveMarket.get_node_or_null("ActionButton")
	if action_button != null:
		action_button.hide()
	panel.open()


func reset_quests_mode():
	for panel_name in MARKET_PANELS:
		var tab = $SlaveMarket.get_node_or_null(MARKET_PANELS[panel_name])
		if tab != null:
			tab.visible = market_mode != "guild_slaves"
			tab.pressed = false
		var panel = $SlaveMarket.get_node_or_null(panel_name)
		if panel != null:
			panel.hide()
	$SlaveMarket/PurchaseButton.show()
	var action_button = $SlaveMarket.get_node_or_null("ActionButton")
	if action_button != null:
		action_button.show()


func sell_slave():
	person_to_hire = null
	$SlaveMarket/HireMode.pressed = false
	$SlaveMarket/SellMode.pressed = true
	reset_quests_mode()
	if !active_faction.slaves.empty():
		$SlaveMarket/HireMode.disabled = false
	else:
		$SlaveMarket/HireMode.disabled = true
	var slave_tooltip = get_tree().get_root().get_node_or_null("slavetooltip")
	if slave_tooltip != null:
		slave_tooltip.hide()
	$SlaveMarket/PurchaseButton.disabled = false
	# get_parent().get_node("GuildBG").visible = (mode != "slave_market")
	hiremode = 'sell'
	$SlaveMarket/HireMode.visible = market_mode != "guild_slaves"
	$SlaveMarket/SellMode.visible = market_mode != "guild_slaves"
	input_handler.ClearContainer($SlaveMarket/SlaveList/ScrollContainer/VBoxContainer)
	var char_list = []
	for i in ResourceScripts.game_party.characters:
		var tchar = characters_pool.get_char_by_id(i)
		if tchar.has_profession('master') || tchar.check_work_rule("lock"): # || tchar.valuecheck({code = 'is_free', check = true}) == false):
			continue
		char_list.append(tchar)
	sort_sell_list(char_list)
	for tchar in char_list:
		var newbutton = input_handler.DuplicateContainerTemplate($SlaveMarket/SlaveList/ScrollContainer/VBoxContainer)
		fill_market_row(newbutton, tchar, market_sale_price(tchar))
	var rows = apply_market_sort()
	if !rows.empty():
		show_slave_info(rows[0].get_meta("person"))
	else:
		show_market_empty()


#the mansion list's order - the player's manual one, hidden characters last - except that
#slaves a market quest takes as they are come first
var sell_sort_keys = {}

func sort_sell_list(char_list):
	var sq = ResourceScripts.slave_quests
	var order = ResourceScripts.game_party.character_order
	sell_sort_keys.clear()
	for tchar in char_list:
		var idx = order.find(tchar.id)
		sell_sort_keys[tchar.id] = [
			0 if sq.can_deliver(tchar) and sq.best_match_for(tchar).status == 'green' else 1,
			1 if tchar.check_work_rule("hide") else 0,
			idx if idx >= 0 else order.size(),
		]
	char_list.sort_custom(self, "_sell_row_before")
	sell_sort_keys.clear()


func _sell_row_before(a, b):
	var key_a = sell_sort_keys[a.id]
	var key_b = sell_sort_keys[b.id]
	for i in key_a.size():
		if key_a[i] != key_b[i]:
			return key_a[i] < key_b[i]
	return false


### Column sorting ###

const MARKET_SORT_HEADERS = {ColName = 'name', ColRace = 'race', ColType = 'type', ColPrice = 'price'}
const MARKET_SORT_CLASS_ORDER = ['servant', 'servant_notax', 'slave_trained', 'slave']
const MARKET_SORT_HOVER_COLOR = Color(1, 1, 1)

var market_sort_key = ''
var market_sort_desc = false

func build_market_sort_headers():
	var header = $SlaveMarket/SlaveList.get_node_or_null("TableHeader")
	if header == null:
		return
	for node_name in MARKET_SORT_HEADERS:
		var nd = header.get_node_or_null(node_name)
		if nd == null:
			continue
		nd.set_meta("sort_title", nd.text)
		nd.set_meta("idle_color", nd.get("custom_colors/font_color"))
		nd.mouse_filter = MOUSE_FILTER_STOP
		nd.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		nd.connect('gui_input', self, 'market_sort_header_input', [MARKET_SORT_HEADERS[node_name]])
		nd.connect('mouse_entered', self, 'market_sort_header_hover', [nd, true])
		nd.connect('mouse_exited', self, 'market_sort_header_hover', [nd, false])
		globals.connecttexttooltip(nd, tr("SLAVE_MARKET_SORT_HINT"))
	update_market_sort_headers()


#a column cycles through ascending, descending and back to the market's own order
func market_sort_header_input(event, key):
	if !(event is InputEventMouseButton) or event.button_index != BUTTON_LEFT or !event.pressed:
		return
	if market_sort_key != key:
		market_sort_key = key
		market_sort_desc = false
	elif !market_sort_desc:
		market_sort_desc = true
	else:
		market_sort_key = ''
		market_sort_desc = false
	update_market_sort_headers()
	apply_market_sort()


func market_sort_header_hover(nd, hovered):
	nd.set("custom_colors/font_color", MARKET_SORT_HOVER_COLOR if hovered else nd.get_meta("idle_color"))


func update_market_sort_headers():
	var header = $SlaveMarket/SlaveList.get_node_or_null("TableHeader")
	if header == null:
		return
	for node_name in MARKET_SORT_HEADERS:
		var nd = header.get_node_or_null(node_name)
		if nd == null or !nd.has_meta("sort_title"):
			continue
		var text = tr(nd.get_meta("sort_title"))
		if MARKET_SORT_HEADERS[node_name] == market_sort_key:
			text += " ▼" if market_sort_desc else " ▲"
		nd.text = text


#rows are only moved around, so the selected one stays pressed; ties keep the market's own order.
#returns the rows in their new order
func apply_market_sort():
	var entries = []
	for row in SlaveMarketList.get_children():
		if !row.has_meta("market_order") or row.is_queued_for_deletion():
			continue
		entries.append({row = row, base = row.get_meta("market_order"), value = market_sort_value(row)})
	entries.sort_custom(self, "_market_row_before")
	var rows = []
	for i in entries.size():
		SlaveMarketList.move_child(entries[i].row, i)
		rows.append(entries[i].row)
	return rows


func market_sort_value(row):
	var tchar = row.get_meta("person")
	match market_sort_key:
		'name':
			return tchar.get_short_name().to_lower()
		'race':
			return tchar.get_short_race().to_lower()
		'type':
			var rank = MARKET_SORT_CLASS_ORDER.find(tchar.get_stat('slave_class'))
			return rank if rank >= 0 else MARKET_SORT_CLASS_ORDER.size()
		'price':
			return row.get_meta("price")
	return 0


func _market_row_before(a, b):
	if a.value != b.value:
		return a.value > b.value if market_sort_desc else a.value < b.value
	return a.base < b.base


func market_sale_price(tchar):
	var price = int(round(tchar.calculate_price(true) / 2))
	if is_subordinate(tchar):
		price = int(round(price / 2.0))
	return price


const SUBORDINATE_CLASSES = ['servant', 'servant_notax']

func is_subordinate(tchar):
	return tchar.get_stat('slave_class') in SUBORDINATE_CLASSES


func fill_market_row(row, tchar, price):
	var race_label = row.get_node_or_null("Race")
	if race_label != null:
		row.get_node("name").text = tchar.get_short_name()
		race_label.text = tchar.get_short_race()
	else:
		row.get_node("name").text = tchar.get_short_name() + " - " + tchar.get_short_race()
	var sex_icon = row.get_node_or_null("SexIcon")
	if sex_icon is TextureRect:
		globals.build_sex_icon(sex_icon, tchar)
	var race_icon = row.get_node_or_null("RaceIcon")
	if race_icon is TextureRect:
		var race = races.racelist[tchar.get_stat('race')]
		race_icon.texture = race.icon
		globals.connecttexttooltip(race_icon, "[center]{color=green|" + race.name + "}[/center]\n\n" + tchar.show_race_description())
	var type_label = row.get_node_or_null("Type")
	if type_label is Label:
		type_label.text = globals.character_type_name(tchar)
	var type_icon = row.get_node_or_null("TypeIcon")
	if type_icon is TextureRect:
		type_icon.texture = tchar.get_class_icon()
		globals.connecttexttooltip(type_icon, globals.character_type_tooltip(tchar))
	row.get_node("Price").text = str(price)
	row.get_node('icon').texture = tchar.get_icon_small()
	input_handler.queue_portrait(tchar) #a slave nobody opened has no picture yet
	row.set_meta("person", tchar)
	row.set_meta("price", price)
	row.set_meta("market_order", row.get_index()) #rows are added in the market's own order
	row.connect("pressed", self, 'show_slave_info', [tchar])
	row.connect('gui_input', self, 'double_clicked')
	var star = row.get_node_or_null("QuestStar")
	if star != null:
		var sq = ResourceScripts.slave_quests
		var fit = sq.best_match_for(tchar)
		var could_go = sq.can_deliver(tchar) if ResourceScripts.game_party.characters.has(tchar.id) else tchar.get_stat('slave_class') != 'servant'
		star.visible = could_go and fit.status != ''
		if star.visible:
			star.self_modulate = Color(variables.hexcolordict[fit.status])
			globals.connecttexttooltip(star, sq.star_tooltip(fit))


const MARKET_CARD_NODES = ['Card', 'PurchaseButton', 'ActionButton']

func set_market_card_visible(shown):
	for node_name in MARKET_CARD_NODES:
		var node = $SlaveMarket.get_node_or_null(node_name)
		if node is CanvasItem:
			node.visible = shown
	var empty = $SlaveMarket.get_node_or_null("MarketEmpty")
	if empty is CanvasItem:
		empty.visible = !shown


func show_market_empty():
	person_to_hire = null
	set_market_card_visible(false)
	var empty = $SlaveMarket.get_node_or_null("MarketEmpty")
	if empty is Label:
		empty.text = tr("SLAVE_MARKET_EMPTY_SELL" if hiremode == 'sell' else "SLAVE_MARKET_EMPTY_HIRE")


func update_action_button():
	var button = $SlaveMarket.get_node_or_null("ActionButton")
	if button == null:
		return
	var text = ""
	if person_to_hire != null:
		if hiremode == 'sell':
			var sell_key = "SLAVE_MARKET_RELINQUISH_FOR" if is_subordinate(person_to_hire) else "SLAVE_MARKET_SELL_FOR"
			text = globals._report_text(sell_key, [market_sale_price(person_to_hire)])
		else:
			var buy_key = "SLAVE_MARKET_HIRE_FOR" if is_subordinate(person_to_hire) else "SLAVE_MARKET_BUY_FOR"
			text = globals._report_text(buy_key, [person_to_hire.calculate_price(true)])
	var label = button.get_node_or_null("Label")
	if label is Label:
		label.text = text
	elif button is Button:
		button.text = text
	button.disabled = (person_to_hire == null
		or (hiremode != 'sell' and ResourceScripts.game_res.money < person_to_hire.calculate_price(true)))


func market_action_pressed():
	if person_to_hire == null:
		return
	var info = input_handler.get_spec_node(input_handler.NODE_EXPLORE_SLAVEINFO, null, false, false)
	if hiremode == 'sell':
		info.sell_slave()
		return
	var confirm_key = "SLAVE_MARKET_HIRE_CONFIRM" if is_subordinate(person_to_hire) else "SLAVE_MARKET_BUY_CONFIRM"
	var text = globals._report_text(confirm_key, [person_to_hire.calculate_price(true)])
	input_handler.get_spec_node(input_handler.NODE_YESNOPANEL, [self, 'market_buy_confirm', person_to_hire.translate(text)])


func market_buy_confirm():
	if person_to_hire == null:
		return
	var info = input_handler.get_spec_node(input_handler.NODE_EXPLORE_SLAVEINFO, null, false, false)
	info.hire_character()


func _on_portrait_taken(id):
	for button in SlaveMarketList.get_children():
		if !button.has_meta('person'):
			continue
		var listed = button.get_meta('person')
		if listed != null and listed.id == id and button.has_node('icon'):
			button.get_node('icon').texture = listed.get_icon_small()
	var card = $SlaveMarket.get_node_or_null("Card")
	if card != null and person_to_hire != null and person_to_hire.id == id:
		card.refresh_portrait(person_to_hire)


func show_slave_info(person):
	person_to_hire = person
	set_market_card_visible(true)
	for button in SlaveMarketList.get_children():
		if button.name == "Button":
			continue
		button.pressed = button.get_meta("person") == person_to_hire
	var card = $SlaveMarket.get_node_or_null("Card")
	if card != null:
		card.show_person(person)
	$SlaveMarket/PurchaseButton.disabled = false
	update_action_button()


func open_shop(pressed, pressed_button, shop):
	var shop_data = {}
	var shop_key = '' #buyback is kept per shop
	match shop:
		'area':
			if input_handler.active_area and input_handler.active_area.has('shop'):
				shop_data = input_handler.active_area.shop
				shop_key = input_handler.active_area.code
		'location':
			if pressed and active_location and active_location.has('shop'):
				shop_data = active_location.shop
				shop_key = active_location.id
		_:
			shop_data = shop
	$AreaShop.open_shop(pressed, pressed_button, shop_data, shop_key)


func update_gold():
	$AreaShop.update_gold()


func quest_board(pressed, pressed_button):
	gui_controller.win_btn_connections_handler(pressed, $QuestBoard, pressed_button)
	self.current_pressed_area_btn = pressed_button
	$QuestBoard.selectcategory($QuestBoard/guildsortVScroll/all)
	if pressed:
		unfade($QuestBoard)
	else:
		fade($QuestBoard)


#The capital's own improvements (worlddata.settlement_upgrades), sold for gold on the guilds' Upgrades
#panel. build_area_menu only puts the option up once the capital's part of the story is over.
func settlement_management(pressed, pressed_button):
	gui_controller.win_btn_connections_handler(pressed, $FactionDetails, pressed_button)
	self.current_pressed_area_btn = pressed_button
	#the panel's top is see-through, and in a guild it sits on the guild's backdrop; on the city screen the
	#guilds strip would show through its title, so the strip steps aside while the panel is up
	if pressed:
		guilds_strip_hidden = $GuildsPanel.visible
		$GuildsPanel.hide()
		build_settlement_management()
		unfade($FactionDetails, 0.3)
	else:
		if guilds_strip_hidden:
			guilds_strip_hidden = false
			$GuildsPanel.show()
		fade($FactionDetails, 0.3)


var guilds_strip_hidden = false


func build_settlement_management():
	var code = selected_area.capital_code
	var world = ResourceScripts.game_world
	input_handler.ClearContainer($FactionDetails/Scroll/VBoxContainer)
	$FactionDetails/Label.text = tr("SETTLEMENT_MANAGEMENT_LABEL")
	$FactionDetails/RichTextLabel.text = tr("SETTLEMENT_MANAGEMENT_INFO")
	$FactionDetails/UnspentPoints.text = globals._report_text("SETTLEMENT_MANAGEMENT_GOLD", [ResourceScripts.game_res.money])
	#the base of the week's purse, not this week's roll, so the figure only moves when a Tavern is bought
	$FactionDetails/FactionPoints.text = ""
	if variables.service_gold_limits.has(code):
		var tavern = world.get_settlement_upgrade(code, 'tavern')
		if tavern > 0:
			$FactionDetails/FactionPoints.text = globals._report_text("SETTLEMENT_MANAGEMENT_SATURATION_BONUS",
				[world.base_service_gold(code), tavern_percent(tavern)])
		else:
			$FactionDetails/FactionPoints.text = globals._report_text("SETTLEMENT_MANAGEMENT_SATURATION",
				[world.base_service_gold(code)])
	for upgrade in worlddata.settlement_upgrades.values():
		if !world.settlement_upgrade_offered(code, upgrade.code):
			continue
		var level = world.get_settlement_upgrade(code, upgrade.code)
		var newnode = input_handler.DuplicateContainerTemplate($FactionDetails/Scroll/VBoxContainer)
		fit_settlement_row(newnode)
		#the upgrade's name is the row's heading, its level beside it, and the description starts below
		var text = "[font=%s][color=#f9e181]%s[/color][/font]" % [SETTLEMENT_ROW_TITLE_FONT, tr(upgrade.name)]
		if upgrade.maxlevel > 1:
			text += "  [color=#c0b9ac]%d/%d[/color]" % [level, upgrade.maxlevel]
		text += "\n" + tr(upgrade.descript)
		var confirm = newnode.get_node("confirm")
		var price_label = newnode.get_node("Price")
		if level >= upgrade.maxlevel:
			text += "\n[color=#8ad98a]%s[/color]" % settlement_upgrade_now_text(upgrade.code, level)
			#bought out: nothing left to press, so no greyed button that reads as "can't afford"
			confirm.hide()
			price_label.text = tr("SETTLEMENT_UPGRADE_BUILT")
		else:
			var next_text = settlement_upgrade_next_text(code, upgrade.code, level + 1)
			if next_text != "":
				text += "\n[color=#8ad98a]%s[/color]" % next_text
			var price = world.settlement_upgrade_price(code, upgrade.code, level + 1)
			price_label.text = globals._report_text("SETTLEMENT_UPGRADE_PRICE", [price])
			if ResourceScripts.game_res.money < price:
				confirm.disabled = true
				price_label.add_color_override("font_color", Color(0.95, 0.35, 0.35))
			confirm.connect("pressed", self, "buy_settlement_upgrade", [upgrade.code])
		var label = newnode.get_node("text")
		#no scrollbar: the row grows to fit instead, and a scrollbar shown while the text is measured
		#would narrow it and make it wrap - and measure - taller than it is
		label.scroll_active = false
		label.bbcode_enabled = true
		label.bbcode_text = text
	grow_settlement_rows()


const SETTLEMENT_ROW_TITLE_FONT = "res://assets/Fonts_v2/FontThemes/TitlesMiddle3.tres"
#A heading line on top of the description needs more room than the guilds' rows have: the row is
#made taller, its backdrop with it, and the text and the button move down to sit in the middle.
const SETTLEMENT_ROW_HEIGHT = 230.0
const SETTLEMENT_ROW_TEXT_TOP = 16.0
const SETTLEMENT_ROW_TEXT_BOTTOM = 14.0


func fit_settlement_row(row, height = SETTLEMENT_ROW_HEIGHT):
	var grow = height - row.rect_min_size.y
	row.set_meta('settlement_row', true)
	row.rect_min_size.y = height
	row.get_node("FactionBG2").margin_bottom = height
	var label = row.get_node("text")
	label.margin_top = SETTLEMENT_ROW_TEXT_TOP
	label.margin_bottom = height - SETTLEMENT_ROW_TEXT_BOTTOM
	for node in [row.get_node("confirm"), row.get_node("Price")]:
		node.margin_top += grow / 2.0
		node.margin_bottom += grow / 2.0


#A description can run longer in some languages than the row was made for. The label only knows how
#tall its text is once it has been laid out, so the rows are measured a couple of frames later and the
#ones that need it grow, rather than showing a scrollbar inside the row.
func grow_settlement_rows():
	yield(get_tree(), "idle_frame")
	yield(get_tree(), "idle_frame")
	for row in $FactionDetails/Scroll/VBoxContainer.get_children():
		if !is_instance_valid(row) or row.is_queued_for_deletion() or !row.has_meta('settlement_row'):
			continue
		var needed = ceil(row.get_node("text").get_content_height() + SETTLEMENT_ROW_TEXT_TOP + SETTLEMENT_ROW_TEXT_BOTTOM)
		if needed > row.rect_min_size.y:
			fit_settlement_row(row, needed)


func tavern_percent(level):
	return int(round(variables.settlement_tavern_service_bonus * 100.0 * level))


#What the next level adds, or "" when the description already says it all.
func settlement_upgrade_next_text(code, upgrade_code, level):
	match upgrade_code:
		'tavern':
			var world = ResourceScripts.game_world
			return globals._report_text("SETTLEMENT_UPGRADE_TAVERN_NEXT",
				[tavern_percent(level), world.base_service_gold(code, level - 1), world.base_service_gold(code, level)])
	return ""


func settlement_upgrade_now_text(upgrade_code, level):
	match upgrade_code:
		'tavern':
			return globals._report_text("SETTLEMENT_UPGRADE_TAVERN_NOW", [tavern_percent(level)])
		'trade_post':
			return tr("SETTLEMENT_UPGRADE_TRADE_POST_NOW")
	return ""


func buy_settlement_upgrade(upgrade_code):
	if ResourceScripts.game_world.buy_settlement_upgrade(selected_area.capital_code, upgrade_code):
		build_settlement_management()

func change_texture(button, state):
	match state:
		"in":
			button.texture_normal = load(
				"res://assets/Textures_v2/CITY/Universal/paper_small_active.png"
			)
		"out":
			button.texture_normal = load("res://assets/Textures_v2/CITY/Universal/paper_small.png")


func location_purchase(pressed, pressed_button):
	$BuyLocation/LocationInfo.hide()
	self.current_pressed_area_btn = pressed_button
	gui_controller.win_btn_connections_handler(pressed, $BuyLocation, pressed_button)
	input_handler.ClearContainer($BuyLocation/ScrollContainer/VBoxContainer)
	for i in DungeonData.dungeons.values():
		if i.type != 'dungeon' || i.tags.has('quest'):
			continue
		var newbutton = input_handler.DuplicateContainerTemplate($BuyLocation/ScrollContainer/VBoxContainer)
		newbutton.set_meta("location_name", i.name)
		newbutton.connect("pressed", self, "show_location_info", [i])
		newbutton.text = str(i.classname)
	if pressed:
		unfade($BuyLocation)
	else:
		fade($BuyLocation)

func show_location_info(location):
	purchasing_location = location
	$BuyLocation/LocationInfo.show()
	$BuyLocation/LocationInfo/LocationName.text = location.classname
	$BuyLocation/LocationInfo/Difficulty.text = tr("DIFFIC_LABEL") + ": " + tr("DIFFICULTY_" + location.difficulty.to_upper())
	$BuyLocation/LocationInfo/Price.text = str(location.purchase_price)
	input_handler.ClearContainer($BuyLocation/LocationInfo/Resources/GridContainer)
	for i in location.gatherable_resources.pool:
		var item = Items.materiallist[i]
		var newbutton = input_handler.DuplicateContainerTemplate($BuyLocation/LocationInfo/Resources/GridContainer)
		newbutton.get_node("TextureRect").texture = Items.materiallist[i].icon
		globals.connectmaterialtooltip(newbutton, item)
	$BuyLocation/LocationInfo/PurchaseLocation.disabled = location.purchase_price > ResourceScripts.game_res.money
	update_location_shop_btn(location.name)


func update_location_shop_btn(location_name):
	for btn in $BuyLocation/ScrollContainer/VBoxContainer.get_children():
		if !btn.has_meta("location_name"):
			continue
		btn.pressed = btn.get_meta("location_name") == location_name


var purchasing_location

func purchase_location():
#	var active_area 
#	var active_location 
	if purchasing_location.has('purchase_area'):
		input_handler.selected_area = ResourceScripts.game_world.areas[purchasing_location.purchase_area]
	if ResourceScripts.game_world.can_add_location(input_handler.selected_area):
		var randomlocation = []
		for i in input_handler.selected_area.locationpool:
			randomlocation.append(DungeonData.dungeons[i].code)
		randomlocation = ResourceScripts.world_gen.make_location(
			purchasing_location.code, input_handler.selected_area
		)
		input_handler.selected_location = randomlocation
#		input_handler.active_area = active_area
		input_handler.selected_area.locations[randomlocation.id] = randomlocation
		ResourceScripts.game_world.location_links[randomlocation.id] = {
			area = input_handler.selected_area.code, category = 'locations'
		}
		ResourceScripts.game_res.money -= purchasing_location.purchase_price
		input_handler.interactive_message(
			'purchase_dungeon_location', 'location_purchase_event', {}
		)
	else:
		input_handler.SystemMessage(tr("CANT_PURCHASE_LOC_LABEL"))
	location_purchase(true, current_pressed_area_btn)


var current_pressed_area_btn setget set_area_btn_pressed


func set_area_btn_pressed(value):
	if !is_instance_valid(current_pressed_area_btn):
		current_pressed_area_btn = value
		return
	if value != current_pressed_area_btn:
		current_pressed_area_btn.pressed = false
		current_pressed_area_btn = value


func update_guild_buttons(guild_name):
	for button in GuildPanelContainer.get_children():
		if ! button.has_meta("guild_name"):
			continue
		button.pressed = button.get_meta("guild_name") == guild_name


func reset_active_location(arg = null):
	if input_handler.active_location.id != selected_location:
		input_handler.active_location = ResourceScripts.world_gen.get_location_from_code(selected_location)


func add_rolled_chars(tarr):
	return
