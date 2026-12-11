extends Reference
#extends Node

var questcounter = 0

var decisions = []
var active_quests = []
var completed_quests = []
var areaprogress = {}
var currentarea
var active_tutorials = []
var seen_tutorials = []
var show_tutorial = false
var intro_tutorial_seen = false
var unlocked_classes = []

var seen_dialogues = []
var selected_dialogues = []
var seen_events = []
var daily_dialogues = []

var stored_events = {
	timed_events = [],
}

var completed_locations = {}

var days_from_last_church_quest = 0

var spouse = null
var marriage_completed = false

#uniques met before faiths existed got theirs (globals.repair_unique_faiths)
var unique_faiths_set = false


var work_quests_finished = []

var dialogue_local_counters = {}

var planned_mansion_events = []
var planned_loc_events = {}


var master_points = 1
var master_starting_factor_bonus = 0

var char_events = {
	interval = -1,
	hours_past = 0,
	unplayed_events = []
}

var arena = {
	last_reset_date = -1,
	group_limit = 0,
	finished = false,
	next_reward = {}
}

var slave_quests = {
	factions = {
		obsidian = {
			rating = 0,
			price_factor = 0.0
		},
		dravenmoor = {
			rating = 0,
			price_factor = 0.0
		},
		verdant = {
			rating = 0,
			price_factor = 0.0
		},
		ironhold = {
			rating = 0,
			price_factor = 0.0
		},
		crimson = {
			rating = 0,
			price_factor = 0.0
		},
		gilded = {
			rating = 0,
			price_factor = -0.1
		},
		azure = {
			rating = 0,
			price_factor = 0.0
		},
		stonebreaker = {
			rating = 0,
			price_factor = 0.0
		},
		chalice = {
			rating = 0,
			price_factor = 0.0
		},
		loom = {
			rating = 0,
			price_factor = 0.2
		},
		ashen = {
			rating = 0,
			price_factor = 0.0
		},
		ironvein = {
			rating = 0,
			price_factor = 0.0
		},
	},
	#the slaver rank; older saves get it from slave_quests.fix_serialization()
	rank = 'D',
	rank_xp = 0,
	rank_sales = 0,
	next_id = 0,
	quest_pool = {},
	tokens = 0,
	last_reroll_date = -1,
	top_sales = 0,
	bought = [],
}

var expeditions = {
	next_id = 0,
	active = [],
	reports = [],
}


func _init():
	globals.connect("hour_tick", self, 'check_timed_events')

func serialize():
	var res = inst2dict(self).duplicate(true)
	
	#arena
	if arena.next_reward.has("items"):
		var items = arena.next_reward.items
		res.arena = arena.duplicate(true)
		for num in range(0, items.size()):
			res.arena.next_reward.items[num] = (inst2dict(items[num]))
	
	return res

func fix_serialization():
	days_from_last_church_quest = int(days_from_last_church_quest)
	var tmp = []
	for line in seen_dialogues:
		if input_handler.if_translation_key(line):
			tmp.push_back(line)
	seen_dialogues = tmp
	master_points = int(master_points)
	master_starting_factor_bonus = int(master_starting_factor_bonus)
	
	#marriage spouse fix
	if spouse!= null and !globals.valuecheck({type = 'has_spouse', check = true}) and !marriage_completed:
		var clear = []
		for i in range(active_quests.size()):
			var q = active_quests[i]
			if q.code.begins_with('marriage_'):
				clear.push_front(i)
		for i in clear:
			print("removed questdata:")
			print(active_quests[i])
			active_quests.remove(i)
		for q in completed_quests.duplicate():
			if q.begins_with("marriage"):
				print("removed comquestdata: " + q)
				completed_quests.erase(q)
		for line in seen_dialogues.duplicate():
			if line.begins_with("MARRIAGE"):
				print("removed dialogue: " + line)
				seen_dialogues.erase(line)
		for line in selected_dialogues.duplicate():
			if line.begins_with("MARRIAGE"):
				print("removed dialogue: " + line)
				selected_dialogues.erase(line)

	#Grasha took Kurdan's place, and the mines scenes now read her decision names
	var renamed_decisions = {KurdanRecruited = 'GrashaRecruited', KurdanFollowing = 'GrashaFollowing', KurdanKnightPaladinRoute = 'GrashaKnightPaladinRoute', kurdan_recruited = 'grasha_recruited'}
	for old_code in renamed_decisions:
		if decisions.has(old_code):
			decisions.erase(old_code)
			input_handler.append_not_duplicate(decisions, renamed_decisions[old_code])

	if !seen_events.has("kuro3_init_1") && !timed_event_exists("kuro3_init_1") && completed_quests.has('kuro_errand_quest'):
		globals.common_effects([{code = 'add_timed_event', value = "kuro3_init_1", args = [{type = 'add_to_date', date = [4,4], hour = 1}]}])
	if !seen_events.has("mae_initiate_start") && !timed_event_exists("mae_initiate_start") && seen_events.has("after_ritual_good_2_1_2"):
		globals.common_effects([{code = 'add_timed_event', value = "mae_initiate_start", args = [{type = 'add_to_date', date = [3,3], hour = 1}]}])
	if !seen_events.has("heleviel_quest_1") and ResourceScripts.game_party.get_unique_slave('heleviel') != null:
		globals.common_effects([{code = 'plan_mansion_event', value = "heleviel_quest_1"}])
	#the scene is lira_quest3_intro_1 - no underscore before the 3. Scheduling the misspelling
	#put a code with no scene on the timetable, and check_timed_events() died on the lookup the
	#hour it came due, taking down whatever else was due that same hour
	if !seen_events.has("lira_quest3_intro_1") && !timed_event_exists("lira_quest3_intro_1") && completed_quests.has('lira_quest_2') && !completed_quests.has('lira_quest_3'):
		globals.common_effects([{code = 'add_timed_event', value = "lira_quest3_intro_1", args = [{type = 'add_to_date', date = [3,3], hour = 1}]}])
	
	#act 5 came after these saves reached the act 4 end card; off until act 5 is finished
#	var act4_road = get_active_quest("act4_road_project_quest")
#	if act4_road != null and act4_road.stage == "story_end" and !seen_events.has("act5_opening_1") and !timed_event_exists("act5_opening_1"):
#		globals.common_effects([{code = 'add_timed_event', value = "act5_opening_1", args = [{type = 'add_to_date', date = [1, 1], hour = 1}]}])
	if !seen_events.has("mae_druid_event_start") && !timed_event_exists("mae_druid_event_start") && seen_events.has("mae_search_complete_final"):
		globals.common_effects([
			{code = "add_timed_event", value = "mae_druid_event_start", args = [{type = "add_to_date", date = [2, 2], hour = 2}]},
			{code = "add_timed_event", value = "mae_spirit_quest_initiate", args = [{type = "add_to_date", date = [4, 4], hour = 1}]}
		])
	if !seen_events.has("lira_quest_1_intro") && !timed_event_exists("lira_quest_1_intro") && ResourceScripts.game_party.get_unique_slave('lira') != null:
		globals.common_effects([
			{code = "add_timed_event", value = "lira_quest_1_intro", args = [{type = "add_to_date", date = [3, 3], hour = 1}]},
		])
	if !seen_events.has("jean_sidequest_start") and ResourceScripts.game_party.get_unique_slave('jean') != null:
		globals.common_effects([{code = 'plan_mansion_event', value = "jean_sidequest_start"}])
	if !seen_events.has("act4_road_courier_1") && !timed_event_exists("act4_road_courier_1") && globals.valuecheck({type = 'any_quest_stage', value = 'sebastian_railroad_quest', stages = ['sebastian_route_complete', 'church_protected_complete']}):
		globals.common_effects([{code = "add_timed_event", value = "act4_road_courier_1", args = [{type = "add_to_date", date = [2, 2], hour = 1}]}])
	
	
	
	#char_events
	char_events.interval = int(char_events.interval)
	char_events.hours_past = int(char_events.hours_past)
	
	#arena
	arena.last_reset_date = int(arena.last_reset_date)
	arena.group_limit = int(arena.group_limit)
	if arena.next_reward.has("items"):
		var items = arena.next_reward.items
		for num in range(0, items.size()):
			items[num] = dict2inst(items[num])
			if items[num].type == 'gear':
				items[num].fix_gear()
	
	#old quests
	var clear_quests = []
	for num in range(active_quests.size()):
		var quest = active_quests[num]
		if !scenedata.quests.has(quest.code):
			clear_quests.append(num)
			continue
		if !scenedata.quests[quest.code].stages.has(quest.stage):
			if (scenedata.old_quest_stages.has(quest.code)
					and scenedata.old_quest_stages[quest.code].has(quest.stage)):
				active_quests[num].stage = scenedata.old_quest_stages[quest.code][quest.stage]
			else:
				print(scenedata.error_stage.descript % [quest.code, quest.stage])
	for num in clear_quests:
		print("Removing old quest %s" % active_quests[num].code)
		active_quests.remove(num)
	if !globals.compare_version(ResourceScripts.game_globals.original_version, '0.14.3') and !seen_events.has("emp_city_init") and !timed_event_exists("emp_city_init"):
		globals.common_effects([{code = "add_timed_event", value = "emp_city_init", args = [{type = "add_to_hour", hour = [1, 1]}]}])
	
	ResourceScripts.slave_quests.fix_serialization()
	ResourceScripts.expeditions.fix_serialization()


func fix_import():#this is the most questionable fix
	var tmp = []
	for i in active_quests:
		if !scenedata.quests.has(i.code): continue
		var data = scenedata.quests[i.code]
		var record = i.duplicate()
		record.stage = 0
		tmp.push_back(record)
	active_quests = tmp

#finders
func get_active_quest(code):
	for i in active_quests:
		if i.code == code:
			return i
	return null


func get_time_of_event(ev):
	var res = {date = -1, hour = -1}
	for req in ev.reqs:
		if req.type == 'date':
			res.date = req.value
		if req.type == 'hour':
			res.hour = req.value
	return res

#A missed hour used to be final. Both halves of a timed event's schedule are checked with
#'eq', so an event the tick never saw kept its old date and sat in the list for the rest of
#the save - which is how a single skipped morning froze three questlines at once. Anything
#whose day has already gone by is offered again here.
#The catch-up is pinned to the first hour of the day for two reasons: a letter still arrives
#with the morning instead of at dusk, and a scene that reschedules itself through
#'repeat_next_day' still waits a day between tries. That handler adds one to a date that is
#already in the past, so without the pin it would retry every single hour.
func event_is_overdue(ev):
	if int(ResourceScripts.game_globals.hour) != 1:
		return false
	var time = get_time_of_event(ev)
	if time.date == -1 or time.hour == -1:
		return false #no schedule to be late for
	return int(time.date) < int(ResourceScripts.game_globals.date)


#Two kinds of event are due but must not be caught up on.
#  loan_event* - the variation that plays when the money is not on hand ends in lose_game, and
#                a bill from fifty days ago would decide that against a balance which has
#                nothing to do with the day it was owed. The entry is left in place rather
#                than dropped, so nothing is silently written off.
#  a quest action naming a quest already finished - progress_quest appends the quest back onto
#                active_quests when it fails to find it there, so a stale stage would put a
#                closed quest back in the journal and re-open the locations that key off it.
#                Only the catch-up path is guarded: an event firing on its own hour keeps the
#                behaviour it has always had.
func overdue_event_allowed(ev):
	if ev.has('action'):
		if ev.action == 'quest' and ev.code is Dictionary and ev.code.has('quest'):
			return !completed_quests.has(ev.code.quest)
		return true
	if ev.code is String and ev.code.begins_with('loan_event'):
		return false
	return true


func check_timed_events():
	var deleting_events = []
	#a pending event was handed to the scene queue but never reached the screen. that queue
	#is not saved and gets dropped on any scene swap or on quitting, so re-offer the event
	#here instead of losing it - it stays on the schedule until it really opens
	for i in stored_events.timed_events.duplicate():
		if !i.has('pending'): continue
		if !scenedata.scenedict.has(i.code): continue #removed content, nothing to show
		if input_handler.event_awaiting_display(i.code): continue
		input_handler.interactive_message(i.code, 'story_event', {timed_event = true})
	#the copy is needed because a scene that opens right away strikes its own entry off
	for i in stored_events.timed_events.duplicate():
		if i.has('pending'): continue
		var overdue = false
		if !globals.checkreqs(i.reqs):
			if !event_is_overdue(i): continue
			overdue = true
		#a code with nothing behind it in the scene table used to abort this loop at the
		#lookup further down, taking every event still to be checked with it - and since the
		#schedule matches on 'eq', those were then late for good. start_event() carries the
		#same guard for the display side
		if !i.has('action') and !scenedata.scenedict.has(i.code):
			print("timed event dropped, no scene for code: " + str(i.code))
			deleting_events.append(i)
			continue
		if overdue and !overdue_event_allowed(i):
			continue
		if i.has('action'): # it's for action_to_date
			match i.action:
				'decision':
					if !ResourceScripts.game_progress.decisions.has(i.code):
						ResourceScripts.game_progress.decisions.append(i.code)
				'remove_decision':
					if ResourceScripts.game_progress.decisions.has(i.code):
						ResourceScripts.game_progress.decisions.erase(i.code)
				'quest':
					globals.common_effects([{code = 'progress_quest', value = i.code.quest, stage = i.code.stage}])
				'affect_unique_character':
					var k = ResourceScripts.game_party.get_unique_slave(i.code.name.to_lower())
					if k != null:
						k.affect_char(i.code)
			deleting_events.append(i)
#			if (int(ResourceScripts.game_globals.date) % input_handler.globalsettings.autosave_frequency == 0) and int(ResourceScripts.game_globals.hour) == 1:
#				globals.autosave(true)
			continue
		var event = scenedata.scenedict[i.code]
		var failed = false
		if event.has('reqs'):
			for k in event.reqs:
				if globals.valuecheck(k) == false:
					failed = true
					if k.has('negative'):
						match k.negative:
							'repeat_next_day':
								for j in i.reqs:
									if j.type in ['date']:
										j.value += 1
										break
							'repeat_next_turn':
								var add_day = false
								for j in i.reqs:
									if j.type in ['hour']:
										j.value += 1
										if j.value > variables.HoursPerDay:
											j.value = 1
											add_day = true
										break
								if add_day:
									for j in i.reqs:
										if j.type in ['date']:
											j.value += 1
											break
							'cancel':
								deleting_events.append(i)
		if failed:
			pass
#			gui_controller.clock.continue_timer = true
		else:
			#not deleted here - consume_timed_event() strikes it off once the scene really
			#opens, so a queue that gets dropped before that does not take the event with it
			i.pending = true
			input_handler.interactive_message(i.code, 'story_event', {timed_event = true})
	for i in deleting_events:
		stored_events.timed_events.erase(i)


#called from input_handler.start_event() at the point the event actually opens
func consume_timed_event(code):
	for i in stored_events.timed_events:
		if i.has('action'):
			continue
		if i.has('pending') and i.has('code') and i.code == code:
			stored_events.timed_events.erase(i)
			return true
	return false


func fix_event_duplicate(code):
	var tres = null
	var tmp = []
	for i in stored_events.timed_events:
		if i.has('action'):
			continue
		if i.has("code") and i.code == code:
			if tres == null:
				tres = i
			else:
				var f = true
				for req in range(i.reqs.size()):
					var req1 = i.reqs[req]
					var req2 = tres.reqs[req]
					if req1.value > req2.value:
						tmp.push_back(tres)
						tres = i
						f = false
						break
					elif req1.value < req2.value:
						tmp.push_back(i)
						f = false
						break
				if f:
					tmp.push_back(i)
	for ev in tmp:
		stored_events.timed_events.erase(ev)


func timed_event_exists(event):
	for i in stored_events.timed_events:
		if i.has('action'):
			continue
		if i.has("code") and i.code == event:
			return true
	return false

func if_has_area_progress(value, operant, area):
	if !areaprogress.has(area):return false
	return input_handler.operate(operant, areaprogress[area], value)


func if_class_unlocked(name, value, operant):
	return input_handler.operate(operant, unlocked_classes.has(name), value)


func if_time_passed(value, quest):
	var check = false
	match quest:
		"aliron_church":
			check = days_from_last_church_quest > value
	return check

func reset_day_count(quest):
	match quest:
		"aliron_church":
			days_from_last_church_quest = 0


func operate_counter(c_name, c_op):
	if !dialogue_local_counters.has(c_name):
		dialogue_local_counters[c_name] = 0
	match c_op:
		'+': dialogue_local_counters[c_name] += 1
		'-': dialogue_local_counters[c_name] -= 1
		_: dialogue_local_counters[c_name] = c_op


func counter_cond(c_name, c_op, value):
	if !dialogue_local_counters.has(c_name):
		dialogue_local_counters[c_name] = 0
	return input_handler.operate(c_op, dialogue_local_counters[c_name], value)

func get_counter(c_name):
	if !dialogue_local_counters.has(c_name):
		dialogue_local_counters[c_name] = 0
	return dialogue_local_counters[c_name]

func if_quest_active(id):
	if completed_quests.has(id): return false
	for q in active_quests:
		if q.code == id:
			return true
	var qdata = ResourceScripts.game_world.get_quest_by_id(id)
	if qdata != null and !(qdata.state in ['complete', 'failed']):
		return true
	return false

#planned_loc_events, theoretically, can be used for any location, while it's id is unique,
#including mansion (by incorporating planned_mansion_events functionality in planned_loc_events),
#but for now I'll make it only for cities
func plan_loc_event(loc, event):
	if !planned_loc_events.has(loc):
		planned_loc_events[loc] = []
	if planned_loc_events[loc].has(event):
		return
	planned_loc_events[loc].append(event)

func try_planned_loc_event(loc):
	if !planned_loc_events.has(loc):
		return
	
	var to_rem = []
	for loc_event in planned_loc_events[loc]:
		if !scenedata.scenedict.has(loc_event): #removed or misspelled content, drop the plan
			print("planned location event dropped, no scene for code: " + str(loc_event))
			to_rem.append(loc_event)
			continue
		if globals.checkreqs(scenedata.scenedict[loc_event].reqs.duplicate(true)):#is duplicate() truly needed?
			input_handler.interactive_message(loc_event, '', {})
			to_rem.append(loc_event)
	
	for rem in to_rem:
		planned_loc_events[loc].erase(rem)
	if planned_loc_events[loc].empty():
		planned_loc_events.erase(loc)


func get_default_materials(): 
	if decisions.has('act3_finish'):
		return 't6'
	if decisions.has('act2_finish'):
		return 't5'
	if decisions.has('act1_finish') and true:
		return 't4'
	if decisions.has('act1_finish'):
		return 't3'
	if decisions.has('act1_start'):
		return 't2'
	return 't1' #any



func get_materials_from_conds(data):
	for tier in data:
		if globals.checkreqs(data[tier]):
			return tier
	return get_default_materials()


func can_gather_item(mat_id):
	var tmp = Items.material_tiers[get_default_materials()]
	var matdata = Items.materiallist[mat_id]
	if matdata.type in ['food'] or ResourceScripts.game_globals.diff_free_gather:
		return true
	return tmp.has(mat_id)

