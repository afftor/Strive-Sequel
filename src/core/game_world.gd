extends Reference
#extends Node

#world
var areas = {}
var capitals = []
var area_order = []
var starting_area = 'plains'
var mansion_location
var location_links = {}
var factions = {}

var dungeons = {}
var rooms = {}

var locationcounter = 0

var easter_egg_characters_generated = []
var easter_egg_characters_acquired = []

var dungeon_events_assigned = {}

#Which races the player has actually turned up in each kind of place, by location template code - by biome
#for the infinite dungeon, whose character data follows the floor. Kept on the world rather than on the
#location so that clearing one goblin cave does not erase what goblin caves are known to yield.
var seen_races = {}

#What each settlement's clients can still pay out for service until the week is out, by location code:
#{current, max, reported}. Only settlements in variables.service_gold_limits have a pool; it is created
#the first time it is asked for, which is also what gives an older save its pool. See pay_service_gold().
var service_gold = {}

#What each settlement's clients are after this week, by location code: a list of {type, values}.
#Rolled with the purse, and created the first time it is asked for, which is what gives an older
#save its bonuses. See roll_service_bonuses().
var service_bonuses = {}

#What each capital's Settlement Management has bought there, by capital code: {upgrade code: level}.
#The upgrades themselves are worlddata.settlement_upgrades; see buy_settlement_upgrade().
var settlement_upgrades = {}

#The capitals whose Settlement Management the player has been told about - see announce_settlement_management().
var settlement_management_announced = []

var serial_quest_items#only for serialize

func _ready():
	input_handler.connect("EnemyKilled", self, "quest_kill_receiver")

func serialize():
	var res = inst2dict(self).duplicate(true)
	for area_k in areas:
		var area_v = areas[area_k]
		for fac_k in area_v.quests.factions:
			var fac_v = area_v.quests.factions[fac_k]
			for quest_id in fac_v:
				var quest_v = fac_v[quest_id]
				if quest_v.rewards.has("items"):
					for item in quest_v.rewards.items:
						if !res.has("serial_quest_items") or res.serial_quest_items == null:
							res.serial_quest_items = []
						res.serial_quest_items.append({
							k_area = area_k,
							k_faction = fac_k,
							k_quest = quest_id,
							item = inst2dict(item)
						})
	return res


#Saves from before the races were remembered per kind of place kept the list on the location itself. The
#infinite dungeon is skipped: its list spans every biome it has been through, so there is no one biome to
#credit it to.
func migrate_seen_races(location):
	if !location.has('seen_races'):
		return
	var key = globals.location_race_key(location)
	if key != '' and !location.has('biome'):
		if !seen_races.has(key):
			seen_races[key] = []
		for code in location.seen_races:
			if !seen_races[key].has(code):
				seen_races[key].append(code)
	location.erase('seen_races')


func fix_serialization():
	update_guilds_data()
	
	for dn in dungeons.values():
		dn.mainline = int(dn.mainline)
	
	for room in rooms.values():
		room.col = int(room.col)
		room.row = int(room.row)
		room.stamina_cost = int(room.stamina_cost)
		if room.has('enemies'):
			var tmp = {}
			for en in room.enemies:
				tmp[int(en)] = room.enemies[en]
			room.enemies = tmp
	
	for i in areas.values():
		for j in i.locations.values() + i.questlocations.values():
			if j.type == 'dungeon' and !j.has('stamina'):
				j.stamina = 100
			migrate_seen_races(j)
			fix_location_clear_state(j)
			if j.has('stagedevents'):
				for cat in j.stagedevents:
					var tmp = {}
					for ev in j.stagedevents[cat]:
						tmp[int(ev)] = j.stagedevents[cat][ev]
					j.stagedevents[cat] = tmp
			if j.has('progress'):
				for cat in j.progress:
					j.progress[cat]  = int(j.progress[cat])
		#An area's capital options are copied into the save when the world is made, so whatever has been
		#added to worlddata.lands since then is put back here - in every area, not only the plains.
		if worlddata.lands.has(i.code) and i.has('capital_options'):
			for option in worlddata.lands[i.code].capital_options:
				if !(option in i.capital_options):
					i.capital_options.append(option)
		#Saves made in the web version have no video background for the capitals; without it the
		#VideoPlayer covers the city with a black frame.
		if worlddata.lands.has(i.code) and worlddata.lands[i.code].has('capital_dynamic_background') and !i.has('capital_dynamic_background'):
			i.capital_dynamic_background = worlddata.lands[i.code].capital_dynamic_background
		if i.code == 'plains':
			i.capital.aliron.difficulty = 'infinite'
#	for area in areas.values():
#		for guild in area.factions.values():
#			if guild.questsetting.total > globals.get_nquest_for_rep(guild.totalreputation):
#				guild.questsetting.total = globals.get_nquest_for_rep(guild.totalreputation)
#				print("questnumber fixed for %s - set to %d" % [guild.name, guild.questsetting.total])
#			if guild.questsetting.total < guild.questsetting.easy + guild.questsetting.medium + guild.questsetting.hard:
##                guild.questsetting.total = guild.questsetting.easy + guild.questsetting.medium + guild.questsetting.hard
#				guild.questsetting.easy = 1
#				guild.questsetting.medium = 0
#				guild.questsetting.hard = 0
#				print("wrong questnumber for %s - counters resetted" % [guild.name])
#			elif guild.questsetting.total > guild.questsetting.easy + guild.questsetting.medium + guild.questsetting.hard:
#				print("wrong questnumber for %s - unallocated quests" % [guild.name])
	fix_old_rep_quests_rewards()
	pair_kin_race_reqs()
	if serial_quest_items != null:
		for item_s in serial_quest_items:
			var quest_list = areas[item_s.k_area].quests.factions[item_s.k_faction]
			if !quest_list.has(item_s.k_quest):
				print("warning - corrupted save. quest data integrity is broken")
				continue
			var items_list = quest_list[item_s.k_quest].rewards.items
			if items_list[0] is String:
				items_list.clear()
			var item_to_add = dict2inst(item_s.item)
			if item_to_add.type == 'gear':
				item_to_add.fix_gear()
			items_list.append(item_to_add)
	serial_quest_items = null
	if service_gold == null:
		service_gold = {}
	if service_bonuses == null:
		service_bonuses = {}
	for pool in service_gold.values():
		pool.current = int(pool.get('current', 0))
		pool.max = int(pool.get('max', 0))
		pool.reported = bool(pool.get('reported', false))
	if !(settlement_upgrades is Dictionary):
		settlement_upgrades = {}
	for bought in settlement_upgrades.values():
		for upgrade in bought.keys():
			bought[upgrade] = int(bought[upgrade])
	if !(settlement_management_announced is Array):
		settlement_management_announced = []
	fix_broken_item_links()
	
	var tmp = ResourceScripts.world_gen.get_location_from_code('quest_cali_bandits_location')
	if tmp != null and tmp.type != 'dungeon': 
		tmp.type = 'dungeon'
	if ResourceScripts.game_progress.get_active_quest("kuro_quest_3") != null && ResourceScripts.game_progress.get_active_quest("kuro_quest_3").stage == 'dungeon':
		tmp = ResourceScripts.world_gen.get_location_from_code('quest_dungeon_kuro3')
		if tmp.completed and !dungeon_events_assigned.has('kuro3_dungeon_1'):
			globals.common_effects([
				{code = "remove_quest_location", value = "quest_dungeon_kuro3"},
				{code = "make_quest_location", value = "quest_dungeon_kuro3"},
			])
	elif ResourceScripts.game_progress.completed_quests.has('kuro_quest_3'):
		tmp = ResourceScripts.world_gen.get_location_from_code('quest_dungeon_kuro3')
		if tmp != null:
			globals.common_effects([
				{code = "remove_quest_location", value = "quest_dungeon_kuro3"},
			])


#The 'active = false' flag this replaces meant the same thing: waiting to be removed. Dungeons
#whose boss is already dead are cleared here too - the Forget button they used to rely on is
#gone, so nothing else would ever free their slot in the region.
func fix_location_clear_state(location):
	if location.has('active'):
		if location.active == false and can_clear_location(location):
			location.cleared = true
		location.erase('active')
	if !location.get('cleared', false) and location.type == 'dungeon' \
			and location.get('completed', false) \
			and !location.get('tags', []).has('quest') and can_clear_location(location):
		location.cleared = true
	if location.has('removal_hours'):
		location.removal_hours = int(location.removal_hours)


func fix_broken_item_links(): #remove broken quests for safety reasons
	for area_k in areas:
		var area_v = areas[area_k]
		for fac_k in area_v.quests.factions:
			var fac_v = area_v.quests.factions[fac_k]
			var cleanarray = []
			for quest_id in fac_v:
				var quest_v = fac_v[quest_id]
				if quest_v.rewards.has("items"):
					for item in quest_v.rewards.items:
						if item is String:
							cleanarray.push_back(quest_id)
			for id in cleanarray:
				if fac_v.has(id):
					print("warning - corrupted save. quest data integrity is broken. quest %s is removed" % id)
					fac_v.erase(id)


#only for migration to new loot system's rewards in quests
#delete with time (22 oct 2025)
func fix_old_rep_quests_rewards():
	for area in areas.values():
		for fac in area.quests.factions.values():
			for quest in fac.values():
				fix_old_quests_rewards(quest)


#quests written before Beastkin and Halfkin were paired ask for one half only
func pair_kin_race_reqs():
	for area in areas.values():
		var lists = area.quests.factions.values() + [area.quests.global]
		for list in lists:
			for quest in list.values():
				for requirement in quest.requirements:
					for statreq in requirement.get('statreqs', []):
						if statreq.get('code') != 'one_of_races':
							continue
						statreq.value = races.with_kin(statreq.value)


func fix_old_quests_rewards(quest):
	if !quest.has('rewards') or (quest.rewards is Dictionary):#new loot system
		return
	var new_rewards = Items.get_loot().get_rewards_template()
	if !new_rewards.has('spec_rules'):
		new_rewards.spec_rules = []
	for i in quest.rewards:
		match i.code:
			'gold':
				if i.value is Array:
					new_rewards.spec_rules.append({
						rule = 'item_based_gold',
						mul = i.value[0]
					})
				else:
					new_rewards.gold = i.value
			'reputation':
				new_rewards.spec_rules.append({
					rule = 'reputation',
					value = i.value
				})
			'gear':
				new_rewards.items.append(globals.CreateGearItemQuest(i.item, i.itemparts, quest))
			'gear_static':
				new_rewards.items.append(globals.CreateGearItem(i.item, {}))
			'material':
				new_rewards.materials[i.item] = i.value
			'usable':
				new_rewards.items.append(globals.CreateUsableItem(i.item, i.value))
	quest.rewards = new_rewards
#----------------------------

func fix_import(data):
	if !data.has('factions'): return
	for area in areas.values():
		for guild in area.factions.values():
			if !data.factions.has(guild.code): continue
			var guilddata = data.factions[guild.code]
			var fulldata = data.areas[guilddata.area].factions[guilddata.code]
			if fulldata.has('reputation') : guild.reputation = fulldata.reputation
			if fulldata.has('totalreputation') : guild.reputation = fulldata.totalreputation


func update_guilds_data():
	for area in areas.values():
		if !area.has('factions') or area.factions.empty(): continue
		for guild in area.factions.values():
			if guild.has('slaves'):
				for id in guild.slaves.duplicate():
					var ch = characters_pool.get_char_by_id(id)
					if ch == null:
						guild.slaves.erase(id)
						continue
					if ch.is_players_character:
						guild.slaves.erase(id)
			if !guild.has('conditions'):
				guild.conditions = []
			if guild.has('hireable_characters'): continue
			guild.hireable_characters = []
			var tempcat = {code = 'type1'}
#			tempcat.tags = guild.tags.duplicate()
			tempcat.slavenumber = [guild.slavenumber, guild.slavenumber]
			tempcat.character_types = guild.chartype.duplicate()
			tempcat.character_bonuses = guild.charbonus.duplicate()
			tempcat.slave_races = guild.races.duplicate()
			tempcat.preference = guild.preferences.duplicate()
			tempcat.slavelevel = guild.slavelevel
			guild.hireable_characters.push_back(tempcat)


func make_world():
	ResourceScripts.world_gen.build_world()
	areas.plains.unlocked = true
	areas.forests.unlocked = true
	mansion_location = areas[starting_area].capital_code
	ResourceScripts.slave_quests.fill_quests()

func get_area_name(area_id):
	return areas[area_id].name

func get_default_area_name():
	return get_area_name(starting_area)


func advance_day():
	ResourceScripts.slave_quests.tick_quests()
	var restock = int(ResourceScripts.game_globals.date) % variables.shop_restock_days == 1 or variables.shop_restock_days == 1
	for i in areas.values():
		update_guilds(i)
		if restock:
			ResourceScripts.world_gen.update_area_shop(i)
			for k in i.locations.values():
				if k.has('shop'):
					ResourceScripts.world_gen.update_area_shop(k)
	#after every area has restocked, so the home market is not rolled over the top of what came in
	if restock:
		bring_trade_post_goods()
	update_locations()
	announce_settlement_management()


#### service gold pool ####

#The pool service in this settlement is paid from, or null when the settlement has no limit.
func get_service_gold(code):
	if !variables.service_gold_limits.has(code):
		return null
	if !service_gold.has(code):
		service_gold[code] = {}
		_refill_service_gold_pool(code)
	return service_gold[code]


func _refill_service_gold_pool(code):
	var limit = variables.service_gold_limits[code]
	var pool = service_gold[code]
	pool.max = int(round((int(limit.base) + globals.rng.randi_range(0, int(limit.random))) * service_gold_mult(code)))
	pool.current = pool.max
	pool.reported = false


#How much a capital's Tavern raises its pool: 1.0 without one. tavern_level asks about a level other
#than the one bought.
func service_gold_mult(code, tavern_level = -1):
	if tavern_level < 0:
		tavern_level = get_settlement_upgrade(code, 'tavern')
	return 1.0 + variables.settlement_tavern_service_bonus * tavern_level


#What a settlement's clients pay in a week before the weekly roll adds its random part on top - the
#figure Settlement Management shows, which does not jump about from one week to the next.
func base_service_gold(code, tavern_level = -1):
	if !variables.service_gold_limits.has(code):
		return 0
	return int(round(int(variables.service_gold_limits[code].base) * service_gold_mult(code, tavern_level)))


#Every week start (game_globals.advance_day). The maximum is rolled again, not carried over.
func refill_service_gold():
	for code in service_gold.keys():
		if !variables.service_gold_limits.has(code):
			service_gold.erase(code)
	for code in variables.service_gold_limits:
		if !service_gold.has(code):
			service_gold[code] = {}
		_refill_service_gold_pool(code)


func days_until_service_gold_refill():
	var week = variables.DaysPerWeek
	return week - (int(ResourceScripts.game_globals.date) - 1) % week


#### what this week's clients are after ####

func get_service_bonuses(code):
	if !variables.service_gold_limits.has(code):
		return []
	if !service_bonuses.has(code):
		_roll_settlement_bonuses(code)
	return service_bonuses[code]


#Every week start, beside the purse refill.
func roll_service_bonuses():
	for code in service_bonuses.keys():
		if !variables.service_gold_limits.has(code):
			service_bonuses.erase(code)
	for code in variables.service_gold_limits:
		_roll_settlement_bonuses(code)


func _roll_settlement_bonuses(code):
	var types = []
	for type in variables.service_bonus_types:
		if !_service_bonus_pool(code, type).empty():
			types.append(type)
	types.shuffle()
	var count = min(globals.fastif(randf() < variables.service_bonus_two_chance, 2, 1), types.size())
	var res = []
	for i in range(count):
		res.append(_make_service_bonus(code, types[i]))
	service_bonuses[code] = res


#What a bonus of this kind could ask for here. Empty means this settlement cannot roll that kind.
func _service_bonus_pool(code, type):
	var limits = variables.service_settlement_limits.get(code, {})
	var res = []
	match type:
		'race':
			if limits.get('no_race_bonus', false):
				return res
			for race in races.racelist:
				if limits.has('races') and !limits.races.has(race):
					continue
				if races.racelist[race].race_tags.has('monster'):
					continue
				res.append(race)
		'personality':
			res = variables.personality_array.duplicate()
		'rule':
			for rule in variables.brothel_rules:
				if rule in ['males', 'females', 'futa'] or !service_allows_rule(code, rule):
					continue
				res.append(rule)
		'factor':
			res = variables.service_bonus_factors.duplicate()
	return res


func _make_service_bonus(code, type):
	var pool = _service_bonus_pool(code, type)
	if type == 'race' and !variables.service_settlement_limits.get(code, {}).has('races') \
			and randf() < variables.service_bonus_monster_chance:
		return {type = 'race', monster = true, values = races.race_groups.get('monster', []).duplicate()}
	if type in ['race', 'rule']:
		return {type = type, values = _pick_several(pool)}
	return {type = type, values = [input_handler.random_from_array(pool)]}


func _pick_several(pool):
	pool = pool.duplicate()
	pool.shuffle()
	var count = min(input_handler.random_from_array(variables.service_bonus_picks), pool.size())
	return pool.slice(0, count - 1)


#What one person's service is worth here this week: 1.0, or more when they fit what the clients want.
func service_bonus_multiplier(code, character, action):
	if character == null:
		return 1.0
	var hits = 0
	for bonus in get_service_bonuses(code):
		if service_bonus_fits(bonus, character, action):
			hits += 1
	return 1.0 + float(variables.service_bonus_gold_mult.get(hits, 0.0))


func service_bonus_fits(bonus, character, action):
	match bonus.type:
		'race':
			return bonus.values.has(character.get_stat('race'))
		'personality':
			return bonus.values.has(character.get_stat('personality'))
		'rule':
			return bonus.values.has(action)
		'factor':
			return character.get_stat(bonus.values[0]) >= variables.service_bonus_factor_level
	return false


#### what a settlement will not buy, and whom it will not take ####

func service_banned_rules(code):
	return variables.service_settlement_limits.get(code, {}).get('banned_rules', [])


func service_allows_rule(code, rule):
	return !service_banned_rules(code).has(rule)


func service_allowed_races(code):
	return variables.service_settlement_limits.get(code, {}).get('races', [])


func service_takes_race(code, character):
	var allowed = service_allowed_races(code)
	return character == null or allowed.empty() or allowed.has(character.get_stat('race'))


#What a service payout of `amount` actually pays. The pool covers what it can; the part it cannot
#is paid at variables.service_gold_exhausted_mult. The payout that empties the pool writes the
#one log row of the week about it.
func pay_service_gold(code, amount):
	var pool = get_service_gold(code)
	if pool == null or amount <= 0:
		return amount
	var covered = min(amount, pool.current)
	pool.current -= covered
	var paid = covered + round((amount - covered) * variables.service_gold_exhausted_mult)
	if pool.current <= 0 and !pool.reported:
		pool.reported = true
		globals.mansion_activity_service_exhausted(get_service_location_name(code))
	return paid


func get_service_location_name(code):
	var location = ResourceScripts.world_gen.get_location_from_code(code)
	if location != null and str(location.get('name', '')) != '':
		return tr(location.name)
	if location_links.has(code) and str(location_links[code].get('name', '')) != '':
		return tr(location_links[code].name)
	return str(code).capitalize()


#### settlement management ####

func get_settlement_upgrade(code, upgrade):
	if !(settlement_upgrades is Dictionary) or !settlement_upgrades.has(code):
		return 0
	return int(settlement_upgrades[code].get(upgrade, 0))


#Gold for that level of the upgrade in this capital, or -1 where that level is not sold.
func settlement_upgrade_price(code, upgrade, level):
	var cost = worlddata.settlement_upgrades[upgrade].cost
	if cost is Dictionary:
		cost = cost.get(code, [])
	if level < 1 or level > cost.size():
		return -1
	return int(cost[level - 1])


#Whether this capital sells the upgrade at all. A Trade Post carries goods to the estate's own market,
#so there is none where the estate stands; a Tavern raises the service pool, so only where there is one.
func settlement_upgrade_offered(code, upgrade):
	var data = worlddata.settlement_upgrades[upgrade]
	if data.get('not_at_home', false) and code == mansion_location:
		return false
	if data.get('needs_service', false) and !variables.service_gold_limits.has(code):
		return false
	return settlement_upgrade_price(code, upgrade, 1) >= 0


#Whether the capital's Settlement Management option is up yet - see worlddata.settlement_management_reqs.
func settlement_management_open(code):
	return worlddata.settlement_management_reqs.has(code) and globals.checkreqs(worlddata.settlement_management_reqs[code])


#Tells the player about every capital whose Settlement Management has opened since the last call: one banner
#for all of them and a log line saying where the option is. Runs after a decision is taken and at day's end -
#the latter is what tells an older save about the capitals it had already opened.
func announce_settlement_management():
	var names = []
	for code in worlddata.settlement_management_reqs:
		if settlement_management_announced.has(code) or !settlement_management_open(code):
			continue
		settlement_management_announced.append(code)
		names.append(get_service_location_name(code))
	if names.empty():
		return
	var where = PoolStringArray(names).join(", ")
	input_handler.play_animation("settlement_management", {where = where})
	globals.text_log_add("quest", globals._report_text("SETTLEMENT_MANAGEMENT_UNLOCKED_LOG", [where]))


#Pays for the next level and puts it to work at once. false when it cannot be bought.
func buy_settlement_upgrade(code, upgrade):
	if !settlement_upgrade_offered(code, upgrade):
		return false
	var level = get_settlement_upgrade(code, upgrade)
	var price = settlement_upgrade_price(code, upgrade, level + 1)
	if price < 0 or ResourceScripts.game_res.money < price:
		return false
	ResourceScripts.game_res.money -= price
	var old_mult = service_gold_mult(code)
	if !settlement_upgrades.has(code):
		settlement_upgrades[code] = {}
	settlement_upgrades[code][upgrade] = level + 1
	match upgrade:
		'tavern':
			rescale_service_gold(code, old_mult)
		'trade_post':
			bring_trade_post_goods([code])
	return true


#A Tavern bought mid-week: this week's pool grows by what the new level adds instead of waiting for the
#refill. A pool not made yet is left alone - it is made with the new level already counted.
func rescale_service_gold(code, old_mult):
	if !service_gold.has(code) or old_mult <= 0:
		return
	var pool = service_gold[code]
	var grown = int(round(pool.max * service_gold_mult(code) / old_mult)) - int(pool.max)
	pool.max = int(pool.max) + grown
	pool.current = int(pool.current) + grown
	if pool.current > 0:
		pool.reported = false


#Where the estate trades: the market of the area it stands in - the shop the Market screen sells from and
#game_res.autobuy_shop() buys from.
func home_market_area():
	return ResourceScripts.world_gen.get_area_from_location_code(mansion_location)


#Every Trade Post's capital sends a load of its goods to the estate's market: the capital's shop list is
#rolled once more and poured in with loot.merge_shop_dict - the same goods add up, new ones join the list -
#so the Market screen and the clerk's standing orders both see them. The capital's own shop is left as it
#is. Run after every restock, and for a post on the day it is bought.
func bring_trade_post_goods(codes = null):
	var home = home_market_area()
	if home == null or !(home.get('shop', null) is Dictionary):
		return
	if codes == null:
		codes = []
		for code in settlement_upgrades:
			if get_settlement_upgrade(code, 'trade_post') > 0:
				codes.append(code)
	var loot = Items.get_loot()
	for code in codes:
		if code == mansion_location:
			continue
		var area = ResourceScripts.world_gen.get_area_from_location_code(code)
		if area == null or area.code == home.code or !(area.get('area_shop_items', null) is String):
			continue
		loot.merge_shop_dict(home.shop, loot.get_shop_list(area.area_shop_items))


func advance_hour():
	for i in areas.values():
		for j in i.locations.values() + i.questlocations.values() + i.capital.values():
			if j.has('stamina'):
				j.stamina += 25
				if j.stamina > 100:
					j.stamina = 100
	for dung_data in dungeons.values():
		for room_id in dung_data.rooms:
			if rooms[room_id].has("intimidate"):
				rooms[room_id].intimidate = false
	sweep_cleared_locations()


#### cleared locations ####

#A place the story or the last boss is done with. It stays on the map until nobody of the
#household is there, heading there or walking away from it, and then keeps standing for a day -
#three, while it still holds unexplored rooms, resources or captives - before it is removed.
#Nothing is ever taken out from under the player: the timer only runs while the place is empty.
func can_clear_location(location):
	if location == null:
		return false
	if location.type in ['capital', 'settlement']:
		return false
	if location.get('tags', []).has('infinite'):
		return false
	#read from the template, so the decision also covers locations already in a save
	var template = DungeonData.dungeons.get(location.get('code', ''), {})
	return !template.get('never_clear', false)


func is_location_occupied(loc_id):
	for ch in ResourceScripts.game_party.characters.values():
		#check_location covers both standing there and being on the road to it
		if ch.check_location(loc_id) or ch.travel.is_leaving(loc_id):
			return true
	return false


#What still makes the place worth a visit. Room status is no test here: ladders stay 'scouted'
#for good, while a fought room is re-typed to 'empty' (ExplorationDungeon.move_to_room).
func location_has_leftovers(location):
	for d_id in location.get('dungeon', []):
		if !dungeons.has(d_id):
			continue
		for r_id in dungeons[d_id].rooms:
			if !rooms.has(r_id):
				continue
			var room = rooms[r_id]
			if room.type in ['combat', 'combat_boss', 'event']:
				return true
			for sub in room.get('subrooms', []):
				if sub != null and sub.get('type', 'empty') != 'empty':
					return true
	for amount in location.get('gather_limit_resources', {}).values():
		if amount > 0:
			return true
	if !location.get('captured_characters', []).empty():
		return true
	return ResourceScripts.game_res.has_special_tasks_at(location.id)


#Everything the map row, the info panel, the list signature and the tooltips say about a cleared
#location, answered in one place so they cannot disagree. Times are in turns.
func get_location_removal_state(location):
	var res = {cleared = false, abandoned = false, occupied = false, leftovers = false,
		limit = 0, elapsed = 0, left = 0}
	if location == null or !location.get('cleared', false):
		return res
	res.cleared = true
	res.abandoned = location.get('abandoned', false)
	res.occupied = is_location_occupied(location.id)
	res.leftovers = location_has_leftovers(location)
	var days = variables.location_removal_days_leftovers if res.leftovers \
		else variables.location_removal_days_empty
	res.limit = days * variables.HoursPerDay
	res.elapsed = 0 if res.occupied else int(location.get('removal_hours', 0))
	res.left = max(0, res.limit - res.elapsed)
	return res


func revive_location(location):
	if location == null:
		return
	location.cleared = false
	location.abandoned = false
	location.removal_hours = 0


func sweep_cleared_locations():
	var expired = []
	for area in areas.values():
		for location in area.locations.values() + area.questlocations.values():
			if !location.get('cleared', false):
				continue
			if is_location_occupied(location.id):
				location.removal_hours = 0
				continue
			location.removal_hours = int(location.get('removal_hours', 0)) + 1
			var days = variables.location_removal_days_leftovers if location_has_leftovers(location) \
				else variables.location_removal_days_empty
			if location.removal_hours >= days * variables.HoursPerDay:
				expired.append(location.id)
	for id in expired:
		var report = globals.remove_location(id)
		if report != null:
			globals.mansion_activity_location_removed(report)


func count_active_locations(area):
	var counter = 0
	for location in area.locations.values():
		if !location.get('cleared', false):
			counter += 1
	return counter


func can_add_location(area):
	if area == null:
		return false
	return count_active_locations(area) < variables.location_cap_per_area


func quest_kill_receiver(enemycode):
	var enemydata = Enemydata.enemies[enemycode]
	for i in areas.values():
		for guild in i.quests.factions:
			for quest in i.quests.factions[guild].values():
				if quest.state == 'taken':
					for cond in quest.requirements:
						if cond.code == 'kill_monsters' && enemydata.tags.has(cond.type) && cond.value > cond.curvalue:
							cond.curvalue += 1
							if cond.value == cond.curvalue:
								input_handler.SystemMessage(quest.name + ":" + tr("QUESTREQSCOMPLETE"))
								input_handler.PlaySound("book")
		for quest in i.quests.global.values():
			if quest.state == 'taken':
				for cond in quest.requirements:
					if cond.code == 'kill_monsters' && enemydata.tags.has(cond.type) && cond.value > cond.curvalue:
						cond.curvalue += 1
						if cond.value == cond.curvalue:
							input_handler.SystemMessage(quest.name + ":" + tr("QUESTREQSCOMPLETE"))
							input_handler.PlaySound("book")

func update_locations():
	for i in areas.values():
		for j in i.locations.values() + i.questlocations.values():
			if j.has('events'):
				for k in j.events:
					j.events[k] -= 1


func update_guilds_old(area):
	#rebuild quests and slaves in guild
	for i in area.factions.values():
		for k in i.slaves:
			if randf() >= 0.7:
				characters_pool.get_char_by_id(k).is_active = false
				i.slaves.erase(k)
		while i.slaves.size() < i.slavenumber:
			ResourceScripts.world_gen.make_slave_for_guild_old(i)
	for faction in area.quests.factions:
		for quest in area.quests.factions[faction].values():
			if quest.state == 'taken':
				quest.time_limit -= 1
				if quest.time_limit < 0:
					complete_quest(quest, "failed")
			else:
				if randf() >= 0.7 || quest.state == 'complete':
					area.quests.factions[faction].erase(quest.id)
				ResourceScripts.world_gen.fill_faction_quests(faction, area.code)


func update_guilds(area):
	for faction in area.quests.factions:
		var cleararray = []
		for quest in area.quests.factions[faction].values():
			if quest.state == 'taken':
				quest.time_limit -= 1
				if quest.time_limit < 0:
					complete_quest(quest, "failed")
					cleararray.append(quest.id)
			else:
				if quest.state == 'complete' or int(ResourceScripts.game_globals.date) % variables.guild_quest_update_time == 1 or variables.guild_quest_update_time == 1:
					cleararray.append(quest.id)
					#area.quests.factions[faction].erase(quest.id)
		for i in cleararray:
			area.quests.factions[faction].erase(i)
		ResourceScripts.world_gen.fill_faction_quests(faction, area.code)
	if int(ResourceScripts.game_globals.date) % variables.guild_slave_update_time == 1 or variables.guild_slave_update_time == 1:
		for i in area.factions.values():
			for k in i.slaves:
				characters_pool.get_char_by_id(k).is_active = false
			i.slaves.clear()
			ResourceScripts.world_gen.rebuild_guild_slaves(i)
#			while i.slaves.size() < i.slavenumber:
#				ResourceScripts.world_gen.make_slave_for_guild(i)
	
#	if int(ResourceScripts.game_globals.date) % variables.guild_quest_update_time == 1 or variables.guild_quest_update_time == 1:
#		for faction in area.quests.factions:
#			ResourceScripts.world_gen.fill_faction_quests(faction, area.code)


func take_quest(quest, area):
	quest.state = 'taken'
	for i in quest.requirements:
		if i.code in ['complete_dungeon', 'complete_location']:
			var location = ResourceScripts.world_gen.make_repeatable_quest_location(quest, area, i)
			area.questlocations[location.id] = location
			location.questid = quest.id
			i.location = location.id
			i.area = area.code
			i.completed = false
			location_links[location.id] = {area = area.code, category = 'questlocations'}
		if i.code == 'special_task':
			globals.common_effects(i.starteffect)


func find_location_from_req(req):
	var location = null
	if areas[req.area].questlocation.has(req.location):
		location = req.location
	return location


func get_area_capital(area):
	if !area.has('capital'):return null
	if area.capital.empty():return null
	return area.capital.keys()[0]


func find_location_by_data(data):
	var location = null
	var area = null
	if data.has('area'):
		if areas.has(data.area): area = areas[data.area]
		else:
			print("error - no area %s" % data.area)
			return null
		if area.has('capital'):
			location = get_area_capital(area)
			area = area.code
		else:
			print("error - no capital in area %s" % data.area)
			return null
	elif data.has('id'):
		location = data.id
		area = ResourceScripts.world_gen.get_area_from_location_code(location).code
	elif data.has('code'):
		for id in location_links:
			var link_data = location_links[id]
			if !areas[link_data.area][link_data.category].has(id):
				continue
			var loc_data = areas[link_data.area][link_data.category][id]
			if link_data.category == 'capital' and data.code == id:
				location = id
				area = link_data.area
				break
			if !loc_data.has('code'): 
				continue
			if loc_data.code == data.code: 
				location = id
				area = link_data.area
				break
	if location == null || area == null:
		return null
	return {location = location, area = area}


func get_worker_count_for_task(worktask):
	var loc = ResourceScripts.world_gen.get_location_from_code(worktask.task_location)
	if loc == null: return 0
	if worktask.product == 'recruiting':
		var task = tasks.tasklist[worktask.code]
		if task.has('base_workers'):
			return task.base_workers
		else:
			return -1
	if loc.type in ["dungeon",'encounter']:
		return -1 #loc.gather_limit_resources[worktask.code] 
	if loc.has("category") and loc.category == 'capital':
		var task = tasks.tasklist[worktask.code]
		if task.has('upgrade_code') && task.has('workers_per_upgrade') && task.has('base_workers'):
			var upgrade_level = ResourceScripts.game_res.findupgradelevel(task.upgrade_code)
			return task.base_workers + task.workers_per_upgrade * upgrade_level
		else:
			return -1
	return loc.gather_resources[worktask.product]


func complete_quest(quest, state = 'failed'):
	quest.state = state #set first: unquest_location refuses while the quest is still active
	ResourceScripts.game_res.remove_quest_task(quest.id)
	for i in quest.requirements:
		if !(i.code in ['complete_location','complete_dungeon']):
			continue
		globals.unquest_location(i.location)
		var location = ResourceScripts.world_gen.get_location_from_code(i.location)
		if location == null:
			continue
		#a threat's place is done with either way; a dungeon only counts as cleared once its
		#boss is down, and a quest given up on leaves the place behind rather than cleared
		if state != 'complete':
			globals.declare_location_cleared(i.location, true)
		elif i.code == 'complete_location' or location.get('completed', false):
			globals.declare_location_cleared(i.location)


func get_quest_by_id(id):
	for i in areas.values():
		for guild in i.quests.factions:
			for quest in i.quests.factions[guild].values():
				if quest.id == id:
					return quest
		for quest in i.quests.global.values():
			if quest.id == id:
				return quest
#	if scenedata.quests.has(id):
#		return scenedata.quests[id]
	return null


func is_area_unlocked(area):
	if !areas.has(area):
		return false
	var data = areas[area]
	return data.unlocked


func remove_dungeon(d_id):
	if !dungeons.has(d_id):
		return
	var data = dungeons[d_id]
	for r_id in data.rooms:
		rooms.erase(r_id)
	dungeons.erase(d_id)


func remove_location(loc_id):
	if !location_links.has(loc_id): 
		return
	if location_links[loc_id].category == 'capital':
		return
	var area_id = location_links[loc_id].area
	var area = areas[area_id]
	var location = area[location_links[loc_id].category][loc_id]
	if location.has('dungeon'):
		if dungeon_events_assigned.values().has(loc_id):
			for ev in dungeon_events_assigned.keys().duplicate():
				if dungeon_events_assigned[ev] == loc_id:
					dungeon_events_assigned.erase(ev)
		for d_id in location.dungeon:
			remove_dungeon(d_id)
	area[location_links[loc_id].category].erase(loc_id)
	location_links.erase(loc_id)


func can_enter_room(room_id):
	var data = rooms[room_id]
	if data.status == 'cleared' :
		 return true
	if data.type in ['ladder_up']:
		return true
#	if data.status == 'scouted' and data.type in ['ladder_down', 'ladder_down_survival']:
#		return true
	for i in data.neighbours.values():
		if i == null:
			continue
		var t_data = ResourceScripts.game_world.rooms[i]
		if t_data.status == 'cleared' :
		 return true
		if t_data.type in ['ladder_up']:
			return true
		if t_data.status == 'scouted' and t_data.type in ['ladder_down', 'ladder_down_survival'] and can_enter_room(i):
			return true
	return false


func gather_res(loc_id, amount):
	var location = ResourceScripts.world_gen.get_location_from_code(loc_id)
	var data = {
		text = tr('RESOURCEGATHERED') + '\n', 
		image = 'chest',
		tags = ['skill_report_event'], 
		options = []
	}
	match location.type:
		'settlement':
			var pool = []
			for id in location.gather_resources.keys():
				if ResourceScripts.game_progress.can_gather_item(id):
					pool.push_back(id)
			var res = input_handler.random_from_array(pool)
			var resdata = Items.materiallist[res]
			var gather_amount = int(amount / resdata.price)
			ResourceScripts.game_res.gain_material(res, gather_amount)
			data.text += "%s - %d" % [tr(resdata.name), gather_amount]
		'dungeon':
			var pool = []
			for id in location.gather_limit_resources.keys():
#				if ResourceScripts.game_progress.can_gather_item(id):
				pool.push_back(id)
			while amount > 0:
				if pool.empty():
					break
				var res = input_handler.random_from_array(pool)
				var resdata = Items.materiallist[res]
				var gather_amount = int(amount / resdata.price)
				if gather_amount >= location.gather_limit_resources[res]:
					gather_amount = location.gather_limit_resources[res]
					pool.erase(res)
				if gather_amount <= 0:
					pool.erase(res)
				else:
					data.text += "%s - %d\n" % [tr(resdata.name), gather_amount]
				location.gather_limit_resources[res] -= gather_amount
				ResourceScripts.game_res.gain_material(res, gather_amount)
				amount -= resdata.price * gather_amount
			gui_controller.exploration_dungeon.res_container.update()
	
	data.options.append({code = 'close', text = tr("DIALOGUECLOSE"), reqs = []})
	input_handler.interactive_message_custom(data)
