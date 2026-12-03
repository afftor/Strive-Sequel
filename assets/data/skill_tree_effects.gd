extends Reference
#What a skill tree node does in the game. Placement, ranks and requirements come from skill_tree_layout.gd
#(exported from the tree editor). Keys are node ids, unique across all trees. The skills and effects named
#here that are not in the base game live in skilldata/skill_tree_fx.gd.
#  skill / explore / trait - granted at rank 1 (combat skill, exploration skill, trait)
#  action   - a training action; its reqs_trainer asks for this node
#  ranks    - Array, one entry per rank: {stats = {...}, effects = [...]} given while the node has that rank
#  skill_ranks - {skill = code, ranks = {rank: changes}}: the node's own skill at that rank; changes as in a skill
#             variation ({set = {...}, add = {...}}). Enemies use the top rank; a skill got elsewhere is unchanged.
#  mods     - [{skill, rank, op = 'gte'|'eq', reqs = [...], set/add/append}] - this node changes another skill
#  todo     - true: the mechanic is not in the game yet (the node is shown and can be learned)
#A node that works on everything of its kind the learner does (any hit, kill, attack, spell, damage of an
#element) says ALL in its text (localization STREE_<ID>_DESC / _R<n>).

var nodes = {
	#warfare
	draw_blood = {skill = 'draw_blood', skill_ranks = {skill = 'draw_blood', ranks = {
		1: {set = {value = 0.9, combatcooldown = 4, effects = [_status('bleed', 1)]}},
		2: {set = {value = 1.0, combatcooldown = 3, effects = [_status('bleed', 1)]}},
		3: {set = {value = 1.1, combatcooldown = 2, effects = [_status('bleed', 1)]}},
	}}},
	sunder = {skill = 'sunder', skill_ranks = {skill = 'sunder', ranks = {
		1: {set = {effects = [_status('stree_s_shred_one', 2)]}},
		2: {set = {effects = [_status('shred', 2)]}},
	}}},
	hardened = {ranks = [{stats = {hpmax = 8}}, {stats = {hpmax = 16}}]},
	weak_points = {mods = [
		{skill = 'draw_blood', rank = 1, set = {effects = [_status('bleed', 2)]}},
		{skill = 'draw_blood', rank = 2, set = {effects = [_status('bleed', 3)]}},
		{skill = 'sunder', rank = 1, reqs = [_rank('sunder', 1)], set = {effects = [_status('stree_s_shred_one', 3)]}},
		{skill = 'sunder', rank = 1, reqs = [_rank('sunder', 2)], set = {effects = [_status('shred', 3)]}},
		{skill = 'sunder', rank = 2, reqs = [_rank('sunder', 1)], set = {effects = [_status('stree_s_shred_one', 4)]}},
		{skill = 'sunder', rank = 2, reqs = [_rank('sunder', 2)], set = {effects = [_status('shred', 4)]}},
	]},
	opportunist = {ranks = [{effects = ['stree_opportunist']}]},
	precision = {ranks = [
		{stats = {hitrate = 8, critchance = 2}},
		{stats = {hitrate = 16, critchance = 4}},
		{stats = {hitrate = 25, critchance = 6}},
	]},
	serrated_edge = {ranks = [{effects = ['stree_serrated']}]},
	cleave = {skill = 'cleave', skill_ranks = {skill = 'cleave', ranks = {
		1: {set = {value = 0.7, effects = []}},
		2: {set = {value = 0.8}},
		3: {set = {value = 0.9, effects = [
			Effectdata.rebuild_skillvalue_template({target_status = 'bleed', value = 1.15}),
			Effectdata.rebuild_template({effect = 'bleed', duration = 1, chance = 0.5}),
		]}},
	}}},
	strike_through = {skill = 'strike_through', skill_ranks = {skill = 'strike_through', ranks = {
		1: {set = {value = 0.95, cost = {mp = 5}, effects = []}},
		2: {set = {value = 1.05, cost = {mp = 4}}},
		3: {set = {value = 1.1, cost = {mp = 3}, effects = [
			Effectdata.rebuild_template({effect = 'blind', duration = 2, target_reqs = [{code = 'is_in_ranged_zone', check = true}]}),
		]}},
	}}},
	warcry = {skill = 'warcry', skill_ranks = {skill = 'warcry', ranks = {1: {set = {effects = [_remove('fear')]}}}}},
	riposte = {ranks = [{stats = {counterattacks_max = 1}}, {stats = {counterattacks_max = 2}}]},
	rupture = {skill = 'rupture', skill_ranks = {skill = 'rupture', ranks = {
		1: {set = {combatcooldown = 4, effects = ['stree_rupture_1_1', 'stree_rupture_1_2', 'stree_rupture_1_3']}},
	}}},
	execution = {skill = 'execution'},
	blood_loss = {ranks = [{effects = ['stree_blood_loss_1']}, {effects = ['stree_blood_loss_2']}]},
	bloodlust = {ranks = [{effects = ['stree_bloodlust']}]},
	relentless = {ranks = [{effects = ['stree_relentless_1']}, {effects = ['stree_relentless_2']}, {effects = ['stree_relentless_3']}]},
	executioner = {ranks = [
		{stats = {critmod = 0.1}, effects = ['stree_executioner_1']},
		{stats = {critmod = 0.2}, effects = ['stree_executioner_2']},
		{stats = {critmod = 0.3}, effects = ['stree_executioner_3']},
	]},

	#protection
	iron_skin = {ranks = [
		{stats = {armor = 4, hpmax_add_part = 0.04}},
		{stats = {armor = 8, hpmax_add_part = 0.07}},
		{stats = {armor = 12, hpmax_add_part = 0.10}},
	]},
	blinding_blow = {skill = 'blinding_blow', skill_ranks = {skill = 'blinding_blow', ranks = {
		1: {set = {value = 0.9, combatcooldown = 3, effects = [_status('blind', 1)]}},
		2: {set = {value = 1.0, combatcooldown = 2, effects = [_status('blind', 1)]}},
		3: {set = {value = 1.1, combatcooldown = 2, effects = [_status('blind', 2)]}},
	}}},
	taunt = {skill = 'taunt', skill_ranks = {skill = 'taunt', ranks = {1: {set = {cost = {mp = 5}, combatcooldown = 3}}}}},
	ward = {ranks = [{stats = {mdef = 10}}, {stats = {mdef = 20}}]},
	last_stand = {skill = 'last_stand', skill_ranks = {skill = 'last_stand', ranks = {2: {set = {effects = [_status('e_s_lasstand', 2)]}}}}},
	disarm = {skill = 'disarm_enemy', skill_ranks = {skill = 'disarm_enemy', ranks = {
		1: {set = {value = 1.1, combatcooldown = 3, effects = [_status('disarm', 2)]}},
		2: {set = {value = 1.2, combatcooldown = 2, effects = [_status('disarm', 2)]}},
	}}},
	provocation = {skill = 'provocation', skill_ranks = {skill = 'provocation', ranks = {
		1: {set = {value = 0.6, combatcooldown = 3}},
		3: {set = {value = 0.8, effects = [_status('provoke', 1), _status('fear', 1)]}},
	}}},
	stonewall = {skill = 'stonewall', skill_ranks = {skill = 'stonewall', ranks = {
		1: {set = {combatcooldown = 5, value = [['caster.hpmax', '*0.10']], effects = [_status('stree_s_stonewall_15', 3)]}},
		2: {set = {effects = [_status('stree_s_stonewall_20', 4)]}},
	}}},
	second_wind = {ranks = [{effects = ['stree_second_wind']}]},
	#the whole line at 80% of the rank's damage
	wide_swing = {mods = [
		{skill = 'blinding_blow', rank = 1, reqs = [_rank('blinding_blow', 1)], set = {target_number = 'line', value = 0.72}},
		{skill = 'blinding_blow', rank = 1, reqs = [_rank('blinding_blow', 2)], set = {target_number = 'line', value = 0.8}},
		{skill = 'blinding_blow', rank = 1, reqs = [_rank('blinding_blow', 3)], set = {target_number = 'line', value = 0.88}},
	]},
	bulwark = {skill = 'bulwark', skill_ranks = {skill = 'bulwark', ranks = {1: {set = {combatcooldown = 5, effects = ['stree_bulwark_2']}}}}},
	#rank 1 takes off the first one it finds in the order disarm, blind, net, shred, shatter: listed backwards,
	#each one only goes when nothing before it in that order is there
	shake_off = {skill = 'shake_off', skill_ranks = {skill = 'shake_off', ranks = {1: {set = {combatcooldown = 4, effects = [
		_remove('shatter', ['disarm', 'blind', 'ensnared', 'shred']),
		_remove('shred', ['disarm', 'blind', 'ensnared']),
		_remove('ensnared', ['disarm', 'blind']),
		_remove('blind', ['disarm']),
		_remove('disarm'),
	]}}}}},
	retaliation = {ranks = [
		{effects = ['e_tree_retaliation_shield', 'stree_counter_tag']},
		{effects = ['e_tree_retaliation_any', 'stree_counter_tag']},
	]},
	undying = {ranks = [{effects = ['stree_undying']}]},
	unbreakable = {ranks = [{stats = {damage_reduction = 6}}, {stats = {damage_reduction = 12}}]},
	vanguard = {ranks = [{effects = [Effectdata.rebuild_autocast({skill = 'bulwark', trigger = [variables.TR_COMBAT_S]})]}]},
	#fear rides on Retaliation's answering strike (stree_counter). The counter lands in the attacker's own turn,
	#whose end already takes a turn off, so 2 here is fear through the attacker's next turn
	menace = {mods = [
		{skill = 'stree_counter', rank = 1, op = 'eq', set = {effects = [_status('fear', 2, 0.35)]}},
		{skill = 'stree_counter', rank = 2, op = 'eq', set = {effects = [_status('fear', 2, 0.7)]}},
		{skill = 'stree_counter', rank = 3, op = 'eq', set = {effects = [_status('fear', 2)]}},
	]},

	#stealth
	hide = {skill = 'hide', skill_ranks = {skill = 'hide', ranks = {
		1: {set = {cost = {mp = 5}, effects = [_status('stree_s_hide', 2)]}},
		2: {set = {effects = [_status('stree_s_hide', 3)]}},
		3: {set = {cost = {mp = 3}, effects = [_status('stree_s_hide', 4)]}},
	}}},
	dip_poison = {skill = 'dip_poison', skill_ranks = {skill = 'dip_poison', ranks = {
		1: {set = {value = 0.9, effects = [_status('poison', 2)]}},
		2: {set = {effects = [_status('poison', 3)]}},
	}}},
	trap = {skill = 'trap', skill_ranks = {skill = 'trap', ranks = {1: {set = {effects = [Effectdata.rebuild_template({effect = 'stree_s_trap_35'})]}}}}},
	shadow_strike = {ranks = [
		{effects = [_in_hide({damage_mod_skill = 0.10, armorpenetration = 10})]},
		{effects = [_in_hide({damage_mod_skill = 0.20, armorpenetration = 15})]},
		{effects = [_in_hide({damage_mod_skill = 0.30, armorpenetration = 20})]},
	]},
	toxicology = {ranks = [{stats = {poison_mod = 0.25}}, {stats = {poison_mod = 0.5}}]},
	trapper = {ranks = [{effects = ['stree_trapper_trap', 'stree_trapper_bolt']}]},
	elusive = {ranks = [{stats = {evasion = 8}}, {stats = {evasion = 16}, effects = ['stree_elusive_aoe']}]},
	killer_instinct = {ranks = [
		{effects = [_in_hide({critchance = 5})]},
		{effects = [_in_hide({critchance = 10})]},
		{effects = [_in_hide({critchance = 15})]},
	]},
	backkick = {skill = 'backkick', skill_ranks = {skill = 'backkick', ranks = {
		1: {set = {value = 1.1, effects = [_status('silence', 2)]}},
		2: {set = {effects = [_status('silence', 3)]}},
	}}},
	bolt_trap = {skill = 'bolt_trap', skill_ranks = {skill = 'bolt_trap', ranks = {1: {set = {value = [['caster.atk', '*0.9']]}}}}},
	light_step = {ranks = [{stats = {speed = 15}}]},
	sidestep = {
		ranks = [{effects = ['stree_sidestep']}, {effects = ['stree_sidestep']}, {effects = ['stree_sidestep']}],
		mods = [
			{skill = 'stree_sidestep', rank = 1, op = 'eq', set = {value = 0.2}},
			{skill = 'stree_sidestep', rank = 2, op = 'eq', set = {value = 0.35}},
			{skill = 'stree_sidestep', rank = 3, op = 'eq', set = {value = 0.5}},
		],
	},
	vanish = {ranks = [{effects = ['stree_vanish_1']}, {effects = ['stree_vanish_2']}]},
	crippling_poison = {ranks = [{effects = ['stree_crippling_1']}, {effects = ['stree_crippling_2']}, {effects = ['stree_crippling_3']}]},
	assassinate = {skill = 'assassinate', skill_ranks = {skill = 'assassinate', ranks = {1: {set = {value = 1.7}}, 3: {set = {value = 2.2}}}}},
	death_trap = {skill = 'death_trap', skill_ranks = {skill = 'death_trap', ranks = {
		1: {set = {value = [['caster.atk', '*0.75']], effects = [Effectdata.rebuild_template({effect = 'stree_s_deathtrap_1', push_value = true})]}},
	}}},
	devastation = {skill = 'devastation', skill_ranks = {skill = 'devastation', ranks = {1: {set = {repeat = 4}}, 2: {set = {repeat = 5}}}}},

	#marksmanship
	strafe = {skill = 'strafe', skill_ranks = {skill = 'strafe', ranks = {
		1: {set = {repeat = 2, value = 0.35, cost = {mp = 4}}},
		2: {set = {repeat = 2, value = 0.40}},
		3: {set = {repeat = 2, value = 0.45}},
	}}},
	aimed_shot = {skill = 'aimed_shot', skill_ranks = {skill = 'aimed_shot', ranks = {
		1: {set = {value = 1.1, armor_p = ['caster.armorpenetration', '+10'], combatcooldown = 3}},
		2: {set = {value = 1.2, armor_p = ['caster.armorpenetration', '+20'], combatcooldown = 3}},
		3: {set = {value = 1.3, armor_p = ['caster.armorpenetration', '+30'], combatcooldown = 2}},
	}}},
	vantage = {ranks = [
		{effects = [_in_back_line({hitrate = 10})]},
		{effects = [_in_back_line({hitrate = 25})]},
		{effects = [_in_back_line({hitrate = 40})]},
	]},
	swift_fingers = {mods = [{skill = 'strafe', rank = 1, add = {repeat = 1}}]},
	poison_arrows = {skill = 'poisonarrows_apply', skill_ranks = {skill = 'poisonarrows_apply', ranks = {
		1: {set = {effects = [Effectdata.rebuild_template({effect = 'stree_poisonarrows_45'})]}},
		2: {set = {effects = [Effectdata.rebuild_template({effect = 'stree_poisonarrows_55'})]}},
	}}},
	#the extra shots go only to enemies this Strafe has not hit (combat_skill_callback_handler.fresh_target)
	barrage = {mods = [
		{skill = 'strafe', rank = 1, op = 'eq', add = {repeat = 1}, append = {tags = 'fresh_extra_1'}},
		{skill = 'strafe', rank = 2, op = 'eq', add = {repeat = 2}, append = {tags = 'fresh_extra_2'}},
	]},
	ensnare = {skill = 'ensnare', skill_ranks = {skill = 'ensnare', ranks = {
		1: {set = {value = 0.4, combatcooldown = 3}},
		2: {set = {value = 0.6, effects = [_status('e_s_ensnare', 2)]}},
	}}},
	#shrapnel is a share of the archer's ATK at about the stated part of an Aimed Shot
	piercing_shot = {
		ranks = [{effects = ['stree_piercing']}, {effects = ['stree_piercing']}, {effects = ['stree_piercing']}],
		mods = [
			{skill = 'stree_shrapnel', rank = 1, op = 'eq', set = {value = 0.24}},
			{skill = 'stree_shrapnel', rank = 2, op = 'eq', set = {value = 0.36}},
			{skill = 'stree_shrapnel', rank = 3, op = 'eq', set = {value = 0.48}},
		],
	},
	keep_distance = {ranks = [{effects = ['stree_keep_distance_1']}, {effects = ['stree_keep_distance_2']}]},
	fire_arrows = {skill = 'firearrows_apply', skill_ranks = {skill = 'firearrows_apply', ranks = {
		1: {set = {effects = [Effectdata.rebuild_template({effect = 'stree_firearrows_15'})]}},
		3: {set = {effects = [Effectdata.rebuild_template({effect = 'stree_firearrows_30'})]}},
	}}},
	concussive_shot = {ranks = [{effects = ['stree_concussive_1']}, {effects = ['stree_concussive_2']}]},
	deadeye = {ranks = [
		{effects = [_in_back_line({critchance = 5})]},
		{effects = [_in_back_line({critchance = 10})]},
	]},
	arrow_hail = {skill = 'arrow_hail', skill_ranks = {skill = 'arrow_hail', ranks = {
		1: {set = {cost = {mp = 12}, combatcooldown = 2}},
		2: {set = {cost = {mp = 12}, combatcooldown = 1}},
		3: {set = {cost = {mp = 9}, combatcooldown = 1}},
	}}},
	#shred from poison arrows is poisonarrows_trigger_2, which now checks this node
	elemental_quiver = {ranks = [{effects = ['stree_quiver_poison', 'stree_quiver_burn', 'stree_quiver_shatter']}]},
	headhunter = {ranks = [{effects = ['stree_headhunter_floor']}, {effects = ['stree_headhunter_floor', 'stree_headhunter_fear']}]},
	sixth_sense = {ranks = [{effects = ['stree_sixth_sense']}]},

	#leadership
	first_aid = {skill = 'first_aid', skill_ranks = {skill = 'first_aid', ranks = {
		1: {set = {value = [['target.hpmax', '*0.20']], combatcooldown = 3, effects = [_remove('bleed')]}},
		2: {set = {combatcooldown = 3}},
		3: {set = {value = [['target.hpmax', '*0.35']], combatcooldown = 3, catalysts = {bandage = 2}, effects = [
			_remove('bleed'), _remove('poison'), _remove('burn'),
		]}},
	}}},
	direct_order = {skill = 'direct_order', skill_ranks = {skill = 'direct_order', ranks = {
		1: {set = {combatcooldown = 3, effects = [_status('e_s_direct_order_1', 2)]}},
	}}},
	triage = {ranks = [
		{effects = ['stree_triage_1_1', 'stree_triage_1_2', 'stree_triage_1_3']},
		{effects = ['stree_triage_2_1', 'stree_triage_2_2', 'stree_triage_2_3']},
	]},
	field_medic = {ranks = [{effects = ['stree_field_medic_1']}, {effects = ['stree_field_medic_2']}]},
	leadersmark = {skill = 'leadersmark', skill_ranks = {skill = 'leadersmark', ranks = {1: {set = {effects = [_status('stree_s_hmark_10', 3)]}}}}},
	calming_touch = {trait = 'calming_touch'},
	iron_will = {ranks = [
		{stats = {resist_fear = 10, resist_sleep = 10, resist_confuse = 10}},
		{stats = {resist_fear = 20, resist_sleep = 20, resist_confuse = 20}},
		{stats = {resist_fear = 30, resist_sleep = 30, resist_confuse = 30}},
	]},
	quartermaster = {ranks = [{effects = ['stree_quartermaster_1']}, {effects = ['stree_quartermaster_2']}]},
	veteran = {ranks = [{stats = {hpmax_add_part = 0.05, mpmax_add_part = 0.05}}, {stats = {hpmax_add_part = 0.10, mpmax_add_part = 0.10}}]},
	focus_fire = {ranks = [{effects = ['stree_focus_fire_1']}, {effects = ['stree_focus_fire_2']}]},
	tactics = {ranks = [{effects = ['stree_tactics_1']}, {effects = ['stree_tactics_2']}]},
	#rank 1 takes off the first of fear, sleep, confusion (listed backwards, as for Shake It Off); rank 2 all and stun
	snap_out = {skill = 'snap_out', skill_ranks = {skill = 'snap_out', ranks = {1: {set = {effects = [
		_remove('confuse', ['fear', 'sleep']),
		_remove('sleep', ['fear']),
		_remove('fear'),
	]}}}}},
	intimidating = {explore = 'intimidating_presence'},
	regroup = {skill = 'regroup', skill_ranks = {skill = 'regroup', ranks = {
		1: {set = {value = [['target.mpmax', '*0.3']]}},
		3: {set = {value = [['target.mpmax', '*0.75']]}},
	}}},
	stun_immunity = {trait = 'stun_immunity'},
	rally = {skill = 'rally', skill_ranks = {skill = 'rally', ranks = {1: {set = {value = [['target.hpmax', '*0.20']], combatcooldown = 6}}}}},
	inspire = {skill = 'inspire', skill_ranks = {skill = 'inspire', ranks = {
		1: {set = {effects = [Effectdata.rebuild_template({effect = 'stree_t_inspire_10'})]}},
		2: {set = {effects = [Effectdata.rebuild_template({effect = 'stree_t_inspire_15'})]}},
	}}},

	#fire
	firearr = {skill = 'firearr', skill_ranks = {skill = 'firearr', ranks = {2: {set = {value = 1.15}}, 3: {set = {value = 1.3}}}}},
	ignition = {ranks = [{stats = {damage_mod_fire = 0.1}}, {stats = {damage_mod_fire = 0.2}}, {stats = {damage_mod_fire = 0.3}}]},
	conflagration = {mods = [
		{skill = 'firearr', rank = 1, op = 'eq', set = {effects = [_status('burn', 2, 0.5)]}},
		{skill = 'firearr', rank = 2, op = 'eq', set = {effects = [_status('burn', 2)]}},
		{skill = 'firearr', rank = 3, op = 'eq', set = {effects = [_status('burn', 3)]}},
	]},
	bloodboil = {skill = 'bloodboil', skill_ranks = {skill = 'bloodboil', ranks = {1: {set = {effects = ['stree_bb_1']}}}}},
	flash_fire = {skill = 'flash_fire', skill_ranks = {skill = 'flash_fire', ranks = {
		1: {set = {value = 0.9, target_number = 'single'}},
		2: {set = {target_number = 'single'}},
	}}},
	#the second flame is half of Fire Arrow's rank
	twin_flames = {
		ranks = [{effects = ['stree_twin_flames_25']}, {effects = ['stree_twin_flames_50']}],
		mods = [
			{skill = 'stree_twin_flame', rank = 1, reqs = [_rank('firearr', 2)], set = {value = 0.575}},
			{skill = 'stree_twin_flame', rank = 1, reqs = [_rank('firearr', 3)], set = {value = 0.65}},
		],
	},
	cauterize = {skill = 'cauterize', skill_ranks = {skill = 'cauterize', ranks = {1: {set = {value = [['caster.matk', '*0.5']], effects = [_remove('bleed')]}}}}},
	fire_shield = {skill = 'fire_shield', skill_ranks = {skill = 'fire_shield', ranks = {
		1: {set = {effects = [_status('stree_t_fireshield_30', 4)]}},
		3: {set = {effects = [_status('e_t_fireshield', 5), _status('stree_s_fireshield_ignite', 5)]}},
	}}},
	flame_sphere = {explore = 'flame_sphere'},
	stoke = {ranks = [{effects = ['stree_stoke_1_1']}, {effects = ['stree_stoke_2_2', 'stree_stoke_2_1']}]},
	magma_blast = {skill = 'magma_blast', skill_ranks = {skill = 'magma_blast', ranks = {1: {set = {value = 1.3, effects = [_status('shatter', 3)]}}}}},
	ember_blade = {mods = _bloodboil_mods('ember_blade')},
	fire_circle = {mods = [
		{skill = 'fire_shield', rank = 1, op = 'eq', set = {target_number = 'line'}},
		{skill = 'fire_shield', rank = 2, op = 'eq', set = {target_number = 'all'}},
	]},
	spare_sphere = {mods = [{skill = 'flame_sphere', rank = 1, add = {charges = 1}}]},
	inferno = {skill = 'inferno'},
	shared_blaze = {mods = _bloodboil_mods('shared_blaze')},
	#CharacterClass.tree_wildfire reads the rank
	wildfire = {ranks = [{}, {}, {}]},

	#water
	water_edge = {skill = 'water_edge', skill_ranks = {skill = 'water_edge', ranks = {1: {set = {value = 0.9}}}}},
	rejuvenation = {skill = 'rejuvenation', skill_ranks = {skill = 'rejuvenation', ranks = {
		1: {set = {value = [['caster.matk', '*0.5'], ['caster.matk', '*0.7']]}},
		2: {set = {value = [['caster.matk', '*0.6'], ['caster.matk', '*0.85']]}},
		3: {set = {value = [['caster.matk', '*0.7'], ['caster.matk']]}},
	}}},
	#manacost_mod_<tag> goes by tags: the water spells without the 'water' tag get it here.
	#With Fluid Casting the discount moves to every spell instead
	ebb_flow = {
		ranks = [
			{effects = [_unless_learned('fluid_casting', {manacost_mod_water = -0.1})]},
			{effects = [_unless_learned('fluid_casting', {manacost_mod_water = -0.2})]},
		],
		mods = [
			{skill = 'rejuvenation', rank = 1, append = {tags = 'water'}},
			{skill = 'water_shield', rank = 1, append = {tags = 'water'}},
			{skill = 'clarity', rank = 1, append = {tags = 'water'}},
		],
	},
	ice_lance = {skill = 'ice_lance', skill_ranks = {skill = 'ice_lance', ranks = {
		1: {set = {value = 1.1, combatcooldown = 2}},
		2: {set = {value = 1.25, combatcooldown = 2}},
	}}},
	#the skills that make enemies wet slow them too
	undertow = {mods = _undertow_mods()},
	water_shield = {skill = 'water_shield', skill_ranks = {skill = 'water_shield', ranks = {1: {set = {effects = [_status('stree_t_watershield_30', 4)]}}}}},
	frost_prison = {skill = 'frost_prison', skill_ranks = {skill = 'frost_prison', ranks = {1: {set = {value = 1.1, effects = [_status('freeze', 1, 0.35)]}}}}},
	clarity = {skill = 'clarity', skill_ranks = {skill = 'clarity', ranks = {1: {set = {effects = ['stree_clarity_1']}}}}},
	#lasts as long as the rank's Water Shield
	glacial_shield = {mods = [
		{skill = 'water_shield', rank = 1, op = 'eq', reqs = [_rank('water_shield', 1)], append = {effects = _status('stree_s_glacial_1', 4)}},
		{skill = 'water_shield', rank = 1, op = 'eq', reqs = [_rank('water_shield', 2)], append = {effects = _status('stree_s_glacial_1', 5)}},
		{skill = 'water_shield', rank = 2, op = 'eq', reqs = [_rank('water_shield', 1)], append = {effects = _status('stree_s_glacial_2', 4)}},
		{skill = 'water_shield', rank = 2, op = 'eq', reqs = [_rank('water_shield', 2)], append = {effects = _status('stree_s_glacial_2', 5)}},
	]},
	frostbite = {mods = _frostbite_mods()},
	blizzard = {skill = 'blizzard', skill_ranks = {skill = 'blizzard', ranks = {
		1: {set = {chance = 50, effects = ['e_t_blizzard', _status('freeze', 1, 0.2)]}},
		3: {set = {chance = 70, effects = ['e_t_blizzard', _status('freeze', 1, 0.3)]}},
	}}},
	riptide = {skill = 'riptide', skill_ranks = {skill = 'riptide', ranks = {1: {set = {value = 0.7, combatcooldown = 3}}}}},
	tidal_reach = {mods = [
		{skill = 'rejuvenation', rank = 1, op = 'eq', set = {target_number = 'line'}},
		{skill = 'rejuvenation', rank = 2, op = 'eq', set = {target_number = 'all'}},
		{skill = 'water_shield', rank = 1, op = 'eq', set = {target_number = 'line'}},
		{skill = 'water_shield', rank = 2, op = 'eq', set = {target_number = 'all'}},
	]},
	deep_chill = {ranks = [
		{effects = [_damage_vs(1.15, [_has('wet'), _has('freeze', true)])]},
		{effects = [_damage_vs(1.3, [_has('wet'), _has('freeze', true)])]},
	]},
	hailstorm = {skill = 'hailstorm'},
	#CharacterClass.tree_overflow reads the rank
	overflow = {ranks = [{}, {}, {}]},
	fluid_casting = {ranks = [{effects = [
		_if_rank('ebb_flow', 1, {manacost_mod_spell = -0.1}),
		_if_rank('ebb_flow', 2, {manacost_mod_spell = -0.2}),
	]}]},

	#earth
	earth_shield = {skill = 'earth_shield', skill_ranks = {skill = 'earth_shield', ranks = {
		1: {set = {effects = ['stree_es_1']}},
		2: {set = {effects = ['stree_es_2']}},
	}}},
	stoneskin = {ranks = [{stats = {hpmax = 10}}, {stats = {hpmax = 20}}, {stats = {hpmax = 30}}]},
	stone_spikes = {mods = [
		{skill = 'earth_shield', rank = 1, op = 'eq', append = {effects = Effectdata.rebuild_template({effect = 'stree_s_spikes_15'})}},
		{skill = 'earth_shield', rank = 2, op = 'eq', append = {effects = Effectdata.rebuild_template({effect = 'stree_s_spikes_30'})}},
	]},
	impale = {skill = 'impale', skill_ranks = {skill = 'impale', ranks = {
		1: {set = {value = 0.75, effects = [_status('stree_t_impale_50', 2)]}},
		3: {set = {value = 0.95, effects = [_status('bleed', 1), _status('e_impale', 3)]}},
	}}},
	natures_gift = {explore = 'natures_gift', skill_ranks = {skill = 'natures_gift', ranks = {1: {set = {charges = 2}}}}},
	bedrock = {mods = [
		{skill = 'earth_shield', rank = 1, append = {effects = _remove('shred')}},
		{skill = 'earth_shield', rank = 2, append = {effects = _remove('shatter')}},
		{skill = 'earth_shield', rank = 2, append = {effects = _remove('trap')}},
	]},
	overgrowth = {skill = 'overgrowth', skill_ranks = {skill = 'overgrowth', ranks = {
		1: {set = {value = 0.4, cost = {mp = 7}, effects = [_status('knock_prone', 2, 0.2)]}},
		2: {set = {value = 0.5, cost = {mp = 7}, effects = [_status('knock_prone', 2, 0.25)]}},
		3: {set = {value = 0.6, cost = {mp = 7}, effects = [_status('knock_prone', 2, 0.3)]}},
	}}},
	aftershock = {ranks = [
		{effects = [_damage_vs(1.2, [_construct()], 'earth')]},
		{effects = [_damage_vs(1.4, [_construct()], 'earth')]},
		{effects = [_damage_vs(1.6, [_construct()], 'earth')]},
	]},
	bountiful = {mods = [
		{skill = 'natures_gift', rank = 1, op = 'eq', add = {charges = 2}},
		{skill = 'natures_gift', rank = 2, op = 'eq', add = {charges = 3}},
		{skill = 'natures_gift', rank = 3, op = 'eq', add = {charges = 5}},
	]},
	#the shakes are cast by the combat's autoskill dummy, which has no ranks: eq_setup (cast by the mage)
	#picks the rank's shake instead (Tremor writes the combinations with its ranks)
	earthquake = {
		skill = 'earthquake',
		skill_ranks = {skill = 'earthquake', ranks = {1: {set = {value = 0.3}}}},
		mods = [
			{skill = 'eq_setup', rank = 1, op = 'eq', reqs = [_rank('tremor', 0)], set = {value = {skill = 'stree_quake_1_0', number = 3}}},
			{skill = 'eq_setup', rank = 2, op = 'eq', reqs = [_rank('tremor', 0)], set = {value = {skill = 'stree_quake_2_0', number = 3}}},
		],
	},
	sand_blast = {skill = 'sand_blast', skill_ranks = {skill = 'sand_blast', ranks = {1: {set = {value = 0.5, combatcooldown = 3}}}}},
	teleport = {explore = 'teleport', skill_ranks = {skill = 'teleport', ranks = {
		1: {set = {charges = 1, cost = {mp = 25}}},
		2: {set = {charges = 2, cost = {mp = 20}}},
		3: {set = {charges = 3, cost = {mp = 20}}},
	}}},
	mountain_heart = {
		ranks = [{effects = [_at_fight_start('stree_mountain_heart')]}, {effects = [_at_fight_start('stree_mountain_heart')]}, {effects = [_at_fight_start('stree_mountain_heart')]}],
		mods = [
			{skill = 'stree_mountain_heart', rank = 1, op = 'eq', set = {value = [['caster.matk', '*0.15']]}},
			{skill = 'stree_mountain_heart', rank = 2, op = 'eq', set = {value = [['caster.matk', '*0.25']]}},
		],
	},
	bastion = {mods = [
		{skill = 'earth_shield', rank = 1, op = 'eq', set = {target_number = 'line'}},
		{skill = 'earth_shield', rank = 2, op = 'eq', set = {target_number = 'all'}},
	]},
	tremor = {mods = [
		{skill = 'eq_setup', rank = 1, op = 'eq', reqs = [_rank('earthquake', 1)], set = {value = {skill = 'stree_quake_1_1', number = 3}}},
		{skill = 'eq_setup', rank = 1, op = 'eq', reqs = [_rank('earthquake', 2)], set = {value = {skill = 'stree_quake_2_1', number = 3}}},
		{skill = 'eq_setup', rank = 2, op = 'eq', reqs = [_rank('earthquake', 1)], set = {value = {skill = 'stree_quake_1_2', number = 3}}},
		{skill = 'eq_setup', rank = 2, op = 'eq', reqs = [_rank('earthquake', 2)], set = {value = {skill = 'stree_quake_2_2', number = 3}}},
	]},
	disintegrate = {skill = 'disintegrate'},
	#CharacterClass 'gather_res' reads the rank
	fertile_ground = {ranks = [{}, {}]},

	#air
	wind_blade = {skill = 'wind_blade', skill_ranks = {skill = 'wind_blade', ranks = {1: {set = {value = 0.5}}}}},
	guiding_winds = {ranks = [
		{effects = _wind_buff('stree_s_guiding_1', [1, 2])},
		{effects = _wind_buff('stree_s_guiding_2', [1, 2])},
		{effects = _wind_buff('stree_s_guiding_3', [1, 2])},
	]},
	air_dash = {skill = 'air_dash'},
	lightning = {skill = 'lightning', skill_ranks = {skill = 'lightning', ranks = {1: {set = {value = 1.1, effects = [_status('shock', 2, 0.35)]}}}}},
	air_shield = {skill = 'air_shield', skill_ranks = {skill = 'air_shield', ranks = {2: {set = {target_number = 'line'}}}}},
	haste = {skill = 'haste', skill_ranks = {skill = 'haste', ranks = {1: {set = {effects = [_status('stree_t_haste_15_0', 3)]}}}}},
	wind_whispers = {explore = 'wind_whispers'},
	thunderclap = {skill = 'thunderclap', skill_ranks = {skill = 'thunderclap', ranks = {1: {set = {value = 0.6, combatcooldown = 4}}}}},
	far_whispers = {mods = [{skill = 'wind_whispers', rank = 1, set = {
		cost = {mp = 5},
		effects = [Effectdata.rebuild_template({effect = 'stree_setup_reveal_deep', trigger = variables.TR_EXPLORE_POSTDAMAGE})],
	}}]},
	teasing_winds = {trait = 'teasing_winds'},
	static = {ranks = [
		{effects = [Effectdata.rebuild_skillvalue_template({source = 'air', target_status = 'shock', value = 1.1})]},
		{effects = [Effectdata.rebuild_skillvalue_template({source = 'air', target_status = 'shock', value = 1.2})]},
	]},
	chain_lightning = {skill = 'chain_lightning', skill_ranks = {skill = 'chain_lightning', ranks = {
		1: {set = {value = 0.7, number_rnd_targets = [3, 4]}},
		2: {set = {number_rnd_targets = [4, 5]}},
		3: {set = {value = 0.9}},
	}}},
	tempest = {skill = 'tempest', skill_ranks = {skill = 'tempest', ranks = {1: {set = {value = 1.0}}, 3: {set = {value = 1.4}}}}},
	lightning_reflexes = {ranks = [
		{effects = _wind_buff('stree_s_reflexes_1', [2])},
		{effects = _wind_buff('stree_s_reflexes_2', [2])},
		{effects = _wind_buff('stree_s_reflexes_3', [2])},
	]},
	slipstream = {mods = [
		{skill = 'haste', rank = 1, op = 'eq', reqs = [_rank('haste', 1)], set = {effects = [_status('stree_t_haste_15_10', 3)]}},
		{skill = 'haste', rank = 1, op = 'eq', reqs = [_rank('haste', 2)], set = {effects = [_status('stree_t_haste_25_10', 4)]}},
		{skill = 'haste', rank = 2, op = 'eq', reqs = [_rank('haste', 1)], set = {effects = [_status('stree_t_haste_15_20', 3)]}},
		{skill = 'haste', rank = 2, op = 'eq', reqs = [_rank('haste', 2)], set = {effects = [_status('stree_t_haste_25_20', 4)]}},
	]},
	#the target's air resistance counts only up to the cap against these two
	conductor = {mods = [
		{skill = 'lightning', rank = 1, op = 'eq', set = {resist_cap = 75}},
		{skill = 'lightning', rank = 2, op = 'eq', set = {resist_cap = 50}},
		{skill = 'lightning', rank = 3, op = 'eq', set = {resist_cap = 25}},
		{skill = 'chain_lightning', rank = 1, op = 'eq', set = {resist_cap = 75}},
		{skill = 'chain_lightning', rank = 2, op = 'eq', set = {resist_cap = 50}},
		{skill = 'chain_lightning', rank = 3, op = 'eq', set = {resist_cap = 25}},
	]},
	#which casts count is in _wind_casts; the evasion is for a learner without heavy armor
	wind_avatar = {ranks = [
		{effects = _wind_buff('stree_s_wind_avatar', [1, 2], [{type = 'owner', value = [{code = 'gear_equiped', param = 'geartype', value = 'heavy', check = false}]}])},
		{effects = _wind_buff('stree_s_wind_avatar', [1, 2], [{type = 'owner', value = [{code = 'gear_equiped', param = 'geartype', value = 'heavy', check = false}]}])},
	]},
	gale = {mods = [
		{skill = 'haste', rank = 1, op = 'eq', set = {target_number = 'line'}},
		{skill = 'haste', rank = 2, op = 'eq', set = {target_number = 'all'}},
	]},
	eyeofthestorm = {skill = 'eyeofthestorm', skill_ranks = {skill = 'eyeofthestorm', ranks = {
		1: {set = {value = [['caster.matk', '*0.15']]}},
		2: {set = {value = [['caster.matk', '*0.25']]}},
	}}},

	#light
	healing = {skill = 'healing', skill_ranks = {skill = 'healing', ranks = {
		1: {set = {value = [1.0, 1.0], combatcooldown = 3}},
		3: {set = {value = [1.5, 1.5], effects = ['e_s_heal_setup', _remove('bleed'), _remove('poison')]}},
	}}},
	devotion = {ranks = [{stats = {damage_mod_heal = 0.1}}, {stats = {damage_mod_heal = 0.2}}, {stats = {damage_mod_heal = 0.3}}]},
	smite = {skill = 'smite', skill_ranks = {skill = 'smite', ranks = {1: {set = {value = 0.9}}, 2: {set = {value = 1.05}}}}},
	vigor = {ranks = [{stats = {hp_reg_add_part = 0.33}}, {stats = {hp_reg_add_part = 0.66}}]},
	blessing = {skill = 'blessing', skill_ranks = {skill = 'blessing', ranks = {1: {set = {effects = ['stree_bless_20_0']}}}}},
	luminance = {ranks = [{stats = {damage_mod_light = 0.1}}, {stats = {damage_mod_light = 0.2}}, {stats = {damage_mod_light = 0.3}}]},
	mercy = {ranks = [{effects = [_mercy(1.3)]}, {effects = [_mercy(1.6)]}]},
	resurrect = {skill = 'resurrect', skill_ranks = {skill = 'resurrect', ranks = {1: {set = {value = [['25']], combatcooldown = 3}}}}},
	elemental_protection = {skill = 'elemental_protection', skill_ranks = {skill = 'elemental_protection', ranks = {
		1: {set = {effects = [_status('stree_s_elprotect_15', 2)]}},
	}}},
	pacify = {skill = 'pacify', skill_ranks = {skill = 'pacify', ranks = {1: {set = {value = 1.1, effects = [_status('disarm', 1)]}}}}},
	prayer = {skill = 'prayer_of_light', skill_ranks = {skill = 'prayer_of_light', ranks = {
		1: {set = {value = [0.4], effects = []}},
		2: {set = {value = [0.5], effects = []}},
	}}},
	halo = {mods = _halo_mods()},
	sanctified = {ranks = [
		{effects = [_damage_vs(1.15, [_unholy()])]},
		{effects = [_damage_vs(1.3, [_unholy()])]},
	]},
	#the follow-up raises the fallen with the rank's share of HP
	mass_resurrect = {
		skill = 'mass_resurrect',
		skill_ranks = {skill = 'mass_resurrect', ranks = {
			1: {set = {value = [['target.hpmax', '*0.20']]}},
			2: {set = {value = [['target.hpmax', '*0.40']]}},
		}},
		mods = [
			{skill = 'mass_resurrect_1', rank = 1, op = 'eq', set = {value = [['20']]}},
			{skill = 'mass_resurrect_1', rank = 2, op = 'eq', set = {value = [['40']]}},
		],
	},
	beacon = {ranks = [{effects = _beacon(2, false)}, {effects = _beacon(4, false)}, {effects = _beacon(4, true)}]},
	prismatic_ward = {mods = [
		{skill = 'elemental_protection', rank = 1, op = 'eq', set = {target_number = 'line'}},
		{skill = 'elemental_protection', rank = 2, op = 'eq', set = {target_number = 'all'}},
	]},
	radiance = {skill = 'radiance', skill_ranks = {skill = 'radiance', ranks = {1: {set = {value = 0.7, effects = [
		_status('shatter', 2),
		Effectdata.rebuild_template({trigger = variables.TR_PREHIT, effect = Effectdata.rebuild_remove_effect('hide')}),
	]}}}}},
	refreshing_pulse = {trait = 'refreshing_pulse'},

	#dark
	darkness = {skill = 'darkness', skill_ranks = {skill = 'darkness', ranks = {
		2: {set = {effects = [_status('blind', 2)]}},
		3: {set = {value = 0.9, effects = [_status('blind', 2)]}},
	}}},
	drain_life = {skill = 'drain_life', skill_ranks = {skill = 'drain_life', ranks = {1: {set = {value = 0.5}}, 2: {set = {value = 0.6}}}}},
	shadow_lore = {ranks = [{stats = {damage_mod_dark = 0.1}}, {stats = {damage_mod_dark = 0.2}}, {stats = {damage_mod_dark = 0.3}}]},
	black_tendrils = {skill = 'black_tendrils', skill_ranks = {skill = 'black_tendrils', ranks = {
		1: {set = {value = 0.25}},
		3: {set = {value = 0.35, effects = [_status('e_s_ensnare', 2)]}},
	}}},
	dark_rapture = {trait = 'dark_rapture'},
	malediction = {skill = 'malediction', skill_ranks = {skill = 'malediction', ranks = {
		1: {set = {value = 0.5, effects = [_status('stree_s_cursed_20', 3)]}},
		2: {set = {value = 0.55, effects = [_status('stree_s_cursed_30', 4)]}},
	}}},
	devour_magic = {skill = 'devour_magic', skill_ranks = {skill = 'devour_magic', ranks = {1: {set = {effects = ['stree_devour_1']}}}}},
	#CharacterClass.tree_soul_siphon reads the rank
	soul_siphon = {ranks = [{}, {}]},
	dread = {mods = [
		{skill = 'malediction', rank = 1, op = 'eq', append = {effects = _status('fear', 2, 0.5)}},
		{skill = 'malediction', rank = 2, op = 'eq', append = {effects = _status('fear', 2)}},
	]},
	withering = {ranks = [
		{effects = [Effectdata.rebuild_skillvalue_template({source = 'dark', target_status = 'cursed', value = 1.1})]},
		{effects = [Effectdata.rebuild_skillvalue_template({source = 'dark', target_status = 'cursed', value = 1.2})]},
	]},
	veil = {skill = 'veil', skill_ranks = {skill = 'veil', ranks = {1: {set = {target_number = 'single'}}}}},
	eclipse = {
		ranks = [{effects = ['stree_cull']}, {effects = ['stree_cull']}, {effects = ['stree_cull']}],
		mods = [
			{skill = 'stree_cull_bolt', rank = 1, op = 'eq', set = {value = 0.15}},
			{skill = 'stree_cull_bolt', rank = 2, op = 'eq', set = {value = 0.25}},
		],
	},
	#AI_base reads the rank (a frightened enemy picks the learner last)
	night_terror = {ranks = [{}, {stats = {resist_sleep_set = 100, resist_blind_set = 100}}]},
	dark_harvest = {ranks = [{effects = ['stree_harvest_1']}, {effects = ['stree_harvest_2']}, {effects = ['stree_harvest_3']}]},
	skill_void = {skill = 'skill_void', skill_ranks = {skill = 'skill_void', ranks = {
		1: {set = {value = 1.25}},
		2: {set = {value = 1.4}},
		3: {set = {value = 1.55}},
	}}},

	#mind
	sleep = {
		skill = 'sleep',
		skill_ranks = {skill = 'sleep', ranks = {
			1: {set = {combatcooldown = 4, effects = [_status('sleep', 2)]}},
			3: {set = {cost = {mp = 4}}},
		}},
		ranks = [{}, {}, {effects = ['stree_sleep_echo_on']}],
	},
	focus = {ranks = [{stats = {mpmax_add_part = 0.1}}, {stats = {mpmax_add_part = 0.2}}, {stats = {mpmax_add_part = 0.3}}]},
	mindread = {action = 'mindread'},
	confusion = {skill = 'confusion', skill_ranks = {skill = 'confusion', ranks = {1: {set = {effects = [_status('stree_s_confuse', 1)]}}}}},
	mindblast = {skill = 'mindblast', skill_ranks = {skill = 'mindblast', ranks = {
		1: {set = {value = 0.9}},
		2: {set = {value = 1.0}},
		3: {set = {value = 1.1}},
	}}},
	meditation = {ranks = [{stats = {mp_reg_add_part = 0.1}}, {stats = {mp_reg_add_part = 0.2}}, {stats = {mp_reg_add_part = 0.33}}]},
	influence = {action = 'influence'},
	invigorate = {explore = 'invigorate'},
	mental_static = {ranks = [{effects = ['stree_static_15']}, {effects = ['stree_static_30']}]},
	hardened_grip = {skill = 'hardened_grip', skill_ranks = {skill = 'hardened_grip', ranks = {1: {set = {effects = [_remove('disarm')]}}}}},
	renewed_spirit = {mods = [
		{skill = 'invigorate', rank = 1, op = 'eq', set = {value = [['-2'], ['-2'], ['-2'], ['-2']]}},
		{skill = 'invigorate', rank = 2, op = 'eq', set = {value = [['-3'], ['-3'], ['-3'], ['-3']]}},
	]},
	#TrUpgradesList reads the rank
	silver_tongue = {ranks = [{}, {}]},
	mindshatter = {skill = 'mindshatter', skill_ranks = {skill = 'mindshatter', ranks = {
		1: {set = {value = 1.4, combatcooldown = 4, effects = [_status('stun', 1)]}},
		2: {set = {value = 1.5, combatcooldown = 4, effects = [_status('stun', 2)]}},
		3: {set = {combatcooldown = 4}},
	}}},
	mind_ward = {skill = 'mind_ward', skill_ranks = {skill = 'mind_ward', ranks = {1: {set = {effects = [_status('stree_t_mindward_30', 3)]}}}}},
	stronginfluence = {action = 'stronginfluence'},
	empathic_insight = {trait = 'empathic_insight'},
	#rank 1 is the magic defence it ignores; the wave and its slow ride on the rank trait
	psychobaric = {
		ranks = [{}, {effects = ['stree_psy_on_1']}, {effects = ['stree_psy_on_2']}],
		mods = [{skill = 'mindshatter', rank = 1, set = {mdef_ignore = 0.5}}],
	},
	overmind = {ranks = [
		{stats = {resist_mind = 30, resist_sleep_set = 100, resist_fear_set = 100, resist_disarm_set = 100}},
		{stats = {resist_mind = 30, resist_sleep_set = 100, resist_fear_set = 100, resist_disarm_set = 100, resist_silence_set = 100}},
		{stats = {resist_mind = 30, resist_sleep_set = 100, resist_fear_set = 100, resist_disarm_set = 100, resist_silence_set = 100, resist_normal = 30}},
	]},
	hypnosis = {action = 'mindcontrol'},
}


func _status(effect, turns, chance = 1.0):
	var args = {effect = effect, duration = turns}
	if chance < 1.0:
		args.chance = chance
	return Effectdata.rebuild_template(args)


func _rank(node, rank):
	return {code = 'tree_rank', node = node, operant = 'eq', value = rank}


#takes a status off the skill's target, only when none of `unless` is on it
func _remove(tag, unless = []):
	var args = {effect = Effectdata.rebuild_remove_effect(tag)}
	if !unless.empty():
		args.target_reqs = []
		for other in unless:
			args.target_reqs.push_back({code = 'has_status', status = other, check = false})
	return Effectdata.rebuild_template(args)


func _in_hide(stats):
	return {type = 'simple', conditions = [{code = 'has_status', status = 'hide', check = true}], statchanges = stats}


func _in_back_line(stats):
	return {type = 'simple', conditions = [{code = 'is_in_ranged_zone', check = true}], statchanges = stats}


#--- magic trees ---

func _has(status, orflag = false):
	var res = {code = 'has_status', status = status, check = true}
	if orflag:
		res.orflag = true
	return res


#undead, golems and constructs (Aftershock)
func _construct():
	return {code = 'stat', stat = 'racegroup', value = ['undead', 'golem', 'mech'], operant = 'in'}


#the learner's damage multiplied against targets that pass `reqs`
func _damage_vs(value, reqs, source = ''):
	var args = {value = value, tag = 'damage'}
	if source != '':
		args.source = source
	var res = Effectdata.rebuild_skillvalue_template(args)
	res.conditions.push_back({type = 'target', value = reqs})
	return res


func _unless_learned(node, stats):
	return {type = 'simple', conditions = [{code = 'tree_rank', node = node, operant = 'eq', value = 0}], statchanges = stats}


func _if_rank(node, rank, stats):
	return {type = 'simple', conditions = [_rank(node, rank)], statchanges = stats}


func _at_fight_start(skill):
	return Effectdata.rebuild_autocast({skill = skill, trigger = [variables.TR_COMBAT_S]})


#Blood Boil's effect list for its rank b, Ember Blade rank e and Shared Blaze rank z: Shared Blaze 1 puts the
#same on the caster, Shared Blaze 2 adds fire damage to the status; Ember Blade rides on it for its turns
func _bloodboil(b, e, z):
	var fire = z >= 2
	var status = 'stree_t_bloodboil_%d%s' % [b, '_fire' if fire else '']
	var res = ['stree_bb_%d%s' % [b, '_fire' if fire else '']]
	if b == 2 and !fire:
		status = 'e_t_bloodboil'
		res = ['e_s_bloodboil']
	if z >= 1:
		res.push_back(Effectdata.rebuild_template({effect = status, target = 'caster'}))
	if e >= 1:
		var ember = 'stree_s_ember_%d_%d' % [[20, 35][e - 1], 3 if b == 1 else 4]
		res.push_back(Effectdata.rebuild_template({effect = ember}))
		if z >= 1:
			res.push_back(Effectdata.rebuild_template({effect = ember, target = 'caster'}))
	return res


#each combination belongs to one node: Ember Blade writes those with e > 0, Shared Blaze those with e = 0
func _bloodboil_mods(node):
	var res = []
	for b in [1, 2]:
		for e in [0, 1, 2]:
			for z in [0, 1, 2]:
				if node == 'ember_blade' and e > 0:
					res.push_back({skill = 'bloodboil', rank = e, op = 'eq', reqs = [_rank('bloodboil', b), _rank('shared_blaze', z)], set = {effects = _bloodboil(b, e, z)}})
				elif node == 'shared_blaze' and e == 0 and z > 0:
					res.push_back({skill = 'bloodboil', rank = z, op = 'eq', reqs = [_rank('bloodboil', b), _rank('ember_blade', 0)], set = {effects = _bloodboil(b, e, z)}})
	return res


#goes on with the wet these skills give; a target that resisted the wet loses it at the end of its turn
#(has_status still reads stale right after the wet lands, so it cannot be a condition here)
func _undertow_mods():
	var res = []
	for skill in ['water_edge', 'riptide', 'hailstorm']:
		for rank in [1, 2]:
			res.push_back({skill = skill, rank = rank, op = 'eq', append = {effects = Effectdata.rebuild_template({effect = 'stree_s_undertow_%d' % (rank * 10)})}})
	return res


#Frostbite: +10% freeze chance a rank on top of Frost Prison's and Blizzard's own rank
func _frostbite_mods():
	var res = []
	for f in [1, 2, 3]:
		for r in [1, 2]:
			res.push_back({skill = 'frost_prison', rank = f, op = 'eq', reqs = [_rank('frost_prison', r)],
				set = {effects = [_status('freeze', 1, [0.35, 0.5][r - 1] + 0.1 * f)]}})
		for r in [1, 2, 3]:
			res.push_back({skill = 'blizzard', rank = f, op = 'eq', reqs = [_rank('blizzard', r)],
				set = {effects = ['e_t_blizzard', _status('freeze', 1, [0.2, 0.25, 0.3][r - 1] + 0.1 * f)]}})
	return res


#Guiding Winds family. Casts that count: an air spell; any other spell with Avatar of the Wind; a combat skill
#other than the basic attack with Avatar 2
func _wind_casts():
	var avatar = {code = 'tree_rank', node = 'wind_avatar', operant = 'gte', value = 1}
	var avatar_2 = {code = 'tree_rank', node = 'wind_avatar', operant = 'gte', value = 2}
	#not_final helpers (eq_setup) keep raw values that the damage_type check cannot read
	var spell = [{type = 'skill', value = ['ability_type', 'eq', 'spell']}, {type = 'skill', value = ['tags', 'hasno', 'not_final']}]
	return [
		spell + [{type = 'skill', value = ['damage_type', 'eq', 'air']}],
		spell + [{type = 'skill', value = ['damage_type', 'neq', 'air']}, {type = 'owner', value = [avatar]}],
		[{type = 'skill', value = ['ability_type', 'eq', 'skill']}, {type = 'skill', value = ['tags', 'hasno', 'basic']}, {type = 'owner', value = [avatar_2]}],
	]


#the learner's counting cast puts `status` on it until its next turn (1) or one more (2, Lightning Reflexes)
func _wind_buff(status, durations, extra = []):
	var res = []
	for cast in _wind_casts():
		for turns in durations:
			var reflexes = {code = 'tree_rank', node = 'lightning_reflexes', operant = 'eq' if turns == 1 else 'gte', value = 0 if turns == 1 else 1}
			res.push_back({
				type = 'trigger',
				trigger = [variables.TR_CAST],
				req_skill = true,
				conditions = cast + extra + [{type = 'owner', value = [reflexes]}],
				buffs = [],
				sub_effects = [{type = 'oneshot', target = 'owner', atomic = [{type = 'effect', value = status, override = {duration = turns}}]}],
			})
	return res


#--- Light, Dark, Mind ---

func _unholy():
	return {code = 'stat', stat = 'racegroup', value = ['undead', 'demon'], operant = 'in'}


#Healing Light on an ally below 35% HP
func _mercy(value):
	var res = Effectdata.rebuild_skillvalue_template({value = value})
	res.conditions.push_back({type = 'skill', value = ['skill_code', 'eq', 'healing']})
	res.conditions.push_back({type = 'target', value = [
		{code = 'hp_below', value = 0.35},
		{code = 'stat', stat = 'racegroup', operant = 'neq', value = 'undead'},
	]})
	return res


#Halo writes Blessing's status for each Blessing rank (20 or 35 hit and evasion) with its own damage bonus
func _halo_mods():
	var res = []
	for halo in [1, 2]:
		for blessing in [1, 2]:
			res.push_back({skill = 'blessing', rank = halo, op = 'eq', reqs = [_rank('blessing', blessing)],
				set = {effects = ['stree_bless_%d_%d' % [[20, 35][blessing - 1], halo * 10]]}})
	return res


#Beacon of Light: at the start of a fight the learner gets the Blessing its ranks give, for `turns`;
#with `ward` also its Elemental Protection (the rank 1 one when that node is not learned)
func _beacon(turns, ward):
	var res = []
	for blessing in [1, 2]:
		for halo in [0, 1, 2]:
			var status = 'stree_t_blessing_%d_%d' % [[20, 35][blessing - 1], halo * 10]
			if blessing == 2 and halo == 0:
				status = 'e_t_blessing'
			res.push_back(_fight_start_status(status, turns, [_rank('blessing', blessing), _rank('halo', halo)]))
	if ward:
		res.push_back(_fight_start_status('stree_s_elprotect_15', turns, [{code = 'tree_rank', node = 'elemental_protection', operant = 'lte', value = 1}]))
		res.push_back(_fight_start_status('e_s_elprotect', turns, [_rank('elemental_protection', 2)]))
	return res


func _fight_start_status(status, turns, reqs):
	return {
		type = 'trigger',
		trigger = [variables.TR_COMBAT_S],
		req_skill = false,
		conditions = [{type = 'owner', value = reqs}],
		buffs = [],
		sub_effects = [{type = 'oneshot', target = 'owner', atomic = [{type = 'effect', value = status, override = {duration = turns}}]}],
	}
