extends Reference
#Skills and effects behind the skill tree nodes (assets/data/skill_tree_effects.gd says which node uses what).
#Effects named stree_* are hung on the learner by the node's rank trait; e_* / stree_s_* are statuses.

const TREE_ICONS = "res://assets/images/iconsskilltrees/"

var skills = {
	#Warfare - Rupture: stronger the longer the target keeps bleeding (rank 2 values; rank 1 in the effects file)
	rupture = {
		code = 'rupture',
		descript = '',
		icon = TREE_ICONS + "exsanguinate.res",
		type = 'combat',
		ability_type = 'skill',
		tags = ['damage', 'ads'],
		reqs = [],
		targetreqs = [],
		effects = ['stree_rupture_2_1', 'stree_rupture_2_2', 'stree_rupture_2_3'],
		cost = {mp = 6},
		charges = 0,
		combatcooldown = 3,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'single',
		target_range = 'weapon',
		damage_type = 'weapon',
		sfx = [
			{code = 'draw_blood', target = 'target', period = 'predamage', sync_to_hit = true, hit_motion = 'squash'},
			{code = 'cast_weapon', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'melee_attack', hit = null},
		value = 1.0,
	},
	#Protection - Bulwark: single-target hits on back-line allies go to the caster for a few turns
	bulwark = {
		code = 'bulwark',
		descript = '',
		icon = "res://assets/images/iconsclasses/shieldbearer.png",
		type = 'combat',
		ability_type = 'skill',
		tags = ['support', 'buff', 'noevade', 'noreduce'],
		reqs = [],
		targetreqs = [{code = 'is_in_ranged_zone', check = true}],
		effects = ['stree_bulwark_3'],
		cost = {mp = 6},
		charges = 0,
		combatcooldown = 4,
		cooldown = 0,
		catalysts = {},
		target = 'ally',
		target_number = 'all_allowed',
		target_range = 'not_caster',
		damage_type = 'weapon',
		sfx = [{code = 'leader_mark', target = 'target', period = 'predamage'}, {code = 'taunt', target = 'caster', period = 'predamage'}],
		sounddata = {initiate = null, strike = null, hit = null},
		value = [['0']],
		damagestat = 'no_stat'
	},
	#Stealth - Death Trap: marks the whole enemy side; the first marked enemy to use a skill is hit and poisoned
	death_trap = {
		code = 'death_trap',
		descript = '',
		icon = TREE_ICONS + "death_trap.res",
		type = 'combat',
		ability_type = 'skill',
		tags = ['debuff', 'trap', 'stealth_casting', 'aoe'],
		reqs = [],
		targetreqs = [],
		effects = [Effectdata.rebuild_template({effect = 'stree_s_deathtrap_2', push_value = true})],
		cost = {mp = 15},
		charges = 0,
		combatcooldown = 99,
		cooldown = 0,
		catalysts = {trap = 2},
		target = 'enemy',
		target_number = 'all',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [
			{code = 'trap_cast', target = 'target', period = 'predamage'},
			{code = 'hide', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = 'slap'},
		value = [['caster.atk', '*0.9']],
		damagestat = 'no_stat'
	},
	#Marksmanship - Piercing Shot's shrapnel after Aimed Shot, cast by the archer at the enemy back line
	stree_shrapnel = {
		code = 'stree_shrapnel',
		descript = '',
		icon = TREE_ICONS + "bodkin.res",
		type = 'combat',
		ability_type = 'skill',
		tags = ['damage', 'aoe'],
		reqs = [],
		targetreqs = [{code = 'is_in_ranged_zone', check = true}],
		effects = [],
		cost = {},
		charges = 0,
		combatcooldown = 0,
		cooldown = 0,
		catalysts = {},
		target = 'enemy',
		target_number = 'all_allowed',
		target_range = 'any',
		damage_type = 'weapon',
		sfx = [{code = 'projectile_arrow', target = 'target', period = 'predamage', duration = 0.4, queue_duration = 0.4, speed = 2.0, size = 1.0}],
		sounddata = {initiate = null, strike = 'bow', hit = null},
		value = 0.36,
		variations = [
			{
				reqs = [{code = 'has_status', status = 'sniper_hide', check = true}],
				append = {tags = 'stealth_casting'},
			}
		]
	},
	#Leadership - Regroup: mana for the other fighters, once a fight
	regroup = {
		code = 'regroup',
		descript = '',
		icon = "res://assets/images/iconsskills/mastery_regroup.png",
		type = 'combat',
		ability_type = 'skill',
		tags = ['support', 'noevade', 'noreduce', 'no_caster_bonuses'],
		reqs = [],
		targetreqs = [],
		effects = [],
		cost = {mp = 25},
		charges = 0,
		combatcooldown = 99,
		cooldown = 0,
		catalysts = {},
		target = 'ally',
		target_number = 'all_allowed',
		target_range = 'not_caster',
		damage_type = 'normal',
		sfx = [{code = 'inspire', target = 'target', period = 'predamage'}],
		sounddata = {initiate = null, strike = 'skill_scene', hit = null},
		value = [['target.mpmax', '*0.5']],
		damagestat = ['+restore_mana'],
	},

	#----- magic trees: values here are the top rank, lower ranks are in skill_tree_effects.gd -----
	#Fire - Flash Fire: a close-range burst that also blinds a burning target
	flash_fire = _spell('flash_fire', "res://assets/images/iconsskills/firebolt.png", 'fire', {
		tags = ['damage', 'ads', 'fire'],
		effects = [Effectdata.rebuild_template({effect = 'blind', duration = 1, target_reqs = [{code = 'has_status', status = 'burn', check = true}]})],
		cost = {mp = 4},
		combatcooldown = 2,
		target_number = 'line',
		target_range = 'melee',
		sfx = [{code = 'flame', target = 'target', period = 'predamage'}, {code = 'cast_fire', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = 'firebolt', strike = null, hit = 'firehit', hittype = 'static'},
		value = 1.0,
	}),
	#Fire - Twin Flames: the second flame of a Fire Arrow, at another enemy (CombatV2Animated 'random_other')
	stree_twin_flame = _spell('stree_twin_flame', "res://assets/images/iconsskills/mastery_twin_flames.png", 'fire', {
		tags = ['damage', 'fire', 'random_other'],
		target_number = 'x_random',
		number_rnd_targets = 1,
		sfx = [
			{code = 'projectile_fireball', target = 'target', period = 'predamage', duration = 0.65, arc = 35.0},
			{code = 'cast_fire', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = 'firebolt', strike = null, hit = 'firehit', hittype = 'static'},
		value = 0.5,
	}),
	#Fire - Cauterize: a burning heal that closes wounds
	cauterize = _spell('cauterize', "res://assets/images/iconsskills/lesserheal.png", 'fire', {
		tags = ['heal', 'noreduce', 'noevade', 'support', 'fire'],
		effects = [
			Effectdata.rebuild_template({effect = Effectdata.rebuild_remove_effect('bleed')}),
			Effectdata.rebuild_template({effect = Effectdata.rebuild_remove_effect('poison')}),
		],
		cost = {mp = 5},
		combatcooldown = 3,
		target = 'ally',
		sfx = [{code = 'flame', target = 'target', period = 'predamage'}, {code = 'cast_fire', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'skill_scene', hit = null},
		value = [['caster.matk', '*0.7']],
		damagestat = ['-damage_hp'],
	}),
	#Water - Ice Lance: shatters a frozen target (freeze already breaks on any hit)
	ice_lance = _spell('ice_lance', "res://assets/images/iconsskills/holylance.png", 'water', {
		tags = ['damage', 'ads', 'water', 'kill_animation_ice'],
		effects = [Effectdata.rebuild_skillvalue_template({target_status = 'freeze', value = 1.5})],
		cost = {mp = 9},
		combatcooldown = 1,
		sfx = [{code = 'frost_prison', target = 'target', period = 'predamage'}, {code = 'charge_frost', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {hit = 'slap', hittype = 'static'},
		value = 1.4,
	}),
	#Water - Riptide: a wave over the enemy front line that leaves it wet
	riptide = _spell('riptide', "res://assets/images/iconsskills/mastery_riptide.png", 'water', {
		tags = ['damage', 'debuf', 'water', 'aoe'],
		effects = [Effectdata.rebuild_template({effect = 'wet'})],
		cost = {mp = 10},
		combatcooldown = 2,
		target_number = 'line',
		target_range = 'melee',
		sfx = [{code = 'water_attack', target = 'target', period = 'predamage'}, {code = 'charge_frost', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'slap', hit = null},
		value = 0.85,
	}),
	#Earth - Sand Blast: a blinding gust of sand
	sand_blast = _spell('sand_blast', "res://assets/images/iconstraits/stone_skin.png", 'earth', {
		tags = ['damage', 'ads', 'earth'],
		effects = [Effectdata.rebuild_template({effect = 'blind', duration = 4})],
		cost = {mp = 7},
		combatcooldown = 2,
		sfx = [{code = 'earth_spike', target = 'target', period = 'predamage'}, {code = 'cast_earth', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = 'avalanche', strike = null, hit = null, hittype = 'dynamic'},
		value = 0.75,
	}),
	#Earth - Mountain Heart: cast by the learner on itself when a fight starts (rank = share of MATK);
	#'passive' keeps it from counting as a cast (Guiding Winds)
	stree_mountain_heart = _spell('stree_mountain_heart', TREE_ICONS + "mountain_heart.res", 'earth', {
		tags = ['buff', 'noevade', 'noreduce', 'no_log', 'passive'],
		effects = [Effectdata.rebuild_template({effect = 'stree_s_mountain_heart', push_value = true})],
		target = 'self',
		value = [['caster.matk', '*0.35']],
		damagestat = ['no_stat'],
	}),
	#Earth - Earthquake by rank: eq_setup is switched to one of these (stree_quake_<earthquake rank>_<tremor rank>)
	stree_quake_1_0 = _quake(0.3, false, 0),
	stree_quake_1_1 = _quake(0.3, false, 1),
	stree_quake_1_2 = _quake(0.3, false, 2),
	stree_quake_2_0 = _quake(0.4, true, 0),
	stree_quake_2_1 = _quake(0.4, true, 1),
	stree_quake_2_2 = _quake(0.4, true, 2),
	#Air - Air Dash: instant, frees the caster from traps and nets
	air_dash = _spell('air_dash', TREE_ICONS + "slipstream.res", 'air', {
		tags = ['support', 'buff', 'instant', 'air', 'noevade', 'noreduce'],
		effects = [
			Effectdata.rebuild_template({effect = Effectdata.rebuild_remove_effect('trap')}),
			Effectdata.rebuild_template({effect = Effectdata.rebuild_remove_effect('ensnared')}),
		],
		cost = {mp = 5},
		combatcooldown = 3,
		target = 'self',
		sfx = [{code = 'haste', target = 'target', period = 'predamage'}, {code = 'cast_air', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'skill_scene', hit = null},
		value = [['0']],
		damagestat = ['no_stat'],
	}),
	#Air - Thunderclap: thunder over a line; shocked targets are silenced
	thunderclap = _spell('thunderclap', "res://assets/images/iconsskills/icon_lightning_orb.png", 'air', {
		tags = ['damage', 'ads', 'air', 'aoe'],
		effects = [Effectdata.rebuild_template({effect = 'silence', duration = 1, target_reqs = [{code = 'has_status', status = 'shock', check = true}]})],
		cost = {mp = 7},
		combatcooldown = 3,
		target_number = 'line',
		sfx = [
			{code = 'tempest', target = 'target_group', period = 'windup', duration = 0.85, queue_duration = 1.0},
			{code = 'cast_air', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'explosion', hit = 'combat_electric_charge_strike', hittype = 'static'},
		value = 0.75,
	}),
	#Light - Smite: a quick light bolt, harder on the undead and demons
	smite = _spell('smite', "res://assets/images/iconsskills/mastery_smite.png", 'light', {
		tags = ['damage', 'ads', 'light'],
		effects = [
			Effectdata.rebuild_skillvalue_template({target_race = 'undead', value = 1.5}),
			Effectdata.rebuild_skillvalue_template({target_race = 'demon', value = 1.5}),
		],
		cost = {mp = 4},
		combatcooldown = 1,
		sfx = [{code = 'pacify', target = 'target', period = 'predamage'}, {code = 'cast_light', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = 1.2,
	}),
	#Light - Prayer of Light: heals the whole party; the top rank also stops bleeding
	prayer_of_light = _spell('prayer_of_light', TREE_ICONS + "prayer.res", 'light', {
		tags = ['heal', 'noreduce', 'noevade', 'support'],
		effects = [Effectdata.rebuild_template({effect = Effectdata.rebuild_remove_effect('bleed')})],
		cost = {mp = 12},
		combatcooldown = 3,
		target = 'ally',
		target_number = 'all',
		sfx = [{code = 'heal', target = 'target', period = 'predamage'}, {code = 'cast_light', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'skill_scene', hit = null},
		value = [0.6],
		damagestat = ['-damage_hp'],
	}),
	#Dark - Drain Life: dark damage that heals the caster for half of it
	drain_life = _spell('drain_life', "res://assets/images/iconsskills/LifeDrain.png", 'dark', {
		tags = ['damage', 'ads', 'dark'],
		cost = {mp = 5},
		combatcooldown = 2,
		is_drain = 0.5,
		sfx = [{code = 'devour_magic', target = 'target', period = 'predamage'}, {code = 'cast_dark', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'spell_dark', hit = null},
		value = 0.7,
	}),
	#Dark - Cull the Weak: the extra bolt at a stunned, blinded, prone or cursed target (rank = share of MATK)
	stree_cull_bolt = _spell('stree_cull_bolt', "res://assets/images/iconsskills/icon_dark.png", 'dark', {
		tags = ['damage', 'dark'],
		sfx = [{code = 'projectile_fireball', target = 'target', period = 'predamage', duration = 0.4, arc = 20.0, color = '350782'}],
		sounddata = {initiate = null, strike = 'spell_dark', hit = null, hittype = 'static'},
		value = 0.35,
	}),
	#Mind - Confusion: the target attacks at random for a while
	confusion = _spell('confusion', "res://assets/images/iconsskills/distract.png", 'mind', {
		tags = ['debuff', 'ads', 'mind'],
		effects = [Effectdata.rebuild_template({effect = 'stree_s_confuse', duration = 2})],
		cost = {mp = 5},
		combatcooldown = 3,
		sfx = [{code = 'devour_spirit', target = 'target', period = 'predamage'}, {code = 'cast_mind', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'blade', hit = null},
		value = [['0']],
		damagestat = ['no_stat'],
	}),
	#Mind - Sleep rank 3: the second sleeper, another random enemy
	stree_sleep_echo = _spell('stree_sleep_echo', "res://assets/images/iconsskills/Sedate.png", 'mind', {
		tags = ['debuff', 'mind', 'random_other'],
		effects = [Effectdata.rebuild_template({effect = 'sleep', duration = 3})],
		target_number = 'x_random',
		number_rnd_targets = 1,
		sfx = [{code = 'devour_spirit', target = 'target', period = 'predamage'}],
		value = [['0']],
		damagestat = ['no_stat'],
	}),
	#Mind - Mind Ward: an ally's mind shielded; the top rank also clears fear, sleep and confusion
	mind_ward = _spell('mind_ward', "res://assets/images/iconsskills/mastery_mind_ward.png", 'mind', {
		tags = ['support', 'buff'],
		effects = [
			Effectdata.rebuild_template({effect = Effectdata.rebuild_remove_effect('fear')}),
			Effectdata.rebuild_template({effect = Effectdata.rebuild_remove_effect('sleep')}),
			Effectdata.rebuild_template({effect = Effectdata.rebuild_remove_effect('confuse')}),
			Effectdata.rebuild_template({effect = 'stree_t_mindward_50', duration = 4}),
		],
		cost = {mp = 6},
		combatcooldown = 2,
		target = 'ally',
		sfx = [{code = 'heal', target = 'target', period = 'predamage'}, {code = 'cast_mind', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = null, strike = 'skill_scene', hit = null},
		value = [['0']],
		damagestat = ['no_stat'],
	}),
	#Mind - Psychobaric Explosion: Mind Shatter's wave over every enemy, a quarter of its power (rank 3 slows)
	stree_psy_wave_1 = _psy_wave(1, false),
	stree_psy_wave_2 = _psy_wave(2, true),
}

var effects = {
	#----- Warfare -----
	stree_s_shred_one = {
		type = 'temp_s',
		tags = ['affliction', 'shred'],
		target = 'target',
		stack = 'shred_one',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		resist_as = 'shred',
		statchanges = {armor_add_part = -0.25},
	},
	stree_opportunist = {
		type = 'trigger',
		trigger = [variables.TR_PREHIT],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'target', value = [{code = 'has_status', status = 'shred', check = true}]},
		],
		sub_effects = [{type = 'oneshot', target = 'skill', atomic = [{type = 'stat_add', stat = 'critchance', value = 10}]}],
	},
	stree_serrated = {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]},
			{type = 'skill', value = ['skill_code', 'eq', 'attack']},
		],
		args = {duration = {obj = 'self', func = 'dur', dur = 1}, chance = {obj = 'self', func = 'chance', chance = 0.3}},
		sub_effects = ['bleed'],
	},
	#Rupture: per turn of bleeding left, rank 1 +20% ATK, rank 2 +30%, up to 3 turns; the steps multiply to that sum
	stree_rupture_1_1 = _rupture_step(1, 1.2),
	stree_rupture_1_2 = _rupture_step(2, 1.4 / 1.2),
	stree_rupture_1_3 = _rupture_step(3, 1.6 / 1.4),
	stree_rupture_2_1 = _rupture_step(1, 1.3),
	stree_rupture_2_2 = _rupture_step(2, 1.6 / 1.3),
	stree_rupture_2_3 = _rupture_step(3, 1.9 / 1.6),
	#no icon of its own: it only lasts while the enemy bleeds, the bleeding icon stands for it
	stree_s_blood_loss_1 = _weakness('blood_loss', {damage_mod_all = -0.10}),
	stree_s_blood_loss_2 = _weakness('blood_loss', {damage_mod_all = -0.15}),
	stree_blood_loss_1 = Effectdata.rebuild_template({effect = 'stree_s_blood_loss_1', duration = 1, target_reqs = [{code = 'has_status', status = 'bleed', check = true}]}),
	stree_blood_loss_2 = Effectdata.rebuild_template({effect = 'stree_s_blood_loss_2', duration = 1, target_reqs = [{code = 'has_status', status = 'bleed', check = true}]}),
	stree_bloodlust = {
		type = 'trigger',
		trigger = [variables.TR_HIT],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]},
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'target', value = [{code = 'has_status', status = 'bleed', check = true}]},
		],
		sub_effects = [{type = 'oneshot', target = 'skill', atomic = [{type = 'stat_add', stat = 'is_drain', value = 0.1}]}],
	},
	#Relentless: a kill leaves a status whose next damaging hit is a sure crit; rank 3 re-arms it once
	stree_s_relentless = {
		type = 'temp_s',
		target = 'target',
		stack = 'relentless',
		tick_event = [],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		tags = ['buff', 'relentless'],
		buffs = [{icon = TREE_ICONS + "relentless.res", description = "TRAITEFFECTRELENTLESS"}],
		sub_effects = ['stree_relentless_crit'],
	},
	stree_relentless_crit = {
		type = 'trigger',
		trigger = [variables.TR_PREHIT],
		req_skill = true,
		conditions = [{type = 'skill', value = ['tags', 'has', 'damage']}],
		sub_effects = [
			{type = 'oneshot', target = 'skill', atomic = [{type = 'stat_set', stat = 'critchance', value = 100}]},
			{type = 'oneshot', target = 'self', execute = 'remove_parent'},
		],
	},
	stree_s_relentless_again = {
		type = 'temp_s',
		target = 'target',
		stack = 'relentless_again',
		tick_event = [],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		tags = ['relentless_again'],
		buffs = [],
		sub_effects = ['stree_relentless_rearm'],
	},
	stree_relentless_rearm = {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		req_skill = true,
		conditions = [{type = 'owner', value = [{code = 'has_status', status = 'relentless', check = false}]}],
		sub_effects = [
			{type = 'oneshot', target = 'owner', atomic = [{type = 'effect', value = 'stree_s_relentless'}]},
			{type = 'oneshot', target = 'self', execute = 'remove_parent'},
		],
	},
	stree_relentless_1 = _on_kill([{type = 'effect', value = 'stree_s_relentless'}]),
	stree_relentless_2 = _on_kill([{type = 'effect', value = 'stree_s_relentless'}, {type = 'reset_skill_cooldown', value = ['parent_args', 'skill']}]),
	stree_relentless_3 = _on_kill([{type = 'effect', value = 'stree_s_relentless'}, {type = 'effect', value = 'stree_s_relentless_again'}, {type = 'reset_skill_cooldown', value = ['parent_args', 'skill']}]),
	stree_executioner_1 = _low_hp_crit(10, 0.3),
	stree_executioner_2 = _low_hp_crit(15, 0.4),
	stree_executioner_3 = _low_hp_crit(20, 0.5),

	#----- Protection -----
	stree_s_stonewall_15 = _stonewall(15),
	stree_s_stonewall_20 = _stonewall(20),
	stree_s_second_wind_ready = _fight_marker('tree_second_wind_ready', 'tree_marker_second_wind'),
	stree_s_undying_ready = _fight_marker('tree_undying_ready', 'tree_marker_undying'),
	stree_second_wind = _at_fight_start([{type = 'effect', value = 'stree_s_second_wind_ready'}]),
	stree_undying = _at_fight_start([{type = 'effect', value = 'stree_s_undying_ready'}]),
	#Bulwark: the redirect is the Cover/Protect one (retargets.gd defend_retarget) without its area-damage cut
	stree_bulwark_2 = {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		req_skill = true,
		conditions = [],
		sub_effects = ['stree_g_bulwark_2', 'stree_s_bulwark_mark'],
		args = {duration = {obj = 'self', func = 'dur', dur = 2}},
	},
	stree_bulwark_3 = {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		req_skill = true,
		conditions = [],
		sub_effects = ['stree_g_bulwark_3', 'stree_s_bulwark_mark'],
		args = {duration = {obj = 'self', func = 'dur', dur = 3}},
	},
	stree_g_bulwark_2 = _bulwark_cover(2),
	stree_g_bulwark_3 = _bulwark_cover(3),
	stree_s_bulwark_mark = {
		type = 'temp_s',
		target = 'caster',
		stack = 'defender',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['defender'],
		buffs = ['b_defender'],
	},
	#marks a learner whose counters Sidestep has to give way to
	stree_counter_tag = {type = 'simple', tags = ['tree_counter'], statchanges = {}, buffs = []},

	#----- Stealth -----
	#Hide on the tree: only the single-spell miss stays; penetration went to Shadow Strike, area misses to Elusive
	stree_s_hide = {
		type = 'temp_s',
		target = 'target',
		tick_event = variables.TR_TURN_GET,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		stack = 'hide',
		tags = ['buff', 'hide'],
		buffs = ['b_hide'],
		sub_effects = [
			{
				type = 'trigger',
				conditions = [{type = 'skill', value = ['tags', 'hasno', 'stealth_casting']}],
				trigger = [variables.TR_CAST],
				req_skill = true,
				sub_effects = [{type = 'oneshot', target = 'self', execute = 'remove_parent'}],
			},
			{
				type = 'trigger',
				conditions = [
					{type = 'skill', value = ['tags', 'hasno', 'aoe']},
					{type = 'skill', value = ['tags', 'has', 'damage']},
					{type = 'skill', value = ['ability_type', 'eq', 'spell']},
				],
				trigger = [variables.TR_PREDEF],
				req_skill = true,
				sub_effects = [{type = 'oneshot', target = 'skill', atomic = [{type = 'stat_add', stat = 'chance', value = -50}]}],
			},
		],
	},
	stree_elusive_aoe = {
		type = 'trigger',
		trigger = [variables.TR_PREDEF],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['tags', 'has', 'aoe']},
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'owner', value = [{code = 'has_status', status = 'hide', check = true}]},
		],
		sub_effects = [{type = 'oneshot', target = 'skill', atomic = [{type = 'stat_add', stat = 'chance', value = -20}]}],
	},
	stree_s_trap_35 = {
		type = 'temp_s',
		target = 'target',
		tick_event = variables.TR_TURN_F,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH, variables.TR_SKILL_FINISH],
		duration = 3,
		stack = 'trap_debuff',
		tags = ['trap'],
		buffs = ['b_trap'],
		sub_effects = ['stree_trap_35'],
	},
	stree_trap_35 = {
		type = 'trigger',
		target = 'target',
		trigger = [variables.TR_CAST],
		req_skill = false,
		conditions = [{type = 'random', value = 0.35}],
		atomic = [],
		buffs = [],
		sub_effects = ['e_trap', {type = 'oneshot', target = 'owner', atomic = [{type = 'sfx', value = 'trap'}]}],
	},
	stree_trapper_trap = _refund_on_cast('trap', 0.5),
	stree_trapper_bolt = _refund_on_cast('bolt_trap', 0.5),
	#Sidestep: after a dodged melee hit, when no counterattack is going to answer it
	stree_sidestep = {
		type = 'trigger',
		trigger = [variables.TR_DEF_HIT],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_MISS]},
			{type = 'skill', value = ['can_target_counterattack_in_melee', 'eq', true]},
			{type = 'owner', value = [
				{code = 'stat', stat = 'counterattacks', operant = 'lt', value = 1.0},
				{orflag = true, code = 'has_status', status = 'tree_counter', check = false},
			]},
		],
		sub_effects = [{
			type = 'oneshot',
			target = 'owner',
			args = {caster = {obj = 'parent', func = 'arg', arg = 'caster'}},
			atomic = [{type = 'use_combat_skill', skill = 'stree_sidestep', target = ['parent_args', 'caster']}],
		}],
	},
	stree_vanish_1 = _on_kill([{type = 'effect', value = 'stree_s_hide', override = {duration = 2}}], 0.5),
	stree_vanish_2 = _on_kill([{type = 'effect', value = 'stree_s_hide', override = {duration = 2}}]),
	stree_s_crippling_1 = _weakness('crippling', {speed = -10}),
	stree_s_crippling_2 = _weakness('crippling', {speed = -15, resist_heal = 15}),
	stree_s_crippling_3 = _weakness('crippling', {speed = -20, resist_heal = 30}),
	stree_crippling_1 = Effectdata.rebuild_template({effect = 'stree_s_crippling_1', duration = 1, target_reqs = [{code = 'has_status', status = 'poison', check = true}]}),
	stree_crippling_2 = Effectdata.rebuild_template({effect = 'stree_s_crippling_2', duration = 1, target_reqs = [{code = 'has_status', status = 'poison', check = true}]}),
	stree_crippling_3 = Effectdata.rebuild_template({effect = 'stree_s_crippling_3', duration = 1, target_reqs = [{code = 'has_status', status = 'poison', check = true}]}),
	stree_s_deathtrap_1 = _deathtrap_mark(1),
	stree_s_deathtrap_2 = _deathtrap_mark(2),
	stree_deathtrap_1 = _deathtrap_spring(3, false),
	stree_deathtrap_2 = _deathtrap_spring(4, true),

	#----- Marksmanship -----
	stree_poisonarrows_45 = _arrow_aura('poison', 0.45, 3),
	stree_poisonarrows_55 = _arrow_aura('poison', 0.55, 3),
	stree_poisonarrows_trigger_45 = _arrow_hit('poison', 0.45, 3),
	stree_poisonarrows_trigger_55 = _arrow_hit('poison', 0.55, 3),
	stree_firearrows_15 = _arrow_aura('fire', 0.15, 2),
	stree_firearrows_30 = _arrow_aura('fire', 0.30, 2),
	stree_firearrows_trigger_15 = _arrow_hit('fire', 0.15, 2),
	stree_firearrows_trigger_30 = _arrow_hit('fire', 0.30, 2),
	#Elemental Quiver: one more roll of the aura's status, plus shatter on fire (poison's shred is poisonarrows_trigger_2)
	stree_quiver_poison = _quiver_roll('poisonarrows', 'poison', 0.5, 3),
	stree_quiver_burn = _quiver_roll('firearrows', 'burn', 0.25, 2),
	stree_quiver_shatter = _quiver_roll('firearrows', 'shatter', 0.25, 2),
	stree_piercing = {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]},
			{type = 'skill', value = ['skill_code', 'eq', 'aimed_shot']},
		],
		sub_effects = [{
			type = 'oneshot',
			target = 'owner',
			args = {target = {obj = 'parent', func = 'arg', arg = 'target'}},
			atomic = [{type = 'use_combat_skill', skill = 'stree_shrapnel', target = ['parent_args', 'target']}],
		}],
	},
	stree_s_keep_distance_1 = _evasion_buff(25, "TRAITEFFECTKEEPDISTANCE1"),
	stree_s_keep_distance_2 = _evasion_buff(50, "TRAITEFFECTKEEPDISTANCE2"),
	stree_keep_distance_1 = _when_hit_physical('stree_s_keep_distance_1', 3),
	stree_keep_distance_2 = _when_hit_physical('stree_s_keep_distance_2', 3),
	stree_concussive_1 = _aimed_shot_status('stun', 1, 0.25),
	stree_concussive_2 = _aimed_shot_status('stun', 1, 0.5),
	stree_headhunter_floor = {
		type = 'trigger',
		trigger = [variables.TR_PREHIT],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'skill', value = ['ability_type', 'eq', 'skill']},
		],
		sub_effects = [{type = 'oneshot', target = 'skill', atomic = [{type = 'stat_set', stat = 'min_hit', value = 80}]}],
	},
	stree_headhunter_fear = _aimed_shot_status('fear', 3, 1.0),
	#Sixth Sense: a spell at the learner misses once in 4 turns while evasion beats armor
	stree_s_sixth_sense_cd = {
		type = 'temp_s',
		target = 'target',
		stack = 'sixth_sense_cd',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['tree_sixth_sense_cd'],
		buffs = [{icon = "res://assets/images/iconstraits/owl_eye.png", description = "TRAITEFFECTSIXTHSENSECD"}],
	},
	stree_sixth_sense = {
		type = 'trigger',
		trigger = [variables.TR_DEF],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['ability_type', 'eq', 'spell']},
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'owner', value = [
				{code = 'has_status', status = 'tree_sixth_sense_cd', check = false},
				{code = 'stat_compare', stat = 'evasion', operant = 'gt', other = 'armor'},
			]},
		],
		sub_effects = [
			{type = 'oneshot', target = 'skill', atomic = [{type = 'stat_set', stat = 'hit_res', value = variables.RES_MISS}]},
			{type = 'oneshot', target = 'owner', atomic = [{type = 'effect', value = 'stree_s_sixth_sense_cd', override = {duration = 4}}]},
		],
	},

	#----- Leadership -----
	stree_triage_1_1 = _triage(1, 0.10),
	stree_triage_1_2 = _triage(2, 0.15),
	stree_triage_1_3 = _triage(3, 0.175),
	stree_triage_2_1 = _triage(1, 0.20),
	stree_triage_2_2 = _triage(2, 0.30),
	stree_triage_2_3 = _triage(3, 0.35),
	stree_s_field_medic_1 = _field_medic(0.05),
	stree_s_field_medic_2 = _field_medic(0.08),
	stree_field_medic_1 = _after_skill('first_aid', 'stree_s_field_medic_1', 2),
	stree_field_medic_2 = _after_skill('first_aid', 'stree_s_field_medic_2', 3),
	stree_s_hmark_10 = {
		type = 'temp_s',
		target = 'target',
		stack = 'huntersmark',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['debuff'],
		sub_effects = ['stree_hmark_10'],
		buffs = [{icon = "res://assets/images/iconsskills/Command.png", description = "TRAITEFFECTSTREE_HMARK10"}],
	},
	stree_hmark_10 = Effectdata.rebuild_defvalue_template({tag = 'damage', value = 1.10}),
	stree_quartermaster_1 = _refund_on_cast('first_aid', 0.33),
	stree_quartermaster_2 = _refund_on_cast('first_aid', 0.66),
	#Focus Fire: allies aim better at the marked target; rank 2's mark moves on when the target dies.
	#No icon: it rides on Leader's Mark
	e_s_focus_fire_1 = _focus_mark(false),
	e_s_focus_fire_2 = _focus_mark(true),
	stree_focus_fire_1 = _after_skill('leadersmark', 'e_s_focus_fire_1', 3),
	stree_focus_fire_2 = _after_skill('leadersmark', 'e_s_focus_fire_2', 3),
	stree_focus_aim = {
		type = 'trigger',
		trigger = [variables.TR_PREDEF],
		req_skill = true,
		conditions = [{type = 'skill', value = ['tags', 'has', 'damage']}],
		sub_effects = [{type = 'oneshot', target = 'skill', atomic = [{type = 'stat_add', stat = 'chance', value = 15}]}],
	},
	stree_focus_jump = {
		type = 'trigger',
		trigger = [variables.TR_DEATH],
		req_skill = false,
		conditions = [],
		sub_effects = [{type = 'oneshot', target = 'owner', atomic = [{type = 'tree_mark_jump'}]}],
	},
	stree_tactics_1 = _at_fight_start([{type = 'heal', value = 10}, {type = 'mana', value = 5}]),
	stree_tactics_2 = _at_fight_start([{type = 'heal', value = 20}, {type = 'mana', value = 10}]),
	stree_t_inspire_10 = _inspire(0.10),
	stree_t_inspire_15 = _inspire(0.15),

	#----- Fire -----
	#Blood Boil by rank (b1 = rank 1, _fire = Shared Blaze 2's fire damage); rank 2 without fire is e_t_bloodboil
	stree_t_bloodboil_1 = _bloodboil_status(0.15, 3, false),
	stree_t_bloodboil_1_fire = _bloodboil_status(0.15, 3, true),
	stree_t_bloodboil_2_fire = _bloodboil_status(0.25, 4, true),
	stree_bb_1 = _bloodboil_cast('stree_t_bloodboil_1'),
	stree_bb_1_fire = _bloodboil_cast('stree_t_bloodboil_1_fire'),
	stree_bb_2_fire = _bloodboil_cast('stree_t_bloodboil_2_fire'),
	#Ember Blade: the Blood Boil target's hits may set enemies on fire; no icon, it lasts as long as Blood Boil
	stree_s_ember_20_3 = _rider('tree_ember', 3, [variables.TR_TURN_F], ['stree_ember_hit_20']),
	stree_s_ember_20_4 = _rider('tree_ember', 4, [variables.TR_TURN_F], ['stree_ember_hit_20']),
	stree_s_ember_35_3 = _rider('tree_ember', 3, [variables.TR_TURN_F], ['stree_ember_hit_35']),
	stree_s_ember_35_4 = _rider('tree_ember', 4, [variables.TR_TURN_F], ['stree_ember_hit_35']),
	stree_ember_hit_20 = _on_own_hit('burn', 2, 0.20),
	stree_ember_hit_35 = _on_own_hit('burn', 2, 0.35),
	stree_t_fireshield_30 = _shield_status('fireshield', {resist_water = 30}, "res://assets/images/traits/speeddebuf.png", "TRAITEFFECTSTREE_FIRESHIELD30"),
	#Fire Shield rank 3: a melee attacker of the shielded catches fire
	stree_s_fireshield_ignite = _rider('tree_fireshield_ignite', 'arg', [variables.TR_TURN_F], ['stree_fireshield_ignite_hit']),
	stree_fireshield_ignite_hit = _when_hit_melee([{status = 'burn', overload_target = 'caster'}], {duration = {obj = 'self', func = 'dur', dur = 2}, chance = {obj = 'self', func = 'chance', chance = 0.25}}),
	#Stoke the Flames: fire damage on a burning target adds turns to its burn, up to a cap (burn's turns add up)
	stree_stoke_1_1 = _stoke(1, 3, 1),
	stree_stoke_2_2 = _stoke(1, 3, 2),
	stree_stoke_2_1 = _stoke(4, 4, 1),
	stree_twin_flames_25 = _twin_flames(0.25),
	stree_twin_flames_50 = _twin_flames(0.5),

	#----- Water -----
	stree_t_watershield_30 = _shield_status('watershield', {resist_fire = 30}, "res://assets/images/traits/speeddebuf.png", "TRAITEFFECTSTREE_WATERSHIELD30"),
	#Glacial Shield: the Water Shield target wets (rank 2: may freeze) a melee attacker; freeze goes first, wet
	#would make it certain. The attacker is hit in its own turn, so 2 is freeze through its next turn
	stree_s_glacial_1 = _rider('tree_glacial', 'arg', [variables.TR_TURN_F], ['stree_glacial_wet']),
	stree_s_glacial_2 = _rider('tree_glacial', 'arg', [variables.TR_TURN_F], ['stree_glacial_freeze', 'stree_glacial_wet']),
	stree_glacial_wet = _when_hit_melee([{status = 'wet', overload_target = 'caster'}], {}),
	stree_glacial_freeze = _when_hit_melee([{status = 'freeze', overload_target = 'caster'}], {duration = {obj = 'self', func = 'dur', dur = 2}, chance = {obj = 'self', func = 'chance', chance = 0.2}}),
	stree_t_clarity_1 = {
		type = 'temp_s',
		target = 'target',
		stack = 'clarity',
		tick_event = variables.TR_TURN_F,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 3,
		tags = ['buff', 'clarity'],
		statchanges = {matk_add_part = 0.15, resist_blind = 200, resist_sleep = 200},
		buffs = [{icon = "res://assets/images/iconsskills/Mindread.png", description = "TRAITEFFECTSTREE_CLARITY15"}],
	},
	stree_clarity_1 = {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		conditions = [],
		req_skill = true,
		sub_effects = [
			Effectdata.rebuild_remove_effect('blind'),
			Effectdata.rebuild_remove_effect('sleep'),
			Effectdata.rebuild_remove_effect('charm'),
			'stree_t_clarity_1',
		],
		buffs = [],
	},
	#Undertow: a wet enemy is slowed; no icon of its own, it goes at the end of the enemy's turn once it is dry
	stree_s_undertow_10 = _undertow(10),
	stree_s_undertow_20 = _undertow(20),
	stree_undertow_dry = {
		type = 'trigger',
		trigger = [variables.TR_TURN_F],
		req_skill = false,
		conditions = [{type = 'owner', value = [{code = 'has_status', status = 'wet', check = false}]}],
		sub_effects = [{type = 'oneshot', target = 'self', execute = 'remove_parent'}],
	},
	#Overflow: args.value holds the largest max HP bonus from one heal (CharacterClass.tree_overflow).
	stree_s_overflow = {
		type = 'temp_s',
		target = 'target',
		stack = 'tree_overflow',
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		tags = ['positive', 'tree_overflow'],
		args = {value = {obj = 'value', func = 'eq'}},
		statchanges = {hpmax = [['arg', 'value'], '*', 1]},
		buffs = [{icon = "res://assets/images/iconsskills/restoration.png", description = "TRAITEFFECTSTREE_OVERFLOW"}],
	},

	#----- Earth -----
	#Earth Shield on the tree: rank 1 armor, rank 2 armor and magic defense; the cleansing is Bedrock's
	stree_es_1 = {type = 'trigger', trigger = [variables.TR_POSTDAMAGE], conditions = [], req_skill = true, sub_effects = ['e_t_earthshield'], buffs = []},
	stree_es_2 = {type = 'trigger', trigger = [variables.TR_POSTDAMAGE], conditions = [], req_skill = true, sub_effects = ['e_t_earthshield_1'], buffs = []},
	#Stone Spikes: melee attackers of the shielded take part of the shield caster's MATK (the shield's own value)
	stree_s_spikes_15 = _spikes(15),
	stree_s_spikes_30 = _spikes(30),
	stree_spikes_hit_15 = _spikes_hit(0.15),
	stree_spikes_hit_30 = _spikes_hit(0.30),
	stree_t_impale_50 = {
		type = 'temp_s',
		target = 'target',
		stack = 'impale',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['negative'],
		statchanges = {resist_heal = 50},
		buffs = ['b_slam'],
	},
	stree_s_mountain_heart = {
		type = 'temp_s',
		target = 'target',
		stack = 'tree_mountain_heart',
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		tags = ['buff', 'tree_mountain_heart'],
		args = {value = {obj = 'process_value', func = 'eq'}},
		statchanges = {armor = [['arg', 'value'], '*', 1], atk = [['arg', 'value'], '*', 1]},
		buffs = [{icon = TREE_ICONS + "mountain_heart.res", description = "TRAITEFFECTSTREE_MOUNTAINHEART"}],
	},
	#Earthquake rank 2: slowed while it shakes; no icon of its own
	stree_s_quake_slow = _rider('tree_quake_slow', 'arg', [variables.TR_TURN_F], [], {speed = -10}),
	stree_tremor_1 = _tremor(0.20),
	stree_tremor_2 = _tremor(0.35),

	#----- Air -----
	#Haste by rank (speed) and Slipstream (evasion); rank 2 without evasion is e_t_haste
	stree_t_haste_15_0 = _haste(15, 0),
	stree_t_haste_15_10 = _haste(15, 10),
	stree_t_haste_15_20 = _haste(15, 20),
	stree_t_haste_25_10 = _haste(25, 10),
	stree_t_haste_25_20 = _haste(25, 20),
	#Guiding Winds after the learner's spell, until its next turn (Lightning Reflexes: one more); only the main
	#status shows an icon, crit (Lightning Reflexes) and evasion (Avatar of the Wind) ride on it
	stree_s_guiding_1 = _guiding_status({evasion = 10}),
	stree_s_guiding_2 = _guiding_status({evasion = 15, speed = 5}),
	stree_s_guiding_3 = _guiding_status({evasion = 20, speed = 10}),
	stree_s_reflexes_1 = _rider('tree_reflexes', 'arg', [variables.TR_TURN_GET], [], {critchance = 4}),
	stree_s_reflexes_2 = _rider('tree_reflexes', 'arg', [variables.TR_TURN_GET], [], {critchance = 8}),
	stree_s_reflexes_3 = _rider('tree_reflexes', 'arg', [variables.TR_TURN_GET], [], {critchance = 12}),
	stree_s_wind_avatar = _rider('tree_wind_avatar', 'arg', [variables.TR_TURN_GET], [], {evasion = 15}),
	stree_setup_reveal_deep = {
		type = 'oneshot',
		target = 'caster',
		atomic = [{type = 'dungeon_effect', value = 'reveal_map_deep'}],
	},

	#----- Light -----
	#Blessing by its rank (hit/evasion) and Halo's rank (damage); rank 2 without Halo is the live e_s_blessing
	stree_bless_20_0 = _blessing_cast(['fear', 'blind'], 'stree_t_blessing_20_0', 4),
	stree_bless_20_10 = _blessing_cast(['fear', 'blind'], 'stree_t_blessing_20_10', 4),
	stree_bless_20_20 = _blessing_cast(['fear', 'blind'], 'stree_t_blessing_20_20', 4),
	stree_bless_35_10 = _blessing_cast(['fear', 'ensnared', 'blind', 'cursed'], 'stree_t_blessing_35_10', 5),
	stree_bless_35_20 = _blessing_cast(['fear', 'ensnared', 'blind', 'cursed'], 'stree_t_blessing_35_20', 5),
	stree_t_blessing_20_0 = _blessing_status(20, 0),
	stree_t_blessing_20_10 = _blessing_status(20, 10),
	stree_t_blessing_20_20 = _blessing_status(20, 20),
	stree_t_blessing_35_10 = _blessing_status(35, 10),
	stree_t_blessing_35_20 = _blessing_status(35, 20),
	#Elemental Protection rank 1; rank 2 is the live e_s_elprotect
	stree_s_elprotect_15 = _shield_status('elprotect', {resist_fire = 15, resist_earth = 25, resist_water = 15, resist_air = 15},
		"res://assets/images/iconsskills/icon_elemental_protection.png", "TRAITEFFECTSTREE_ELPROTECT15"),

	#----- Dark -----
	#Malediction ranks 1-2; rank 3 is the live e_s_cursed
	stree_s_cursed_20 = _curse(20),
	stree_s_cursed_30 = _curse(30),
	#Devour Magic rank 1: silence for 1 turn (the live effect gives 3)
	stree_devour_1 = {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		conditions = [],
		req_skill = true,
		args = {duration = {obj = 'self', func = 'dr', dr = 1}},
		sub_effects = [Effectdata.rebuild_remove_effect('buff'), Effectdata.rebuild_remove_effect('positive'), 'silence'],
		buffs = [],
	},
	#Cull the Weak: the learner's hit on a stunned, blinded, prone or cursed target adds a bolt (not off a bolt)
	stree_cull = {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]},
			{type = 'skill', value = ['skill_code', 'neq', 'stree_cull_bolt']},
			{type = 'target', value = [
				{code = 'stat', stat = 'hp', operant = 'gt', value = 0},
				{code = 'has_status', status = 'stun', check = true},
				{orflag = true, code = 'has_status', status = 'blind', check = true},
				{orflag = true, code = 'has_status', status = 'knock_prone', check = true},
				{orflag = true, code = 'has_status', status = 'cursed', check = true},
			]},
		],
		buffs = [],
		sub_effects = [{
			type = 'oneshot',
			target = 'owner',
			args = {target = {obj = 'parent', func = 'arg', arg = 'target'}},
			atomic = [{type = 'use_combat_skill', skill = 'stree_cull_bolt', target = ['parent_args', 'target']}],
		}],
	},
	#Dark Harvest: a kill by the learner's spell gives back part of max HP and MP
	stree_harvest_1 = _harvest(0.0, 0.05),
	stree_harvest_2 = _harvest(0.10, 0.05),
	stree_harvest_3 = _harvest(0.15, 0.10),

	#----- Mind -----
	#Confusion that lasts its turns (e_s_confuse goes at the end of the target's next turn)
	stree_s_confuse = {
		type = 'temp_s',
		target = 'target',
		stack = 'confuse',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['debuff', 'confuse'],
		resist_as = 'confuse',
		buffs = ['b_confuse'],
	},
	#Sleep rank 3 sends a second sleep to another enemy
	stree_sleep_echo_on = _after_cast('sleep', 'stree_sleep_echo'),
	#Mental Static: the learner's mind damage may confuse
	stree_static_15 = _on_own_hit_of('mind', 'confuse', 1, 0.15),
	stree_static_30 = _on_own_hit_of('mind', 'confuse', 1, 0.30),
	stree_t_mindward_30 = _mind_ward(30),
	stree_t_mindward_50 = _mind_ward(50),
	#Psychobaric Explosion ranks 2-3: Mind Shatter's wave
	stree_psy_on_1 = _after_cast('mindshatter', 'stree_psy_wave_1'),
	stree_psy_on_2 = _after_cast('mindshatter', 'stree_psy_wave_2'),
	stree_s_psy_slow = {
		type = 'temp_s',
		target = 'target',
		stack = 'tree_psy_slow',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['negative', 'tree_psy_slow'],
		statchanges = {speed = -20},
		buffs = [{icon = TREE_ICONS + "tempest.res", description = "TRAITEFFECTSTREE_PSYSLOW"}],
	},
}
var atomic_effects = {}
var buffs = {
	b_deathtrap = {
		icon = "res://assets/images/iconsskills/skill_bolt_trap.png",
		description = "BUFFDESCRIPTDEATHTRAP",
		limit = 1,
		t_name = 'death_trap',
	},
}
var stacks = {
	shred_one = {type = 'stack_a', stack = 1, buff = 'b_shred'},
	blood_loss = {},
	crippling = {},
	relentless = {},
	relentless_again = {},
	tree_marker_second_wind = {},
	tree_marker_undying = {},
	keep_distance = {},
	sixth_sense_cd = {},
	field_medic = {},
	focus_fire = {},
	deathtrap_debuff = {},
	tree_ember = {},
	tree_fireshield_ignite = {},
	tree_glacial = {},
	tree_undertow = {},
	tree_overflow = {},
	tree_spikes = {},
	tree_mountain_heart = {},
	tree_quake_slow = {},
	guiding_winds = {},
	tree_reflexes = {},
	tree_wind_avatar = {},
	mind_ward = {},
	tree_psy_slow = {},
}


#--- builders ---

func _rupture_step(turns, mul):
	return {
		type = 'trigger',
		trigger = [variables.TR_HIT],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]},
			{type = 'target', value = [{code = 'status_turns', status = 'bleed', operant = 'gte', value = turns}]},
		],
		sub_effects = [{type = 'oneshot', target = 'skill', atomic = [{type = 'stat_mul', stat = 'value', value = mul}]}],
	}


#a short weakness that rides on another debuff and shows no icon of its own
func _weakness(stack, stats):
	return {
		type = 'temp_s',
		target = 'target',
		stack = stack,
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = [stack],
		statchanges = stats,
		buffs = [],
	}


func _on_kill(atomics, chance = 1.0):
	var res = {
		type = 'trigger',
		trigger = [variables.TR_KILL],
		req_skill = true,
		conditions = [],
		sub_effects = [{
			type = 'oneshot',
			target = 'owner',
			args = {skill = {obj = 'parent', func = 'arg', arg = 'skill'}},
			atomic = atomics,
		}],
	}
	if chance < 1.0:
		res.conditions.push_back({type = 'random', value = chance})
	return res


#Executioner: crit chance against targets below the rank's HP threshold
func _low_hp_crit(value, threshold):
	return {
		type = 'trigger',
		trigger = [variables.TR_PREHIT],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'target', value = [{code = 'hp_below', value = threshold}]},
		],
		sub_effects = [{type = 'oneshot', target = 'skill', atomic = [{type = 'stat_add', stat = 'critchance', value = value}]}],
	}


func _stonewall(value):
	var buff = Effectdata.buffs.b_stonewall.duplicate()
	buff.description = "TRAITEFFECTSTREE_STONEWALL%d" % value
	return {
		type = 'temp_s',
		target = 'caster',
		stack = 'stonewall',
		tick_event = [variables.TR_TURN_GET],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['positive', 'stonewall'],
		statchanges = {damage_reduction = value},
		buffs = [buff],
	}


#an invisible once-a-fight flag, taken away by the CharacterClass.hp_set hook that uses it.
#Each needs its own stack: a shared one-slot stack let the second flag push out the first.
func _fight_marker(tag, stack):
	return {
		type = 'temp_s',
		target = 'target',
		stack = stack,
		tick_event = [],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		tags = [tag],
		buffs = [],
	}


func _at_fight_start(atomics):
	return {
		type = 'trigger',
		trigger = [variables.TR_COMBAT_S],
		req_skill = false,
		conditions = [],
		sub_effects = [{type = 'oneshot', target = 'owner', atomic = atomics}],
	}


func _bulwark_cover(turns):
	return {
		type = 'temp_global',
		tags = ['duration_none', 'defended'],
		target = 'target',
		req_skill = true,
		name = 'defended',
		timers = [
			{events = variables.TR_COMBAT_F, objects = [], timer = 1},
			{events = variables.TR_DEATH, objects = 'caster', timer = 1},
			{events = variables.TR_TURN_F, objects = 'caster', timer = turns},
		],
		sub_effects = ['defend_retarget'],
	}


#the catalysts a skill just used come back to the stock with this chance
func _refund_on_cast(code, chance):
	return {
		type = 'trigger',
		trigger = [variables.TR_CAST],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['code', 'eq', code]},
			{type = 'random', value = chance},
		],
		sub_effects = [{
			type = 'oneshot',
			target = 'owner',
			args = {skill = {obj = 'parent', func = 'arg', arg = 'skill'}},
			atomic = [{type = 'refund_catalysts', value = ['parent_args', 'skill']}],
		}],
	}


func _deathtrap_mark(rank):
	return {
		type = 'temp_s',
		target = 'target',
		tick_event = variables.TR_TURN_F,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH, variables.TR_SKILL_FINISH],
		duration = 3,
		atomic = [],
		args = {
			damage = {obj = 'skill', func = 'get', arg = 'process_value'},
			setter = {obj = 'caster', func = 'eq'},
		},
		stack = 'deathtrap_debuff',
		tags = ['trap', 'deathtrap'],
		buffs = ['b_deathtrap'],
		sub_effects = ['stree_deathtrap_%d' % rank],
	}


#the marked enemy casts: it takes the hit and the poison (cast by the trap's setter), every other mark goes
func _deathtrap_spring(poison_turns, stun):
	var res = {
		type = 'trigger',
		trigger = [variables.TR_CAST],
		req_skill = false,
		conditions = [],
		args = {
			damage = {obj = 'parent', func = 'arg', arg = 'damage'},
			caster = {obj = 'parent', func = 'arg', arg = 'setter'},
			target = {obj = 'owner', func = 'eq'},
			duration = {obj = 'self', func = 'dur', dur = poison_turns},
		},
		atomic = [],
		buffs = [],
		sub_effects = [
			{
				type = 'oneshot',
				target = 'owner',
				args = {
					value = {obj = 'parent', func = 'arg', arg = 'damage'},
					src = {obj = 'self', func = 'src', src = 'normal'},
				},
				atomic = [{type = 'sfx', value = 'bolt_trap'}, 'a_damage_simple', {type = 'clear_side_status', value = 'deathtrap'}],
			},
			'poison',
		],
	}
	if stun:
		res.sub_effects.push_back({type = 'oneshot', target = 'owner', atomic = [{type = 'effect', value = 'e_s_stun', override = {duration = 1}}]})
	return res


func _arrow_aura(kind, chance, turns):
	var aura = 'poisonarrows' if kind == 'poison' else 'firearrows'
	var trigger = 'stree_%s_trigger_%d' % [aura, int(round(chance * 100))]
	var res = {
		type = 'temp_s',
		stack = 'firearrows',
		rem_event = [variables.TR_WEAPON, variables.TR_DEATH, variables.TR_OBLIVION],
		target = 'caster',
		tags = [aura],
		sub_effects = [aura + '_passive', trigger, 'aura_cost'],
		buffs = [{
			icon = "res://assets/images/iconsskills/skill_dip_poison.png" if kind == 'poison' else "res://assets/images/iconsskills/fire_arrows.png",
			description = "POISONARROWBUFF" if kind == 'poison' else "FIREARROWBUFF",
			tags = ['combat_only'],
		}],
	}
	if kind == 'poison':
		res.sub_effects.insert(2, 'poisonarrows_trigger_2')
	else:
		res.tags.push_back('e_damage_buff')
		res.statchanges = {damagetype = 'fire'}
	return res


func _arrow_hit(kind, chance, turns):
	return {
		type = 'trigger',
		req_skill = true,
		trigger = [variables.TR_POSTDAMAGE],
		conditions = [
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'skill', value = ['ability_type', 'eq', 'skill']},
			{type = 'skill', value = ['target_range', 'eq', 'any']},
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]},
		],
		buffs = [],
		sub_effects = ['poison' if kind == 'poison' else 'burn'],
		args = {duration = {obj = 'self', func = 'dur', dur = turns}, chance = {obj = 'self', func = 'chance', chance = chance}},
	}


func _quiver_roll(aura_tag, status, chance, turns):
	var res = _arrow_hit('poison', chance, turns)
	res.sub_effects = [status]
	res.conditions.push_back({type = 'owner', value = [{code = 'has_status', status = aura_tag, check = true}]})
	return res


func _evasion_buff(value, text):
	return {
		type = 'temp_s',
		target = 'target',
		stack = 'keep_distance',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['buff', 'keep_distance'],
		statchanges = {evasion = value},
		buffs = [{icon = "res://assets/images/iconsskills/Escape.png", description = text}],
	}


#a physical hit on the learner gives the learner a status
func _when_hit_physical(status, turns):
	return {
		type = 'trigger',
		trigger = [variables.TR_POST_TARG],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]},
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'skill', value = ['ability_type', 'eq', 'skill']},
		],
		args = {duration = {obj = 'self', func = 'dur', dur = turns}},
		sub_effects = [status],
	}


func _aimed_shot_status(status, turns, chance):
	var res = {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]},
			{type = 'skill', value = ['skill_code', 'eq', 'aimed_shot']},
		],
		args = {duration = {obj = 'self', func = 'dur', dur = turns}},
		sub_effects = [status],
	}
	if chance < 1.0:
		res.args.chance = {obj = 'self', func = 'chance', chance = chance}
	return res


#Triage: more healing from First Aid on a target below 35% HP, sized to the learner's First Aid rank
func _triage(first_aid_rank, part):
	return {
		type = 'trigger',
		trigger = [variables.TR_HIT],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['skill_code', 'eq', 'first_aid']},
			{type = 'target', value = [{code = 'hp_below', value = 0.35}]},
			{type = 'owner', value = [{code = 'tree_rank', node = 'first_aid', operant = 'eq', value = first_aid_rank}]},
		],
		sub_effects = [{
			type = 'oneshot',
			target = 'target',
			args = {hp = {obj = 'target', func = 'stat', stat = 'hpmax'}},
			atomic = [{type = 'heal', value = [['parent_args', 'hp'], '*', part]}],
		}],
	}


func _field_medic(part):
	return {
		type = 'temp_s',
		target = 'target',
		stack = 'field_medic',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['positive', 'regen'],
		buffs = ['b_regen'],
		sub_effects = [{
			type = 'trigger',
			trigger = [variables.TR_TURN_GET],
			req_skill = false,
			conditions = [],
			sub_effects = [{
				type = 'oneshot',
				target = 'owner',
				args = {hp = {obj = 'owner', func = 'stat', stat = 'hpmax'}},
				atomic = [{type = 'heal', value = [['parent_args', 'hp'], '*', part]}],
			}],
		}],
	}


#after the learner hits with one skill, the target gets a status
func _after_skill(code, status, turns):
	return {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]},
			{type = 'skill', value = ['skill_code', 'eq', code]},
		],
		args = {duration = {obj = 'self', func = 'dur', dur = turns}},
		sub_effects = [status],
	}


func _focus_mark(jumps):
	var res = {
		type = 'temp_s',
		target = 'target',
		stack = 'focus_fire',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F],
		duration = 'arg',
		tags = ['focus_fire'],
		buffs = [],
		sub_effects = ['stree_focus_aim'],
	}
	if jumps:
		res.sub_effects.push_back('stree_focus_jump')
	return res


func _inspire(value):
	return {
		type = 'temp_s',
		target = 'target',
		stack = 'inspire',
		tick_event = variables.TR_TURN_F,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		tags = ['buff', 'inspire'],
		statchanges = {damage_mod_all = value, armor_add_part = value, mdef_add_part = value},
		buffs = [{icon = "res://assets/images/iconsskills/Inspire.png", description = "TRAITEFFECTSTREE_INSPIRED%d" % int(round(value * 100))}],
	}


#--- magic tree builders ---

#a spell skill with the usual fields; `fields` overrides any of them
func _spell(code, icon, element, fields):
	var res = {
		code = code,
		descript = '',
		icon = icon,
		type = 'combat',
		ability_type = 'spell',
		tags = [],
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
		target_range = 'any',
		damage_type = element,
		sfx = [],
		sounddata = {initiate = null, strike = null, hit = null},
		value = 1.0,
	}
	for key in fields:
		res[key] = fields[key]
	return res


#Earthquake's shakes on the tree: rank 2 also slows; Tremor (rank 1-2) may stun one enemy a shake
func _quake(value, slow, tremor):
	var res = _spell('stree_quake_%d_%d' % [2 if slow else 1, tremor], "res://assets/images/iconsskills/icon_earthquake.png", 'earth', {
		tags = ['aoe', 'damage', 'earth'],
		target_number = 'all',
		sfx = [
			{code = 'earth_spike', target = 'target', period = 'postdamage'},
			{code = 'cast_earth', target = 'caster', period = 'windup', is_cast = true}],
		sounddata = {initiate = 'avalanche', strike = null, hit = null, hittype = 'dynamic'},
		value = value,
	})
	if slow:
		res.effects.push_back(Effectdata.rebuild_template({effect = 'stree_s_quake_slow', duration = 1}))
	if tremor > 0:
		res.effects.push_back('stree_tremor_%d' % tremor)
	return res


#each target of a shake carries the roll; CharacterClass 'tree_tremor' lets only the first one make it
func _tremor(chance):
	return {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		req_skill = true,
		conditions = [],
		buffs = [],
		sub_effects = [{
			type = 'oneshot',
			target = 'target',
			args = {skill = {obj = 'parent', func = 'arg', arg = 'skill'}},
			atomic = [{type = 'tree_tremor', value = ['parent_args', 'skill'], chance = chance}],
		}],
	}


#a status that rides on another one and shows no icon of its own
func _rider(stack, duration, ticks, subs, stats = {}):
	return {
		type = 'temp_s',
		target = 'target',
		stack = stack,
		tick_event = ticks,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = duration,
		tags = [stack],
		statchanges = stats,
		buffs = [],
		sub_effects = subs,
	}


func _bloodboil_status(atk, turns, fire):
	var res = {
		type = 'temp_s',
		target = 'target',
		stack = 'bloodboil',
		tick_event = variables.TR_TURN_F,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = turns,
		tags = ['buff', 'bloodboil'],
		statchanges = {atk_add_part = atk, resist_stun = 200, resist_wet = 200, resist_fear = 200},
		buffs = [{
			icon = "res://assets/images/iconsskills/skill_bloodboil.png",
			description = "TRAITEFFECTSTREE_BLOODBOIL%d%s" % [int(round(atk * 100)), "FIRE" if fire else ""],
		}],
	}
	if fire:
		res.statchanges.damage_mod_fire = 0.2
	return res


#Blood Boil on its target: off go fear, stun and wet, on goes the rank's status
func _bloodboil_cast(status):
	return {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		conditions = [],
		req_skill = true,
		sub_effects = [
			Effectdata.rebuild_remove_effect('fear'),
			Effectdata.rebuild_remove_effect('stun'),
			Effectdata.rebuild_remove_effect('wet'),
			status,
		],
		buffs = [],
	}


#the owner's damaging hit gives its target a status
func _on_own_hit(status, turns, chance):
	return {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]},
		],
		args = {duration = {obj = 'self', func = 'dur', dur = turns}, chance = {obj = 'self', func = 'chance', chance = chance}},
		buffs = [],
		sub_effects = [status],
	}


#a melee hit landing on the owner sets off `subs` (the attacker is the trigger's caster)
func _when_hit_melee(subs, args):
	return {
		type = 'trigger',
		trigger = [variables.TR_POST_TARG],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]},
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'skill', value = ['can_target_counterattack_in_melee', 'eq', true]},
		],
		args = args,
		buffs = [],
		sub_effects = subs,
	}


func _shield_status(stack, stats, icon, text):
	return {
		type = 'temp_s',
		target = 'target',
		stack = stack,
		tick_event = variables.TR_TURN_F,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['buff', 'shield'],
		statchanges = stats,
		buffs = [{icon = icon, description = text}],
	}


#Stoke the Flames: burn turns left (all of them, they run one after another) between lo and hi get `add` more
func _stoke(lo, hi, add):
	return {
		type = 'trigger',
		trigger = [variables.TR_HIT],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]},
			{type = 'skill', value = ['tags', 'has', 'damage']},
			{type = 'skill', value = ['damage_type', 'eq', 'fire']},
			{type = 'target', value = [
				{code = 'status_turns', status = 'burn', total = true, operant = 'gte', value = lo},
				{code = 'status_turns', status = 'burn', total = true, operant = 'lte', value = hi},
			]},
		],
		args = {duration = {obj = 'self', func = 'dur', dur = add}},
		buffs = [],
		sub_effects = ['burn'],
	}


func _twin_flames(chance):
	return {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['skill_code', 'eq', 'firearr']},
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]},
			{type = 'random', value = chance},
		],
		buffs = [],
		sub_effects = [{
			type = 'oneshot',
			target = 'owner',
			args = {target = {obj = 'parent', func = 'arg', arg = 'target'}},
			atomic = [{type = 'use_combat_skill', skill = 'stree_twin_flame', target = ['parent_args', 'target']}],
		}],
	}


func _undertow(slow):
	return {
		type = 'temp_s',
		target = 'target',
		stack = 'tree_undertow',
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		tags = ['tree_undertow'],
		statchanges = {speed = -slow},
		buffs = [],
		sub_effects = ['stree_undertow_dry'],
	}


func _spikes(part):
	return {
		type = 'temp_s',
		target = 'target',
		stack = 'tree_spikes',
		tick_event = variables.TR_TURN_S,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 5,
		tags = ['tree_spikes'],
		args = {value = {obj = 'skill', func = 'get', arg = 'process_value'}},
		statchanges = {},
		buffs = [],
		sub_effects = ['stree_spikes_hit_%d' % part],
	}


func _spikes_hit(part):
	return _when_hit_melee([{
		type = 'oneshot',
		target = 'caster',
		args = {
			value = {obj = 'parent', func = 'arg', arg = 'value'},
			src = {obj = 'self', func = 'src', src = 'earth'},
		},
		atomic = [{type = 'sfx', value = 'targetattack'}, {type = 'damage', source = ['parent_args', 'src'], value = [['parent_args', 'value'], '*', part]}],
	}], {value = {obj = 'parent', func = 'arg', arg = 'value'}})


func _haste(speed, evasion):
	var stats = {speed = speed}
	if evasion > 0:
		stats.evasion = evasion
	return {
		type = 'temp_s',
		target = 'target',
		stack = 'haste',
		tick_event = variables.TR_TURN_S,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['buff'],
		statchanges = stats,
		buffs = [{icon = "res://assets/images/iconsskills/tackle.png", description = "TRAITEFFECTSTREE_HASTE%d_%d" % [speed, evasion]}],
	}


func _guiding_status(stats):
	return {
		type = 'temp_s',
		target = 'target',
		stack = 'guiding_winds',
		tick_event = [variables.TR_TURN_GET],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['buff', 'guiding_winds'],
		statchanges = stats,
		buffs = [{icon = "res://assets/images/iconsskills/slash.png", description = "TRAITEFFECTSTREE_GUIDING%d" % stats.evasion}],
	}


#--- Light, Dark, Mind builders ---

#Blessing on its target: off go `removes`, on goes the rank's status for `turns`
func _blessing_cast(removes, status, turns):
	var subs = []
	for tag in removes:
		subs.push_back(Effectdata.rebuild_remove_effect(tag))
	subs.push_back(status)
	return {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		conditions = [],
		req_skill = true,
		args = {duration = {obj = 'self', func = 'dur', dur = turns}},
		sub_effects = subs,
		buffs = [],
	}


func _blessing_status(hit, damage):
	var stats = {hitrate = hit, evasion = hit}
	if damage > 0:
		stats.damage_mod_all = damage / 100.0
	return {
		type = 'temp_s',
		target = 'target',
		stack = 'blessing',
		tick_event = variables.TR_TURN_S,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['buff', 'blessed'],
		statchanges = stats,
		buffs = [{icon = "res://assets/images/iconsskills/icon_light.png", description = "TRAITEFFECTSTREE_BLESSING%d_%d" % [hit, damage]}],
	}


#a weaker Malediction curse: -value to every elemental and mind resistance
func _curse(value):
	var stats = {}
	for element in ['fire', 'earth', 'water', 'air', 'light', 'dark', 'mind']:
		stats['resist_' + element] = -value
	return {
		type = 'temp_s',
		target = 'target',
		stack = 'cursed',
		tick_event = variables.TR_TURN_F,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['debuff', 'cursed'],
		resist_as = 'cursed',
		statchanges = stats,
		buffs = [{icon = "res://assets/images/iconsskills/icon_elementa_weakness.png", description = "TRAITEFFECTSTREE_CURSE%d" % value, tags = ['combat_only']}],
	}


#a kill by the learner's spell restores parts of its max HP and MP
func _harvest(hp, mp):
	var atomics = [{type = 'damage_mana_percent', value = -mp}]
	if hp > 0:
		atomics.push_back({type = 'heal_part', value = hp})
	var res = _on_kill(atomics)
	res.conditions.push_back({type = 'skill', value = ['ability_type', 'eq', 'spell']})
	return res


#the learner's `code` landing sends `extra` (a skill) after it at the same target
func _after_cast(code, extra):
	return {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['skill_code', 'eq', code]},
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]},
		],
		buffs = [],
		sub_effects = [{
			type = 'oneshot',
			target = 'owner',
			args = {target = {obj = 'parent', func = 'arg', arg = 'target'}},
			atomic = [{type = 'use_combat_skill', skill = extra, target = ['parent_args', 'target']}],
		}],
	}


#_on_own_hit for damage of one element only
func _on_own_hit_of(element, status, turns, chance):
	var res = _on_own_hit(status, turns, chance)
	res.conditions.push_back({type = 'skill', value = ['damage_type', 'eq', element]})
	return res


func _mind_ward(value):
	return {
		type = 'temp_s',
		target = 'target',
		stack = 'mind_ward',
		tick_event = variables.TR_TURN_F,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['buff', 'mind_ward'],
		statchanges = {resist_fear = value, resist_sleep = value, resist_confuse = value},
		buffs = [{icon = "res://assets/images/iconsskills/mastery_mind_ward.png", description = "TRAITEFFECTSTREE_MINDWARD%d" % value}],
	}


#Mind Shatter's wave: a quarter of the top rank's 160% MATK at every enemy
func _psy_wave(index, slow):
	var res = _spell('stree_psy_wave_%d' % index, TREE_ICONS + "tempest.res", 'mind', {
		tags = ['damage', 'aoe', 'mind'],
		target_number = 'all',
		sfx = [{code = 'mind_blast', target = 'target', period = 'predamage'}],
		sounddata = {initiate = null, strike = 'spell_dark', hit = null},
		value = 0.4,
	})
	if slow:
		res.effects.push_back(Effectdata.rebuild_template({effect = 'stree_s_psy_slow', duration = 1}))
	return res
