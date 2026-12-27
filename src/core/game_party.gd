extends Reference
#extends Node


var characters = {}
var babies = {}

var farming_slots = {}

var relativesdata = {}
var relationship_data = {}
var global_skills_used = {}

var combatparty = {1 : null, 2 : null, 3 : null, 4 : null, 5 : null, 6 : null} #setget pos_set

var character_order = []

var travel_groups_ref = {
#	group_name = {priority = 1}
}


func _get_key(char1, char2):
	var pair = [char1, char2]
	pair.sort()
	return pair[0] + "_" + pair[1]


func _get_data(char1, char2):
	var key = _get_key(char1, char2)
	if !relationship_data.has(key):
		var ch_1 = characters_pool.get_char_by_id(char1)
		var ch_2 = characters_pool.get_char_by_id(char2)
		if ch_1 == null or ch_2 == null:
			return {status = null, value = -100}
		if !ch_1.is_active or !ch_2.is_active:
			return {status = null, value = -100}
		if !ch_1.is_players_character or !ch_2.is_players_character:
			return {status = null, value = -100}
		add_relationship_value(char1, char2)
		if !relationship_data.has(key):
			return null#relationships with master
	check_locked_relationship(char1, char2)
	return relationship_data[key]


func build_starting_relations(char1):
	var ch1 = characters_pool.get_char_by_id(char1).get_stat('unique')
	for ch in characters:
		if ch == char1:
			continue
		var ch2 = characters_pool.get_char_by_id(ch).get_stat('unique')
		if ch2 == null:
			continue
		if worlddata.fixed_relations.has(ch1):
			if worlddata.fixed_relations[ch1].has(ch2):
				var reldata = worlddata.fixed_relations[ch1][ch2]
				for rec in reldata:
					if globals.valuecheck(rec.condition):
						relationship_data[_get_key(char1, ch)] = {status = rec.status, value = variables.relationship_base[rec.status]}
						break
		if worlddata.fixed_relations.has(ch2):
			if worlddata.fixed_relations[ch2].has(ch1):
				var reldata = worlddata.fixed_relations[ch2][ch1]
				for rec in reldata:
					if globals.valuecheck(rec.condition):
						relationship_data[_get_key(char1, ch)] = {status = rec.status, value = variables.relationship_base[rec.status]}
						break


func check_locked_relationship(char1, char2):
	var ch1 = characters_pool.get_char_by_id(char1).get_stat('unique')
	var ch2 = characters_pool.get_char_by_id(char2).get_stat('unique')
	if ch1 == null:
		return false
	if ch2 == null:
		return false
	var data = relationship_data[_get_key(char1, char2)]
	if worlddata.fixed_relations.has(ch1):
		if worlddata.fixed_relations[ch1].has(ch2):
			var reldata = worlddata.fixed_relations[ch1][ch2]
			for rec in reldata:
				if globals.valuecheck(rec.condition):
					if data.status != rec.status:
						data.status = rec.status
						data.value = variables.relationship_base[data.status]
					return true
	if worlddata.fixed_relations.has(ch2):
		if worlddata.fixed_relations[ch2].has(ch1):
			var reldata = worlddata.fixed_relations[ch2][ch1]
			for rec in reldata:
				if globals.valuecheck(rec.condition):
					if data.status != rec.status:
						data.status = rec.status
						data.value = variables.relationship_base[data.status]
					return true
	return false


#allow_romance false: the value moves and the status follows it, but no romance is tried - a thrall's
#bond grows every turn (ch_enthrall.tick) and would otherwise roll for love four times a day
func add_relationship_value(char1, char2, value = 0, allow_romance = true):
	if characters_pool.get_char_by_id(char1).is_master():
		return
	if characters_pool.get_char_by_id(char2).is_master():
		return

	if char1 == char2:
		return

	var key = _get_key(char1, char2)

	if relationship_data.has(key):
		if relationship_data[key].status in ['friends', 'lovers', 'freelovers'] && value < 0:
			value *= 0.5 #makes established relationship reduce slower
	else:
		relationship_data[key] = {value = variables.relationship_base.default, status = 'acquaintances'}

	if check_locked_relationship(char1, char2):
		return
	relationship_data[key].value += value
	relationship_data[key].value = clamp(relationship_data[key].value, 0, 100)
	update_relationship_status(relationship_data[key], char1, char2, allow_romance)


#the pair's value, or the starting one when they have no record yet; nothing is written
func get_relationship_value(char1, char2):
	var key = _get_key(char1, char2)
	if relationship_data.has(key):
		return relationship_data[key].value
	return variables.relationship_base.default


#lifts the pair to at least value (a fresh thrall's grudge against the succubus gives way to indifference)
func raise_relationship_value(char1, char2, value):
	var current = get_relationship_value(char1, char2)
	if current < value:
		add_relationship_value(char1, char2, value - current, false)


#one of the two holds the other as a thrall
func is_thrall_pair(meta1, meta2, char1, char2):
	return meta1.thrall_master == char2 or meta2.thrall_master == char1


func update_relationship_status(data, char1, char2, allow_romance = true):
	if characters.has(char1) and characters[char1].is_master():
		return
	if characters.has(char2) and characters[char2].is_master():
		return
	if char1 == char2: return

	var value = data.value
	var status = data.status
	if value <= 25:
		if status != 'rivals':
			change_relationship_status(char1, char2, 'rivals')
	elif value >= 75:
		if !['friends','lovers','freelovers'].has(status):
			change_relationship_status(char1, char2, 'friends')
		else:
			if allow_romance && randf() >= 0.2 && check_lover_possibility(data, char1, char2) && _in_same_location(char1, char2):
				attempt_romance(char1, char2)
	elif status in ['friends','lovers','freelovers'] && value >= 60:
			pass
	elif status != 'acquaintances':
		change_relationship_status(char1, char2, 'acquaintances')
	#print(data)

func get_all_possible_love_pairs():
	var friend_list = []
	for key in relationship_data:
		var data = relationship_data[key]
		if data.status == 'friends':
			friend_list.append(key)
	var love_list = []
	for key in friend_list:
		var data = relationship_data[key]
		var chars = key.split("_")
		if check_lover_possibility(data, chars[0], chars[1]):
			love_list.append(chars)
	return love_list

func get_all_lovers_pairs():
	var love_list = []
	for key in relationship_data:
		var data = relationship_data[key]
		if data.status in ['lovers', 'freelovers']:
			var chars = key.split("_")
			if characters.has(chars[0]) and !characters[chars[0]].is_master() \
			   and characters.has(chars[1]) and !characters[chars[1]].is_master():
				love_list.append(chars)
	return love_list


func attempt_romance(char1, char2):
	if characters[char1].is_master(): 
		return 
	if characters[char2].is_master(): 
		return 
	if worlddata.fixed_relations.has(char1):
		if worlddata.fixed_relations[char1].has(char2):
			return
	if worlddata.fixed_relations.has(char2):
		if worlddata.fixed_relations[char2].has(char1):
			return
	var relationship = _get_data(char1, char2)
	var chance = 0
	
	if relationship.value >= 75:
		chance += 15
#	if relationship.value >= 90:
#		chance += 10
#		if relationship.status == 'freelovers':
#			chance += 10
	
	if relationship.status == 'freelovers':
		chance = 0
	if relationship.status == 'lovers':
		chance = 0
	if checkifrelatives(char1, char2):
		if !characters[char1].check_trait('family_first'):
			chance = 0
		if !characters[char2].check_trait('family_first'):
			chance = 0
	if randf() * 100 <= chance:
		var chance2 = 0
		if characters[char1].check_trait('open_minded'):
			chance2 += 50
		if characters[char2].check_trait('open_minded'):
			chance2 += 50
		if randf() * 100 <= chance2:
			input_handler.interactive_message('character_freelovers','multichar_event',{char1 = char1, char2 = char2})
		else:
			input_handler.interactive_message('character_lovers','multichar_event',{char1 = char1, char2 = char2})


func _in_same_location(char1, char2):
	var person1 = characters_pool.get_char_by_id(char1)
	var person2 = characters_pool.get_char_by_id(char2)
	if person1.is_on_quest() or person2.is_on_quest():
		return false
	if person1.get_location() != person2.get_location():
		return false
	if person1.get_location() == ResourceScripts.game_world.mansion_location:
		if person1.xp_module.work == person2.xp_module.work:
			return true
	else:
		return true


func _build_daily_relationship_cache():
	var result = {}
	for char_id in characters:
		var person = characters[char_id]
		if person == null:
			continue
		result[char_id] = {
			person = person,
			master = person.is_master(),
			on_quest = person.is_on_quest(),
			location = person.get_location(),
			work = person.xp_module.work,
			unique = person.get_stat('unique'),
			thrall_master = person.get_stat('thrall_master'),
		}
	return result


func _daily_relationships_in_same_location(meta1, meta2):
	if meta1.on_quest or meta2.on_quest:
		return false
	if meta1.location != meta2.location:
		return false
	if meta1.location == ResourceScripts.game_world.mansion_location:
		return meta1.work == meta2.work
	return true


func _check_daily_locked_relationship(char1, char2, key, meta1, meta2):
	var data = relationship_data[key]
	var unique1 = meta1.unique
	var unique2 = meta2.unique
	# Match check_locked_relationship: fixed relations only apply when both
	# characters are unique.
	if unique1 == null or unique2 == null:
		return false
	if worlddata.fixed_relations.has(unique1):
		if worlddata.fixed_relations[unique1].has(unique2):
			for rec in worlddata.fixed_relations[unique1][unique2]:
				if globals.valuecheck(rec.condition):
					if data.status != rec.status:
						data.status = rec.status
						data.value = variables.relationship_base[data.status]
					return true
	if worlddata.fixed_relations.has(unique2):
		if worlddata.fixed_relations[unique2].has(unique1):
			for rec in worlddata.fixed_relations[unique2][unique1]:
				if globals.valuecheck(rec.condition):
					if data.status != rec.status:
						data.status = rec.status
						data.value = variables.relationship_base[data.status]
					return true
	return false


func _add_daily_relationship_value(char1, char2, value, key, cache):
	if char1 == char2 or !cache.has(char1) or !cache.has(char2):
		return
	var meta1 = cache[char1]
	var meta2 = cache[char2]
	if meta1.master or meta2.master:
		return

	var data
	if relationship_data.has(key):
		data = relationship_data[key]
		if data.status in ['friends', 'lovers', 'freelovers'] and value < 0:
			value *= 0.5
	else:
		data = {value = variables.relationship_base.default, status = 'acquaintances'}
		relationship_data[key] = data

	if _check_daily_locked_relationship(char1, char2, key, meta1, meta2):
		return
	data.value = clamp(data.value + value, 0, 100)
	update_relationship_status(data, char1, char2)


func _daily_relationship_change_same_loc(char1, char2, cache):
	var meta1 = cache[char1]
	var meta2 = cache[char2]
	if meta1.master or meta2.master:
		return
	var key = _get_key(char1, char2)
	if !relationship_data.has(key):
		_add_daily_relationship_value(char1, char2, 0, key, cache)
	var base_value = relationship_data[key].value
	var positive_weight = 66
	var negative_weight = 33

	if base_value >= 50:
		if base_value > 65:
			negative_weight = 1
		else:
			negative_weight = 33 - int(32 * (base_value - 50) / 15)
	elif base_value < 50:
		if base_value < 35:
			positive_weight = 1
		else:
			positive_weight = 66 - int(65 * (50 - base_value) / 15)

	# Same random roll as weightedrandom(), without allocating two temporary
	# arrays for every character pair.
	var positive = positive_weight >= rand_range(0, positive_weight + negative_weight)
	#a thrall's day with the succubus holding them never goes badly
	if is_thrall_pair(meta1, meta2, char1, char2):
		positive = true
	var value = int(rand_range(3, 7)) if positive else int(rand_range(-3, -7))
	_add_daily_relationship_value(char1, char2, value, key, cache)


func _advance_daily_relationships(managed = false):
	if managed: #always return a coroutine to the managed caller
		yield(globals.get_tree(), 'idle_frame')
	var cache = _build_daily_relationship_cache()
	var cleanup = []
	var slice = OS.get_ticks_msec()
	for key in relationship_data.keys():
		var chars = key.split("_")
		if chars.size() < 2 or !cache.has(chars[0]) or !cache.has(chars[1]):
			cleanup.push_back(key)
		else:
			var meta1 = cache[chars[0]]
			var meta2 = cache[chars[1]]
			if !_daily_relationships_in_same_location(meta1, meta2):
				var value = 0
				if relationship_data[key].value > 51:
					value = -4
				elif relationship_data[key].value < 50:
					value = 4
				#apart, a thrall's bond does not fade
				if value < 0 and is_thrall_pair(meta1, meta2, chars[0], chars[1]):
					value = 0
				_add_daily_relationship_value(chars[0], chars[1], value, key, cache)
		if managed and OS.get_ticks_msec() - slice >= variables.turn_frame_budget_msec:
			yield(globals.get_tree(), 'idle_frame')
			slice = OS.get_ticks_msec()
	for key in cleanup:
		relationship_data.erase(key)

	for i in range(character_order.size() - 1):
		var char1 = character_order[i]
		if !cache.has(char1) or cache[char1].master:
			continue
		for j in range(i + 1, character_order.size()):
			var char2 = character_order[j]
			if cache.has(char2) and _daily_relationships_in_same_location(cache[char1], cache[char2]):
				_daily_relationship_change_same_loc(char1, char2, cache)
			if managed and OS.get_ticks_msec() - slice >= variables.turn_frame_budget_msec:
				yield(globals.get_tree(), 'idle_frame')
				slice = OS.get_ticks_msec()


func relation_daily_change_same_loc(char1, char2):
	if characters[char1].is_master(): 
		return 
	if characters[char2].is_master(): 
		return 
	var value = 0
	if !relationship_data.has(_get_key(char1,char2)):
		add_relationship_value(char1, char2)
	var base_value = relationship_data[_get_key(char1, char2)].value
	var weights = [['positive', 66], ['negative', 33]]
	
	if base_value >= 50:
		# Reduce negative weight proportionally down to 1 when value is 65
		if base_value > 65:
			weights[1][1] = 1
		else:
			weights[1][1] = 33 - int(32 * (base_value - 50) / 15)
	
	elif base_value < 50:
		# Reduce positive weight proportionally down to 1 when value is 35
		if base_value < 35:
			weights[0][1] = 1
		else:
			weights[0][1] = 66 - int(65 * (50 - base_value) / 15)
	
	var outcome = input_handler.weightedrandom(weights)
	if outcome == 'positive':
		value = int(rand_range(3,7))
	else:
		value = int(rand_range(-3,-7))
	
	add_relationship_value(char1, char2, value)


func relationship_decay():
	var cleanup = []
	for key in relationship_data.keys():
		var chars = key.split("_")
		if characters_pool.get_char_by_id(chars[0]) == null or characters_pool.get_char_by_id(chars[1]) == null:
			cleanup.push_back(key)
			continue
		if _in_same_location(chars[0],chars[1]) == false:
			var value = 0
			if relationship_data[key].value > 51:
				value = -4
			elif relationship_data[key].value < 50:
				value = 4
			add_relationship_value(chars[0],chars[1], value)
	for id in cleanup:
		relationship_data.erase(id)


func check_lover_possibility(data, char1, char2):
	var person1 = characters_pool.get_char_by_id(char1)
	var person2 = characters_pool.get_char_by_id(char2)
	
	var endvalue = false
	
	if person1.check_work_rule("relationship") == false || person2.check_work_rule("relationship") == false:
		return endvalue
	
	if person1.get_stat('sex') == person2.get_stat('sex') && (!person1.check_trait("bisexual") || !person2.check_trait("bisexual")): 
		endvalue = false
	elif person1.get_stat('sex') == person2.get_stat('sex') && person1.check_trait("bisexual") && person2.check_trait("bisexual"): 
		endvalue = true
	elif person1.get_stat('sex') != person2.get_stat('sex'):
		endvalue = true
	
	if endvalue == true:
		if person1.check_trait("monogamous") && (has_love_status(char1) || person1.has_profession("spouse")) || person2.check_trait("monogamous") && (has_love_status(char2) || person2.has_profession("spouse") ) :
			endvalue = false
	return endvalue


#Which status changes reach the estate's activity log, and what colour the status word is given
#there. They all share one log entry type, so the colour is the only thing telling a new friendship
#from a new feud - see the "relationship" entry in EVENT_CONFIG (MansionLogModule.gd) and
#globals.mansion_activity_relationship(), which folds a turn's changes into one row.
#Sliding back to 'acquaintances' is deliberately absent: a rivalry sits at value <= 25 and lapses
#the moment it ticks to 26, so logging that pair would let one wavering couple flood the log.
const RELATIONSHIP_LOG = {
	friends = "#8fd3f4",
	lovers = "#f08fb4",
	freelovers = "#f08fb4",
	rivals = "#e0625f",
}


func change_relationship_status(char1, char2, new_status, forced = false):
	if check_locked_relationship(char1, char2):
		return
	var f = true
	var data = _get_data(char1, char2)
	if forced:
		f = false
		var old_status = data.status
		if old_status != new_status:
			f = true
			data.value = variables.relationship_base[new_status]
	
	data.status = new_status
	
	if babies.has(char1) or babies.has(char2):
		return
	if RELATIONSHIP_LOG.has(new_status) and f:
		var ch1 = characters[char1]
		var ch2 = characters[char2]
		var log_text = tr("LOG_RELATIONSHIP_STATUS") % [ch1.get_short_name(), ch2.get_short_name(),
			relationship_status_word(new_status)]
		globals.mansion_activity_relationship(log_text, new_status)
#		globals.manifest(log_text, ch1)


#The status as the log names it, in its colour. `suffix` goes inside the colour tag.
func relationship_status_word(status, suffix = ""):
	return "[color=%s]%s%s[/color]" % [
		RELATIONSHIP_LOG.get(status, "#d68fa8"),
		tr("RELATIONSHIP" + status.to_upper()).to_lower(),
		suffix,
	]

func check_relationship_status(char1, char2, status):
	#chars may be already moved out of the party (i.e. removed slave), so no direct dict access here
	var ch_1 = characters_pool.get_char_by_id(char1)
	var ch_2 = characters_pool.get_char_by_id(char2)
	if ch_1 == null or ch_2 == null:
		return false
	if ch_1.is_master():
		return false
	if ch_2.is_master():
		return false
	var key = _get_key(char1, char2)
	if !relationship_data.has(key):
		return false
	return _get_data(char1, char2).status == status

func check_if_relationship_in(char1, char2, status_arr):
	for status in status_arr:
		if check_relationship_status(char1, char2, status):
			return true
	return false

func find_all_relationship(char1):
	var array = []
	var cleanup = []
	for key in relationship_data.keys():
		var chars = key.split("_")
		var ch_1 = characters_pool.get_char_by_id(chars[0])
		var ch_2 = characters_pool.get_char_by_id(chars[1])
		if ch_1 == null or ch_2 == null:
			cleanup.push_back(key)
			continue
		if !ch_1.is_active or !ch_2.is_active:
			cleanup.push_back(key)
			continue
		if !ch_1.is_players_character or !ch_2.is_players_character:
#			cleanup.push_back(key)
			continue
		if char1 in chars:
			var dict = {relationship = relationship_data[key].status}
			if char1 == chars[0]:
				dict.char = chars[1]
			else:
				dict.char = chars[0]
			
			array.append(dict)
	
	for id in cleanup:
		relationship_data.erase(id)
	
	return array


func find_relationships_in_same_location(char1, status_arr):
	var array = []
	for rec in find_all_relationship(char1):
		if !status_arr.has(rec.relationship):
			continue
		if !_in_same_location(char1, rec.char):
			continue
		array.append(rec)
	return array


func clear_relations(char1):
	var cleanup = []
	for key in relationship_data.keys():
		var chars = key.split("_")
		if characters_pool.get_char_by_id(chars[0]) == null or characters_pool.get_char_by_id(chars[1]) == null:
			cleanup.push_back(key)
			continue
		if char1 in chars:
			cleanup.append(key)
	
	for id in cleanup:
		relationship_data.erase(id)


func has_love_status(char1):
	var cleanup = []
	var res = false
	for key in relationship_data.keys():
		var chars = key.split("_")
		if characters_pool.get_char_by_id(chars[0]) == null or characters_pool.get_char_by_id(chars[1]) == null:
			cleanup.push_back(key)
			continue
		if char1 in chars:
			var relation = relationship_data[key].status
			if relation in ["lovers", "freelovers"]:
				res = true
				break
	
	for id in cleanup:
		relationship_data.erase(id)
	
	return res


#func pos_set(value):
#	combatparty = value
#	for p in combatparty:
#		if combatparty[p] == null: continue

func advance_day(managed = false):
	if managed: #always a coroutine when managed, so the caller can yield on it
		yield(globals.get_tree(), 'idle_frame')
	update_global_cooldowns()
	var slice = OS.get_ticks_msec()
	for i in characters.values():
		i.tags.erase("no_date_day")
		i.cooldown_tick()
		i.process_event(variables.TR_DAY)
		i.quest_day_tick()
		i.fame_degrade_tick()
		i.training_day_tick()
		if managed and OS.get_ticks_msec() - slice >= variables.turn_frame_budget_msec:
			yield(globals.get_tree(), 'idle_frame')
			slice = OS.get_ticks_msec()
	if managed:
		yield(_advance_daily_relationships(true), 'completed')
	else:
		_advance_daily_relationships()

func serialize_base(): #everything but the characters, shared with globals._serialize_party_chunked
	var res = inst2dict(self).duplicate(true)
	res.characters = {}
	res.babies = {}
	return res


func serialize():
	var res = serialize_base()
	for p in characters:
		res.characters[p] = characters[p].serialize()
	for p in babies:
		res.babies[p] = babies[p].serialize()
	return res

func fix_serialization():
	for p in characters:
		characters[p] = dict2inst(characters[p])
		characters[p].fix_serialization()
	for p in babies:
		babies[p] = dict2inst(babies[p])
		babies[p].fix_serialization()
	for dir in relativesdata.values():
		if typeof(dir.father) != TYPE_STRING: dir.father = null
		if typeof(dir.mother) != TYPE_STRING: dir.mother = null
	for val in travel_groups_ref.values():
		val.priority = int(val.priority)



func fix_serialization_postload():
	# Load and import have restored all owners here. Validate before repairing any traits.
	effects_pool.validate_stored_effects()
	for p in characters:
		characters[p].fix_serialization_postload()
	for p in babies:
		babies[p].fix_serialization_postload()
	for p in characters_pool.characters:
		characters_pool.characters[p].fix_serialization_postload()
	#the household is real from here on, so the repairs game_res.fix_serialization() attempted
	#with nobody to work on - housing the bedless, moving the old farm hands onto farms - get
	#their turn now. Both are idempotent, so a save that needed neither pays only the walk.
	ResourceScripts.game_res.ensure_mansion_layout()
	check_masters_story_fame(false)#better leave it here till game finished, as story conditions may vary


func fix_import():
	for p in characters:
		characters[p].fix_import()

#slaves operations
#func unlock_mentor():
#	for p in characters:
#		if characters[p].is_master(): 
#			continue
#		for tr in variables.mentorship_list:
#			characters[p].add_trait(tr)


#travel groups
func is_travel_group_locked(group_name):
	return travel_groups_ref.has(group_name) and travel_groups_ref[group_name].get('locked', false)

func set_travel_group_locked(group_name, value):
	if !travel_groups_ref.has(group_name):
		travel_groups_ref[group_name] = {priority = 10}
	travel_groups_ref[group_name].locked = value

func make_new_travel_group_name(taken = {}):
	var used = {}
	for id in characters:
		used[characters[id].get_loc_group()] = true
	for i in range(1, 10000):
		var new_name = "Group %d" % i
		if !used.has(new_name) and !travel_groups_ref.has(new_name) and !taken.has(new_name):
			return new_name
	return "Error name"

func get_travel_group_priority(group_name):
	if travel_groups_ref.has(group_name):
		return travel_groups_ref[group_name].get('priority', 10)
	return 10

func sort_by_travel_group_priority(first_id, second_id):
	return get_travel_group_priority(characters[first_id].get_loc_group()) < get_travel_group_priority(characters[second_id].get_loc_group())

#the exploring party's group, else the next unlocked group standing there in map order, else a new one
func get_travel_group_for_newcomer(loc_id):
	var candidates = []
	var active_location = input_handler.active_location
	if active_location != null and active_location.get('id') == loc_id and active_location.has('group'):
		candidates.append_array(active_location.group.values())
	var others = characters.keys()
	others.sort_custom(self, 'sort_by_travel_group_priority')
	candidates.append_array(others)
	for id in candidates:
		if !characters.has(id) or !characters[id].travel.check_location(loc_id, true):
			continue
		var group_name = characters[id].get_loc_group()
		if !is_travel_group_locked(group_name):
			return group_name
	return make_new_travel_group_name()

#leavers whose group partly stays behind share a fresh name, so the old name stays with those left
#behind - otherwise the map renames whichever copy it meets second, often the ones who stayed
func split_leaving_travel_group(ids):
	var new_names = {}
	for id in ids:
		if !characters.has(id):
			continue
		var person = characters[id]
		var group_name = person.get_loc_group()
		if !new_names.has(group_name):
			new_names[group_name] = group_name
			for other_id in characters:
				var other = characters[other_id]
				if !ids.has(other_id) and other.get_loc_group() == group_name and other.travel.location == person.travel.location:
					new_names[group_name] = make_new_travel_group_name()
					if is_travel_group_locked(group_name):
						set_travel_group_locked(new_names[group_name], true)
					break
		person.set_loc_group(new_names[group_name])


func add_slave(person, child = false):
	if is_travel_group_locked(person.get_loc_group()):
		person.set_loc_group(get_travel_group_for_newcomer(person.travel.location))
	if child:
		characters_pool.move_baby_to_state(person.id)
	else:
		characters_pool.move_to_state(person.id)
	person.is_players_character = true
	person.is_active = true
	person.remove_stat_bonus('price', 'add_part2')
#	character_order.push_back(person.id)
	if person.is_unique():
		ResourceScripts.game_world.easter_egg_characters_acquired.append(person.get_stat('unique'))
		input_handler.achievements.try_add_char_achimnt(person.get_stat('unique'))
	person.fill_masternoun()
	person.set_stat('metrics_ownership', ResourceScripts.game_globals.get_date()[0])
	person.training.acquired_turn = ResourceScripts.game_globals.get_turn()
	globals.text_log_add("char","New character acquired: " + person.get_short_name() + ". ")
	globals.emit_signal("slave_added")
	#a new arrival takes a free bed on their own - nobody should have to place them by
	#hand before the turn will run
	ResourceScripts.game_res.autohouse_character(person)
	gui_controller.nav_panel.build_accessible_locations()
	for prof in person.get_professions():
		input_handler.achievements.try_add_prof_achimnt(prof)


func remove_slave(tempslave, permanent = false):
	if !has_char(tempslave.id): return #already removed, i.e. a scene effect firing after the char was let go
	check_breakdown_on_char_loss(tempslave)#not sure, if it should be done only on permanent=true
	if !tempslave.is_unavaliable():
		tempslave.remove_from_travel()
		tempslave.remove_from_task()
	tempslave.unequip_all()
	tempslave.clear_training()
	tempslave.clear_enthrall()
	tempslave.process_event(variables.TR_REMOVE)
	characters_pool.move_to_pool(tempslave.id)
	#out of the household means out of the bed: every way of leaving that funnels through here
	#- sold, released, given away, banished - used to leave the room holding their id
	ResourceScripts.game_res.unhouse_character(tempslave.id)
	tempslave.is_players_character = false
	if permanent: 
		clear_relations(tempslave.id)
		tempslave.is_active = false
	character_order.erase(tempslave.id)
#	input_handler.update_slave_list()
	input_handler.queue_slave_list_rebuild()
	gui_controller.mansion.set_active_person(ResourceScripts.game_party.get_master())
	gui_controller.nav_panel.build_accessible_locations()


func has_char(id):
	return (characters.has(id) or babies.has(id))


func clear_heroes():
	for p in characters:
		characters[p].is_active = false
	characters_pool.cleanup()


func get_weekly_tax():
	var tax = 0
	for ch in characters.values():
		tax += ch.get_weekly_tax()
	return tax


#The household's share of the week's bill, one record per person the estate actually pays for.
#The same walk as get_weekly_tax() above with the names kept - that one stays as the cheap total
#the clock tooltip and the character card ask for several times a frame, and it stays the only
#place that decides whether somebody is paid for at all, so the two can never name a different
#roster. The parts behind the sum cost a second calculate_price() per servant, once a week.
#
#Biggest charge first: this is read as a bill, and the line worth acting on is the top one.
#Folded into the ledger, and from there into the log, by game_res.collect_weekly_expenses().
func collect_weekly_upkeep():
	var records = []
	for ch in characters.values():
		var amount = ch.get_weekly_tax()
		if amount <= 0:
			continue
		records.append({amount = amount, key = "MANSION_ACTIVITY_UPKEEP_CHARACTER",
			values = [ch.get_short_name(), amount, ch.get_upkeep(), ch.get_value_upkeep()]})
	records.sort_custom(self, "_sort_by_expense")
	return records


func _sort_by_expense(a, b):
	return a.amount > b.amount


#arguable here
func update_global_cooldowns():
	for i in global_skills_used.duplicate():
		global_skills_used[i] -= 1
		if global_skills_used[i] <= 0:
			global_skills_used.erase(i)

#A save being loaded drops the dictionaries straight out of the file into characters and only
#turns them back into characters later, in fix_serialization(). game_res.fix_serialization()
#runs before that one and emits 'update_clock'/'rooms_changed' on the way, and globals.LoadGame()
#yields a frame between the two - so the clock, which survives the load, gets to read the party
#while it is still a pile of dictionaries. The conversion pass never yields, so either everybody
#is a character or nobody is: the first entry answers for the whole roster.
func is_deserialized():
	for i in characters.values():
		return i is Object
	return true


#food items the party is expected to get through in a day, assuming everyone keeps
#eating their current first choice
func get_food_consumption():
	if !is_deserialized(): return 0 #a save is still being unpacked
	var counter = 0.0
	for i in characters.values():
		for food in i.predict_food().values():
			counter += food
	return int(ceil(counter))


func predict_char_event():
	var res = 1000
	if !is_deserialized(): return res
	for i in characters.values():
		var tmp = i.predict_preg_time()
		if tmp != null and tmp < res:
			res = tmp
	return int(ceil(res))

#finders
func get_master():
	for i in characters.values():
		if i.has_profession("master"):
			return i
	return null

func get_spouse():
	var tmp = characters_pool.get_char_by_id(ResourceScripts.game_progress.spouse) 
	if tmp == null: return null
	if !tmp.is_active: return null
	if !tmp.is_players_character: return null
	return tmp


func get_unique_slave(code):
	for i in characters.values():
		if i.get_stat('unique') == code:
			return i
	return null


func has_nonunics():
	for i in characters.values():
		if i.is_master(): continue
		if i.is_unique(): continue
		return true
	return false

func get_character_by_pos(pos):
	if combatparty[pos] == null: return null
	return characters[combatparty[pos]]

#checks
func if_unique_available(name):
	for h in characters.values():
		if h.get_stat('unique') == name:
			if h.is_on_quest():
				return false
			else:
				return true
	return false

func if_master_is_beast(boolean):
	var character = get_master()
	if character == null:
		return false
	return character.checkreqs([{code = 'race_is_beast', check = boolean}])

func if_master_has_stat(name, operant, value):
	var character = get_master()
	if character == null:
		return false
	return input_handler.operate(operant, character.get(name), value)


func check_profession_limit(name, value):
	var counter = 0
	for i in characters.values():
		if i.has_profession(name):
			counter += 1
	return counter < value

func heal_full_party():
	for i in characters.values():
		i.heal(i.hp)


func get_characters_for_task(tsk):
	var res = 0
	for i in characters.values():
		if i.get_work() == tsk:
			res += 1
	return res


#per food item, keyed by item code
func calculate_food_consumption():
	var res = {}
	if !is_deserialized(): return res
	for i in characters.values():
		var tmp = i.predict_food()
		for food in tmp:
			if res.has(food): res[food] += tmp[food]
			else: res[food] = tmp[food]
	return res


func get_farm():
	for i in range(ResourceScripts.game_res.get_farm_slots()):
		var slot = 'slot%d' % i
		if !farming_slots.has(slot):
			farming_slots[slot] = null
		if farming_slots[slot] == null:
			continue
		if !characters.has(farming_slots[slot]):
			farming_slots[slot] = null
			continue
		var person = characters[farming_slots[slot]]
		if !person.is_active:
			farming_slots[slot] = null
			continue
		if !ResourceScripts.game_res.is_farming_work(person.get_work()):
			farming_slots[slot] = null
			continue
	return farming_slots


func remove_char_from_farm(ch_id):
	for slot in farming_slots:
		if farming_slots[slot] == ch_id:
			farming_slots[slot] = null


#reworked from globals
func get_relatives_data(id):
	if !relativesdata.has(id):
		return null
	return relativesdata[id]


func connectrelatives_old(person1, person2, way):
	if person1 == null || person2 == null:
		return
	if relativesdata.has(person1.id) == false:
		createrelativesdata(person1)
	if relativesdata.has(person2.id) == false:
		createrelativesdata(person2)
	if way in ['mother','father']:
		var entry = relativesdata[person1.id]
		entry.children.append(person2.id)
		for i in entry.children:
			if i != person2.id:
				var entry2 = ResourceScripts.game_party.relativesdata[i]
				connectrelatives_old(person2, entry2, 'sibling')
		entry = ResourceScripts.game_party.relativesdata[person2.id]
		entry[way] = person1.id
		if typeof(person1) != TYPE_DICTIONARY && typeof(person2) != TYPE_DICTIONARY:
			add_relationship_value(person1.id, person2.id, 25)
			#globals.addrelations(person1, person2, 200)
	elif way == 'sibling':
		var entry = ResourceScripts.game_party.relativesdata[person1.id]
		var entry2 = ResourceScripts.game_party.relativesdata[person2.id]
		if entry.siblings.has(entry2.id) == false: entry.siblings.append(entry2.id)
		if entry2.siblings.has(entry.id) == false: entry2.siblings.append(entry.id)
		for i in entry.siblings + entry2.siblings:
			if !ResourceScripts.game_party.relativesdata[i].siblings.has(entry.id) && i != entry.id:
				ResourceScripts.game_party.relativesdata[i].siblings.append(entry.id)
			if !ResourceScripts.game_party.relativesdata[i].siblings.has(entry2.id) && i != entry2.id:
				ResourceScripts.game_party.relativesdata[i].siblings.append(entry2.id)
			if !entry.siblings.has(i) && i != entry.id:
				entry.siblings.append(i)
			if !entry2.siblings.has(i) && i != entry2.id:
				entry2.siblings.append(i)

		if typeof(person1) != TYPE_DICTIONARY && typeof(person2) != TYPE_DICTIONARY:
			add_relationship_value(person1.id, person2.id, 5)
			#globals.addrelations(person1, person2, 0)


func connectrelatives(id1, id2, way): #id1 - child, 'main' char in this construction
	if !relativesdata.has(id1):
		var person = characters_pool.get_char_by_id(id1)
		if person == null: 
			print('error - try to connect nonexisting character %s with no relatives record at the correct data state' % id1)
			return
		createrelativesdata(person)
	var data1 = relativesdata[id1]
	if !relativesdata.has(id2):
		var person = characters_pool.get_char_by_id(id2)
		if person == null: 
			print('error - try to connect nonexisting character %s with no relatives record at the correct data state' % id2)
			return
		createrelativesdata(person)
	var data2 = relativesdata[id2]
	match way:
		'mother', 'father':
			data1[way] = id2
			connect_parent(id1, id2)
			add_relationship_value(id1, id2, 25)
			#globals.addrelations(characters_pool.get_char_by_id(id1), characters_pool.get_char_by_id(id2), 200)
		'sibling':
			data1.siblings.push_back(id2)
			connect_siblings(id1, id2)
			add_relationship_value(id1, id2, 5)
			#globals.addrelations(characters_pool.get_char_by_id(id1), characters_pool.get_char_by_id(id2), 0)

func connect_parent(id1, id2): #id1 - child, 'main' char in this construction, so data1 should be configured partially properly at the point of callback
	var data1 = relativesdata[id1]
	var data2 = relativesdata[id2]
	if data2.children.has(id1):
		print('possibly duplicating relatives connection %s to %s' % [id1, id2])
		return
	data2.children.push_back(id1)
	for id in data2.children:
		if id == id1: continue
		if data1.siblings.has(id): continue
		data1.siblings.push_back(id)
	for id in data1.siblings:
		connect_siblings(id1, id)

func connect_siblings(id1, id2): #id1 - child, 'main' char in this construction, so data1 should be configured properly at the point of callback
	var data1 = relativesdata[id1]
	var data2 = relativesdata[id2]
	if data2.siblings.has(id1):
		return #possibly incorrect in case of inconsistent data
	else:
		data2.siblings.push_back(id1)
	#consistensy check
	for id in data2.siblings:
		if id == id1: continue
		if data1.siblings.has(id): continue
		if check_common_parents(id1, id) > 0:
			print("warning - %d was lost from its parent's relations" % id) 
			data1.siblings.push_back(id)
			connect_siblings(id1, id)

func check_common_parents(id1, id2): #derived relation - for partially correct data state
	var res = 0
	if !relativesdata.has(id1):
		print('warning - relatives data references character %s with no data in unstable state by undirect request' % id1)
		var person = characters_pool.get_char_by_id(id1)
		if person == null: 
			print('warning - relatives data references unexisting character %s with no relatives record ' % id1)
			return 0
		createrelativesdata(person)
	var data1 = relativesdata[id1]
	if !relativesdata.has(id2):
		print('warning - relatives data references character %s with no data in unstable state by undirect request' % id2)
		var person = characters_pool.get_char_by_id(id2)
		if person == null: 
			print('warning - relatives data references unexisting character %s with no relatives record ' % id2)
			return 0
		createrelativesdata(person)
	var data2 = relativesdata[id2]
	for i in ['mother','father']:
		if data1[i] == null: continue
		for j in ['mother','father']:
			if data2[j] == null: continue
			if data1[i] == data2[j]:
				res += 1
	return res


func createrelativesdata(person):
	var newdata = {
		name = person.get_full_name(), 
		id = person.id, 
		race = person.get_stat('race'), 
		sex = person.get_stat('sex'),
		mother = null, 
		father = null, 
		siblings = [], 
#		halfsiblings = [], not used 
		children = []
	}
	relativesdata[person.id] = newdata

func clearrelativesdata(id): #not used but mb useful later 
	var entry
	if relativesdata.has(id):
		entry = relativesdata[id]
		
		for i in ['mother','father']:
			if relativesdata.has(entry[i]):
				var entry2 = relativesdata[entry[i]]
				entry2.children.erase(id)
		for i in entry.siblings:
			if relativesdata.has(i):
				var entry2 = relativesdata[i]
				entry2.siblings.erase(id)
		
		relativesdata.erase(id)

func checkifrelatives(id1, id2):
	var data1
	var data2
	if !relativesdata.has(id1):
		var person = characters_pool.get_char_by_id(id1)
		if person == null: return false
		createrelativesdata(person)
	data1 = relativesdata[id1]
	if !relativesdata.has(id2):
		var person = characters_pool.get_char_by_id(id2)
		if person == null: return false
		createrelativesdata(person)
	data2 = relativesdata[id2]
	for i in ['mother','father']:
		if str(data1[i]) == id2 or str(data2[i]) == id1:
			return true
	if data2.siblings.has(id1) or data1.siblings.has(id2): #double-check
		return true
	return false


func add_fate(ch_id, value):
	if !relativesdata.has(ch_id):
		var person = characters_pool.get_char_by_id(ch_id)
		if person == null: return
		createrelativesdata(person)
	var data = relativesdata[ch_id]
	data.fate = value

func force_update_portraits():
	for id in characters:
		var person = characters_pool.get_char_by_id(id)
		if person == null: 
			return
		person.update_prt()


func check_breakdown_on_char_loss(lost_char):
	for ch in characters.values():
		if ch.id == lost_char.id: continue
		ch.try_breakdown_on_char_loss(lost_char)

func check_masters_story_fame(manifest = true):
	var fame = 1
	if globals.valuecheck({type = 'decision', value = 'act3_finish', check = true}):
		fame = 5
	elif globals.valuecheck({type = 'decision', value = 'act1_finish', check = true}):
		fame = 4
	elif globals.valuecheck({type = "quest_completed", name = "divine_symbol_quest", check = true}):
		fame = 3
	elif globals.valuecheck({type = "quest_completed", name = "election_global_quest", check = true}):
		fame = 2
	
	var chara = get_master()
	chara.set_stat("fame", fame)
	if manifest:
		chara.log_me(chara.translate(tr("FAME_RISE_MANIFEST")) % tr(chara.get_fame_bonus('name')))


func build_relationship_buff_names_text(person, statuses):
	var names = []
	for rec in find_relationships_in_same_location(person.id, statuses):
		var ch = characters_pool.get_char_by_id(rec.char)
		if ch != null:
			names.append(ch.get_short_name())
	if names.empty():
		return ''
	return "\n" + tr("TRAITEFFECTRELATIONCHARACTERS") % PoolStringArray(names).join(", ")
