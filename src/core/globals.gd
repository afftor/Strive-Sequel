extends Node
const gameversion = '0.16.7a'
#pure data script, no autoloads of its own - see its header
const SaveSanitizer = preload("res://src/core/save_sanitizer.gd")
#same rule as the sanitizer
const ItemMigrations = preload("res://src/core/item_migrations.gd")

const CENSORMODE = false

#time
signal hour_tick
signal task_added
signal slave_added
signal slave_arrived
signal travel_completed
signal slave_departed
signal update_clock
signal task_removed
signal rooms_changed
signal upkeep_changed
signal work_produced(person_id, task_id, texture)

var hour_turns_set = 1

#guistate maybe for removing
var CurrentTextScene
var CurrentScreen
var CurrentLine = 0
var log_node
var log_storage = []
var mansion_activity_log_node

var start_new_game = false
#the new game panel's choices during the opening character creation, restored if the player backs out
var new_game_setup = null
var gameover_process = false

#var SpriteDict = {}
var EventList

var rng := RandomNumberGenerator.new()
var rng_controllable := RandomNumberGenerator.new()
var file = File.new()
var dir = Directory.new()
var _save_thread = Thread.new()

var workersdict
var randomgroups

var enemylist
var upgradelist
var skills
var effects
var combateffects
var explorationares

#var current_level
#var current_stage
var current_enemy_group

var scenes = {}

var sex_actions_dict = {}

#warning-ignore:unused_signal
signal scene_changed
signal scene_change_start

var can_manifest = false


#Experimental builds carry "Experimental" in the version string ("0.16.0 Experimental").
#Used to keep the storefront-facing prompts out of test builds.
func is_experimental_build():
	return gameversion.to_lower().find("experimental") >= 0

func _init():
	#load sex actions
	for i in input_handler.dir_contents('res://src/actions'):
		if i.ends_with('.gd'):
			var newaction = load(i).new()
			sex_actions_dict[newaction.code] = newaction
	#crash bypass
	#reset_roll_data will crash here
	char_roll_data.no_roll = false

func _ready():
	#for logging purposes
	print("Game Version: " + str(gameversion))
	print("OS: " +  OS.get_name())
	#make saves dirs
	if dir.dir_exists(variables.userfolder + 'saves') == false:
		dir.make_dir(variables.userfolder + 'saves')
	if !dir.dir_exists(variables.userfolder + 'savedcharacters'):
		dir.make_dir(variables.userfolder + 'savedcharacters')
	if !dir.dir_exists(variables.userfolder + 'portraits'):
		dir.make_dir(variables.userfolder + 'portraits')
	#init scenedata
	for i in input_handler.dir_contents("res://assets/data/events"):
		if i.find('.gd') < 0:
			continue
		if i.find('_.gd') != -1 and variables.in_censor_mode:
			continue
		var newscript  = load(i).new()
		for k in newscript.data:
			if scenedata.scenedict.has(k):
				print("Error: Scene data key already exists: " + k)
			else:
				scenedata.scenedict[k] = newscript.data[k]
		if newscript.get('comic_events') != null:
			for k in newscript.comic_events:
				if scenedata.comic_events.has(k):
					print("Error: Scene data key already exists: " + k)
				else:
					scenedata.comic_events[k] = newscript.comic_events[k]

	randomize() #for legacy code sake
	rng.randomize()
	rng_controllable.randomize()
	
	ResourceScripts.load_scripts()
	ResourceScripts.recreate_singletons()
	ResourceScripts.revert_gamestate()
	ResourceScripts.char_events.supplement_events()
	modding_core.load_mods()
	Effectdata.fix_eff_data()
	
	if OS.has_feature('editor') && false:
		for loc_path in input_handler.scanfolder(variables.LocalizationFolder):
			var loc_code = loc_path.replace(variables.LocalizationFolder, '')
			if loc_code != "en":
				update_localization_file(loc_code)
	
	#console
	var console = load("res://gui_modules/Console/console.tscn").instance()
	get_tree().root.call_deferred("add_child", console)

	#the frame counter, on the root beside the console so it outlives every screen
	var fps_meter = load("res://gui_modules/Universal/Modules/FpsMeter.tscn").instance()
	get_tree().root.call_deferred("add_child", fps_meter)
	
	if log_alert != null and is_instance_valid(log_alert):
		log_alert.fix_cur_log_position()#should miss starting irrelevant strings in log by this time in game load
	
	get_tree().get_root().connect("ready", self, 'free_manifest', [], CONNECT_ONESHOT)



#`ignore` is for an item that is already in the inventory, so it does not find itself.
func get_duplicate_id_if_exist(item, ignore = null):
	var itemtemplate = Items.itemlist[item.itembase]
	if itemtemplate.has('tags') and itemtemplate.tags.has('no_stack'):
		return null
	if item.curse != null or !item.enchants.empty():
		return null
	for i in ResourceScripts.game_res.items.values():
		if i == ignore or i.curse != null or !i.enchants.empty():
			continue
		#a stack spent down to 0 is already queued for removal (Item.amount_set) and would take anything added to it along
		if i.amount <= 0:
			continue
		if str(i.itembase) == str(item.itembase) and str(i.parts) == str(item.parts) and i.quality == item.quality and i.owner == null: #mb more
			return i.id
	return null


func CreateGearItem(item, parts, newname = null, quality = ""): #obsolete for modular
	if parts is String:
		parts = Items.get_materials_by_grade(parts, item)
	var newitem = Item.new()
	newitem.CreateGear(item, parts, {no_enchant = true})
	if quality != "":
		newitem.set_quality_level(quality)
	else:
		newitem.autoassign_quality()
	if newname != null:
		newitem.name = newname
	return newitem


#CreateGear() generates quality by itself (CreateGearItemLoot() uses it)
#here we just overrun it. So it's same as CreateGearItemLoot() except quality
func CreateGearItemQuality(item, parts, quality, no_enchant = true, newname = null): 
	if parts is String:
		parts = Items.get_materials_by_grade(parts, item)
	var newitem = Item.new()
	newitem.CreateGear(item, parts, {no_enchant = no_enchant})
	newitem.quality = quality
	if newname != null:
		newitem.name = newname
	return newitem


func CreateGearItemQualityEnchants(item, parts, quality, newname = null): 
	if parts is String:
		parts = Items.get_materials_by_grade(parts, item)
	var newitem = Item.new()
	newitem.CreateGear(item, parts, {})
	newitem.quality = quality
	newitem.fill_enchants()
	if newname != null:
		newitem.name = newname
	return newitem


func CreateGearItemData(item, parts, diffdata,  newname = null): 
	if parts is String:
		parts = Items.get_materials_by_grade(parts, item)
	var newitem = Item.new()
	newitem.CreateGear(item, parts, diffdata)
	if newname != null:
		newitem.name = newname
	return newitem


func CreateGearItemQuest(item, parts, quest, newname = null):
	var diffdata = {boost = 0, prof = false}
	match quest.difficulty:
		'easy':
			diffdata.boost = 2
		'medium':
			diffdata.boost = 4
		'hard':
			diffdata.boost = 6
	
	if parts is String:
		parts = Items.get_materials_by_grade(parts, item)
	
	var newitem = Item.new()
	newitem.CreateGear(item, parts, diffdata)
	if newname != null:
		newitem.name = newname
	return newitem


func CreateGearItemCraft(item, parts, person, newname = null):
	var diffdata = {boost = 0, prof = false, no_enchant = true}
	if Items.recipes.has(item):
		match Items.recipes[item].worktype:
			'smith':
				diffdata.prof = person.has_status('master_smith')
			'tailor':
				diffdata.prof = person.has_status('master_tailor')
			'alchemy':
				diffdata.prof = person.has_status('master_alchemist')
		diffdata.boost += person.get_task_diff()
	var newitem = Item.new()
	newitem.CreateGear(item, parts, diffdata)
	if newname != null:
		newitem.name = newname
	return newitem


func CreateGearItemLoot(item, parts, newname = null, no_enchant = false):
	var diffdata = {boost = 0, prof = false, no_enchant = no_enchant}
	match char_roll_data.diff:
		'easy':
			diffdata.boost = 2
		'medium':
			diffdata.boost = 4
		'hard':
			diffdata.boost = 6
	diffdata.boost += 2 + 0.4 * char_roll_data.lvl + char_roll_data.mf
	if ResourceScripts.game_globals.diff_bonus_loot:
		diffdata.boost *= 1.5
	diffdata.boost = int(diffdata.boost)
	
	if parts is String:
		parts = Items.get_materials_by_grade(parts, item)
	
	var newitem = Item.new()
	newitem.CreateGear(item, parts, diffdata)
	if newname != null:
		newitem.name = newname
	return newitem


func CreateGearItemShop(item, parts, newname = null):
	var diffdata = {boost = 0, shop = true, no_enchant = true}
	if parts is String:
		parts = Items.get_materials_by_grade(parts, item)
	
	var newitem = Item.new()
	newitem.CreateGear(item, parts, diffdata)
	if newname != null:
		newitem.name = newname
	return newitem


func CreateUsableItem(item, amount = 1):
	var newitem = Item.new()
	newitem.CreateUsable(item, amount)
	return newitem

#`count_achievements` is for gear the player did not earn - the test wardrobe
#stocks 88 pieces at once, and each one that carries an achievement would open
#the unlock banner over a screen that is still being built.
func AddItemToInventory(item, dont_duplicate = true, count_achievements = true):
#	item.inventory = ResourceScripts.game_res.items
	if count_achievements and item.get("itembase") != null:
		input_handler.achievements.try_add_item_achimnt(item.itembase)
	if dont_duplicate && item.stackable == false:
		var duplicate = get_duplicate_id_if_exist(item)
		if duplicate != null:
			ResourceScripts.game_res.items[duplicate].amount += 1
			item.amount = 0
			return
	if item.stackable == false:
		item.id = "i" + str(ResourceScripts.game_res.itemcounter)
		ResourceScripts.game_res.items[item.id] = item
		ResourceScripts.game_res.itemcounter += 1
	else:
		var id = get_item_id_by_code(item.itembase)
		if id != null:
			ResourceScripts.game_res.items[id].amount += item.amount
		else:
			item.id = "i" + str(ResourceScripts.game_res.itemcounter)
			ResourceScripts.game_res.items[item.id] = item
			ResourceScripts.game_res.itemcounter += 1


#For an item already in the inventory that has just been changed (improved to a new quality, say): if it now
#matches another stack it joins that stack, rather than keeping a row of its own. Equipped gear stays put.
func restack_item(item):
	if item.owner != null:
		return
	var duplicate = get_duplicate_id_if_exist(item, item)
	if duplicate == null:
		return
	ResourceScripts.game_res.items[duplicate].amount += item.amount
	item.amount = 0
	#erased here as well: amount_set only defers the removal, and a list redrawn on the next idle_frame can run first
	ResourceScripts.game_res.items.erase(item.id)


func remove_item(item):
	var duplicate = get_duplicate_id_if_exist(item)
	if duplicate != null:
		ResourceScripts.game_res.items[duplicate].amount -= 1
	else:
		item.amount = 0
		ResourceScripts.game_res.items.erase(item.id)


func get_item_id_by_code(itembase):
	return ResourceScripts.game_res.get_item_id_by_code(itembase)


func disconnect_text_tooltip(node):
	if node == null or !is_instance_valid(node):
		return
	if node.is_connected("mouse_entered",self,'showtexttooltip'):
		node.disconnect("mouse_entered",self,'showtexttooltip')

#"anchor" is what the panel is placed against, when that is not the thing being hovered. A row
#inside a card wants the whole card stood clear of, not just itself: placed against the row,
#a tall tooltip covers the rows under it and the buttons on them.
func connecttexttooltip(node, text, move_right = false, tooltip_node = null, anchor = null):
	if node.is_connected("mouse_entered",self,'showtexttooltip'):
		node.disconnect("mouse_entered",self,'showtexttooltip')
	node.connect("mouse_entered",self,'showtexttooltip', [node, text, move_right, tooltip_node, anchor])

func character_type_key(person):
	var class_code = person.get_stat('slave_class')
	if class_code == 'servant_notax':
		class_code = 'servant'
	return "CHARTYPE" + class_code.to_upper()


func character_type_name(person):
	var key = character_type_key(person)
	if person.get_stat('sex') != 'male':
		key += "F"
	return tr(key)


func character_type_tooltip(person):
	var result = "[center]{color=yellow|" + character_type_name(person) + "}[/center]"
	var description_key = character_type_key(person) + "DESCRIPT"
	var description = tr(description_key)
	if description != description_key:
		result += "\n\n" + person.translate(description)
	return result


func get_character_personality_tooltip(personality):
	var text = tr("INFOPERSONALITY")
	return highlight_current_personality_bonus_tooltip(text, personality)

func highlight_current_personality_bonus_tooltip(text, personality):
	if personality == null:
		return text
	var personality_name = tr("PERSONALITYNAME" + personality.to_upper())
	var section_start = text.find("[center]" + personality_name + "[/center]")
	if section_start == -1:
		return text
	var section_end = text.find("\n[center]", section_start + 1)
	if section_end == -1:
		section_end = text.length()
	var section = text.substr(section_start, section_end - section_start)
	return text.substr(0, section_start) + "{color=green|" + section + "}" + text.substr(section_end, text.length() - section_end)

func showtexttooltip(node, text, move_right, tooltip_node = null, anchor = null):
	if node == null or !is_instance_valid(node) or !node.is_visible_in_tree():
		return
	var texttooltip = tooltip_node
	if texttooltip == null or !is_instance_valid(texttooltip):
		texttooltip = input_handler.get_spec_node(input_handler.NODE_TEXTTOOLTIP) #input_handler.GetTextTooltip()
	texttooltip.showup(node, text, move_right, anchor)

func connectitemtooltip(node, item):
	if node.is_connected("mouse_entered",item,'tooltip'):
		node.disconnect("mouse_entered",item,'tooltip')
	node.connect("mouse_entered",item,'tooltip', [node])


func connectitemtooltip_v2(node, item, tooltip_node = null):
	for dir in node.get_signal_connection_list("mouse_entered"):
		node.disconnect(dir.signal, dir.target, dir.method)
#	if node.is_connected("mouse_entered",item,'tooltip_v2'):
#		node.disconnect("mouse_entered",item,'tooltip_v2')
	node.connect("mouse_entered",item,'tooltip_v2', [node, tooltip_node])


func disconnect_temp_item_tooltip(node):
	if node.is_connected("mouse_entered",self,'tempitemtooltip'):
		node.disconnect("mouse_entered",self,'tempitemtooltip')

func connecttempitemtooltip(node, item, mode, tooltip_node = null):
	if node.is_connected("mouse_entered",self,'tempitemtooltip'):
		node.disconnect("mouse_entered",self,'tempitemtooltip')
	node.connect("mouse_entered",self,'tempitemtooltip', [node, item, mode, tooltip_node])
#	node.connect("mouse_entered",item,'tooltip_v2', [node])

func tempitemtooltip(targetnode, item, mode, tooltip_node = null):
	var node = tooltip_node
	if node == null or !is_instance_valid(node):
		node = input_handler.get_spec_node(input_handler.NODE_ITEMTOOLTIP) #input_handler.GetItemTooltip()
	var data = {}
	var text = '[center]' + item.name + '[/center]\n' + item.descript
	data.text = text
	data.item = item
	data.icon = item.icon
	data.price = str(item.price)
	data.amount = ResourceScripts.game_res.get_item_amount(item.code)
	node.showup(targetnode, data, mode)

#The dungeon's races, as icons - the plain text tooltip cannot hold images, so this one has its own panel.
func connectracetooltip(node, location):
	if node.is_connected("mouse_entered", self, 'showracetooltip'):
		node.disconnect("mouse_entered", self, 'showracetooltip')
	node.connect("mouse_entered", self, 'showracetooltip', [node, location])


func showracetooltip(node, location):
	if node == null or !is_instance_valid(node) or !node.is_visible_in_tree():
		return
	input_handler.get_spec_node(input_handler.NODE_RACETOOLTIP).showup(node, location)


func connectskilltooltip(node, skill, character):
	if node.is_connected("mouse_entered",self,'showskilltooltip'):
		node.disconnect("mouse_entered",self,'showskilltooltip')
	node.connect("mouse_entered",self,'showskilltooltip', [skill,node,character])

func showskilltooltip(skill, node, character):
	var skilltooltip = input_handler.get_spec_node(input_handler.NODE_SKILLTOOLTIP) #input_handler.GetSkillTooltip()
	skilltooltip.showup(node, skill, character)

func skill_tree_summary(person, mastery_id):
	var text = tr("SKILLTREE_SCHOOL_" + mastery_id.to_upper()) + "\n"
	text += _report_text("SKILLTREE_SPENT", [person.tree_points_spent(mastery_id)]) + "\n"
	text += _report_text("SKILLTREE_FREE_POINTS", [person.tree_points_free(mastery_id)])
	return text

#a skill tree node, drawn like the skill tooltips (SkillToolTip.showup_tree)
func connecttreenodetooltip(node, character, mastery, node_id, icon):
	if node.is_connected("mouse_entered", self, 'showtreenodetooltip'):
		node.disconnect("mouse_entered", self, 'showtreenodetooltip')
	node.connect("mouse_entered", self, 'showtreenodetooltip', [node, character, mastery, node_id, icon])

func showtreenodetooltip(node, character, mastery, node_id, icon):
	var skilltooltip = input_handler.get_spec_node(input_handler.NODE_SKILLTOOLTIP)
	skilltooltip.showup_tree(node, character, mastery, node_id, icon)

#the node's button was rebuilt under the mouse: an open tooltip of that node follows it
func refreshtreenodetooltip(node, character, mastery, node_id, icon):
	var skilltooltip = input_handler.get_spec_node(input_handler.NODE_SKILLTOOLTIP, null, false)
	skilltooltip.refresh_tree(node, character, mastery, node_id, icon)

func closeskilltooltip():
	var skilltooltip = input_handler.get_spec_node(input_handler.NODE_SKILLTOOLTIP) #input_handler.GetSkillTooltip()
	skilltooltip.set_process(false)
	skilltooltip.hide()

func connectgallerytooltip(node, scene_name):
	if node.is_connected("mouse_entered",self,'showgallerytooltip'):
		node.disconnect("mouse_entered",self,'showgallerytooltip')
	node.connect("mouse_entered",self,'showgallerytooltip', [scene_name, node])

func showgallerytooltip(scene_name, node):
	var gallerytooltip = input_handler.get_spec_node(input_handler.NODE_GALLERYTOOLTIP) #input_handler.GetSkillTooltip()
	gallerytooltip.showup(node, scene_name)

func closegallerytooltip():
	var gallerytooltip = input_handler.get_spec_node(input_handler.NODE_GALLERYTOOLTIP) #input_handler.GetSkillTooltip()
	gallerytooltip.set_process(false)
	gallerytooltip.hide()

func connectclasstooltip(node, person, classid):
	if node.is_connected("mouse_entered",self,'showclasstooltip'):
		node.disconnect("mouse_entered",self,'showclasstooltip')
	node.connect("mouse_entered",self,'showclasstooltip', [node, person, classid])

func showclasstooltip(node, person, classdata):
	var classtooltip = input_handler.get_spec_node(input_handler.NODE_CLASSTOOLTIP)
	classtooltip.showup(node, person, classdata)

func closeclasstooltip():
	var classtooltip = input_handler.get_spec_node(input_handler.NODE_CLASSTOOLTIP)
	classtooltip.set_process(false)
	classtooltip.hide()

#func disconnectitemtooltip(node, item):
#	if node.is_connected("mouse_entered",item,'tooltip'):
#		node.disconnect("mouse_entered",item,'tooltip')

func connectmaterialtooltip(node, material, bonustext = '', type = null, tooltip_node = null):
	if node.is_connected("mouse_entered",self,'mattooltip'):
		node.disconnect("mouse_entered",self,'mattooltip')
	if type == null:
		type = 'materialowned'
	node.connect("mouse_entered",self,'mattooltip', [node, material, bonustext, type, tooltip_node])

func disconnect_material_tooltip(node):
	if node.is_connected("mouse_entered",self,'mattooltip'):
		node.disconnect("mouse_entered",self,'mattooltip')

#'tooltip_node' names a panel to use instead of the shared one, the way connecttexttooltip and
#connectmaterialtooltip already take one. A caller drawing inside a CanvasLayer needs it: that
#layer is painted over everything at the tree root whatever order they were added in, so the
#shared panel would come up behind the very card that asked for it.
func connectslavetooltip(node, person, tooltip_node = null):
	if node.is_connected("mouse_entered",self,'slavetooltip'):
		node.disconnect("mouse_entered",self,'slavetooltip')
	node.connect("mouse_entered",self,'slavetooltip', [node, person, tooltip_node])

func slavetooltip(targetnode, person, tooltip_node = null):
	var node = tooltip_node
	if node == null or !is_instance_valid(node):
		node = input_handler.get_spec_node(input_handler.NODE_SLAVETOOLTIP) #input_handler.GetSlaveTooltip()
	node.showup(targetnode, person)

func get_food_info_text(item):
	if item.type != 'food':
		return ''
	var res = "\n\n%s: {color=%s|%s}" % [tr("FOODDEMAND"),
		variables.food_demand_colors[item.demand], tr("FOODDEMAND" + item.demand.to_upper())]
	res += "\n%s: %d" % [tr("FOODVALUE"), item.food_value]
	if item.has('food_buff') and Effectdata.effect_table.has(item.food_buff):
		for buff in Effectdata.effect_table[item.food_buff].get('buffs', []):
			#buff descriptions escape their percent signs for Buff.get_tooltip()
			res += "\n{color=green|%s}" % tr(buff.description).replace("%%", "%")
	return res


func get_food_char_text(item, person):
	if item.type != 'food':
		return ''
	var res = ''
	if person.food.is_liked(item.code):
		res += "\n{color=green|%s}" % tr("FOODTOOLTIPLIKED")
	if !person.food.ignores_demand() and person.food.get_food_rank(item.code) < person.food.get_demand_rank():
		res += "\n{color=red|%s}" % tr("FOODTOOLTIPBELOWDEMAND")
	return res


#the noble classes a character would lose as a slave, '' when none (or a unique one, left to their story)
func noble_class_names(person):
	if person == null or person.is_unique():
		return ''
	var names = []
	for prof in person.get_noble_classes():
		names.push_back(tr(classesdata.professions[prof].name))
	return PoolStringArray(names).join(", ")


#the yes/no question asked before such a character is enslaved, '' when there is nothing to ask
func noble_loss_question(person):
	var names = noble_class_names(person)
	if names == '':
		return ''
	return person.translate(tr("NOBLE_LOSS_CONFIRM")).replace("{classes}", names)


func get_character_demand_tooltip(person, demand = null):
	if demand == null:
		demand = person.get_food_demand()
	var text = "[center]{color=yellow|%s}[/center]\n%s" % [tr("DEMAND"), tr("DEMANDDESCRIPT")]
	if person.food.ignores_demand():
		text += "\n{color=green|%s}" % tr("DEMANDSLAVEEXEMPT" if person.get_stat('slave_class') in ['slave', 'slave_trained'] else "DEMANDBROKENEXEMPT")
	var top_tier = variables.food_demand_order[variables.food_demand_order.size() - 1]
	for tier in variables.food_demand_order:
		var active = tier == demand
		var tier_name = tr("FOODDEMAND" + tier.to_upper())
		if !active:
			tier_name = "{color=%s|%s}" % [variables.food_demand_colors[tier], tier_name]
		var block = "[center]%s[/center]" % tier_name
		block += "\n" + get_demand_requirement_text(tier)
		block += "\n" + tr("FOODDEMAND" + tier.to_upper() + "DESCRIPT")
		if tier == top_tier:
			block += "\n" + tr("DEMANDLODGING")
		if active:
			block = "{color=green|%s}" % block
		text += "\n\n" + block
	return text


func get_demand_requirement_text(tier):
	var fame = variables.food_demand_by_fame.get(tier, null)
	var value = variables.food_demand_by_value.get(tier, null)
	if fame == null and value == null:
		return tr("DEMANDREQNONE")
	return tr("DEMANDREQ") % [fame, value]


func get_food_state_tooltip(person):
	var st = person.food.get_state()
	if st.state == 'starving':
		return ("[center]{color=red|%s}[/center]\n%s" %
			[tr("FOODSTATESTARVING"), tr("TRAITEFFECTSTARVE").replace("%%", "%")])
	if st.state == 'none':
		return "[center]%s[/center]\n%s" % [tr("FOODSTATENONE"), tr("FOODSTATENONEDESCRIPT")]
	var item = Items.materiallist[st.meal]
	var res = "[center]%s[/center]" % (tr("FOODSTATELASTMEAL") % item.name)
	res += "\n" + tr("FOODSTATEFEDFOR") % st.fed
	if item.has('food_buff') and Effectdata.effect_table.has(item.food_buff):
		for buff in Effectdata.effect_table[item.food_buff].get('buffs', []):
			res += "\n{color=green|%s}" % tr(buff.description).replace("%%", "%")
	if st.state == 'poor':
		res += "\n{color=red|%s}" % tr("TRAITEFFECTCHEAPFOOD").replace("%%", "%")
	return res


func get_food_warning(person):
	if person == null or person.food == null:
		return ''
	return person.food.predict_meal_problem()


func get_sleep_warning(person):
	if person == null:
		return ''
	return ResourceScripts.game_res.sleep_warning(person.id)


func get_food_warning_tooltip(person, state):
	if state == 'starve':
		return "[center]{color=red|%s}[/center]\n%s" % [
			tr("CARDWARNFOODNONE"), tr("CARDWARNFOODNONEDESCRIPT")]
	var demand_name = tr("FOODDEMAND" + person.food.get_demand().to_upper())
	return "[center]{color=red|%s}[/center]\n%s\n%s" % [
		tr("CARDWARNFOODPOOR"),
		_report_text("CARDWARNFOODPOORDESCRIPT", [demand_name]),
		tr("TRAITEFFECTCHEAPFOOD").replace("%%", "%")]


func get_sleep_warning_tooltip(person, state):
	if state == 'none':
		return "[center]{color=red|%s}[/center]\n%s\n%s" % [
			tr("CARDWARNBEDNONE"), tr("CARDWARNBEDNONEDESCRIPT"),
			tr("SLEPTROUGH").replace("%%", "%")]
	var demand_name = tr("FOODDEMAND" + person.food.get_demand().to_upper())
	return "[center]{color=red|%s}[/center]\n%s\n%s" % [
		tr("CARDWARNBEDPOOR"),
		_report_text("CARDWARNBEDPOORDESCRIPT", [demand_name]),
		tr("SLEEPDEMANDUNMET")]


func mattooltip(targetnode, material, bonustext = '', type = 'materialowned', tooltip_node = null):
	var image
	var node = tooltip_node
	if node == null or !is_instance_valid(node):
		node = input_handler.get_spec_node(input_handler.NODE_ITEMTOOLTIP) #input_handler.GetItemTooltip()
	var data = {}
	var text = material.descript #'[center]' + material.name + '[/center]\n' + material.descript
	text += get_food_info_text(material)
	data.text = text + bonustext
	data.item = material
	data.icon = material.icon
	data.price = str(material.price)
	data.type = material.type
	if ResourceScripts.game_res.materials[material.code] > 0:
		data.amount = ResourceScripts.game_res.materials[material.code]
	else:
		type = 'material'
	
	node.showup(targetnode, data, type)



#Slot traits first, category by category, then the buffs, body upgrades and traits that take no slot.
func get_traitlist_for_char(person):
	var by_category = {}
	for category in Traitdata.catalogue.categories:
		by_category[category] = []
	var others = []
	for b in person.get_all_buffs():
		if !b.tags.has('show_in_traits'): continue
		var text = person.translate(b.description)
#		text += build_relationship_buff_names_text(person, b)
		others.append({
			icon = b.icon,
			text = text
		})
	var upgrades_entry = get_body_upgrades_trait_entry(person)
	if upgrades_entry != null:
		others.append(upgrades_entry)
	for code in person.get_traits_by_arg('visible', true):
		var entry = get_trait_entry(person, code)
		if entry.has('category'):
			by_category[entry.category].append(entry)
		else:
			others.append(entry)
	var traitlist = []
	for category in by_category:
		traitlist += by_category[category]
	return traitlist + others


func get_trait_entry(person, code):
	var trdata = Traitdata.traits[code]
	var entry = {trait_code = code}
	var category = trdata.get('category', '')
	if category != '':
		entry.category = category
	if person.is_trait_hidden(code):
		entry.name = tr("TRAITUNKNOWN")
		entry.text = get_trait_flavor_text(person.translate(tr("TRAITHIDDENTOOLTIP")))
		entry.text_with_name = get_trait_tooltip_head(entry.name, get_trait_tag_line(category)) + entry.text
		entry.icon = HIDDEN_TRAIT_ICON
		entry.complex_icon = true
		return entry
	entry.name = tr(trdata.name)
	#named for what the character is, as a class's altname is: Succubus, Incubus for a man
	if trdata.has('altname') and person.checkreqs(trdata.altnamereqs):
		entry.name = tr(trdata.altname)
	if trdata.has('tier'):
		entry.text = get_faith_tiers_text(person, trdata)
	elif trdata.has('line'):
		entry.text = get_trait_stages_text(person, trdata)
	else:
		entry.text = get_trait_effects_text(person, code)
	entry.text_with_name = get_trait_tooltip_head(entry.name, get_trait_tag_line(category, trdata.tags)) + entry.text
	if trdata.tags.has('simple_icon'):
		entry.icon = trdata.icon
	else:
		entry.complex_icon = true
		if trdata.has('icon') and trdata.icon != null:
			entry.icon = trdata.icon
		if trdata.has('cross') and trdata.cross:
			entry.cross = true
		if trdata.tags.has('positive'):
			entry.positive = true
		if trdata.tags.has('negative'):
			entry.negative = true
			#How far the practice room has talked them out of it. Only worth saying once
			#the work has started - a nought on every bad habit is noise.
			var mended = person.get_trait_correction(code)
			if mended > 0 and category == 'mental':
				entry.correction = mended
				var line = "\n" + tr("TRAITCORRECTION") % int(round(mended))
				entry.text += line
				entry.text_with_name += line
	#the description goes under everything the trait does
	var flavor = get_trait_flavor(person, code)
	if flavor != '':
		var flavor_line = "\n" + get_trait_flavor_text(flavor)
		entry.text += flavor_line
		entry.text_with_name += flavor_line
	return entry


func get_trait_effects_text(person, code):
	var desc = person.translate(Traitdata.traits[code].descript)
	var bonus_desc = person.try_get_bonus_mastery_desc(code)
	if !bonus_desc.empty():
#		desc += "\n" + bonus_desc
		#it's a crude patch for monster_mastery descriptions, as they are same as names
		#at the moment. Ideally there should be some systematic solution for traits, wich are
		#also buffs, and therefore needs name in description
		desc = bonus_desc
	var vows = get_trait_vows(person, code)
	if vows != '':
		desc += "\n" + vows
	return desc


#the optional TRAIT<CODE>VOWS line, '' when the trait asks nothing
func get_trait_vows(person, code):
	var key = "TRAIT" + code.to_upper() + "VOWS"
	if tr(key) == key:
		return ''
	return person.translate(tr(key))


#A faith shows its whole ladder, the character's own rung lit and the others dimmed.
func get_faith_tiers_text(person, trdata):
	var lines = []
	for tier in range(1, 4):
		var code = 'faith_%s_%d' % [trdata.faith, tier]
		var head = "%s %s" % [["I", "II", "III"][tier - 1], tr("TRAITFAITH_TIER_%d" % tier)]
		var effects = person.translate(Traitdata.traits[code].descript)
		var vows = get_trait_vows(person, code)
		if vows != '':
			effects += " " + vows
		if tier == trdata.tier:
			lines.append("{color=yellow|%s}: %s" % [head, effects])
		else:
			lines.append("[color=%s]%s: %s[/color]" % [TRAIT_TOOLTIP_MUTED, head, effects])
	return PoolStringArray(lines).join("\n")


#A growing trait shows every stage, its own lit. A stage nobody has reached yet in any game is
#only "???", and how to reach it is never said.
func get_trait_stages_text(person, trdata):
	var lines = []
	var stage = 1
	while Traitdata.traits.has('%s_%d' % [trdata.line, stage]):
		var code = '%s_%d' % [trdata.line, stage]
		var data = Traitdata.traits[code]
		if stage == trdata.stage:
			lines.append("{color=yellow|%s}: %s" % [tr(data.name), person.translate(data.descript)])
		elif stage < trdata.stage or input_handler.progress_data.seen_trait_stages.has(code):
			lines.append("[color=%s]%s: %s[/color]" % [TRAIT_TOOLTIP_MUTED, tr(data.name), person.translate(data.descript)])
		else:
			lines.append("[color=%s]???[/color]" % TRAIT_TOOLTIP_MUTED)
		stage += 1
	return PoolStringArray(lines).join("\n")


#the optional TRAIT<CODE>FLAVOR line, '' when the trait has none; a story rename brings its own
func get_trait_flavor(person, code):
	var data = Traitdata.traits[code]
	var key = data.get('flavor_key', "TRAIT" + code.to_upper() + "FLAVOR")
	#a faith's steps share TRAITFAITH_<GOD>FLAVOR unless a step has its own
	if tr(key) == key and data.has('faith'):
		key = "TRAITFAITH_" + data.faith.to_upper() + "FLAVOR"
	if tr(key) == key:
		return ''
	return person.translate(tr(key))


func get_trait_tooltip_head(name, tag_line):
	var text = "[center][font=%s]{color=yellow|%s}[/font][/center]\n" % [TRAIT_TOOLTIP_NAME_FONT, name]
	if tag_line != '':
		text += "[font=%s]%s[/font]\n" % [TRAIT_TOOLTIP_TAG_FONT, tag_line]
	return text


#"Mental · Permanent · Negative"
func get_trait_tag_line(category, tags = []):
	var parts = []
	if category != '':
		parts.append("{color=%s|%s}" % [Traitdata.catalogue.categories[category].color, tr("TRAITCATEGORYNAME_" + category.to_upper())])
	for tag in ['permanent', 'positive', 'negative']:
		if tags.has(tag):
			parts.append("[color=%s]%s[/color]" % [TRAIT_TOOLTIP_TAG, tr("TRAITTAG_" + tag.to_upper())])
	return PoolStringArray(parts).join("[color=%s] · [/color]" % TRAIT_TOOLTIP_MUTED)


func get_trait_flavor_text(text):
	return "[font=%s][color=%s]%s[/color][/font]" % [TRAIT_TOOLTIP_FLAVOR_FONT, TRAIT_TOOLTIP_MUTED, text]


func get_trait_category_color(category):
	return Color(variables.hexcolordict[Traitdata.catalogue.categories[category].color])


func get_empty_trait_slot_text(category):
	return get_trait_tooltip_head(tr("TRAITSLOT_EMPTY"), get_trait_tag_line(category)) + get_trait_flavor_text(tr("TRAITSLOT_EMPTYDESCRIPT"))


#Every body upgrade a character carries, as one icon in the trait row with one tooltip naming them all -
#the way the maxed factors share b_factor_maxed. The upgrades' own traits are hidden (visible = false),
#so this is the only sign of them in a trait row. null when the character carries none.
const BODY_UPGRADES_TRAIT_ICON = "res://assets/images/iconsskills/icon_blood_explosion.png"

func get_body_upgrades_trait_entry(person):
	var lines = []
	for code in person.get_body_upgrades():
		var data = Traitdata.body_upgrades.get(code)
		if data == null:
			continue
		lines.append("{color=yellow|" + tr(data.name) + "}: " + person.translate(tr(data.descript)))
	if lines.empty():
		return null
	return {
		icon = BODY_UPGRADES_TRAIT_ICON,
		text = "[center]" + tr("BODYRITE_TITLE") + "[/center]\n" + PoolStringArray(lines).join("\n"),
	}


#Grey enough to read as "being scrubbed out", translucent enough to leave the icon legible.
const TRAIT_CORRECTION_COLOR = Color(0.1, 0.1, 0.1, 0.55)


const TRAIT_FRAME = "res://assets/images/iconstraits/grey.png"
const HIDDEN_TRAIT_ICON = "res://assets/Textures_v2/icon_question_small.png"
const TRAIT_CATEGORY_FRAME = "res://assets/images/iconstraits/frame_category.png"
const TRAIT_CATEGORY_FRAME_EMPTY = "res://assets/images/iconstraits/frame_category_empty.png"
#a slot trait sits on a dark ground, so its frame alone tells the category
const TRAIT_CATEGORY_TILE = Color(0.24, 0.23, 0.27)
const TRAIT_TOOLTIP_MUTED = "#a59f93"
const TRAIT_TOOLTIP_TAG = "#b49a62"
const TRAIT_TOOLTIP_NAME_FONT = "res://assets/Fonts_v2/FontThemes/NOTO_SANS_Bold_24px.tres"
const TRAIT_TOOLTIP_TAG_FONT = "res://assets/Fonts_v2/FontThemes/NOTO_SANS_Regular_20px.tres"
const TRAIT_TOOLTIP_FLAVOR_FONT = "res://assets/Fonts_v2/FontThemes/NOTO_SERIF_Italic_20px.tres"
const TRAIT_CROSS = "res://assets/images/iconstraits/cross.png"
const TRAIT_PLATE = "res://assets/Textures_v2/CHAR_INFO/traitpanel/button_traits_universal.png"


#The two templates build_traitlist_for_char() duplicates, made for a container that has none.
#Five panels carry them in their own scenes; this is for the ones that do not, so a trait row
#can be put anywhere without the same subtree being drawn by hand in another scene file.
func ensure_trait_templates(node, size = 50):
	if node.has_node('Button') and node.has_node('Button2'):
		return
	if !node.has_node('Button2'):
		var simple = TextureRect.new()
		simple.name = 'Button2'
		simple.visible = false
		simple.expand = true
		simple.rect_min_size = Vector2(size, size)
		var label = Label.new()
		label.name = 'Label'
		label.visible = false
		simple.add_child(label)
		node.add_child(simple)
	if node.has_node('Button'):
		return
	var button = TextureButton.new()
	button.name = 'Button'
	button.visible = false
	button.expand = true
	button.rect_min_size = Vector2(size, size)
	button.texture_normal = load(TRAIT_FRAME)
	#the picture, the cross over it, the plate (a category frame, clear inside) over both, inset like the
	#character card's tiles - the order they are added in is the order they paint in
	for part in [['icon', null, 3], ['cross', TRAIT_CROSS, 3], ['TextureRect', TRAIT_PLATE, 0]]:
		var piece = TextureRect.new()
		piece.name = part[0]
		piece.expand = true
		piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if part[1] != null:
			piece.texture = load(part[1])
		piece.anchor_right = 1.0
		piece.anchor_bottom = 1.0
		piece.margin_left = part[2]
		piece.margin_top = part[2]
		piece.margin_right = -part[2]
		piece.margin_bottom = -part[2]
		if part[0] == 'cross':
			piece.visible = false
		button.add_child(piece)
	node.add_child(button)


func build_traitlist_for_char(person, node):
	var traitlist = get_traitlist_for_char(person)
	input_handler.ClearContainer(node, ['Button', 'Button2'])
	for entry in traitlist:
		var tooltip_text = entry.text
		if entry.has("text_with_name"):
			tooltip_text = entry.text_with_name
		if !entry.has("complex_icon"):
			var button = input_handler.DuplicateContainerTemplate(node, 'Button2')
			if entry.icon is String:
				button.texture = load(entry.icon)
			else:
				button.texture = entry.icon
			button.get_node("Label").hide()
			connecttexttooltip(button, tooltip_text)
		else:
			var button = input_handler.DuplicateContainerTemplate(node, 'Button')
			connecttexttooltip(button, tooltip_text)
			fill_trait_button(button, entry)


#A complex trait icon: a slot trait gets its category's frame on a dark ground (red if negative), an
#empty slot the frame alone, dashed; the rest keep the green or red ground.
func fill_trait_button(button, entry):
	if entry.has('icon'):
		if entry.icon is String:
			button.get_node('icon').texture = load(entry.icon)
		else:
			button.get_node('icon').texture = entry.icon
	#The habit being worked out of somebody fills its own icon from the bottom as it
	#goes. The overlay is made here rather than put in each panel's scene: five scenes
	#draw trait icons from this one function, and a sixth added later would silently
	#miss out.
	var fill = button.get_node_or_null('Correction')
	if fill == null and entry.has('correction'):
		fill = ColorRect.new()
		fill.name = 'Correction'
		fill.color = TRAIT_CORRECTION_COLOR
		#the icon under it keeps the tooltip - the overlay must not take the hover
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fill.anchor_left = 0.0
		fill.anchor_right = 1.0
		fill.anchor_bottom = 1.0
		fill.margin_left = 0
		fill.margin_right = 0
		fill.margin_bottom = 0
		#added last, so it paints over the icon rather than under it
		button.add_child(fill)
	if fill != null:
		fill.visible = entry.has('correction')
		if fill.visible:
			#the top edge slides down as the work goes on: nothing covered at nought,
			#the whole icon at a hundred
			fill.anchor_top = 1.0 - clamp(entry.correction / 100.0, 0.0, 1.0)
			fill.margin_top = 0
	button.get_node('cross').visible = entry.has('cross')
	if entry.has('category'):
		if entry.has('negative'):
			button.texture_normal = load("res://assets/images/iconstraits/red.png")
		else:
			button.texture_normal = load(TRAIT_FRAME)
			button.self_modulate = TRAIT_CATEGORY_TILE
		var plate = button.get_node_or_null('Frame')
		if plate == null:
			plate = button.get_node_or_null('TextureRect')
		if plate != null:
			plate.texture = load(TRAIT_CATEGORY_FRAME_EMPTY if entry.has('empty') else TRAIT_CATEGORY_FRAME)
			plate.self_modulate = get_trait_category_color(entry.category)
		if entry.has('empty'):
			button.modulate.a = 0.6
		return
	if entry.has('cross'):
		return
	if entry.has('positive'):
		button.texture_normal = load("res://assets/images/iconstraits/green.png")
	if entry.has('negative'):
		button.texture_normal = load("res://assets/images/iconstraits/red.png")


#The expanded card's category blocks, each as wide as its slots, an empty slot shown too.
func build_trait_categories_for_char(person, node):
	input_handler.ClearContainer(node, ['Category'])
	var traitlist = get_traitlist_for_char(person)
	var grids = []
	for category in Traitdata.catalogue.categories:
		var entries = []
		for entry in traitlist:
			if entry.get('category', '') == category:
				entries.append(entry)
		var slots = int(person.get_stat('trait_slots_' + category))
		if entries.empty() and slots <= 0:
			continue
		var block = input_handler.DuplicateContainerTemplate(node, 'Category')
		var color = get_trait_category_color(category)
		block.get_node('Head/LineL').color = color
		block.get_node('Head/LineR').color = color
		var icon = block.get_node('Head/Icon')
		icon.texture = load(Traitdata.catalogue.categories[category].icon)
		icon.self_modulate = color
		connecttexttooltip(icon, tr("TRAITCATEGORYNAME_" + category.to_upper()))
		var items = block.get_node('Items')
		for entry in entries:
			var button = input_handler.DuplicateContainerTemplate(items, 'Button')
			connecttexttooltip(button, entry.text_with_name)
			fill_trait_button(button, entry)
		for i in range(slots - entries.size()):
			var button = input_handler.DuplicateContainerTemplate(items, 'Button')
			connecttexttooltip(button, get_empty_trait_slot_text(category))
			fill_trait_button(button, {category = category, empty = true})
		items.columns = max(1, max(entries.size(), slots))
		grids.append(items)
	size_trait_blocks(node, grids)


const TRAIT_TILE_MIN = 24

#The card has no height to spare: the blocks stay in one row and a crowded row gets smaller tiles.
func size_trait_blocks(node, grids):
	var room = node.get_parent().rect_size.x
	if grids.empty() or room <= 0:
		return
	var head = grids[0].get_parent().get_node('Head')
	var head_width = head.get_node('Icon').rect_min_size.x + 2 * head.get_constant('separation')
	var gap = grids[0].get_constant('hseparation')
	var size = grids[0].get_node('Button').rect_min_size.x
	while size > TRAIT_TILE_MIN:
		var width = node.get_constant('separation') * (grids.size() - 1)
		for items in grids:
			width += max(head_width, items.columns * (size + gap) - gap)
		if width <= room:
			break
		size -= 1
	for items in grids:
		for button in items.get_children():
			button.rect_min_size = Vector2(size, size)


#On the expanded card everything without a slot category rides with the buffs, as a plain icon.
func add_uncategorized_traits_to_buffs(person, node):
	for entry in get_traitlist_for_char(person):
		if entry.has('category') or !entry.has('icon') or entry.icon == null:
			continue
		#a simple-icon trait is already in the row as its own buff
		if entry.has('trait_code') and Traitdata.make_buff_for_trait(entry.trait_code) != null:
			continue
		var newnode = input_handler.DuplicateContainerTemplate(node, 'Button')
		newnode.texture = load(entry.icon) if entry.icon is String else entry.icon
		newnode.get_node("Label").hide()
		connecttexttooltip(newnode, entry.get('text_with_name', entry.text))


func build_training_traitlist(person, node):
	input_handler.ClearContainer(node, ['Button'])
	for tr in person.get_traits_by_tag('training') + person.get_traits_by_tag('servant_training'):
		if tr in ['untrained', 'training_broke_in']:
			continue
		var upgrade_data = Traitdata.traits[tr]
		var button = input_handler.DuplicateContainerTemplate(node, 'Button')
		var text = '[center]'+tr(upgrade_data.name)+'[/center]\n'
		text += build_desc_for_bonusstats(upgrade_data.bonusstats)
		text += person.translate(tr(upgrade_data.descript))
		connecttexttooltip(button, text)
#		button.self_modulate = Color(variables.hexcolordict.green)
		if upgrade_data.icon is String:
			button.get_node('icon').texture = load(upgrade_data.icon)
		else:
			button.get_node('icon').texture = upgrade_data.icon



const SEX_TRAINING_PROGRESS = {
	novice = 0,
	skilled = 50,
	mastered = 100,
}

const SEX_TRAINING_MASTERY = {
	penetration = [["missionary", "missionaryanal"], ["doggy", "doggyanal"], ["lotus", "lotusanal"], ["revlotus", "revlotusanal"], ["ontop", "ontopanal"]],
	pussy = [["missionary"], ["doggy"], ["lotus"], ["revlotus"], ["ontop"]],
	anal = [["missionaryanal"], ["doggyanal"], ["lotusanal"], ["revlotusanal"], ["ontopanal"]],
	petting = [["fondletits", "titjob"], ["handjob", "fingering", "assfingering"], ["footjob", "massagefoot"], ["fisting", "analfisting"]],
	oral = [["kiss"], ["sucknipples"], ["rimjob"], ["cunnilingus", "blowjob"]],
	tail = [["tailjob", "inserttailv"], ["inserttaila"]],
}

const SEX_ACTION_KEYS = {
	missionary = "SEXACTION_MISSIONARY",
	missionaryanal = "SEXACTION_MISSIONARY_ANAL",
	doggy = "SEXACTION_DOGGY_STYLE",
	doggyanal = "SEXACTION_DOGGY_ANAL",
	lotus = "SEXACTION_LOTUS",
	lotusanal = "SEXACTION_LOTUS_ANAL",
	revlotus = "SEXACTION_REVLOTUS",
	revlotusanal = "SEXACTION_REVLOTUSANAL",
	ontop = "SEXACTION_ON_TOP",
	ontopanal = "SEXACTION_ON_TOP_ANAL",
	inserttailv = "SEXACTION_INSERT_TAIL_PUSSY",
	inserttaila = "SEXACTION_INSERT_TAIL_ASS",
	caress = "SEXACTION_CARESS",
	assfingering = "SEXACTION_ASS_FINGERING",
	fingering = "SEXACTION_FINGERING",
	fondletits = "SEXACTION_FONDLE_CHEST",
	footjob = "SEXACTION_FOOTJOB",
	titjob = "SEXACTION_TITJOB",
	handjob = "SEXACTION_HANDJOB",
	frottage = "SEXACTION_FROTTAGE",
	analfisting = "SEXACTION_ANAL_FISTING",
	fisting = "SEXACTION_FISTING",
	massagefoot = "SEXACTION_MASSAGE_WITH_FOOT",
	rimjob = "SEXACTION_RIMJOB",
	cunnilingus = "SEXACTION_CUNNILINGUS",
	blowjob = "SEXACTION_BLOWJOB",
	kiss = "SEXACTION_KISS",
	sucknipples = "SEXACTION_NIPPLE_SUCKING",
	tailjob = "SEXACTION_TAILJOB",
}


func get_sex_training_label(state):
	match state:
		'novice': return tr("SEX_TRAINING_LEVEL_NOVICE")
		'skilled': return tr("SEX_TRAINING_LEVEL_SKILLED")
		'mastered': return tr("SEX_TRAINING_LEVEL_MASTERED")
	return str(state).capitalize()


func build_sex_training_tooltip(person, code, state):
	var text = person.translate(tr("STAT" + code.to_upper() + "DESCRIPT"))
	text += "\n" + tr("CUR_LEVEL_LABEL") + ": " + get_sex_training_label(state)
	var skill_name = code.replace('sex_training_', '')
	if state == 'novice':
		text += "\n\n" + tr("MASTERY_HINT_NOVICE")
	if state == 'skilled' and SEX_TRAINING_MASTERY.has(skill_name):
		var progress = person.get_sex_mastery_progress().get(skill_name, [])
		text += "\n\n" + tr("MASTERY_HINT_SKILLED")
		for group in SEX_TRAINING_MASTERY[skill_name]:
			var labels = []
			var group_done = false
			for action in group:
				labels.append(tr(SEX_ACTION_KEYS.get(action, "SEXACTION_" + action.to_upper())))
				if action in progress:
					group_done = true
			var group_label = PoolStringArray(labels).join(" / ")
			if group_done:
				text += "\n{color=green|" + group_label + "}"
			else:
				text += "\n{color=gray|" + group_label + "}"
	return text


func build_sex_training_rows(person, node):
	input_handler.ClearContainer(node)
	if person == null:
		return 0
	var rows = 0
	var skills = person.get_sex_training()
	for code in skills:
		var state = skills[code]
		#A skill nobody could have started on is not worth a row: no tail, no penis, no pussy
		if code == 'sex_training_tail' and state == 'novice':
			continue
		if code == 'sex_training_penetration' and state == 'novice' and person.get_stat('penis_size') == '':
			continue
		if code == 'sex_training_pussy' and state == 'novice' and person.get_stat('sex') == 'male':
			continue
		var row = input_handler.DuplicateContainerTemplate(node)
		row.get_node("Label").text = tr("CHARINFO_" + code.to_upper())
		row.get_node("ProgressBar").value = SEX_TRAINING_PROGRESS.get(state, 0)
		row.get_node("ProgressBar/Label").text = get_sex_training_label(state)
		connecttexttooltip(row, build_sex_training_tooltip(person, code, state))
		rows += 1
	return rows


func build_sex_traits_list(person, node, capacity_label = null):
	input_handler.ClearContainer(node)
	if person == null:
		return
	var all_traits = person.get_all_sex_traits()
	var all_traits_known = true
	for code in all_traits:
		if !all_traits[code]:
			all_traits_known = false
			break
	if all_traits_known:
		for code in person.get_unlocked_sex_traits():
			var button = input_handler.DuplicateContainerTemplate(node)
			button.pressed = person.check_trait(code)
			button.text = tr(Traitdata.sex_traits[code].name)
			button.set_meta("sex_trait", code)
			connecttexttooltip(button, person.translate(tr(Traitdata.sex_traits[code].descript)) + sex_trait_conflicts_text(code))
			button.connect("toggled", self, 'toggle_sex_trait', [person, code, node, capacity_label])
	build_known_sex_traits(person, node, all_traits_known)
	update_sex_traits_capacity(person, node, capacity_label)


#The traits the character has met but not unlocked, plus the ones still hidden entirely. They
#sit above the toggles and none of them answers to the capacity limit, which is what the
#"always_disabled" mark says.
func build_known_sex_traits(person, node, all_traits_known):
	var traits = person.get_all_sex_traits()
	if all_traits_known:
		for code in person.get_unlocked_sex_traits():
			if traits.has(code) and traits[code]:
				traits.erase(code)
	for code in traits:
		var trait = Traitdata.sex_traits[code]
		var newnode = input_handler.DuplicateContainerTemplate(node)
		newnode.set_meta("always_disabled", true)
		node.move_child(newnode, 0)
		if traits[code] == true: #trait is known
			newnode.text = tr(trait.name)
			var traittext = person.translate(tr(trait.descript))
			for req in trait.reqs:
				if req.has('code') && req.code == 'action_type':
					traittext += "\n\n" + tr("DISLIKED_ACTIONS_LABEL") + ":[color=aqua] "
					for action in req.value:
						sex_actions_dict[action].givers = []
						sex_actions_dict[action].takers = []
						traittext += sex_actions_dict[action].getname() + ", "
					traittext = traittext.substr(0, traittext.length() - 2) + ".[/color]"
			traittext += sex_trait_conflicts_text(code)
			connecttexttooltip(newnode, traittext)
			newnode.disabled = all_traits_known or ("Dislike" in tr(trait.name))
		else:
			newnode.text = tr("TRAITUNKNOWN")
			connecttexttooltip(newnode, person.translate(tr("TRAITUNKNOWNTOOLTIP")))
			newnode.disabled = true
		newnode.set("custom_fonts/font", input_handler.font_size_calculator(newnode))


func update_sex_traits_capacity(person, node, capacity_label = null):
	var capacity = person.get_stat('sexuals_factor') + 1
	var used = person.get_sex_traits().size()
	if capacity_label != null:
		capacity_label.text = tr("SIBLINGMODULECURRENTCAPACITY") + ': ' + str(used) + "/" + str(capacity)
	for child in node.get_children():
		if child.get_meta("always_disabled", false) == true:
			continue
		child.disabled = capacity - used <= 0 && child.pressed == false


func sex_trait_conflicts_text(code):
	var names = []
	for other in Traitdata.get_sex_trait_conflicts(code):
		names.append(tr(Traitdata.sex_traits[other].name))
	if names.empty():
		return ""
	return "\n\n" + tr("SEXTRAIT_CONFLICTS_LABEL") + ":[color=aqua] " + PoolStringArray(names).join(", ") + ".[/color]"


func toggle_sex_trait(trait_status, person, code, node, capacity_label):
	match trait_status:
		true:
			if !person.check_trait(code):
				person.add_sex_trait(code, true)
				#switching a trait on switched off the ones it conflicts with
				for child in node.get_children():
					if child.has_meta("sex_trait") && child.pressed && !person.get_sex_traits().has(child.get_meta("sex_trait")):
						child.pressed = false
		false:
			if person.check_trait(code):
				person.remove_sex_trait(code, false)
	update_sex_traits_capacity(person, node, capacity_label)


func build_buffs_for_char(person, node, mode):
	input_handler.ClearContainer(node, ['Button'])
	var list
	match mode:
		'mansion': list = person.get_mansion_buffs()
		'combat': list = person.get_combat_buffs()
		'all': list = person.get_all_buffs()
	for i in list:
		if i.tags.has('show_in_traits'): continue
		var newnode = input_handler.DuplicateContainerTemplate(node, 'Button')
		newnode.texture = i.icon
		if i.tags.has('show_amount'):
			newnode.get_node("Label").text = str(i.get_stacks())
		else:
			var tmp = i.get_duration()
			if tmp != null:
				newnode.get_node("Label").text = str(tmp.count)
			else:
				newnode.get_node("Label").hide()
		if i.template.has('bonuseffect'):
			match i.template.bonuseffect:
				'barrier':
					newnode.get_node("Label").show()
					newnode.get_node("Label").text = str(person.shield)
				'lust':
					newnode.get_node("Label").show()
					newnode.get_node("Label").text = str(person.get_stat('lust'))
				'counterattacks':
					newnode.get_node("Label").show()
					newnode.get_node("Label").text = str(person.get_stat('counterattacks'))
				'fed':
					newnode.get_node("Label").show()
					newnode.get_node("Label").text = str(person.get_stat('fed'))
#			match tmp.event:
#				'hours':
#					newnode.get_node("Label").set("custom_colors/font_color",Color(0,0,1))
#				'turns':
#					newnode.get_node("Label").set("custom_colors/font_color",Color(0,1,0))
#				'hits':
#					newnode.get_node("Label").set("custom_colors/font_color",Color(1,0,0))
#				'attacks':
#					newnode.get_node("Label").set("custom_colors/font_color",Color(1,0,0))
		connecttexttooltip(newnode, person.translate(i.description))


func base_stat_text(person, code):
	return base_stat_value_text(person, code) + "/" + base_stat_cap_text(person, code)


func base_stat_value_text(person, code):
	return str(int(floor(person.get_stat(code, true))))


func base_stat_cap_text(person, code):
	var cap = 100 if code == 'sexuals' else int(floor(person.get_stat(code + '_cap')))
	var bonus = int(floor(person.get_stat(code + '_bonus')))
	var text = str(cap)
	if bonus > 0:
		text += " +" + str(bonus)
	elif bonus < 0:
		text += " " + str(bonus)
	return text


func build_attrs_for_char(node, person):
	node.get_node('Portrait').texture = person.get_icon()
	build_sex_icon(node.get_node('sex'), person)
	build_race_icon(node.get_node('race'), person)
	node.get_node('age').texture = images.ages[person.get_stat('age')]
	connecttexttooltip(node.get_node('age'), tr("STATAGE")+": " + tr("SLAVEAGE" + person.get_stat("age").to_upper()))


func build_sex_icon(icon, person):
	icon.texture = images.get_icon(person.get_stat('sex'))
	connecttexttooltip(icon, tr("MSLMSex")+": " + tr("SLAVESEX" + person.get_stat('sex').to_upper()))


func build_race_icon(icon, person):
	icon.texture = races.racelist[person.get_stat('race')].icon
	connecttexttooltip(icon, "[center]{color=green|"+ races.racelist[person.get_stat('race')].name +"}[/center]\n\n"+ person.show_race_description())


func build_desc_for_effect(effect_desc, mul = 1): #stub as it is
	var res = effect_desc
	var amount = int(res)
	res = res.replace(str(amount), str(amount * mul))
	return res


func build_desc_for_bonusstats(bonusstats, mul = 1):
	var text = ""
	for i in bonusstats:
		if i  in ['enchant_capacity', 'enchant_capacity_mod']: 
			continue
		if i == 'weapon_element':
			text += tr("WEAPONELEMENTBASE") + tr("DAMAGETYPE" + bonusstats[i].to_upper()) + "\n"
			continue
		if i == 'weapon_element_ench':
			text += tr("WEAPONELEMENENCHANT") + tr("DAMAGETYPE" + bonusstats[i].to_upper()) + "\n"
			continue
		if bonusstats[i] is bool or bonusstats[i] is Array or bonusstats[i] != 0:
			var bonus
			var data
			var value = bonusstats[i]
			if !(value is bool or value is Array):
				value *= mul
			var change = ''
			if statdata.statdata.has(i):
				data = statdata.statdata[i]
				if data.tags.has('hidden'): 
					continue
				bonus = data.default_bonus
				
			else:
				for suffix in ['add', 'add_part', 'add2', 'add_part2', 'mul', 'mul2', 'set', 'append', 'maxcap', 'mincap']:
					if i.ends_with('_' + suffix):
						data = statdata.statdata[i.trim_suffix('_' + suffix)]
						bonus = suffix
						break
			
			text += get_bonus_name_string(bonus, data, value)
			text += make_bonus_value_string(bonus, data, value) + '\n'
	return text

#raw bbcode, not {color=...}: TextEncoder cannot nest braces and the lore is free text
func race_lore_text(text):
	return "[i][color=#cdbf9f]" + text.strip_edges() + "[/color][/i]"

func get_bonus_name_string(bonus_type, data, value):
	if bonus_type == 'set':
		return ""
	if data.has('container') and data.container == 'resists' and !(value is bool or value is Array) and value >= 100:
		return get_resist_effect_name(data.code).capitalize() + ': '
	else:
		return data.name + ': '

func make_bonus_value_string(bonus_type, data, value):
	var text = ''
	var change = ''
	match bonus_type:
		"add", "add2":
			if data.has('container') and data.container == 'resists' and value >= 100:
				return '{color=green|' + tr("IMMUNITY") + '}'
			text += '{color='
			if data.percent and (!data.has('base_100') or !data.base_100):
				value = value*100
			if value > 0:
				change = '+'
			if value > 0 and !data.tags.has('is_negative') or value < 0 and data.tags.has('is_negative'):
				text += 'green|' + change
			else:
				text += 'red|' + change
			text += str(stepify(value, 0.01))
			if data.percent:
				text += '%'
			text += '}'
		"add_part", "add_part2":
			text += '{color='
			value = value*100
			if value > 0:
				change = '+'
			if value > 0 and !data.tags.has('is_negative') or value < 0 and data.tags.has('is_negative'):
				text += 'green|' + change
			else:
				text += 'red|' + change
			text += str(stepify(value, 0.01)) + '%}'
		"mul", "mul2":
			text += '{color='
			value = value - 1.0
			value = value*100
			if value > 0:
				change = '+'
			if value > 0 and !data.tags.has('is_negative') or value < 0 and data.tags.has('is_negative'):
				text += 'green|' + change
			else:
				text += 'red|' + change
			text += str(stepify(value, 0.01)) + '%}'
		'set':
			if value:
				text = '{color=green|' + tr(data.name + '_TRUE') + '}'
			else:
				text = '{color=red|' + tr(data.name + '_FALSE') + '}'
		'array':
			text += '{color='
			if data.tags.has('is_negative'):
				text += 'red|'
			else:
				text += 'green|'
			for st in value:
				match data.array_type:
					'mastery':
						text += "%s, " % tr(Skilldata.masteries[st].name)
			text = text.trim_suffix(', ')
			text += '}'
	return text

func get_resist_effect_name(stat):
	var effect_id = stat.trim_prefix('resist_')
	if variables.resists_list.has(effect_id):
		return tr("DAMAGETYPE%s" % effect_id.to_upper())
	return tr("EFFECTNAME_%s" % effect_id.to_upper())


func build_oneline_desc_for_bonusstats(bonusstats, mul = 1):
	var text = ""
	for i in bonusstats:
		if i  in ['enchant_capacity', 'enchant_capacity_mod']: 
			continue
		if i == 'weapon_element':
			text += tr("WEAPONELEMENTBASE") + tr("DAMAGETYPE" + bonusstats[i].to_upper()) + ", "
			continue
		if i == 'weapon_element_ench':
			text += tr("WEAPONELEMENENCHANT") + tr("DAMAGETYPE" + bonusstats[i].to_upper()) + ", "
			continue
		if bonusstats[i] is bool or bonusstats[i] is Array or bonusstats[i] != 0:
			var bonus
			var data
			var value = bonusstats[i]
			if !(value is bool or value is Array):
				value *= mul
			var change = ''
			if statdata.statdata.has(i):
				data = statdata.statdata[i]
				if data.tags.has('hidden'): 
					continue
				bonus = data.default_bonus
			else:
				for suffix in ['add', 'add_part', 'add2', 'add_part2', 'mul', 'mul2', 'set', 'append', 'maxcap', 'mincap']:
					if i.ends_with('_' + suffix):
						data = statdata.statdata[i.trim_suffix('_' + suffix)]
						bonus = suffix
						break
			match bonus:
				"add", "add2":
					text += data.name + ': '
					if data.percent:
						value = value*100
					if value > 0:
						change = '+'
					text +=  change
					value = str(stepify(value, 0.01))
					if data.percent:
						value = value + '%'
					text += value + ', '
				"add_part", "add_part2":
					text += data.name + ': '
					value = value*100
					if value > 0:
						change = '+'
					text +=  change
					value = str(stepify(value, 0.01))
					value = value + '%'
					text += value + ', '
				"mul", "mul2":
					text += data.name + ': '
					value = value - 1.0
					value = value*100
					if value > 0:
						change = '+'
					text += change
					value = str(stepify(value, 0.01))
					value = value + '%'
					text += value + ', '
	return text.trim_suffix(', ')


func TextEncoder(text, node = null):
	var tooltiparray = []
	var counter = 0
	var rand_start = text.find("{^")
	while rand_start >= 0:
		var rand_end = text.find("}", rand_start)
		var next_block_start = text.find("{", rand_start + 2)
		var line_end = text.find("\n", rand_start)
		var malformed = rand_end == -1
		if next_block_start != -1 && next_block_start < rand_end:
			malformed = true
		if line_end != -1 && (rand_end == -1 || line_end < rand_end):
			malformed = true
		if malformed:
			print ("error in random formatted text - } not found in string:")
			print (text.substr(rand_start, min(60, text.length() - rand_start)) + "...")
			rand_end = text.length()
			if next_block_start != -1:
				rand_end = min(rand_end, next_block_start)
			if line_end != -1:
				rand_end = min(rand_end, line_end)
			var badtext = text.substr(rand_start, rand_end - rand_start)
			text = text.replace(badtext, badtext.replace("{^", "").replace("}",""))
			break
		else:
			rand_end += 1
		var temptext = text.substr(rand_start, rand_end - rand_start)
		text = text.replace(temptext, temptext.split(":")[randi()%temptext.split(":").size()].replace("{^", "").replace("}",""))
		rand_start = text.find("{^")
	#return text

	while text.find("{") != -1:
		if text.find("}") == -1:
			print ("error in formatted text - } not found in string:")
			print (text.substr(0, 20) + "...")
			text = text + "}"
		var newtext = text.substr(text.find("{"), text.find("}") - text.find("{")+1)
		var newtextarray = newtext.split("|")
		var originaltext = newtextarray[newtextarray.size()-1].replace("}",'')
		newtextarray.remove(newtextarray.size()-1)
		var startcode = ''
		var endcode = ''
		for data1 in newtextarray:
			data1 = data1.replace('{','')
			var data = data1.split("=")
			match data[0]:
				'color':
					startcode += '[color=' + variables.hexcolordict[data[1]] + ']'
					endcode = '[/color]' + endcode
				'url':
					tooltiparray.append(data[1])
					startcode += '[url=' + str(counter) + ']'
					endcode = '[/url]' + endcode
					counter += 1
				'check':
					if input_handler.evaluate(data1.trim_prefix('check=')) == false:
						originaltext = ''
				'random_chat':
					var character = input_handler.scene_characters[int(data[1])]
					originaltext = character.translate(input_handler.get_random_chat_line(character, originaltext))
				'random_chat_active':
					var character = input_handler.active_character
					originaltext = character.translate(input_handler.get_random_chat_line(character, originaltext))
				'custom_text_function':
					originaltext = originaltext + ResourceScripts.custom_text.get_custom_text(data[1])

		text = text.replace(newtext, startcode + originaltext + endcode)
	if node != null:
		node.bbcode_text = text
		if tooltiparray.size() != 0:
			node.set_meta('tooltips', tooltiparray)
			if node.is_connected("meta_hover_started", self, "BBCodeTooltip") == false:
				node.connect("meta_hover_started", self, "BBCodeTooltip", [node])
				node.connect("meta_hover_ended",self, 'hidetooltip')
	else:
		return input_handler.text_cut_excessive_lines(text)

func BBCodeTooltip(meta, node):
	var text = node.get_meta('tooltips')[int(meta)]
	#showtooltip(text, node)

var shrine_offering_items = ['alcohol','wine','wine2','beer']

func ItemSelect(targetscript, type, function, requirements = null):
	var node
	if get_tree().get_root().has_node("ItemSelect"):
		node = get_tree().get_root().get_node("ItemSelect")
		get_tree().get_root().remove_child(node)
		get_tree().get_root().add_child(node)
	else:
		node = load(ResourceScripts.scenedict.itemselect).instance()
		get_tree().get_root().add_child(node)
		input_handler.AddPanelOpenCloseAnimation(node)
		node.name = 'ItemSelect'
	
	node.show()
	
	input_handler.ClearContainer(node.get_node("ScrollContainer/GridContainer"))
	var array = []
	if type == 'gear':
		for i in ResourceScripts.game_res.items.values():
			if i.type != 'gear': 
				continue
			if i.owner != null:
				continue
			if requirements == null:
				array.append(i)
			else:
				pass #add here any proper check, items have valuecheck() method after all
	elif type == 'sex_use':
		for i in ResourceScripts.game_res.items.values():
			if i.interaction_use == true:
				array.append(i)
	elif type == 'date_use':
		for i in ResourceScripts.game_res.items.values():
			if i.type == 'gear':
				continue
			if Items.itemlist[i.code].tags.has('date'):
				array.append(i)
	elif type == 'material':
		for i in ResourceScripts.game_res.materials:
			if ResourceScripts.game_res.materials[i] > 0:
				array.append(i)
	elif type == 'item':
		for item in ResourceScripts.game_res.items.values():
			if item.check_reqs(requirements):
				array.append({type = 'item', code = item.itembase, amount = item.amount, item = item})
	elif type == 'shrine_offering':
		for i in ResourceScripts.game_res.materials:
			if ResourceScripts.game_res.materials[i] > 0:
				array.append({type = 'material', code = i, amount = ResourceScripts.game_res.materials[i]})
		for item in ResourceScripts.game_res.items.values():
			var template = Items.itemlist[item.itembase]
			if template.code in shrine_offering_items:
				array.append({type = 'item', code = item.itembase, amount = item.amount, item = item})


	for i in array:
		var newnode = input_handler.DuplicateContainerTemplate(node.get_node("ScrollContainer/GridContainer"))
		match type:
			'gear':
				i.set_icon(newnode.get_node("icon"))
#				newnode.get_node("Percent").show()
#				newnode.get_node("Percent").text = str(input_handler.calculatepercent(i.durability, i.maxdurability)) + '%'
				connectitemtooltip_v2(newnode, i)
			'sex_use', 'date_use':
				i.set_icon(newnode.get_node("icon"))
				newnode.get_node("Percent").show()
				newnode.get_node('name').text = i.name
				newnode.get_node("Percent").text = str(i.amount)
				connectitemtooltip_v2(newnode, i)
			'material':
				newnode.get_node("icon").texture = Items.materiallist[i].icon
				newnode.get_node("Percent").show()
				newnode.get_node('name').text = Items.materiallist[i].name
				newnode.get_node("Percent").text = str(ResourceScripts.game_res.materials[i])
				connectmaterialtooltip(newnode, Items.materiallist[i])
			'shrine_offering', 'item':
				match i.type:
					'material':
						newnode.get_node("icon").texture = Items.materiallist[i.code].icon
						newnode.get_node("Percent").show()
						newnode.get_node('name').text = Items.materiallist[i.code].name
						newnode.get_node("Percent").text = str(i.amount)
						connectmaterialtooltip(newnode, Items.materiallist[i.code])
					'item':
						i.item.set_icon(newnode.get_node("icon"))
						newnode.get_node("Percent").show()
						newnode.get_node('name').text = i.item.name
						newnode.get_node("Percent").text = str(i.amount)
						connectitemtooltip_v2(newnode, i.item)
		
		newnode.connect('pressed', targetscript, function, [i])
		newnode.connect('pressed',input_handler,'CloseSelection', [node])

const QUICKSAVE_NAME = 'QuickSave'

#both report whether they acted, so the hotkey dispatcher knows if the press was consumed
func QuickSave():
	if input_handler.combat_node != null:
		input_handler.SystemMessage(tr("QUICKSAVE_BLOCKED"))
		return false
	if ResourceScripts.game_party.get_master() == null:
		return false
	SaveGame(QUICKSAVE_NAME)
	return true


func QuickLoad():
	if !file.file_exists(variables.userfolder + 'saves/' + QUICKSAVE_NAME + '.sav'):
		input_handler.SystemMessage(tr("QUICKLOAD_MISSING"))
		return false
	if input_handler.combat_node != null:
		input_handler.SystemMessage(tr("QUICKLOAD_BLOCKED"))
		return false
	gui_controller.close_all_closeable_windows()
	gui_controller.windows_opened.clear()
	LoadGame(QUICKSAVE_NAME)
	return true

#spread = serialize over several frames instead of one blocking call. Only safe while the
#caller guarantees the game state is not changing in between (turn processing, input locked)
func autosave(overwrite = false, spread = false):
	if spread: #always a coroutine when asked for, so callers can yield on 'completed'
		yield(get_tree(), 'idle_frame')
	if input_handler.hard_tutorial_active:
		return
	if input_handler.globalsettings.autosave_number <= 0:
		return
	if !overwrite:
		var savedir = Directory.new()
		var path = variables.userfolder + 'saves'
		if !savedir.dir_exists(path):
			savedir.make_dir(path)
		if savedir.open(path) != OK:
			print('ERROR opening savedir')
			return
		#delete existing last save
		if savedir.file_exists('autosave_%d.sav' % input_handler.globalsettings.autosave_number):
			savedir.remove('autosave_%d.sav' % input_handler.globalsettings.autosave_number)
		if savedir.file_exists('autosave_%d.dat' % input_handler.globalsettings.autosave_number):
			savedir.remove('autosave_%d.dat' % input_handler.globalsettings.autosave_number)
		#move all other saves 1 point up
		for i in range(input_handler.globalsettings.autosave_number -1, 0, -1):
			if savedir.file_exists('autosave_%d.sav' % i):
				savedir.rename('autosave_%d.sav' % i, 'autosave_%d.sav' % (i + 1))
			if savedir.file_exists('autosave_%d.dat' % i):
				savedir.rename('autosave_%d.dat' % i, 'autosave_%d.dat' % (i + 1))
	if spread:
		yield(SaveGame('autosave_1', true), 'completed')
	else:
		SaveGame('autosave_1')

const SAVE_SERIALIZE_CHUNK = 10

func SaveGame(name, spread = false):
	var savedict = {}#state.serialize();
	if spread:
		savedict.charpool = yield(characters_pool.serialize_chunked(SAVE_SERIALIZE_CHUNK), 'completed')
	else:
		savedict.charpool = characters_pool.serialize()
	savedict.effpool = effects_pool.serialize()

#	ResourceScripts.game_res.fix_items_inventory(true)
	for p in ResourceScripts.gamestate:
		if spread:
			yield(get_tree(), 'idle_frame')
			if p == 'game_party':
				savedict[p] = yield(_serialize_party_chunked(SAVE_SERIALIZE_CHUNK), 'completed')
				continue
		savedict[p] = ResourceScripts.get(p).serialize()
#	ResourceScripts.game_res.fix_items_inventory(false)

	var config_data = {version = gameversion, time = OS.get_datetime(), master_name = ResourceScripts.game_party.get_master().get_stat('name'), day = ResourceScripts.game_globals.date, hour = ResourceScripts.game_globals.hour, population = ResourceScripts.game_party.characters.size(), gold = ResourceScripts.game_res.money, master_icon = ResourceScripts.game_party.get_master().get_icon(true), preset = ResourceScripts.game_globals.starting_preset}
	if _save_thread.is_active():
		_save_thread.wait_to_finish()
	#serialize() is shallow, so nested dicts are the live ones; the turn that follows an autosave would
	#write into them while the thread is still encoding (a birth landed in the save, the baby never did)
	_save_thread.start(self, "_save_thread_write", [name, savedict.duplicate(true), config_data])

func _save_thread_write(args):
	var name = args[0]
	var savedict = args[1]
	var config_data = args[2]
	var f = File.new()
	f.open(variables.userfolder + 'saves/' + name + '.sav', File.WRITE)
	f.store_line(to_json(savedict))
	f.close()
	var metadata = ConfigFile.new()
	for i in config_data:
		metadata.set_value('details', i, config_data[i])
	metadata.save(variables.userfolder + "saves/" + name + ".dat")
	call_deferred("_save_complete", name)

func _save_complete(name):
	input_handler.SystemMessage("Game saved as " + name + ".sav")


#game_party is a Reference and has no access to the tree, so its chunked variant lives here
func _serialize_party_chunked(chunk):
	yield(get_tree(), 'idle_frame')
	var party = ResourceScripts.game_party
	var res = party.serialize_base()
	var counter = 0
	for p in party.characters:
		res.characters[p] = party.characters[p].serialize()
		counter += 1
		if counter % chunk == 0:
			yield(get_tree(), 'idle_frame')
	for p in party.babies:
		res.babies[p] = party.babies[p].serialize()
		counter += 1
		if counter % chunk == 0:
			yield(get_tree(), 'idle_frame')
	return res


func LoadGame(filename):
#	print(effects_pool.serialize())
	if !file.file_exists(variables.userfolder+'saves/'+ filename + '.sav') :
		print("no file %s" % (variables.userfolder+'saves/'+ filename + '.sav'))
		return
	#F9 and the in-game Load bypass the main menu, which used to be the only place clearing this
	gameover_process = false

	# Fade the current UI to black, install the loading screen at the opaque midpoint,
	# then reveal it before doing any save parsing or state repair.
	var loadscreen = yield(input_handler.ShowLoadScreenWithTransition(0.3), "completed")
	yield(get_tree(), 'idle_frame')
#	input_handler.CloseableWindowsArray.clear()
	drop_replaced_screens()
	gui_controller.revert_scenes_data()
	ResourceScripts.revert_gamestate()
	input_handler.emit_signal("clear_cashed")
	loadscreen.set_progress(3)
	yield(get_tree(), 'idle_frame')

	file.open(variables.userfolder+'saves/'+ filename + '.sav', File.READ)
	var save_text = file.get_as_text()
	file.close()
	loadscreen.set_progress(8)
	yield(get_tree(), 'idle_frame')

	var savedict = parse_json(save_text)
	loadscreen.set_progress(14)
	yield(get_tree(), 'idle_frame')

	#items the game has since folded into others are renamed first - the sanitizer would take
	#them for mod leftovers and drop them
	ItemMigrations.run(savedict, Items.retired_itembases)
	#anything the save owes to a mod that is no longer loaded goes here, before the first
	#object is built out of the dictionary
	var sanitized = sanitize_save(savedict, filename)
	loadscreen.set_progress(15)
	yield(get_tree(), 'idle_frame')

	for faction in savedict.game_world.areas.plains.factions:
		var current_faction = savedict.game_world.areas.plains.factions[faction]
		if !current_faction.has("bonus_actions"):
			savedict.game_world.areas.plains.factions[faction]["bonus_actions"] = worlddata.factiondata[faction].bonus_actions
	loadscreen.set_progress(16)
	yield(get_tree(), 'idle_frame')

#	state.deserialize(savedict)
	effects_pool.deserialize(savedict.effpool)
	loadscreen.set_progress(20)
	yield(get_tree(), 'idle_frame')
	characters_pool.deserialize(savedict.charpool)
	loadscreen.set_progress(25)
	yield(get_tree(), 'idle_frame')
	var gamestate_index = 0
	for p in ResourceScripts.gamestate:
		ResourceScripts.set(p, dict2inst(savedict[p]))
		gamestate_index += 1
		loadscreen.set_progress(25 + 10.0 * gamestate_index / ResourceScripts.gamestate.size())
		yield(get_tree(), 'idle_frame')
	input_handler.connect("EnemyKilled", ResourceScripts.game_world, "quest_kill_receiver")
	migrate_cheat_unlock(savedict)
	ResourceScripts.game_globals.fix_serialization()
	loadscreen.set_progress(36)
	yield(get_tree(), 'idle_frame')
	ResourceScripts.game_res.fix_serialization()
	loadscreen.set_progress(37)
	yield(get_tree(), 'idle_frame')
#	ResourceScripts.game_res.fix_items_inventory(false)
	ResourceScripts.game_party.fix_serialization()
	loadscreen.set_progress(38.5)
	yield(get_tree(), 'idle_frame')
	ResourceScripts.game_world.fix_serialization()
	loadscreen.set_progress(40)
	yield(get_tree(), 'idle_frame')
	ResourceScripts.game_progress.fix_serialization()
	Traitdata.refresh_story_names()
	loadscreen.set_progress(41)
	yield(get_tree(), 'idle_frame')
	characters_pool.purge_stale_fighters() #drops summons and enemies leaked by pre-fix saves
	characters_pool.cleanup()
	characters_pool.postload()
	loadscreen.set_progress(42)
	yield(get_tree(), 'idle_frame')
	effects_pool.cleanup()
	effects_pool.postload()
	loadscreen.set_progress(43)
	yield(get_tree(), 'idle_frame')
#	print(effects_pool.serialize())
	#mind! that characters_pool's fix_serialization_postload is inside game_party's
	ResourceScripts.game_party.fix_serialization_postload()
	repair_unique_faiths()
	repair_grasha_questline()
	repair_removed_portraits()
	repair_lira_tribal_outfit()
	ResourceScripts.game_party.force_update_portraits()
	loadscreen.set_progress(45)
	yield(get_tree(), 'idle_frame')

	loadscreen.goto_scene(ResourceScripts.scenedict.mansion, 45, 100, true, 60)
	yield(self, "scene_changed")
	if is_instance_valid(gui_controller.clock):
		gui_controller.clock.update_labels()
		gui_controller.clock.set_sky_pos()
	
	input_handler.SystemMessage("Game Loaded")
	report_sanitized_save(sanitized)
	
	if !compare_version(ResourceScripts.game_globals.original_version, '0.9.0c'):
		if globals.valuecheck({type = "active_quest_stage", value = 'princess_search', stage = 'stage2', state = true}):
			globals.common_effects([{code = "decision", value = "AllowSearch"},{code = 'make_quest_location', value = 'quest_rebels_backrooms'}])
	if !compare_version(ResourceScripts.game_globals.original_version, '0.9.1'):
		if !globals.valuecheck({type = 'location_exists', location = 'quest_mages_xari'}):
			globals.common_effects([{code = 'make_quest_location', value = 'quest_mages_xari'}])
	#the interrogation routes moved the search on without clearing the backrooms
	if (ResourceScripts.game_progress.completed_quests.has('princess_search')
			or globals.valuecheck({type = 'any_quest_stage', value = 'princess_search', stages = ['stage3', 'stage4', 'stage5']})):
		declare_location_cleared('quest_rebels_backrooms')
	#older saves ended erdyna_quest outright on the betrayal/leave routes, locking the catacombs away for good
	if (ResourceScripts.game_progress.completed_quests.has('erdyna_quest')
			and !ResourceScripts.game_progress.seen_events.has('act4_3_opened_seal_after_fight')
			and (ResourceScripts.game_progress.decisions.has('ErdynaBetrayedRedRooks')
				or ResourceScripts.game_progress.decisions.has('ErdynaLeftForRedRooksAlone'))):
		ResourceScripts.game_progress.completed_quests.erase('erdyna_quest')
		globals.common_effects([
			{code = 'progress_quest', value = 'erdyna_quest', stage = 'catacombs_opened'},
			{code = 'make_quest_location', value = 'quest_empire_catacomb_entry'}
		])
	repair_anastasia_virginity()


#older saves: the post-election scenes gave Anastasia's virginity to 'unknown', or to nobody on the mindbroken route
func repair_anastasia_virginity():
	var master = ResourceScripts.game_party.get_master()
	if master == null:
		return
	var decisions = ResourceScripts.game_progress.decisions
	var anastasia = ResourceScripts.game_party.get_unique_slave('anastasia')
	if (anastasia != null and anastasia.get_stat('vaginal_virgin_lost') == 'unknown'
			and (decisions.has('anstasia_sex_scene') or decisions.has('anastasia_rape'))):
		anastasia.set_stat('vaginal_virgin_lost', null)
		anastasia.take_virginity('vaginal', master.id)
	var broken = ResourceScripts.game_party.get_unique_slave('AnastasiaBroken')
	if broken != null and decisions.has('anastasia_rape') and !broken.get_stat('metrics_partners').has(master.id):
		broken.take_virginity('vaginal', master.id)
		broken.take_virginity('anal', master.id)


#Saves from before faiths: once per save, every unique met so far gets the faith their pregen data names -
#the story-locked ones (Mae, Kuro, Heleviel) the lock as well, at the faith their story has reached.
func repair_unique_faiths():
	if ResourceScripts.game_progress.unique_faiths_set:
		return
	ResourceScripts.game_progress.unique_faiths_set = true
	for data in worlddata.pregen_characters.values():
		var person = ResourceScripts.game_party.get_unique_slave(data.get('unique', ''))
		if person == null:
			continue
		var faith = story_faith(person, data)
		if data.tags.has('faith_locked'):
			input_handler.append_not_duplicate(person.tags, 'faith_locked')
			person.dyn_stats.set_faith(faith)
			continue
		var held = person.get_category_traits('religious')
		held.erase(Traitdata.catalogue.defaults.religious)
		if held.empty() and faith != Traitdata.catalogue.defaults.religious:
			person.dyn_stats.set_faith(faith)


#A Grasha converted from an old save's Kurdan gets the questline her recruitment scenes schedule
func repair_grasha_questline():
	if ResourceScripts.game_progress.decisions.has('GrashaCrewScheduled'):
		return
	if ResourceScripts.game_party.get_unique_slave('grasha') == null:
		return
	common_effects([
		{code = 'add_timed_event', value = 'grasha_old_crew_rumor', args = [{type = 'add_to_date', date = [3,3], hour = 1}]},
		{code = 'decision', value = 'GrashaCrewScheduled'},
	])


#Uniques' portraits used to be picked by personality and kept in per-character folders; those files are
#gone. A save's unique whose icon still names one (update_prt leaves it alone while a chosen outfit is
#kept) gets that variation's portrait, looked up by file name.
func repair_removed_portraits():
	var regex = RegEx.new()
	regex.compile("^(.+?)(_default)?_prt_(bold|kind|shy|serious|angry|nude)$")
	for pool in [ResourceScripts.game_party.characters, characters_pool.characters]:
		for person in pool.values():
			var icon = person.get_stat('icon_image')
			if person.get_stat('unique') == null or !(icon is String) or !icon.begins_with("res://assets/images/portraits/") or ResourceLoader.exists(icon):
				continue
			var key = icon.get_file().get_basename()
			var found = regex.search(key)
			if found != null:
				key = found.get_string(1) + "_prt"
			if !images.portraits.has(key):
				key = "%s_prt" % person.get_stat('unique')
			if images.portraits.has(key):
				person.set_stat('icon_image', images.portraits[key])


#lira_quest_2 bought Lira her tribal outfit before the wardrobe had it: a save past the quest unlocks it
func repair_lira_tribal_outfit():
	if ResourceScripts.game_progress.completed_quests.has('lira_quest_2'):
		input_handler.update_progress_data("unique_sprites", {lira = ["tribal"]})


#The religious trait a unique's pregen data gives, moved on by what their story has done since.
func story_faith(person, data):
	var res = Traitdata.catalogue.defaults.religious
	for code in data.get('traits', []):
		if Traitdata.traits.has(code) and Traitdata.traits[code].get('category', '') == 'religious':
			res = code
	match data.unique:
		'mae':
			for spirit in ['spirit_boar', 'spirit_satyr', 'spirit_owl']:
				if person.dyn_stats.owns_trait(spirit):
					res = 'faith_spirits_2'
		'kuro':
			if ResourceScripts.game_progress.completed_quests.has('kuro_quest_3'):
				res = 'transcendent' if person.has_profession('satori') else Traitdata.catalogue.defaults.religious
	return res


#The screens of the game being replaced stay in the tree for the whole of a load, and both
#LoadGame and ImportGame yield a frame between every step - so they keep drawing over a world
#that is being taken apart underneath them. A mansion slave list redrawing in that window asks
#characters of the old game for a price; that rebuilds their dynamic stats against the effects
#pool the new save has just replaced, and walks stacks naming effects it has never heard of -
#"Invalid get index 'is_stored' (on base: 'Nil')". They used to be freed at the very end of the
#load, long after the window had opened. Taking them out of the tree stops them this frame;
#queue_free() on its own only promises the node will be gone by the end of it.
#forget the freed screen everywhere: a freed node still passes != null
func drop_replaced_screens():
	var screens = [gui_controller.mansion, gui_controller.current_screen]
	gui_controller.forget_nodes(screens)
	for node in screens:
		if !is_instance_valid(node):
			continue
		if node.is_inside_tree():
			node.get_parent().remove_child(node)
		node.queue_free()


#A save written with mods loaded names classes and data that only that mod could supply. With
#the mod gone the classes cannot be loaded at all - dict2inst() returns null and the load dies
#on the first character - and the data has nothing left to describe it. Both are taken out of
#the parsed dictionary here, before anything is built from it. See save_sanitizer.gd.
func sanitize_save(savedict, filename = ""):
	#Dev builds only. The sweep throws away whatever the save owes to a mod, and a player who
	#merely forgot to re-enable one would lose their gear, craft orders and guild quests for
	#good the moment the next autosave wrote the stripped state back to disk. A shipped game
	#therefore refuses the save exactly as it did before; here it is the thing that lets a
	#modded save be opened at all.
	if !OS.has_feature('editor'):
		return null
	var report = SaveSanitizer.sanitize(savedict, _save_sanitizer_context())
	if !SaveSanitizer.is_clean(report):
		print("save %s carried mod data the game no longer has: %s" % [
			filename, SaveSanitizer.describe(report)])
	return report


#A popup rather than a system message: this only ever fires in a dev build, where the save has
#just been altered on the way in and whoever opened it has to see that before they play on and
#save the stripped state back. sanitize_save() returns null when the gate is shut, so a shipped
#game never reaches this. The headline is localised; the tally under it is diagnostic text.
func report_sanitized_save(report):
	if report == null or SaveSanitizer.is_clean(report):
		return
	var text = tr("SAVEMODDATASTRIPPED")
	var tally = SaveSanitizer.describe_short(report)
	if tally != "":
		text += "\n\n" + tally
	input_handler.get_spec_node(input_handler.NODE_ALERT_PANEL, [self, text, "MODOK", '', '', ''])


#The sanitizer takes every table it reads as an argument so it stays a pure script, out of the
#preload chain. scriptdict holds Scripts once load_scripts() has run and paths before that, and
#its values are the live answer to "what class does this slot use", mods loaded or not.
func _save_sanitizer_context():
	var script_paths = {}
	var script_files = {}
	for key in ResourceScripts.scriptdict:
		var entry = ResourceScripts.scriptdict[key]
		var path = entry if entry is String else entry.resource_path
		if !(path is String) or path == "":
			continue
		script_paths[key] = path
		script_files[path.get_file().get_basename()] = key
	return {
		script_paths = script_paths,
		script_files = script_files,
		gamestate_keys = ResourceScripts.gamestate,
		itemlist = Items.itemlist,
		materiallist = Items.materiallist,
		recipes = Items.recipes,
		enchantments = Items.enchantments,
		curses = Items.curses,
	}


#saves made before the password moved to progress data kept the unlock in game_globals
func migrate_cheat_unlock(savedict):
	if !savedict.has('game_globals'): return
	if savedict.game_globals.get('cheats_active') == true:
		input_handler.unlock_cheats()


func compare_version(v1:String, v2:String):
	var vp1 = v1.split('.')
	var vp2 = v2.split('.')
	for i in range(vp1.size()):
		if i >= vp2.size(): 
			return true
		if vp1[i].naturalnocasecmp_to(vp2[i]) != 0: 
			return vp1[i].naturalnocasecmp_to(vp2[i]) > 0
	return true


func ImportGame(filename):
	if !file.file_exists(variables.userfolder+'saves/'+ filename + '.sav') :
		print("no file %s" % (variables.userfolder+'saves/'+ filename + '.sav'))
		return
	gameover_process = false

	ResourceScripts.core_animations.BlackScreenTransition(1)
	yield(get_tree().create_timer(1), 'timeout')
#	input_handler.CloseableWindowsArray.clear()
	drop_replaced_screens()
	ResourceScripts.revert_gamestate()
	gui_controller.revert_scenes_data()
	input_handler.emit_signal("clear_cashed")

	file.open(variables.userfolder+'saves/'+ filename + '.sav', File.READ)
	var savedict = parse_json(file.get_as_text())
	file.close()
	ItemMigrations.run(savedict, Items.retired_itembases)
	var sanitized = sanitize_save(savedict, filename)

	input_handler.connect("EnemyKilled", ResourceScripts.game_world, "quest_kill_receiver")
	ResourceScripts.game_res = dict2inst(savedict.game_res)
	ResourceScripts.game_res.fix_serialization()
	ResourceScripts.game_world.make_world()
	ResourceScripts.game_world.fix_import(savedict.game_world)
	ResourceScripts.game_party = dict2inst(savedict.game_party)
	ResourceScripts.game_party.fix_serialization()
	ResourceScripts.game_party.fix_import()
	ResourceScripts.game_globals = dict2inst(savedict.game_globals)
	migrate_cheat_unlock(savedict)
	ResourceScripts.game_globals.fix_import()
	#temporally removed
#	ResourceScripts.game_progress = dict2inst(savedict.game_progress)
#	ResourceScripts.game_progress.fix_import()
#	characters_pool.get_babies_from_data(savedict.charpool)
	effects_pool.deserialize(savedict.effpool)

	if !compare_version(savedict.game_globals.original_version, '0.5.5b'):
		effects_pool.fix_durations()
	
	ResourceScripts.game_party.fix_serialization_postload()
	repair_unique_faiths()

	input_handler.ChangeScene('mansion');
	yield(self, "scene_changed")
	if is_instance_valid(gui_controller.clock):
		gui_controller.clock.update_labels()
		gui_controller.clock.set_sky_pos()
	input_handler.SystemMessage("Game Imported")
	report_sanitized_save(sanitized)
	common_effects([
			{code = 'add_timed_event', value = "loan_event1",
				args = [
					{type = 'fixed_date',
					date = 14,
					hour = 1}
					]
			},
			{code = 'progress_quest', value = 'main_quest_loan', stage = 'stage0'},
			{code = 'progress_quest', value = 'guilds_introduction', stage = 'start'},
			{code = 'add_timed_event', value = "ginny_visit", args = [{type = 'add_to_date', date = [3,5], hour = 1}]}
			])
	



func get_last_save():
	var dir = input_handler.dir_contents(variables.userfolder + 'saves')
	var dated_dir = {}
	var tmp = File.new()
	for i in dir:
		if i.ends_with('.sav') == false:
			continue
		dated_dir[i] = tmp.get_modified_time(i)
	if dated_dir.size() == 0: return null
	var b = dated_dir.keys()[0]
	for i in dated_dir.keys():
		if dated_dir[i] > dated_dir[b]:
			b = i
	return b

func datetime_comp(a, b):
	if a.year != b.year: return (a.year > b.year)
	if a.month != b.month: return (a.month > b.month)
	if a.day != b.day: return (a.day > b.day)
	if a.hour != b.hour: return (a.hour > b.hour)
	if a.minute != b.minute: return (a.minute > b.minute)
	if a.second > b.second: return true
	return false


func fastif(value, result1, result2):
	if value:
		return result1
	else:
		return result2

func preexit_clear_up():
	#gui_controller goes on naming these screens (and the nav panel inside the mansion) after
	#they are freed, and a freed node still passes != null. The next game's mansion builds its
	#nav strip during the starting sequence, before it sets gui_controller.mansion to itself, and
	#asked the old, freed one for its rooms.
	var freed_screens = [input_handler.CurrentScene, gui_controller.exploration,
		gui_controller.exploration_city, gui_controller.exploration_dungeon]
	if input_handler.CurrentScene != null:
		input_handler.CurrentScene.queue_free()

	if gui_controller.exploration != null:
		gui_controller.exploration.queue_free()
	if gui_controller.exploration_city != null:
		gui_controller.exploration_city.queue_free()
	if gui_controller.exploration_dungeon != null:
		gui_controller.exploration_dungeon.queue_free()
	
	gui_controller.exploration = null
	gui_controller.exploration_city = null
	gui_controller.exploration_dungeon = null
	#queue_free() leaves them valid until the frame ends, so their children are still found
	gui_controller.forget_nodes(freed_screens)

	#input_handler.ChangeScene('menu') was here in return_to_main_menu()
	if gui_controller.dialogue != null:
		gui_controller.dialogue.hide()
	#the game menu sits on its own root layer and outlives the swap; its hide() would refresh the freed screen
	if gui_controller.game_menu != null and is_instance_valid(gui_controller.game_menu):
		gui_controller.game_menu.visible = false
		gui_controller.game_menu.submodules.clear()
	ResourceScripts.revert_gamestate()
	gui_controller.revert_scenes_data()
#	ResourceScripts.recreate_singletons()

func return_to_main_menu():
	preexit_clear_up()
	input_handler.ChangeScene('menu')


func getrelativename(person, person2):
	var result = null
	var data1
	var data2
	if ResourceScripts.game_party.relativesdata.has(person.id):
		data1 = ResourceScripts.game_party.relativesdata[person.id]
	else:
		ResourceScripts.game_party.createrelativesdata(person)
		data1 = ResourceScripts.game_party.relativesdata[person.id]
	if ResourceScripts.game_party.relativesdata.has(person2.id):
		data2 = ResourceScripts.game_party.relativesdata[person2.id]
	else:
		ResourceScripts.game_party.createrelativesdata(person2)
		data2 = ResourceScripts.game_party.relativesdata[person2.id]
	
	#print(data1, data2)
	for i in ['mother','father']:
		if str(data1[i]) == str(data2.id):
			result = '[father]'
		elif str(data2[i]) == str(data1.id):
			result = '[son]'
	for i in [data1, data2]:
		if i.siblings.has(data1.id) || i.siblings.has(data2.id):
			result = '[brother]'
	if result != null:
		result = person2.translate(result)
	return result


func impregnate_check(father,mother):
	var result = {value = true, preg_disabled = false, no_womb = false, infertile = false, male_contraceptive = false, female_contraceptive = false, mother_breeder = false, father_breeder = false, compatible = true, already_preg_visible = false, father_undead = false, mother_undead = false}

	if variables.pregenabled == false:
		result.value = false
		result.text = 'pregnancy_disabled'
		result.preg_disabled = true

	elif mother.get_stat('has_womb') == false:
		result.value = false
		result.no_womb = true

	elif mother.check_work_rule('contraceptive'):
		result.female_contraceptive = true
		result.value = false
	
	
	elif father.check_work_rule('contraceptive') == true:
		result.male_contraceptive = true
		result.value = false
	
	if father.check_trait('undead'):
		result.father_undead = true
	if mother.check_trait('undead'):
		result.mother_undead = true
	if mother.has_status('infertile'):
		result.infertile = true
	
	if father.get_stat('race') != mother.get_stat('race'):
		for i in [father, mother]:
			var race = i.get_stat('race')
			if race.find("Beastkin") >= 0:
				race = 'Beastkin'
			elif race.find('Halfkin') >= 0:
				race = "Halfkin"

			if variables.impregnation_compatibility.has(race) == false && input_handler.globalsettings.no_breed_incompatibility == false:
#				if mother.has_profession('breeder') == false:
#					result.value = false
#					result.compatible = false
#				else:
#					result.value = true
#					result.breeder = true
				if mother.has_status('breeder'):
					result.value = true
					result.mother_breeder = true
				elif father.has_status('breeder'):
					result.value = true
					result.father_breeder = true
				else:
					result.value = false
					result.compatible = false
	
	if mother.get_stat('pregnancy_duration') != 0:
		result.value = false
		result.already_preg_visible = mother.get_stat('pregnancy_status') != 'no'
	#A birth is not over until the baby is kept or given up: the scene reads pregnancy_baby when the
	#player answers it. The master's bed night runs later in the same turn as the birth, and a
	#conception there put the new embryo in pregnancy_baby, so it took the newborn's name and place.
	elif mother.get_stat('pregnancy_baby') != null:
		result.value = false

	if result.no_womb || result.infertile || result.preg_disabled || result.male_contraceptive || result.female_contraceptive || result.father_undead || result.mother_undead:
		result.value = false
	
	return result

func impregnate(father, mother, skip_check = false):
	if !skip_check and !impregnate_check(father,mother).value:
		return
	mother.add_stat('metrics_pregnancy',  1)
	father.add_stat("metrics_impregnation", 1)
	#A conception means she was taken vaginally, so a mother still a virgin at this moment loses it
	#to the father. Sex scenes already take it when the act starts - this is a no-op there - but the
	#master's bed night, brothel service and the event effect never asked.
	if mother.get_stat('has_pussy'):
		mother.take_virginity('vaginal', father.id)
	var baby = ResourceScripts.scriptdict.class_slave.new("baby")
	baby.setup_baby(mother, father)

func calculate_travel_time(location1, location2): #2remade to new mechanic
	var time = 0
	var adata1 = ResourceScripts.world_gen.get_area_from_location_code(location1)
	var ldata1 = ResourceScripts.world_gen.get_location_from_code(location1)
	var adata2 = ResourceScripts.world_gen.get_area_from_location_code(location2)
	var ldata2 = ResourceScripts.world_gen.get_location_from_code(location2)
	
#	if location1 != ResourceScripts.game_world.mansion_location:
#		time += ldata1.travel_time
	#if location2 != ResourceScripts.game_world.mansion_location:
	time += ldata2.travel_time
	if adata1.code != adata2.code:
		if !(adata1.code in ['forests', 'beastkin_tribe']) or !(adata2.code in ['forests', 'beastkin_tribe']):
			time += adata1.travel_time + adata2.travel_time
	
	time = max(1, time - variables.stable_boost_per_level * ResourceScripts.game_res.findupgradelevel('stables'))
	return {time = time}


func text_log_add(label, text):
	var date = ResourceScripts.game_globals.date
	var hour = ResourceScripts.game_globals.hour
	if label == 'travel': 
		hour += 1
		if hour > 4:
			hour = 1
			date += 1
	var message = {type = label, text = text, date = date, hour = hour}
	log_storage.append(message)
	if log_node != null && weakref(log_node).get_ref():
		log_node.add_log_message(message)


#The clock an entry is stamped with. Turn results are produced before game_globals advances its
#clock, so store the time the player will see after the turn rather than the hour that just ended.
func mansion_activity_stamp():
	var date = ResourceScripts.game_globals.date
	var hour = ResourceScripts.game_globals.hour
	if gui_controller.clock != null && is_instance_valid(gui_controller.clock):
		if gui_controller.clock.get("turn_in_progress"):
			hour += 1
			if hour > variables.HoursPerDay:
				hour = 1
				date += 1
	return {date = date, hour = hour}


#`extra` is merged in before the row is built, so anything the entry is later found by - the
#character a folded entry belongs to - is already on the message the log node sees.
func mansion_activity_log_add(event_type, text, extra = {}):
	var stamp = mansion_activity_stamp()
	var message = {type = event_type, text = text, date = stamp.date, hour = stamp.hour}
	for key in extra:
		message[key] = extra[key]
	ResourceScripts.game_globals.mansion_activity_log.append(message)
	while ResourceScripts.game_globals.mansion_activity_log.size() > 50:
		ResourceScripts.game_globals.mansion_activity_log.pop_front()
	if mansion_activity_log_node != null && weakref(mansion_activity_log_node).get_ref():
		mansion_activity_log_node.add_log_message(message)
	return message


#One entry per person per hour, however many stats an event moves. A scene paying out four
#changes at once used to write four lines about the same person in the same breath; the first
#change makes the entry and the rest are folded into it in place. Folding is keyed on
#(person, stamp), so an entry from an earlier hour is never appended to and nothing is redated.
func mansion_activity_stat_change(character, part):
	var stamp = mansion_activity_stamp()
	var entries = ResourceScripts.game_globals.mansion_activity_log
	for i in range(entries.size() - 1, -1, -1):
		var entry = entries[i]
		if entry.get('type') != 'stat_change' or entry.get('char_id') != character.id:
			continue
		if entry.date != stamp.date or entry.hour != stamp.hour:
			continue
		entry.parts.append(part)
		entry.text = _stat_change_text(character, entry.parts)
		if mansion_activity_log_node != null && weakref(mansion_activity_log_node).get_ref():
			mansion_activity_log_node.update_log_message(entry)
		return
	mansion_activity_log_add('stat_change', _stat_change_text(character, [part]),
		{char_id = character.id, parts = [part]})


#The row a turn-wide report folds into: the newest entry of that type carrying this very stamp.
#A report is keyed on the stamp alone and not on a person, so an entry from an earlier hour is
#never appended to and nothing is redated - a report the turn has moved past simply is not found
#and the next one starts its own row.
func _mansion_activity_turn_report(report_type, stamp):
	var entries = ResourceScripts.game_globals.mansion_activity_log
	for i in range(entries.size() - 1, -1, -1):
		var entry = entries[i]
		if entry.get('type') != report_type:
			continue
		if entry.date != stamp.date or entry.hour != stamp.hour:
			continue
		return entry
	return null


#One entry per turn for everything the service task brought in - the estate cares about the
#coin, not about who carried it in. Each worker is folded into the row that is already on screen
#as they are processed, the same way mansion_activity_stat_change() folds a person's stat
#changes.
#
#`details` - the line per worker behind that total - is deliberately turn-local:
#game_globals.serialize() drops it, so a report read back from a save is a total with nothing
#left to unfold, and MansionLogModule hides the fold when it finds none.
func mansion_activity_service(gold, detail_text):
	var stamp = mansion_activity_stamp()
	var entry = _mansion_activity_turn_report('service', stamp)
	if entry == null:
		mansion_activity_log_add('service', _service_report_text(int(gold), 1),
			{total = int(gold), workers = 1, details = [detail_text]})
		return
	entry.total = int(entry.get('total', 0)) + int(gold)
	entry.workers = int(entry.get('workers', 0)) + 1
	if !entry.has('details'):
		entry.details = []
	entry.details.append(detail_text)
	entry.text = _service_report_text(entry.total, entry.workers)
	if mansion_activity_log_node != null && weakref(mansion_activity_log_node).get_ref():
		mansion_activity_log_node.update_log_message(entry)


#A settlement's clients have spent what they had for service this week. Written once per weekly
#refill, by game_world.pay_service_gold(), on the payout that empties the pool - a row of its own
#rather than a line in the service report, which folds every later payout of the turn into itself.
func mansion_activity_service_exhausted(location_name):
	mansion_activity_log_add('service_exhausted',
		_report_text("MANSION_ACTIVITY_SERVICE_EXHAUSTED", [location_name]))


#One entry per turn for everything the benches finished, folded exactly like the service report
#above. A single recipe can come off the bench several times in one turn and several people can
#be working at once, so the row counts the products and the hands behind them. Behind the fold is
#one line per product and quality with how many came off and who made them - a bench repeating
#one recipe all turn used to write the same line dozens of times.
#
#`crafted` keeps the order the turn first saw each product, so the lines rebuilt from it keep
#theirs and MansionLogModule can patch the rows already on screen. It is turn-local like the
#lines: see game_globals._drop_turn_local_breakdown().
func mansion_activity_craft(character, product_name, quality = ''):
	var stamp = mansion_activity_stamp()
	var entry = _mansion_activity_turn_report('craft', stamp)
	if entry == null:
		var crafted = []
		_craft_tally(crafted, product_name, quality, character.get_short_name())
		mansion_activity_log_add('craft', _craft_report_text(1, 1),
			{total = 1, crafter_ids = [character.id], crafted = crafted,
			details = _craft_detail_lines(crafted)})
		return
	entry.total = int(entry.get('total', 0)) + 1
	if !entry.has('crafter_ids'):
		entry.crafter_ids = []
	if !(character.id in entry.crafter_ids):
		entry.crafter_ids.append(character.id)
	if !entry.has('crafted'):
		entry.crafted = []
	_craft_tally(entry.crafted, product_name, quality, character.get_short_name())
	entry.details = _craft_detail_lines(entry.crafted)
	entry.text = _craft_report_text(entry.total, entry.crafter_ids.size())
	if mansion_activity_log_node != null && weakref(mansion_activity_log_node).get_ref():
		mansion_activity_log_node.update_log_message(entry)


func _craft_tally(crafted, product_name, quality, crafter_name):
	for record in crafted:
		if record.name == product_name and record.quality == quality:
			record.count += 1
			if !(crafter_name in record.crafters):
				record.crafters.append(crafter_name)
			return
	crafted.append({name = product_name, quality = quality, count = 1, crafters = [crafter_name]})


#The colour on a product name is its quality colour, the same one the inventory uses.
func _craft_detail_lines(crafted):
	var lines = []
	for record in crafted:
		var product = colorize_item_quality(record.name, record.quality)
		if record.count > 1:
			product += " [color=#e8aa55]×%d[/color]" % record.count
		lines.append(_report_text("MANSION_ACTIVITY_CRAFT_COMPLETE",
			[PoolStringArray(record.crafters).join(", "), product]))
	return lines


#One entry per turn for everything the estate's work pulled out of the ground, the water and the
#fields - who dug it up is not what the storehouse cares about, so no worker is named at all.
#Folded on the stamp like the service and craft reports above, and written from the one place
#every production payout passes through: game_res._grant_production_res().
#
#`amounts` - material code to units, in the order the turn first saw each - is small and bounded
#by the number of materials that exist, so unlike the per-worker breakdowns it is kept through a
#save and a loaded report can still be unfolded. Insertion order never changes, only grows, which
#is what lets MansionLogModule patch the icons already on screen instead of rebuilding them.
func mansion_activity_production(res, amount):
	amount = int(amount)
	if amount <= 0:
		return
	var stamp = mansion_activity_stamp()
	var entry = _mansion_activity_turn_report('production', stamp)
	if entry == null:
		mansion_activity_log_add('production', _production_report_text(amount, 1),
			{total = amount, amounts = {res: amount}})
		return
	entry.total = int(entry.get('total', 0)) + amount
	if !entry.has('amounts'):
		entry.amounts = {}
	entry.amounts[res] = int(entry.amounts.get(res, 0)) + amount
	entry.text = _production_report_text(entry.total, entry.amounts.size())
	if mansion_activity_log_node != null && weakref(mansion_activity_log_node).get_ref():
		mansion_activity_log_node.update_log_message(entry)


#One entry per turn for everybody who reached the end of a road. The log used to write a row per
#person, and a party of five walking in together read as five rows of the same news. Folded on the
#stamp like the reports above, but it does not start out as a report: a lone arrival reads the way
#it always did, a name and a place. Only a second arrival in the same turn makes it a report, and
#the report names the travel groups that came in rather than the people in them.
#
#`details` - one line per travel group, under the name the map gives it, with the people in it - is
#rebuilt from `arrivals` on every arrival rather than appended to, since a newcomer usually joins a
#line that is already there. The lines keep the order the turn first saw each group, which is what
#lets MansionLogModule patch the rows already on screen. Unlike the other breakdowns this one is
#kept through a save: see game_globals._drop_turn_local_breakdown().
func mansion_activity_arrival(character, location):
	var record = {name = character.get_short_name(), location = location,
		group = str(character.get_loc_group())}
	var stamp = mansion_activity_stamp()
	var entry = _mansion_activity_turn_report('arrival', stamp)
	#a row written before arrivals were folded has no records to add this one to
	if entry == null or !entry.has('arrivals'):
		mansion_activity_log_add('arrival', _arrival_report_text([record]),
			{arrivals = [record], details = []})
		return
	entry.arrivals.append(record)
	entry.text = _arrival_report_text(entry.arrivals)
	entry.details = _arrival_detail_lines(entry.arrivals)
	if mansion_activity_log_node != null && weakref(mansion_activity_log_node).get_ref():
		mansion_activity_log_node.update_log_message(entry)


#One entry per turn for every relationship that changed status, folded on the stamp like the
#arrivals: a lone change keeps its own sentence, a second one turns the row into a tally by status
#with one line per pair behind the fold. The row then names no one, so `details` is kept through a
#save - see game_globals._drop_turn_local_breakdown().
func mansion_activity_relationship(line, status):
	var stamp = mansion_activity_stamp()
	var entry = _mansion_activity_turn_report('relationship', stamp)
	#a row written before relationships were folded has no tally to add this one to
	if entry == null or !entry.has('statuses'):
		mansion_activity_log_add('relationship', line,
			{statuses = [{status = status, count = 1}], details = []})
		return
	if entry.details.empty():
		entry.details = [entry.text]
	entry.details.append(line)
	var counted = false
	for record in entry.statuses:
		if record.status == status:
			record.count = int(record.count) + 1
			counted = true
			break
	if !counted:
		entry.statuses.append({status = status, count = 1})
	entry.text = _relationship_report_text(entry)
	if mansion_activity_log_node != null && weakref(mansion_activity_log_node).get_ref():
		mansion_activity_log_node.update_log_message(entry)


func _relationship_report_text(entry):
	var tally = []
	for record in entry.statuses:
		tally.append(ResourceScripts.game_party.relationship_status_word(record.status,
			" ×%d" % int(record.count)))
	return _report_text("MANSION_ACTIVITY_RELATIONSHIP_REPORT",
		[entry.details.size(), PoolStringArray(tally).join(", ")])


#A cleared location finally leaving the map. The sweep runs inside the turn, where
#mansion_activity_stamp() would push the row an hour ahead, so the hour that just ended is
#stamped instead - the same thing the bed-night report does.
func mansion_activity_location_removed(report):
	var text = _report_text("MANSION_ACTIVITY_LOCATION_REMOVED", [tr(report.name)])
	if report.sold > 0:
		text += "\n" + _report_text("MANSION_ACTIVITY_LOCATION_REMOVED_SOLD", [report.sold, report.gold])
	if report.freed > 0:
		text += "\n" + _report_text("MANSION_ACTIVITY_LOCATION_REMOVED_FREED", [report.freed])
	mansion_activity_log_add('location', text,
		{date = ResourceScripts.game_globals.date, hour = ResourceScripts.game_globals.hour})


#One row a week for the estate's standing costs, written from game_res.subtract_taxes() once the
#whole bill is known. Unlike the service, craft and production reports it needs no folding: the
#week's charges are collected in one pass by game_res.collect_weekly_expenses() and arrive here
#complete, ledger and all.
#
#The lines behind the fold are built here rather than by the collectors so that every one of them
#goes through the _report_text() guard below - a source that formatted its own key would take the
#whole row down in any locale that has not caught up with it. `details` is turn-local like every
#other breakdown: game_globals.serialize() drops it, so a report read back from a save is a total
#with nothing left to unfold.
#
#A week that costs nothing writes nothing - a household of slaves would otherwise get a row
#saying so every seven days.
func mansion_activity_upkeep(ledger):
	if ledger.total <= 0:
		return
	var lines = []
	for record in ledger.entries:
		lines.append(_report_text(record.key, record.values))
	mansion_activity_log_add('upkeep', _upkeep_report_text(ledger.total, lines.size()),
		{total = ledger.total, details = lines})


#A locale that has not caught up with a new string gets the key itself back from tr(), and a key
#carries no format specifiers: `%` on it does not fall back, it aborts the function outright. The
#entry would then be stored with no text at all and the log could not draw the row - a whole
#category of the turn's news would go missing rather than merely read badly. So an untranslated
#key is shown as itself with its numbers after it, which is ugly and unmistakable, and the row
#survives.
func _report_text(key, values):
	var line = tr(key)
	if line == key:
		for value in values:
			line += " " + str(value)
		return line
	return line % values


func _service_report_text(total, workers):
	return _report_text("MANSION_ACTIVITY_SERVICE_REPORT", [total, workers])


func _craft_report_text(total, crafters):
	return _report_text("MANSION_ACTIVITY_CRAFT_REPORT", [total, crafters])


func _production_report_text(total, kinds):
	return _report_text("MANSION_ACTIVITY_PRODUCTION_REPORT", [total, kinds])


func _upkeep_report_text(total, charges):
	return _report_text("MANSION_ACTIVITY_UPKEEP_REPORT", [total, charges])


#A lone arrival keeps the sentence it always had. More than one is named by the travel groups they
#came in, and the place is named only while they all got to the same one - otherwise the places are
#on the lines behind the fold.
func _arrival_report_text(arrivals):
	var mansion = ResourceScripts.game_world.mansion_location
	if arrivals.size() == 1:
		var single_key = "MANSION_ACTIVITY_ARRIVAL_MANSION_LINK" if arrivals[0].location == mansion else "MANSION_ACTIVITY_ARRIVAL_LOCATION"
		return _report_text(single_key, [arrivals[0].name, _arrival_link(arrivals[0].location)])
	var groups = _arrival_group_names(arrivals)
	var destinations = _arrival_destinations(arrivals)
	if destinations.size() > 1:
		return _report_text("MANSION_ACTIVITY_ARRIVAL_REPORT_SPREAD", [groups, destinations.size()])
	var report_key = "MANSION_ACTIVITY_ARRIVAL_REPORT_MANSION" if destinations[0] == mansion else "MANSION_ACTIVITY_ARRIVAL_REPORT"
	return _report_text(report_key, [groups, _arrival_link(destinations[0])])


#One line per travel group, in the order the turn first saw each: the group's name, where it got to
#when the turn's arrivals went to more than one place, and who is in it. A group is keyed on its
#place as well as its name, because two places can each hold a group of the same name until the
#map next tidies them up.
func _arrival_detail_lines(arrivals):
	var several_places = _arrival_destinations(arrivals).size() > 1
	var groups = {}
	for record in arrivals:
		var key = "%s|%s" % [record.location, record.group]
		if !groups.has(key):
			groups[key] = {location = record.location, group = record.group, names = []}
		groups[key].names.append(record.name)
	var lines = []
	for key in groups:
		var group = groups[key]
		var names = PoolStringArray(group.names).join(", ")
		if several_places:
			lines.append(_report_text("MANSION_ACTIVITY_ARRIVAL_GROUP_AT",
				[_arrival_group_label(group.group), _arrival_link(group.location), names]))
		else:
			lines.append(_report_text("MANSION_ACTIVITY_ARRIVAL_GROUP", [_arrival_group_label(group.group), names]))
	return lines


#Every travel group among the turn's arrivals, named once however many places it got to, in the
#order the turn first saw them.
func _arrival_group_names(arrivals):
	var labels = []
	for record in arrivals:
		input_handler.append_not_duplicate(labels, _arrival_group_label(record.group))
	return PoolStringArray(labels).join(", ")


#A group's name as the log shows it, the same on the row and behind the fold. It goes through tr()
#the way the map's own group label does.
func _arrival_group_label(group):
	return "[color=#72c8d9]%s[/color]" % tr(group)


func _arrival_destinations(arrivals):
	var destinations = []
	for record in arrivals:
		input_handler.append_not_duplicate(destinations, record.location)
	return destinations


#The place an arrival names, as a link MansionLogModule._on_meta_clicked() can follow.
func _arrival_link(location):
	if location == ResourceScripts.game_world.mansion_location:
		return "[url=mansion][color=#72c8d9]%s[/color][/url]" % tr("MANSION_LABEL")
	var loc_data = ResourceScripts.world_gen.get_location_from_code(location)
	var loc_name = tr(loc_data.name) if loc_data != null else str(location)
	return "[url=loc:%s][color=#72c8d9]%s[/color][/url]" % [location, loc_name]


func _stat_change_text(character, parts):
	return tr("MANSION_ACTIVITY_STAT_CHANGES") % [character.get_short_name(),
		PoolStringArray(parts).join(", ")]


#The activity log names items, and the log entries are bbcode. Gear carries a quality, so its
#name reads there in the same colour the inventory and tooltips give it; materials and usables
#have no quality and stay plain.
func colorize_item_quality(text, quality):
	if quality == null || quality == '':
		return text
	var color = variables.hexcolordict.get("quality_" + quality)
	if color == null:
		return text
	return "[color=%s]%s[/color]" % [color, text]

#quite ugly method to stop manifest befor main viewport is ready
#it's probably useful only for test, but still seems "normal" problem for get_spec_node()
#If there is an another way to check viewport's readiness, change this!
func free_manifest():
	can_manifest = true
func manifest(text, person = null):
	if !can_manifest: return
	if person == null:
		person = ResourceScripts.game_party.get_master()
	var node = input_handler.get_spec_node(input_handler.NODE_CHAT)
	node.add_new_chatter(person, text)

func manifest_and_log(label, text, person = null):
	manifest(text, person)
	text_log_add(label, text)

#Stat changes an event hands out. The direction is coloured rather than spelled out, because
#these arrive several at a time and read as a list - see mansion_activity_stat_change().
func character_stat_change(character, data):
	var part = get_stat_name(data.code)
	#appearance fields and hidden counters have no display name - the log would print the bare key
	var shown = part != "STAT%s" % data.code.to_upper()
	if data.operant == '+':
		character.add_stat(data.code, data.value)
		part += " [color=%s]+%s[/color]" % [variables.hexcolordict.k_green, data.value]
	elif data.operant == '=':
		character.set_stat(data.code, data.value)
		part += " [color=%s]= %s[/color]" % [variables.hexcolordict.k_gray, data.value]
	else:
		character.add_stat(data.code, -data.value)
		part += " [color=%s]-%s[/color]" % [variables.hexcolordict.k_red, data.value]
	if shown:
		mansion_activity_stat_change(character, part)
#	manifest(text, character)
#	character.set(data.code, input_handler.math(data.operant, character.get(data.code), data.value))

func get_active_location_races():
	var locdata = input_handler.active_location
	if locdata != null and locdata.has('character_data'):
		var chardata = locdata.character_data
		if chardata.has('races') and !chardata.races.empty():
			return chardata.races
	var areadata = input_handler.active_area
	if areadata != null:
		if areadata.has('races') and !areadata.races.empty():
			return areadata.races
		if areadata.has('code') and worlddata.lands.has(areadata.code) and worlddata.lands[areadata.code].has('races'):
			return worlddata.lands[areadata.code].races
	return [['random', 1]]


func make_local_recruit(args):
	var newchar = ResourceScripts.scriptdict.class_slave.new("local_recruit")
	if args == null:
		newchar.generate_random_character_from_data(input_handler.weightedrandom(input_handler.active_location.races))
	else:
		var race = 'random'
		var des_class = null
		var difficulty = 0
		if args.has('races'):
			race = input_handler.weightedrandom(args.races)
			if race == 'dungeon':
				race = input_handler.weightedrandom(get_active_location_races())
			if race == 'local':
				race = input_handler.weightedrandom(input_handler.active_area.races)
			elif race == 'beast':
				var racearray = []
				for i in races.racelist.values():
					if i.tags.has('beast') == true:
						racearray.append(i.code)
				race = racearray[randi()%racearray.size()]
		if args.has('difficulty'):
			difficulty = round(rand_range(args.difficulty[0], args.difficulty[1]))
		newchar.generate_random_character_from_data(race, des_class, difficulty)
		if args.has("bonuses"):
			newchar.add_stat_bonuses(args.bonuses)
		if args.has("type"):
			newchar.set_slave_category(args.type)
	if newchar.get_stat('slave_class') == '': newchar.set_slave_category('servant')
	if args.has("is_hirable"): newchar.set_stat('is_hirable', args.is_hirable)
	return newchar


func check_events(action): #partly obsolete, do not understand always returning false
	var eventarray = []
	if input_handler.active_location.has('scriptedevents'):
		eventarray = input_handler.active_location.scriptedevents
	var erasearray = []
	var eventtriggered = false
	for i in eventarray:
		if i.trigger == action && check_event_reqs(i.reqs) == true:
			if i.event == 'custom_event':
				input_handler.interactive_message(i.args)
			elif i.has('args'):
				input_handler.call(i.event, i.args)
			else:
				input_handler.call(i.event)
			if i.has('oneshot') && i.oneshot == true:
				erasearray.append(i)
	for i in erasearray:
		eventarray.erase(i)
	return eventtriggered


func start_fixed_event(ev):
	var event = scenedata.scenedict[ev]
	if event.has('reqs'):
		if !checkreqs(event.reqs):
			return false
	var eventtype = "event_selection"
	var dict = {}
	if event.has("default_event_type"):
		eventtype = event.default_event_type
	if event.has('bonus_args'):
		dict = event.bonus_args
	input_handler.interactive_message(ev, eventtype, dict)
	return true


func start_unique_event():
	if gui_controller.exploration_dungeon == null:
		return false
	var eventtriggered = false
	var location = gui_controller.exploration_dungeon.active_location
	var active_array = []
	for i in worlddata.random_dungeon_events:
		var event = worlddata.random_dungeon_events[i]
		if ResourceScripts.game_progress.seen_events.has(event.event): 
			continue
		if !event.dungeons.has(str(location.code)): 
			continue
#		if event.has('levels') and !event.levels.has(gui_controller.exploration_dungeon.active_location.current_level + 1): 
#			continue
		if event.has('reqs') and !checkreqs(event.reqs): 
			continue
		active_array.append(event.event)
	if active_array.size() > 0:
		var selected_event = input_handler.random_from_array(active_array)
		var eventtype = "event_selection"
		var dict = {}
		if scenedata.scenedict[selected_event].has("default_event_type"):
			eventtype = scenedata.scenedict[selected_event].default_event_type
		if scenedata.scenedict[selected_event].has('bonus_args'):
			dict = scenedata.scenedict[selected_event].bonus_args
		input_handler.interactive_message(selected_event, eventtype, dict)
		eventtriggered = true
	return eventtriggered


func start_random_event(): #maybe obsolete - for needed only as fallback for unique or fixed ones call if no event is avaliable
	var eventarray = input_handler.active_location.randomevents
	var eventtriggered = false
	var active_array = []
	for i in eventarray:
		var event = scenedata.scenedict[i[0]]
		if event.has('reqs'):
			if checkreqs(event.reqs):
				active_array.append(i)
		else:
			active_array.append(i)
	if active_array.size() > 0:
		active_array = input_handler.weightedrandom(active_array)
		var eventtype = "event_selection"
		var dict = {}
		if scenedata.scenedict[active_array].has("default_event_type"):
			eventtype = scenedata.scenedict[active_array].default_event_type
		if scenedata.scenedict[active_array].has('bonus_args'):
			dict = scenedata.scenedict[active_array].bonus_args
		input_handler.interactive_message(active_array, eventtype, dict)
		eventtriggered = true
	return eventtriggered


func check_event_reqs(reqs):
	var progress = input_handler.active_location.progress
	var check = true
	for i in reqs:
		match i.code:
			'level':
				check = input_handler.operate(i.operant, progress.level, i.value)
			'stage':
				check = input_handler.operate(i.operant, progress.stage, i.value)
			'dungeon_complete':
				check = i.value == input_handler.exploration_node.check_dungeon_end()
			'value_check':
				check = valuecheck(i)
		if check == false:
			break
	return check

func check_group(group):
	var counter = 0
	var cleararray = []
	for i in group:
		if ResourceScripts.game_party.characters.has(group[i]):
			counter += 1
		else:
			cleararray.append(i)
	for i in cleararray:
		group.erase(i)
	if counter == 0:
		return false
	else:
		return true

func check_location_group():
	return check_group(input_handler.active_location.group)

func StartCombat(encounter = null):
	if input_handler.combat_node == null:
		input_handler.combat_node = input_handler.get_combat_node()
	var data
	var args = {}
	if encounter != null:
		data = Enemydata.encounters[encounter]
#		if data.has('no_rnd_captured') and data.no_rnd_captured:
#			char_roll_data.no_roll = true
		input_handler.encounter_win_script = Enemydata.encounters[encounter].win_effects
		input_handler.encounter_lose_script = Enemydata.encounters[encounter].lose_effects
		if data.has('enemy_stats_mod'):
			args.enemy_stats_mod = data.enemy_stats_mod
		if data.has('hpmod'):
			args.hpmod = data.hpmod
	
#	if ResourceScripts.game_globals.skip_combat == true:
#		input_handler.finish_combat()
#		return
	
	if encounter == null:
		StartAreaCombat()
		return
	
	var enemies
	match data.unittype:
		'randomgroup':
			enemies = make_enemies(data.unitcode, true)
#	var combat = get_combat_node()
#	combat.encountercode = data.unitcode
	
	input_handler.combat_node.encountercode = data.unitcode
	input_handler.combat_node.set_norun_mode(true)
	input_handler.combat_node.start_combat(input_handler.active_location.group, enemies, data.bg, data.bgm, args)

func StartQuestCombat(encounter):
	pass

func StartAreaCombat(): #rnd all and always
	input_handler.encounter_win_script = null
	input_handler.encounter_lose_script = null
	var enemydata
	var enemygroup = {}
	var enemies = []
	var music = 'combattheme'
	var background = 'background'
	
	if input_handler.active_location.has('custom_background'):
		background = input_handler.active_location.custom_background
	
	if enemydata == null:
		enemydata = input_handler.active_location.enemies

	enemies = make_enemies(enemydata)

	var enemy_stats_mod = (1 - variables.difficulty_per_level) + variables.difficulty_per_level * gui_controller.exploration_dungeon.active_location.current_level
	var data = {enemy_stats_mod = enemy_stats_mod}
	if input_handler.combat_node == null:
		input_handler.combat_node = input_handler.get_combat_node()
	input_handler.combat_node.encountercode = enemydata
	input_handler.combat_node.set_norun_mode(false)
	input_handler.combat_node.start_combat(input_handler.active_location.group, enemies, background, music, data)


func StartFixedAreaCombat(data): #non-rnd, 2test, 2fix
	input_handler.encounter_win_script = data.get('win_effects')
	input_handler.encounter_lose_script = null
	var enemydata
	var enemygroup = {}
	var enemies = []
	var music = 'combattheme'
	var background = 'background'
	
	if gui_controller.exploration_dungeon.active_location.has('custom_background'):
		background = gui_controller.exploration_dungeon.active_location.custom_background
	
	enemydata = data.enemy_code
	enemies = data.enemies.duplicate(true)
	
	char_roll_data.rare = data.rare

#	enemies = make_enemies(enemydata)
	if data.has('miniboss') and data.miniboss:
		char_roll_data.mboss = true
		for pos in enemies:
			if enemies[pos] == null: 
				continue
			if enemies[pos].ends_with('_rare'):
				enemies[pos] = enemies[pos].trim_suffix("_rare")
			enemies[pos] += "_miniboss"
	
	var enemy_stats_mod
	if gui_controller.exploration_dungeon.active_location.tags.has('infinite'):
		enemy_stats_mod = 1 + gui_controller.exploration_dungeon.active_location.current_level * variables.difficulty_per_level_survival
	else:
		enemy_stats_mod = (1 - variables.difficulty_per_level) + variables.difficulty_per_level * gui_controller.exploration_dungeon.active_location.current_level
	var combat_data = {enemy_stats_mod = enemy_stats_mod}
	for arg in ['instawin', 'hpmod', 'xp_mod']:
		if data.has(arg):
			combat_data[arg] = data[arg]
	if input_handler.combat_node == null:
		input_handler.combat_node = input_handler.get_combat_node()
	if data.has('intimidate') and data.intimidate:
		combat_data.instawin = true
		data.intimidate = false
	input_handler.combat_node.encountercode = enemydata
	input_handler.combat_node.set_norun_mode(false)
	input_handler.combat_node.start_combat(gui_controller.exploration_dungeon.active_location.group, enemies, background, music, combat_data)


func make_enemies(enemydata, quest = false):
	var enemies
	if typeof(enemydata) == TYPE_ARRAY:
		enemies = input_handler.weightedrandom(enemydata)
		enemies = makerandomgroup(Enemydata.enemygroups[enemies], quest)
	elif Enemydata.enemygroups.has(enemydata):
		enemies = makerandomgroup(Enemydata.enemygroups[enemydata], quest)
	else:
		enemies = makespecificgroup(enemydata)
	return enemies

func makespecificgroup(group):
	var enemies = Enemydata.predeterminatedgroups[group]
	var combatparty = {1 : null, 2 : null, 3 : null, 4 : null, 5 : null, 6 : null}
	for i in enemies.group:
		combatparty[i] = enemies.group[i]

	return combatparty

func makerandomgroup(enemygroup, quest = false):
	var array = []
	for i in enemygroup.units:
		var size = rng.randi_range(enemygroup.units[i][0], enemygroup.units[i][1])
#		var size = rng_controllable.randi_range(enemygroup.units[i][0],enemygroup.units[i][1])
		if size != 0:
			array.append({units = i, number = size})
	var countunits = 0
	for i in array:
		countunits += i.number
	if countunits > 6:
		array[randi() % array.size()].number -= (countunits - 6)

	#Assign units to rows
	var combatparty = {1 : null, 2 : null, 3 : null, 4 : null, 5 : null, 6 : null}
	for i in array:
		var unit = Enemydata.enemies[i.units]
		while i.number > 0:
			var temparray = []

			if true:
				#smart way
				for j in combatparty:
					if combatparty[j] != null:
						continue
					var aiposition = input_handler.random_from_array(unit.ai_position)
#					var aiposition = input_handler.random_from_array(unit.ai_position, rng_controllable)
					if aiposition == 'melee' && j in [1,2,3]:
						temparray.append(j)
					if aiposition == 'ranged' && j in [4,5,6]:
						temparray.append(j)
					if aiposition == 'any':
						temparray.append(j)

				if temparray.empty():
					for j in combatparty:
						if combatparty[j] == null:
							temparray.append(j)
			else:
				#stupid way
				for j in combatparty:
					if combatparty[j] != null:
						temparray.append(j)

			if temparray.size() > 0:
				combatparty[input_handler.random_from_array(temparray)] = i.units
			i.number -= 1
	
	#handle rares
	if !quest:
		var champarr = []
		for pos in combatparty:
			if combatparty[pos] == null: continue
			if rng.randf() < variables.enemy_rarechance:
#			if rng_controllable.randf() < variables.enemy_rarechance:
				champarr.push_back(pos)
				char_roll_data.rare = true
		while champarr.size() > 3:
			champarr.remove(rng.randi_range(0, champarr.size()-1))
#			champarr.remove(rng_controllable.randi_range(0, champarr.size()-1))
		for pos in champarr:
			combatparty[pos] += "_rare"
	return combatparty


#The one way a location is marked as done with - by the story, by a quest, or by the death of a
#dungeon's last boss. It is not removed here: game_world.sweep_cleared_locations() does that once
#the place has stood empty long enough. `abandoned` only picks the label: a quest given up on
#leaves its dungeon behind rather than cleared.
func declare_location_cleared(locationid, abandoned = false):
	var location = ResourceScripts.world_gen.get_location_from_code(locationid)
	if location == null: return false
	if !ResourceScripts.game_world.can_clear_location(location): return false
	if !location.get('cleared', false):
		location.cleared = true
		location.removal_hours = 0
		location.abandoned = abandoned
	elif !abandoned:
		#a boss put down in a dungeon left behind earns it the honest label
		location.abandoned = false
	refresh_location_status_ui(location)
	return true


func Reward(selectedquest, suspend_rep = false):
	# input_handler.PlaySound("questcomplete")
	var return_reputation = false
	var reputation_value = 0
	var guild
	if selectedquest.rewards.has('spec_rules'):
		for spec_rule in selectedquest.rewards.spec_rules:
			match spec_rule.rule:
				'item_based_gold':
					var val = spec_rule.mul * selectedquest.turned_value
					val *= 1 + variables.master_charm_quests_gold_bonus[int(ResourceScripts.game_party.get_master().get_stat('charm_factor'))]
					ResourceScripts.game_res.money += round(val)
				'reputation':
					reputation_value = round(spec_rule.value + spec_rule.value * variables.master_charm_quests_rep_bonus[int(ResourceScripts.game_party.get_master().get_stat('charm_factor'))])
					guild = selectedquest.source
					if suspend_rep:
						return_reputation = true
					else:
						common_effects([{code = 'reputation', name = guild, value = reputation_value, operant = '+'}])
	if selectedquest.rewards.has('gold'):
		ResourceScripts.game_res.money += round(selectedquest.rewards.gold + selectedquest.rewards.gold
			* variables.master_charm_quests_gold_bonus[int(ResourceScripts.game_party.get_master().get_stat('charm_factor'))])
	if selectedquest.rewards.has('materials'):
		for i in selectedquest.rewards.materials:
			ResourceScripts.game_res.gain_material(i, selectedquest.rewards.materials[i])
	if selectedquest.rewards.has('items'):
		for i in selectedquest.rewards.items:
			AddItemToInventory(i)
	
	#old (loot-system less) rewords. Legacy code for bug fix. Delete with time (31 oct 2025)
#	var is_recount_reputation = false
#	for i in selectedquest.rewards:
#		match i.code:
#			'gold':
#				if i.value is Array:
#					var val = i.value[0] * selectedquest.turned_value
#					val *= 1 +  variables.master_charm_quests_gold_bonus[int(ResourceScripts.game_party.get_master().get_stat('charm_factor'))]
#					ResourceScripts.game_res.money += round(val)
#				else:
#					ResourceScripts.game_res.money += round(i.value + i.value * variables.master_charm_quests_gold_bonus[int(ResourceScripts.game_party.get_master().get_stat('charm_factor'))])
#			'reputation':
#				# ResourceScripts.game_world.areas[selectedquest.area].factions[selectedquest.source].reputation += round(i.value + i.value * variables.master_charm_quests_rep_bonus[int(ResourceScripts.game_party.get_master().get_stat('charm_factor'))])
#				# ResourceScripts.game_world.areas[selectedquest.area].factions[selectedquest.source].totalreputation += round(i.value + i.value * variables.master_charm_quests_rep_bonus[int(ResourceScripts.game_party.get_master().get_stat('charm_factor'))])
#				reputation_value = round(i.value + i.value * variables.master_charm_quests_rep_bonus[int(ResourceScripts.game_party.get_master().get_stat('charm_factor'))])
#				guild = selectedquest.source
#				is_recount_reputation = true
#			'gear':
#				AddItemToInventory(CreateGearItemQuest(i.item, i.itemparts, selectedquest))
#			'gear_static':
#				AddItemToInventory(CreateGearItem(i.item, {}))
#			'material':
#				ResourceScripts.game_res.materials[i.item] += i.value
#			'usable':
#				AddItemToInventory(CreateUsableItem(i.item, i.value))

	guild_reputation_progress(selectedquest.area)
	if return_reputation:
		return {value = reputation_value, guild = guild}
	return null


#The guilds_introduction step that waits on guild reputation; the slave market's guild orders run it too.
func guild_reputation_progress(area):
	#remake into data system
	if area == 'plains':
		for i in ResourceScripts.game_world.areas[area].factions.values():
			if i.totalreputation >= 300 && ResourceScripts.game_progress.get_active_quest("guilds_introduction") != null && ResourceScripts.game_progress.get_active_quest("guilds_introduction").stage == 'stage1':
				ResourceScripts.game_progress.get_active_quest("guilds_introduction").stage = 'stage1_5'
				common_effects([{code = 'add_timed_event', value = "guilds_elections_switch", args = [{type = 'add_to_date', date = [1,1], hour = 1}]}])
	if ResourceScripts.game_progress.get_active_quest("guilds_introduction") != null && ResourceScripts.game_progress.get_active_quest("guilds_introduction").stage == 'stage1_5':
		var counter = false
		for i in ResourceScripts.game_progress.stored_events.timed_events:
			if i.has('action'):
				continue
			if i.code == 'guilds_elections_switch':
				counter = true
		if counter == false:
			common_effects([{code = 'add_timed_event', value = "guilds_elections_switch", args = [{type = 'add_to_date', date = [1,1], hour = 1}]}])



#Erases a location for good. Nobody is ever dragged home by it: an occupied place is only marked
#as cleared instead, so no character is ever left pointing at a location that is no longer there.
#`keep_characters` is for make_quest_location replacing a place under the people parked in it.
#Returns what was left behind, for the activity log, or null when nothing was removed.
func remove_location(locationid, keep_characters = false):
	var location = ResourceScripts.world_gen.get_location_from_code(locationid)
	if location == null: return null
	if location.type in ['capital', 'settlement']:
		print('WARNING - incorrect location removal')
		return null
	if !keep_characters and ResourceScripts.game_world.is_location_occupied(locationid):
		declare_location_cleared(locationid)
		return null
	var report = {name = location.name, sold = 0, freed = 0, gold = 0}
	ResourceScripts.game_res.remove_tasks_for_location(location.id)
	#the same split the captives panel's Quick Sell makes: the ones taken in a fight are sold,
	#anybody else is let go
	for id in location.get('captured_characters', []):
		var tchar = characters_pool.get_char_by_id(id)
		if tchar == null: continue
		if tchar.src == 'random_combat':
			var val = int(tchar.calculate_price(true) / 2)
			ResourceScripts.game_res.money += val
			report.gold += val
			report.sold += 1
		else:
			report.freed += 1
		tchar.is_active = false
	ResourceScripts.game_world.remove_location(locationid)
	refresh_ui_after_location_removal(locationid)
	return report


#A removal can land during a day tick or in the middle of loading a save, where half the screens
#do not exist yet, so every node here is checked before it is touched.
func refresh_ui_after_location_removal(locationid):
	if gui_controller.nav_panel != null and is_instance_valid(gui_controller.nav_panel):
		gui_controller.nav_panel.build_accessible_locations()
	if gui_controller.mansion != null and is_instance_valid(gui_controller.mansion):
		var rooms = gui_controller.mansion.get_node_or_null("MansionRoomsModule")
		if rooms != null and rooms.get("place") == locationid:
			rooms.set_place('aliron')


func refresh_location_status_ui(location):
	for screen in [gui_controller.exploration_dungeon, gui_controller.exploration]:
		if screen == null or !is_instance_valid(screen) or !screen.is_visible_in_tree():
			continue
		if screen.active_location == null or screen.active_location.id != location.id:
			continue
		screen.build_location_description()
		if screen.has_method("open_location_actions"):
			screen.open_location_actions()


func is_location_on_screen(locationid):
	if gui_controller.current_screen == gui_controller.mansion:
		return false
	for screen in [gui_controller.exploration_dungeon, gui_controller.exploration]:
		if screen == null or !is_instance_valid(screen) or !screen.is_visible_in_tree():
			continue
		if screen.active_location != null and screen.active_location.id == locationid:
			return true
	return false


func get_location_cleared_tooltip(location):
	var state = ResourceScripts.game_world.get_location_removal_state(location)
	if !state.cleared:
		return ""
	var lines = [tr("LOC_ABANDONED_TOOLTIP") if state.abandoned else tr("LOC_CLEARED_TOOLTIP")]
	lines.append(_report_text("LOC_REMOVAL_TIMER_LEFT", [state.left]))
	return PoolStringArray(lines).join("\n")


func unquest_location(locationid):
	var location = ResourceScripts.world_gen.get_location_from_code(locationid)
	if location == null: return
	location.tags.erase('quest')
	var area = ResourceScripts.world_gen.get_area_from_location_code(locationid)
	var ldata = ResourceScripts.game_world.location_links[locationid]
	if ldata.category != "questlocations":
		print ("warning - location %s is not quest" % locationid)
		return
	if !location.has("questid"):
		print ("error - quest location %s has no associated quest" % locationid)
		return
	if ResourceScripts.game_progress.if_quest_active(location.questid):
		print ("error - quest for location %s is active" % locationid)
		return
	ldata.category = "locations"
	area.questlocations.erase(locationid)
	area.locations[locationid] = location


func return_characters_from_location(locationid):
	var location = ResourceScripts.world_gen.get_location_from_code(locationid)
	if location == null:
		#possibly not that simple
		return
	var area = ResourceScripts.world_gen.get_area_from_location_code(locationid)
	for id in ResourceScripts.game_party.character_order:
		var person = ResourceScripts.game_party.characters[id]
		if person.check_location(location.id):
			if ResourceScripts.game_globals.instant_travel:
				person.travel.location = ResourceScripts.game_world.mansion_location
				person.travel.travel_origin = ''
				person.return_to_task()
			else:
				person.return_to_mansion() 


var char_roll_data = {}
func reset_roll_data():
	char_roll_data.no_roll = false
	char_roll_data.max_amount = 4
	char_roll_data.lvl = 0
	char_roll_data.mf = 0
	char_roll_data.rare = false
	char_roll_data.mboss = false
	char_roll_data.uniq = false
	char_roll_data.event = false
	char_roll_data.trait_bonus = false
	char_roll_data.area = 'plains'
	char_roll_data.diff = 'medium'
#	match ResourceScripts.game_globals.difficulty:
#		'easy':
#			char_roll_data.diff = 2
#		'medium':
#			char_roll_data.diff = 4
#		'hard':
#			char_roll_data.diff = 6


func get_rolled_diff(): #excluding event bonus
	var t_diff = 0
	match char_roll_data.diff:
		'easy':
			t_diff = 2
		'medium':
			t_diff = 4
		'hard':
			t_diff = 6
		'infinite':
			if char_roll_data.lvl <= 10:
				t_diff = char_roll_data.lvl * 0.5
			else:
				t_diff = 3 + char_roll_data.lvl * 0.2
	t_diff += char_roll_data.lvl
	if char_roll_data.rare: t_diff += 1
	if char_roll_data.uniq: t_diff += 2 
#	if char_roll_data.trait_bonus: t_diff += 2 not implemented
	
	return t_diff


#The ceiling the captives of this fight are rolled against. Keyed by the dungeon's difficulty tier,
#so a rare enemy or a boss - which raise the difficulty, not the tier - stays under the same roof
#as the rest of the floor. The endless tower ('infinite') and hard dungeons are not capped.
func get_rolled_factor_cap():
	return variables.dungeon_factor_caps.get(char_roll_data.diff, variables.maximum_factor_value)


func roll_characters():
	var res = []
	if char_roll_data.no_roll:
		reset_roll_data()
		return res
	var chance1 = variables.dungeon_character_chances.initial_char_chance
	var chance2 = variables.dungeon_character_chances.initial_second_char_chance
	
	if char_roll_data.rare: 
		chance1 = variables.dungeon_character_chances.rare_char_chance
		chance2 = variables.dungeon_character_chances.rare_second_char_chance
	if char_roll_data.uniq: 
		chance1 = variables.dungeon_character_chances.boss_chance
	if char_roll_data.mboss: 
		chance1 = variables.dungeon_character_chances.mboss_chance
		chance2 = variables.dungeon_character_chances.mboss_second_chance
#	if char_roll_data.trait_bonus: not implemented
#		chance1 = 0.5
#		chance2 = 0.15
	
	var t_diff = get_rolled_diff()
	if char_roll_data.event: t_diff += variables.dungeon_character_chances.event_diff_bonus
	if char_roll_data.mboss: t_diff += variables.dungeon_character_chances.mboss_diff_bonus
	var t_cap = get_rolled_factor_cap()
	
	var t_race = 'random'
	var areadata = input_handler.active_area
	var locdata = input_handler.active_location
	var racedata = []
	if areadata.has('races'):
		racedata = areadata.races.duplicate()
	elif worlddata.lands[areadata.code].has('races'):
		areadata.races = worlddata.lands[areadata.code].races
		racedata = areadata.races.duplicate()
	else:
		print("ERROR - no racedata for %s" % areadata.code)
	var manhunt_values = []
	for ch_id in input_handler.active_location.group.values():
		var scout = characters_pool.get_char_by_id(ch_id)
		if scout != null:
			manhunt_values.push_back(scout.get_stat('manhunt'))#fame included
	manhunt_values.sort()
	var manhunt_bonus = 0.0
	for i in range(max(manhunt_values.size() - 2, 0), manhunt_values.size()):
		manhunt_bonus += manhunt_values[i] * 0.1
	if locdata.has('character_data'):
		locdata = locdata.character_data
		if locdata.has('chance_mod'):
			var chance_mod = locdata.chance_mod + manhunt_bonus
			chance1 *= chance_mod
			chance2 *= chance_mod
		if locdata.has('races'):
			racedata = locdata.races.duplicate()
		 #or weight_random if data is weighted 
#		race = input_handler.weightedrandom(input_handler.active_area.races)
	
	var n = 0
	if rng.randf() < chance1:
		if racedata is Array and !racedata.empty():
			t_race = input_handler.weightedrandom(racedata)
		if t_race == 'local':
			if areadata.has('races'):
				t_race = input_handler.weightedrandom(areadata.races)
			else:
				print("ERROR - no racedata for %s" % areadata.code)
		var newslave = ResourceScripts.scriptdict.class_slave.new("random_combat")
		newslave.generate_random_character_from_data(t_race, null, t_diff, [], [], t_cap)
		newslave.is_active = true
#		newslave.set_slave_category('servant')
		remember_local_race(newslave)
		res.push_back(newslave.id)
		n += 1
		while rng.randf() < chance2 and n < char_roll_data.max_amount:
			if racedata is Array and !racedata.empty():
				t_race = input_handler.weightedrandom(racedata)
			if t_race == 'local':
				t_race = input_handler.weightedrandom(areadata.races)
			newslave = ResourceScripts.scriptdict.class_slave.new("random_combat")
			newslave.generate_random_character_from_data(t_race, null, t_diff, [], [], t_cap)
			newslave.is_active = true
#			newslave.set_slave_category('servant')
			remember_local_race(newslave)
			res.push_back(newslave.id)
			n += 1

	reset_roll_data()
	return res


#Places of the same kind share what has been found in them: the infinite dungeon goes by its current biome,
#whose character data changes with the floor, everything else by its location template.
func location_race_key(location):
	if !(location is Dictionary):
		return ''
	return str(location.get('biome', location.get('code', '')))


#What the player has actually turned up in places of this kind. The dungeon tooltip shows only these, so a
#race stays hidden until one of its own has stood in the captives list.
func remember_local_race(person):
	var location = input_handler.active_location
	var key = location_race_key(location)
	if person == null or key == '':
		return
	var code = person.get_stat('race')
	if code == null or code == '':
		return
	var seen = ResourceScripts.game_world.seen_races
	if !seen.has(key):
		seen[key] = []
	if !seen[key].has(code):
		seen[key].append(code)


#The location's own race table in its own order, each entry marked with whether one has been taken in a
#place of this kind.
#Beastkin collapse to Halfkin when furry is off, the same way ch_stats does when it builds the character -
#otherwise the tooltip promises a race the player can never get.
func location_race_slots(location):
	var res = []
	if !(location is Dictionary) or !location.has('character_data'):
		return res
	var seen = ResourceScripts.game_world.seen_races.get(location_race_key(location), [])
	var listed = []
	for entry in location.character_data.get('races', []):
		var code = str(entry[0] if entry is Array else entry)
		if !input_handler.globalsettings.furry and code.find("Beastkin") >= 0:
			code = code.replace("Beastkin", "Halfkin")
		if !races.racelist.has(code) or listed.has(code):
			continue
		listed.append(code)
		res.append({race = code, known = seen.has(code)})
	return res


func roll_hirelings(loc, recruiter = null):
	var t_diff = 10 #stub main
	if char_roll_data.event: t_diff += 2
	
	var t_race = 'random'
	var locdata = ResourceScripts.world_gen.get_location_from_code(loc)
	var areadata = ResourceScripts.world_gen.get_area_from_location_code(loc)
	var racedata = []
	if areadata.has('races'):
		racedata = areadata.races.duplicate()
	if locdata.has('character_data'):
		var locdata1 = locdata.character_data
		if locdata1.has('races'):
			racedata = locdata1.races.duplicate()
		if locdata1.has('diff_roll'):
			t_diff = locdata1.diff_roll
	if recruiter != null:
		t_diff += recruiter.get_stat('manhunt')#fame included
	
	
	if racedata is Array and !racedata.empty():
		t_race = input_handler.weightedrandom(racedata)
	if t_race == 'local':
		t_race = input_handler.weightedrandom(areadata.races)
	var newslave = ResourceScripts.scriptdict.class_slave.new("random_hireling")
	newslave.generate_random_character_from_data(t_race, null, t_diff)
	newslave.is_active = true
	newslave.set_slave_category('servant')
	
	if !locdata.has('captured_characters'):
		locdata.captured_characters = []
	locdata.captured_characters.push_back(newslave.id)
	input_handler.emit_signal("LocationSlavesUpdate")
	return newslave


var yes
var no

func common_effects(effects, from_event = false):
	for i in effects:
		match i.code:
			'money_change':
				ResourceScripts.game_res.update_money(i.operant, i.value)
				text_log_add('mansion', "Gold: %s%s " % [i.operant, i.value])
			'material_change':
				ResourceScripts.game_res.update_materials(i.operant, i.material, i.value)
				text_log_add("mansion", "%s %s %s" % [
					Items.materiallist[i.material].name, i.operant, i.value])
			'make_story_character':
				if ResourceScripts.game_party.get_unique_slave(i.value.to_lower()) == null:
					var newslave = ResourceScripts.scriptdict.class_slave.new("common_story")
					newslave.generate_predescribed_character(worlddata.pregen_characters[i.value])
					if "recruit_from_location" in i:
						newslave.travel.area = input_handler.active_area.code
						newslave.travel.location = input_handler.active_location.id
					if "send_to_mansion" in i:
						if i.send_to_mansion:
							newslave.return_to_mansion()
					if "slave_category" in i:
						newslave.set_slave_category(i.slave_category)
					#newslave.set_slave_category(newslave.slave_class)
					ResourceScripts.game_party.add_slave(newslave)
					ResourceScripts.game_party.build_starting_relations(newslave.id)
					if from_event:
						var unique_code = newslave.get_stat("unique")
						if unique_code != null:
							var recruited_decision = "%s_recruited" % str(unique_code).to_lower()
							if !ResourceScripts.game_progress.decisions.has(recruited_decision):
								ResourceScripts.game_progress.decisions.append(recruited_decision)
			'add_timed_event':
				if scenedata.scenedict.has(i.value):
					if i.has('skip_existing') and i.skip_existing and ResourceScripts.game_progress.timed_event_exists(i.value):
						pass #to get rid of unsafe continue inside match
					else:
						var newevent = {reqs = [], code = i.value}
						for k in i.args:
							match k.type:
								'add_to_date':
									var newreq = [{type = 'date', operant = 'eq', value = ResourceScripts.game_globals.date + round(rand_range(k.date[0], k.date[1]))}, {type = 'hour', operant = 'eq', value = k.hour}]
									newevent.reqs += newreq
								'fixed_date':
									var newreq = [{type = 'date', operant = 'eq', value = k.date}, {type = 'hour', operant = 'eq', value = k.hour}]
									newevent.reqs += newreq
								'add_to_hour':
									#the day used to roll over when the CURRENT hour was the last of the
									#day rather than when the sum actually ran past it. Anything landing
									#more than one turn ahead was therefore dated to an hour of today
									#that had already gone by - a schedule the tick could never match.
									#Every use in the data today asks for a single hour, which is the one
									#case the old arithmetic got right, so this only ever mattered to
									#whoever wrote the next one
									var date = ResourceScripts.game_globals.date
									var hour = int(ResourceScripts.game_globals.hour) + int(round(rand_range(k.hour[0], k.hour[1])))
									while hour > variables.HoursPerDay:
										hour -= variables.HoursPerDay
										date += 1
									var newreq = [{type = 'date', operant = 'eq', value = date}, {type = 'hour', operant = 'eq', value = hour}]
									newevent.reqs += newreq
								'action_to_date':
									var newreq = [{type = 'date', operant = 'eq', value = ResourceScripts.game_globals.date + round(rand_range(k.date[0], k.date[1]))}, {type = 'hour', operant = 'eq', value = k.hour}]
									newevent.action = k.action
									newevent.reqs += newreq
						ResourceScripts.game_progress.stored_events.timed_events.append(newevent)

			'remove_timed_events':
				var array = []
				for k in ResourceScripts.game_progress.stored_events.timed_events:
					if k.code in i.value:
						array.append(k)
				for k in array:
					ResourceScripts.game_progress.stored_events.timed_events.erase(k)
			'unique_character_changes':
				var character
				if i.value == "master":
					character = ResourceScripts.game_party.get_master()
				else:
					character = ResourceScripts.game_party.get_unique_slave(i.value)
				if character != null:
					for k in i.args:
						if k.has('reqs') and !character.checkreqs(k.reqs):
							continue
						if k.code == 'sextrait':
							match k.operant:
								'add':
									character.add_sex_trait(k.value, k.known)
						elif k.code == 'tag':
							match k.operant:
								'remove':
									character.tags.erase(k.value)
									if k.value == 'no_sex' and !character.has_status('no_sex'):
										var text = character.get_short_name() + ": " + tr("CHARLOG_SEX_ACCESS_UNLOCKED")
										text_log_add('char', text)
	#									manifest(text, character)
								
									#character.stats.tags.erase(k.value)
						elif k.code == 'assign_to_quest_and_make_unavalible':
							character.assign_to_quest_and_make_unavalible(k.quest, k.work_time)
						elif k.code == 'remove_character':
							ResourceScripts.game_party.remove_slave(character)
						elif k.code == 'add_profession':
							character.unlock_class(k.profession)
						elif k.code == 'add_trait':
							character.offer_trait(k.trait, k.get('mode', 'ask'))
						elif k.code == 'create_and_equip': #there should be static items only
							var item = CreateGearItem(k.item, k.parts)
							AddItemToInventory(item, false)
							character.equip(item)
						elif k.code == 'take_virginity':
							if k.partner == 'master':
								k.partner = ResourceScripts.game_party.get_master().id
							character.take_virginity(k.type, k.partner)
						elif k.code == 'add_partner':
							if k.partner == 'master':
								k.partner = ResourceScripts.game_party.get_master().id
							character.add_partner(k.partner)
						elif k.code == 'remove_combat_skill':
							character.unlearn_c_skill(k.skill)
						elif k.code == 'remove_social_skill':
							character.unlearn_skill(k.skill)
						elif k.code == 'remove_explore_skill':
							character.unlearn_e_skill(k.skill)
						else:
							character_stat_change(character, k)
			'start_event':
				if i.data is Dictionary:
					input_handler.interactive_message(i.data, 'direct', i.get('args', {}))
				else:
					input_handler.interactive_message(i.data, 'start_event', i.args)
			'spend_money_for_scene_character':
				ResourceScripts.game_res.update_money('-', input_handler.scene_characters[i.value].calculate_price(true))
#				money -= input_handler.scene_characters[i.value].calculate_price()
#				text_log_add('money',"Gold used: " + str(input_handler.scene_characters[i.value].calculate_price()))
			'bool_scene_characters':
				if i.type == 'all':
					for k in input_handler.scene_characters:
						k.set_stat(i.stat, i.value)
			'affect_scene_characters': #idk why it is the same as above and why it is used instead of above
				if i.type == 'all':
					for k in input_handler.scene_characters:
						k.set_stat(i.stat, i.value)
			'real_affect_scene_characters':
#				if i.type == 'all':
				for k in input_handler.scene_characters:
					k.affect_char(i, true)
			'affect_one_scene_character':
				#char_num is human-readable (begins with 1, not 0)
				if input_handler.scene_characters.size() >= i.char_num:
					input_handler.scene_characters[i.char_num - 1].affect_char(i, true)
			'change_type_scene_characters':
				if i.type == 'all':
					for k in input_handler.scene_characters:
						k.set_slave_category(i.value)
			'active_character_switch':
				input_handler.active_character = input_handler.scene_characters[i.value]
			'affect_active_character':
				input_handler.active_character.affect_char(i, true)
			'take_virginity':
				#the same loss the brothel's own act writes, for a client who bought it outright
				input_handler.active_character.take_virginity(i.value,
					i.partner if i.has('partner') else 'brothel_customer')
			'affect_master':
				ResourceScripts.game_party.get_master().affect_char(i, true)
			'make_loot':
				#in most cases "pool" array is redundant, as there is only one position,
				#but i'm keeping it "as is" so CqEditor couldn't hurt an event
				var loot_name = input_handler.weightedrandom(i.pool)
				#mind, that "chest" can be lockless, therefore just loot
				input_handler.scene_loot = ResourceScripts.world_gen.make_chest_loot(loot_name)
				#whatever the floor generator sealed into this subroom. Taken and cleared
				#here, so a chest left unopened cannot hand its ore to the next scene
				if !input_handler.scene_bonus_materials.empty():
					input_handler.AddOrIncrementDict(input_handler.scene_loot.materials, input_handler.scene_bonus_materials)
					input_handler.scene_bonus_materials = {}
			'open_loot':
				# input_handler.get_spec_node(input_handler.NODE_LOOTTABLE).open(input_handler.scene_loot, '[center]Acquired Items:[/center]')
					var loot_win = input_handler.get_spec_node(input_handler.ANIM_LOOT)
					if !gui_controller.windows_opened.has(loot_win):
						gui_controller.windows_opened.append(loot_win)
					loot_win.open(input_handler.scene_loot)
					loot_win.raise()
			'make_scene_character':
				for k in i.value:
					var newcharacter
					var number = 1
					if k.has("number"):
						number = round(rand_range(k.number[0], k.number[1]))
					while number > 0:
						match k.type:
							'raw':
								newcharacter = ResourceScripts.scriptdict.class_slave.new("common_scene_raw")
#								newcharacter.is_active = false
								newcharacter.generate_random_character_from_data(k.race, k.class, k.difficulty)
								newcharacter.set_slave_category(k.slave_type)
							'function':
								newcharacter = call(k.function, k.args)
						newcharacter.is_active = false
						input_handler.active_character = newcharacter
						input_handler.scene_characters.append(newcharacter)
						if i.has('add_to_captives') and i.add_to_captives:
							if !input_handler.active_location.has('captured_characters'):
								input_handler.active_location.captured_characters = []
							input_handler.active_location.captured_characters.push_back(newcharacter.id)
							newcharacter.is_active = true
							#the captives panel gates enslaving and quickselling on src == 'random_combat'.
							#a scene character handed over as a captive is in the same position as one
							#taken in a fight, so mark it likewise or the player can only recruit it freely.
							newcharacter.src = 'random_combat'
						number -= 1
			'update_guild':
				if gui_controller.exploration_city == null:
					gui_controller.exploration_city = input_handler.get_spec_node(input_handler.NODE_EXPLORATION_CITY, null, false, false)
				gui_controller.exploration_city.enter_guild(gui_controller.exploration_city.active_faction)
			'update_city':
				if gui_controller.exploration_city == null:
					gui_controller.exploration_city = input_handler.get_spec_node(input_handler.NODE_EXPLORATION_CITY, null, false, false)
				gui_controller.exploration_city.open_city()
			'update_party':
				if gui_controller.exploration != null:
					gui_controller.exploration.build_location_group()
				if gui_controller.exploration_dungeon != null:
					gui_controller.exploration_dungeon.build_location_group()
			'update_prts':
				for ch in ResourceScripts.game_party.characters.values():
					ch.update_prt()
			'rewrite_save': #obsolete
				pass
#				if (int(ResourceScripts.game_globals.date) % input_handler.globalsettings.autosave_frequency == 0) and int(ResourceScripts.game_globals.hour) == 1:
#					autosave(true)
			'background_noise':
				match i.value:
					'start':
						input_handler.PlayBackgroundSound(i.sound)
					'stop':
						input_handler.StopBackgroundSound()	
					'resume':
						input_handler.ResumeBackgroundSound()
			'update_location':
				if input_handler.exploration_node == null:
					input_handler.exploration_node = gui_controller.exploration
				input_handler.exploration_node.open_location(input_handler.active_location)
			'advance_location':
				pass
				gui_controller.exploration_dungeon.clear_subroom()#test
#				if input_handler.exploration_node == null:
#					input_handler.exploration_node = gui_controller.exploration
#				if input_handler.combat_explore:
#					input_handler.exploration_node.advance()
			'open_location': # {code = 'open_location', location = "SETTLEMENT_PLAINS1", area = "plains"}
#				gui_controller.exploration.show()
				if input_handler.exploration_node == null:
					input_handler.exploration_node = gui_controller.exploration
				var location
				for a in ResourceScripts.game_world.areas[i.area].locations.values():
					if a.code.matchn(i.location): # SETTLEMENT_PLAINS1
						location = a
				# trying to find capital
				if location == null:
					var area = null
					var data = i
					if data.has('area'):
						if ResourceScripts.game_world.areas.has(data.area): area = ResourceScripts.game_world.areas[data.area]
						else:
							print("error - no area %s" % data.area)
							continue
						if area.has('capital'):
							location = ResourceScripts.game_world.get_area_capital(area)
							area = area.code
#					location = {id = location, area = area}
					location = ResourceScripts.world_gen.get_location_from_code(location)
#					input_handler.active_location = location
#					input_handler.exploration_node.open_city(location.id)
					gui_controller.nav_panel.select_location(location.id)
				else:
					location = ResourceScripts.world_gen.get_location_from_code(location.id) #dont understand why it is reqired
#					input_handler.active_location = location
#					input_handler.exploration_node.open_location(location)
					gui_controller.nav_panel.select_location(location.id)
			'open_city': 
				if input_handler.exploration_node == null:
					input_handler.exploration_node = gui_controller.exploration
				input_handler.exploration_node.open_city(i.city)
			'create_character':
				if !ResourceScripts.game_globals.diff_solo:
					input_handler.get_spec_node(input_handler.NODE_CHARCREATE, ['slave', i.type])
			'progress_quest':
				var quest_exists = false
				for k in ResourceScripts.game_progress.active_quests:
					if k.code == i.value:
						quest_exists = true
						k.stage = i.stage
						text_log_add("quest", "Quest Updated: " + tr(scenedata.quests[k.code].stages[k.stage].name) + ". ")
						var args = {}
						args["label"] = "Quest Updated"
						args["info"] =  tr(scenedata.quests[k.code].stages[k.stage].name)
						args["sound"] = "class_aquired"
						input_handler.play_animation("quest", args)
				if quest_exists == false:
					ResourceScripts.game_progress.active_quests.append({code = i.value, stage = i.stage})
					text_log_add("quest", "Quest Received: " + tr(scenedata.quests[i.value].stages[i.stage].name) + ". ")
					var args = {}
					args["label"] = "Quest Received"
					args["info"] = tr(scenedata.quests[i.value].stages[i.stage].name)
					args["sound"] = "class_aquired"
					input_handler.play_animation("quest", args)
			'complete_quest':
				for k in ResourceScripts.game_progress.active_quests:
					if k.code == i.value:
						ResourceScripts.game_progress.active_quests.erase(k)
						text_log_add("quest","Quest Completed: " + tr(scenedata.quests[k.code].stages[k.stage].name) + ". ")
						
						var args = {}
						args["label"] = "Quest Completed"
						args["name"] =  tr(scenedata.quests[k.code].stages[k.stage].name)
						#args["sound"] = "class_aquired"
						input_handler.play_animation("quest_completed", args)
						break
				ResourceScripts.game_progress.completed_quests.append(i.value)
				Traitdata.refresh_story_names()
				input_handler.achievements.try_add_quest_achimnt(i.value)
			'complete_active_location':
				declare_location_cleared(input_handler.active_location.id)
#			'set_completed_quest_location':
#				var data = ResourceScripts.world_gen.get_faction_from_code(i.id)
#				data.completed = true
#				data.active = false
			'set_completed_active_location':
				#deliberately the visible screen rather than input_handler.active_location: scenes
				#firing this from elsewhere have always been no-ops and stay that way
				for screen in [gui_controller.exploration_dungeon, gui_controller.exploration]:
					if screen == null or !screen.visible or screen.active_location == null:
						continue
					screen.active_location.completed = true
					declare_location_cleared(screen.active_location.id)
			'remove_active_location':
				ResourceScripts.game_res.remove_tasks_for_location(input_handler.active_location.id, ['special'])
				declare_location_cleared(input_handler.active_location.id)
			'reputation':
				var data = ResourceScripts.world_gen.get_faction_from_code(i.name)
				var guild = ResourceScripts.game_world.areas[data.area].factions[data.code]
				var n1 = get_nquest_for_rep(guild.totalreputation)
				guild.reputation = input_handler.math(i.operant, guild.reputation, i.value)
				guild.totalreputation = input_handler.math(i.operant, guild.totalreputation, i.value) #guess there should be a + operant check before it
				var n = get_nquest_for_rep(guild.totalreputation) - n1
				if n > 0:
#					guild.questsetting.total += n
#					guild.questsetting.easy += n
					var args = {}
					args["label"] = guild.name
					args["info"] = "Reputation: +%d Total Quest" % n
					args["sound"] = "class_aquired"
					input_handler.play_animation("quest", args)
			'decision':
				if !ResourceScripts.game_progress.decisions.has(i.value):
					ResourceScripts.game_progress.decisions.append(i.value)
					#deferred, so a quest completed by the same effects gets its banner first
					ResourceScripts.game_world.call_deferred("announce_settlement_management")
			'remove_decision':
				if ResourceScripts.game_progress.decisions.has(i.value):
					ResourceScripts.game_progress.decisions.erase(i.value)
			'screen_black_transition':
				ResourceScripts.core_animations.BlackScreenTransition(i.value)
			'screen_shake':
				if i.has('delay'):
					yield(get_tree().create_timer(i.delay),'timeout')
				ResourceScripts.core_animations.ShakeAnimation(gui_controller.current_screen, i.length, i.strength)
				ResourceScripts.core_animations.ShakeAnimation(gui_controller.dialogue, i.length, i.strength)
			'start_combat':
				current_enemy_group = i.value
				input_handler.get_spec_node(input_handler.NODE_COMBATPOSITIONS)
			'start_quest_combat':
				StartQuestCombat(i.value)
			'make_quest_location':
				ResourceScripts.world_gen.make_quest_location(i.value)
			'remove_quest_location':
				#the story tasks standing on the place go at once, the gathering it still offers
				#lives until the location itself is removed
				ResourceScripts.game_res.remove_tasks_for_location(i.value, ['special'])
				declare_location_cleared(i.value)
			'return_characters_from_location':
				return_characters_from_location(i.value)
			'set_music':
				input_handler.SetMusic(i.value)
			'play_sound':
				input_handler.PlaySound(i.value)
			'lose_game':
				input_handler.PlaySound('transition_sound')
				gameover_process = true
				ResourceScripts.core_animations.GameOverScreen()
				yield(get_tree().create_timer(7.5), "timeout")
				#a load started during the wait cleared the flag - leaving now would wipe the loaded game
				if gameover_process:
					return_to_main_menu()
			'complete_active_location_quests':
				if input_handler.active_location.has('questid'):
					var quest = ResourceScripts.game_world.get_quest_by_id(input_handler.active_location.questid)
					if quest != null:#can be forfited
						for req in quest.requirements:
							if req.code in ['complete_location','complete_dungeon'] && req.area == input_handler.active_area.code && req.location == input_handler.active_location.id:
								req.completed = true
			'affect_active_party':
				for k in input_handler.get_active_party():
					k.affect_char(i, true)
			'affect_unique_character':
				var k = ResourceScripts.game_party.get_unique_slave(i.name.to_lower())
				if k != null:
					k.affect_char(i, true)
			'progress_active_location':
				gui_controller.exploration.skip_to_boss()
			'dialogue_counter':
				ResourceScripts.game_progress.operate_counter(i.name, i.op)
			'unlock_class':
				if !ResourceScripts.game_progress.unlocked_classes.has(i.name):
					ResourceScripts.game_progress.unlocked_classes.append(i.name)
#					input_handler.play_unlock_class_anim(i.name)
					input_handler.play_animation('class_unlocked', {new_class = i.name})
			'reset_day_count':
				ResourceScripts.game_progress.reset_day_count(i.quest)
			#to_loc and from_loc are location-defining data dicts
			#in formats:
			#{area = area_id} - means area capital
			#{location = location_id}
			#{code = location_code} - means first id-wise existing location with given code
			'teleport_active_character':
				input_handler.active_character.teleport(i.to_loc)
				gui_controller.nav_panel.build_accessible_locations()
			'teleport_active_location':
				var location
				for a in ResourceScripts.game_world.areas[i.to_loc.area].locations.values():
					if a.code == i.to_loc.location.to_upper() || a.code == i.to_loc.location: # SETTLEMENT_PLAINS1
						location = a
				# trying to find capital
				if location == null:
					var area = null
					var data = i.to_loc
					if data.has('area'):
						if ResourceScripts.game_world.areas.has(data.area): area = ResourceScripts.game_world.areas[data.area]
						else:
							print("error - no area %s" % data.area)
							continue
						if area.has('capital'):
							location = ResourceScripts.game_world.get_area_capital(area)
							area = area.code
					location = {location = location, area = area}
				
				for pos in input_handler.active_location.group:
					var ch_id = input_handler.active_location.group[pos]
					if ch_id != null:
						characters_pool.get_char_by_id(ch_id).teleport(location)
				gui_controller.nav_panel.build_accessible_locations()
				#(i.to_loc.location)
			'teleport_active_location_all':
				var location
				for a in ResourceScripts.game_world.areas[i.to_loc.area].locations.values():
					if a.code == i.to_loc.location.to_upper() || a.code == i.to_loc.location: # SETTLEMENT_PLAINS1
						location = a
				# trying to find capital
				if location == null:
					var area = null
					var data = i.to_loc
					if data.has('area'):
						if ResourceScripts.game_world.areas.has(data.area): area = ResourceScripts.game_world.areas[data.area]
						else:
							print("error - no area %s" % data.area)
							continue
						if area.has('capital'):
							location = ResourceScripts.game_world.get_area_capital(area)
							area = area.code
					location = {location = location, area = area}
				
				for ch_id in ResourceScripts.game_party.character_order:
					var person = characters_pool.get_char_by_id(ch_id)
					if person.check_location(input_handler.active_location.id, true):
						person.teleport(location)
				gui_controller.nav_panel.build_accessible_locations()
			'teleport_location':
				var locdata = ResourceScripts.game_world.find_location_by_data(i.from_loc)
				#the lookup answers null when it finds nothing, so the guard crashed instead of printing
				if locdata == null or locdata.location == null:
					print("teleportation from %s failed" % str(i.from_loc))
				else:
					locdata = ResourceScripts.world_gen.get_location_from_code(locdata.location)
					for pos in locdata.group:
						var ch_id = locdata.group[pos]
						if ch_id != null:
							characters_pool.get_char_by_id(ch_id).teleport(i.to_loc)
					gui_controller.nav_panel.build_accessible_locations()
			'return_to_mansion':
				gui_controller.nav_panel.return_to_mansion()
			'update_mansion':
				if gui_controller.current_screen == gui_controller.mansion:
					gui_controller.nav_panel.build_accessible_locations()
					gui_controller.nav_panel.update_buttons()
					gui_controller.mansion.SlaveListModule.rebuild()
			# example:
			# location = "SETTLEMENT_PLAINS1"
			# area = "plains"
			# param = "type"
			# value = "locked"
			'set_location_param':
				var param = i.param
				var value = i.value
				var loc
				for a in ResourceScripts.game_world.areas[i.area].locations.values():
					if a.code.matchn(i.location):
						a[param] = value
						loc = a
						break
					elif ResourceScripts.world_gen.get_location_from_code(a.code) == i.location.to_upper() || a.code == i.location:
						a[param] = value
						loc = a
						break
				if param == 'captured' && value == true && loc != null:
					return_characters_from_location(loc.id)
			'yes_or_no_panel':
				yes = i.yes
				no = i.no
				input_handler.get_spec_node(input_handler.NODE_YESORNOPANEL, [self, "yes_message", "no_message", i.text])
			'close_guild_window':
				gui_controller.nav_panel.select_location("aliron")
			'add_item':
				var item = Items.itemlist[i.item]
				var counter = i.number
				if item.type == 'usable':
					while counter > 0:
						AddItemToInventory(CreateUsableItem(item.code))
						counter -= 1
				elif item.type == 'gear':
					while counter > 0:
						counter -= 1
						if i.has('quality'):
							AddItemToInventory(CreateGearItem(item.code, {}, null, i.quality)) #no parts, so no enchants
						else:
							AddItemToInventory(CreateGearItem(item.code, {})) #no parts, so no enchants
			'remove_item':
				ResourceScripts.game_res.remove_item(i.name, i.number)
			'unlock_asset':
				input_handler.update_progress_data(i.dir, i.key)
			'set_spouse':
				ResourceScripts.game_progress.spouse = input_handler.active_character.id
#				input_handler.active_character.unlock_class('spouse')
			'complete_wedding':
				ResourceScripts.game_progress.marriage_completed = true
				ResourceScripts.game_party.get_spouse().unlock_class('spouse')
				ResourceScripts.game_party.get_spouse().set_slave_category('spouse')
				ResourceScripts.game_party.get_spouse().set_stat('surname', ResourceScripts.game_party.get_master().get_stat('surname'))
				# The mansion is hidden during the ceremony. Refresh the status and training action on return.
				if is_instance_valid(input_handler.slave_list_node):
					input_handler.queue_slave_list_rebuild()
				input_handler.achievements.try_add_wed_achimnt(ResourceScripts.game_party.get_spouse().get_stat('unique'))
			'after_wedding_event':
				after_wedding_event(ResourceScripts.game_party.get_spouse().get_stat('unique'))
			'hide_dialogue':
				gui_controller.dialogue.hide_dialogue()
			'plan_mansion_event':
				if scenedata.scenedict.has(i.value):
					if !ResourceScripts.game_progress.planned_mansion_events.has(i.value):
						ResourceScripts.game_progress.planned_mansion_events.append(i.value)
			'plan_loc_event':
				if scenedata.scenedict.has(i.event):
					ResourceScripts.game_progress.plan_loc_event(i.loc, i.event)
			'add_special_task_for_location':
				#the story wants the place again, so it stops waiting to be removed
				ResourceScripts.game_world.revive_location(
					ResourceScripts.world_gen.get_location_from_code(i.location))
				ResourceScripts.game_res.add_special_job(i)
			'remove_special_task_for_location':
				for task_id in ResourceScripts.game_res.active_tasks.special.duplicate():
					var task = ResourceScripts.game_res.tasks_progresses[task_id]
					if task.location != i.location:
						continue
					if i.has('event'):
						var found_event = false
						for dir in task.args:
							if dir.code == 'start_event' and dir.data == i.event:
								found_event = true
								break
						if !found_event:
							continue
					ResourceScripts.game_res.clean_task(task_id)
				emit_signal("task_removed")
			'add_hireling_to_location':
				roll_hirelings(i.location)
			'finish_worktask':
				ResourceScripts.game_progress.work_quests_finished.push_back(i.value)
			'pay_loan':
				ResourceScripts.game_res.update_money('-', get_loan_sum(i.stage - 1))
			'election_finish':
				if ResourceScripts.game_globals.diff_stop_loan:
					common_effects([{code = 'complete_quest', value = 'main_quest_loan'}, {code = 'remove_timed_events', value = ['loan_event1','loan_event2','loan_event3','loan_event4']}]) #stub, do not want recursion here
			'plan_loan_event':
				var newevent = {reqs = [], code = 'loan_event' + str(i.stage)}
				var newreq = [{type = 'date', operant = 'eq', value = variables.base_loan_dates[i.stage - 1]}, {type = 'hour', operant = 'eq', value = 1}]
				newevent.reqs += newreq
				ResourceScripts.game_progress.stored_events.timed_events.append(newevent)
			'add_master_points':
				ResourceScripts.game_progress.master_points += i.value
				input_handler.play_animation("master_points", {master_points = i.value})
			'pay_stamina':
				if gui_controller.exploration_dungeon != null:
					var res
					if i.has('modified'):
						res = gui_controller.exploration_dungeon.pay_stamina(i.value, i.modified) 
					else:
						res = gui_controller.exploration_dungeon.pay_stamina(i.value)
					text_log_add("dungeon", "%s stamina spent in %s" %
						[res, tr(gui_controller.exploration_dungeon.active_location.name)])
			'add_stamina':
				if gui_controller.exploration_dungeon != null:
					gui_controller.exploration_dungeon.add_stamina(i.value)
					manifest_and_log("dungeon", "%s stamina replenished in %s" %
						[i.value, tr(gui_controller.exploration_dungeon.active_location.name)])
					
			'clear_subroom':
				if gui_controller.exploration_dungeon != null:
					if i.has('optional'):
						gui_controller.exploration_dungeon.clear_subroom(i.optional)
					else:
						gui_controller.exploration_dungeon.clear_subroom()
			'unlock_subroom':
				if gui_controller.exploration_dungeon != null:
					gui_controller.exploration_dungeon.unlock_subroom()
			'leave_subroom':
				if gui_controller.exploration_dungeon != null:
					gui_controller.exploration_dungeon.leave_subroom()
			'unlock_combat':
				if gui_controller.exploration_dungeon != null:
					gui_controller.exploration_dungeon.unlock_combat()
			'deny_combat':
				if gui_controller.exploration_dungeon != null:
					gui_controller.exploration_dungeon.deny_combat()
			'add_subroom_res':
				if gui_controller.exploration_dungeon != null:
					gui_controller.exploration_dungeon.add_subroom_res()
			'reveal_active_dungeon':
				if gui_controller.exploration_dungeon != null:
					var loc = gui_controller.exploration_dungeon.active_location
					for dng in loc.dungeon:
						var ddata = ResourceScripts.game_world.dungeons[dng]
						for room in ddata.rooms:
							var rdata = ResourceScripts.game_world.rooms[room]
							if rdata.status != 'cleared':
								rdata.status = 'scouted'
					gui_controller.exploration_dungeon.update_map()
			'alter_combat':
				if gui_controller.exploration_dungeon != null:
					var room = gui_controller.exploration_dungeon.selected_room
					var rdata = ResourceScripts.game_world.rooms[room]
					if i.victory == true:
						rdata.instawin = true
					if i.has("reduce_hp"):
						rdata.hpmod = 1.0 - i.reduce_hp
					if i.has('xp_mod'):
						rdata.xp_mod = i.xp_mod
			'unlock_upgrade':
				ResourceScripts.game_res.unlock_upgrade(i.upgrade, i.level)
			#A room the estate is given: the room code goes in 'name', the same field every
			#other effect that names a thing uses.
			'grant_room':
				ResourceScripts.game_res.grant_room(i.name)
			'change_relationship':
				if input_handler.scene_characters.size() == 2:
					ResourceScripts.game_party.change_relationship_status(input_handler.scene_characters[0].id, input_handler.scene_characters[1].id, i.value, true)
				else:
					print("wrong change relationship setup")
			'change_relationship_precise':
				if input_handler.scene_characters.size() == 2:
					var char1 = input_handler.scene_characters[0]
					var char2 = input_handler.scene_characters[1]
					ResourceScripts.game_party.add_relationship_value(char1.id, char2.id, i.value)
					text_log_add("char",
						"Relationships of %s and %s changed by %s" % [
							char1.get_short_name(), char2.get_short_name(), i.value])
				else:
					print("wrong change relationship setup")
			'open_arena':
				input_handler.get_spec_node(input_handler.NODE_ARENA)
			'faith_conversion':
				ResourceScripts.custom_effects.faith_conversion_open(i.value)
			'try_breakdown_scene_characters':
				for chara in input_handler.scene_characters:
					chara.try_breakdown(i.value)
			'check_masters_story_fame':
				ResourceScripts.game_party.check_masters_story_fame()
			'set_faction_factor':
				ResourceScripts.slave_quests.set_faction_factor(i.faction, i.value)
			'achievement':
				input_handler.achievements.try_add_achimnt(i.value)
			_:
				push_error("Unknown common_effects code: %s in effect %s" % [str(i.code), str(i)])

func after_wedding_event(character):
	if character == null:
		print_debug("unique wedding event failed")
		return
	var event_name = character+"_wedding_1"
	input_handler.interactive_message(event_name, '', {})


func yes_message():
	input_handler.interactive_message(yes, '', {})

func no_message():
	input_handler.interactive_message(no, '', {})

func get_nquest_for_rep(value):
	if value >= variables.reputation_tresholds.back() :
		return variables.reputation_tresholds.size()
	var n = 0
	while value >= variables.reputation_tresholds[n]:
		n += 1
	return n

func checkreqs(array):
	var check = true
	for i in array:
		if i.has('orflag'):
			check = check or valuecheck(i)
		else:
			check = check and valuecheck(i)
	return check


# Seasonal events use [day, month] with January recorded as month 13.
func real_date_in_range(period, date):
	var month = 13 if date.month == 1 else date.month
	var today = date.day + month * 30
	return today >= period.start[0] + period.start[1] * 30 and today <= period.end[0] + period.end[1] * 30


func valuecheck(dict):
	if !dict.has('type'):
		if dict.empty():
			return true
		else:
			print("Error checking reqs for: " + str(dict))
			return true
	match dict['type']:
		"no_check":
			return true
		'false':
			return false
		'censor_mode':
			return CENSORMODE == dict.check
		"has_money":
			if dict.has('check'):
				return ResourceScripts.game_res.if_has_money(dict['value']) == dict.check
			return ResourceScripts.game_res.if_has_money(dict['value'])
		"has_loan_money":
			return ResourceScripts.game_res.if_has_money(get_loan_sum(dict.stage - 1))
		"unique_available":
			return ResourceScripts.game_party.if_unique_available(dict['name']) == dict.check
		"has_material":
			return ResourceScripts.game_res.if_has_material(dict['material'], dict.operant, dict['value'])
		"date":
			if variables.no_event_wait_time: return true
			return input_handler.operate(dict.operant, ResourceScripts.game_globals.date, dict.value)
		'hour':
			if variables.no_event_wait_time: return true
			return input_handler.operate(dict.operant, ResourceScripts.game_globals.hour, dict.value)
		"gamestart":
			return ResourceScripts.game_globals.newgame
		"has_upgrade":
			return ResourceScripts.game_res.if_has_upgrade(dict.name, dict.value)
		#a room on the plan improved to at least this level - what widens what the estate's
		#outdoor buildings bring up, see the prod_task_* tables in loot_data.gd
		"has_room_upgrade":
			return ResourceScripts.game_res.room_upgrade_level(dict.name, dict.code) >= int(dict.value)
		#a craft room good enough for this recipe - built, and with tools enough. This replaced
		#the global 'forge'/'tailor'/'alchemy' upgrades, which were the same three steps bought
		#from a menu instead of stood up on the plan.
		#the estate has a room of this kind at all
		"has_mansion_room":
			return ResourceScripts.game_res.count_rooms(dict.name) >= int(dict.get('value', 1))
		#the master has a bath of his own - the Private Bath on his room, which is what the retired
		#'resting' upgrade and then the bathhouse became; see game_res.has_bath()
		"has_bath":
			return ResourceScripts.game_res.has_bath() == bool(dict.get('check', true))
		"has_craft_room":
			return ResourceScripts.game_res.craft_room_level(dict.name) >= int(dict.value)
		"area_progress":
			return ResourceScripts.game_progress.if_has_area_progress(dict.value, dict.operant, dict.area)
		"decision":
			#print(dict.value, ResourceScripts.game_progress.decisions.has(dict.value) == dict.check)
			return ResourceScripts.game_progress.decisions.has(dict.value) == dict.check
		"has_multiple_decisions":
			var counter = 0
			for i in dict.decisions:
				if ResourceScripts.game_progress.decisions.has(i):
					counter += 1
			return input_handler.operate(dict.operant, counter, dict.value)
		"quest_completed":
			return ResourceScripts.game_progress.completed_quests.has(dict.name) == dict.check
		"has_items":
			return ResourceScripts.game_res.if_has_items(dict.name, dict.operant, dict.value)
		"has_free_items":
			return ResourceScripts.game_res.if_has_items(dict.name, dict.operant, dict.value, true)
		'disabled':
			return false
		'has_spouse':
			var spid = ResourceScripts.game_progress.spouse
			if spid == null: return !dict.check
			var spouse_char = characters_pool.get_char_by_id(spid)
			if spouse_char == null: return !dict.check
			if !spouse_char.is_active: return !dict.check
			return dict.check
		'master_check':
			var master_char = ResourceScripts.game_party.get_master()
			if master_char == null:
				return false
			return master_char.checkreqs(dict.value)
		'spouse_check':
			var spid = ResourceScripts.game_progress.spouse
			if spid == null: 
				if dict.has('on_null') and dict.on_null:
					return true
				return false
			var spouse_char = characters_pool.get_char_by_id(spid)
			if spouse_char == null: return false
			return spouse_char.checkreqs(dict.value)
		'spouse_has_event':
			if ResourceScripts.game_progress.spouse == null: return false
			var spouse_char = ResourceScripts.game_party.get_spouse()
			if spouse_char == null or !spouse_char.is_unique(): return false
			var event_name = spouse_char.get_stat('unique')+"_wedding_1"
			return scenedata.scenedict.has(event_name)
		'active_character_checks':
			var character = input_handler.active_character
			if character == null:return false
			return character.checkreqs(dict.value)
		'scene_character_checks':
			#char_num picks the character as affect_one_scene_character does; the first by default
			var index = dict.get('char_num', 1) - 1
			if index < 0 or index >= input_handler.scene_characters.size(): return false
			var character = input_handler.scene_characters[index]
			if character == null: return false
			return character.checkreqs(dict.value)
		'unique_character_checks':
			var character = ResourceScripts.game_party.get_unique_slave(dict.name)
			if character == null:return false
			return character.checkreqs(dict.value)
		'master_is_beast':
			return ResourceScripts.game_party.if_master_is_beast(dict.check)
		'unique_character_exists':
			return (ResourceScripts.game_party.get_unique_slave(dict.name) != null) == dict.check
		'unique_character_at_location':
			#one is_at_location answer for both checks; it passes everywhere when remote interaction is allowed
			var character = ResourceScripts.game_party.get_unique_slave(dict.name)
			var here = character != null and character.checkreqs([{code = 'is_at_location', value = dict.location, check = true}])
			return here == dict.check
		'unique_character_at_mansion':
			var character = ResourceScripts.game_party.get_unique_slave(dict.name)
			if character == null:return false
			return character.checkreqs([{code = 'is_free', check = dict.check}])
		'has_money_for_scene_slave':
			return ResourceScripts.game_res.money >= input_handler.scene_characters[dict.value].calculate_price(true)
		'random':
			return rng.randf()*100 <= dict.value
		'dialogue_seen':
			return ResourceScripts.game_progress.seen_dialogues.has(dict.value) == dict.check
		'dialogue_selected':
			return ResourceScripts.game_progress.selected_dialogues.has(dict.value) == dict.check
		'event_seen':
			return ResourceScripts.game_progress.seen_events.has(dict.value) == dict.check
		
		"real_date_range":
			var period = scenedata.season_events_range[dict.season] if dict.has('season') else dict
			return real_date_in_range(period, OS.get_date())
		
		
		'active_quest_stage':
			if ResourceScripts.game_progress.get_active_quest(dict.value) == null || dict.has('stage') == false:
				if dict.has('state') && dict.state == false:
					return true
				else:
					return false
			if dict.has('state') && dict.state == false:
				return ResourceScripts.game_progress.get_active_quest(dict.value).stage != dict.stage
			else:
				return ResourceScripts.game_progress.get_active_quest(dict.value).stage == dict.stage
		'any_quest_stage':
			if ResourceScripts.game_progress.get_active_quest(dict.value) == null || dict.has('stages') == false:
				return false
			for i in dict.stages:
				if ResourceScripts.game_progress.get_active_quest(dict.value).stage == i:
					return true
			return false
		'has_active_quest':
			var has = false
			for i in ResourceScripts.game_progress.active_quests:
				if i.code == dict.name:
					has = true
					break
			return has == dict.check
		'faction_reputation':
			var data = ResourceScripts.world_gen.get_faction_from_code(dict.code)
			var guild = ResourceScripts.game_world.areas[data.area].factions[data.code]
			return input_handler.operate(dict.operant, guild.totalreputation, dict.value)
		'group_size':#not sure about this implementation instead of area - party approach
			var counter = 0
			for i in ResourceScripts.game_party.characters.values():
				if i.check_location(input_handler.active_location.id):
					counter += 1
			return input_handler.operate(dict.operant, counter, dict.value)
		'location_exists':
			return !ResourceScripts.game_world.find_location_by_data({code = dict.location}) == null
		'location_has_specific_slaves':
			var counter = 0
			var location = input_handler.active_location.id if !dict.has("location") else ResourceScripts.game_world.find_location_by_data({code = dict.location}).location
			var completed = dict.get("completed", false)
			for i in ResourceScripts.game_party.characters.values():
				if i.check_location(location, completed):
					if i.checkreqs(dict.reqs) == true && !i.has_profession('master'):
						counter += 1
			if dict.has("check"):
				return dict.check == (counter > 0)
			return counter > 0
		'class_unlocked':
			return ResourceScripts.game_progress.if_class_unlocked(dict.class, dict.check, dict.operant)
		'timed_option':
			return ResourceScripts.game_progress.if_time_passed(dict.value, dict.quest)
		'current_guild':
			return ((dict.value == input_handler.active_faction.code) == dict.check)
		'has_faction_upgrade':
			return dict.check == input_handler.active_faction.upgrades.has(dict.value)
		'local_counter':
			var tval = dict.value
			if dict.has("add_stat"):
				var master_char = ResourceScripts.game_party.get_master()
				if master_char != null:
					tval -= master_char.get_stat(dict.add_stat)
			if dict.has("sub_stat"):
				var master_char = ResourceScripts.game_party.get_master()
				if master_char != null:
					tval += master_char.get_stat(dict.sub_stat)
			return ResourceScripts.game_progress.counter_cond(dict.name, dict.operant, tval) == dict.check
		'master_factor_check':
			var master_char = ResourceScripts.game_party.get_master()
			if master_char == null:
				return false
			else:
				var r = rng.randi_range(dict.from, dict.to)
				var stat = dict.value * master_char.get_stat(dict.factor)
				var result = r > stat
				return result == dict.check
		'sex_filter': # return true if master.sex == scene_sex
			# dict.scene_sex - masters gender in the next scene. If scene shows us as a male then scene_sex = male
			if !input_handler.globalsettings.sex_filter:
				return false
			var master_char = ResourceScripts.game_party.get_master()
			if master_char == null:
				return false
			var master_sex = master_char.get_stat('sex')
			return master_sex == dict.scene_sex
		'has_stamina':
			if gui_controller.exploration_dungeon == null:
				return false
			if dict.has('modified'):
				return gui_controller.exploration_dungeon.get_current_stamina(dict.modified) >= dict.value
			else:
				return gui_controller.exploration_dungeon.get_current_stamina() >= dict.value
		'location_party_check':
			if gui_controller.exploration_dungeon == null:
				return false
			return gui_controller.exploration_dungeon.party_check(dict.value)
		'location_chars_check':
			if gui_controller.exploration_dungeon == null:
				return false
			return gui_controller.exploration_dungeon.location_chars_check(dict.value)
		'update_prts':
			for ch in ResourceScripts.game_party.characters:
				ch.update_prt()
		'captured_number':
			return input_handler.operate(dict.operant,input_handler.active_location.captured_characters.size(), dict.value)
		'difficulty':
			return ResourceScripts.game_globals.get(dict.value) == dict.check
		'capital_closed':
			return is_capital_closed(dict.name) == dict.check
		'global_settings':
			return input_handler.operate(dict.operant, input_handler.globalsettings[dict.param], dict.value)
		'or_list':#currently not in use but added for consistency
			var or_check = false
			for j in dict.or_list:
				or_check = or_check or valuecheck(j)
			return or_check
		'has_item_with_tag':
			return ResourceScripts.game_res.if_has_item_with_tag(dict.value)
		_:
			push_error("Unknown requirement type: %s in req %s" % [str(dict.type), str(dict)])
			return false


func apply_starting_preset():
	common_effects([{code = 'add_timed_event', value = 'aliron_exotic_trader', args = [{type = 'fixed_date', date = 7, hour = 1}]}])
	if ResourceScripts.game_globals.skip_prologue:
		var preset = starting_presets.advanced_preset
		ResourceScripts.game_res.money = preset.gold
		for res in preset.materials:
			ResourceScripts.game_res.materials[res] = preset.materials[res]
		
		ResourceScripts.game_progress.decisions = preset.decisions.duplicate()
		ResourceScripts.game_progress.master_points = preset.master_points
		ResourceScripts.game_progress.active_quests = preset.active_quests.duplicate()
		ResourceScripts.game_progress.completed_quests = preset.completed_quests.duplicate()
		if preset.has('seen_dialogues'):
			ResourceScripts.game_progress.seen_dialogues = preset.seen_dialogues.duplicate()
		if preset.has("unlocked_classes"):
			ResourceScripts.game_progress.unlocked_classes = preset.unlocked_classes.duplicate()
		
		if preset.has("total_reputation"):
			for i in ['fighters','workers','servants','mages']:
				common_effects([{code = 'reputation', name = i, operant = '+', value = preset.total_reputation}])
		if preset.completed_quests.has("aliron_church_quest"):
			ResourceScripts.game_progress.unlocked_classes.append('acolyte')
		for i in preset.items:
			if Items.itemlist[i].type == 'usable':
				AddItemToInventory(CreateUsableItem(i, preset.items[i]))
			elif Items.itemlist[i].type == 'gear':
				for j in range(preset.items[i]):
					AddItemToInventory(CreateGearItem(i, {}))
		for i in preset.upgrades:
			ResourceScripts.game_res.upgrades[i] = preset.upgrades[i]
		common_effects([{code = 'add_timed_event', value = "ginny_visit", args = [{type = 'add_to_date', date = [1,1], hour = 1}]}])
		input_handler.interactive_message('servants_election_finish6')
	else:
		var preset = starting_presets.preset_data[ResourceScripts.game_globals.diff_money]
		ResourceScripts.game_res.money = preset.gold
		preset = starting_presets.preset_data[ResourceScripts.game_globals.diff_materials]
		for res in preset.materials:
			ResourceScripts.game_res.materials[res] = preset.materials[res]
		
		input_handler.interactive_message('intro', '', {})
		common_effects([{code = 'add_timed_event', value = "ginny_visit", args = [{type = 'add_to_date', date = [5,10], hour = 1}]}])



func equip_char(ch, type, args, quality = 'poor'):
	var newgear = CreateGearItemQuality(type, args, quality) #should add no enchantments/curses
	AddItemToInventory(newgear, false)
	ch.equip(newgear)


func get_loan_sum(n):
	var res = variables.base_loan_sum[n]
	if ResourceScripts.game_globals.diff_small_loan:
		res *= 0.25
	
	return res


func compare_dicts(d1, d2):
	if !d1.has_all(d2.keys()):
		return false 
	if !d2.has_all(d1.keys()):
		return false 
	for key in d1:
		if d1[key] != d2[key]:
			return false
	return true

func check_shop_record(item, code, dict):
	if !(dict is Dictionary):
		return false
	var t_parts = dict.duplicate()
	t_parts.erase('quality')
#	purchase_item.itembase == i && str(purchase_item.parts) == str(active_shop[i]):
	if item.itembase != code:
		return false
	if !compare_dicts(t_parts, item.parts):
		return false
	if dict.has('quality') and dict.quality != item.quality:
		return false
	return true

#Splits one line of a localization file into the part the parser sees as code (everything before
#an unquoted '#') and reports whether the line leaves a """ string open. update_localization_file
#needs this to tell a line that OPENS a multi-line value from one that ENDS an entry: they both
#end in """, and inserting after an opening line cuts the value in half.
func scan_localization_line(line: String, in_multiline: bool) -> Dictionary:
	var i = 0
	var quote = ""
	while i < line.length():
		var c = line[i]
		if in_multiline:
			if c == "\\": #escapes are processed inside """ strings too, so \" is not a delimiter
				i += 2
				continue
			if line.substr(i, 3) == '"""':
				in_multiline = false
				i += 3
				continue
			i += 1
			continue
		if quote == "":
			if line.substr(i, 3) == '"""':
				in_multiline = true
				i += 3
				continue
			if c == '"' or c == "'":
				quote = c
				i += 1
				continue
			if c == "#": #a comment - the rest of the line is not code, quotes in it do not count
				break
			i += 1
		else:
			if c == "\\":
				i += 2
				continue
			if c == quote:
				quote = ""
			i += 1
	if i > line.length():
		i = line.length()
	return {code = line.substr(0, i), in_multiline = in_multiline}

#MIND! This func writes file to "res://", so it wouldn't (and shouldn't) work in exported version
func update_localization_file(update_loc: String, primary_loc = "en"):
	var TranslationData = {}
	for i in input_handler.scanfolder(variables.LocalizationFolder):
		var loc_code = i.replace(variables.LocalizationFolder, '')
		TranslationData[loc_code] = {data = [i + "/main.gd"], info = i + "/info.gd"}
		for j in input_handler.dir_contents(i):
			if j.ends_with("main.gd") or j.ends_with("info.gd"):
				continue
			TranslationData[loc_code].data.push_back(j)
	if !TranslationData.has(primary_loc):
		return
	if !TranslationData.has(update_loc):
		return
	
	for path in TranslationData[primary_loc].data:
		var target_path = path.replace("/%s/" % primary_loc, "/%s/" % update_loc)
		var temp_path = target_path + '_'
		
		var primary_dict = load(path).new().TranslationDict
		var update_dict = {}
		var target_file = File.new()
		if target_file.file_exists(target_path) and target_file.open(target_path, File.READ) == OK:
			var has_content = target_file.get_len() > 0
			target_file.close()
			if has_content: #load() of an empty .gd fails, so only load non-empty files
				update_dict = load(target_path).new().TranslationDict
		if update_dict.empty():
			# no target file or it has no translations yet: take the whole primary file as-is
			var dir = Directory.new()
			dir.copy(path, target_path)
			continue
	
		# if size of dicts isn't equal then compare
		if primary_dict.size() != update_dict.size():
			# Dictionary.keys() allocates a fresh array. Rebuilding it for every
			# entry made startup quadratic for large translations, blocking even
			# standalone scenes before their _ready() could run.
			var primary_keys = primary_dict.keys()
			var missing_keys = {} # a pair of previous key and arrays of missing keys after it. Needed to save order
			var previous_pos = 1
			var consecutive_key = false
			for i in primary_keys.size():
				var primary_key = primary_keys[i]
				if not update_dict.has(primary_key) and i > 0:
					if consecutive_key:
						previous_pos += 1
						missing_keys[primary_keys[i-previous_pos]].append({"key": primary_key, "text": primary_dict[primary_key]})
					else:
						missing_keys[primary_keys[i-previous_pos]] = [{"key": primary_key, "text": primary_dict[primary_key]}]
					consecutive_key = true
				else:
					previous_pos = 1
					consecutive_key = false
			if missing_keys.size() == 0:
				continue

			# open localization file to add keys into it
			var loc_file = File.new()
			var open_result = loc_file.open(target_path, File.READ)
			if open_result != OK:
				continue
			
			# look for keys in text lines (full word that's followed by = symbol)
			var regex = RegEx.new()
			regex.compile("([A-Z_0-9]+(?=\\s*=))")
			
			# create new temporary file named main2.gd
			var tmp_file = File.new()
			var tmp_open_result = tmp_file.open(temp_path, File.WRITE)
			if tmp_open_result != OK:
				loc_file.close()
				continue
			
			# iterate through main.gd file
			var key = ""
			var inserted_anchors = {}
			var in_multiline = false #inside a """ value that spans several lines
			while loc_file.get_position() < loc_file.get_len():
				var line = loc_file.get_line()
				var was_in_multiline = in_multiline
				var scanned = scan_localization_line(line, in_multiline)
				in_multiline = scanned.in_multiline

				# a line in the middle of a multi-line value is plain text, copy it untouched
				if was_in_multiline and in_multiline:
					tmp_file.store_line(line)
					continue
				var code = scanned.code
				if !was_in_multiline:
					# a key can only be declared on a line that starts outside a string.
					# search the code part so a word in a trailing comment is never taken for a key
					var regex_result = regex.search(code)
					if regex_result:
						key = regex_result.get_string()
					# the line only opens the value - its entry ends on the closing line below
					if in_multiline:
						tmp_file.store_line(line)
						continue

				# here `line` holds the last line of a complete entry: comments, blank lines and the
				# closing brace all reduce to code that ends in neither a quote nor a comma
				if missing_keys.has(key) and !inserted_anchors.has(key):
					var check_line = code.strip_edges()
					# last entry of a file may have no trailing comma, add it or nothing gets inserted after it
					if check_line.ends_with('"') or check_line.ends_with("'"):
						line = code + "," + line.substr(code.length())
						check_line += ","
					if check_line.ends_with(","):
						tmp_file.store_line(line)
						inserted_anchors[key] = true
						for i in missing_keys[key].size():
							var insert_line = "	%s = \"\"\"%s\"\"\", # MISSING TRANSLATION"
							tmp_file.store_line(insert_line % [missing_keys[key][i].key, missing_keys[key][i].text])
						continue
				tmp_file.store_line(line)
			tmp_file.close()
			loc_file.close()
			
			# remove old localization and rename our temporary main2.gd into main.gd
			var dir = Directory.new()
			var remove_result = dir.remove(target_path)
			if remove_result != OK:
				continue
			var rename_result = dir.rename(temp_path, target_path)
			if rename_result != OK:
				continue


func get_sex_action(code):
	assert(sex_actions_dict.has(code), "no such sex_action! (%s)" % code)
	return sex_actions_dict[code]

#probably should be moved somewhere
func is_capital_closed(capital):
	if capital == "elf_capital":
		if ResourceScripts.game_progress.completed_quests.has("princess_search"):
			return false
		for k in ResourceScripts.game_progress.active_quests:
			if k.code == "princess_search" and (k.stage == "stage3" or k.stage == "stage4" or k.stage == "stage5"): 
				return false
		if (valuecheck({type = "quest_completed", name = "lira_lost_quest", check = true})
				or valuecheck({type = "has_active_quest", name = "lira_lost_quest", check = true})
				):
			return false
		return true
	if capital == "beastkin_capital":
		if ResourceScripts.game_progress.completed_quests.has("sword_artifact_quest"):
			return false
		for k in ResourceScripts.game_progress.active_quests:
			if k.code == "sword_artifact_quest" and k.stage.lstrip("stage").to_int() > 2:
				return false
		return true
	if capital == "dwarf_capital":
		if (valuecheck({type = "quest_completed", name = "visit_dwarfs_quest", check = true})
				or valuecheck({type = "has_active_quest", name = "visit_dwarfs_quest", check = true})
				or valuecheck({type = "quest_completed", name = "meteorite_quest", check = true})
				or (valuecheck({type = "has_active_quest", name = "meteorite_quest", check = true})
					and !valuecheck({type = "any_quest_stage", value = "meteorite_quest", stages =
						['check_out', 'return_meteor', 'find_use', 'get_inside']})
					)
				):
			return false
		return true

func make_full_screen_sfx_node():
	var screen_node = Control.new()
	screen_node.rect_size = get_viewport().get_visible_rect().size
#	get_tree().get_root().add_child(screen_node)
	get_viewport().add_child(screen_node)
	screen_node.mouse_filter = screen_node.MOUSE_FILTER_IGNORE
	var timer = Timer.new()
	screen_node.add_child(timer)
	timer.connect("timeout", screen_node, "queue_free")
	timer.start(10.0)#supposed all anims be finished by the time
	return screen_node

func ProcessSfxTarget(sfxtarget, caster, target):
	if sfxtarget == "full_screen":
		return make_full_screen_sfx_node()
	match sfxtarget:
		'caster':
			return caster.displaynode
		'target':
			return target.displaynode
	var target_pos
	var target_type
	match sfxtarget:
		'target_group', 'target_line', 'target_row':
			target_pos = target.position
		'caster_group', 'caster_line', 'caster_row':
			target_pos = caster.position
	match sfxtarget:
		'target_group', 'caster_group':
			target_type = 'group'
		'target_line', 'caster_line':
			target_type = 'line'
		'target_row', 'caster_row':
			target_type = 'row'
	return input_handler.combat_node.get_target_node(target_pos, target_type)


func calculate_hit_sound(skill, caster, target):
	return audio.get_combat_hit_sound(skill.sounddata, target)


func show_buttons(container):
	for button in container.get_children():
		if button.name == "Button":
			continue
		ResourceScripts.core_animations.UnfadeAnimation(button, 0.3)
		yield(get_tree().create_timer(0.3), "timeout")
		#the container is rebuilt from under this loop whenever the panel refreshes while the
		#options are still fading in - the buttons held here are freed by then
		if !is_instance_valid(button):
			return
		button.set("modulate", Color(1, 1, 1, 1))

#Every entry in statdata was generated with name = '' and the STAT<CODE> keys written instead,
#so reading the field gives back nothing at all. Fall through to the key whenever the entry has
#no name of its own - otherwise the caller prints a blank where a stat should be.
func get_stat_name(stat):
	if statdata.statdata.has(stat) and statdata.statdata[stat].name != '':
		return statdata.statdata[stat].name
	return tr("STAT%s" % stat.to_upper())


func get_tr_src(src, src_val, person = null):
	match src:
		'innate':
			return ["", tr("INNATE")]
		'race':
			var data = races.racelist[src_val]
			return [tr("STATRACE"), data.name]
		'class':
			var data = classesdata.professions[src_val]
			return [tr("CLASS_LABEL"), data.name]
		'trait':
			if person != null and person.is_trait_hidden(src_val):
				return [tr("TRAITS"), tr("TRAITUNKNOWN")]
			var data = Traitdata.traits[src_val]
			if data.tags.has('slave'):
				return [tr("STATUS_LABEL"), data.name]
			return [tr("TRAITS"), data.name]
		'effect':
			return [tr("EFFECT"), tr("EFFECTNAME_" + src_val.to_upper())]
		'mastery':
			var data = statdata.statdata['mastery_' + src_val]
			return ["", data.name]#tr("MASTER_POINTS")
		'factor':
			var text_name = "STAT%s_FACTOR" % src_val.to_upper()
			if src_val == 'growth':#ugly patch, refactor if needed
				text_name = 'STATGROWTH_FACTOR_FULLNAME'
			return ["", tr(text_name)]#tr("STATFACTOR")
		'item':
			var item = ResourceScripts.game_res.items[src_val]
			return [tr("ITEM_LABEL"), item.name]
		'masteries_points':
			return ["", tr("STATMASTERY_POINT_%s" % src_val.to_upper())]
		'upgrade':
			#the one bonus with this source is the master's bath - see ch_dyn_stats
			return ["", tr("MANSIONUPG_PRIVATE_BATH")]
		'fame':
			return [tr("STATFAME"), tr(variables.fame_tiers[src_val].name)]
		_:
			print("get_tr_src() can't decipher %s %s" % [src, src_val])
			return [src, src_val]



#The keys that address an sfx entry rather than describe its animation. They never reach
#the animation function; the last two are consumed by the transforms below.
const SFX_ENTRY_ADDRESS = ['code', 'target', 'period', 'code_repeat', 'is_cast', 'no_repeat_delays']

#Every other key of an sfx entry reaches the animation function that plays it, in a fresh
#dictionary. Nothing is invented here: several functions test key PRESENCE rather than
#value, so writing a default for an absent key would change what they do. Three keys are
#turned into something else on the way:
#   is_cast            -> queue_duration = 0.0 (unless the entry sets queue_duration): a
#                         cast never holds the queue, the receiving side waits instead
#   no_repeat_delays   -> no_delays = true on every iteration but the last
#   target == 'caster' -> reverse_flip = true: FighterNode.get_flip() answers for the card
#                         the sprite is drawn on, and a caster sprite faces the other way
func make_sfx_params(anim_dict, last_iteration = false):
	var params = {}
	for key in anim_dict:
		if key in SFX_ENTRY_ADDRESS: continue
		params[key] = anim_dict[key]
	if !anim_dict.has('queue_duration') and anim_dict.has('is_cast') and anim_dict.is_cast:
		params.queue_duration = 0.0
	if anim_dict.has('no_repeat_delays') and anim_dict.no_repeat_delays and !last_iteration:
		params.no_delays = true
	if anim_dict.has('target') and anim_dict.target == 'caster': params.reverse_flip = true
	return params
