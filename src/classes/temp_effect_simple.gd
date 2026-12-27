extends base_effect
class_name temp_e_simple
#temp effect with unlimited stacking and icon for each instance
#to limit stacking use counting methods in combatant and reset duration (make sure not to use parent linkings for limited stackable temps)
#to limit one icon for all instances use corresponding counting methods with one_icon flag
#ALL TEMP EFFECTS ARE NAMED - their template has to have 'name' field (even if effect has no id in effects table)
#rem_event removes all instances of effect
var remains := -1

func _init(caller).(caller):
	pass


func createfromtemplate(tmp):
	.createfromtemplate(tmp)


func calculate_duration():
	var res = get_arg('duration')
	var skill = get_arg('skill')
	if res == null:
		res = template.duration
		if !(res is int):
			print("error in duration template")
	if skill != null:
		#Adept of Alios: shorter negative effects; Adept of Celena: longer positive ones
		if template.tags.has('negative') and skill.target.has_status('short_debuffs') and res > 1:
			res -= 1
		if template.tags.has('positive') and skill.caster.has_status('long_buffs') and res > 0:
			res += 1
	return res


func apply():
	.apply()
	if template.has('duration'):
		remains = calculate_duration()


func process_tick(ev):
	if !is_applied: 
		return variables.TE_RES_INACTIVE
	var obj = get_applied_obj()
	var res = variables.TE_RES_NOACT
	if template.has('tick_event') and template.tick_event.has(ev):
		res = variables.TE_RES_TICK
		remains -= 1
		# Opt in only when the remaining time affects the display alone until expiry.
		if ev != variables.TR_TICK or remains <= 0 or input_handler.combat_node != null or !template.get('duration_only_tick', false):
			obj.reset_rebuild_delay()
		for b in buffs:
			b.calculate_args()
		if remains == 0:
			remove(true)
			res = variables.TE_RES_REMOVE
	return res


func process_remove(ev):
	if template.has('rem_event') and template.rem_event.has(ev):
		var obj = get_applied_obj()
		remove(true)


func merge_duration(tvalue):
	remains = int(max(tvalue, remains))


func serialize():
	var tmp = .serialize()
	tmp['type'] = 'temp_s'
	tmp['remains'] = remains
	return tmp


func deserialize(tmp):
	.deserialize(tmp)
	remains = int(tmp.remains)
	if template_id == null and template.has('tick_event'):
		var temp = template.tick_event.duplicate()
		template.tick_event.clear()
		for ev in temp:
			template.tick_event.push_back(int(ev))


func get_duration():
	if remains <= 0: return null
	var res = {}
	res.count = remains
	res.event = null
	if template.tick_event.has(variables.TR_TICK): 
		res.event = "hours"#2fix
		#res.count *= 6
	if template.tick_event.has(variables.TR_TURN_F) or template.tick_event.has(variables.TR_TURN_S) or template.tick_event.has(variables.TR_TURN_GET): 
		res.event = "turns"
	if template.tick_event.has(variables.TR_DEF) or template.tick_event.has(variables.TR_POST_TARG) or template.tick_event.has(variables.TR_CAST_TARGET): 
		res.event = "hits" 
	if template.tick_event.has(variables.TR_CAST) or template.tick_event.has(variables.TR_HIT) or template.tick_event.has(variables.TR_POSTDAMAGE): 
		res.event = "attacks" 
	return res

