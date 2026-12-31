extends Node

#var professions = load("res://assets/data/classes.gd").new().professions

#example of value reqs
#		value_caster_reqs = {1:[{code = 'is_master', check = false}]},
#		value_target_reqs = {0:[{code = 'stat', stat = 'sex', value = 'male', operant = 'eq'}]},
#sample rec req 
#		value_receiver_reqs = {1:[{code = 'is_master', check = false}]}
var Skilllist = {
	#Combat Skills
	#attack
	#ranged_attack
	attack = {
		code = 'attack',
		descript = '',
		icon = load("res://assets/images/iconsskills/defaultattack.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage', 'disable_immunity', 'basic', 'stealth_casting', 'descript_hidden'],
		reqs = [],
		targetreqs = [],
		effects = [], 
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'weapon',
		damage_type = 'weapon',
		aipatterns = ['attack'],
		allowedtargets = ['enemy'],
		value = 0.8,
		random_factor_p = 0.1,
		sfx = [
			{code = 'weapon', target = 'target', period = 'predamage'},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true},],
		sounddata = {initiate = null, strike = 'melee_attack', hit = null},
		variations = [
			{
				reqs = [{code = 'gear_equiped', param = 'geartype', value = 'bow', check = true}],
				set = {
					icon = load("res://assets/images/iconsskills/heavyshot.png"),
					sounddata = {initiate = null, strike = 'blade', hit = null},
				}, #2fix
			},
			{
				reqs = [
					{code = 'has_status', status = 'disarm', check = true},
				],
				set = {
					target_range = 'melee',
					sfx = [{code = 'targetattack', target = 'target', period = 'predamage'}],
				},
			},
		]
	},
	ranged_attack = {
		code = 'ranged_attack',
		descript = '',
		icon = load("res://assets/images/iconsskills/heavyshot.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage', 'basic', 'stealth_casting', 'descript_hidden'],
		reqs = [],#need req 
		targetreqs = [],
		effects = [], 
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'weapon',
		aipatterns = ['attack'],
		allowedtargets = ['enemy'],
		value = 0.8,
		sfx = [
			{code = 'projectile_arrow', target = 'target', period = 'predamage', duration = 0.3, arc = 20.0, boom_size = 150.0, size = 1.3},
			{code = 'at_arch', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'bow', hit = null},
		#ranged_attack carries no disable_immunity, so disarm blocks it outright; the swap
		#to the unarmed attack is the only thing that still leaves its owner a turn. The
		#check used to be limited to combatgroup 'enemy' - the player's summoned skeleton
		#archer, whose only skill is ranged_attack, was then left with no legal action at
		#all and its turn hung waiting for an input the player could not give.
		variations = [
			{
				reqs = [
					{code = 'has_status', status = 'disarm', check = true},
				],
				replace = 'attack',
			},
		],
	},
	
	enemy_slash = {#melee attack vs all enemeis in row
		code = 'enemy_slash',
		descript = '',
		icon = load("res://assets/images/iconsskills/slash.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','aoe'],
		reqs = [],
		targetreqs = [],
		effects = [], 
		cost = {},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'row',
		target_range = 'melee',
		damage_type = 'weapon',
		value = 1,#i think so
		sfx = [
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true},
			{code = 'devastation_1', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'tilt'}
		], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
	},
	
	assassinate_en = {#deals 150% damage, only npc
		code = 'assassinate_en',
		descript = '',
		icon = load('res://assets/images/iconsskills/assassinate.png'),
		type = 'combat', 
		ability_type = 'skill',
		reqs = [],
		tags = ['damage','ads'],
#		new_syntax = true,
		targetreqs = [],
		effects = [], 
		cost = {mp = 0},
		charges = 1,
		combatcooldown = 0,
		cooldown = 1,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [
			{code = 'assassinate', target = 'target', period = 'predamage'},
			{code = 'assassinate_step', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = null, strike = 'melee_attack', hit = null},
		value = ['caster.atk', '*1.5']
	},
	earth_atk = {
		code = 'earth_atk',
		descript = '',
		icon = load("res://assets/images/iconsskills/icon_earth.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','ads','learnable', 'earth'],
#		new_syntax = true,
		learn_reqs = [{code = 'trait', trait = 'basic_combat', check = true}],
		learn_cost = 200,
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'stun', chance = 0.3, duration = 1})], 
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'weapon',
		damage_type = 'earth',
		sfx = [
			{code = 'earth_spike', target = 'target', period = 'predamage'},
			{code = 'cast_earth', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = 'avalanche', strike = null, hit = null, hittype = 'dynamic'},
		value = 1.25
	},
	wind_atk = {
		code = 'wind_atk',
		
		descript = '',
		icon = load("res://assets/images/iconsskills/windblade.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','learnable', 'air', 'ads'],
#		new_syntax = true,
		learn_reqs = [{code = 'trait', trait = 'basic_combat', check = true}],
		learn_cost = 150,
		reqs = [],
		targetreqs = [],
		effects = [], 
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		repeat = 2,
		keep_target = variables.TARGET_NOKEEP,
		next_target = variables.NT_ANY,
		target = 'enemy',
		target_number = 'single',
		target_range = 'weapon',
		damage_type = 'air',
		sfx = [
			{code = 'wind_blade', target = 'target', period = 'predamage', duration = 0.2, no_repeat_delays = true, sync_to_hit = true, hit_motion = 'tilt'},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true}
		], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 0.8,
	},
	
	fire_cleave = {
		code = 'fire_cleave',
		
		descript = '',
		icon = load("res://assets/images/iconsskills/firecleave.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','aoe', 'fire', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'burn', chance = 0.2, duration = 2})], 
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'line',
		target_range = 'weapon',
		damage_type = 'fire',
		sfx = [
			{code = 'cleave', target = 'target_line', period = 'predamage', sync_to_hit = true, hit_motion = 'push'},
			{code = 'flame', target = 'target', period = 'postdamage'},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = [['caster.atk','*0.2'], 0.7],
		damagestat = ['no_stat', '+damage_hp']
	},
	
	fire_burst = {
		code = 'fire_burst',
		
		descript = '',
		icon = load("res://assets/images/iconsskills/firebolt.png"),
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage','aoe', 'ads', 'fire'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'e_s_fireburst', duration = 3})], 
		cost = {mp = 8},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'all',
		target_range = 'any',
		damage_type = 'fire',
		sfx = [
			{code = 'inferno', target = 'target_group', period = 'windup'},
			{code = 'magma_blast', target = 'target', period = 'predamage'},
			{code = 'charge_fire', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = 'firebolt', strike = null, hit = 'firehit', hittype = 'static'},
		value = 0.50
	},
	
	arrowrain = {
		code = 'arrowrain',
		descript = '',
		icon = load("res://assets/images/iconsskills/arrowshower.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','aoe', 'ads', 'water'],
		reqs = [], #{code = 'gear_equiped', param = 'geartype', value = 'bow', check = true}],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'e_s_arrowrain', chance = 0.3, duration = 2})], 
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'line',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [
			{code = 'projectile_arrow', target = 'target', period = 'predamage', duration = 0.25, arc = 210.0, scatter = true, boom_size = 150.0, size = 1.3,},
			{code = 'at_arch', target = 'caster', period = 'windup', is_cast = true},
		], 
		sounddata = {initiate = null, strike = 'bow', hit = null},
		value = 0.65
	},
	explosivearr = {
		code = 'explosivearr',
		
		descript = '',
		icon = load("res://assets/images/iconsskills/icon_arrow_explode.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','ads', 'fire'],
		reqs = [], #{code = 'gear_equiped', param = 'geartype', value = 'bow', check = true}],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'burn', duration = 2})],
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'fire',
		sfx = [
			{code = 'projectile_arrow', target = 'target', period = 'predamage', duration = 0.3, arc = 20.0, boom_size = 150.0, size = 1.3},
			{code = 'at_arch', target = 'caster', period = 'windup', is_cast = true},
			{code = 'magma_blast', target = 'target', period = 'predamage'},], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = [['caster.atk','*0.25'],1.3],
		damagestat = ['no_stat', '+damage_hp']
	},
	shadowstrike = {
		code = 'shadowstrike',
		descript = '',
		icon = load("res://assets/images/iconsskills/icon_dark.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','ads', 'dark'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'e_s_sstrike', duration = 2})], 
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'dark',
		sfx = [
			{code = 'projectile_fireball', target = 'target', period = 'predamage', duration = 0.3, hit_motion = 'push', arc = 15.0, color = '350782'},
			{code = 'darkness', target = 'target', period = 'predamage'},
			{code = 'cast_dark', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1.3
	},
	decay = {
		code = 'decay',
		descript = '',
		icon = load("res://assets/images/iconsskills/Acid-spit.png"),
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage','aoe', 'dark'],
		reqs = [],
		targetreqs = [],
		effects = [], 
		cost = {},
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'all',
		target_range = 'any',
		damage_type = 'dark',
		sfx = [
			{code = 'decay', target = 'target_frame', period = 'predamage'},
			{code = 'cast_dark', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = null, strike = null, hit = null},
		value = 0.65
	},
	
	mimic_attack = {
		code = 'mimic_attack',
		descript = '',
		icon = load("res://assets/images/iconsskills/AcidBomb.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','ads'], 
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'disarm', duration = 3})], 
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'melee',
		damage_type = 'weapon', 
		sfx = [{code = 'disarm', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'push'}, {code = 'at_bite', target = 'caster', period = 'windup', is_cast = true},], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1.2
	},
	entangle_enemy = {
		code = 'entangle_enemy',
		descript = '',
		icon = load("res://assets/images/iconsskills/AcidBomb.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['ads', 'damage', 'earth'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'disarm', duration = 3})], 
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',#?
		target_range = 'any',
		damage_type = 'earth',
		sfx = [
			{code = 'entangle', target = 'target', period = 'predamage'},
			{code = 'cast_earth', target = 'caster', period = 'windup', is_cast = true}],#? 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1
	},
	entangle_sa = {
		code = 'entangle_sa',
		descript = '',
		icon = load("res://assets/images/iconsskills/AcidBomb.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['ads', 'damage', 'earth'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'disarm', duration = 1})], 
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',#?
		target_range = 'any',
		damage_type = 'earth',
		sfx = [
			{code = 'entangle', target = 'target', period = 'predamage'},
			{code = 'cast_earth', target = 'caster', period = 'windup', is_cast = true}],#? 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1
	},
	disarm_enemy_sq = {
		code = 'disarm_enemy_sq',
		descript = '',
		icon = "res://assets/images/iconsskills/skill_disarm.png",
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'disarm', duration = 1})], 
		cost = {mp = 4},
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'melee',
		damage_type = 'weapon',
		sfx = [{code = 'disarm', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'push'}, {code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true}],#? 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 0.5
	},
	poison_spray = {
		code = 'poison_spray',
		descript = '',
		icon = load("res://assets/images/iconsskills/Attack.png"),
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage','ads', 'water'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'poison', duration = 3})],
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'all',
		target_range = 'any',
		damage_type = 'water',
		sfx = [{code = 'projectile_fireball', target = 'target', period = 'predamage', duration = 0.34, hit_motion = 'push', arc = 25.0, color = '0a580e'}], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1.0, 
	},
	poison_bite = {
		code = 'poison_bite',
		descript = '',
		icon = load("res://assets/images/iconsskills/Attack.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','ads', 'dark'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'poison', duration = 5})],
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'melee',
		damage_type = 'dark',
		sfx = [
			{code = 'acid_bomb', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'squash'},
			{code = 'at_bite', target = 'caster', period = 'windup', is_cast = true},
		], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1.5,
	},
	poison_bite_s = {
		code = 'poison_bite_s',
		descript = '',
		icon = load("res://assets/images/iconsskills/Attack.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','ads', 'dark'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'poison', duration = 5})],
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'melee',
		damage_type = 'dark',
		sfx = [
			{code = 'acid_bomb', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'squash'},
			{code = 'at_bite', target = 'caster', period = 'windup', is_cast = true},
		], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1.2,
	},
	spider_aoe = {
		code = 'spider_aoe',
		descript = '',
		icon = load("res://assets/images/iconsskills/Attack.png"),
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage','ads', 'water', 'aoe'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'poison', duration = 2})],
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'all',
		target_range = 'any',
		damage_type = 'water',
		sfx = [
			{code = 'at_bite', target = 'caster', period = 'windup', is_cast = true},
			{code = 'projectile_fireball', target = 'target', period = 'predamage', duration = 0.34, hit_motion = 'push', arc = 25.0, color = '0a580e'}
		], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 0.2, 
	},
	sticky_web = {
		code = 'sticky_web',
		descript = '',
		icon = load("res://assets/images/iconsskills/Attack.png"),
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage','ads', 'earth', 'aoe'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'e_s_ensnare', duration = 1})],
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		repeat = 2,
		keep_target = variables.TARGET_NOKEEP,
		next_target = variables.NT_ANY,
		catalysts = {},
		target = 'enemy',
		target_number = 'x_random',
		number_rnd_targets = 3,
		target_range = 'any',
		damage_type = 'earth',
		sfx = [
			{code = 'projectile_fireball', target = 'target', period = 'predamage', duration = 0.4, speed = 1.2, no_delays = true, color = 'c3c3c3'},
			{code = 'ensnare', target = 'target', period = 'predamage', duration = 0.2, no_repeat_delays = true},
			{code = 'cast_earth', target = 'caster', period = 'windup', is_cast = true}
		], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 0.4,
	},
	spider_ranged = {
		code = 'spider_ranged',
		descript = '',
		icon = load("res://assets/images/iconsskills/Attack.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','ads', 'earth'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'e_s_ensnare', duration = 1})],
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		repeat = 2,
		keep_target = variables.TARGET_NOKEEP,
		next_target = variables.NT_ANY,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'earth',
		sfx = [
			{code = 'projectile_fireball', target = 'target', period = 'predamage', duration = 0.4, speed = 1.2, no_delays = true, color = 'ededed'},
			{code = 'ensnare', target = 'target', period = 'predamage', duration = 0.2, no_repeat_delays = true},
			{code = 'cast_earth', target = 'caster', period = 'windup', is_cast = true}
		], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 0.4,
	},
	bleeding_strike = {#applies debuff: deal 25% bonus damage every turn for 4 turns
		code = 'bleeding_strike',
		descript = '',
		icon = load("res://assets/images/iconsskills/Lich-strike.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','debuff','ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'bleed', duration = 4})], 
		cost = {},
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'weapon',
		damage_type = 'weapon',
		value = ['caster.atk'],
		sfx = [
			{code = 'draw_blood', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'squash'},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'blade', hit = null},
	},
	shred = {
		code = 'shred',
		
		descript = '',
		icon = load("res://assets/images/iconsskills/Attack.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','ads'],
		reqs = [],
		targetreqs = [],
#		effects = [Effectdata.rebuild_template({effect = 'e_s_shred_old', duration = 3})], #if change to new version - Effectdata.rebuild_template_globals({effect = 'e_s_shred2'})
		effects = [Effectdata.rebuild_template({effect = 'shred', duration = 2})], 
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'melee',
		damage_type = 'weapon',
		sfx = [
			{code = 'sunder', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'tilt'},
			{code = 'mind_blast', target = 'target', period = 'postdamage'},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true}
		],
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1.3,
	},
	growl = {
		code = 'growl',
		
		descript = '',
		icon = load("res://assets/images/iconsskills/Attack.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['aoe', 'damage', 'air', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'e_s_growl', duration = 3})],
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'x_random',
		number_rnd_targets = 3,
		target_range = 'any',
		damage_type = 'air',
		sfx = [
			{code = 'tauntwave', target = 'caster', period = 'predamage'},
			{code = 'cast_air', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 0.5,
	},
	magicward = {
		code = 'magicward',
		
		descript = '',
		icon = load("res://assets/images/iconsskills/Attack.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['buff'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'e_s_mward'})],
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'ally',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [{code = 'elemental_protection', target = 'target', period = 'predamage'},], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 0,
	},
	windblast = { 
		code = 'windblast',
		descript = '',
		icon = load("res://assets/images/iconsskills/Attack.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage', 'debuff', 'air', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'silence', duration = 3, chance = 0.5})], 
		cost = {},
		charges = 0,
		combatcooldown = 1,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'x_random',
		number_rnd_targets = 3,
		target_range = 'any',
		damage_type = 'air',
		sfx = [
			{code = 'projectile_fireball', target = 'target', period = 'predamage', duration = 0.25, arc = 0, speed = 1.2, no_delays = true, color = '87fff1'},
			{code = 'wind_blade', target = 'target', period = 'predamage', duration = 0.2, no_repeat_delays = true},
			{code = 'cast_air', target = 'caster', period = 'windup', is_cast = true, no_delays = true}],
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1.1,
	},
	swipe_en = {
		code = 'swipe_en',
		descript = '',
		icon = load("res://assets/images/iconsskills/Heavy-Strike.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'stun', duration = 1})], 
		cost = {},
		repeat = 2,
		random_target = true,
		charges = 0,
		combatcooldown = 1,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'melee',
		damage_type = 'normal',
		sfx = [
			{code = '', code_repeat = {
				1 : "targetattack", 2 : "devastation_2",}, 
				target = 'target', period = 'predamage', duration = 0.2, hit_motion = 'squash', no_repeat_delays = true},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = 'avalanche', strike = null, hit = null, hittype = 'dynamic'},
		value = 1.2
	},
	voidslam = {
		code = 'voidslam',
		descript = '',
		icon = load("res://assets/images/iconsskills/Attack.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','ads', 'debuff', 'aoe', 'dark'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'e_s_slam', duration = 2})],
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'dark',
		sfx = [
			{code = 'projectile_fireball', target = 'target', period = 'predamage', duration = 0.5, hit_motion = 'push', arc = 1800.0, color = '350782'},
			{code = 'debuff', target = 'target', period = 'predamage'},
			{code = 'cast_dark', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1.0,
	},
	
	light_spell_aoe = {
		code = 'light_spell_aoe',
		descript = '',
		icon = load("res://assets/images/iconsskills/light_spell_aoe.png"),
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage','light', 'aoe', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'e_t_holy', duration = 3})], 
		cost = {},
		charges = 0,
		combatcooldown = 1,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'all',
		target_range = 'any',
		damage_type = 'light',
		sfx = [
			{code = 'radiance', target = 'target_group', period = 'windup'},
			{code = 'cast_light', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 0.3
	},
	
	take_position = { #aire unique skill
		code = 'take_position',
		descript = '',
		icon = load("res://assets/images/iconsskills/takeposition.png"),
		type = 'combat', 
		ability_type = 'spell',
		tags = ['buff','support', 'instant'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'e_s_takeposition'})], 
		cost = {},
		charges = 0,
		combatcooldown = 5,
		cooldown = 0,
		catalysts = {},
		target = 'self',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'weapon',
		damage = 0,
		sfx = [{code = 'take_position', target = 'target', period = 'predamage'}], 
		sounddata = {initiate = null, strike = null, hit = null},
		value = ['0'],
		damagestat = 'no_stat'
	},
	lesser_heal = { #enemy version
		code = 'lesser_heal',
		descript = '',
		icon = load("res://assets/images/iconsskills/Heal.png"),
		type = 'combat', 
		ability_type = 'spell',
		tags = ['heal', 'noreduce', 'noevade','support'],
		reqs = [],
		targetreqs = [],
		effects = [], 
		cost = {},
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		target = 'ally',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'light',
		sfx = [
			{code = 'heal', target = 'target', period = 'predamage'},
			{code = 'cast_light', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'skill_scene', hit = null},
		value = [['caster.matk', '*1.3']],
		damagestat = ['-damage_hp']
	},
	#items
	zephyra_underwear = {
		new_syntax = true,
		code = 'zephyra_underwear',
		descript = '',
		type = 'social',
		ability_type = 'skill',
		reqs = [],
		targetreqs = [],
		effects = [],
		cost = {},
		charges = 0,
		cooldown = 0,
		icon = null,
		tags = [],
		special = 'zephyra_underwear',
	},
	cleave_w = {
		code = 'cleave_w',
		descript = '',
		icon = "res://assets/images/iconsskills/swipe.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage', 'aoe', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'bleed', chance = 0.3, duration = 2})], 
		cost = {mp = 5},
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'line',
		target_range = 'melee',
		damage_type = 'weapon',
		aipatterns = ['attack'],
		allowedtargets = ['enemy'],
		value = 0.9,
		sfx = [
			{code = 'cleave', target = 'target_line', period = 'predamage', sync_to_hit = true, hit_motion = 'push'},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = null, strike = 'fleshhit', hit = null},
	},
	crippling_bite = {
		code = 'crippling_bite',
		descript = '',
		icon = "res://assets/images/iconsskills/swipe.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage', 'basic', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'bleed', chance = 0.5, duration = 2}), 
			Effectdata.rebuild_template({effect = 'disarm', duration = 1})
		],
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'melee',
		damage_type = 'weapon',
		aipatterns = ['attack'],
		allowedtargets = ['enemy'],
		value = 1,
		sfx = [{code = 'mind_blast', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'squash'},{code = 'at_bite', target = 'caster', period = 'windup', is_cast = true},], 
		sounddata = {initiate = null, strike = 'fleshhit', hit = null},
	},
	frightening_howl = {
		code = 'frightening_howl',
		descript = '',
		icon = "res://assets/images/iconsskills/swipe.png",
		type = 'combat', 
		ability_type = 'spell',
		tags = ['debuff', 'ads', 'damage', 'dark'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'fear', chance = 0.5, duration = 2})],
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'all',
		target_range = 'melee',
		damage_type = 'dark',
		aipatterns = ['attack'],
		allowedtargets = ['enemy'],
		value = 1,
		sfx = [
			{code = 'tauntwave', target = 'caster', period = 'predamage'},
			{code = 'cast_dark', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = 'spell_void', strike = null, hit = null},
	},
	leadersmark_s = { 
		code = 'leadersmark',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['debuff', 'ads', 'damage'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'e_s_hmark', duration = 3}), 
			Effectdata.rebuild_template({effect = 'burn', chance = 0.5, duration = 3})
		], 
		cost = {},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'fire',
		sfx = [
			{code = 'projectile_fireball', target = 'target', period = 'predamage', duration = 0.235, arc = 35.0},
			{code = 'leader_mark', target = 'target', period = 'predamage'},
			{code = 'cast_fire', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 0.7,
	},
	fire_lung = {
		code = 'fire_lung',
		descript = '',
		icon = load("res://assets/images/iconsskills/firecleave.png"),
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','aoe', 'fire', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'burn', chance = 0.2, duration = 2})], 
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'row',
		target_range = 'weapon',
		damage_type = 'fire',
		sfx = [
			{code = 'magma_blast', target = 'target', period = 'postdamage', sync_to_hit = true, hit_motion = 'tilt'},
			{code = 'holy_lance_step', target = 'caster', period = 'windup'}], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1.1
	},
	blinding_heat = {
		code = 'blinding_heat',
		descript = '',
		icon = "res://assets/images/iconsskills/swipe.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage', 'basic', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'blind', duration = 1})], 
		cost = {},
		repeat = 2,
		keep_target = variables.NT_ANY,
		next_target = variables.NT_ANY,
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		sfx = [
			{code = 'ensnare', target = 'target', period = 'predamage',no_repeat_delays = true},
			{code = 'debuff', target = 'target', period = 'predamage',sync_to_hit = true,no_repeat_delays = true},
			{code = 'cast_fire', target = 'caster', period = 'windup', is_cast = true}
		],
		target = 'enemy',
		target_number = 'single',
		target_range = 'melee',
		damage_type = 'weapon',
		aipatterns = ['attack'],
		allowedtargets = ['enemy'],
		value = 0.8,
	},
	purification_by_fire = {
		code = 'purification_by_fire',
		descript = '',
		icon = "res://assets/images/iconsskills/swipe.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage', 'ads', 'dark'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'silence', duration = 1}), 
			Effectdata.rebuild_template({effect = 'stun', duration = 1}), 
			Effectdata.rebuild_template({effect = Effectdata.rebuild_remove_effect('burn')})
		], 
		cost = {},
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		sfx = [
			{code = 'healing_light', target = 'target', period = 'windup'},
			{code = 'magma_blast', target = 'target', period = 'predamage',sync_to_hit = true, hit_motion = 'squash'},
			{code = 'cast_fire', target = 'caster', period = 'windup', is_cast = true}
		],
		sounddata = {initiate = 'skill_scene', strike = null, hit = 'firehit', hittype = 'static'},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'fire',
		aipatterns = ['attack'],
		allowedtargets = ['enemy'],
		value = 1.5,
	},
	hot_metal = {
		code = 'hot_metal',
		descript = '',
		icon = "res://assets/images/iconsskills/icon_elementa_weakness.png",
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage','ads'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'shred', duration = 3}), 
			Effectdata.rebuild_template({effect = 'burn', duration = 2})
		], 
		cost = {mp = 3},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [{code = 'debuff', target = 'target', period = 'windup'},
			{code = 'fire_shield', target = 'target', period = 'predamage',sync_to_hit = true, hit_motion = 'squash'},
			{code = 'cast_fire', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1,
	},
	scorched_earth = { 
		code = 'scorched_earth',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage', 'aoe', 'ads', 'fire'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'burn', chance = 0.3, duration = 2}), 
			Effectdata.rebuild_template({effect = 'blind', duration = 1})
		], 
		cost = {},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'all',
		target_range = 'any',
		damage_type = 'fire',
		sfx = [{code = 'inferno', target = 'target_group', period = 'windup'},
			{code = 'charge_fire', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = 'firebolt', strike = null, hit = 'spell_explosion', hittype = 'static'},
		value = 0.3,
	},
	glaciation = { 
		code = 'glaciation',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage', 'ads', 'air'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'stun', duration = 1}), 
			Effectdata.rebuild_template({effect = 'shred', duration = 2}), 
			Effectdata.rebuild_template({effect = 'shatter', duration = 2})
		],
		cost = {mp = 3},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		sfx = [{code = 'frost_prison', target = 'target', period = 'predamage'},{code = 'charge_frost', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'combat_electric_charge_strike', hit = null},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'water',
		value = 1.3,
	},
	north_wind = { 
		code = 'north_wind',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damdge', 'aoe', 'ads', 'air'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'wet'}), 
			Effectdata.rebuild_template({effect = 'disarm', duration = 1, chance = 0.3})
		], 
		cost = {},
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		sfx = [{code = 'blizzard', target = 'target_line', period = 'windup'},
			{code = 'charge_frost', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = 'spell_break', strike = null, hit = null},
		target = 'enemy',
		target_number = 'line',
		target_range = 'any',
		damage_type = 'air',
		value = 1,
	},
	cruelty = {
		code = 'cruelty',
		descript = '',
		icon = "res://assets/images/iconsskills/swipe.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage', 'basic', 'ads', 'aoe'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect =  'fear', duration = 2})], 
		cost = {},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'row',
		target_range = 'melee',
		damage_type = 'weapon',
		sfx = [
			{code = 'execution', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'tilt'},
			{code = 'blood_boil', target = 'target', period = 'postdamage'},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true, motion = 'execution_leap'}],
		sounddata = {initiate = null, strike = 'melee_attack', hit = null},
		aipatterns = ['attack'],
		allowedtargets = ['enemy'],
		value = 1,
	},
	hunters_mark = { 
		code = 'hunters_mark',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['debuff', 'damage', 'ads', 'mind'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'e_s_hmark', duration = 3}), 
			Effectdata.rebuild_template({effect = 'fear', duration = 3})
		], 
		cost = {},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'mind',
		sfx = [
			{code = 'projectile_arrow', target = 'target', period = 'predamage', duration = 0.15, arc = 20.0, boom_size = 150.0, size = 1.0},
			{code = 'leader_mark', target = 'target', period = 'predamage'},
			{code = 'hide', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 0.8,
	},
	shrill_whistle = { 
		code = 'shrill_whistle',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'spell',
		tags = ['debuff', 'damage', 'ads', 'mind'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'e_s_hmark', duration = 3})], 
		cost = {},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'x_random',
		number_rnd_targets = 2,
		target_range = 'any',
		damage_type = 'mind',
		sfx = [
			{code = 'trap_cast', target = 'target', period = 'predamage'},
			{code = 'cast_mind', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = 'mansion_day_birds', strike = 'blade', hit = null},
		value = 1,
	},
	hunting = {
		code = 'hunting',
		descript = '',
		icon = "res://assets/images/iconsskills/swipe.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage', 'basic', 'aoe', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'bleed', chance = 0.3, duration = 1})], 
		cost = {},
		repeat = 2,
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'x_random',
		number_rnd_targets = 4,
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [
			{code = 'arrow_rain', target = 'target_group', period = 'predamage', sync_to_hit = true}], 
		sounddata = {initiate = null, strike = 'arrow', hit = null},
		aipatterns = ['attack'],
		allowedtargets = ['enemy'],
		value = 0.8,
	},
	enchanting_whisper = { 
		code = 'enchanting_whisper',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'spell',
		tags = ['debuff', 'aoe', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'cursed', duration = 2}), 
			Effectdata.rebuild_template({effect = 'sleep', chance = 0.3, duration = 1})
		], 
		cost = {},
		charges = 0,
		combatcooldown = 4,
		cooldown = 0,
		catalysts = {},
		sfx = [
			{code = 'soothe', target = 'caster', period = 'windup'},
			{code = 'heal', target = 'target', period = 'predamage'},
			{code = 'debuff', target = 'target', period = 'predamage'},
			{code = 'cast_mind', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = 'skill_scene', strike = null, hit = null},
		target = 'enemy',
		target_number = 'all',
		target_range = 'any',
		damage_type = 'mind',
		value = 0
	},
	inferno_en = {
		code = 'inferno_en',
		descript = '',
		icon = "res://assets/images/iconsskills/FireBomb.png",
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage','ads','fire','aoe'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'burn', duration = 3})], 
		cost = {},
		charges = 0,
		combatcooldown = 5,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'all',
		target_range = 'any',
		damage_type = 'fire',
		sfx = [
			{code = 'inferno', target = 'target_group', period = 'windup'},
			{code = 'charge_fire', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = 'firebolt', strike = null, hit = 'spell_explosion', hittype = 'static'},
		value = 1,
	},
	curse_of_despair = { 
		code = 'curse_of_despair',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage','debuff', 'ads', 'dark'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'disarm', chance = 0.5, duration = 2}), 
			Effectdata.rebuild_template({effect = 'silence', chance = 0.5, duration = 2})
		], 
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'dark',
		sfx = [
			{code = 'projectile_fireball', target = 'target', period = 'predamage', duration = 0.5, hit_motion = 'push', arc = 250, color = '350782'},
			{code = 'disarm', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'squash'},
			{code = 'cast_dark', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = null, strike = 'spell_dark', hit = null, hittype = 'static'},
		value = 1.3,
	},
	sneak_shot = { 
		code = 'sneak_shot',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'poison', duration = 3})], 
		cost = {},
		charges = 0,
		combatcooldown = 1,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [{code = 'projectile_arrow', target = 'target', period = 'predamage', duration = 0.15, arc = 20.0, boom_size = 150.0, size = 1.0},
			{code = 'hide', target = 'caster', period = 'windup',},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true}
		], 
		sounddata = {initiate = null, strike = 'bow', hit = null},
		value = 1,
	},
	crack_of_the_whip = { 
		code = 'crack_of_the_whip',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','basic', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'fear', duration = 2})], 
		cost = {},
		charges = 0,
		combatcooldown = 1,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [
			{code = 'targetattack', target = 'caster', period = 'windup', is_cast = true},
			{code = 'targetattack', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'tilt'}
		], 
		sounddata = {initiate = null, strike = 'fleshhit', hit = null},
		value = 1,
	},
	torture = { 
		code = 'torture',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','aoe', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'fear', duration = 2}), 
			Effectdata.rebuild_template({effect = 'bleed', duration = 2, chance = 0.5})
		], 
		cost = {},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'line',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [
			{code = 'bolt_trap', target = 'target', period = 'predamage',},
			{code = 'sunder', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'tilt'},
			{code = 'blood_boil', target = 'target', period = 'postdamage',},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = null, strike = 'fleshhit', hit = 'fleshhit'},
		value = 0.8,
	},
	rusty_trap = { 
		code = 'rusty_trap',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','debuff', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'bleed', duration = 2}), 
			Effectdata.rebuild_template({effect = 'poison', duration = 2}), 
			Effectdata.rebuild_template({effect = 'e_s_ensnare', duration = 2})
		], 
		cost = {},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [{code = 'trap_snare', target = 'target', period = 'predamage'},],
		sound = [],
		value = 1,
	},
	sneaky_trick = { 
		code = 'sneaky_trick',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','aoe', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'disarm',  duration = 1}), 
			Effectdata.rebuild_template({effect = 'shred', duration = 2})
		], 
		cost = {},
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'x_random',
		number_rnd_targets = 2,
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [
			{code = 'disarm', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'tilt'},
			{code = 'hide', target = 'caster', period = 'windup',},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true},
		],
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1,
	},
	herokiller = { 
		code = 'herokiller',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'stun', duration = 1})], 
		cost = {},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'melee',
		damage_type = 'weapon',
		sfx = [
			{code = 'execution', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'tilt'},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true, motion = 'execution_leap'}],
		sounddata = {initiate = null, strike = 'melee_attack', hit = null},
		value = 1.3,
	},
	flash_stone = { 
		code = 'flash_stone',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage','debuff', 'ads', 'light'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'blind', duration = 2, chance = 0.7}), 
			Effectdata.rebuild_template({effect = 'stun', duration = 1, chance = 0.3})
		], 
		cost = {},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'all',
		target_range = 'any',
		damage_type = 'light',
		sfx = [
			{code = 'projectile_fireball', target = 'target_group', period = 'predamage', duration = 0.4, speed = 1.2, arc = 750, no_delays = true, color = '96503e'},
			{code = 'radiance', target = 'target_group', period = 'predamage'},
			{code = 'cast_light', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 0.6,
	},
	shock_charge = { 
		code = 'shock_charge',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage','ads', 'air', 'aoe'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect =  'silence', duration = 1, chance = 0.7}), 
			Effectdata.rebuild_template({effect = 'disarm', duration = 1, chance = 0.7})
		], 
		cost = {},
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'row',
		target_range = 'any',
		damage_type = 'air',
		sfx = [{code = 'chain_lightning', target = 'target_group', period = 'predamage', duration = 0.76, windup = 0.66, jitter = 25.0, branch_stagger = 0.1, hit_motion = 'push'}], 
		sounddata = {initiate = null, strike = 'spell_lightning', hit = 'combat_electric_charge_strike', hittype = 'static'},
		value = 1,
	},
	spiked_bomb = { 
		code = 'spiked_bomb',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'spell',
		tags = ['damage','aoe', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'bleed', duration = 2})], 
		cost = {},
		charges = 0,
		combatcooldown = 2,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'line',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [
			{code = 'projectile_fireball', target = 'target_line', period = 'predamage', duration = 0.4, speed = 1.2, arc = 750, no_delays = true, color = '96503e'},
			{code = 'tauntwave', target = 'target_line', period = 'predamage',sync_to_hit = true, hit_motion = 'tilt'},
			{code = 'bolt_trap', target = 'target', period = 'postdamage',}
		], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 0.8,
	},
	monstrous_swing = { 
		code = 'monstrous_swing',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','aoe', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'stun', duration = 1, chance = 0.5})], 
		cost = {},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'line',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [
			{code = 'cleave', target = 'target_line', period = 'predamage', sync_to_hit = true, hit_motion = 'push'},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true}], 
		sounddata = {initiate = null, strike = 'melee_attack', hit = null},
		value = 0.7,
	},
	monstrous_grip = { 
		code = 'monstrous_grip',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','ads'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'e_s_ensnare', duration = 2}), 
			Effectdata.rebuild_template({effect = 'silence',  duration = 1}), 
			Effectdata.rebuild_template({effect = 'disarm', duration = 1})
		], 
		cost = {},
		charges = 0,
		combatcooldown = 1,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [
			{code = 'devour_magic', target = 'target', period = 'windup', is_cast = true},
			{code = 'mind_blast', target = 'target', period = 'predamage',sync_to_hit = true, hit_motion = 'squash'}
		], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1,
	},
	bile_corrosive = { 
		code = 'bile_corrosive',
		descript = '',
		icon = "res://assets/images/iconsskills/Command.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage','ads', 'aoe', 'water'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'poison', duration = 2}),
			Effectdata.rebuild_template({effect = 'shred',  duration = 3})
		], 
		cost = {},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'line',
		target_range = 'any',
		damage_type = 'water',
		sfx = [
			{code = 'projectile_fireball', target = 'target', period = 'predamage', duration = 0.32, hit_motion = 'push', arc = 650.0, color = 'befe5b'},
			{code = 'acid_bomb', target = 'target', period = 'predamage'},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true},], 
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 0.8,
	},
	pecking = {
		code = 'pecking',
		descript = '',
		icon = "res://assets/images/iconsskills/swipe.png",
		type = 'combat', 
		ability_type = 'skill',
		tags = ['damage', 'basic', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = [
			Effectdata.rebuild_template({effect = 'bleed', chance = 0.5, duration = 2}),
			Effectdata.rebuild_template({effect = 'fear', chance = 0.7, duration = 1})
		],
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'any',
		damage_type = 'weapon',
		aipatterns = ['attack'],
		allowedtargets = ['enemy'],
		sfx = [{code = 'at_bite', target = 'caster', period = 'windup', is_cast = true, motion = 'execution_leap'},
			{code = 'spirit_eagle', target = 'target', period = 'predamage', speed = 4, sync_to_hit = true, hit_motion = 'tilt'},], 
		sounddata = {initiate = null, strike = 'fleshhit', hit = null},
		value = 1,
	},
}


var global_variations = [
	{
		template_reqs = [
			{attribute = 'target_number', operant = 'in', value = ['single', 'line']},
			{attribute = 'ability_type', operant = 'neq', value = 'item'},
			{attribute = 'target', operant = 'eq', value = 'enemy'},
			],
#		reqs = [],
		reqs = [{code = 'has_status', status = 'combat_casting', check = true}],
		set = {target_range = 'melee'},
	},
#	{ #removed due to no way to check skill handler mode in advance
#		template_reqs = [
#			{attribute = 'tags', operant = 'has', value = 'damage'},
#			{attribute = 'target_number', operant = 'eq', value = 'single'},
#			{attribute = 'ability_type', operant = 'eq', value = 'spell'},
#			{attribute = 'follow_up', operant = 'eq', value = null},
#		],
#		reqs = [],
#		reqs = [{code = 'has_status', status = 'combat_casting', check = true}],
#		set = {follow_up = 'attack'},
#	},
	{
		template_reqs = [
			{attribute = 'target', operant = 'in', value = ['self', 'ally']},
			{attribute = 'type', operant = 'neq', value = 'auto'},
			],
		reqs = [],
		append = {tags = 'targets_ally'},
	},
	{
		template_reqs = [
			{attribute = 'ability_type', operant = 'eq', value = 'skill'},
			{attribute = 'target_range', operant = 'in', value = ['any', 'weapon']},
			{attribute = 'tags', operant = 'has', value = 'damage'},
			],
		reqs = [{code = 'trait', trait = 'blending_shadows', check = true}],
		append = {effects = 'e_tr_blending_shadows'},
	},
]


var training_actions = {
	praise = {
		code = 'praise',
		type = 'positive',
		name = 'ACTIONPRAISE',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'praise',
		scene_text = '',
		result_text = {},
		bonus_changes = [],
		reqs = [],
		reqs_trainer = [],
		cost = {},
	},
	reward = {
		code = 'reward',
		type = 'positive',
		name = 'ACTIONREWARD',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'reward',
		scene_text = '',
		result_text = {},
		bonus_changes = [
			{type = 'disposition', check = ['weak', 'kink'], chance = {fail_mul = 0, resist_mul = 0}},
		],
		reqs = [],
		reqs_trainer = [],
		cost = {gold = 10},
		disposition_affects = ['humiliation']
	},
	dayoff = {
		code = 'dayoff',
		type = 'positive',
		name = 'ACTIONDAYOFF',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'day_off',
		scene_text = '',
		result_text = {},
		bonus_changes = [
			{type = 'always', chance = {fail_mul = 0}},
		],
		reqs = [],
		reqs_trainer = [],
		cost = {},
		disposition_affects = ['social']
	},
	slap = {
		code = 'slap',
		type = 'physical',
		name = 'ACTIONSLAP',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'slap',
		scene_text = '',
		result_text = {},
		bonus_changes = [],
		reqs = [],
		reqs_trainer = [],
		cost = {},
		disposition_affects = ['positive']
	},
	spank = {
		code = 'spank',
		type = 'physical',
		name = 'ACTIONSPANK',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'spank',
		scene_text = '',
		result_text = {},
		bonus_changes = [],
		reqs = [],
		reqs_trainer = [],
		cost = {},
	},
	whip = {
		code = 'whip',
		type = 'physical',
		name = 'ACTIONWHIP',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'punish',
		scene_text = '',
		result_text = {},
		bonus_changes = [],
		reqs = [],
		reqs_trainer = [],
		cost = {},
		disposition_affects = ['magic']
	},
	scold = {
		code = 'scold',
		type = 'humiliation',
		name = 'ACTIONSCOLD',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'warn',
		scene_text = '',
		result_text = {},
		bonus_changes = [],
		reqs = [],
		reqs_trainer = [],
		cost = {},
	},
	insult = {
		code = 'insult',
		type = 'humiliation',
		name = 'ACTIONINSULT',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'warn',
		scene_text = '',
		result_text = {},
		bonus_changes = [],
		reqs = [],
		reqs_trainer = [],
		cost = {},
		disposition_affects = ['positive']
	},
	kneel = {
		code = 'kneel',
		type = 'humiliation',
		name = 'ACTIONKNEEL',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'kneel',
		scene_text = '',
		result_text = {},
		bonus_changes = [
			{type = 'disposition', check = ['weak', 'kink'], effect = {loyalty_add = [3, 5]}},
			{type = 'disposition', check = ['resist'], effect = {training_points_add = -3}},
			],
		reqs = [],
		reqs_trainer = [],
		cost = {},
		disposition_affects = ['social']
	},
	shame = {
		code = 'shame',
		type = 'social',
		name = 'ACTIONSHAME',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'warn',
		scene_text = '',
		result_text = {},
		bonus_changes = [],
		reqs = [],
		reqs_trainer = [],
		cost = {},
	},
	punish = {
		code = 'punish',
		type = 'social',
		name = 'ACTIONPUNISH',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'public_punish',
		scene_text = '',
		result_text = {},
		bonus_changes = [],
		reqs = [],
		reqs_trainer = [],
		cost = {},
	},
	molest = {
		code = 'molest',
		type = 'social',
		name = 'ACTIONMOLEST',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'grope',
		scene_text = '',
		result_text = {},
		bonus_changes = [
			{type = 'disposition', check = ['weak', 'kink'], effect = {loyalty_add = [3, 5]}},
			{type = 'disposition', check = ['resist'], effect = {training_points_add = [-10, -7]}},
		],
		reqs = [],
		reqs_trainer = [],
		cost = {},
		disposition_affects = ['sexual']
	},
	grope = {
		code = 'grope',
		type = 'sexual',
		name = 'ACTIONGROPE',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'grope',
		scene_text = '',
		result_text = {},
		bonus_changes = [],
		reqs = [],
		reqs_trainer = [],
		cost = {},
		disposition_affects = ['physical']
	},
	strip = {
		code = 'strip',
		type = 'sexual',
		name = 'ACTIONSTRIP',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'strip',
		scene_text = '',
		result_text = {},
		bonus_changes = [],
		reqs = [],
		reqs_trainer = [],
		cost = {},
		disposition_affects = ['social']
	},
	rape = {
		code = 'rape',
		type = 'sexual',
		name = 'ACTIONRAPE',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'grope',
		scene_text = '',
		result_text = {},
		bonus_changes = [],
		reqs = [],
		reqs_trainer = [],
		showup_reqs = [],
		disposition_affects = ['positive','humiliation'],
		cost = {},
	},
	edge = {
		code = 'edge',
		type = 'sexual',
		name = 'ACTIONEDGE',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'abuse',
		scene_text = '',
		result_text = {},
		bonus_changes = [
			{type = 'disposition', check = ['resist', 'neutral'], effect = {training_points_add = [-25, -15]}},
			{type = 'disposition', check = ['kink'], effect = {loyalty_add = [5, 6]}},
		],
		reqs = [],
		reqs_trainer = [{code = 'unique', value = 'amelia'}],
		showup_reqs = [{code = 'unique', value = 'amelia'}],
		cost = {},
	},
	publicuse = {
		code = 'publicuse',
		type = 'sexual',
		name = 'ACTIONPUBLICUSE',
		icon = "res://assets/Textures_v2/CLASS_INFO/Skills Icons/icon_basic_combat.png",
		descript = '',
		scene_image = 'public_use',
		scene_text = '',
		result_text = {},
		bonus_changes = [
			{type = 'always', effect = {loyalty_add = [3, 5]}},
			{type = 'disposition', check = ['resist', 'neutral', 'weak'], effect = {training_points_add = [-50, -40]}},
		],
		reqs = [],
		reqs_trainer = [],
		cost = {},
		disposition_affects = ['positive', 'humiliation']
	},
	mindread = {
		code = 'mindread',
		type = 'magic',
		name = 'ACTIONMINDREAD',
		icon = "res://assets/images/iconsskills/Mindread.png",
		descript = '',
		descript_mastery = '',
		scene_image = 'mindread',
		scene_text = '',
		result_text = {},
		bonus_changes = [{type = 'always', effect = {loyalty_mul = 0, training_points_mul = 0}},],
		reqs = [],
		reqs_trainer = [{code = 'tree_rank', node = 'mindread', operant = 'gte', value = 1}],
		cost = {mana = 3},
	},
	influence = {
		code = 'influence',
		type = 'magic',
		name = 'ACTIONINFLUENCE',
		icon = "res://assets/images/iconsskills/Warn.png",
		descript = '',
		descript_mastery = '',
		scene_image = 'sedation',
		scene_text = '',
		result_text = {},
		bonus_changes = [{type = 'always', chance = {resist_add = -30}},],
		reqs = [],
		reqs_trainer = [{code = 'tree_rank', node = 'influence', operant = 'gte', value = 1}],
		cost = {mana = 5},
		disposition_affects = [['positive', 'physical', 'humiliation', 'social', 'sexual']]
	},
	stronginfluence = {
		code = 'stronginfluence',
		type = 'magic',
		name = 'ACTIONSTRONGINFLUENCE',
		icon = "res://assets/images/iconsskills/Charm.png",
		descript = '',
		descript_mastery = '',
		scene_image = 'sedation',
		scene_text = '',
		result_text = {},
		bonus_changes = [{type = 'always', chance = {success_mul = 2, resist_add = -60}},],
		reqs = [],
		reqs_trainer = [{code = 'tree_rank', node = 'stronginfluence', operant = 'gte', value = 1}],
		cost = {mana = 10},
	},
	mindcontrol = {
		code = 'mindcontrol',
		type = 'magic',
		name = 'ACTIONMINDCONTROL',
		icon = "res://assets/images/iconsskills/Mind_Control.png",
		descript = '',
		descript_mastery = '',
		scene_image = 'mindcontrol',
		scene_text = '',
		result_text = {},
		bonus_changes = [
			{type = 'always', chance = {resist_add = -90}},
			{type = 'always', effect = {loyalty_mul = 2, training_points_mul = 2}},
			],
		reqs = [],
		reqs_trainer = [{code = 'tree_rank', node = 'hypnosis', operant = 'gte', value = 1}],
		cost = {mana = 25},
	},
}

var training_categories = {
	positive = {
		name = 'ACTIONTYPEPOSITIVE',
		description = '',
		icon = "res://assets/Textures_v2/CHAR_INFO/loyalty/Assigned trainer/icons_40x40/like.png",
		bonus_changes = [
			{type = 'trainer_class', check = 'master', chance = {success_add = 15, crit_success_add = 5}},
			{type = 'trainer_class', check = 'renown_royalty', chance = {success_add = 10}},
			{type = 'trainer_class', check = 'headgirl', chance = {success_add = 10}},
			{type = 'trainer_class', check = 'director', chance = {resist_add = -10, fail_add = -10}},
			{type = 'trainer_class', check = 'trainer', result = ['success', 'crit_success'], effect = {training_points_add = 2}},
			{type = 'trainer_class', check = 'trainer', result = ['fail', 'resist'], effect = {training_points_add = 1}},
			{type = 'trainer_status', check = 'mentor', result = ['success', 'crit_success'], effect = {training_points_add = 3}},
			{type = 'stat', stat = 'tame_factor', operant = 'gte', check = 6, effect = {training_points_mul = 2}},
			{type = 'stat', stat = 'personality', operant = 'eq', check = 'shy', effect = {loyalty_mul = 1.15}},
		]
	},
	physical = {
		name = 'ACTIONTYPEPHYSICAL',
		description = '',
		icon = "res://assets/Textures_v2/CHAR_INFO/loyalty/Assigned trainer/icons_40x40/whip.png",
		bonus_changes = [
			{type = 'trainer_class', check = 'master', chance = {success_add = 15, crit_success_add = 5}},
			{type = 'trainer_class', check = 'renown_royalty', chance = {success_add = 10}},
			{type = 'trainer_class', check = 'sadist', effect = {loyalty_mul = 1.5}},
			{type = 'trainer_class', check = 'headgirl', chance = {success_add = 10}},
			{type = 'trainer_class', check = 'director', chance = {resist_add = -10, fail_add = -10}},
			{type = 'trainer_class', check = 'trainer', result = ['success', 'crit_success'], effect = {training_points_add = 2}},
			{type = 'trainer_class', check = 'trainer', result = ['fail', 'resist'], effect = {training_points_add = 1}},
			{type = 'trainer_status', check = 'mentor', result = ['success', 'crit_success'], effect = {training_points_add = 3}},
			{type = 'stat', stat = 'tame_factor', operant = 'gte', check = 6, effect = {training_points_mul = 2}},
			{type = 'stat', stat = 'personality', operant = 'eq', check = 'shy', effect = {loyalty_mul = 1.15}},
			]
	},
	humiliation = {
		name = 'ACTIONTYPEHUMILIATION',
		description = '',
		icon = "res://assets/Textures_v2/CHAR_INFO/loyalty/Assigned trainer/icons_40x40/knees.png",
		bonus_changes = [
			{type = 'trainer_class', check = 'master', chance = {success_add = 15, crit_success_add = 5}},
			{type = 'trainer_class', check = 'renown_royalty', chance = {success_add = 10}},
			{type = 'trainer_class', check = 'headgirl', chance = {success_add = 10}},
			{type = 'trainer_class', check = 'director', chance = {resist_add = -10, fail_add = -10}},
			{type = 'trainer_class', check = 'trainer', result = ['success', 'crit_success'], effect = {training_points_add = 2}},
			{type = 'trainer_class', check = 'trainer', result = ['fail', 'resist'], effect = {training_points_add = 1}},
			{type = 'trainer_status', check = 'mentor', result = ['success', 'crit_success'], effect = {training_points_add = 3}},
			{type = 'stat', stat = 'tame_factor', operant = 'gte', check = 6, effect = {training_points_mul = 2}},
			{type = 'stat', stat = 'personality', operant = 'eq', check = 'shy', effect = {loyalty_mul = 1.15}},
		]
	},
	social = {
		name = 'ACTIONTYPESOCIAL',
		description = '',
		icon = "res://assets/Textures_v2/CHAR_INFO/loyalty/Assigned trainer/icons_40x40/group.png",
		bonus_changes = [
			{type = 'trainer_class', check = 'master', chance = {success_add = 15, crit_success_add = 5}},
			{type = 'trainer_class', check = 'renown_royalty', chance = {success_add = 10}},
			{type = 'trainer_class', check = 'headgirl', chance = {success_add = 10}},
			{type = 'trainer_class', check = 'director', chance = {resist_add = -10, fail_add = -10}},
			{type = 'trainer_class', check = 'trainer', result = ['success', 'crit_success'], effect = {training_points_add = 2}},
			{type = 'trainer_class', check = 'trainer', result = ['fail', 'resist'], effect = {training_points_add = 1}},
			{type = 'trainer_status', check = 'mentor', result = ['success', 'crit_success'], effect = {training_points_add = 3}},
			{type = 'stat', stat = 'tame_factor', operant = 'gte', check = 6, effect = {training_points_mul = 2}},
			{type = 'stat', stat = 'personality', operant = 'eq', check = 'shy', effect = {loyalty_mul = 1.15}},
			]
	},
	sexual = {
		name = 'ACTIONTYPESEXUAL',
		description = '',
		icon = "res://assets/Textures_v2/CHAR_INFO/loyalty/Assigned trainer/icons_40x40/heart.png",
		bonus_changes = [
			{type = 'trainer_class', check = 'master', chance = {success_add = 15, crit_success_add = 5}},
			{type = 'trainer_class', check = 'renown_royalty', chance = {success_add = 10}},
			{type = 'trainer_trait', check = 'succubus', chance = {resist_add = -30, fail_add = -30}},
			{type = 'trainer_class', check = 'sadist', effect = {loyalty_mul = 1.5}},
			{type = 'trainer_class', check = 'headgirl', chance = {success_add = 10}},
			{type = 'trainer_class', check = 'director', chance = {resist_add = -10, fail_add = -10}},
			{type = 'trainer_class', check = 'trainer', result = ['success', 'crit_success'], effect = {training_points_add = 2}},
			{type = 'trainer_class', check = 'trainer', result = ['fail', 'resist'], effect = {training_points_add = 1}},
			{type = 'trainer_status', check = 'mentor', result = ['success', 'crit_success'], effect = {training_points_add = 3}},
			{type = 'stat', stat = 'tame_factor', operant = 'gte', check = 6, effect = {training_points_mul = 2}},
			{type = 'stat', stat = 'personality', operant = 'eq', check = 'shy', effect = {loyalty_mul = 1.15}},
			]
	},
	magic = {
		name = 'ACTIONTYPEMAGIC',
		description = '',
		icon =  "res://assets/Textures_v2/CHAR_INFO/loyalty/Assigned trainer/icons_40x40/magic effect.png",
		bonus_changes = [
			{type = 'trainer_class', check = 'master', chance = {success_add = 15, crit_success_add = 5}},
			{type = 'trainer_class', check = 'renown_royalty', chance = {success_add = 10}},
			{type = 'trainer_class', check = 'headgirl', chance = {success_add = 10}},
			{type = 'trainer_class', check = 'director', chance = {resist_add = -10, fail_add = -10}},
			{type = 'trainer_class', check = 'trainer', result = ['success', 'crit_success'], effect = {training_points_add = 2}},
			{type = 'trainer_class', check = 'trainer', result = ['fail', 'resist'], effect = {training_points_add = 1}},
			{type = 'trainer_status', check = 'mentor', result = ['success', 'crit_success'], effect = {training_points_add = 3}},
			{type = 'stat', stat = 'tame_factor', operant = 'gte', check = 6, effect = {training_points_mul = 2}},
			{type = 'stat', stat = 'personality', operant = 'eq', check = 'shy', effect = {loyalty_mul = 1.15}},
			]
	},
}

var masteries = {
	warfare = {
		type = 'combat',
		name = 'MASTERYWARFARE',
		icon = 'mastery_warfare',
		background = 'mastery_warfare',
		maxlevel = 5,
		passive = {atk = 1, hitrate = 3, damage_mod_melee = 0.03, counterattacks_max = 1.0/7.0},
		level1 = {combat_skills = ["draw_blood"], explore_skills = [], traits = [], action = []},
		level2 = {combat_skills = ["sunder"], explore_skills = [], traits = [], action = []},
		level3 = {combat_skills = ["cleave", "warcry"], explore_skills = [], traits = [], action = []},
		level4 = {combat_skills = ["strike_through"], explore_skills = [], traits = [], action = []},
		level5 = {combat_skills = ["execution"], explore_skills = [], traits = [], action = []},
	},
	protection = {
		type = 'combat',
		name = 'MASTERYPROTECTION',
		icon = 'mastery_protection',
		background = 'mastery_protection',
		maxlevel = 5,
		passive = {hpmax = 3, armor = 3, mdef = 2, damage_mod_melee = 0.015, counterattacks_max = 1.0/7.0},
		level1 = {combat_skills = ["taunt"], explore_skills = [], traits = [], action = []},
		level2 = {combat_skills = ["disarm_enemy"], explore_skills = [], traits = [], action = []},
		level3 = {combat_skills = ["provocation"], explore_skills = [], traits = [], action = []},
		level4 = {combat_skills = ["stonewall"], explore_skills = [], traits = [], action = []},
		level5 = {combat_skills = ["last_stand"], explore_skills = [], traits = [], action = []},
	},
	stealth = {
		type = 'combat',
		name = 'MASTERYSTEALTH',
		icon = 'mastery_stealth',
		background = 'mastery_stealth',
		maxlevel = 5,
		passive = {evasion = 5, damage_mod_skill = 0.02,  critchance = 1},
		level1 = {combat_skills = ["hide"], explore_skills = [], traits = [], action = []},
		level2 = {combat_skills = ["dip_poison",'trap'], explore_skills = [], traits = [], action = []},
		level3 = {combat_skills = ["backkick"], explore_skills = [], traits = [], action = []},
		level4 = {combat_skills = ["assassinate",'bolt_trap'], explore_skills = [], traits = [], action = []},
		level5 = {combat_skills = ["devastation"], explore_skills = [], traits = [], action = []},
	},
	marksmanship = {
		type = 'combat',
		name = 'MASTERYMARKSMANSHIP',
		icon = 'mastery_marksmanship',
		background = 'mastery_marksmanship',
		maxlevel = 5,
		passive = {armorpenetration = 2, hitrate = 5, speed = 2, damage_mod_ranged = 0.035},
		level1 = {combat_skills = ["strafe"], explore_skills = [], traits = [], action = []},
		level2 = {combat_skills = ['poisonarrows_apply'], explore_skills = [], traits = [], action = []},
		level3 = {combat_skills = ["ensnare"], explore_skills = [], traits = [], action = []},
		level4 = {combat_skills = ["firearrows_apply"], explore_skills = [], traits = [], action = []},
		level5 = {combat_skills = ["arrow_hail"], explore_skills = [], traits = [], action = []},
	},
	leadership = {
		type = 'combat',
		name = 'MASTERYLEADERSHIP',
		icon = 'mastery_leadership',
		background = 'mastery_leadership',
		maxlevel = 5,
		passive = {hpmax = 3, mpmax = 3, speed = 2},
		level1 = {combat_skills = ["first_aid"], explore_skills = [], traits = [], action = []},
		level2 = {combat_skills = ["inspire","leadersmark"], explore_skills = [], traits = [], action = []},#sic, change name to huntersmark
		level3 = {combat_skills = [], explore_skills = ["intimidating_presence"], traits = ["calming_touch"], action = []},
		level4 = {combat_skills = [], explore_skills = [], traits = ["stun_immunity"], action = []},
		level5 = {combat_skills = ["rally"], explore_skills = [], traits = [], action = []},
	},

	fire = {
		type = 'spell',
		name = 'MASTERYFIRE',
		icon = 'mastery_fire',
		background = 'mastery_fire',
		maxlevel = 6,
		passive = {atk = 1, speed = 2, damage_mod_fire = 0.03},
		level1 = {combat_skills = ["firearr"], explore_skills = [], traits = [], action = []},
		level2 = {combat_skills = ["bloodboil"], explore_skills = [], traits = [], action = []},
		level3 = {combat_skills = [], explore_skills = ["flame_sphere"], traits = [], action = []},
		level4 = {combat_skills = ["fire_shield"], explore_skills = [], traits = [], action = []},
		level5 = {combat_skills = ["magma_blast"], explore_skills = [], traits = [], action = []},
		level6 = {combat_skills = ["inferno"], explore_skills = [], traits = [], action = []},
	},
	water = {
		type = 'spell',
		name = 'MASTERYWATER',
		icon = 'mastery_water',
		background = 'mastery_water',
		maxlevel = 6,
		passive = {mdef = 2, damage_mod_water = 0.03, damage_mod_heal = 0.04},
		level1 = {combat_skills = ["rejuvenation"], explore_skills = [], traits = [], action = []},
		level2 = {combat_skills = ["water_edge"], explore_skills = [], traits = [], action = []},
		level3 = {combat_skills = ["water_shield"], explore_skills = [], traits = [], action = []},
		level4 = {combat_skills = ["frost_prison","clarity"], explore_skills = [], traits = [], action = []},
		level5 = {combat_skills = ["blizzard"], explore_skills = [], traits = [], action = []},
		level6 = {combat_skills = ["hailstorm"], explore_skills = [], traits = [], action = []},
	},
	earth = {
		type = 'spell',
		name = 'MASTERYEARTH',
		icon = 'mastery_earth',
		background = 'mastery_earth',
		maxlevel = 6,
		passive = {armor = 2, hpmax = 3, damage_mod_earth = 0.03},
		level1 = {combat_skills = ["earth_shield"], explore_skills = [], traits = [], action = []},
		level2 = {combat_skills = ["impale"], explore_skills = [], traits = [], action = []},
		level3 = {combat_skills = [], explore_skills = ["natures_gift"], traits = [], action = []},
		level4 = {combat_skills = ["overgrowth"], explore_skills = [], traits = [], action = []},
		level5 = {combat_skills = ["earthquake"], explore_skills = ['teleport'], traits = [], action = []},
		level6 = {combat_skills = ["disintegrate"], explore_skills = [], traits = [], action = []},
	},
	air = {
		type = 'spell',
		name = 'MASTERYAIR',
		icon = 'mastery_air',
		background = 'mastery_air',
		maxlevel = 6,
		passive = {evasion = 3, damage_mod_air = 0.04, critchance = 0.5},
		level1 = {combat_skills = ["wind_blade"], explore_skills = [], traits = [], action = []},
		level2 = {combat_skills = ["lightning"], explore_skills = ["wind_whispers"], traits = [], action = []},
		level3 = {combat_skills = ["haste"], explore_skills = [], traits = ["teasing_winds"], action = []},
		level4 = {combat_skills = ["chain_lightning"], explore_skills = [], traits = [], action = []},
		level5 = {combat_skills = ["air_shield"], explore_skills = [], traits = [], action = []},
		level6 = {combat_skills = ["tempest","eyeofthestorm"], explore_skills = [], traits = [], action = []},
	},
	light = {
		type = 'spell',
		name = 'MASTERYLIGHT',
		icon = 'mastery_light',
		background = 'mastery_light',
		maxlevel = 6,
		passive = {damage_mod_heal = 0.05, damage_mod_light = 0.03},
		level1 = {combat_skills = ["healing"], explore_skills = [], traits = [], action = []},
		level2 = {combat_skills = ["blessing"], explore_skills = [], traits = ['vigor'], action = []},
		level3 = {combat_skills = ["resurrect","elemental_protection"], explore_skills = [], traits = [], action = []},
		level4 = {combat_skills = ["pacify"], explore_skills = [], traits = [], action = []},
		level5 = {combat_skills = ["radiance"], explore_skills = [], traits = ["refreshing_pulse"], action = []},
		level6 = {combat_skills = ["mass_resurrect"], explore_skills = [], traits = [], action = []},
	},
	dark = {
		type = 'spell',
		name = 'MASTERYDARK',
		icon = 'mastery_dark',
		background = 'mastery_dark',
		maxlevel = 6,
		passive = {matk = 2, damage_mod_dark = 0.035, critmod = 0.025},
		level1 = {combat_skills = ["darkness"], explore_skills = [], traits = [], action = []},
		level2 = {combat_skills = ["black_tendrils"], explore_skills = [], traits = [], action = []},
		level3 = {combat_skills = ["malediction"], explore_skills = [], traits = [], action = []},
		level4 = {combat_skills = ["devour_magic"], explore_skills = [], traits = ["dark_rapture"], action = []},
		level5 = {combat_skills = ["veil"], explore_skills = [], traits = [], action = []},
		level6 = {combat_skills = ["skill_void"], explore_skills = [], traits = [], action = []},
	},
	mind = {
		type = 'spell',
		name = 'MASTERYMIND',
		icon = 'mastery_mind',
		background = 'mastery_mind',
		maxlevel = 6,
		passive = {mpmax = 3, hitrate = 3, damage_mod_mind = 0.03},
		level1 = {combat_skills = ["sleep"], explore_skills = [], traits = [], action = ["mindread"]},
		level2 = {combat_skills = ["mindblast"], explore_skills = [], traits = [], action = ["influence"], },
		level3 = {combat_skills = [], explore_skills = ["invigorate"], traits = ['meditation'], action = []},
		level4 = {combat_skills = [], explore_skills = [], traits = ["empathic_insight"], action = ["stronginfluence"]},
		level5 = {combat_skills = ["mindshatter", "hardened_grip"], explore_skills = [], traits = [], action = []},
		level6 = {combat_skills = [], explore_skills = [], traits = [], action = ["mindcontrol"]},
	},
}


#Skill trees replace the level lists of the masteries named here. Layout comes from skill_tree_layout.gd
#(exported from the tree editor), what each node does from skill_tree_effects.gd; setup_skill_trees() merges
#them once the skilldata modules are loaded: node.fx is the node's entry from the effects file.
var skill_trees = {}
var skill_tree_of_node = {}
#combat or exploration skill -> the tree node that teaches it
var tree_node_of_skill = {}
#points to spend in a tree for every level of its mastery: each mastery point put in, each free level
#(class, race, character data, an old save's bought levels)
const TREE_POINTS_PER_LEVEL = 3
#stacks of tree statuses that ride on another status, are invisible flags or come back after every cast
#(Guiding Winds): no combat log line for them
const TREE_QUIET_STACKS = ['blood_loss', 'crippling', 'relentless_again', 'tree_marker_second_wind', 'tree_marker_undying',
	'sixth_sense_cd', 'focus_fire', 'tree_ember', 'tree_fireshield_ignite', 'tree_glacial', 'tree_undertow', 'tree_spikes',
	'tree_quake_slow', 'tree_reflexes', 'tree_wind_avatar', 'guiding_winds']


func setup_skill_trees():
	for stack in TREE_QUIET_STACKS:
		if !Effectdata.effect_nolog.has(stack):
			Effectdata.effect_nolog.push_back(stack)
	#basic-attack copies the tree's answering strikes use, so their ranks can change them: Retaliation's
	#counter (Menace adds fear) and Sidestep's strike
	for code in ['stree_counter', 'stree_sidestep']:
		var copy = Skilllist.attack.duplicate(true)
		copy.code = code
		copy.erase('name')
		copy.tags.erase('basic')
		Skilllist[code] = copy
	skill_trees = load("res://assets/data/skill_tree_layout.gd").new().trees
	var fx_all = load("res://assets/data/skill_tree_effects.gd").new().nodes
	skill_tree_of_node.clear()
	var mods = []
	for tree_id in skill_trees:
		var tree = skill_trees[tree_id]
		tree.total = 0
		for node_id in tree.nodes:
			var node = tree.nodes[node_id]
			node.fx = fx_all.get(node_id, {todo = true})
			skill_tree_of_node[node_id] = tree_id
			tree.total += node.ranks
			var rank_list = node.fx.get('ranks', [])
			for i in range(rank_list.size()):
				var trait_id = 'stree_%s_%d' % [node_id, i + 1]
				var eff_ids = []
				var effects = rank_list[i].get('effects', [])
				for j in range(effects.size()):
					if effects[j] is String:
						eff_ids.push_back(effects[j])
					else:
						var eff_id = '%s_%d' % [trait_id, j]
						Effectdata.effect_table[eff_id] = effects[j]
						eff_ids.push_back(eff_id)
				Traitdata.traits[trait_id] = {
					code = trait_id,
					name = 'STREE_' + node_id.to_upper(),
					descript = '',
					visible = false,
					icon = null,
					effects = eff_ids,
					tags = ['skill_tree'],
					bonusstats = rank_list[i].get('stats', {}),
				}
			if node.fx.has('skill_ranks'):
				var data = node.fx.skill_ranks
				for rank in data.ranks:
					var line = data.ranks[rank].duplicate(true)
					line.reqs = [{code = 'tree_rank', node = node_id, operant = 'eq', value = rank, own = true}]
					_add_tree_variation(data.skill, line)
			#mod: {skill, rank, op = 'gte'|'eq', reqs = [more checks], set/add/append}
			for mod in node.fx.get('mods', []):
				var line = mod.duplicate(true)
				for key in ['skill', 'rank', 'op']:
					line.erase(key)
				line.reqs = [{code = 'tree_rank', node = node_id, operant = mod.get('op', 'gte'), value = mod.rank}] + mod.get('reqs', [])
				mods.push_back([mod.skill, line])
	#other nodes' changes go after every skill's own ranks, so a rank's 'set' cannot undo them
	for rec in mods:
		_add_tree_variation(rec[0], rec[1])
	tree_node_of_skill.clear()
	for tree_id in skill_trees:
		for node_id in skill_trees[tree_id].nodes:
			var fx = skill_trees[tree_id].nodes[node_id].fx
			for key in ['skill', 'explore']:
				if fx.has(key):
					tree_node_of_skill[fx[key]] = node_id


#a skill's description ends with the line of the rank its tree node has; the description itself says only
#what does not change with the rank
func tree_rank_line(code, caster):
	if caster == null or !tree_node_of_skill.has(code) or !caster.has_method('get_tree_rank'):
		return ''
	var node_id = tree_node_of_skill[code]
	var node = get_tree_node(node_id)
	var rank = caster.get_tree_rank(node_id, true)
	if node == null or node.ranks < 2 or rank <= 0:
		return ''
	var line = tr('STREE_%s_R%d' % [node_id.to_upper(), rank])
	return "\n{color=yellow|%s}: %s" % [globals._report_text("SKILLTREE_RANK", [rank, node.ranks]), line]


func _add_tree_variation(skill, line):
	if !Skilllist.has(skill):
		print("skill tree: no skill %s" % skill)
		return
	if !Skilllist[skill].has('variations'):
		Skilllist[skill].variations = []
	Skilllist[skill].variations.push_back(line)


func get_tree_node(node_id):
	if !skill_tree_of_node.has(node_id):
		return null
	return skill_trees[skill_tree_of_node[node_id]].nodes[node_id]


#true when nothing get_template does can give the skill this tag - lets a tag filter skip the
#~0.6 ms template build; template_reqs and caster reqs are ignored, so it errs towards false
func tag_ruled_out(id, tag):
	var data = Skilllist[id]
	if data.tags.has(tag) or data.get('ability_type') == tag or data.get('damage_type') == tag:
		return false
	for line in data.get('variations', []) + global_variations:
		if line.has('replace') or line.get('add', {}).has('tags'):
			return false
		var changes = line.get('set', {})
		if changes.has('tags') or changes.get('ability_type') == tag or changes.get('damage_type') == tag:
			return false
		if line.get('append', {}).get('tags') == tag:
			return false
	return true


func get_template(id, caster):
	var tres = Skilllist[id].duplicate(true)
	#process global variations
	for line in global_variations:
		var check = true
		#check template reqs, simple syntax
		for rec in line.template_reqs:
			var attr = null
			if tres.has(rec.attribute):
				attr = tres[rec.attribute]
			check = check and input_handler.operate(rec.operant, attr, rec.value)
		#apply value
		if check:
			if !tres.has('variations'):
				tres.variations = []
			tres.variations.push_back(line)
	#process variations
	if tres.has('variations'):
		for line in tres.variations:
			if caster.checkreqs(line.reqs):
				if line.has('replace'): #total replacement
					tres = get_template(line.replace, caster)
					break
				if line.has('add'):
					for arg in line.add:
						tres[arg] = tres[arg] + line.add[arg]
				if line.has('append'):
					for arg in line.append:
						tres[arg].push_back(line.append[arg])
				if line.has('remove'):
					for arg in line.remove:
						tres[arg].remove(line.remove[arg])
				if line.has('set'):
					for arg in line.set:
						tres[arg] = line.set[arg]
	if tres.code == id:
		refresh_eff_descript(tres, Skilllist[id])
	if tres.tags.has('refine_targetreqs'):
		for rec in tres.targetreqs:
			for key in rec:
				if rec[key] is Array:
					rec[key] = input_handler.calculate_number_from_string_array(rec[key], caster, null)
	if tres.tags.has('refine_chance'):
		if tres.chance is Dictionary:
			for rec in tres.chance.condition:
				for key in rec:
					if rec[key] is Array:
						rec[key] = input_handler.calculate_number_from_string_array(rec[key], caster, null)
	#process type_change
	if !(tres.has('new_syntax') and tres.new_syntax == true):
		var ss = ResourceScripts.scriptdict.class_sskill_legacy.new()
		ss.createfromskill(tres)
		tres = ss.convert_to_new_template()
	#process charges
	if tres.has('charges') and !(tres.charges is int and tres.charges == 0):
		tres.charges = get_charges(tres, caster)
	#load icon
	if tres.icon is String:
		tres.icon = input_handler.loadimage(tres.icon, 'icons') #not get_icon or load for the sake of user: pathes
	tres.descript = tr(tres.descript) + tree_rank_line(id, caster)
	if tres.has("eff_descript"):
		#the status ids, in the same order, for readers that match them to the effects (skill tooltip)
		tres.eff_descript_ids = tres.eff_descript.duplicate()
		var tr_eff_descript = []
		for eff_desc in tres.eff_descript:
			tr_eff_descript.append(Effectdata.ready_status_desc(eff_desc))
		tres.eff_descript = tr_eff_descript
	
	if tres.cost.has('mp'):
		tres.cost.mp = caster.get_manacost_for_skill(tres)
	if tres.has('reqs') and !caster.checkreqs(tres.reqs):
		tres.reqs_text = caster.decipher_reqs(tres.reqs, true)
		tres.descript += '\n\n' + tres.reqs_text
	if tres.has('combatcooldown') and tres.combatcooldown > 1 and caster.has_status('short_cooldowns'):
		tres.combatcooldown -= 1
	return tres


#eff_descript is filled at load from the base skill's effects; a variation that swaps the effects (a tree rank)
#needs the list of what it applies now. Entries written by hand in the skill data are kept.
func refresh_eff_descript(tres, base):
	if !tres.has('effects') or tres.effects.hash() == base.get('effects', []).hash():
		return
	var base_auto = []
	for eff in base.get('effects', []):
		base_auto.append_array(modding_core.get_eff_desc_list(eff))
	var list = []
	for desc in base.get('eff_descript', []):
		if base_auto.has(desc):
			base_auto.erase(desc)
		elif !list.has(desc):
			list.append(desc)
	for eff in tres.effects:
		for desc in modding_core.get_eff_desc_list(eff):
			if !list.has(desc):
				list.append(desc)
	if list.empty():
		tres.erase('eff_descript')
	else:
		tres.eff_descript = list


func get_template_combat(id, caster):
	var tres = Skilllist[id].duplicate(true)
	#process global variations
	for line in global_variations:
		var check = true
		#check template reqs, simple syntax
		for rec in line.template_reqs:
			var attr = null
			if tres.has(rec.attribute):
				attr = tres[rec.attribute]
			check = check and input_handler.operate(rec.operant, attr, rec.value)
		#apply value
		if check:
			if !tres.has('variations'):
				tres.variations = []
			tres.variations.push_back(line)
	#process variations
	if tres.has('variations'):
		for line in tres.variations:
			if caster.checkreqs(line.reqs):
				if line.has('replace'): #total replacement
					tres = get_template_combat(line.replace, caster)
					break
				if line.has('add'):
					for arg in line.add:
						tres[arg] = tres[arg] + line.add[arg]
				if line.has('append'):
					for arg in line.append:
						tres[arg].push_back(line.append[arg])
				if line.has('remove'):
					for arg in line.remove:
						tres[arg].remove(line.remove[arg])
				if line.has('set'):
					for arg in line.set:
						tres[arg] = line.set[arg]
	#process type_change
	if !(tres.has('new_syntax') and tres.new_syntax == true): 
		var ss = ResourceScripts.scriptdict.class_sskill_legacy.new()
		ss.createfromskill(tres)
		tres = ss.convert_to_new_template_combat()
	#process charges
	if tres.has('charges') and tres.charges != 0:
		tres.charges = get_charges(tres, caster)
	#load icon
	if tres.icon is String:
		tres.icon = input_handler.loadimage(tres.icon, 'icons') #not get_icon or load for the sake of user: pathes
	tres.descript = tr(tres.descript) + tree_rank_line(id, caster)
	if tres.cost.has('mp'):
		tres.cost.mp = caster.get_manacost_for_skill(tres)
	if tres.has('reqs') and !caster.checkreqs(tres.reqs):
		tres.descript += '\n\n' + caster.decipher_reqs(tres.reqs, true)
	if tres.has('combatcooldown') and tres.combatcooldown > 1 and caster.has_status('short_cooldowns'):
		tres.combatcooldown -= 1
	return tres


func get_charges(skill, caster):#template, object
	var res = 0
	if skill.has('charges'): 
		if typeof(skill.charges) == TYPE_ARRAY:
			res = round(caster.calculate_number_from_string_array(skill.charges))
		elif typeof(skill.charges) == TYPE_INT:
			res = skill.charges
		else:
			print('error in skill template %s' % [skill.code])
	return res


func _ready():
	var key
	for s in training_actions:
		var tmp = training_actions[s]
		if tmp.name == '':
			key = 'ACTION' + s.to_upper()
			tmp.name = key
			if !input_handler.if_has_translation(key):
				print(key)
		if tmp.descript == '':
			key = 'ACTION' + s.to_upper() + 'DESCRIPT'
			tmp.descript = key
			if !input_handler.if_has_translation(key):
				print(key)
		if tmp.has('descript_mastery') and tmp.descript_mastery == '':
			key = 'ACTION' + s.to_upper() + 'DESCRIPTMASTERY'
			tmp.descript_mastery = key
			if !input_handler.if_has_translation(key):
				print(key)
		if tmp.scene_text == '':
			key = 'ACTION' + s.to_upper() + 'SCENETEXT'
			tmp.scene_text = key
			if !input_handler.if_has_translation(key):
				print(key)
	for s in training_categories:
		var tmp = training_categories[s]
		if tmp.name == '':
			key = 'ACTIONTYPE' + s.to_upper()
			tmp.name = key
			if !input_handler.if_has_translation(key):
				print(key)

