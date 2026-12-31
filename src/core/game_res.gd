extends Reference
#extends Node

const MansionLayout = preload("res://src/core/mansion_layout.gd")
const Migrations = preload("res://src/core/mansion_migrations.gd")
#for naming a finished room in the activity log - plain data scripts, no autoloads, so they
#are safe to sit in this file's preload chain
const RoomTypes = preload("res://assets/data/mansion_room_types.gd")

var itemcounter = 0
var money = 0 setget set_money
var upgrades = {}
#spatial mansion floorplan used by gui_modules/mansion_view, built lazily by
#ensure_mansion_layout(). Plain dictionary, so serialize() carries it for free.
var mansion_layout = {}
var selected_upgrade = {code = '', level = 0}#not sure
var items = {}
var materials = {} setget materials_set
var oldmaterials = {}
var tax = 0
#goods sold to shops, kept until the next turn so the player can undo a sale
#{shop_key: [{kind, code, amount, price, data}]} - kind is material/usable/gear
var buyback = {}
#Gear on a workshop bench being improved, keyed by the improve order working on it. It is out of
#the inventory while it is there - nothing can equip, sell or enchant a piece being reforged - and
#goes back when its last step is done or the order is taken off the queue. See add_improve_task().
var workshop_items = {}

#new tasks system
#One queue of craft orders per craft type - items and materials together, worked from the top
#down. 'building' is not a craft type: its list holds upgrade codes rather than recipe orders.
const CRAFT_JOBS = ['alchemy', 'smith', 'cooking', 'tailor']
var crafting_lists = {alchemy = [], smith = [], cooking = [], tailor = [], building = []}
var tasks_progresses = {}
var active_tasks = {
	gathering = [],
	farming = ['farming'],
	craft_materials = ['crafting'],
	craft_items = ['crafting'],
	recruiting = [],
	special = [],
	service = ['service'],
}
#progress statuses:
#temporal - for task with currently no workers
#init - await payment
#active - self-explainong
#stopped - cap reached, after recheck should be changed to init
#no_resources - cost unpayable
#completed - self-explained
#permanent - for unlimited tasks with unconditional lificircle, can't be used in craft


func _init():
	for i in upgradedata.upgradelist.keys():
		upgrades[i] = 0
	for i in Items.materiallist:
		materials[i] = 0


func fix_serialization():
	if !(buyback is Dictionary): #older saves have no buyback data at all
		buyback = {}
	var clear_array = []
	for i in items:
		if items[i].itembase == 'sensetivity_pot':
			clear_array.append(i)
			continue
		if items[i].amount <= 0:
			clear_array.append(i)
			continue
		items[i] = dict2inst(items[i])
		if items[i].type == 'gear':
			items[i].fix_gear()
	for i in clear_array:
		items.erase(i)
	clear_array.clear()
	for i in materials:
		if !Items.materiallist.has(i):
			clear_array.push_back(i)
	for i in clear_array:
		materials.erase(i)
	oldmaterials = materials.duplicate()
	merge_craft_queues()
	if !(workshop_items is Dictionary):
		workshop_items = {}
	for i in workshop_items.keys():
		if workshop_items[i] is Dictionary:
			workshop_items[i] = dict2inst(workshop_items[i])
			if workshop_items[i].type == 'gear':
				workshop_items[i].fix_gear()
	settle_workshop()
	#A save from before the tree was retired can have one of its upgrades queued for building.
	#Nothing can describe it any more - the readers index upgradelist to draw its icon and
	#name - so the queue is swept before anybody asks.
	if crafting_lists.has('building'):
		for i in crafting_lists.building.duplicate():
			if !upgradedata.upgradelist.has(i):
				crafting_lists.building.erase(i)
				if tasks_progresses.has(i):
					tasks_progresses.erase(i)
	for i in upgrades.keys().duplicate():
		#LEGACY_UPGRADES are gone from the tree but still owed to the player; they are handed
		#to the rooms that replaced them further down, by ensure_mansion_layout()
		if !upgradedata.upgradelist.has(i) and !LEGACY_UPGRADES.has(i):
			upgrades.erase(i)
	for i in upgradedata.upgradelist.keys():
		if !upgrades.has(i):
			upgrades[i] = 0
	fix_tax()
	
	for item in Items.materiallist:
		if !ResourceScripts.game_res.materials.keys().has(item):
			ResourceScripts.game_res.materials[item] = 0
			print_debug("Added res on load: " + item)
	fix_food_task_limits()
	fix_modular_task_limits()
	ensure_mansion_layout()
#	fix_items_inventory(false)


#Saves written before the craft orders were merged keep two queues per craft type,
#'<type>_item' and '<type>_material', and every order names its queue in 'job'. Items were
#always worked before materials, so they go on top of the one queue that replaces the pair and
#the estate goes on making what it was making. A save that has been through this has no split
#queue left to find, and one missing a queue - older still, or edited - gets an empty one.
func merge_craft_queues():
	if !(crafting_lists is Dictionary):
		crafting_lists = {}
	var split = []
	for key in crafting_lists.keys():
		for suffix in ['_item', '_material']:
			if str(key).ends_with(suffix) and !split.has(str(key).trim_suffix(suffix)):
				split.append(str(key).trim_suffix(suffix))
	for job in CRAFT_JOBS + ['building'] + split:
		if !(crafting_lists.get(job) is Array):
			crafting_lists[job] = []
	for job in split:
		for suffix in ['_item', '_material']:
			var old_queue = crafting_lists.get(job + suffix)
			crafting_lists.erase(job + suffix)
			if !(old_queue is Array):
				continue
			for id in old_queue:
				if !crafting_lists[job].has(id):
					crafting_lists[job].append(id)
	for task in tasks_progresses.values():
		if !(task is Dictionary) or task.get('type') != 'progress_item':
			continue
		var job = str(task.get('job', ''))
		for suffix in ['_item', '_material']:
			if job.ends_with(suffix) and crafting_lists.has(job.trim_suffix(suffix)):
				task.job = job.trim_suffix(suffix)


#Creates the mansion floorplan on first use and repairs one loaded from a save.
#Idempotent - the mansion view calls it on open, fix_serialization() calls it on load.
func ensure_mansion_layout(force = false):
	if force or !(mansion_layout is Dictionary) or mansion_layout.empty():
		mansion_layout = MansionLayout.build_default()
	else:
		#Before validate(), which drops rooms of any type the game no longer has: a bathhouse still
		#standing in an old save is owed back as the master's bath rather than lost with it.
		Migrations.retire_bathhouses(self)
		MansionLayout.validate(mansion_layout, ResourceScripts.game_party.characters)
	Migrations.run(self)
	autohouse_household()
	sync_room_tasks()


#Upgrade codes retired from the tree whose saved levels are still owed to the player. They
#have to survive the unknown-key sweep in fix_serialization(), which runs long before the
#converters below - without this the key was erased first and the conversion found nothing,
#which is exactly what had been happening to 'rooms' since it was retired.
const LEGACY_UPGRADES = ['rooms', 'master_bedroom',
	'resting', 'tailor', 'forge', 'alchemy', 'academy',
	'resource_gather_fish', 'resource_gather_meat', 'resource_gather_veges',
	'resource_gather_grain', 'resource_gather_wood', 'resource_gather_stone',
	'resource_gather_cloth', 'resource_gather_cloth_silk', 'resource_gather_wood_magic',
	'resource_gather_wood_iron', 'resource_gather_iron', 'resource_gather_mithril',
	'resource_gather_obsidian']


#Three buildings on the grounds so test mode has something to look at out there.
#Raises plain bedrooms, free and already standing, until the mansion sleeps at least this
#many. The one way rooms appear without a builder having put them up, so the three callers
#that are allowed to do it - the old-save conversion, the starting bonus, test mode - all
#come through here and are countable.
#
#New beds are seated straight away: the point of handing them out is that nobody is left
#standing, and the end of the turn asks that question of the layout rather than of the cap.
#'announce' as in claim_rubble_find: off while a save is loading.
func house_at_least(people, announce = true, spare_finds = false):
	for slot in MansionLayout.build_bedrooms_up_to(mansion_layout, people, spare_finds):
		claim_rubble_find(slot.floor, slot.slot, announce)
	autohouse_household()


#The same thing counted in rooms rather than in beds, which is what test mode wants: a mansion
#with a few bedrooms standing in it, not one filled to a population number.
func bedrooms_at_least(count, spare_finds = false):
	while MansionLayout.count_rooms_of_type(mansion_layout, 'bedrooms') < count:
		var before = MansionLayout.total_sleep_capacity(mansion_layout)
		for slot in MansionLayout.build_bedrooms_up_to(mansion_layout, before + 1, spare_finds):
			claim_rubble_find(slot.floor, slot.slot)
		if MansionLayout.total_sleep_capacity(mansion_layout) <= before:
			break #nowhere left to put one
	autohouse_household()


#The master's room with everything it can have already built. Test mode wants rooms with
#something in them to look at rather than rooms to pay for first - the same reason
#bedrooms_at_least() is here. Both test modes call it: the mansion's own and the standalone
#plan screen, which is why it lives here rather than in either of them.
#A couple of buildings standing on the grounds, so test mode has estate work to look at at
#all - without one the gathering jobs have nowhere to stand and are not offered. The same
#reasoning as max_out_master_room(): test mode is for looking at rooms, not paying for them.

func build_test_grounds():
	var grounds = MansionLayout.grounds_floor(mansion_layout)
	if grounds < 0:
		return []
	var built = []
	var floor_data = MansionLayout.get_floor(mansion_layout, grounds)
	#Two farms rather than one: every farm feeds the same job and what it makes is chosen per
	#person, so a second one is the only way to see that they share a roster and their places
	#are counted together.
	var wanted = ['fishing_hut', 'forestry', 'mine', 'farm', 'farm']
	for slot_code in floor_data.slots:
		if built.size() >= wanted.size():
			break
		if MansionLayout.build_room(mansion_layout, grounds, slot_code, wanted[built.size()]):
			built.append(wanted[built.size()])
	#one farm at its best and one as raised, so the places on offer are not all the same number
	var farm = MansionLayout.first_room_of_type(mansion_layout, 'farm')
	if farm != null:
		MansionLayout.max_out_upgrades(farm)
	sync_room_tasks()
	return built


func open_stairs():
	return MansionLayout.open_stairs(mansion_layout)


#Opens the floors the plan keeps shut - see MansionLayout.is_floor_locked(). Only the cheat menu asks.
func unlock_floors():
	return MansionLayout.unlock_floors(mansion_layout)


#The rooms a test game starts with, each at its best bar the ones listed just below - test
#mode is for looking at rooms, not for paying for them. These used to be handed over by
#writing the retired 'forge'/'alchemy'/'tailor'/'resting' upgrade codes and letting the
#old-save conversion turn them into rooms, which is a strange road to take in a new game and
#took the rubble's finds with it. Raised directly instead, and sparing the derelict rooms
#that are hiding something.
const TEST_ROOMS = ['forge', 'alchemy_room', 'ritual_room', 'practice_room', 'beauty_parlor', 'masters_office']

#Rooms test mode raises plain, with nothing bought on top of them. The forge is here because
#its own upgrade row - the salvage bench above all, which waits on the workers' guild - is
#what wants looking at, and a forge handed over finished has no row left to press.
const TEST_ROOMS_UNUPGRADED = ['forge']

#A second room of one of these types, handed over finished, standing beside the plain one
#TEST_ROOMS_UNUPGRADED left. What it is there to show is that a recipe is unlocked by the
#estate rather than by the room the player happens to be standing in: the best workshop
#answers for every workshop of its kind (craft_room_level()), so a forge at 1 and a forge at
#3 offer the same recipes, and both offer everything the expanded one opened.
#
#The plain one is raised first on purpose. Reading the first forge found - the mistake this
#is here to catch - would answer 1 and leave the higher recipes locked, so getting it wrong
#looks different from getting it right rather than the same either way.
const TEST_ROOMS_SECOND_MAXED = ['forge']


func build_test_rooms():
	var built = []
	for type_code in TEST_ROOMS:
		if !grant_room(type_code, true):
			continue
		var room = MansionLayout.first_room_of_type(mansion_layout, type_code)
		if room != null and !(type_code in TEST_ROOMS_UNUPGRADED):
			MansionLayout.max_out_upgrades(room)
		built.append(type_code)
	#beds for the household that test mode makes, and the same care taken over the finds
	bedrooms_at_least(3, true)
	#Everything else the estate already owns, at its best too, bar TEST_ROOMS_UNUPGRADED - the
	#store room above all, whose shelves, clerk's desk and market ledger are bought rather than
	#built and would otherwise leave three features with no way to reach them. Rooms are what
	#test mode is for looking at; paying for them again in every test game is not.
	for entry in MansionLayout.each_room(mansion_layout):
		if entry.room.type in TEST_ROOMS_UNUPGRADED:
			continue
		MansionLayout.max_out_upgrades(entry.room)
	#The second of each TEST_ROOMS_SECOND_MAXED, raised after that sweep because the sweep
	#skips these types by name and would have left this one plain too. The new room is picked
	#out by the task id it was just given, so it is the one improved however the plan is laid
	#out - first_room_of_type() would hand back the plain one built above.
	for type_code in TEST_ROOMS_SECOND_MAXED:
		var standing = {}
		for entry in MansionLayout.each_room(mansion_layout):
			if entry.room.type == type_code:
				standing[entry.room.task_id] = true
		if !grant_room(type_code, true):
			continue
		for entry in MansionLayout.each_room(mansion_layout):
			if entry.room.type == type_code and !standing.has(entry.room.task_id):
				MansionLayout.max_out_upgrades(entry.room)
		built.append(type_code)
	#test mode is for looking at the rites, not for waiting on a circle to be prepared first
	var circle = MansionLayout.first_room_of_type(mansion_layout, 'ritual_room')
	if circle != null:
		circle.preparation = RITE_PREPARATION_FULL
	sync_room_tasks()
	rooms_changed()
	return built


func max_out_master_room():
	var entry = MansionLayout.master_room(mansion_layout)
	if entry == null:
		return false
	return MansionLayout.max_out_upgrades(entry.room)


#A room the estate is handed rather than pays for, already standing on the first free slot
#in the house. The choices at the start of a game used to be levels of the upgrade tree; the
#tree is gone, so what they hand over is the room that replaced each one.
func grant_room(type_code, spare_finds = false):
	ensure_mansion_layout()
	var slot = MansionLayout.free_or_cleared_slot(mansion_layout, type_code, spare_finds)
	if slot == null:
		globals.text_log_add('story', "%s: nowhere left in the mansion to put it" % type_code)
		return false
	if !MansionLayout.build_room(mansion_layout, slot.floor, slot.slot, type_code):
		return false
	if slot.cleared:
		claim_rubble_find(slot.floor, slot.slot)
	sync_room_tasks()
	rooms_changed()
	return true


#What clearing a derelict room turned up. Three of the ground floor's rooms and one of the
#upper floor's have something under the rubble, put in different rooms every game
#(MansionLayout.hide_finds_in_rubble), and this is where each is handed over - whether the rubble was cleared by builders or opened to
#make room for something the estate was given.
#'announce' is off for anything that runs while a save is being loaded: the message panel is
#not in the tree yet, and asking it to speak brought the load down. The find is still handed
#over and still written to the estate's log - it is only the popup that waits.
func claim_rubble_find(floor_index, slot_code, announce = true):
	var slot = MansionLayout.get_slot(
		MansionLayout.get_floor(mansion_layout, floor_index), slot_code)
	if slot == null:
		return null
	var find = slot.get('find', null)
	if find == null:
		return null
	slot.find = null
	if announce:
		#A room turned out is worth stopping for: its own event, and the loot window to hand
		#the find over, the same way a chest does. Deliberately no log line - the event says
		#it in full and the window shows what came of it, and the room being cleared is
		#already logged where that happens, in process_room_builds().
		globals.common_effects([{code = 'start_event', data = 'mansion_rubble_' + str(find),
			args = {}}])
	else:
		#Nothing can be shown while a save is loading, so the find is simply given. It stays
		#out of the estate log either way - a find is an event with its own window, and a line
		#in the log is not where it belongs. Same loot table both ways: the event and this
		#read the one definition.
		grant_loot(ResourceScripts.world_gen.make_chest_loot('mansion_rubble_' + str(find)))
	return find


#Hands over a loot dictionary with no window in front of it. The loot animation does this
#itself as it draws each piece (gui_modules/Animations/Animation_loot.gd); this is for the
#times there is nobody to show it to.
func grant_loot(loot):
	if loot == null:
		return
	for item in loot.get('items', []):
		globals.AddItemToInventory(item)
	for code in loot.get('materials', {}):
		if loot.materials[code] > 0:
			gain_material(code, loot.materials[code])
	if loot.get('gold', 0) > 0:
		update_money('+', loot.gold)


#One more bed than the mansion has. The starting bonus that used to hand out a level of the
#'rooms' upgrade hands out the room it was standing in for instead.
func build_starting_bedroom():
	house_at_least(MansionLayout.total_sleep_capacity(mansion_layout) + 1)


#Seats anyone who has no bed but could have one. Called on load and whenever somebody
#joins, so the player is never made to place an arrival by hand before the turn will end.
func autohouse_household():
	var masters = {}
	var consenting = {}
	for char_id in ResourceScripts.game_party.characters:
		var person = ResourceScripts.game_party.characters[char_id]
		#Loading a save reaches here before the household exists. globals.LoadGame runs
		#game_res.fix_serialization() first and game_party.fix_serialization() after it, so at
		#this point the party is still the dictionaries it was saved as - and a dictionary has
		#no bed to be given, nor an is_master() to be asked. The party runs this again from its
		#own fix_serialization_postload(), once everybody is a character.
		if !(person is Object) or !person.has_method('is_master'):
			return 0
		if person.is_master():
			masters[char_id] = true
		if shares_master_bed(person):
			consenting[char_id] = true
	var seated = MansionLayout.autohouse_all(mansion_layout,
		ResourceScripts.game_party.characters, masters, consenting)
	if seated > 0:
		rooms_changed()
	return seated


func autohouse_character(person):
	if person == null:
		return false
	return MansionLayout.autohouse(mansion_layout, person.id, person.is_master(),
		null, shares_master_bed(person))


#The other half of autohouse_character: somebody who has left the household gives their bed
#back. Housing lives in the layout and nowhere else, so nothing about dropping a character from
#the party frees it - a slave who was sold went on holding a bed, counted as a resident and
#refused the next arrival, and the house only came right again on the next load, when
#MansionLayout.validate() prunes ids that are no longer in the party.
#Being away is not leaving: travel, a work quest, a visit to a town all keep a character in
#game_party.characters, and their bed with them. This is for the ones who are gone.
func unhouse_character(char_id):
	if !(mansion_layout is Dictionary) or mansion_layout.empty():
		return false
	if !MansionLayout.unassign_character(mansion_layout, char_id):
		return false
	rooms_changed()
	return true


#Whether the master has a bath of his own: the Private Bath upgrade on his room. It was a
#bathhouse on the plan for a while, and the Bath upgrade of the old tree before that. Every bonus
#and every questline that wants a bath asks here, so none of them has to know which it once was.
func has_bath():
	if !(mansion_layout is Dictionary) or !mansion_layout.has('floors'):
		return false
	var entry = MansionLayout.master_room(mansion_layout)
	return entry != null and MansionLayout.upgrade_level(entry.room, 'private_bath') > 0


#How many people fit into one scene: two, plus whatever the master bedroom has been
#furnished up to. The global 'master_bedroom' upgrade used to add a second, independent term
#here, which put the ceiling at eight and made Furnishing's own levels unreadable - it is
#gone, and convert_master_bedroom_upgrade() hands its levels to Furnishing instead.
func get_sex_limit():
	return 2 + MansionLayout.effect_of_type(mansion_layout, 'master_bedroom', 'sex_slots')


#Who has no bed. Drives the warning on the mansion screen and the night's penalty. Counts
#characters wherever they are in the world - being away is not an excuse for not having a room.
func unhoused_characters():
	return MansionLayout.unhoused_characters(mansion_layout, ResourceScripts.game_party.characters)


#Who spent last night on the floor. Taken as one answer at the top of the turn and held for the
#whole of it: housing can change while the day runs - somebody is sold, a bedroom is finished -
#and a penalty that came and went halfway through would be neither fair nor explainable.
var slept_rough_ids = {}


func mark_slept_rough():
	var before = slept_rough_ids
	slept_rough_ids = {}
	for char_id in unhoused_characters():
		slept_rough_ids[char_id] = true
	#anyone whose answer changed either way is holding a stale effect cache: the penalty is an
	#effect condition, and conditions are only re-read when a character is told to rebuild
	var touched = {}
	for char_id in before:
		if !slept_rough_ids.has(char_id):
			touched[char_id] = true
	for char_id in slept_rough_ids:
		if !before.has(char_id):
			touched[char_id] = true
	for char_id in touched:
		var person = ResourceScripts.game_party.characters.get(char_id)
		if person is Object and person.has_method('reset_rebuild'):
			person.reset_rebuild()
	announce_slept_rough()


func slept_rough(char_id):
	return slept_rough_ids.has(char_id)


#One row for the whole household rather than one per sleeper: a player who is twelve beds short
#does not need twelve lines saying the same thing. Two or more fold their names behind the row.
func announce_slept_rough():
	if slept_rough_ids.empty():
		return
	var names = []
	for char_id in slept_rough_ids:
		var person = ResourceScripts.game_party.characters.get(char_id)
		if person is Object and person.has_method('get_short_name'):
			names.append(person.get_short_name())
	if names.empty():
		return
	if names.size() == 1:
		globals.mansion_activity_log_add('population', tr("MANSION_ACTIVITY_SLEPTROUGH") % [names[0]])
		return
	globals.mansion_activity_log_add('population',
		globals._report_text("MANSION_ACTIVITY_SLEPTROUGH_REPORT", [names.size()]),
		{details = names})


#Every bedless night may come to a breakdown or an escape (variables.unhoused_night_*). Asked afresh,
#not read off slept_rough_ids: a bedroom finished during the turn has somebody asleep in it tonight.
#Nobody on a quest: make_unavaliable() would take a tutelage for a guild job. Must never yield.
func process_unhoused_night():
	var escaped = []
	var broke_down = []
	for char_id in unhoused_characters():
		var person = ResourceScripts.game_party.characters.get(char_id)
		#an earlier escape may already have broken this one down
		if !(person is Object) or !person.is_active or person.is_on_quest():
			continue
		match unhoused_night_outcome(person):
			'escape':
				escaped.append(person.get_short_name())
				run_away_unhoused(person)
			'breakdown':
				person.try_breakdown('brk_no_bed')
				if person.is_unavaliable():
					broke_down.append(person.get_short_name())
	_unhoused_night_log(escaped, broke_down)


func unhoused_night_outcome(person):
	if randf() >= variables.unhoused_night_trouble_chance:
		return ''
	if randf() < variables.unhoused_night_escape_share and can_run_away(person):
		return 'escape'
	return 'breakdown'


func can_run_away(person):
	return !person.is_master() and !person.is_unique() and !is_imprisoned(person.id)


#gone for good, as after a sale; the popup text is filled in while they are still in the household
func run_away_unhoused(person):
	var scene = scenedata.scenedict['nobed_escape_event'].duplicate(true)
	scene.text = person.translate(tr("ESCAPE_NOBED"))
	input_handler.interactive_message(scene, 'direct', {})
	ResourceScripts.game_party.add_fate(person.id, tr("SIBLINGMODULEFATERESCAPE"))
	ResourceScripts.game_party.remove_slave(person, true)


func _unhoused_night_log(escaped, broke_down):
	var stamp = {date = ResourceScripts.game_globals.date - 1, hour = variables.HoursPerDay}
	if !escaped.empty():
		globals.mansion_activity_log_add('population', globals._report_text(
			"MANSION_ACTIVITY_NOBED_ESCAPE", [PoolStringArray(escaped).join(", ")]), stamp)
	if !broke_down.empty():
		globals.mansion_activity_log_add('population', globals._report_text(
			"MANSION_ACTIVITY_NOBED_BREAKDOWN", [PoolStringArray(broke_down).join(", ")]), stamp)


#What a room grants is read through effect conditions, and those are answered off a cached
#rebuild of the character's dynamic stats. Nothing in the mansion screen invalidated that
#cache, so a room raised this turn only started counting whenever something else happened to
#dirty the cache - which could be never. Every change to what stands on the plan goes through
#here afterwards.
#An improvement may name a lesson bought somewhere else - the salvage bench is taught by the
#workers' guild - and cannot be built before it. Asked here rather than in mansion_room_types,
#which is preloaded and may not read the world.
func upgrade_locked(code):
	var data = RoomTypes.get_upgrade(code)
	if data == null or !data.has('guild_upgrade'):
		return false
	var gate = data.guild_upgrade
	#game_world.factions is only an index - {code, name, area} - and the guild itself, with
	#whatever has been bought from it, stands in its own area. Two steps, the same pair
	#globals.checkreqs() takes to answer a 'has_upgrade' condition.
	var index = ResourceScripts.game_world.factions
	if !index.has(gate.guild):
		return true
	var area = ResourceScripts.game_world.areas.get(index[gate.guild].area, null)
	if area == null or !area.get('factions', {}).has(gate.guild):
		return true
	return !area.factions[gate.guild].get('upgrades', {}).has(gate.code)


#### taking gear apart ####

#What a piece gives back when it is broken down, as the share of the materials that went into
#it - the low and the high end of one roll. The guild lesson only opens the bench; how much
#survives the work is what the bench itself has been improved to, so the answer is read off the
#forge rather than off the faction.
#
#The estate's best bench answers. Raising a second forge with a bare bench cannot make the
#salvage worse than the good one already does, and there is only one salvage screen to open.
const SALVAGE_BASE = [0.5, 0.75]


func salvage_recovery_range():
	var bonus = 0.0
	for entry in MansionLayout.each_room(mansion_layout):
		if entry.room.type != 'forge':
			continue
		if MansionLayout.upgrade_level(entry.room, 'salvage_bench') <= 0:
			continue
		bonus = max(bonus, float(MansionLayout.room_effect(entry.room).get('salvage_mod', 0)))
	#nothing comes back that did not go in, however good the bench
	return [min(1.0, SALVAGE_BASE[0] + bonus), min(1.0, SALVAGE_BASE[1] + bonus)]


func rooms_changed():
	for char_id in ResourceScripts.game_party.characters:
		var person = ResourceScripts.game_party.characters[char_id]
		if person is Object and person.has_method('reset_rebuild'):
			person.reset_rebuild()
	settle_prisoners()
	globals.emit_signal("rooms_changed")


#### the dungeon ####

#Whether somebody is held in a cell of the dungeon. While they are they cannot run away, take
#whatever they are fed, and are locked up: no work, no road, no expedition, no quest.
func is_imprisoned(char_id):
	if !(mansion_layout is Dictionary) or mansion_layout.empty():
		return false
	return MansionLayout.is_imprisoned(mansion_layout, char_id)


#Why this character cannot be put in a cell, as a text key, or '' when they can. Only somebody at
#the estate and free of other business goes down: a cell holds a body, not a name on a list.
func imprison_refusal(person):
	if !(person is Object):
		return 'MANSIONVIEW_ERR_VOID'
	if person.is_master():
		return 'MANSIONVIEW_ERR_MASTERPINNED'
	if person.is_on_quest():
		return 'ONQUESTLABEL'
	if person.get_work() == 'travel' or !person.check_location(ResourceScripts.game_world.mansion_location, true):
		return 'MANSIONVIEW_ERR_AWAY'
	return ''


#Whoever is in a cell is off whatever they were doing. Run on every change of rooms, which is the
#one door every way of moving somebody into a cell goes through.
func settle_prisoners():
	if !(mansion_layout is Dictionary) or !(mansion_layout.get('floors') is Array):
		return
	var held = []
	for entry in MansionLayout.each_room(mansion_layout):
		if RoomTypes.has_tag(entry.room.type, 'prison'):
			held += entry.room.occupants
	if held.empty():
		return
	for entry in MansionLayout.each_room(mansion_layout):
		var practice = entry.room.get('practice', null)
		if practice is Dictionary and held.has(practice.get('trainer', null)):
			practice.trainer = null
	for char_id in held:
		var person = ResourceScripts.game_party.characters.get(char_id)
		if !(person is Object):
			continue
		#a meal that fell short before the cell is not held against them inside it
		if person.food != null:
			person.food.last_meal_poor = false
		if person.is_on_quest():
			continue
		if !(person.get_work() in ['', null, 'travel', 'disabled']):
			person.remove_from_task()


#May this character be put in the master's bed? Slaves are not asked - the same distinction
#is_worker() draws (CharacterClass.gd:1277). Anyone else has to have agreed to that sort of
#thing, which is the 'sexservice' permission the negotiation minigame grants.
func shares_master_bed(person):
	if person == null or !(person is Object):
		return false
	if person.is_master():
		return true
	if person.training.is_slave():
		return true
	return person.has_status('sexservice')


#How far a given room type has been improved along a given upgrade, or 0 when the estate has
#no such room. Every type that uses this is unique, so there is one answer.
#What THIS building has been improved to. Gathering is local: a mine yields what that mine has
#been dug out to yield, and the loot table asks about the building the job is worked out of.
#
#That building is found by type because every one of them is unique - one mine, one forestry,
#one garden. It has to stay that way while the loot tables ask this question: a job belongs to
#the estate rather than to a building (its identity is location + material, see
#game_res.check_location_job), so with two mines a roll would have no way of knowing which one
#it came out of. run_grounds_checks() holds that requirement.
func room_upgrade_level(room_type, upgrade_code):
	var room = gather_room(room_type, rolling_room_slot)
	if room == null:
		return 0
	return MansionLayout.upgrade_level(room, upgrade_code)


#Which building's batch is being rolled right now, as a plot code, or '' outside a roll.
#Only roll_gathering() writes it.
var rolling_room_slot = ''


#One batch out of one building. A loot table's branches ask what that building has been dug
#out or planted up to - "the mine also yields iron" is a fact about the mine that produced
#this ore, not about mines - and the roll is the only moment that knows which building the
#batch came from. The table is read through globals.checkreqs(), which takes no arguments, so
#the answer is left where the condition can find it and taken away again immediately.
#
#Every roll of a gathering table goes through here, so what the game does and what a check
#can do are the same call rather than two arrangements that have to be kept in step.
func roll_gathering(tprogress, record, batches):
	rolling_room_slot = str(tprogress.get('room_slot', ''))
	var produced = Items.get_loot().roll_production(record, batches)
	rolling_room_slot = ''
	return produced


#### what the estate can keep ####

#Every delivery of a material comes through here. What the store rooms cannot hold does not
#arrive: it is sold if there is a clerk at a desk to sell it, and tipped away if there is not.
#
#Equipment, gold and everything that is not a material are untouched - only game_res.materials
#is capped, which is what the store room is for.
#
#Returns how much actually landed, so a caller that reports a haul reports the truth.
func gain_material(res, amount):
	if amount <= 0:
		return 0
	if !materials.has(res):
		#materials is seeded from Items.materiallist, so this is a caller with a bad key -
		#worth saying out loud rather than swallowing the delivery
		print_debug("gain_material: no such material '%s'" % str(res))
		return 0
	var limit = MansionLayout.total_storage(mansion_layout)
	var room_for = max(0, limit - materials[res])
	var kept = min(amount, room_for)
	materials[res] += kept
	var spilled = amount - kept
	if spilled <= 0:
		return kept
	if has_accountant():
		money += spilled * material_sell_price(res)
	return kept


#What the estate can hold of any one material. Zero without a store room, which is what makes
#a delivery spill.
func storage_limit():
	return MansionLayout.total_storage(mansion_layout)


#Whether any one material has already filled its share of the shelves. Everything gained past
#that spills, so the counter says so in advance rather than letting a delivery go missing.
func has_capped_material():
	var limit = storage_limit()
	if limit <= 0:
		return false
	for code in materials:
		if int(materials[code]) >= limit:
			return true
	return false


#The materials nearest to filling their share of the shelves, most full first. What the counter
#says in one number, this says in the three that are about to matter.
func fullest_materials(count = 3):
	var limit = storage_limit()
	if limit <= 0:
		return []
	var rows = []
	for code in materials:
		var held = int(materials[code])
		if held <= 0:
			continue
		rows.append([code, held])
	rows.sort_custom(self, '_sort_by_amount')
	return rows.slice(0, min(count, rows.size()) - 1) if rows.size() > 0 else []


func _sort_by_amount(first, second):
	return first[1] > second[1]


#### standing orders with the market ####

#What the estate must not run short of: [{code, level}]. One list for the whole household rather
#than one per store room - the clerks are buying for the same larder, and two lists would only
#ever disagree with each other.
var autobuy_rules = []


#Whether anybody is keeping the book at all. Every day begins with this question, so it is the
#cheapest one: no ledger, no clerk to pay, nothing else computed.
func has_autobuy():
	for entry in MansionLayout.each_room(mansion_layout):
		if MansionLayout.upgrade_level(entry.room, 'purchase_ledger') > 0:
			return true
	return false


#The best-spoken clerk on the shelves, who is the one that goes to market. Nobody at a desk
#means nobody to send.
func autobuy_clerk():
	var best = null
	for entry in MansionLayout.each_room(mansion_layout):
		if !RoomTypes.has_tag(entry.room.type, 'storage'):
			continue
		for char_id in MansionLayout.get_room_workers(entry.room, tasks_progresses):
			var person = ResourceScripts.game_party.characters.get(char_id, null)
			if !(person is Object) or !person.is_active:
				continue
			if best == null or person.get_stat('charm') > best.get_stat('charm'):
				best = person
	return best


#What the estate pays, as a fraction of the asking price. A tenth of a percent off per point of
#the clerk's charm, and never below four fifths however silver-tongued they are.
func autobuy_price_mod(clerk):
	if clerk == null:
		return 1.0
	return max(0.8, 1.0 - clerk.get_stat('charm') * 0.001)


#The market the estate actually buys from: the one in its own area.
func autobuy_shop():
	var area = ResourceScripts.world_gen.get_area_from_location_code(
		ResourceScripts.game_world.mansion_location)
	if area == null or !(area.get('shop', null) is Dictionary):
		return null
	return area.shop


#How much of this the estate holds now. Materials sit in a tally, usable items in the inventory.
func autobuy_held(code):
	if materials.has(code):
		return int(materials[code])
	return get_item_amount(code)


func set_autobuy_rule(code, level):
	for rule in autobuy_rules:
		if rule.code == code:
			rule.level = int(max(0, level))
			return
	autobuy_rules.append({code = code, level = int(max(0, level))})


func clear_autobuy_rule(code):
	for index in range(autobuy_rules.size()):
		if autobuy_rules[index].code == code:
			autobuy_rules.remove(index)
			return


func autobuy_level(code):
	for rule in autobuy_rules:
		if rule.code == code:
			return int(rule.level)
	return 0


#The morning's shopping. Everything bought goes into one line in the estate's log rather than
#one line per material - a clerk coming back from market reports the trip, not each sack.
func process_autobuy():
	if autobuy_rules.empty() or !has_autobuy():
		return []
	var shop = autobuy_shop()
	if shop == null:
		return []
	#worked out once for the whole trip, not once per rule
	var clerk = autobuy_clerk()
	if clerk == null:
		return []
	var price_mod = autobuy_price_mod(clerk)
	var bought = []
	for rule in autobuy_rules:
		var code = rule.code
		#a shelf can hold codes this list has no business buying - gear templates, and whatever
		#a stale save left behind
		if !Items.materiallist.has(code) and !Items.itemlist.has(code):
			continue
		if is_quest_good(code):
			continue
		var short_of = int(rule.level) - autobuy_held(code)
		#already stocked, so nothing is looked up for it at all
		if short_of <= 0:
			continue
		if !shop.has(code) or !(shop[code] is int or shop[code] is float):
			continue
		var on_sale = int(shop[code])
		if on_sale <= 0:
			continue
		var each = int(max(1, round(autobuy_price(code) * price_mod)))
		var affordable = int(money / each)
		var take = int(min(short_of, min(on_sale, affordable)))
		if take <= 0:
			continue
		shop[code] -= take
		if shop[code] <= 0:
			shop.erase(code)
		money -= each * take
		if materials.has(code):
			set_material(code, "+", take)
		else:
			for _i in range(take):
				globals.AddItemToInventory(globals.CreateUsableItem(code))
		bought.append([code, take, each * take])
	if bought.empty():
		return bought
	var parts = []
	var spent = 0
	for row in bought:
		parts.append("%s x%d" % [autobuy_name(row[0]), row[1]])
		spent += row[2]
	globals.mansion_activity_log_add('work', tr("MANSION_ACTIVITY_AUTOBUY") % [
		clerk.get_short_name(), PoolStringArray(parts).join(", "), spent])
	return bought


func autobuy_price(code):
	if Items.materiallist.has(code):
		return int(Items.materiallist[code].price)
	if Items.itemlist.has(code):
		return int(Items.itemlist[code].price)
	return 0


#What to call the thing in the log. The code is the fallback rather than the answer: a material
#whose name has not been filled in would otherwise be logged as "x30" of nothing.
#A quest piece is nobody's to trade: it is given by a story and wanted by one, and no market
#stocks it. Left off the standing-orders list, and skipped by the morning's shopping in case an
#old save has one written down.
func is_quest_good(code):
	if Items.materiallist.has(code):
		return str(Items.materiallist[code].type) == 'quest'
	if Items.itemlist.has(code):
		return str(Items.itemlist[code].type) == 'quest'
	return false


func autobuy_name(code):
	var named = code
	if Items.materiallist.has(code):
		named = Items.materiallist[code].name
	elif Items.itemlist.has(code):
		named = Items.itemlist[code].name
	named = tr(str(named))
	return named if named.strip_edges() != "" else code


#Is somebody actually sitting at a store room's desk? The upgrade alone is a desk with nobody
#at it, and an empty desk sells nothing.
func has_accountant():
	for entry in MansionLayout.each_room(mansion_layout):
		if !RoomTypes.has_tag(entry.room.type, 'storage'):
			continue
		if entry.room.task_id == null or !tasks_progresses.has(entry.room.task_id):
			continue
		if !tasks_progresses[entry.room.task_id].workers.empty():
			return true
	return false


func material_price(res):
	if !Items.materiallist.has(res):
		return 0
	return Items.materiallist[res].get('price', 0)


#What the market pays for one unit, the same figure the shop's sell tab shows - not what it asks.
func material_sell_price(res):
	return int(ceil(material_price(res) * variables.material_sell_multiplier))


#Places this building offers, or 0 when the estate has not raised it. Reads the work slots
#directly rather than through work_capacity(), which answers 0 for anything without a craft
#discipline - and these buildings deliberately have none: their people go on the gathering job
#the estate already had, not on a task of the room's own.
#Places at one building. Named by its plot when there is one - two mines have their own hands
#- and falling back to whichever is found when no plot is named, which is what a save written
#before buildings had jobs of their own says.
func gather_places(room_type, slot = ''):
	var room = gather_room(room_type, slot)
	if room == null:
		return 0
	return MansionLayout.slot_capacity(room, 'work')


func gather_room(room_type, slot = ''):
	if slot != '':
		var grounds = MansionLayout.grounds_floor(mansion_layout)
		if grounds >= 0:
			var room = MansionLayout.get_room(
				MansionLayout.get_floor(mansion_layout, grounds), slot)
			if room != null and room.type == room_type:
				return room
	return MansionLayout.first_room_of_type(mansion_layout, room_type)


#How many people share the master's bed besides the master. Nobody's own effect conditions
#can answer this - "how many others are in the room I am in" is a question about the room,
#not about the character - so the master's regen bonus is built from here instead, the way
#the bath's is. Zero when there is no such room or nobody in it but him.
func master_bed_partners():
	var entry = MansionLayout.master_room(mansion_layout)
	if entry == null:
		return 0
	var res = 0
	for char_id in entry.room.occupants:
		var person = ResourceScripts.game_party.characters.get(char_id, null)
		if person is Object and person.has_method('is_master') and !person.is_master():
			res += 1
	return res


#A night in the master's bed that came to something. Everyone who shared it wakes satisfied, the
#master included - the same effect the sex minigame leaves behind, and the same 'satisfaction'
#stack, so a night and an evening do not pile onto one another. Sharing the bed is not itself
#the reward: process_master_bed_night() calls this only once its roll has landed, so a night
#nobody was willing for pays nothing.
func reward_master_bed_night():
	var entry = MansionLayout.master_room(mansion_layout)
	if entry == null or master_bed_partners() <= 0:
		return 0
	var rewarded = 0
	for char_id in entry.room.occupants:
		var person = ResourceScripts.game_party.characters.get(char_id, null)
		if !(person is Object) or !person.is_active:
			continue
		person.apply_effect_code('satisfaction_1')
		rewarded += 1
	return rewarded


#What a night in that bed can teach. Light play is what two people get up to when one of them is
#barely willing; everything else is on the table once the bed is warmer than that.
const BED_NIGHT_LIGHT_SKILLS = ['petting', 'oral', 'tail']
const BED_NIGHT_ALL_SKILLS = ['petting', 'oral', 'tail', 'penetration', 'pussy', 'anal']


#The night itself. Whether anything happens is one roll for the whole bed off what the
#companions consent to - never off the master, whose consent is pinned to 100 in
#ch_stats.fix_serialize() and would drown the average. Called once a day from
#game_globals.advance_day(), and it must never yield: that function is a coroutine on the
#managed path, and anything awaited here would have to be awaited there too.
#Pays out reward_master_bed_night() itself once the roll lands - that is the only thing that
#calls it, so a bed nobody was willing in wakes with nothing.
func process_master_bed_night():
	var entry = MansionLayout.master_room(mansion_layout)
	if entry == null:
		return false
	var master_ch = ResourceScripts.game_party.get_master()
	if !(master_ch is Object) or !master_ch.is_active:
		return false
	var companions = []
	for char_id in entry.room.occupants:
		var person = ResourceScripts.game_party.characters.get(char_id, null)
		if person is Object and person.is_active and !person.is_master():
			companions.append(person)
	if companions.empty():
		return false
	var total = 0.0
	for person in companions:
		total += person.get_stat('consent')
	var average = total / companions.size()
	if randf() >= min(average / 5.0, 1.0):
		return false

	var passionate = average > 2
	var pool = BED_NIGHT_ALL_SKILLS if passionate else BED_NIGHT_LIGHT_SKILLS
	var bed = [master_ch] + companions
	var teaches_mastery = master_ch.check_trait('master_harlotry')
	#The night is what everyone wakes up satisfied from - not the bed they were put in.
	reward_master_bed_night()

	#Who learned what. Companions always take something away; the master only half the time,
	#since nobody in that bed is teaching him.
	var improvements = []
	var learned
	for person in companions:
		learned = _bed_night_improve(person, pool, bed, teaches_mastery)
		if learned != null:
			improvements.append(learned)
	if randf() < 0.5:
		learned = _bed_night_improve(master_ch, pool, bed, false)
		if learned != null:
			improvements.append(learned)

	_bed_night_log(master_ch, companions, passionate, improvements)
	_bed_night_impregnations(bed)
	return true


#One step up one skill, picked at random from what this body and this bed could have trained
#tonight. Returns what was learned, or null when everything is capped or ruled out.
func _bed_night_improve(person, pool, bed, teaches_mastery):
	var candidates = []
	for skill in pool:
		if !_bed_night_anatomy_ok(person, skill, bed):
			continue
		var target = _bed_night_next_level(person, skill, teaches_mastery)
		if target != null:
			candidates.append({skill = skill, target = target})
	if candidates.empty():
		return null
	var pick = input_handler.random_from_array(candidates)
	person.set_stat('sex_training_' + pick.skill, pick.target)
	#A fresh level starts on a fresh checklist, the way the enthusiasm path does it - see
	#InteractionMainModule.EnthusiasmChoose().
	person.statlist.sex_mastery_progress[pick.skill] = []
	return {person = person, skill = pick.skill, target = pick.target}


#Where a skill can go tonight. Novice always moves; Skilled only moves for somebody the master
#is teaching, and only while he has Harlotry. Mastered is the end of it.
func _bed_night_next_level(person, skill, teaches_mastery):
	match person.get_stat('sex_training_' + skill):
		'novice':
			return 'skilled'
		'skilled':
			if teaches_mastery:
				return 'mastered'
	return null


#A penis, or the strapon standing in for one - the same substitution every script in
#src/actions makes when it tests penis_size against the member's strapon flag.
func _bed_night_has_phallus(person):
	if person.get_stat('penis_size') != '':
		return true
	return person.equipment.get_gear_type('crotch') == 'strapon'


#Could this body, in this bed, have trained that skill tonight? Penetrating wants one of its
#own; being penetrated wants somebody else in the bed to have one. Petting and oral never ask.
func _bed_night_anatomy_ok(person, skill, bed):
	match skill:
		'tail':
			return variables.longtails.has(person.get_stat('tail'))
		'penetration':
			return _bed_night_has_phallus(person)
		'pussy':
			return person.get_stat('has_pussy') and _bed_night_partner_phallus(person, bed)
		'anal':
			return _bed_night_partner_phallus(person, bed)
	return true


func _bed_night_partner_phallus(person, bed):
	for other in bed:
		if other != person and _bed_night_has_phallus(other):
			return true
	return false


#One row in the estate log: who shared the bed, which of the two nights it was, and whose
#training moved.
func _bed_night_log(master_ch, companions, passionate, improvements):
	var names = []
	for person in companions:
		names.append(person.get_short_name())
	var key = "MANSION_ACTIVITY_BEDROOM_LIGHT"
	if passionate:
		key = "MANSION_ACTIVITY_BEDROOM_PASSIONATE"
	var text = tr(key) % [master_ch.get_short_name(), PoolStringArray(names).join(", ")]
	for entry in improvements:
		var level = globals.get_sex_training_label(entry.target)
		var skill = tr("CHARINFO_SEX_TRAINING_" + entry.skill.to_upper())
		text += "\n" + tr("MANSION_ACTIVITY_BEDROOM_SKILL") % [entry.person.get_short_name(), level, skill]
	#advance_day() has already rolled the clock over, and mansion_activity_stamp() would push it
	#on again mid-turn, so the row would read noon of the new day. Stamp the night that ended
	#instead - mansion_activity_log_add() merges `extra` over the stamp it computed.
	globals.mansion_activity_log_add('bedroom', text,
		{date = ResourceScripts.game_globals.date - 1, hour = variables.HoursPerDay})


#Every way the night could have left somebody pregnant. globals.impregnate() runs the whole
#check itself - womb, contraceptives, race compatibility, an existing pregnancy - so this only
#has to name the pairs. Deliberately silent: the log says nothing, the belly says it later.
func _bed_night_impregnations(bed):
	for father in bed:
		if !(father.get_stat('sex') in ['male', 'futa']) or father.get_stat('penis_size') == '':
			continue
		if father.get_stat('unique') in ['dog', 'horse']:
			continue
		for mother in bed:
			if mother == father or !mother.get_stat('has_womb'):
				continue
			if mother.get_stat('unique') in ['dog', 'horse']:
				continue
			globals.impregnate(father, mother)


#True while the estate has a room carrying this tag standing anywhere on the plan. The
#counterpart to character_room_has_tag(): that one asks where somebody sleeps, this one asks
#whether the building has the thing at all - which is what a room like the office grants by
#simply existing. has_bath() asks about one upgrade of the master's room instead.
func has_room_with_tag(tag):
	for entry in MansionLayout.each_room(mansion_layout):
		if RoomTypes.has_tag(entry.room.type, tag):
			return true
	return false


#Does where this character sleeps match what they have come to expect? What they expect of a
#bed is exactly what they expect of a meal - the same fame and the same value decide both, so
#there is no second roll and no second stat to keep. Only the top demand tier asks for
#anything, and what it asks for is a private room or the master's own bed.
#
#Slaves are not asked, the same exemption ch_food.ignores_demand() makes: they sleep where
#they are put.
#
#Reads the stored tier rather than get_demand(), deliberately. get_demand() recomputes from
#'price', which ch_food's own comment calls far too expensive to do for every character every
#turn - and this is asked on every rebuild of every character's stats. Worse, 'price' is
#itself a stat, so refreshing here would re-enter the rebuild that asked. The food system
#keeps the stored tier current at every meal.
func sleep_demand_met(char_id):
	var person = ResourceScripts.game_party.characters.get(char_id, null)
	if !(person is Object) or person.food == null:
		return true
	if person.food.ignores_demand():
		return true
	var wanted = variables.food_demand_order.size() - 1
	if wanted < 0 or variables.food_demand_order.find(person.food.food_demand) < wanted:
		return true
	return character_room_has_tag(char_id, 'luxury') or character_room_has_tag(char_id, 'master_bed')


#Where this character will spend the coming night, as one answer for the card warning.
#Housing does not change by itself at the end of the turn, so what stands now is what they
#will sleep in - no prediction is needed beyond reading the plan.
#	''       - nothing to warn about
#	'none'   - nobody has put them in a room at all; they sleep on the floor
#	'poor'   - they have a bed, but it is below what they have come to expect
func sleep_warning(char_id):
	var person = ResourceScripts.game_party.characters.get(char_id, null)
	if !(person is Object) or person.food == null:
		return ''
	if !(mansion_layout is Dictionary) or mansion_layout.empty():
		return ''
	if MansionLayout.get_slot_of_character(mansion_layout, char_id) == null:
		return 'none'
	#sleep_demand_met() deliberately reads the tier stored at the last meal - it is answered
	#on every stat rebuild and may not go recomputing 'price'. This is a one-off ui call, so
	#it can afford the refresh, and the warning is about what the character wants now
	person.food.get_demand()
	if !sleep_demand_met(char_id):
		return 'poor'
	return ''


#True while the character sleeps in a room carrying the given tag - what drives the
#private-room bonus that used to be the 'luxury' work rule.
func character_room_has_tag(char_id, tag):
	return MansionLayout.lives_in_room_with_tag(mansion_layout, char_id, tag)


#Mirrors every work room into tasks_progresses and drops the records of rooms that are
#gone, so a room worker is an ordinary worker to the rest of the game and assign_to_task()
#can be used against a room without any special case.
func sync_room_tasks():
	#before anything reads a worker list, make sure everybody on one is still alive and here
	drop_gone_workers()
	#a farm raised or pulled down changes how many hands the farming job may take, and the
	#screen asks about that as soon as it redraws rather than waiting for the next day
	_add_farm_job()
	var live = MansionLayout.ensure_all_room_tasks(mansion_layout, tasks_progresses)
	#scaffolding gets a task of its own for exactly as long as it stands
	for entry in MansionLayout.each_build(mansion_layout):
		var build_id = MansionLayout.ensure_build_task(
			MansionLayout.get_slot(MansionLayout.get_floor(mansion_layout, entry.floor), entry.slot),
			tasks_progresses, extra_builder_slots())
		if build_id != null:
			live[build_id] = true
	for id in live:
		fill_room_task_details(id)
	for id in tasks_progresses.keys().duplicate():
		if !(tasks_progresses[id].get('type', '') in ['room_work', 'room_build']):
			continue
		if !live.has(id):
			clean_task(id) #releases its workers before the record goes


#Workers who are no longer in the household. A task holds ids and nothing else, and losing
#somebody does not walk the task list - a character who died, rather than being sold or
#released, used to leave their id sitting in the room they had been working in. The place
#stayed taken by somebody the party could no longer name: no face, no tooltip, and no way to
#free it, because freeing it means telling a character to leave a task and there was no
#character left to tell. killed() lets go of the job now; this is what heals the saves where
#it did not, and the last word on any other way an id might outlive its owner.
func drop_gone_workers():
	if ResourceScripts.game_party == null or ResourceScripts.game_party.characters == null:
		return
	#Mid-load the party is still a pile of dictionaries, but the ids are the keys either way.
	#An empty household means the state is not up yet - never that everybody is gone.
	if ResourceScripts.game_party.characters.empty():
		return
	for task in tasks_progresses.values():
		if !(task.get('workers', null) is Array):
			continue
		for char_id in task.workers.duplicate():
			if !ResourceScripts.game_party.has_char(char_id):
				task.workers.erase(char_id)


#What the activity log says about a scaffolding coming down. Turns pass with the mansion
#screen showing something else half the time, so the one moment a room is actually finished
#has to leave a mark the player can find afterwards.
func finished_build_text(build):
	match build.kind:
		'construct':
			return tr("MANSIONVIEW_LOGBUILT") % tr(RoomTypes.get_name_key(build.target))
		'repair':
			return tr("MANSIONVIEW_LOGCLEARED")
	return tr("MANSIONVIEW_LOGUPGRADED") % [tr(RoomTypes.get_upgrade_name_key(build.target)),
		int(build.level)]


#Places on a scaffolding beyond the first. A crew belongs to the household rather than to the
#room it happens to be raising, so this is one upgrade bought once - not one bought again for
#every room, which is what it used to be.
func extra_builder_slots():
	return findupgradelevel('builders')


#A room mirror is created knowing only which job the room does. Everything else a task is
#asked for - what to call it, what it trains, which tool helps, which colour the work list
#draws it in - lives in the registry beside that job, and is copied over here.
#
#It cannot be done where the record is built: mansion_layout.gd is preloaded by this file, so
#it must never reach for an autoload, and the task registry is one. And it has to be done at
#all, because "a room worker is an ordinary worker to the rest of the game" is only true of a
#record the rest of the game can read - one without a name crashed the character list the
#moment somebody was actually put in a room.
func fill_room_task_details(task_id):
	if !tasks_progresses.has(task_id):
		return
	var task = tasks_progresses[task_id]
	var keep_name = task.get('name_locked', false)
	if !tasks.tasklist.has(task.job):
		#Nothing to copy from - the practice room's "job" names the room rather than a recipe
		#queue. The room's own name is the honest thing to show, and unlike the bare job code
		#it is a real localization key.
		if !keep_name:
			task.name = RoomTypes.get_name_key(task.get('room_type', ''))
		task.workstat = task.get('workstat', 'physics')
		#nothing to draw is an absent icon, never a null one - see below
		task.erase('icon')
		return
	var jobdata = tasks.tasklist[task.job]
	if !keep_name:
		task.name = jobdata.name
	task.descript = jobdata.descript if jobdata.has('descript') else ''
	for key in ['mod', 'workstat', 'worktool', 'icon']:
		if jobdata.has(key) and jobdata[key] != null:
			task[key] = jobdata[key]
	#Every crafting job in tasks.gd carries icon = null and keeps the real picture under
	#production_icon, which is what the gathering tasks read (add_gathering_res_temp).
	#Copying 'icon' as it stands left a null in the record, and every screen that draws a
	#worker's task calls load() on it - the inventory list came down the moment somebody
	#was put in a workshop.
	if task.get('icon', null) == null:
		if jobdata.get('production_icon', null) != null:
			task.icon = jobdata.production_icon
		else:
			task.erase('icon')


#Task progress limits are serialized. Refresh food tasks so existing saves adopt economy
#changes while keeping the same completion percentage for work already performed.
func fix_food_task_limits():
	for task_id in tasks_progresses:
		var task_progress = tasks_progresses[task_id]
		var new_limit = null
		match task_progress.type:
			'gather':
				if Items.materiallist.has(task_progress.job) and Items.materiallist[task_progress.job].type == 'food':
					var template_id = tasks.find_task_for_res(task_progress.job)
					if template_id != null:
						new_limit = tasks.tasklist[template_id].progress_per_item
			'gather_simple', 'gather_limited':
				if Items.materiallist.has(task_progress.job) and Items.materiallist[task_progress.job].type == 'food':
					new_limit = Items.materiallist[task_progress.job].progress_per_item
			'progress_item':
				if Items.recipes.has(task_progress.id):
					var recipe = Items.recipes[task_progress.id]
					if recipe.resultitemtype == 'material' and Items.materiallist.has(recipe.resultitem) and Items.materiallist[recipe.resultitem].type == 'food':
						new_limit = recipe.workunits
		if new_limit == null or !task_progress.has('progress_limit'):
			continue
		var old_limit = float(task_progress.progress_limit)
		if is_equal_approx(old_limit, float(new_limit)):
			continue
		if old_limit > 0.0 and task_progress.has('progress'):
			task_progress.progress = float(task_progress.progress) * float(new_limit) / old_limit
		task_progress.progress_limit = new_limit

func fix_modular_task_limits():
	for task_id in tasks_progresses:
		var task = tasks_progresses[task_id]
		#a piece on the bench was priced at its recipe's flat work; its step now follows its materials
		if is_improve_task(task):
			var cost = improve_step_cost(task)
			if cost != null and cost.work > 0.0:
				Items.ModularEconomy.update_task_work(task, cost.work)
			continue
		if task.get('crafttype', '') != 'modular' or task.get('type', '') != 'progress_item':
			continue
		if !Items.recipes.has(task.id) or !task.has('partdict'):
			continue
		var new_limit = Items.get_recipe_workunits(task.id, task.partdict)
		if new_limit > 0.0:
			Items.ModularEconomy.update_task_work(task, new_limit)


func serialize():
#	fix_items_inventory(true)
	var res = inst2dict(self).duplicate(true)
	res.items = {}
	for i in items:
		res.items[i] = inst2dict(items[i])
	res.workshop_items = {}
	for i in workshop_items:
		res.workshop_items[i] = inst2dict(workshop_items[i])
#	fix_items_inventory(false)
	return res


#buyback lives for one turn only - everything sold is gone once time passes
func clear_buyback():
	buyback.clear()


func get_buyback_list(shop_key):
	if !buyback.has(shop_key):
		return []
	return buyback[shop_key]


func add_buyback_record(shop_key, record):
	if !buyback.has(shop_key):
		buyback[shop_key] = []
	if record.kind != 'gear': #gear pieces keep their own rolled stats, so they never merge
		for i in buyback[shop_key]:
			if i.kind == record.kind and i.code == record.code and i.price == record.price:
				i.amount += record.amount
				return
	buyback[shop_key].append(record)


func remove_buyback_record(shop_key, record):
	if !buyback.has(shop_key):
		return
	buyback[shop_key].erase(record)
	if buyback[shop_key].empty():
		buyback.erase(shop_key)


func fix_tax():
	tax = 0
	for upgrade in upgrades:
		if upgrades[upgrade] <= 0:
			 continue
		#A saved level for something the tree no longer offers pays no tax - it is on its way
		#to whatever replaced it, see LEGACY_UPGRADES. Indexing the tree blind used to bring
		#the load down on any retired code.
		if !upgradedata.upgradelist.has(upgrade):
			continue
		var udata = upgradedata.upgradelist[upgrade]
		if udata.has('tax'): #not used but may be needed later
			tax += udata.tax
		if udata.has('levels'):
			for level_key in udata.levels:
				if int(level_key) > upgrades[upgrade]:
					continue
				var ldata = udata.levels[level_key]
				if ldata.has('tax'):
					tax += ldata.tax


#Everything the week takes out of the treasury, gathered before a single coin moves. This is the
#one place the estate's standing costs are added up, and adding a new one is one more collector
#call here and nothing else.
#
#A collector returns records of {amount, key, values} - the charge, and the localization key and
#arguments for the line describing it. The total is the sum of what was actually folded in, so
#the money taken and the report written can never disagree.
#
#Sources, present and waiting:
# - the household's upkeep, game_party.collect_weekly_upkeep() - the only one with data today;
# - the taxes on built upgrades, _collect_upgrade_taxes() below;
# - room upkeep, which mansion_layout.summary() already counts off the floorplan and nothing yet
#   charges for. It joins as one more collector here once RoomTypes carries a non-zero upkeep.
func collect_weekly_expenses():
	var ledger = {total = 0, entries = []}
	_add_expenses(ledger, ResourceScripts.game_party.collect_weekly_upkeep())
	_add_expenses(ledger, _collect_upgrade_taxes())
	return ledger


#One source's share folded into the ledger. A charge of nothing is not written down at all, so a
#source with nothing to take needs no guard of its own - it simply reports a zero.
func _add_expenses(ledger, records):
	for record in records:
		record.amount = int(record.amount)
		if record.amount <= 0:
			continue
		ledger.total += record.amount
		ledger.entries.append(record)


#The standing charge on what the estate has built. fix_tax() keeps `tax` up to date from the
#upgrade tree, but no upgrade in upgradedata.gd carries a `tax` field yet - so this pays out
#nothing and writes no line until one does.
func _collect_upgrade_taxes():
	return [{amount = tax, key = "MANSION_ACTIVITY_UPKEEP_UPGRADES", values = [int(tax)]}]


func subtract_taxes():
	var ledger = collect_weekly_expenses()
	money -= ledger.total
	globals.mansion_activity_upkeep(ledger)
	if money < 0:
		input_handler.interactive_message('money_lose_scene', '', {})


#tasks handlers
func _get_new_task_id():
	var i = globals.rng.randi()
	while tasks_progresses.has('task_%d' % i):
		i = globals.rng.randi()
	return 'task_%d' % i


func _add_upgrade_task(upgrade_id):
	if !tasks_progresses.has(upgrade_id):
		var upgrade_lv = findupgradelevel(upgrade_id)
		var tdata = upgradedata.upgradelist[upgrade_id]
		tasks_progresses[upgrade_id] = {
			id = upgrade_id, 
			level = upgrade_lv + 1, 
			progress = 0, 
			progress_limit = tdata.levels[int(upgrade_lv + 1)].taskprogress, 
			type = 'progress_item', 
			status = 'init', 
			job = 'building',
			workstat = 'physics',
			worktool = 'hammer',
		}


func add_recipe_task(recipe_id, parts = {}, amount = {fixed = 1}):
	if !Items.recipe_in_season(recipe_id):
		return null
	var id = _get_new_task_id()
	var rdata = Items.recipes[recipe_id]
	var tdata = tasks.tasklist[rdata.worktype]
	var template = {
		id = recipe_id, 
		progress = 0, 
		progress_limit = Items.get_recipe_workunits(recipe_id, parts),
		type = 'progress_item', 
		status = 'init', 
		resultamount = rdata.resultamount,
		crafttype = rdata.crafttype,
		partdict = parts.duplicate(),
		workstat = tdata.workstat,
		mod = tdata.mod,
	}
	if tdata.has('worktool'):
		template.worktool = tdata.worktool
	#the craft type's one queue, whatever the recipe makes - see merge_craft_queues()
	template.job = rdata.worktype

	if amount.has('fixed'):
		template.repeat = amount.fixed
	elif amount.has('continuous'):
		template.continuous = true
	else:
		template.cap_up = amount.max
		template.cap_low = amount.min
	tasks_progresses[id] = template
	crafting_lists[template.job].push_back(id)
	return id


#### improving gear in a workshop ####

const ITEM_IMPROVING = "res://src/core/item_improving.gd"


#The price list and the rules of improving. Loaded where it is asked for rather than preloaded:
#this file's preload chain is kept to scripts that name no autoloads.
func improving():
	return load(ITEM_IMPROVING)


#Puts a piece of gear on the queue of the workshop that makes it, to be raised to 'target' one
#quality at a time. The piece leaves the inventory for the bench: taken off whoever wears it, and
#split off its stack when there are several. Each step is paid for when it starts, the way a recipe
#run is (_active_task_find), and worked like one (_add_improve_value). Answers the order's id.
func add_improve_task(item_id, target):
	var Improving = improving()
	var item = items.get(item_id, null)
	if item == null or !Improving.improvable(item):
		return null
	var steps = Improving.steps_to(item, target)
	if steps.empty():
		return null
	var job = Improving.job_of(item)
	if !has_craft_queue(job):
		return null
	var owner_id = item.owner
	if item.owner != null:
		var person = characters_pool.get_char_by_id(item.owner)
		if person != null:
			person.unequip(item, false)
		item.owner = null
	if item.amount > 1:
		item.amount -= 1
		item = item.clone()
	else:
		items.erase(item.id)
	var id = _get_new_task_id()
	var tdata = tasks.tasklist[job]
	var template = {
		id = 'improve_item',
		type = 'improve_item',
		job = job,
		bench = id,
		name = item.name,
		from = Improving.current(item),
		steps = steps,
		step = 0,
		owner = owner_id,
		progress = 0,
		progress_limit = Improving.step_cost(item, steps[0]).work,
		status = 'init',
		workstat = tdata.workstat,
		mod = tdata.mod,
	}
	if tdata.has('worktool'):
		template.worktool = tdata.worktool
	workshop_items[id] = item
	tasks_progresses[id] = template
	crafting_lists[job].push_back(id)
	return id


func is_improve_task(task):
	return task is Dictionary and task.get('type') == 'improve_item'


func workshop_item(task_id):
	return workshop_items.get(task_id, null)


#What the step the order is on asks for, or nothing once the piece has gone from the bench.
func improve_step_cost(task):
	var item = workshop_items.get(task.get('bench'), null)
	if item == null or task.step >= task.steps.size():
		return null
	return improving().step_cost(item, task.steps[task.step])


#A finished step: the piece takes the new quality, keeping its enchantments and any curse
#(set_quality_level lays them on again), and either goes on to its next step or, after the last
#one, back off the bench.
func finish_improve_step(task_id, character):
	var task = tasks_progresses[task_id]
	var item = workshop_items.get(task_id, null)
	if item == null:
		task.status = 'completed'
		return
	var quality = task.steps[task.step]
	item.set_quality_level(quality)
	task.step += 1
	if character != null:
		globals.emit_signal("work_produced", character.id, task_id, item.icon)
	if task.step < task.steps.size():
		task.progress_limit = improving().step_cost(item, task.steps[task.step]).work
		task.status = 'init'
		return
	task.status = 'completed'
	var person = return_workshop_item(task_id)
	var text = tr("CRAFTPANEL_LOG_IMPROVED") % [item.name, tr("QUALITY" + quality.to_upper())]
	if person != null:
		text += " " + tr("CRAFTPANEL_LOG_BACK_WITH") % person.get_short_name()
	#'work' rather than 'craft': a craft row is the turn's folded report, and a line written into
	#it would be overwritten by the next recipe finished in the same hour
	globals.mansion_activity_log_add('work', text)


#Hands a piece back from the bench. Whoever wore it puts it straight back on when they are here and
#the places it goes on are free; otherwise it goes to storage, joining a stack it now matches.
#Answers the person who took it back, or null.
func return_workshop_item(task_id):
	var item = workshop_items.get(task_id, null)
	if item == null:
		return null
	workshop_items.erase(task_id)
	var task = tasks_progresses.get(task_id, {})
	globals.AddItemToInventory(item, false, false)
	var owner_id = task.get('owner', null)
	if owner_id != null and party_is_loaded() and item.id != null and items.has(item.id):
		var person = characters_pool.get_char_by_id(owner_id)
		if person != null and !person.is_on_quest() and _gear_places_free(person, item):
			person.equip(item)
			if item.owner == person.id:
				return person
	globals.restack_item(item)
	return null


func _gear_places_free(person, item):
	for place in item.slots:
		if person.get_gear(place) != null:
			return false
	return !item.slots.empty()


#Improve orders and the gear on their benches have to agree: an order whose piece is gone has
#nothing to work on, and a piece whose order is gone would never come back.
func settle_workshop():
	for id in tasks_progresses.keys():
		var task = tasks_progresses[id]
		if !is_improve_task(task):
			continue
		if workshop_items.has(id) and has_craft_queue(task.get('job')):
			if !crafting_lists[task.job].has(id):
				crafting_lists[task.job].append(id)
			continue
		for job in crafting_lists:
			crafting_lists[job].erase(id)
		tasks_progresses.erase(id)
	for id in workshop_items.keys():
		if tasks_progresses.has(id):
			continue
		var item = workshop_items[id]
		workshop_items.erase(id)
		globals.AddItemToInventory(item, false, false)


func if_has_crafting_recipe(recipe_id):
	var rdata = Items.recipes[recipe_id]
	for id in crafting_lists[rdata.worktype]:
		var pdata = tasks_progresses[id]
		if pdata.id == recipe_id:
			return true
	return false


func _add_farming_task(res):
	if !tasks_progresses.has('farming_' + res):
		var tdata = tasks.farm_tasks[res]
		tasks_progresses['farming_' + res] = {id = res, progress = 0, progress_limit = 1, type = 'farming', status = 'permanent', job = 'farming'}


func _add_craft_job():
	if !tasks_progresses.has('crafting'):
		tasks_progresses.crafting = {id = 'crafting', status = 'permanent', workers = [], workers_handled = {}, messages = [], location = 'aliron', name = 'TASKCRAFTNAME', descript = 'TASKCRAFTDESCRIPT', icon = "res://assets/images/gui/icon_craft64x64.png", type = 'permanent'}


#Every farm standing on the grounds, counted together. The estate has one farming job and the
#farms are what say how many hands it may take: what comes out of it is decided per person by
#their own produce rules, so there is nothing to tell one farm's output from another's.
func farm_places():
	var grounds = MansionLayout.grounds_floor(mansion_layout)
	if grounds < 0:
		return 0
	var res = 0
	var floor_data = MansionLayout.get_floor(mansion_layout, grounds)
	for slot_code in floor_data.slots:
		var room = MansionLayout.get_room(floor_data, slot_code)
		if room != null and room.type == 'farm':
			res += MansionLayout.slot_capacity(room, 'work')
	return res


#Farming used to be one record called 'farming'; every farm has a room task of its own now,
#and the job code is what they have in common. Screens that used to compare the task id ask
#this instead, so somebody farming still reads as farming wherever they stand.
func is_farming_work(task_id):
	if task_id == 'farming':
		return true
	var task = tasks_progresses.get(task_id, null)
	return task != null and task.get('job', '') == 'farming'


#The farm a new hand should be sent to: the first with a place going, or nothing if the
#estate has no room for another farmer.
func first_free_farm_task():
	var grounds = MansionLayout.grounds_floor(mansion_layout)
	if grounds < 0:
		return null
	var floor_data = MansionLayout.get_floor(mansion_layout, grounds)
	for slot_code in floor_data.slots:
		var room = MansionLayout.get_room(floor_data, slot_code)
		if room == null or room.type != 'farm' or room.task_id == null:
			continue
		var task = tasks_progresses.get(room.task_id, null)
		if task != null and task.workers.size() < int(task.max_workers):
			return room.task_id
	return null


func _add_farm_job():
	if !tasks_progresses.has('farming'):
		tasks_progresses.farming = {id = 'farming', status = 'permanent', workers = [], messages = [], location = 'aliron', type = 'permanent', name = 'TASKPRODUCE', descript = 'TASKPRODUCEDESCRIPT'} 
	#Farming is done in a farm, and each farm holds its own hands in its own room task. This
	#record is what the estate used before there were buildings; it is kept so a save part-way
	#through the change still has somewhere to read its farmers from. No places, so nothing
	#can be put on it again - assign_to_task() refuses a task with none.
	tasks_progresses.farming.max_workers = 0


#Service is worked where its clients are, so every settlement that buys it (variables.service_gold_limits)
#has a task of its own, with its own people and its own purse. The estate's keeps the plain id 'service'
#that saves and the old work panel were written against; the rest are 'service_<settlement>'.
func service_task_id(location):
	if !variables.service_gold_limits.has(location):
		return ''
	return 'service' if location == 'aliron' else 'service_' + location


func is_service_task(task_id):
	return str(task_id) == 'service' or str(task_id).begins_with('service_')


func _add_service_job(location = 'aliron'):
	var task_id = service_task_id(location)
	if task_id == '':
		return ''
	if !tasks_progresses.has(task_id):
		var jobdata = tasks.tasklist.brothel
		var template = {
			id = 'service', 
			status = 'permanent', 
			workers = [], 
			messages = [], 
			location = location, 
			type = 'permanent',
			icon = jobdata.production_icon,
		} 
		for st in ['descript', 'name']:
			template[st] = jobdata[st]
		tasks_progresses[task_id] = template
	if !active_tasks.service.has(task_id):
		active_tasks.service.append(task_id)
	return task_id


func add_recruiting_job_temp(task_template_id, location):
	var id =  check_location_job('recruiting' , location, task_template_id)
	if id == null:
		id = _get_new_task_id()
		var jobdata = tasks.tasklist[task_template_id]
		var template = {
			id = 'recruiting',
			progress = 0,
			progress_limit = jobdata.progress_per_item,
			workers = [],
			max_workers = jobdata.base_workers,
			location = location,
			messages = [],
			icon = jobdata.production_icon,
			status = 'temporal',
			type = 'recruiting',
			job = task_template_id
		}
		for st in ['descript', 'name', 'workstat']:
			template[st] = jobdata[st]
		tasks_progresses[id] = template
		active_tasks.recruiting.push_back(id)
	return id


#"slot" names the building on the estate grounds this job is worked out of. Two mines are two
#jobs, each with its own places and its own loot, because what a mine yields is what that mine
#has been dug out to yield. Everywhere else - a settlement, a dungeon - there is no building
#behind the work and the slot is empty, which is the old one-job-per-material behaviour.
func add_gathering_job_temp(task_template_id, location, slot = ''):
	var jobdata = tasks.tasklist[task_template_id]
	var id = check_location_job('gathering' , location, jobdata.production_item, slot)
	var template
	if id == null:
		id = _get_new_task_id()
		template = {
			id = 'gathering',
			progress = 0,
			progress_limit = jobdata.progress_per_item,
			workers = [],
			max_workers = jobdata.base_workers,
			location = location,
			messages = [],
			icon = Items.materiallist[jobdata.production_item].icon.resource_path,
			status = 'temporal',
			type = 'gather',
			job = jobdata.production_item,
			room_slot = slot
		}
		for st in ['descript', 'name', 'workstat', 'worktool', 'mod']:
			template[st] = jobdata[st]
		tasks_progresses[id] = template
		active_tasks.gathering.push_back(id)
	else:
		template = tasks_progresses[id]
	var locdata = ResourceScripts.world_gen.get_location_from_code(location)
	if locdata.has("category") and locdata.category == 'capital':
		_fix_max_workers(id)
	return id


func add_gathering_res_temp(res, location):
	var id = check_location_job('gathering' , location, res)
	var template
	if id == null:
		id = _get_new_task_id()
		var resdata = Items.materiallist[res]
		template = {
			id = 'gathering',
			progress = 0,
			progress_limit = resdata.progress_per_item,
			workers = [],
			location = location,
			messages = [],
			icon = resdata.icon.resource_path,
			status = 'temporal',
			type = 'gather_simple',
			job = res,
			mod = resdata.workmod
		}
		if resdata.has('tool_type'):
			template.worktool = resdata.tool_type
		for st in ['descript', 'name', 'workstat']:
			template[st] = resdata[st]
		tasks_progresses[id] = template
		active_tasks.gathering.push_back(id)
	else:
		template = tasks_progresses[id]
	var locdata = ResourceScripts.world_gen.get_location_from_code(location)
	template.max_workers = locdata.gather_resources[res]
	return id


func add_gathering_limited_job_temp(res, location):
	var id = check_location_job('gathering' , location, res) 
	if id == null:
		id = _get_new_task_id()
		var resdata = Items.materiallist[res]
		var template = {
			id = 'gathering',
			progress = 0,
			progress_limit = resdata.progress_per_item,
			workers = [],
			location = location,
			messages = [],
			icon = resdata.icon.resource_path,
			status = 'temporal',
			type = 'gather_limited',
			job = res,
			mod = resdata.workmod
		}
		if resdata.has('tool_type'):
			template.worktool = resdata.tool_type
		for st in ['descript', 'name', 'workstat']:
			template[st] = resdata[st]
		tasks_progresses[id] = template
		active_tasks.gathering.push_back(id)
	return id


func add_special_job(effect):
	var id = _get_new_task_id()
	var template = {
		id = 'special',
		progress = 0,
		workers = [],
		location = effect.location,
		messages = [],
		args = [],
		status = 'active',
		type = 'special',
	}
	var template2 = tasks.tasklist.special
	var template3 = {}
	if effect.has('template'):
		template3 = tasks.tasklist[effect.template]
	#threshold
	template.progress_limit = template2.progress_per_item
	if template3.has('progress_per_item'):
		template.progress_limit = template3.progress_per_item
	if effect.has('amount'):
		template.progress_limit = effect.amount
	#args
	if effect.has('args'):
		template.args = effect.args.duplicate(true)
	elif template3.has('args'):
		template.args = template3.args.duplicate(true)
	elif template2.has('args'):
		template.args = template2.args.duplicate(true)
	#desc name icon
	for st in ['descript', 'name', 'icon']:
		template[st] = ""
		if template2.has(st):
			template[st] = template2[st]
		if template3.has(st):
			template[st] = template3[st]
		if effect.has(st):
			template[st] = effect[st]
	#max_workers
	template.max_workers = template2.base_workers
	if template3.has('base_workers'):
		template.max_workers = template3.base_workers
	if effect.has('max_workers'):
		template.max_workers = effect.max_workers
	#function workstat
	for st in ['function', 'workstat']:
		if template2.has(st):
			template[st] = template2[st]
		if template3.has(st):
			template[st] = template3[st]
		if effect.has(st):
			template[st] = effect[st]
	tasks_progresses[id] = template
	active_tasks.special.push_back(id)


#tasks main
func tick(managed = false):
	if managed: #always a coroutine when managed, so the caller can yield on it
		yield(globals.get_tree(), 'idle_frame')
	tasks_cleanup()
	process_gathering()
	process_farm()
	process_craft(true)
	process_craft(false)
	process_rooms()
	for t_id in active_tasks.recruiting.duplicate():
		_process_recruit_task(t_id)
	for t_id in active_tasks.special.duplicate():
		_process_spec_task(t_id)

	if managed:
		yield(process_service(true), 'completed')
	else:
		process_service()
	tasks_cleanup()


func _fix_max_workers(t_id):
	if !tasks_progresses.has(t_id):
		print("ERROR - no progress for task %s" % t_id)
		return
	var tprogress = tasks_progresses[t_id]
	if tprogress.type == 'gather':
		var jobdata = tasks.tasklist[tasks.find_task_for_res(tprogress.job)]
		#The estate's own gathering is worked out of a building on the grounds now: the
		#building's places are the job's places, and with no building there is no job at all.
		#The 'resource_gather_*' upgrades that used to say this are retired, their levels
		#handed to the buildings by convert_gather_upgrades().
		if jobdata.has('room_type'):
			tprogress.max_workers = gather_places(jobdata.room_type,
				str(tprogress.get('room_slot', '')))
		elif jobdata.has('upgrade_code') and jobdata.has('workers_per_upgrade') and jobdata.has('base_workers'):
			var upgrade_level = findupgradelevel(jobdata.upgrade_code)
			tprogress.max_workers = jobdata.base_workers + jobdata.workers_per_upgrade * upgrade_level


#A piece of work is known by where it is and what it makes - and, when a building on the estate
#grounds is what makes it, by which building. Without that last part two mines would find each
#other's job and collapse into one.
#Every place with a quest standing on it that nobody has been put on. Two screens ask this -
#the Local tasks button and the navigation strip - so it is answered here, where the tasks
#live, rather than counted twice from two different ideas of what a quest is.
func unstaffed_quest_locations():
	var res = {}
	for task_id in active_tasks.special:
		if !tasks_progresses.has(task_id):
			continue
		var task = tasks_progresses[task_id]
		if !task.has('workers') or !task.workers.empty():
			continue
		var where = str(task.get('location', ''))
		if where != '':
			res[where] = true
	return res


func check_location_job(type, location, job, slot = ''):
	for t_id in active_tasks[type]:
		if tasks_progresses.has(t_id):
			var pdata = tasks_progresses[t_id]
			if pdata.location == location and pdata.job == job 					and str(pdata.get('room_slot', '')) == str(slot):
				return t_id
		else:
			print("ERROR - no progress for %s task %s" % [type, t_id])
	return null


#How much of what a crafting task makes the estate already holds - what its cap_up/cap_low are
#measured against. A recipe is not always named after its product: 'ancientwood' makes
#'woodancient', 'petsuit' makes 'pet_suit'. The task carries the recipe code, so the product has
#to be read off the recipe rather than assumed to be the same word. Indexing materials by the
#recipe code crashed on the one material recipe that differs; the three item ones counted zero
#for ever, so their caps never came off.
func crafted_amount(pdata):
	var recipe = Items.recipes.get(pdata.id, null)
	var product = pdata.id if recipe == null else recipe.resultitem
	#items and materials share one queue, so the order's job no longer says which it makes
	var is_material = Items.materiallist.has(product) if recipe == null else (recipe.resultitemtype == 'material')
	if is_material:
		return int(materials.get(product, 0))
	return get_item_amount(product)


#A stocked order starts again once the store is down to its lower number, not under it: a bottom
#of 0 never restarted once the stock was used up. Below the top as well, or an old order with
#equal limits would restart the moment it stopped.
func keep_order_restarts(pdata):
	var have = crafted_amount(pdata)
	return have <= pdata.cap_low and have < pdata.cap_up


func _active_task_find(list):
	for id in list:
		if tasks_progresses.has(id):
			var pdata = tasks_progresses[id]
			# Leave paid materials and progress intact until the next season.
			if !Items.recipe_in_season(pdata.id):
				continue
			if pdata.status == 'active' and pdata.has('cap_up'):
				if crafted_amount(pdata) >= pdata.cap_up:
					pdata.status = 'stopped'
			if pdata.status == 'stopped' and keep_order_restarts(pdata):
				pdata.status = 'init'
			if pdata.status in ['init', 'no_resources']:
				if check_recipe_amount(pdata) > 0:
					spend_resources(id)
					pdata.status = 'active'
				else:
					pdata.status = 'no_resources'
			if pdata.status == 'active':
				return id
		else:
			print("ERROR: task_id %s not found" % id)
	return null


#True once the household is made of characters rather than of the dictionaries a save holds.
#globals.LoadGame runs game_res.fix_serialization() before game_party's, so everything this
#file repairs on load happens while the party is still raw JSON - see seat_farm_workers(),
#which turns back for the same reason. One entry answers for all of them: fix_serialization()
#converts the whole household in one pass. An empty household is nobody to be wrong about.
func party_is_loaded():
	if ResourceScripts.game_party == null or !(ResourceScripts.game_party.characters is Dictionary):
		return false
	for id in ResourceScripts.game_party.characters:
		return ResourceScripts.game_party.characters[id] is Object
	return true


func clean_task(id):
	var val = tasks_progresses[id]
	#Releasing a worker means telling them to leave the task, and a dictionary cannot be told
	#anything - it crashed on the call. Erasing the record out from under them instead would
	#leave somebody working a job that is no longer there, so the whole task is left standing:
	#game_party.fix_serialization_postload() calls ensure_mansion_layout() again once everybody
	#is a character, and the sweep that wanted this task gone runs then with someone to tell.
	if val.get('workers', null) is Array and !val.workers.empty() and !party_is_loaded():
		return
	var was_on_screen = false
	if val.has('workers'):
		was_on_screen = !val.workers.empty()
		for ch_id in val.workers.duplicate():
			var tchar = characters_pool.get_char_by_id(ch_id)
			#an id with nobody behind it is dropped where it lies - see drop_gone_workers()
			if tchar == null:
				val.workers.erase(ch_id)
				continue
			tchar.remove_from_task()
	match val.type:
		'progress_item':
			crafting_lists[val.job].erase(id)
			was_on_screen = true #craft orders are listed whether or not anyone is on them
		'improve_item':
			crafting_lists[val.job].erase(id)
			was_on_screen = true
			#an order taken off before its last step gives its piece back as it now stands
			return_workshop_item(id)
	if active_tasks.has(val.id):
		active_tasks[val.id].erase(id)
	tasks_progresses.erase(id)
	#An unstaffed task changed nobody's work and was never drawn - every section of the task
	#info panel skips tasks with an empty worker list. Staying quiet for those is what keeps
	#opening a job panel from costing a full slave list rebuild per scaffolding task.
	if was_on_screen:
		globals.emit_signal("task_removed")


func tasks_cleanup():
	for id in tasks_progresses.keys().duplicate():
		var val = tasks_progresses[id]
		if val.status == 'temporal':
			if val.has('workers') and !val.workers.empty():
				val.status = 'active'
		if val.status in ['completed', 'temporal']:
			clean_task(id)


#Temporal tasks are scaffolding: the job and location panels create one per selectable job
#so their buttons have something to bind to. Whatever the player staffed becomes a real
#task, the rest are dead weight. Dropping them when the panel closes keeps a dozen throwaway
#tasks from riding along to the next turn and being culled in the middle of the tick.
#Same rules as the temporal half of tasks_cleanup, without touching completed tasks.
func drop_unused_temp_tasks():
	for id in tasks_progresses.keys().duplicate():
		var val = tasks_progresses[id]
		if val.status != 'temporal':
			continue
		if val.has('workers') and !val.workers.empty():
			val.status = 'active'
			continue
		clean_task(id)


#`types` narrows the sweep to certain task types: declaring a location cleared drops the story
#tasks standing on it right away, while the gathering it still offers lives until it is removed.
func remove_tasks_for_location(location, types = null):
	for id in tasks_progresses.keys().duplicate():
		var val = tasks_progresses[id]
		if val.has("location") and val.location == location:
			if types != null and !(val.type in types):
				continue
			clean_task(id)


func has_special_tasks_at(location):
	for id in active_tasks.special:
		if !tasks_progresses.has(id):
			continue
		if tasks_progresses[id].get('location', '') == location:
			return true
	return false


func find_task_for_quest(q_id):
	for task_id in active_tasks.special:
		var task = tasks_progresses[task_id]
		for dir in task.args: #all special tasks have args
			if dir.code != 'finish_worktask':
				continue
			#ids of slave's quests are floats for now
			if typeof(dir.value) == typeof(q_id) and dir.value == q_id:
				return task_id
	return null


func remove_quest_task(q_id):
	var task = find_task_for_quest(q_id)
	if task != null:
		clean_task(task)
		globals.emit_signal("task_removed")


func process_gathering():
	for t_id in active_tasks.gathering:
		if !tasks_progresses.has(t_id):
			print("ERROR - no progress for recruiting task %s" % t_id)
			active_tasks.gathering.erase(t_id)
			continue
		
		var tprogress = tasks_progresses[t_id]
		var worker_lookup = {}
		for worker_id in tprogress.workers:
			worker_lookup[worker_id] = true
		var task_code = null
		if !tprogress.type in ['gather_limited', 'gather_simple']:
			task_code = tasks.find_task_for_res(tprogress.job)
		for ch_id in ResourceScripts.game_party.character_order:
			if !worker_lookup.has(ch_id):
				continue
			var character = characters_pool.get_char_by_id(ch_id)
			if tprogress.status == 'completed':
				character.rest_tick()
			else:
				var val = 0
				if tprogress.type in ['gather_limited', 'gather_simple']:
					val = character.get_progress_resource(tprogress.job, true)
				else:
					val = character.get_job_value(task_code, true)
				_add_gather_value(t_id, tprogress, val, character)
				character.work_tick_values(tprogress.workstat)
				if tprogress.status == 'completed':
					globals.text_log_add('char', character.get_short_name() + ": " + "No more resources to gather.")


#Anyone left on the estate-wide record from before the farms were buildings. process_rooms()
#is what works the farms themselves.
func process_farm():
	_add_farm_job()
	_farm_tick(tasks_progresses.farming.workers)


#What a turn on a farm is worth. The building decides nothing here: what somebody gives is
#decided by their own body and the rules set on them.
func _farm_tick(workers):
	for ch_id in ResourceScripts.game_party.character_order:
		if !(ch_id in workers):
			continue
		var character = characters_pool.get_char_by_id(ch_id)
		if character == null:
			continue
		for res in character.get_farming_rules():
			_add_farming_value(res, character.get_progress_farm(res), character)


func process_service(managed = false):
	if managed: #always a coroutine when managed, so the caller can yield on it
		yield(globals.get_tree(), 'idle_frame')
	_add_service_job()
	var slice = OS.get_ticks_msec()
	var worker_lookup = {}
	for task_id in active_tasks.service:
		if !tasks_progresses.has(task_id):
			continue
		for worker_id in tasks_progresses[task_id].workers:
			worker_lookup[worker_id] = true
	#iterate a copy: a character dying mid-turn erases itself from character_order, and with
	#the tick spread over frames a deferred cleanup can land in the middle of this loop
	for ch_id in ResourceScripts.game_party.character_order.duplicate():
		if !worker_lookup.has(ch_id):
			continue
		var character = characters_pool.get_char_by_id(ch_id)
		if character == null or !character.is_active:
			continue
		character.select_brothel_activity()
		if managed and OS.get_ticks_msec() - slice >= variables.turn_frame_budget_msec:
			yield(globals.get_tree(), 'idle_frame')
			slice = OS.get_ticks_msec()


func _apply_craft_overflow(character, value, preferred_job, joborder):
	#Work left over keeps to the craft type it was started in first, but any unused work units
	#must fall through to the character's other enabled types instead of disappearing.
	var jobs = joborder.duplicate()
	jobs.erase(preferred_job)
	jobs.push_front(preferred_job)
	for job in jobs:
		if value <= 0:
			break
		if !has_craft_queue(job):
			continue
		var curupgrade = _active_task_find(crafting_lists[job])
		value = _add_craft_value(curupgrade, value, character)
	return value


func process_craft(firstpass = true):
	_add_craft_job()
	var currenttask = tasks_progresses.crafting
	for ch_id in ResourceScripts.game_party.character_order:
		if !(ch_id in currenttask.workers):
			continue
		var character = characters_pool.get_char_by_id(ch_id)
		#Both passes reach into the same queues - one per craft type, items and materials
		#together. What the character's two orders still decide is which types they work and in
		#what order: the item order picks a piece of work and records what it cost, the material
		#order spreads the remainder.
		var joborder = character.get_job_order(!firstpass)
		if firstpass:
			for job in joborder:
				var value = character.get_job_value(job, true) 
				#Raising a room rides in the item order but is not made from a recipe queue -
				#it has one list of its own and its own way of being worked at. It travelled
				#with the items when they were the second pass, and it travels with them now
				#that they are the first: 'building_item' is not a queue and never was.
				if job == 'building':
					var built = _active_task_find(crafting_lists[job])
					if _add_build_value(built, value, character):
						#marked as dealt with, with nothing left over: a builder's spare work
						#does not spill into the recipe queues, which is how this always ran
						currenttask.workers_handled[ch_id] = {job = job, value = 0}
						character.work_tick_values(tasks_progresses[built].workstat)
						break
					continue
				var curupgrade = _active_task_find(crafting_lists[job])
				var new_value = _add_craft_value(curupgrade, value, character)
				if new_value != value:
					var pdata = tasks_progresses[curupgrade]
					currenttask.workers_handled[ch_id] = {job = job, value = new_value}
					character.work_tick_values(pdata.workstat)
					break
		else:
			if currenttask.workers_handled.has(ch_id):
				var handled = currenttask.workers_handled[ch_id]
				_apply_craft_overflow(character, handled.value, handled.job, joborder)
			else:
				var applied = false
				#nothing in the item order took them, so the material order is what is left to try
				for job in joborder:
					var value = character.get_job_value(job, true)
					var curupgrade = _active_task_find(crafting_lists[job])
					var new_value = _add_craft_value(curupgrade, value, character)
					if new_value < value:
						var pdata = tasks_progresses[curupgrade]
						character.work_tick_values(pdata.workstat)
						applied = true
						break
				if !applied:
					globals.text_log_add('work', character.get_short_name() + ": No available craft task.")
					character.rest_tick()
	if !firstpass:
		currenttask.workers_handled.clear()


#Work rooms own a task each, so neither process_craft (which walks only
#tasks_progresses.crafting.workers) nor process_gathering (which walks only
#active_tasks.gathering) would ever see their workers - without this pass a character
#placed in a forge would simply stand idle all turn. The room decides who works and which
#discipline they practise; the shared recipe queues still decide which recipe, exactly as
#they do for the crafting task.
func process_rooms():
	sync_room_tasks()
	for entry in MansionLayout.each_room(mansion_layout):
		var room = entry.room
		if room.task_id == null or !tasks_progresses.has(room.task_id):
			continue
		var tprogress = tasks_progresses[room.task_id]
		if tprogress.workers.empty():
			continue
		#Rooms that train rather than make: their "job" is not a discipline and there is no
		#recipe queue behind it, so _spend_room_work would index crafting_lists on a key that
		#does not exist. See process_practice_room().
		if RoomTypes.has_tag(room.type, 'practice'):
			process_practice_room(room, tprogress)
			continue
		#A farm makes nothing of its own either: it is somewhere for people to be worked for
		#what their bodies give, and there is no recipe queue behind that.
		if RoomTypes.has_tag(room.type, 'farm'):
			_farm_tick(tprogress.workers)
			for ch_id in tprogress.workers.duplicate():
				var farmhand = characters_pool.get_char_by_id(ch_id)
				if farmhand != null:
					farmhand.work_tick_values(tprogress.workstat)
			continue
		#the clerk keeps the books rather than making anything; what their sitting there is
		#worth is decided at the moment a delivery arrives, in gain_material()
		if RoomTypes.has_tag(room.type, 'storage'):
			for ch_id in tprogress.workers.duplicate():
				var clerk = characters_pool.get_char_by_id(ch_id)
				if clerk != null:
					clerk.work_tick_values('wits')
			continue
		#nor does the ritual room: its workers prepare the circle for the next flesh rite
		if RoomTypes.has_tag(room.type, 'ritual'):
			prepare_rites(room, tprogress.workers)
			continue
		#per-room modifier, so "better tools" really does apply to this room only
		var modifier = MansionLayout.craft_modifier(room)
		for ch_id in tprogress.workers.duplicate():
			var character = characters_pool.get_char_by_id(ch_id)
			if character == null:
				continue
			var value = character.get_job_value(tprogress.job, true) * modifier
			if _spend_room_work(tprogress.job, value, character):
				character.work_tick_values(tprogress.workstat)
			else:
				globals.text_log_add('work', character.get_short_name() + ": No available craft task.")
				character.rest_tick()


	process_room_builds()


#A turn in the practice room. Whoever stands here either drills the stat the room is set to,
#or - with a tutor present and a trait picked - works that trait out of themselves instead.
#
#The prize is deliberately not scaled by the character: CharacterClass.add_stat() already
#thins basic-stat gains as they climb (ch_stats.get_stat_gain_rate), so a flat 3..5 here
#lands as a real difference low down and a small one near the cap, which is the point.
func process_practice_room(room, tprogress):
	var trainer = practice_trainer(room)
	#a tutor is worth half again, and is the only way a trait is worked out at all
	var tutored = trainer != null
	for ch_id in tprogress.workers.duplicate():
		var character = characters_pool.get_char_by_id(ch_id)
		if character == null:
			continue
		#The tutor is not their own pupil, but the turn teaches them something all the same.
		character.add_stat('base_exp', globals.rng.randi_range(3, 4))
		if character.id == room.practice.trainer:
			continue
		if tutored and room.practice.target == PRACTICE_CORRECT:
			advance_practice_trait(character)
			continue
		var value = globals.rng.randi_range(3, 5)
		if tutored:
			value = round(value * 1.5)
		character.add_stat(room.practice.stat, value)
		character.work_tick_values(room.practice.stat)


#Who is tutoring in this room, or null. A trainer who has left the household, lost the knack
#or simply is not standing in the room any more tutors nobody.
func practice_trainer(room):
	if room.practice.trainer == null:
		return null
	if MansionLayout.upgrade_level(room, 'tutoring_area') <= 0:
		return null
	var person = characters_pool.get_char_by_id(room.practice.trainer)
	if person == null or !person.check_trait('trainer'):
		return null
	if room.task_id == null or !tasks_progresses.has(room.task_id):
		return null
	if !tasks_progresses[room.task_id].workers.has(room.practice.trainer):
		return null
	return person


#What the room is set to when it is mending manners rather than drilling a stat. Not a trait
#code: each pupil is worked on their own first bad habit, so the room names the work, not the
#habit.
const PRACTICE_CORRECT = 'correct'


#A turn spent unlearning something rather than learning something. Each pupil carries their own
#progress, so nobody loses ground by being moved out of the room and back in, and two of them
#do not share one bar between them.
func advance_practice_trait(character):
	var code = character.first_negative_trait()
	if code == null:
		return
	character.work_tick_values('wits')
	#the same work as before, counted out of a hundred so it can be shown on the trait itself
	var step = (character.get_stat('wits') / 20.0 + 1.0) 		* 100.0 / MansionLayout.PRACTICE_TRAIT_PROGRESS
	if !character.add_trait_correction(code, step):
		return
	character.clear_trait_correction(code)
	if character.check_trait(code):
		character.remove_trait(code)
		#remove_trait only marks the rebuild as needed; check_trait reads the rebuilt list,
		#which still holds the trait until something forces it. Without this the habit is
		#gone from storage but still shown on the character until the cache happens to be
		#dirtied by something else - reading a stat is what forces it.
		character.get_stat('physics')
		globals.mansion_activity_log_add('work',
			tr("MANSIONVIEW_TRAITREMOVED") % [character.get_short_name(),
				tr(Traitdata.traits[code].name) if Traitdata.traits.has(code) else code])


#Whether somebody put a turn into a job of fixed length. Not "how much are they worth" - that
#is the question a fixed job exists to avoid - only whether they are here and willing: not away,
#not laid up, and somebody who works at all.
func can_work_fixed(character):
	if character == null or !character.is_worker():
		return false
	if character.is_on_quest() or character.is_unavaliable():
		return false
	return true


#Raising a room, clearing out a derelict one and upgrading one all run through here. The
#existing building queue only ever advances its own head, so per-room scaffolding needs
#its own accounting - which is also what lets several rooms go up at once.
func process_room_builds():
	for entry in MansionLayout.each_build(mansion_layout):
		var build = entry.build
		if !tasks_progresses.has(build.task_id):
			continue
		var tprogress = tasks_progresses[build.task_id]
		var finished = false
		#Clearing a room is measured in turns rather than in work units. What a worker is worth
		#is not asked at all - that figure is made of their stats and their tools, and this job
		#is meant to take the turns it takes whoever does it. A second pair of hands does not
		#make it quicker either. They still put the turn in and still learn from it.
		var fixed = build.get('fixed', false)
		var worked = false
		for ch_id in tprogress.workers.duplicate():
			var character = characters_pool.get_char_by_id(ch_id)
			if character == null:
				continue
			if fixed:
				if !can_work_fixed(character):
					character.rest_tick()
					continue
				character.work_tick_values(tprogress.workstat)
				worked = true
				continue
			var value = character.get_job_value('building', true)
			if value <= 0:
				character.rest_tick()
				continue
			character.work_tick_values(tprogress.workstat)
			if MansionLayout.advance_build(build, value):
				finished = true
				break
		if fixed and worked:
			finished = MansionLayout.advance_build(build, 1.0)
		if !finished:
			continue
		#read before completing: finishing is what clears the build record away
		var done_text = finished_build_text(build)
		var was_repair = build.kind == 'repair'
		var was_upgrade = build.kind == 'upgrade'
		var task_id = MansionLayout.complete_build(mansion_layout, entry.floor, entry.slot)
		if was_repair:
			claim_rubble_find(entry.floor, entry.slot)
		#The only moment a room can have run out of things to buy. Asked after the build is
		#completed, since that is what writes the new level onto the room.
		if was_upgrade:
			input_handler.achievements.check_room_achimnts()
		globals.mansion_activity_log_add('build', done_text)
		if task_id != null and tasks_progresses.has(task_id):
			clean_task(task_id)
		rooms_changed()
		#a finished room needs its work task before anyone can be put in it, and the sync
		#at the top of process_rooms() has already been and gone by now
		sync_room_tasks()
		globals.emit_signal("task_removed")


#The craft type's one queue from the top, through the same helpers process_craft uses.
#_add_craft_value returns the work it could not spend, so nothing was done when it hands
#the whole value back.
func _spend_room_work(job, value, character):
	var left = _add_craft_value(_active_task_find(crafting_lists[job]), value, character)
	return left < value


#What a craft room counts as, on the scale recipes are written against. The old global
#'forge'/'tailor'/'alchemy' upgrades had three levels; a room has itself and two levels of
#Better Tools, so they line up one for one: built is 1, and each level of tools is another.
#What this room is actually working on this turn: the head of its trade's queue. Asked in the
#same order the work itself takes, so the room cannot say one thing and make another.
func room_current_craft(room):
	if room == null:
		return null
	var job = RoomTypes.get_work_job(room.type)
	if !has_craft_queue(job):
		return null
	return _active_task_find(crafting_lists[job])


#Whether a job takes recipe orders: a craft type, with its queue in crafting_lists. 'building'
#has a list there too, but of upgrades, and the jobs that only name a room have none.
func has_craft_queue(job):
	return job is String and job != 'building' and crafting_lists.has(job)


#The name of what a queued recipe makes, for the screens that show it.
func craft_result_name(task_id):
	if task_id == null or !tasks_progresses.has(task_id):
		return ""
	if is_improve_task(tasks_progresses[task_id]):
		var piece = workshop_items.get(task_id, null)
		return piece.name if piece != null else ""
	var recipe = Items.recipes.get(tasks_progresses[task_id].id, null)
	if recipe == null:
		return ""
	if Items.materiallist.has(recipe.resultitem):
		return tr(Items.materiallist[recipe.resultitem].name)
	if Items.itemlist.has(recipe.resultitem):
		return tr(Items.itemlist[recipe.resultitem].name)
	return ""


#The picture of what a queued recipe makes. Item icons are sometimes a path and sometimes a
#loaded texture, so both are answered as a texture.
func craft_result_icon(task_id):
	if task_id == null or !tasks_progresses.has(task_id):
		return null
	if is_improve_task(tasks_progresses[task_id]):
		var piece = workshop_items.get(task_id, null)
		if piece == null or piece.icon == null:
			return null
		return load(piece.icon) if piece.icon is String else piece.icon
	var recipe = Items.recipes.get(tasks_progresses[task_id].id, null)
	if recipe == null:
		return null
	var data = null
	if Items.materiallist.has(recipe.resultitem):
		data = Items.materiallist[recipe.resultitem]
	elif Items.itemlist.has(recipe.resultitem):
		data = Items.itemlist[recipe.resultitem]
	if data == null or data.get('icon', null) == null:
		return null
	return load(data.icon) if data.icon is String else data.icon


#How many rooms of this kind the estate has - what questlines ask through has_mansion_room.
#A bath is not a room any more: that is has_bath().
func count_rooms(room_type):
	return MansionLayout.count_rooms_of_type(mansion_layout, room_type)


#How good a workshop of this kind the estate has - the best one, not the first one built.
#Crafting is global: a recipe asks whether the household can make the thing at all, and one
#well-equipped forge is enough however many plain ones stand beside it. Reading the first room
#found meant a forge raised early answered for every forge after it, so improving the second
#one bought nothing. Craft rooms are not unique, unlike the gathering buildings above.
#
#Expansion is what opens the higher tiers, not Tools. Tools is work speed in the room that has
#it and nothing else - see MansionLayout.craft_modifier(). Both ladders are two levels, so a
#room answers 1 for standing at all and 3 fully expanded, which is the range the recipes ask.
func craft_room_level(room_type):
	var best = MansionLayout.best_upgrade_level(mansion_layout, room_type, 'craft_expansion')
	if best < 0:
		return 0
	return 1 + best


#Does the estate have one room of this kind with nothing left to buy in it? The best room
#answers, the same way craft_room_level() lets the best forge answer for every forge - the
#question is whether the household has finished such a place, not whether every one of them
#is finished. What the achievements ask.
func has_fully_upgraded_room(room_type):
	for entry in MansionLayout.each_room(mansion_layout):
		if entry.room.type == room_type and MansionLayout.all_upgrades_maxed(entry.room):
			return true
	return false


#Whether the ritual room has its Flesh Rites circle, which is what opens the body rites on the
#mansion - see src/core/body_rites.gd.
func has_body_rites():
	return flesh_rites_level() > 0


#How far the ritual room's Flesh Rites is built, 0 without the room. The first level opens the rites; the
#second opens the body upgrades as well (body_rites.upgrades_unlocked).
func flesh_rites_level():
	var circle = MansionLayout.first_room_of_type(mansion_layout, 'ritual_room')
	if circle == null:
		return 0
	return MansionLayout.upgrade_level(circle, 'flesh_rites')


func map_table_level():
	var office = MansionLayout.first_room_of_type(mansion_layout, 'masters_office')
	if office == null:
		return 0
	return MansionLayout.upgrade_level(office, 'map_table')


#The ritual room's preparation for the next flesh rite, kept on the room as 'preparation': its workers
#raise it a turn at a time (prepare_rites), the body rites need it full, and any rite performed spends
#all of it (src/core/body_rites.gd).
const RITE_PREPARATION_FULL = 100.0


func rite_preparation():
	var circle = MansionLayout.first_room_of_type(mansion_layout, 'ritual_room')
	if circle == null:
		return 0.0
	return float(circle.get('preparation', 0.0))


func rite_prepared():
	return rite_preparation() >= RITE_PREPARATION_FULL


func spend_rite_preparation():
	var circle = MansionLayout.first_room_of_type(mansion_layout, 'ritual_room')
	if circle != null:
		circle.preparation = 0.0


#What one person working in the circle adds to its preparation in a turn.
func rite_preparation_per_turn(person):
	return 10.0 + float(person.get_stat('wits')) / 4.0


#A turn in the ritual room: each worker adds rite_preparation_per_turn() until the preparation is full.
#Once it is there is nothing to do, and they rest rather than spend themselves on a ready circle.
func prepare_rites(room, workers):
	var preparation = float(room.get('preparation', 0.0))
	var was_ready = preparation >= RITE_PREPARATION_FULL
	for ch_id in workers.duplicate():
		var worker = characters_pool.get_char_by_id(ch_id)
		if worker == null:
			continue
		if preparation >= RITE_PREPARATION_FULL:
			worker.rest_tick()
			continue
		preparation = min(RITE_PREPARATION_FULL, preparation + rite_preparation_per_turn(worker))
		worker.work_tick_values('wits')
	room.preparation = preparation
	#the turn the circle fills goes in the activity log: the room card is rarely open when it happens
	if !was_ready and preparation >= RITE_PREPARATION_FULL:
		globals.mansion_activity_log_add('work', tr("MANSION_ACTIVITY_RITES_PREPARED"))


func _process_spec_task(id):
	if !tasks_progresses.has(id):
		print("ERROR - no progress for special task %s" % id)
		active_tasks.special.erase(id)
		return
	var tprogress = tasks_progresses[id]
	for ch_id in tprogress.workers:
		var tchar = characters_pool.get_char_by_id(ch_id)
		if tprogress.status == 'active':
			tprogress.progress += tchar.special_tick(tprogress)
			if tprogress.progress >= tprogress.progress_limit:
				tprogress.status = 'completed'
				globals.common_effects(tprogress.args)
				globals.emit_signal("work_produced", tchar.id, id, tprogress.icon)
				globals.mansion_activity_log_add("quest_task", tr("MANSION_ACTIVITY_QUEST_TASK_COMPLETE") % [tchar.get_short_name(), tr(tprogress.name)])
				input_handler.PlaySound("ding")
		else:
			tchar.rest_tick()


func _process_recruit_task(id):
	if !tasks_progresses.has(id):
		print("ERROR - no progress for recruiting task %s" % id)
		active_tasks.recruiting.erase(id)
		return
	var tprogress = tasks_progresses[id]
	for ch_id in tprogress.workers:
		var tchar = characters_pool.get_char_by_id(ch_id)
		tprogress.progress += tchar.recruit_tick(tprogress)
		while tprogress.progress >= tprogress.progress_limit:
			tprogress.progress -= tprogress.progress_limit
			var found_character = globals.roll_hirelings(tprogress.location, tchar)
			globals.emit_signal("work_produced", tchar.id, id, tprogress.icon)
			var location_data = ResourceScripts.world_gen.get_location_from_code(tprogress.location)
			globals.mansion_activity_log_add("character_found", tr("MANSION_ACTIVITY_CHARACTER_FOUND") % [
				tchar.get_short_name(),
				found_character.get_short_name(),
				tr(location_data.name),
			])
			input_handler.PlaySound("ding")


func _add_build_value(curupgrade, value, character, tres = false):
	if curupgrade == null:
		return tres
	else:
		if !tasks_progresses.has(curupgrade):
			_add_upgrade_task(curupgrade)
		var tprogress = tasks_progresses[curupgrade]
		tprogress.progress += value
		#a retired upgrade cannot be finished, and the sweep on load takes it out of the queue -
		#this is the belt to that braces, since nothing here could describe it either
		if !upgradedata.upgradelist.has(curupgrade):
			crafting_lists.building.erase(curupgrade)
			return false
		var tdata = upgradedata.upgradelist[curupgrade]
		if tprogress.progress >= tprogress.progress_limit:
			var newval = tprogress.progress - tprogress.progress_limit
			level_up_upgrade(curupgrade)
			globals.emit_signal("work_produced", character.id, curupgrade, "res://assets/Textures_v2/MANSION/icon_upgrade_64.png")
			
			if tdata.levels[int(tprogress.level)].has('tax'):
				tax += tdata.levels[int(tprogress.level)].tax
			
			input_handler.emit_signal("UpgradeUnlocked", upgradedata.upgradelist[curupgrade])
			globals.mansion_activity_log_add("upgrade", tr("MANSION_ACTIVITY_UPGRADE_COMPLETE") % [character.get_short_name(), tr(tdata.name)])
			tprogress.status = 'completed'
			curupgrade = _active_task_find(crafting_lists.building)
			return _add_build_value(curupgrade, newval, character, true)
		return true


func _add_craft_value(curupgrade, value, character): 
	if curupgrade == null:
		return value
	elif !tasks_progresses.has(curupgrade):
		print ("ERROR: no progress record for crafting task %s" % curupgrade)
		return value
	else:
		var tprogress = tasks_progresses[curupgrade]
		if is_improve_task(tprogress):
			return _add_improve_value(curupgrade, value, character)
		#batch limits, as we can't use recursion for crafting items (proved before)
		var limit1 = 0 #how much can be crafted
		if value >= tprogress.progress_limit - tprogress.progress:
			limit1 = int(floor((value + tprogress.progress) / tprogress.progress_limit))
		var limit2 = 1 + check_recipe_amount(tprogress) #how much can be paid for, current crafting item is always paid for
		var limit3 = 9999 #upper limit
		if tprogress.has('repeat'):
			limit3 = tprogress.repeat
		elif tprogress.has('cap_up'):
			var amount = crafted_amount(tprogress)
			limit3 = int(tprogress.cap_up - amount - 1) / int(tprogress.resultamount) + 1
			if limit3 < 0:
				limit3 = 0
		
		var limit = limit1 #actual crafted number
		if limit > limit2:
			limit = limit2
		if limit > limit3:
			limit = limit3
		
		if limit > 0:
			for i in range(limit):
				make_item(curupgrade, character) #fix
			spend_resources(curupgrade, limit - 1)
			if tprogress.has('repeat'):
				tprogress.repeat -= limit
			value -= limit * tprogress.progress_limit - tprogress.progress
			tprogress.progress = 0
		else:
			tprogress.progress += value
		
		#hard limits
		if limit == limit3: #hard state -> stopped/complteted
			if tprogress.has('repeat'):
				tprogress.status = 'completed'
			else:
				tprogress.status = 'stopped'
			if value > 0:
				curupgrade = _active_task_find(crafting_lists[tprogress.job])
				return _add_craft_value(curupgrade, value, character)
			else:
				return 0
		elif limit == limit2: #hard state -> init
			tprogress.status = 'init'
			if value > 0:
				curupgrade = _active_task_find(crafting_lists[tprogress.job])
				return _add_craft_value(curupgrade, value, character)
			else:
				return 0
		else: #soft limit = limit1
			if limit > 0:
				if value > 0:
					spend_resources(curupgrade) #possible, as limit2 > limit
					tprogress.progress = value
				else:
					tprogress.status = 'init' #next item not started and not paid for
			return 0


#Work put into an improve order. Its steps differ in price, so unlike a recipe it is never worked
#several at once: a step that finishes hands the rest of the work on, and the next step is paid
#for by _active_task_find like any run that has not started.
func _add_improve_value(task_id, value, character):
	var tprogress = tasks_progresses[task_id]
	var need = tprogress.progress_limit - tprogress.progress
	if value < need:
		tprogress.progress += value
		return 0
	value -= need
	tprogress.progress = 0
	finish_improve_step(task_id, character)
	if value <= 0:
		return 0
	return _add_craft_value(_active_task_find(crafting_lists[tprogress.job]), value, character)


func _add_gather_value(task_id, tprogress, value, character):
#	var tprogress = tasks_progresses[curupgrade]
	#batch limits
	var limit1 = 0
	if value >= tprogress.progress_limit - tprogress.progress:
		limit1 = floor((value + tprogress.progress) / tprogress.progress_limit)
	var limit2 = 9999
	if tprogress.type == 'gather_limited':
		var locdata = ResourceScripts.world_gen.get_location_from_code(tprogress.location)
		limit2 = locdata.gather_limit_resources[tprogress.job]
	var limit = limit1
	if limit2 < limit:
		limit = limit2
	
	value -= limit * tprogress.progress_limit - tprogress.progress

	if limit > 0:
		#A dungeon seam pays out of a stock the location keeps count of, so what it hands over
		#has to be the same thing it subtracts below - it stays on fixed output. Everything the
		#estate and the settlements work rolls its table once per finished batch instead.
		if tprogress.type == 'gather_limited':
			_grant_production_res(tprogress.job, limit, task_id, character)
		else:
			#same split process_gathering() makes when it asks what a worker is worth: an
			#estate job has a task template and its own table, raw gathering has neither and
			#is known only by the material
			var task_code = tasks.find_task_for_res(tprogress.job) if tprogress.type == 'gather' else null
			var loot_processor = Items.get_loot()
			var record = loot_processor.get_production_record(
				tasks.find_production_loot(task_code, tprogress.job), tprogress.job)
			_grant_production(roll_gathering(tprogress, record, limit), task_id, character)

	if tprogress.type == 'gather_limited':
		var locdata = ResourceScripts.world_gen.get_location_from_code(tprogress.location)
		locdata.gather_limit_resources[tprogress.job] -= limit
	
	if limit == limit2:
		tprogress.status = 'completed'
	else:
		tprogress.progress = value
		value = 0
	
	return value


func _add_farming_value(res, value, character):
	if !tasks_progresses.has('farming_' + res):
		_add_farming_task(res)
	var tprogress = tasks_progresses['farming_' + res]
	tprogress.progress += value
	var produced = 0
	while tprogress.progress > tprogress.progress_limit:
		produced += 1
		tprogress.progress -= tprogress.progress_limit
	if produced > 0:
		var loot_processor = Items.get_loot()
		var record = loot_processor.get_production_record(tasks.find_farm_production_loot(res), res)
		#the farm has never counted towards a worker's earning metrics, and a table does not
		#change that - only what comes out of the batches it already produced
		#Distinct event IDs keep products with the same icon separate on their way to the shared farm card.
		_grant_production(loot_processor.roll_production(record, produced), 'farming_' + res, character, false)


#Hands out what a batch of work rolled. Materials go into the household's stock exactly where
#fixed production always put them; items are unusual in a production table but the loot
#pipeline can make them, so they are not quietly dropped on the floor.
#One work_produced per distinct product, so a table yielding three things flies three icons.
#Gold is not production: work that earns coin earns it through service, which keeps its own
#books (ch_leveling.select_brothel_activity). A gold record in a production table is a
#mistake in the data rather than a payout, and says so instead of paying out.
func _grant_production(reward, task_id, character, count_metrics = true):
	if reward.gold > 0:
		push_error("production loot table paid gold for task %s - production tables make resources, not coin" % str(task_id))
	for mat in reward.materials:
		if reward.materials[mat] <= 0:
			continue
		_grant_production_res(mat, reward.materials[mat], task_id, character, count_metrics)
	for item in reward.items:
		globals.AddItemToInventory(item)
		globals.emit_signal("work_produced", character.id, task_id, Items.itemlist[item.itembase].icon)


func _grant_production_res(res, amount, task_id, character, count_metrics = true):
	#the gold branch is the dungeon seams' own, carried over from when every gathering task
	#paid out this way - a seam yields whatever the location holds in stock, gold included
	if res == 'gold':
		money += amount
	else:
		gain_material(res, amount)
	if count_metrics:
		character.add_metric_for_outcome(res, amount)
	#The turn's haul, all of it on one row and nobody named on it - a seam's gold included, since
	#that is the same payout under a different name. See globals.mansion_activity_production().
	globals.mansion_activity_production(res, amount)
	var product_icon = "res://assets/images/iconsitems/gold.png" if res == 'gold' else Items.materiallist[res].icon
	globals.emit_signal("work_produced", character.id, task_id, product_icon)


#tasks helpers
func add_upgrade_to_queue(upgrade_id):
	var upgrade_data = upgradedata.upgradelist[upgrade_id]
	var upgrade_lv = findupgradelevel(upgrade_id)
	var upgrade_next_state = null
	if upgrade_data.levels.has(upgrade_lv + 1):
		upgrade_next_state = upgrade_data.levels[upgrade_lv + 1]

	if crafting_lists.building.has(upgrade_id):
		input_handler.SystemMessage("Upgrade already in the queue.")
		#something goes wrong for confirm button shoul be disabled in this case
		return
	_add_upgrade_task(upgrade_id)
	var u_task = tasks_progresses[upgrade_id]
	if ResourceScripts.game_globals.free_upgrades == false and u_task.status == 'init':
		#assume cost acceptance check is made in gui. in case of reworking without this assumption this part should be removed and proper cost part should be added to handler function for on demand cost checking
		for i in upgrade_next_state.cost:
			if i == 'gold':
				money -= int(upgrade_next_state.cost[i])
			else:
				materials[i] -= int(upgrade_next_state.cost[i])
		u_task.status = 'active'
	
	if ResourceScripts.game_globals.instant_upgrades:
		level_up_upgrade(upgrade_id)
		u_task.status = 'completed'
	else:
		crafting_lists.building.append(upgrade_id)

#inventory
func set_money(value):
	money = value
	globals.emit_signal("update_clock")


func materials_set(value):
	var text = ''
	for i in value:
		if oldmaterials.has(i) == false || oldmaterials[i] != value[i]:
			if oldmaterials.has(i) == false:
				oldmaterials[i] = 0
			else:
				if oldmaterials[i] - value[i] < 0:
					text += 'Gained '
					input_handler.emit_signal("MaterialObtained", i)
				else:
					text += "Lost "
				text += str(value[i] - oldmaterials[i]) + ' {color=yellow|' + Items.materiallist[i].name + '}'
				#logupdate(text)
	materials = value
	oldmaterials = materials.duplicate()
	#outside writes (materials[x] -= n) land here; the mansion task panel prints stock counts
	globals.emit_signal("update_clock")


func remove_item(itemcode, number):
	while number > 0:
		var item
		for i in items.values():
			if i.code == itemcode or i.itembase == itemcode:
				item = i
				if item.owner == null:
					break
		if item != null:
			if item.owner != null:
				characters_pool.get_char_by_id(item.owner).unequip(item, false)
			item.amount -= 1
		else:
			break
		number -= 1
#


func remove_item_id(id):
	items.erase(id)


func set_material(material, operant, value):
	match operant:
		'+':
			gain_material(material, value)
		'-':
			materials[material] -= value
		'*':
			materials[material] *= value
		"/":
			materials[material] /= value
		'=':
			materials[material] = value
	globals.emit_signal("update_clock")


func get_food():
	var counter = 0
	for i in materials:
		if Items.materiallist[i].type == 'food':
			counter += materials[i]
	return counter


func get_item_amount(item_id, free = true):
	var res = 0
	for i in items.values():
		if i.code == item_id or i.itembase == item_id:
			if free and i.owner != null:
				res += 0
			else:
				res += i.amount
	return res


#mansion

#How many people the household can hold: the beds it actually has. This used to be an
#abstract number off the 'rooms' upgrade, which said the same thing a second time and could
#disagree with the floorplan the player was looking at. Beds are the one answer now.
func get_pop_cap():
	return MansionLayout.total_sleep_capacity(mansion_layout)


#checks
func if_has_money(value):
	return (money >= value)


func if_has_material(mat, operant, val):
	if !materials.has(mat): return false
	return input_handler.operate(operant, materials[mat], val)


func if_has_items(name, operant, value, free = false):
	var counter = 0
	for i in items.values():
		if i.itembase == name:
			if free and i.owner != null:
				counter += 0
			else:
				counter += i.amount
	return input_handler.operate(operant, counter, value)


func if_has_item_with_tag(value):
	for i in items.values():
		if i.tags.has(value):
			return true
	return false


func unlock_upgrade(upgrade, level):
	level_up_upgrade(upgrade, level)


func if_has_upgrade(upgrade, level):
	if !upgrades.has(upgrade): return false
	else: return upgrades[upgrade] >= level


func update_money(operant, value):
	match operant:
		'+':
			money += value
			globals.text_log_add('money',"Gold get: " + str(value))
		'-':
			if money < value:
				value = money
			money -= value
			globals.text_log_add('money',"Gold used: " + str(value))
		'=':
			money = value
	globals.emit_signal("update_clock")


func update_materials(operant, material, value):
	match operant:
		'+':
			gain_material(material, value)
		'-':
			materials[material] -= value
		'=':
			materials[material] = value
	globals.emit_signal("update_clock")
	#the last sack of the good stuff sold is the moment a demanding household stops being fed
	#what it expects, and the warning on their cards has to say so before the day ends
	if Items.materiallist.has(material) and Items.materiallist[material].type == 'food':
		globals.emit_signal("upkeep_changed")


func get_item_id_by_code(itembase):
	for item in items.values():
		if item.itembase == itembase:
			return item.id
	return null


func findupgradelevel(upgrade_code):
	var rval = 0
	if upgrades.has(upgrade_code):
		rval = upgrades[upgrade_code]
	return int(rval)


func make_item(temp, character):
	var temprecipe = tasks_progresses[temp]
	var recipe = Items.recipes[temprecipe.id]
	temprecipe.resources_taken = false
	var product_name
	var product_quality = ''
	if recipe.resultitemtype == 'material':
		gain_material(recipe.resultitem, recipe.resultamount)
		product_name = tr(Items.materiallist[recipe.resultitem].name)
	else:
		var item = Items.itemlist[recipe.resultitem]
		product_name = tr(item.name)
		if randf() < 0.25:
			input_handler.get_person_for_chat([character.id], 'item_created')
		if item.type == 'usable':
			globals.AddItemToInventory(globals.CreateUsableItem(item.code))
		elif item.type == 'gear':
			var true_item
			if recipe.crafttype == 'modular':
				true_item = globals.CreateGearItemCraft(item.code, temprecipe.partdict, character)
			else:
				true_item = globals.CreateGearItem(item.code, {})
			product_quality = true_item.quality
			if true_item.quality == 'legendary':
				character.try_rise_fame('craft_legend')
			elif true_item.quality == 'epic':
				character.try_rise_fame('craft_epic')
			globals.AddItemToInventory(true_item)
	#Not a row of its own: the turn's crafting is one report and this is a line behind its fold.
	#See globals.mansion_activity_craft().
	globals.mansion_activity_craft(character, product_name, product_quality)
	var product_icon = Items.materiallist[recipe.resultitem].icon if recipe.resultitemtype == 'material' else Items.itemlist[recipe.resultitem].icon
	globals.emit_signal("work_produced", character.id, temp, product_icon)


#func make_item_sequence(currenttask, craftingitem, character):
#	if craftingitem.workunits >= craftingitem.workunits_needed:
#		make_item(craftingitem, character)
#		if craftingitem.repeats > 0:
#			craftingitem.repeats -= 1
#		craftingitem.workunits -= craftingitem.workunits_needed
#		return craftingitem.workunits
#	else:
#		return 0


func get_farm_slots():
	#asked politely: the upgrade that widened this is retired, and a save from after that has
	#no such key at all
	#The farms on the grounds say how many hands the estate can put to this. The old answer
	#was a base number plus a level of the retired 'farm_slots' upgrade, which has been zero
	#since the tree went - so the job screen and the farm's own card would have disagreed
	#about how many people fit.
	return farm_places()


func level_up_upgrade(upgrade_id, level = null):
	if level != null:
		upgrades[upgrade_id] = level
	elif upgrades.has(upgrade_id):
		upgrades[upgrade_id] += 1
	else:
		upgrades[upgrade_id] = 1
	input_handler.achievements.try_add_upgrade_achimnt(upgrade_id)


#2rework
func check_recipe_resources(temp):
	var temprecipe = tasks_progresses[temp]
	var recipe = Items.recipes[temprecipe.id]
	if recipe.crafttype == 'basic':
		var check = true
		for i in recipe.materials:
			if materials[i] < recipe.materials[i]:
				check = false
		for i in recipe.items:
			if if_has_items(i, 'gte', recipe.items[i], true) == false:
				check = false
		if check == false:
			return false
	else:
		var item = Items.itemlist[recipe.resultitem]
		var check = true
		var sum_cost = {}
		for i in temprecipe.partdict:
			if sum_cost.has(temprecipe.partdict[i]):
				 sum_cost[temprecipe.partdict[i]] += item.parts[i]
			else:
				sum_cost[temprecipe.partdict[i]] = item.parts[i]
		for i in sum_cost:
			if materials[i] < sum_cost[i]:
				check = false
		if check == false:
			return false
	return true


func check_recipe_amount(temprecipe):
#	var temprecipe = tasks_progresses[temp]
	#an improve order pays one step at a time, in gold and, for a unique piece, materials - see
	#_add_improve_value()
	if is_improve_task(temprecipe):
		var cost = improve_step_cost(temprecipe)
		return 1 if cost != null and improving().can_pay(cost) else 0
	var recipe = Items.recipes[temprecipe.id]
	var res = 9999
	if recipe.crafttype == 'basic':
		for i in recipe.materials:
			if materials[i] < recipe.materials[i] * res:
				res = int(materials[i]) / int(recipe.materials[i])
		for i in recipe.items:
			var amount = get_item_amount(i, true)
			if amount < recipe.items[i] * res:
				res = int(amount) / int(recipe.items[i])
	else:
		var item = Items.itemlist[recipe.resultitem]
		var sum_cost = {}
		for i in temprecipe.partdict:
			if sum_cost.has(temprecipe.partdict[i]):
				 sum_cost[temprecipe.partdict[i]] += item.parts[i]
			else:
				sum_cost[temprecipe.partdict[i]] = item.parts[i]
		for i in sum_cost:
			if materials[i] < sum_cost[i] * res:
				res = int(materials[i]) / int(sum_cost[i])
	return res


func spend_resources(temp, amount = 1):
	if amount <= 0:
		return
	var temprecipe = tasks_progresses[temp]
	if is_improve_task(temprecipe):
		var cost = improve_step_cost(temprecipe)
		if cost != null:
			money -= cost.gold
			for i in cost.materials:
				materials[i] -= cost.materials[i]
		return
	var recipe = Items.recipes[temprecipe.id]
	if recipe.crafttype == 'basic':
		for i in recipe.materials:
			materials[i] -= recipe.materials[i] * amount
		for i in recipe.items:
			remove_item(i, recipe.items[i] * amount)
	else:
		var item = Items.itemlist[recipe.resultitem]
		for i in temprecipe.partdict:
			materials[temprecipe.partdict[i]] -= item.parts[i] * amount
