extends Reference

var skills = {
	taunt = {
		code = 'taunt',
		descript = '',
		icon = "res://assets/images/iconsskills/Protect.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['support', 'debuff', 'taunt'],
#		new_syntax = true,
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'taunt', duration = 1})], 
		evade = 0,
		critchance = 0,
		cost = {mp = 4},
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'all',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [
			{code = 'tauntwave', target = 'target_group', period = 'windup'},
			{code = 'taunt', target = 'caster', period = 'windup'}
		],
		sound = [],
		value = [['0']],
		damagestat = 'no_stat',
#		variations = [
#			{
#				reqs = [{code = 'has_status', status = 'assassin_hide', check = true}],
#				append = {tags = 'stealth_casting'},
#			}
#		]
	},
	disarm_enemy = {
		code = 'disarm_enemy',
		descript = '',
		icon = "res://assets/images/iconsskills/skill_disarm.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'disarm', duration = 3})], 
		cost = {mp = 4},
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'melee',
		damage_type = 'weapon',
		sfx = [
			{code = 'disarm', target = 'target', period = 'predamage'},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1.3,
		variations = [
			{
				reqs = [{code = 'has_status', status = 'assassin_hide', check = true}],
				append = {tags = 'stealth_casting'},
			}
		]
	},
	provocation = {
		code = 'provocation',
		descript = '',
		icon = "res://assets/images/iconsskills/taunt.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage', 'debuff', 'taunt'],
#		new_syntax = true,
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'provoke', duration = 1})], 
		cost = {mp = 5},
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'weapon',
		damage_type = 'weapon',
		sfx = [
			{code = 'provocation', target = 'target', period = 'predamage'},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true}], 
		sound = [],
		value = 0.7,
		variations = [
			{
				reqs = [{code = 'has_status', status = 'assassin_hide', check = true}],
				append = {tags = 'stealth_casting'},
			}
		]
	},
	stonewall = {
		code = 'stonewall',
		descript = '',
		icon = "res://assets/images/iconsskills/icon_endure.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['heal', 'noreduce', 'noevade','support', 'no_caster_bonuses'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'e_s_stonewall', duration = 5})], 
		cost = {mp = 10},
		charges = 0,
		combatcooldown = 4,
		cooldown = 0,
		catalysts = {},
		target = 'self',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'earth',#not sure but not matters #It matter now! -Garden
		sfx = [
			{code = 'stonewall', target = 'target', period = 'predamage'},
			{code = 'cast_earth', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'skill_scene', hit = null},
		value = [['caster.hpmax', '*0.15']],
		damagestat = ['-damage_hp'],
		variations = [
			{
				reqs = [{code = 'has_status', status = 'assassin_hide', check = true}],
				append = {tags = 'stealth_casting'},
			}
		]
	},
	last_stand = {
		code = 'last_stand',
		descript = '',
		icon = "res://assets/images/iconsskills/skill_last_stand.png",
		type = 'combat', 
		ability_type = 'spell',
		tags = ['support', 'buff', 'instant'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'e_s_lasstand', duration = 1})], 
		cost = {mp = 5},
		charges = 0,
		combatcooldown = 6,
		cooldown = 0,
		catalysts = {},
		target = 'self',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [{code = 'last_stand', target = 'target', period = 'predamage'}], 
		sound = [],
		value = [['0']],
		damagestat = 'no_stat',
		variations = [
			{
				reqs = [{code = 'has_status', status = 'assassin_hide', check = true}],
				append = {tags = 'stealth_casting'},
			}
		]
	},
	#Skill tree actives. Values here are rank 2; skill_tree_effects.gd sets the other ranks.
	blinding_blow = {
		code = 'blinding_blow',
		descript = '',
		icon = "res://assets/images/iconsskills/mastery_blinding_blow.png",
		type = 'combat',
		ability_type = 'skill',
		tags = ['damage', 'ads', 'debuff'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'blind', duration = 1})],
		cost = {mp = 4},
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'melee',
		damage_type = 'weapon',
		sfx = [
			{code = 'debuff', target = 'target', period = 'predamage', sync_to_hit = true},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1.0,
	},
	#works under disarm, like Warcry
	shake_off = {
		code = 'shake_off',
		descript = '',
		icon = "res://assets/images/iconsskills/icon_purge.png",
		type = 'combat',
		ability_type = 'skill',
		tags = ['support', 'instant', 'disable_immunity'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = Effectdata.rebuild_remove_effect('disarm')}),
			Effectdata.rebuild_template({effect = Effectdata.rebuild_remove_effect('blind')}),
			Effectdata.rebuild_template({effect = Effectdata.rebuild_remove_effect('ensnared')}),
			Effectdata.rebuild_template({effect = Effectdata.rebuild_remove_effect('shred')}),
			Effectdata.rebuild_template({effect = Effectdata.rebuild_remove_effect('shatter')}),
		],
		cost = {mp = 3},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'self',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [{code = 'inspire', target = 'target', period = 'predamage'}],
		sounddata = {initiate = null, strike = 'skill_scene', hit = null},
		value = [['0']],
		damagestat = ['no_stat'],
	},
}

var effects = {
	#Retaliation (skill tree): rank 1 answers only with a shield, rank 2 without one; same shape as e_tr_paladin_5.
	#The answer is stree_counter, a copy of the basic attack that Menace's ranks give fear to
	e_tree_retaliation_shield = {
		type = 'trigger',
		trigger = [variables.TR_POST_TARG],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'skill', value = ['can_target_counterattack_in_melee', 'eq', true]},
			{type = 'owner', value = [
				{code = 'shield_with_evasion_bonus', check = true},
				{code = 'stat', stat = 'counterattacks', operant = 'gte', value = 1.0}
			]},
		],
		sub_effects = [
			{
				type = 'oneshot',
				target = 'owner',
				args = {caster = {obj = 'parent', func = 'arg', arg = 'caster'}},
				atomic = [
					{type = 'stat_add', stat = 'counterattacks', value = -1},
					{type = 'use_combat_skill', skill = 'stree_counter', target = ['parent_args', 'caster']}
				],
			}
		],
	},
	e_tree_retaliation_any = {
		type = 'trigger',
		trigger = [variables.TR_POST_TARG],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'skill', value = ['can_target_counterattack_in_melee', 'eq', true]},
			{type = 'owner', value = [{code = 'stat', stat = 'counterattacks', operant = 'gte', value = 1.0}]},
		],
		sub_effects = [
			{
				type = 'oneshot',
				target = 'owner',
				args = {caster = {obj = 'parent', func = 'arg', arg = 'caster'}},
				atomic = [
					{type = 'stat_add', stat = 'counterattacks', value = -1},
					{type = 'use_combat_skill', skill = 'stree_counter', target = ['parent_args', 'caster']}
				],
			}
		],
	},
}
var atomic_effects = {}
var buffs = {
	
}

var stacks = {}
