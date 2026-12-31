extends Node
#Treasure-map expeditions; state in game_progress.expeditions, numbers in assets/data/expedition_data.gd.

signal expeditions_changed

const RETURN_SCENE = "res://gui_modules/mansion_view/expedition_return.tscn"
const RETURN_LAYER = 6

var data = load("res://assets/data/expedition_data.gd")
var return_popup = null


func _ready():
	globals.connect("hour_tick", self, "on_hour_tick")


func state():
	return ResourceScripts.game_progress.expeditions


func character(id):
	if id == null:
		return null
	return characters_pool.get_char_by_id(id)


func compact(ids):
	var res = []
	for id in ids:
		if id != null:
			res.append(id)
	return res


#### the map table ####

func table_level():
	return ResourceScripts.game_res.map_table_level()


func party_limit():
	return int(min(table_level(), data.MAX_PARTIES))


func away():
	var res = []
	for entry in state().active:
		if entry.state == 'away':
			res.append(entry)
	return res


func parties_left():
	return party_limit() - away().size()


#### maps ####

func owned_maps():
	var counts = {}
	var stacks = {}
	for item in ResourceScripts.game_res.items.values():
		var code = item.get('itembase')
		if code != null and data.MAPS.has(code) and item.amount > 0:
			counts[code] = counts.get(code, 0) + item.amount
			stacks[code] = item
	var res = []
	for code in data.MAPS:
		if counts.has(code) and Items.itemlist.has(code):
			res.append({code = code, count = counts[code], item = stacks[code]})
	return res


func map_count(code):
	for entry in owned_maps():
		if entry.code == code:
			return entry.count
	return 0


func map_tier(code):
	return data.TIERS[data.MAPS[code].tier]


func dungeon_of(code):
	return Items.itemlist[code].map


func place_name(code):
	return tr("LOCATIONNAME" + dungeon_of(code).to_upper())


func tier_name(code):
	return tr(map_tier(code).name)


func map_icon(code):
	return Items.itemlist[code].icon


func map_background(code):
	var pool = DungeonData.dungeons[dungeon_of(code)].get('background_pool', [])
	if pool.empty():
		return null
	return images.get_background(pool[0])


#### power and time ####

func hero_power(person):
	var offence = max(person.get_stat('atk'), person.get_stat('matk'))
	var toughness = person.get_stat('hpmax') * (1.0 + (person.get_stat('armor') + person.get_stat('mdef')) / 200.0)
	return sqrt(max(0.0, offence * toughness)) * (1.0 + person.get_stat('mpmax') / 500.0)


#fighters[0] is the leader
func leader_mod(fighters):
	var leader = character(fighters[0]) if !fighters.empty() else null
	if leader == null:
		return 1.0
	return authority_mod(leader)


func authority_of(person):
	return int(clamp(round(person.get_stat('authority_factor')), variables.minimum_factor_value, variables.maximum_factor_value))


func authority_mod(person):
	return data.AUTHORITY_MOD[authority_of(person)]


func party_power(fighters):
	var res = 0.0
	for id in compact(fighters):
		var person = character(id)
		if person != null:
			res += hero_power(person)
	return res * leader_mod(fighters)


func anchors(code):
	var tier = map_tier(code)
	var mod = data.MAPS[code].mod
	return {power_min = tier.power_min * mod, power_cap = tier.power_cap * mod, days_min = tier.days_min, days_max = tier.days_max}


#-1 below the map's minimum
func duration_hours(code, power):
	var a = anchors(code)
	if power < a.power_min:
		return -1
	var days = a.days_min
	if power < a.power_cap:
		var k = log(a.days_max / a.days_min) / log(a.power_cap / a.power_min)
		days = min(a.days_max, a.days_min * pow(a.power_cap / power, k))
	return int(max(1, round(days * variables.HoursPerDay)))


func strength_ratio(code, power):
	return clamp(power / (anchors(code).power_cap * 1.25), 0.0, 1.0)


func is_capped(code, power):
	return power >= anchors(code).power_cap


func hours_text(hours):
	var days = int(hours) / variables.HoursPerDay
	var rest = int(hours) % variables.HoursPerDay
	var parts = []
	if days > 0:
		parts.append(str(days) + " " + tr("EXPEDITION_DAY_SHORT"))
	if rest > 0 or days == 0:
		parts.append(str(rest) + " " + tr("EXPEDITION_HOUR_SHORT"))
	return PoolStringArray(parts).join(" ")


#### gathering ####

func stock_work(code):
	var res = 0.0
	var stock = data.MAPS[code].stock
	for mat in stock:
		res += stock[mat] * Items.materiallist[mat].progress_per_item
	return res


func gather_rate(person, code):
	var stock = data.MAPS[code].stock
	var total = max(1.0, stock_work(code))
	var res = 0.0
	for mat in stock:
		res += stock[mat] * Items.materiallist[mat].progress_per_item / total * person.get_progress_resource(mat)
	return res * data.GATHER_MOD


func gather_share(code, gatherers, fighters):
	var rate = 0.0
	for id in compact(gatherers):
		var person = character(id)
		if person != null:
			rate += gather_rate(person, code)
	rate *= leader_mod(fighters)
	return min(data.STOCK_CAP, rate * map_tier(code).gather_hours / max(1.0, stock_work(code)))


#### who can go ####

func entry_of(person_id):
	for entry in state().active:
		if entry.fighters.has(person_id) or entry.gatherers.has(person_id):
			return entry
	return null


func can_assign(id, kind):
	#A draft can outlive someone's stay in the household, even while the pool still knows them.
	var person = ResourceScripts.game_party.characters.get(id)
	if person == null or person.is_master() or entry_of(id) != null or !person.is_free() or person.is_imprisoned():
		return false
	#The role checks read cached traits, which can still predate a change in permission.
	person.dyn_stats.generate_data()
	match kind:
		'f': #including the leader
			return person.is_combatant() and !person.has_status('no_combat')
		'w':
			return person.is_worker() and !person.has_status('no_job')
	return false


func status_text(person):
	var entry = entry_of(person.id)
	if entry == null:
		return ''
	if entry.state == 'away':
		return tr("EXPEDITION_ON_EXPEDITION") + ": " + place_name(entry.map)
	return tr("EXPEDITION_RESTING")


#the master never leaves the mansion
func household():
	var res = []
	for person in ResourceScripts.game_party.characters.values():
		if !person.is_master():
			res.append(person)
	return res


func problems(code, fighters, gatherers):
	var res = []
	if code == null or !data.MAPS.has(code) or map_count(code) <= 0:
		res.append('map')
	if fighters.empty() or fighters[0] == null:
		res.append('leader')
	elif !res.has('map') and duration_hours(code, party_power(fighters)) < 0:
		res.append('weak')
	if parties_left() <= 0:
		res.append('limit')
	var team = {f = fighters, w = gatherers}
	for kind in team:
		for id in team[kind]:
			if id != null and !can_assign(id, kind):
				res.append('busy')
				return res
	return res


func start(code, fighters, gatherers):
	if !problems(code, fighters, gatherers).empty():
		return false
	fighters = compact(fighters)
	gatherers = compact(gatherers)
	var now = ResourceScripts.game_globals.get_turn()
	var magic_find = 0.0
	for id in fighters:
		magic_find += character(id).get_stat('magic_find')
	var st = state()
	var hours = duration_hours(code, party_power(fighters))
	var entry = {id = int(st.next_id), map = code, fighters = fighters, gatherers = gatherers, start = now,
		end = now + hours, hours = hours, share = gather_share(code, gatherers, fighters),
		magic_find = magic_find, state = 'away', rest_end = -1}
	st.next_id = int(st.next_id) + 1
	ResourceScripts.game_res.remove_item(code, 1)
	for id in fighters + gatherers:
		character(id).xp_module.make_unavaliable(-1)
	st.active.append(entry)
	globals.mansion_activity_log_add('work', tr("EXPEDITION_LOG_SENT") + ": " + place_name(code))
	emit_signal("expeditions_changed")
	return true


#### the turn ####

func on_hour_tick():
	var now = ResourceScripts.game_globals.get_turn()
	var changed = false
	for entry in state().active.duplicate():
		if entry.state == 'away' and now >= int(entry.end):
			state().reports.append(resolve(entry))
			entry.state = 'resting'
			entry.rest_end = now + data.REST_HOURS
			changed = true
		elif entry.state == 'resting' and now >= int(entry.rest_end):
			release(entry)
			changed = true
	if changed:
		emit_signal("expeditions_changed")
	show_reports()


func release(entry):
	for id in entry.fighters + entry.gatherers:
		var person = character(id)
		if person != null and person.is_unavaliable():
			person.xp_module.make_avaliable()
	state().active.erase(entry)
	gui_controller.mansion.try_queue_slave_list_rebuild()


func resolve(entry):
	var code = entry.map
	var run = simulate(dungeon_of(code), float(entry.magic_find))
	var trophies = scale_loot(run.loot, data.LOOT_SHARE)
	var gathered = {}
	for mat in run.stock:
		var amount = chance_round(run.stock[mat] * float(entry.share))
		if amount > 0:
			gathered[mat] = amount
	var report = {map = code, hours = int(entry.get('hours', int(entry.end) - int(entry.start))), fighters = entry.fighters.duplicate(),
		gatherers = entry.gatherers.duplicate(), gold = trophies.gold, materials = trophies.materials.duplicate(),
		gathered = gathered, items = [], xp = {}, fame = ''}
	var game_res = ResourceScripts.game_res
	var held = {}
	for item in trophies.items:
		var amount = int(item.amount)
		var entry_item = {base = item.itembase, name = item.name, icon = item.icon, amount = amount}
		var id = grant_item(item)
		entry_item.id = id
		if id != null and held.has(id):
			held[id].amount += amount
			continue
		if id != null:
			held[id] = entry_item
		report.items.append(entry_item)
	game_res.grant_loot({gold = trophies.gold, materials = trophies.materials})
	for mat in gathered:
		game_res.gain_material(mat, gathered[mat])
	var fighters = []
	for id in entry.fighters:
		if character(id) != null:
			fighters.append(character(id))
	var share = run.xp * data.XP_SHARE / max(1, fighters.size())
	for person in fighters:
		person.add_stat('base_exp', share)
		report.xp[person.id] = int(share * person.get_stat('exp_gain_mod'))
	for id in entry.gatherers:
		var person = character(id)
		if person != null:
			person.add_stat('base_exp', share * data.GATHERER_XP)
			report.xp[id] = int(share * data.GATHERER_XP * person.get_stat('exp_gain_mod'))
	var leader = character(entry.fighters[0]) if !entry.fighters.empty() else null
	if leader != null:
		var before = leader.get_stat('fame')
		leader.try_rise_fame(data.FAME_EVENT)
		if leader.get_stat('fame') > before:
			report.fame = leader.get_fame_bonus('name')
	globals.mansion_activity_log_add('work', tr("EXPEDITION_LOG_RETURNED") + ": " + place_name(code))
	return report


#the inventory id the item ended up under: stacks and identical gear swallow the added object
func grant_item(item):
	var duplicate = null if item.stackable else globals.get_duplicate_id_if_exist(item)
	globals.AddItemToInventory(item)
	if item.stackable:
		return globals.get_item_id_by_code(item.itembase)
	return duplicate if duplicate != null else item.id


func scale_loot(loot, share):
	var res = Items.get_loot().get_rewards_template()
	res.gold = chance_round(loot.gold * share)
	for mat in loot.materials:
		var amount = chance_round(loot.materials[mat] * share)
		if amount > 0:
			res.materials[mat] = amount
	for item in loot.items:
		if randf() < share:
			res.items.append(item)
	return res


func chance_round(value):
	var res = floor(value)
	if randf() < value - res:
		res += 1
	return int(res)


#### a run, rolled the way the dungeon rolls it ####

func simulate(dungeon_code, magic_find):
	var tpl = DungeonData.dungeons[dungeon_code]
	var loot = Items.get_loot()
	var run = {loot = loot.get_rewards_template(), stock = {}, xp = 0.0}
	var saved_roll = globals.char_roll_data.duplicate(true)
	var difficulty = tpl.get('difficulty', 'easy')
	var levels = int(max(1, round(rand_range(tpl.levels[0], tpl.levels[1]))))
	for level in range(levels):
		var fights = int(max(1, roll(tpl.main_route_length) + roll(tpl.bonus_rooms) - 2))
		var last = level == levels - 1
		for i in range(fights):
			fight(run, input_handler.weightedrandom(tpl.enemyarray), level, !last and i == fights - 1, difficulty, magic_find)
		if last and tpl.has('final_enemy') and tpl.get('final_enemy_type', '') != 'event':
			fight(run, input_handler.weightedrandom(tpl.final_enemy), level, false, difficulty, magic_find)
	for found in pick_events(tpl, levels, roll(tpl.event_room_number)):
		var pool = scene_loot_pool(found.event)
		if pool != null:
			chest(run, pool, found.level, difficulty, magic_find)
	var boss_pool = scene_loot_pool('event_dungeon_complete_loot_' + difficulty)
	if boss_pool != null:
		chest(run, boss_pool, levels - 1, difficulty, magic_find)
	for i in range(roll(tpl.material_room_number)):
		input_handler.AddOrIncrementDict(run.stock, loot.get_reward(tpl.gatherable_resources).materials)
	globals.char_roll_data = saved_roll
	return run


func roll(value):
	if value is Array:
		return globals.rng.randi_range(int(value[0]), int(value[1]))
	return int(value)


func set_roll(level, difficulty, magic_find):
	globals.reset_roll_data()
	globals.char_roll_data.diff = difficulty
	globals.char_roll_data.lvl = level
	globals.char_roll_data.mf = magic_find


func fight(run, group_code, level, miniboss, difficulty, magic_find):
	if !Enemydata.enemygroups.has(group_code):
		return
	set_roll(level, difficulty, magic_find)
	var loot = Items.get_loot()
	var units = globals.makerandomgroup(Enemydata.enemygroups[group_code])
	var mul = 2 if miniboss else 1
	var mod = 0.95 + 0.05 * level
	for pos in units:
		if units[pos] == null:
			continue
		var code = str(units[pos]).replace('_rare', '').replace('_miniboss', '')
		if !Enemydata.enemies.has(code):
			continue
		var unit = Enemydata.enemies[code]
		run.xp += float(unit.get('xpreward', 10)) * mod * mul
		var table = unit.get('loot', '')
		if table != null and str(table) != '':
			loot.merge_reward_dict(run.loot, loot.get_reward(table, mul))


func chest(run, pool, level, difficulty, magic_find):
	set_roll(level, difficulty, magic_find)
	Items.get_loot().merge_reward_dict(run.loot, ResourceScripts.world_gen.make_chest_loot(input_handler.weightedrandom(pool)))


#world_gen.finalize_subrooms' choice of events: weights, limits, floor ranges
func pick_events(tpl, levels, count):
	var event_data = tpl.get('event_data', {}).duplicate(true)
	var res = []
	for i in range(count):
		var level = randi() % levels
		var pool = []
		for key in event_data:
			var low = event_data[key].floor_range[0]
			var high = event_data[key].floor_range[1]
			if low == -1:
				low = levels - 1
			if high == 0:
				high = levels - 1
			if level >= low and level <= high:
				pool.append([key, event_data[key].weight])
		if pool.empty():
			continue
		var key = input_handler.weightedrandom(pool)
		var e_data = event_data[key]
		var event = e_data.events
		if event is Array:
			event = input_handler.weightedrandom(event) if event[0] is Array else input_handler.random_from_array(event)
		res.append({event = event, level = level})
		e_data.limit -= 1
		if e_data.limit == 0:
			event_data.erase(key)
	return res


func scene_loot_pool(event):
	if !scenedata.scenedict.has(event):
		return null
	return find_make_loot(scenedata.scenedict[event])


func find_make_loot(value):
	if value is Dictionary:
		if value.get('code', '') == 'make_loot' and value.has('pool'):
			return value.pool
		for key in value:
			var found = find_make_loot(value[key])
			if found != null:
				return found
	elif value is Array:
		for part in value:
			var found = find_make_loot(part)
			if found != null:
				return found
	return null


#### the report window ####

func show_reports():
	if state().reports.empty() or !is_inside_tree():
		return
	if !input_handler.animations_queue.empty():
		if !input_handler.is_connected("animations_compleated", self, "show_reports"):
			input_handler.connect("animations_compleated", self, "show_reports", [], CONNECT_ONESHOT)
		return
	var node = get_return_popup()
	if node == null or node.visible:
		return
	node.show_report(state().reports[0])


func report_closed():
	if !state().reports.empty():
		state().reports.pop_front()
	show_reports()


func get_return_popup():
	if return_popup != null and is_instance_valid(return_popup):
		return return_popup
	if !ResourceLoader.exists(RETURN_SCENE):
		return null
	var root = get_tree().get_root()
	var layer = root.get_node_or_null("ExpeditionReturnLayer")
	if layer == null:
		layer = CanvasLayer.new()
		layer.name = "ExpeditionReturnLayer"
		layer.layer = RETURN_LAYER
		root.add_child(layer)
	if layer.get_child_count() > 0:
		return_popup = layer.get_child(0)
	else:
		return_popup = load(RETURN_SCENE).instance()
		layer.add_child(return_popup)
	return return_popup


func fix_serialization():
	var st = state()
	st.next_id = int(st.get('next_id', 0))
	if !st.has('active'):
		st.active = []
	if !st.has('reports'):
		st.reports = []
	for entry in st.active:
		for key in ['id', 'start', 'end', 'rest_end']:
			entry[key] = int(entry[key])
		if entry.has('hours'):
			entry.hours = int(entry.hours)
