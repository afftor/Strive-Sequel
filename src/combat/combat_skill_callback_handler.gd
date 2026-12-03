extends Reference
#class_name S_Skill

var code
var template

var caster
var target
var last_target

var combatnode
var queuenode

var ability_type
var tags
var mode

var target_range
var target_number
#var number_rnd_targets = 0
var keep_target = variables.TARGET_FORCED
var next_target = variables.NT_MELEE
#var damagesrc
var repeat
var iterations_played = 0
var struck = [] #targets of this use so far; tag 'fresh_extra_N' makes the last N repeats skip them

var follow_up = null
var parent = null

var animationdict =  {windup = [], predamage = [], postdamage = []}

var effects = []
var queued_effects = []
var queued_atomics = []

var active_instance = null 

var step = 0
var state_map = [
	'invoke_init', #init, pay costs, logging
	'invoke_animations_1', #animations sorting
	'invoke_instancing', # repeat cycle, refine targets
	'invoke_skillfinish', # finishing triggers, setup fa
	'invoke_finalize', # setup endturn
	'invoke_cleanup'
]

const SPELLSWORD_FOLLOWUP_SPEED = 1.3
const SPELLTRACE_SPELL_FOLLOWUP_TAG = 'spelltrace_spell_followup'
const SPELLSWORD_FAST_ATTACK_FOLLOWUP_TAG = 'spellsword_fast_attack_followup'


func _init(md = variables.SKILL_BASE):
	caster = null
	target = null
	target_range = 'any'
	target_number = 'single'
	repeat = 1
	mode = md


func clone(): #2remake, 2move to queue part 
	if mode == variables.SKILL_FA:
		parent.clone()
		return
	
	var tmp_handler = queuenode.add_skill_callback(true)
	tmp_handler.mode = variables.SKILL_COPY
	tmp_handler.createfromskill(template)
	tmp_handler.setup_caster(caster)
	tmp_handler.setup_target(target)


func setup_instant():
	if mode == variables.SKILL_FA:
		parent.setup_instant()
		return
	tags.push_back('instant')


func get_from_template(attr):
	if template.has(attr):
		if typeof(template[attr]) == TYPE_ARRAY:
			set(attr, template[attr].duplicate())
		else:
			set(attr, template[attr])


func createfromskill(temp):
	template = temp.duplicate(true)
	code = template.code
	ability_type = template.ability_type
	tags = template.tags.duplicate()
	get_from_template('target_range')
	get_from_template('target_number')
#	get_from_template('number_rnd_targets')
#	if number_rnd_targets is Array:
#		number_rnd_targets = globals.rng.randi_range(number_rnd_targets[0], number_rnd_targets[1])
	get_from_template('repeat')
	get_from_template('keep_target')
	get_from_template('next_target')
	
	get_from_template('follow_up')
	
	setup_effects()
	



func process_check(check:Array):
	var op1 = check[0]
	var op2 = check[2]
	if op1 in variables.skill_args_checking_list_1:
		if op1 == 'damage_type':
			if check[1] == 'eq':
				for val in template.value:
					if val.source == op2: 
						return true
				return false
			elif check[1] == 'neq':
				for val in template.value:
					if val.source == op2: return false
				return true
			elif check[1] == 'in':
				for val in template.value:
					if val.source in op2: 
						return true
				return false
		elif op1 == 'is_qualified_for_spellsword_followup':
			op1 = false
			if tags.has('damage') and target_number == 'single' and ability_type == 'skill' and follow_up == null:
				if mode == variables.SKILL_BASE:
					op1 = true
				elif mode == variables.SKILL_EFFECT:
					if code == 'attack':
						op1 = true
			return input_handler.operate(check[1], op1, op2)
		else:
			op1 = get(op1)
			return input_handler.operate(check[1], op1, op2)
	elif active_instance != null:
		return active_instance.process_check(check)
	else:
		op1 = template[op1]
		if op1 is Array:
			op1 = input_handler.calculate_number_from_string_array(op1, caster, target)
		return input_handler.operate(check[1], op1, op2)


func setup_caster(c):
	caster = c
	if c!= null:
		if target_range == 'weapon':
			target_range = caster.get_weapon_range()
	else: 
		caster = combatnode.dummy


func setup_target(t):
	target = t
	last_target = t


func apply_atomic(tmp):
	if tmp.has('stat') and !(tmp.stat in ['repeat', 'follow_up']): #possibly wrong
		queued_atomics.push_back(tmp)
		if active_instance != null:
			active_instance.apply_atomic(tmp)
		return
	#assume tmp.stat == 'repeat'
	match tmp.type:
		'stat_add':
			set(tmp.stat, get(tmp.stat) + tmp.value)
		'stat_mul':
			set(tmp.stat, get(tmp.stat) * tmp.value)
		'stat_set':
			set(tmp.stat, tmp.value)
		'add_tag':
			tags.push_back(tmp.value)
		'clone':
			clone()
		'setup_instant':
			setup_instant()


func setup_effects():
	for e in template.effects:
		var e_template = e
		if e_template is String:
			e_template = Effectdata.effect_table[e]
		if e_template.type == 'trigger':
			if e_template.trigger.has(variables.TR_CAST): #possibly more
				if e_template.trigger.size() > 1:
					queued_effects.push_back(e_template)
			else:
				queued_effects.push_back(e_template)
				continue
		
		var eff = effects_pool.e_createfromtemplate(e, self)
		apply_effect(effects_pool.add_effect(eff))


func apply_effect(eff):
	var obj = effects_pool.get_effect_by_id(eff)
	match obj.template.type:
		'trigger':
			effects.push_back(obj.id)
			obj.calculate_args({skill = self})
			obj.apply()
		'oneshot':
			obj.applied_obj = self
			obj.apply({skill = self, caster = caster, target = target})


func remove_effects():
	for e in effects:
		var eff = effects_pool.get_effect_by_id(e)
		eff.remove()


func process_event(ev, data = {}):
	for e in effects:
		var eff = effects_pool.get_effect_by_id(e)
		eff.process_act(ev, data)
	if active_instance != null:
		active_instance.process_event(ev, data)



func refine_target(skill, caster, ttarget): #s_skill, caster, target
	var target = ttarget.position
	var change = false
	#The sandbox picks the target by hand, so honour it. Plenty of skills are
	#TARGET_NOKEEP and would otherwise re-roll onto somebody else.
	if variables.anim_sandbox and ttarget != null and !ttarget.defeated:
		return ttarget
	#var skill = Skillsdata.skilllist[s_code]
	if skill.keep_target == variables.TARGET_FORCED:
		change = false #intentional target lock
	elif ttarget == null: 
		change = true #forced change
	elif ttarget.defeated or ttarget.hp <= 0: 
		change = true #forced change. or not. nvn error
	elif skill.keep_target == variables.TARGET_NOKEEP: 
		change = true #intentional change
	elif skill.keep_target == variables.TARGET_KEEPFIRST: 
		skill.keep_target = variables.TARGET_NOKEEP
	elif skill.keep_target == variables.TARGET_MOVEFIRST:
		skill.keep_target = variables.TARGET_KEEP
		change = true
	if !change: 
		return ttarget
	#fing new target
	if skill.next_target == variables.NT_WEAPON:
		if caster.get_weapon_range() == 'melee':
			 skill.next_target = variables.NT_MELEE
		else:
			 skill.next_target = variables.NT_ANY
	match skill.next_target:
		variables.NT_ANY:
			var avtargets = combatnode.get_enemy_targets_all(caster)
			if avtargets.empty(): 
				avtargets = combatnode.get_enemy_targets_all(caster, true)
				if avtargets.empty():
					return null
			return input_handler.random_from_array(avtargets)
		variables.NT_ANY_NOREPEAT:
			var avtargets = combatnode.get_enemy_targets_all(caster)
			if avtargets.empty(): 
				avtargets = combatnode.get_enemy_targets_all(caster, true)
				if avtargets.empty():
					return null
			avtargets.erase(ttarget)
			if avtargets.empty():
				return ttarget
			return input_handler.random_from_array(avtargets)
		variables.NT_MELEE:
			var avtargets = combatnode.get_enemy_targets_melee(caster)
			if avtargets.empty(): 
				avtargets = combatnode.get_enemy_targets_melee(caster, true)
				if avtargets.empty():
					return null
			return input_handler.random_from_array(avtargets)
		variables.NT_WEAK:
			var avtargets = combatnode.get_enemy_targets_all(caster)
			if avtargets.empty(): 
				avtargets = combatnode.get_enemy_targets_all(caster, true)
				if avtargets.empty():
					return null
			var t = 0
			for i in range(avtargets.size()):
				if avtargets[i].hp < avtargets[t].hp: t = i
			return avtargets[t]
		variables.NT_WEAK_MELEE:
			var avtargets = combatnode.get_enemy_targets_melee(caster)
			if avtargets.empty(): 
				avtargets = combatnode.get_enemy_targets_melee(caster, true)
				if avtargets.empty():
					return null
			var t = 0
			for i in range(avtargets.size()):
				if avtargets[i].hp < avtargets[t].hp: t = i
			return avtargets[t]
		variables.NT_BACK:
			if combatnode.FindFighterRow(ttarget) == 'backrow': 
				return null
			else: 
				return combatnode.get_char_by_pos(target + 3)
		variables.NT_CASTER:
			return caster
		variables.NT_INDISCRIMINATE:
			var avtargets = combatnode.get_enemy_targets_all(caster)
			if avtargets.empty(): 
				avtargets = combatnode.get_enemy_targets_all(caster, true)
			avtargets.append_array(combatnode.get_allied_targets(caster))
			avtargets.erase(caster)
			if avtargets.empty():
				return null
			return input_handler.random_from_array(avtargets)
		variables.NT_STRONG:
			var avtargets = combatnode.get_enemy_targets_all(caster)
			if avtargets.empty(): 
				avtargets = combatnode.get_enemy_targets_all(caster, true)
				if avtargets.empty():
					return null
			var t = 0
			for i in range(avtargets.size()):
				if avtargets[i].hp > avtargets[t].hp: t = i
			return avtargets[t]
		variables.NT_STRONG_MELEE:
			var avtargets = combatnode.get_enemy_targets_melee(caster)
			if avtargets.empty(): 
				avtargets = combatnode.get_enemy_targets_melee(caster, true)
				if avtargets.empty():
					return null
			var t = 0
			for i in range(avtargets.size()):
				if avtargets[i].hp > avtargets[t].hp: t = i
			return avtargets[t]
		variables.NT_OTHER_ALLY:
			var avtargets = combatnode.get_allied_targets(caster)
			avtargets.erase(caster)
			if avtargets.empty():
				return null
			if skill.template.has('targetreqs'):
				var avtargets_filtered = []
				for ally in avtargets:
					if ally.checkreqs(skill.template.targetreqs) :
						avtargets_filtered.append(ally)
				if avtargets_filtered.empty():
					return null
				return input_handler.random_from_array(avtargets_filtered)
			return input_handler.random_from_array(avtargets)

#real queue part
func invoke():
	if queuenode.apply_cash():
		queuenode.call_deferred('invoke_resume')
		return
	if queuenode.check_animation():
		yield(queuenode.animationnode, 'alleffectsfinished')
	
	
	call(state_map[step])


func invoke_init():
	if combatnode.checkwinlose() and !tags.has('run_after_eoc'):
		step = state_map.size() - 1
		queuenode.call_deferred('invoke_resume')
		return
	
	match mode:
		variables.SKILL_BASE:
			queuenode.add_combatlog(tr("LOG_COMBAT_USE_SKILL") % [caster.get_short_name(), template.name])
			if !variables.anim_sandbox:
				caster.pay_cost(template.cost)
				if template.combatcooldown != 0:
					caster.skills.combat_cooldowns[code] = template.combatcooldown
			if caster.combatgroup == 'ally':
				if !caster.has_status('ignore_catalysts_for_%s' % code):
					for i in template.catalysts:
						ResourceScripts.game_res.materials[i] -= template.catalysts[i]
				if template.charges > 0:
					if caster.skills.combat_skill_charges.has(code):
						caster.skills.combat_skill_charges[code] += 1
					else:
						caster.skills.combat_skill_charges[code] = 1
					caster.skills.daily_cooldowns[code] = template.cooldown
				if ability_type == 'skill':
					caster.add_stat('physics', rand_range(0.1,0.3))
				elif ability_type == 'spell':
					caster.add_stat('wits', rand_range(0.1,0.3))
					caster.add_stat('metrics_spellused', 1)
				if tags.has('heal'):
					caster.add_stat('metrics_healused', 1)
		
		variables.SKILL_ITEM:
			queuenode.add_combatlog(tr("LOG_COMBAT_USE_ITEM") % [caster.get_short_name(), combatnode.activeitem.name])
			combatnode.activeitem.amount -= 1
			combatnode.activeitem = null
			caster.selectedskill = caster.get_skill_by_tag('basic')
		
		variables.SKILL_AUTO:
			queuenode.add_combatlog(tr("LOG_COMBAT_AUTO_SKILL") % template.name)
		
		variables.SKILL_COPY:
			queuenode.add_combatlog(tr("LOG_COMBAT_COPY_SKILL") % [caster.get_short_name(), template.name])
	
	if mode != variables.SKILL_AUTO and !tags.has('passive'):
		process_event(variables.TR_CAST, {skill = self, caster = caster}) 
		caster.process_event(variables.TR_CAST, {skill = self, caster = caster})
		effects_pool.process_event(variables.TR_CAST, caster)
	combatnode.turns += 1
	step += 1
	queuenode.call_deferred('invoke_resume')


func prepare_spellsword_followup_animations(animations):
	if mode != variables.SKILL_FA or parent == null:
		return
	var traced_spell = parent.tags.has(SPELLTRACE_SPELL_FOLLOWUP_TAG)
	var fast_attack = parent.tags.has(SPELLSWORD_FAST_ATTACK_FOLLOWUP_TAG)
	if !traced_spell and !fast_attack:
		return
	for animation in animations:
		var base_speed = float(animation.speed) if animation.has('speed') else 1.0
		animation.speed = base_speed * SPELLSWORD_FOLLOWUP_SPEED
		if traced_spell and animation.period == 'predamage' and animation.target != 'caster':
			animation.sync_to_hit = true
	if traced_spell:
		animations.append({
			code = 'cast_weapon',
			target = 'caster',
			period = 'windup',
			is_cast = true,
			speed = SPELLSWORD_FOLLOWUP_SPEED,
			alt_slot = 'spelltrace_weapon',
		})


func invoke_animations_1():
	var animations = template.sfx.duplicate(true)
	prepare_spellsword_followup_animations(animations)
	#sort animations
	#'weapon' and 'cast_weapon' become the codes the caster's equipment gives them here,
	#once, before the entries are bucketed by period - has_predamage_hit_reaction and
	#get_true_code only ever see resolved codes
	var registry = queuenode.animationnode.get_registry()
	for i in animations:
		i.code = registry.resolve(i.code, caster)
		animationdict[i.period].append(i)
	#casteranimations
	#for sure at windup there should not be real_target-related animations
	queuenode.animationnode.play_skill_sound('initiate', template, caster, target)
	for i in animationdict.windup:
		var sfxtarget = globals.ProcessSfxTarget(i.target, caster, target)
		var params = globals.make_sfx_params(i)
		#animations on the caster cannot reach the target otherwise - they only ever
		#get one node, and the two sit in different containers. foe_position is the
		#target's slot number, read by the row charge; harmless for the rest.
		if i.target == 'caster' and target != null and target.displaynode != null:
			params.foe_node = target.displaynode
			params.foe_position = target.position
		queuenode.add_sfx(sfxtarget, i.code, params)
	
	combatnode.turns += 1
	step += 1
	queuenode.call_deferred('invoke_resume')


func invoke_instancing():
	if combatnode.checkwinlose():
		
		step += 1 #forward to finalize
	elif iterations_played < repeat:
		#refine target
		combatnode.UpdateSkillTargets(caster, template, true)
		if iterations_played >= repeat - fresh_extra_shots():
			last_target = fresh_target()
		else:
			last_target = refine_target(self, caster, last_target)
		if last_target != null:
			struck.push_back(last_target)
		#nobody left to hit - the sandbox never ends the fight, and NT_BACK can come up empty
		#as well: close the repeat loop the way a won fight does, so skillfinish still runs
		#(devastation's return among others) instead of queueing an instance with no target
		if last_target == null:
			step += 1
			combatnode.turns += 1
			queuenode.call_deferred('invoke_resume')
			return
		
		#make instance
		iterations_played += 1
		active_instance = queuenode.add_iteration()
		active_instance.last_iteration = (iterations_played == repeat)
		active_instance.template = template
		active_instance.parent = self
		active_instance.createfromskill()
		active_instance.animationdict = animationdict
		active_instance.caster = caster
		active_instance.target = last_target
		active_instance.setup_effects(queued_effects)
		for atomic in queued_atomics:
			active_instance.apply_atomic(atomic)
	else:
		step += 1
	combatnode.turns += 1
	queuenode.call_deferred('invoke_resume')


#Barrage (skill tree) adds repeats tagged 'fresh_extra_N': they only go to enemies this use has not hit yet,
#and end the use when none is left
func fresh_extra_shots():
	for tag in tags:
		if tag is String and tag.begins_with('fresh_extra_'):
			return int(tag.trim_prefix('fresh_extra_'))
	return 0


func fresh_target():
	var options = []
	for fighter in combatnode.get_enemy_targets_all(caster):
		if !struck.has(fighter):
			options.push_back(fighter)
	if options.empty():
		return null
	return input_handler.random_from_array(options)


func invoke_skillfinish():
	if code == 'devastation' and caster != null and caster.displaynode != null:
		queuenode.add_sfx(caster.displaynode, 'devastation_return', {})
	if code in ['lightning', 'chain_lightning']:
		queuenode.animationnode.clear_lightning_timing()
	if code == 'forbidden_sun':
		queuenode.animationnode.clear_supernova_counters()
	if code == 'hyperborea':
		queuenode.animationnode.clear_hyperborea_hits()
	if code in ['black_tendrils', 'skill_void']:
		queuenode.animationnode.clear_dark_hits()
	if mode != variables.SKILL_AUTO and !tags.has('passive'):
		process_event(variables.TR_SKILL_FINISH, {skill = self})
		caster.process_event(variables.TR_SKILL_FINISH, {skill = self})
		effects_pool.process_event(variables.TR_SKILL_FINISH, caster)
	
	if follow_up != null:
		var tmp_handler = queuenode.add_skill_callback()
		tmp_handler.mode = variables.SKILL_FA
		tmp_handler.parent = self
		tmp_handler.createfromskill(Skilldata.get_template_combat(follow_up, caster))
		tmp_handler.setup_caster(caster)
		tmp_handler.setup_target(target)
	
	step += 1
	combatnode.turns += 1
	queuenode.call_deferred('invoke_resume')


func invoke_finalize():
	if !(mode in [variables.SKILL_FA, variables.SKILL_EFFECT, variables.SKILL_COPY]):
		#in the sandbox every skill behaves as instant: the turn comes back to the
		#same fighter, the order never advances, and enemies never get one
		if variables.anim_sandbox:
			queuenode.add_end_action(caster, true)
		elif !tags.has('instant') or caster.hp <= 0 or !caster.can_act():
			queuenode.add_end_action(caster)
		else:
			queuenode.add_end_action(caster, true)
	
	step += 1
	combatnode.turns += 1
	queuenode.call_deferred('invoke_resume')


func invoke_cleanup():
	if combatnode.fighterhighlighted == true:
		combatnode.FighterMouseOver(target.id)
	
	combatnode.Off_Target_Glow()
	remove_effects()
	parent = null
	active_instance = null
	caster = null
	target = null
	
	queuenode.call_deferred('invoke_finished')

