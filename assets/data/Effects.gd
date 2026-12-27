extends Node


var effect_nolog = ['commander', 'atkpass', 'atkpass_remove', 'hide', 'default', 'warlock', 'manasiphon', 'thorns', 'vampirism', 'ench_commander', 'spell_mastery', 'flight_upkeep', 'max_stats','sanguine_instinct_listener','environmental_object', 'food','grotus_hit_mark','lost_in_darkness','ts_underwatched','melchor_session','melchor_authority_buff',
	'coal_gnomes_wit_eff','coal_gnomes_wit_bane_eff','coal_bead_watch_eff','coal_kobold_treasure_eff','coal_toxic_salt_eff','coal_ratkin_gift_eff','coal_lit_wick_eff','coal_goblin_invention_eff','coal_assist_watch_eff','coal_dwarf_penance_eff',
	'coal_button_pressed','coal_crumble_used','coal_eruption_lock','coal_spread_lock','coal_recovered','coal_fuse_1','coal_fuse_2','coal_fuse_3',
	'jd_unsilenced','jd_ward','sylas_showstopper_spent',
	'thalendir_flight_deterrence','thalendir_firing_solution','thalendir_unyielding_guard','thalendir_mlady_guard','thalendir_phalanx'] #2add more
#to fix EFFECT TAGS TO TEMPLATE,
#'positive'/'negative' - the widest classification (to most global cleaning like bard2 skill effect)
#'buff'/'debuff' - additional markings for common effect removal effects (like purge) (and maybe add two more for a state effects)
#any other - for additional customisation

var effect_table = {
	e_remove_fa = {
		type = 'trigger',
		trigger = [variables.TR_HIT],
		conditions = [{type = 'skill', value = ['hit_res', 'mask', variables.RES_MISS]}],
		req_skill = true,
		sub_effects = [{
			type = 'oneshot',
			target = 'skill',
			atomic = [{type = 'stat_set', stat = 'follow_up', value = null}]
		}],
		buffs = []
	},
	#maxstat
	e_phy6 = {
		type = 'base',
		stack = 'max_stats',
		descript = '',
		conditions = [{code = 'stat', stat = 'physics_factor', operant = 'gte', value = 6}],
		statchanges = {hp_reg_add_part = 1},
		buffs = [
			{
				icon = "res://assets/images/iconsskills/Authority.png",
				description = tr("PHYSICS_FACTORBONUSDESCRIPT"),
				tags = ['show_in_traits', 'mansion_only']
			},
		]
	},
	e_wit6 = {
		type = 'base',
		stack = 'max_stats',
		descript = '',
		conditions = [{code = 'stat', stat = 'wits_factor', operant = 'gte', value = 6}],
		statchanges = {exp_gain_mod = 0.2},
		buffs = [
			{
				icon = "res://assets/images/iconsskills/Authority.png",
				description = tr("WITS_FACTORBONUSDESCRIPT"),
				tags = ['show_in_traits', 'mansion_only']
			},
		]
	},
	e_charm6 = {
		type = 'base',
		stack = 'max_stats',
		descript = '',
		conditions = [{code = 'stat', stat = 'charm_factor', operant = 'gte', value = 6}],
		statchanges = {mod_service = 0.25, chg_persuasion_max = 1},
		buffs = [
			{
				icon = "res://assets/images/iconsskills/Authority.png",
				description = tr("CHARM_FACTORBONUSDESCRIPT"),
				tags = ['show_in_traits', 'mansion_only']
			},
		]
	},
	e_sex6 = {
		type = 'base',
		stack = 'max_stats',
		descript = '',
		conditions = [{code = 'stat', stat = 'sexuals_factor', operant = 'gte', value = 6}],
		statchanges = {speed = 10},
		buffs = [
			{
				icon = "res://assets/images/iconsskills/Authority.png",
				description = tr("SEXUALS_FACTORBONUSDESCRIPT"),
				tags = ['show_in_traits', 'mansion_only']
			},
		]
	},
	e_auth6 = {
		type = 'base',
		stack = 'max_stats',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'authority_factor', operant = 'gte', value = 6},
			{code = 'is_master', check = false}
			],
		statchanges = {damage_reduction = 15},
		buffs = [
			{
				icon = "res://assets/images/iconsskills/Authority.png",
				description = tr("TIMID_FACTORBONUSDESCRIPT"),
				tags = ['show_in_traits', 'mansion_only']
			},
		]
	},
	e_mag6 = {
		type = 'base',
		stack = 'max_stats',
		descript = '',
		conditions = [{code = 'stat', stat = 'magic_factor', operant = 'gte', value = 6}],
		statchanges = {matk_add_part = 0.1},
		buffs = [
			{
				icon = "res://assets/images/iconsskills/Authority.png",
				description = tr("MAGIC_FACTORBONUSDESCRIPT"),
				tags = ['show_in_traits', 'mansion_only']
			},
		]
	},
	e_tame6 = { #real effect is in trainings, for display only
		type = 'base',
		stack = 'max_stats',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'tame_factor', operant = 'gte', value = 6},
			{code = 'is_master', check = false}
			],
		buffs = [
			{
				icon = "res://assets/images/iconsskills/Authority.png",
				description = tr("TAME_FACTORBONUSDESCRIPT"),
				tags = ['show_in_traits', 'mansion_only']
			},
		]
	},
	
	e_love = {
		type = 'simple',
		descript = '',
		conditions = [{code = 'has_relationship',  value = 'lovers', check = true}],
		statchanges = {mp_reg_add_part = 0.1},
		buffs = [ 
			{
			icon = "res://assets/images/iconstraits/trait_lovers.png",
			description = "TRAITEFFECTLOVERS",
#			relationship_statuses = ['lovers', 'freelovers'],
			tags = ['show_in_traits', 'mansion_only']
		}
		],
		sub_effects = [],
	},
	e_friend = {
		type = 'simple',
		descript = '',
		conditions = [{code = 'has_relationship',  value = 'friends', check = true}],
		statchanges = {hp_reg_add_part = 0.1},
		buffs = [ 
			{
			icon = "res://assets/images/iconstraits/trait_friends.png",
			description = "TRAITEFFECTFRIENDS",
#			relationship_statuses = ['friends'],
			tags = ['show_in_traits', 'mansion_only']
		}
		],
		sub_effects = [],
	},
	e_rival = {
		type = 'simple',
		descript = '',
		conditions = [{code = 'has_relationship',  value = 'rivals', check = true}],
		statchanges = {productivity = 0.05},
		buffs = [ 
			{
			icon = "res://assets/images/iconstraits/trait_rivals.png",
			description = "TRAITEFFECTRIVAL",
#			relationship_statuses = ['rivals'],
			tags = ['show_in_traits', 'mansion_only']
		}
		],
		sub_effects = [],
	},
	e_standing_love_pest = {
		type = 'simple',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'affection', operant = 'gte', value = 50},
			{code = 'stat', stat = 'respect', operant = 'lte', value = -50},
		],
		statchanges = {},
		tags = ['standing_love_pest', 'hide_from_stat_breakdown'],
		buffs = [],
		sub_effects = [],
	},
	e_standing_housemate = {
		type = 'simple',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'affection', operant = 'gt', value = -50},
			{code = 'stat', stat = 'affection', operant = 'lt', value = 50},
			{code = 'stat', stat = 'respect', operant = 'gt', value = -50},
			{code = 'stat', stat = 'respect', operant = 'lt', value = 50},
		],
		statchanges = {hp_reg_add_part = 0.1, mp_reg_add_part = 0.1},
		tags = ['standing_housemate', 'hide_from_stat_breakdown'],
		buffs = [],
		sub_effects = [],
	},
	e_standing_sworn_servant = {
		type = 'simple',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'affection', operant = 'lte', value = -50},
			{code = 'stat', stat = 'respect', operant = 'gte', value = 50},
		],
		statchanges = {productivity = 0.1},
		tags = ['standing_sworn_servant', 'hide_from_stat_breakdown'],
		buffs = [],
		sub_effects = [],
	},
	e_standing_beloved = {
		type = 'simple',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'affection', operant = 'gte', value = 50},
			{code = 'stat', stat = 'respect', operant = 'gte', value = 50},
		],
		statchanges = {},
		tags = ['standing_beloved', 'hide_from_stat_breakdown'],
		buffs = [],
		sub_effects = [],
	},
	
	e_virgin = {
		type = 'simple',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'sex', operant = 'neq', value = 'male'},
			{code = 'stat', stat = 'vaginal_virgin', operant = 'eq', value = true},
			],
		tags = ['virgin'],
		buffs = [{
			icon = "res://assets/images/iconstraits/lotus.png",
			description = "TRAITEFFECTVIRGIN",
			tags = ['show_in_traits', 'mansion_only']
		},],
	},
	
	#The old thrall penalty (Wits -10, EXP -10%, price -75%) is gone with the succubus rework and no longer
	#in core_trait. Kept empty because a save stores core effects by id and reads them back unguarded.
	e_thrall = {
		type = 'simple',
		descript = '',
		conditions = [{code = 'stat', stat = 'thrall_master', value = null, operant = 'neq'}],
		statchanges = {},
		sub_effects = [],
	},
	#personality
	e_person_bold = {
		type = 'simple',
		descript = '',
		conditions = [{code = 'stat', stat = 'personality', operant = 'eq', value = 'bold'}],
		statchanges = {productivity = 0.05},
	},
	e_person_shy = {
		type = 'simple',
		descript = '',
		conditions = [{code = 'stat', stat = 'personality', operant = 'eq', value = 'shy'}],
		statchanges = {},
		tags = ['upkeep_cut'],
	},
	e_person_kind = {
		type = 'simple',
		descript = '',
		conditions = [{code = 'stat', stat = 'personality', operant = 'eq', value = 'kind'}],
		statchanges = {mod_service = 0.1}

	},
	e_person_serious = {
		type = 'simple',
		descript = '',
		conditions = [{code = 'stat', stat = 'personality', operant = 'eq', value = 'serious'}],
		statchanges = {base_task_crit_chance = 0.03},
	},
	#traits
	e_tr_resist = {
		type = 'trigger',
		trigger = [variables.TR_DEF],
		conditions = [
			{type = 'skill', value = ['tags', 'has', 'damage'] },
			{type = 'skill', value = ['ability_type', 'eq', 'spell'] },
			{type = 'random', value = 0.25}
		],
		req_skill = true,
		args = {skill = {obj = 'skill', func = 'eq'}},
		sub_effects = [{
			type = 'oneshot',
			target = 'skill',
			atomic = [{type = 'stat_set', stat = 'hit_res', value = variables.RES_MISS}]
		}],
		buffs = []
	},
	#curses and enchantments
	e_s_nostun = rebuild_stat_bonus('resist_stun_set', 200),
	# i think we need to display those statuses as buffs
	
	#The bed equivalent of e_food_demand: somebody used to better has been put somewhere
	#ordinary. Same shape, same reason - a standing effect gated by its own condition, so
	#there is one source of truth and nothing to apply or remove by hand.
	#A night on the floor. The condition is answered from the snapshot game_res takes at the top
	#of the turn, so the penalty is already on the character while the day's work is counted.
	#The health half of it cannot be said here - hp_reg takes 'add' bonuses after 'mul', so a
	#multiplier of zero does not hold healing down - CharacterClass.hp_regen_allowed does that.
	slept_rough = {
		type = 'base',
		descript = '',
		conditions = [{code = 'slept_rough', check = true}],
		statchanges = {productivity_mul = 0.34, mp_reg_mul = 0},
		tags = ['slept_rough'],
		buffs = [
			{
				icon = "res://assets/images/gui/gui icons/food_hate.png",
				description = "SLEPTROUGH",
				tags = ['mansion_only'],
			}
		],
	},
	sleep_demand_unmet = {
		type = 'base',
		descript = '',
		conditions = [{code = 'sleep_demand', check = false}],
		statchanges = {hpmax_mul = 0.8, exp_gain_mod = -0.2},
		tags = ['sleep_demand_unmet'],
		buffs = [
			{
				icon = "res://assets/images/gui/gui icons/food_hate.png",
				description = "SLEEPDEMANDUNMET",
				tags = ['mansion_only'],
			}
		],
	},
	#Sharing the master's bed. The master sleeps there too, so he is excluded by name -
	#without that he would sit there growing fond of himself.
	room_masters_bed = {
		type = 'base',
		conditions = [
			{code = 'lives_in_room', check = true, value = 'master_bed'},
			{code = 'has_profession', value = 'master', check = false},
			],
		sub_effects = [rebuild_simple_dot(['affection'], [4], variables.TR_TICK),],
	},
	#Granted by the estate having the room at all rather than by anybody living in it, which
	#is what the 'has_room' condition is for - see game_res.has_room_with_tag().
	#No buff icon: the office helps everybody in the house at once, so the picture said the same
	#thing on every portrait in the estate and told the player nothing about the character they
	#were looking at. The room's own card is where a room's doing is read.
	room_office_exp = {
		type = 'base',
		conditions = [{code = 'has_room', check = true, value = 'office'}],
		statchanges = {exp_gain_mod = 0.05},
	},
	#used to be the 'luxury' work rule, a flag the player set per character against a
	#global count of allowed rooms. It is now simply where they sleep.
	work_rule_luxury = {
		type = 'base',
		conditions = [{code = 'lives_in_room', check = true, value = 'luxury'}],
		statchanges = {exp_gain_mod = 0.05, productivity = 0.05},
		sub_effects = [rebuild_simple_dot(['loyalty'], [0.5], variables.TR_DAY),],
	},
	#the extra food itself is handled by ch_food.get_drain(), which burns through 'fed'
	#twice as fast while this rule is on
	work_rule_ration = {
		type = 'simple',
		conditions = [{code = 'workrule', check = true, value = 'ration'}],
		statchanges = {productivity = 0.15},
	},
	work_rule_shifts = {
		type = 'simple',
		conditions = [{code = 'workrule', check = true, value = 'shifts'}],
		statchanges = {productivity = 0.25},
		tags = ['no_working_bonuses'],
	},
	work_rule_constrain = {
		type = 'simple',
		conditions = [{code = 'workrule', check = true, value = 'constrain'}],
		statchanges = {productivity = 0.15},
	},
	work_rule_masturbation = {
		type = 'simple',
		conditions = [{code = 'workrule', check = true, value = 'masturbation'}],
		statchanges = {productivity = -0.1},
	},
	
	e_tr_copy_25 = { 
		type = 'trigger',
		trigger = [variables.TR_CAST],
		reset = [variables.TR_TURN_GET], #mb not, idk how it can be wrong
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['ability_type', 'eq', 'spell']},
			{type = 'random', value = 0.25}
			],
		args = {skill = {obj = 'skill', func = 'eq'}},
		sub_effects = [
			{
				type = 'oneshot',
				target = 'skill',
				atomic = [{type = 'clone'}],
			}
		]
	},
	
	e_s_dayoff = {
		type = 'temp_s',
		stack = 'dayoff',
		duration = 4,
		tick_event = [variables.TR_TICK],
		duration_only_tick = true,
		rem_event = [variables.TR_DEATH],
		tags = ['no_job', 'no_combat'],
		buffs = ['b_dayoff'],
	},
	# Legacy food effects are kept as load-time compatibility templates. Current food
	# logic does not apply them; effects_pool retires saved instances after deserializing
	# them so old saves can migrate to the meal-specific effects below.
	e_food_like = {
		type = 'temp_s',
		stack = 'food',
		tick_event = variables.TR_TICK,
		duration_only_tick = true,
		duration = 4,
		statchanges = {productivity = 0.05, exp_gain_mod = 0.05},
		buffs = [
			{
				icon = "res://assets/images/gui/gui icons/food_love.png",
				description = "TRAITEFFECTFAVFOOD",
				tags = ['mansion_only'],
			}
		],
	},
	e_food_dislike = {
		type = 'temp_s',
		stack = 'food',
		tick_event = variables.TR_TICK,
		duration_only_tick = true,
		duration = 4,
		statchanges = {productivity = -0.1},
		tags = ['food_dislike'],
		buffs = [
			{
				icon = "res://assets/images/gui/gui icons/food_hate.png",
				description = "TRAITEFFECTHATEDFOOD",
				tags = ['mansion_only'],
			}
		],
	},
	#food buffs. 
	e_food_meat = {
		type = 'base',
		stack = 'food',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'fed', operant = 'gt', value = 0},
			{code = 'stat', stat = 'last_meal_type', operant = 'eq', value = 'e_food_meat'},
			],
		statchanges = {hpmax_add_part = 0.03},
		tags = ['food_buff'],
		buffs = [
			{
				icon = "res://assets/images/iconsitems/item_meat.png",
				description = "TRAITEFFECTFOODMEAT",
				tags = ['mansion_only'],
				bonuseffect = 'fed',
			}
		],
	},
	e_food_fish = {
		type = 'base',
		stack = 'food',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'fed', operant = 'gt', value = 0},
			{code = 'stat', stat = 'last_meal_type', operant = 'eq', value = 'e_food_fish'},
			],
		statchanges = {mp_reg_add = 0.5},
		tags = ['food_buff'],
		buffs = [
			{
				icon = "res://assets/images/iconsitems/item_fish.png",
				description = "TRAITEFFECTFOODFISH",
				tags = ['mansion_only'],
				bonuseffect = 'fed',
			}
		],
	},
	e_food_vege = {
		type = 'base',
		stack = 'food',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'fed', operant = 'gt', value = 0},
			{code = 'stat', stat = 'last_meal_type', operant = 'eq', value = 'e_food_vege'},
			],
		statchanges = {exp_gain_mod = 0.01},
		tags = ['food_buff'],
		buffs = [
			{
				icon = "res://assets/images/iconsitems/item_vege.png",
				description = "TRAITEFFECTFOODVEGE",
				tags = ['mansion_only'],
				bonuseffect = 'fed',
			}
		],
	},
	e_food_grain = {
		type = 'base',
		stack = 'food',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'fed', operant = 'gt', value = 0},
			{code = 'stat', stat = 'last_meal_type', operant = 'eq', value = 'e_food_grain'},
			],
		tags = ['food_buff'],
		buffs = [],
	},
	e_food_fishcakes = {
		type = 'base',
		stack = 'food',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'fed', operant = 'gt', value = 0},
			{code = 'stat', stat = 'last_meal_type', operant = 'eq', value = 'e_food_fishcakes'},
			],
		statchanges = {mp_reg_add = 2, matk = 5},
		tags = ['food_buff'],
		buffs = [
			{
				icon = "res://assets/images/iconsitems/item_cake.png",
				description = "TRAITEFFECTFOODFISHCAKES",
				tags = ['mansion_only'],
				bonuseffect = 'fed',
			}
		],
	},
	e_food_meatsoup = {
		type = 'base',
		stack = 'food',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'fed', operant = 'gt', value = 0},
			{code = 'stat', stat = 'last_meal_type', operant = 'eq', value = 'e_food_meatsoup'},
			],
		statchanges = {hpmax_add_part = 0.05, productivity = 0.05},
		tags = ['food_buff'],
		buffs = [
			{
				icon = "res://assets/images/iconsitems/item_soup.png",
				description = "TRAITEFFECTFOODMEATSOUP",
				tags = ['mansion_only'],
				bonuseffect = 'fed',
			}
		],
	},
	e_food_curry = {
		type = 'base',
		stack = 'food',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'fed', operant = 'gt', value = 0},
			{code = 'stat', stat = 'last_meal_type', operant = 'eq', value = 'e_food_curry'},
			],
		statchanges = {atk = 3, matk = 3},
		tags = ['food_buff'],
		buffs = [
			{
				icon = "res://assets/images/iconsitems/item_curry.png",
				description = "TRAITEFFECTFOODCURRY",
				tags = ['mansion_only'],
				bonuseffect = 'fed',
			}
		],
	},
	e_food_vegetable_stirfry = {
		type = 'base',
		stack = 'food',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'fed', operant = 'gt', value = 0},
			{code = 'stat', stat = 'last_meal_type', operant = 'eq', value = 'e_food_vegetable_stirfry'},
			],
		statchanges = {exp_gain_mod = 0.05, armor = 5},
		tags = ['food_buff'],
		buffs = [
			{
				icon = "res://assets/images/iconsitems/item_curry.png",
				description = "TRAITEFFECTFOODVEGETABLESTIRFRY",
				tags = ['mansion_only'],
				bonuseffect = 'fed',
			}
		],
	},
	e_food_roasted_feast = {
		type = 'base',
		stack = 'food',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'fed', operant = 'gt', value = 0},
			{code = 'stat', stat = 'last_meal_type', operant = 'eq', value = 'e_food_roasted_feast'},
			],
		statchanges = {atk = 6, critchance = 3},
		tags = ['food_buff'],
		buffs = [
			{
				icon = "res://assets/images/iconsitems/item_meat.png",
				description = "TRAITEFFECTFOODROASTEDFEAST",
				tags = ['mansion_only'],
				bonuseffect = 'fed',
			}
		],
	},
	e_food_miners_lunch = {
		type = 'base',
		stack = 'food',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'fed', operant = 'gt', value = 0},
			{code = 'stat', stat = 'last_meal_type', operant = 'eq', value = 'e_food_miners_lunch'},
			],
		statchanges = {productivity = 0.1, exp_gain_mod = 0.05},
		tags = ['food_buff'],
		buffs = [
			{
				icon = "res://assets/images/iconsitems/item_bread.png",
				description = "TRAITEFFECTFOODMINERSLUNCH",
				tags = ['mansion_only'],
				bonuseffect = 'fed',
			}
		],
	},
	e_food_fried_salmon = {
		type = 'base',
		stack = 'food',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'fed', operant = 'gt', value = 0},
			{code = 'stat', stat = 'last_meal_type', operant = 'eq', value = 'e_food_fried_salmon'},
			],
		statchanges = {matk = 5, mp_reg_add_part = 0.25},
		tags = ['food_buff'],
		buffs = [
			{
				icon = "res://assets/images/iconsitems/item_friedfish.png",
				description = "TRAITEFFECTFOODFRIEDSALMON",
				tags = ['mansion_only'],
				bonuseffect = 'fed',
			}
		],
	},
	e_food_defenders_meal = {
		type = 'base',
		stack = 'food',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'fed', operant = 'gt', value = 0},
			{code = 'stat', stat = 'last_meal_type', operant = 'eq', value = 'e_food_defenders_meal'},
			],
		statchanges = {hpmax = 15, damage_reduction = 5, counterattacks_max = 1},
		tags = ['food_buff'],
		buffs = [
			{
				icon = "res://assets/images/iconsitems/item_vege.png",
				description = "TRAITEFFECTFOODDEFENDERSMEAL",
				tags = ['mansion_only'],
				bonuseffect = 'fed',
			}
		],
	},
	#the last meal was below what the character demands - lasts until they eat again
	e_food_demand = {
		type = 'base',
		stack = 'food',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'fed', operant = 'gt', value = 0},
			{code = 'stat', stat = 'last_meal_poor', operant = 'eq', value = true},
			],
		statchanges = {productivity = -0.2, exp_gain_mod = -0.2},
		tags = ['food_demand_unmet'],
		buffs = [
			{
				icon = "res://assets/images/gui/gui icons/food_hate.png",
				description = "TRAITEFFECTCHEAPFOOD",
				tags = ['mansion_only'],
				bonuseffect = 'fed',
			}
		],
	},
	#reapplied every turn the character fails to eat
	e_starve = {
		type = 'base',
		stack = 'food',
		descript = '',
		conditions = [
			{code = 'stat', stat = 'starvation', operant = 'eq', value = true},
			],
		statchanges = {hp_reg_mul = 0, mp_reg_mul = 0.5},
		tags = ['starvation'],#['addition_rest_tick'],
		buffs = [
			{
				icon = "res://assets/images/iconsitems/food_old.png",
				description = "TRAITEFFECTSTARVE",
				tags = ['mansion_only'],
			}
		],
	},
	e_injury = { #seems to be not used
		type = 'temp_s',
		stack = 'injury',
		tick_event = variables.TR_TICK,
		duration_only_tick = true,
		duration = 4,
		tags = ['addition_rest_tick', 'injury'],
		statchanges = {hpmax_add_part = -0.2},
		buffs = [
			{#to fix
				icon = "res://assets/images/iconsitems/food_old.png",
				description = "No food has been eaten: Exhaustion does not restore while resting.",
			}
		],
	},
	e_g_injury_delay = {
		type = 'trigger',
		trigger = [variables.TR_COMBAT_F],
		req_skill = false,
		tags = ['on_dead'],
		conditions = [],
		args = {duration = {obj = 'duration', func = 'eq'}}, 
		sub_effects = ['e_grave_injury',
			{
				type = 'oneshot',
				target = 'self',
				execute = 'remove'
			}
		]
	},
	e_grave_injury = {
		type = 'temp_s',
		stack = 'injury',
		tick_event = variables.TR_TICK,
		duration_only_tick = true,
		target = 'owner',
		duration = 'arg',
		sub_effects = [],
		tags = ['addition_rest_tick', 'no_combat', 'on_dead', 'injury'],# need to implement person.has_status('no_combat') check in exploration interface
		statchanges = {productivity = -0.25},
		buffs = [
			{#to fix
				icon = "res://assets/images/iconsskills/icon_blood_explosion.png",
				description = "TRAITEFFECTGRAVEINJ", 
			}
		],
	},
	e_quest_injury = {
		type = 'temp_s',
		stack = 'injury',
		tick_event = variables.TR_TICK,
		duration_only_tick = true,
		target = 'owner',
		duration = 4,
		sub_effects = [],
		tags = ['on_dead', 'injury'],
		statchanges = {hpmax_add_part = -0.3, hitrate = -20},
		buffs = [
			{#to fix
				icon = "res://assets/images/iconsskills/icon_blood_explosion.png",
				description = "TRAITEFFECTINJ", 
			}
		],
	},
	
	e_s_undead = {
		type = 'trigger',
		trigger = [variables.TR_POSTDAMAGE],
		req_skill = true,
		conditions = [],
		args = {target = {obj = 'target', func = 'eq'}},
		sub_effects = [
			{
				type = 'oneshot',
				target = 'target',
				atomic = [{type = 'add_trait', trait = 'undead', mode = 'force'}],
				buffs = [],
				sub_effects = []
			}
		]
	},
	#skills
	e_target_kill = {
		type = 'trigger',
		req_skill = true,
		trigger = [variables.TR_POSTDAMAGE],
		conditions = [],
		sub_effects = [
			{
				type = 'oneshot',
				target = 'target',
				atomic = ['a_self_kill'],
				buffs = [],
				sub_effects = []
			}
		],
		buffs = []
	},
	e_s_regen = {
		target = 'target',
		type = 'temp_s',
		stack = 'regen',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['positive','regen'],
		args = {value = {obj = 'process_value', func = 'eq'}},
		sub_effects = ['e_t_regen'],
		atomic = [],
		buffs = ['b_regen'], 
	},
	e_t_regen = {
		type = 'trigger',
		trigger = [variables.TR_TURN_GET],
		req_skill = false,
		conditions = [],
		args = {value = {obj = 'value', func = 'eq'}},
		sub_effects = [{
				type = 'oneshot',
				target = 'owner',
				args = {value = {obj = 'parent', func = 'arg', arg = 'value'}},
				atomic = ['a_sanctuary_heal'],
			}
		]
	},
	e_s_fireburst = {
		type = 'temp_s',
		target = 'target',
		stack = 'fireburst',
		tick_event = variables.TR_TURN_S,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['debuff', 'negative'],
		statchanges = {hitrate = -20},
		buffs = [
			{
				icon = "res://assets/images/iconsskills/Mindread.png",
				description = "TRAITEFFECTFIREBURST",
			}
		],
	},
	e_s_arrowrain = {
		type = 'temp_s',
		target = 'target',
		stack = 'arrowrain',
		tick_event = variables.TR_TURN_S,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['debuff', 'negative'],
		statchanges = {mdef = -20},
		buffs = [
			{
				icon = "res://assets/images/iconsskills/arrowshower.png",
				description = "TRAITEFFECTARROWRAIN",
			}
		],
	},
	e_s_sstrike = {
		type = 'temp_s',
		target = 'target',
		stack = 'sstrike',
		tick_event = variables.TR_TURN_GET,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['debuff', 'negative'],
		statchanges = {atk = -20, matk = -20},
		buffs = [
			{
				icon = "res://assets/images/iconsskills/Sedate.png",
				description = "TRAITEFFECTSSTRIKE",
			}
		],
	},
	e_t_holy = {
		type = 'temp_s',
		target = 'target',
		stack = 'holydebuff',
		duration = 'arg',
		tick_event = variables.TR_TURN_F,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		tags = ['debuff', 'negative'],
		statchanges = {mdef = -20},
		buffs = [
			{
				icon = "res://assets/images/iconsskills/light_spell_aoe.png",
				description = "TRAITEFFECTHOLY",
			}
		],
	},
	#statuses 
	e_s_taunt = {
		type = 'temp_s',
		target = 'target',
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH, variables.TR_TAUNT_FAIL], #optional remove event
		tick_event = [variables.TR_TURN_F],
		duration = 2,
		stack = 'taunt',
		tags = ['debuff', 'taunt', 'negative', 'taunt_hard'],
		buffs = ['b_taunt'],
		args = {value = {obj = 'caster', func = 'get', arg = 'id'}},
		statchanges = {taunt = ['arg', 'value']},
	},
	e_s_taunt_new = {
		type = 'temp_s',
		target = 'target',
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH, variables.TR_TAUNT_FAIL], #optional remove event
		tick_event = [variables.TR_TURN_F],
		duration = 2,
		stack = 'taunt',
		tags = ['debuff', 'taunt', 'negative', 'taunt_soft'],
		buffs = ['b_taunt'],
		args = {value = {obj = 'caster', func = 'get', arg = 'id'}},
		statchanges = {taunt = ['arg', 'value']},
	},
#	e_t_hide = {
#		type = 'temp_s',
#		target = 'owner',
#		rem_event = [variables.TR_HIT, variables.TR_COMBAT_F, variables.TR_DMG],
#		stack = 'hide',
#		tags = ['buff', 'hide'],
#		atomic = [],
#		buffs = ['b_hide'],
#	},
	e_s_stonewall = {
		type = 'temp_s',
		target = 'caster',
		stack = 'stonewall',
		tick_event = [variables.TR_TURN_GET],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['positive', 'stonewall'],
		statchanges = {damage_reduction = 25},
		buffs = ['b_stonewall'], 
	},
	e_s_lasstand = {
		type = 'temp_s',
		tags = ['buff', 'positive', 'last_stand'],
		target = 'caster',
		tick_event = [variables.TR_TURN_GET],
		rem_event = [variables.TR_COMBAT_F],
		duration = 'arg',
		stack = 'last_stand',
		buffs = ['b_laststand'],
	},
	e_s_burn_new = {
		type = 'temp_s',
		target = 'target',
		stack = 'burn',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['affliction', 'burn'],
		args = {
			mod = {obj = 'caster', func = 'stat', stat = 'burn_mod'},
			mod_2 = {obj = 'target', func = 'stat', stat = 'burn_damage'},
			src = {obj = 'self', func = 'src', src = 'fire'},
			caster_id = {obj = 'caster', func = 'get', arg = 'id'},
		},
		sub_effects = [
			rebuild_status_tick('burn'),
			'e_dot_new',
			{
				type = 'oneshot',
				target = 'owner',
				conditions = [],
				atomic = [{type = 'remove_all_effects', value = 'hide'}],
			},
		],
	},
	e_s_poison_new = {
		type = 'temp_s',
		target = 'target',
		stack = 'poison',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['affliction', 'poison'],
		args = {
			mod = {obj = 'caster', func = 'stat', stat = 'poison_mod'},
			mod_2 = {obj = 'target', func = 'stat', stat = 'poison_damage'},
			src = {obj = 'self', func = 'src', src = 'true'},
			caster_id = {obj = 'caster', func = 'get', arg = 'id'},
		},
		sub_effects = [rebuild_status_tick('poison'), 'e_dot_new'],
	},
	
	e_s_bleed_new = {
		type = 'temp_s',
		target = 'target',
		stack = 'bleed',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['affliction', 'bleed'],
		args = {
			mod = {obj = 'caster', func = 'stat', stat = 'bleed_mod'},
			mod_2 = {obj = 'target', func = 'stat', stat = 'bleed_damage'},
			src = {obj = 'self', func = 'src', src = 'true'},
			caster_id = {obj = 'caster', func = 'get', arg = 'id'},
		},
		sub_effects = [rebuild_status_tick('bleed'), 'e_dot_new'],
	},
	
	e_s_darkflame = {
		type = 'temp_s',
		target = 'target',
		stack = 'darkflame',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['affliction', 'darkflame'],
		args = {
			mod = {obj = 'caster', func = 'stat', stat = 'burn_mod'},
			mod_2 = {obj = 'target', func = 'stat', stat = 'darkflame_damage'},
			src = {obj = 'self', func = 'src', src = 'true'}
		},
		sub_effects = [
			rebuild_remove_effect('burn', 'owner'),
			'e_dot_new'
			],
	},
	e_dot_new = {
		type = 'trigger',
		trigger = [variables.TR_TURN_F],
		req_skill = false,
		conditions = [],
		args = {
			mod = {obj = 'parent', func = 'arg', arg = 'mod'},
			src = {obj = 'parent', func = 'arg', arg = 'src'},
			mod_2 = {obj = 'parent', func = 'arg', arg = 'mod_2'},
			caster_id = {obj = 'parent', func = 'arg', arg = 'caster_id'},
		},
		sub_effects = [{
				type = 'oneshot',
				target = 'owner',
				args = {
					mod = {obj = 'parent', func = 'arg', arg = 'mod'},
					src = {obj = 'parent', func = 'arg', arg = 'src'},
					mod_2 = {obj = 'parent', func = 'arg', arg = 'mod_2'},
					value = {obj = 'owner', func = 'stat', stat = 'hpmax'},
					caster_id = {obj = 'parent', func = 'arg', arg = 'caster_id'},
				},
				#the tick's author counts as the last to hurt it (Wildfire)
				atomic = [{type = 'tree_mark_hit', value = ['parent_args', 'caster_id']}, 'a_dot_new'],
			}
		]
	},
	e_s_shred = {
		type = 'temp_s',
		tags = ['affliction', 'shred'],
		target = 'target',
		stack = 'shred',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		statchanges = {armor_add_part = -0.25},
	},
	e_s_shatter = {
		type = 'temp_s',
		tags = ['affliction', 'shatter'],
		target = 'target',
		stack = 'shatter',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		statchanges = {mdef_add_part = -0.25},
	},
	
	e_s_sleep = {
		type = 'temp_s',
		stack = 'sleep',
		tags = ['affliction', 'disable', 'sleep'],
		target = 'target',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEF_HIT, variables.TR_DEATH],
		duration = 'arg',
		buffs = ['b_sleep'],
	},
	e_s_blind = {
		type = 'temp_s',
		target = 'target',
		stack = 'blind',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['affliction', 'blind'],
		statchanges = {hitrate = -50},
		buffs = ['b_blind'],
	},
	e_s_fear = {
		type = 'temp_s',
		target = 'target',
		stack = 'fear',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		#who frightened it (Night Terror, CharacterClass.is_frightened_by)
		args = {caster_id = {obj = 'caster', func = 'get', arg = 'id'}},
		tags = ['affliction', 'fear'],
		statchanges = {damage_mod_all = -0.25},
		buffs = ['b_fear'],
	},
	e_s_shock = {
		type = 'temp_s',
		target = 'target',
		stack = 'shock',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['affliction', 'shock', 'negative'],
		statchanges = {damage_mod_all = -0.15},
		buffs = ['b_shock'],
	},
	e_s_ensnare = {
		type = 'temp_s',
		tags = ['affliction', 'ensnared'],
		target = 'target',
		stack = 'ensnare',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		statchanges = {evasion = -75},
		buffs = ['b_ensnare'],
		sub_effects = [
			{
				type = 'oneshot',
				target = 'owner',
				conditions = [],
				atomic = [{type = 'remove_all_effects', value = 'hide'}],
			},
		],
	},
	e_s_cursed = {
		type = 'temp_s',
		target = 'target',
		stack = 'cursed',
		tick_event = variables.TR_TURN_F,
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['debuff', 'cursed'],
		statchanges = {resist_fire = -40, resist_earth = -40, resist_water = -40, resist_air = -40, resist_light = -40, resist_dark = -40, resist_mind = -40,},
		buffs = [
			{
				icon = "res://assets/images/iconsskills/icon_elementa_weakness.png",
				description = "TRAITEFFECTCURSE",
				tags = ['combat_only'],
			}
		],
	},
	e_s_confuse = {
		type = 'temp_s',
		target = 'target',
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH, variables.TR_TURN_F],
		stack = 'confuse',
		tags = ['debuff', 'confuse'],
		buffs = ['b_confuse'],
	},
	e_s_stun = {#duration version
		type = 'temp_s',
		target = 'target',
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		tick_event = [variables.TR_TURN_F],
		duration = 'arg',
		stack = 'stun',
		tags = ['debuff', 'stun', 'disable', 'negative'],
		buffs = ['b_stun'],
		sub_effects = [
			{
				type = 'oneshot',
				target = 'owner',
				conditions = [],
				atomic = [{type = 'remove_all_effects', value = 'hide'}],
			},
		],
	},
	e_s_charm = {#parent duration
		type = 'temp_s',
		target = 'target',
		rem_event = [variables.TR_COMBAT_F, variables.TR_DMG],
		tick_event = [variables.TR_TURN_F],
		duration = 'arg',
		stack = 'charm',
		tags = ['debuff', 'charm', 'disable'],
		buffs = ['b_charm_c'],
	},
	e_s_wet = {
		type = 'temp_s',
		target = 'target',
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
#		tick_event = [variables.TR_TURN_F],
		stack = 'wet',
		tags = ['debuff', 'wet', 'negative'],
		buffs = ['b_wet'],
		sub_effects = ['e_t_wet']
	},
	e_t_wet = {
		type = 'trigger',
		trigger = [variables.TR_DEF],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['tags', 'has', 'damage'] },
			{type = 'skill', value = ['damage_type', 'eq', 'air'] },
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]}
		],
		sub_effects = [
			{
				type = 'oneshot',
				target = 'skill',
				conditions = [['damage_type', 'eq', 'air']],
				atomic = [{type = 'stat_mul', stat = 'value', value = 1.5},],
			},
			{
				type = 'oneshot',
				target = 'owner',
				conditions = [{code = 'random', value = 30}],
				atomic = [{type = 'remove_all_effects', value = 'wet'}],
			},
		]
	},
	e_s_freeze = {#parent-duration version
		type = 'temp_s',
		target = 'target',
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEF_HIT, variables.TR_DEATH],
		tick_event = [variables.TR_TURN_F],
		duration = 'arg',
		stack = 'freeze',
		tags = ['debuff', 'freeze', 'disable', 'negative'],
		buffs = ['b_freeze'],
		sub_effects = [
			'e_t_freeze',
			{
				type = 'oneshot',
				target = 'owner',
				conditions = [],
				atomic = [{type = 'remove_all_effects', value = 'hide'}],
			},
		]
	},
	e_t_freeze = {
		type = 'trigger',
		trigger = [variables.TR_DEF],
		req_skill = true,
		conditions = [
			{type = 'skill', value = ['tags', 'has', 'damage'] },
			{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]}
		],
		sub_effects = [
			{
				type = 'oneshot',
				target = 'skill',
				conditions = [['damage_type', 'eq', 'air']],
				atomic = [{type = 'stat_mul', stat = 'value', value = 2.0/1.25}],
			},
			{
				type = 'oneshot',
				target = 'skill',
				conditions = [['damage_type', 'eq', 'fire']],
				atomic = [{type = 'stat_mul', stat = 'value', value = 0.5/1.25}],
			},
			{
				type = 'oneshot',
				target = 'skill',
				atomic = [{type = 'stat_mul', stat = 'value', value = 1.25}],
			},
			{
				type = 'oneshot',
				target = 'owner',
				atomic = [{type = 'remove_all_effects', value = 'freeze'}],
			},
		]
	},
	e_s_disarm = {#duration version
		type = 'temp_s',
		target = 'target',
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		tick_event = [variables.TR_TURN_F],
		duration = 'arg',
		stack = 'disarm',
		tags = ['debuff', 'disarm'],
		buffs = ['b_disarm'],
	},
	e_s_silence = {#duration version
		type = 'temp_s',
		target = 'target',
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		tick_event = [variables.TR_TURN_F],
		duration = 'arg',
		stack = 'silence',
		tags = ['debuff', 'silence'],
		buffs = ['b_silence'],
	},
	e_s_growl = {
		type = 'temp_s',
		target = 'target',
		stack = 'growl',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['affliction'],
		statchanges = {speed = -20, evasion = -20},
		buffs = ['b_growl'],
	},
	e_s_rejuvenation = {
		type = 'temp_s',
		target = 'target',
		stack = 'rejuvenation',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['positive'],
		sub_effects = ['e_t_rejuvenation'],
		buffs = ['b_regen'],
	},
	e_t_rejuvenation = {
		type = 'trigger',
		trigger = [variables.TR_TURN_GET],
		req_skill = false,
		conditions = [],
		args = {},
		sub_effects = [
			{
				type = 'oneshot',
				target = 'owner',
				args = {base = {obj = 'owner', func = 'stat', stat = 'hpmax'}},
				atomic = [{type = 'heal', value = [['parent_args', 'base'], '*', 0.15]},],
			},
		]
	},
	e_s_mward = {
		type = 'temp_s',
		target = 'target',
		stack = 'magicward',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 4,
		tags = ['positive', 'buff'],
		statchanges = {atk_add_part = 0.25, mdef = 40},
		buffs = ['b_magicward'],
	},
	e_s_mward2 = {
		type = 'temp_s',
		target = 'target',
		stack = 'magicward',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 2,
		tags = ['positive', 'buff'],
		statchanges = {atk_add_part = 0.25, mdef = 40},
		buffs = ['b_magicward'],
	},
	e_s_slam = {
		type = 'temp_s',
		target = 'target',
		stack = 'slam',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		duration = 'arg',
		tags = ['negative'],
		statchanges = {resist_heal_set = 100},
		buffs = ['b_slam'],
	},
	e_s_takeposition = {
		type = 'temp_s',
		duration = 2,
		target = 'target',
		stack = 'takeposition',
		tick_event = [variables.TR_TURN_F],
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		statchanges = {damage_mod_all = 0.2, armorpenetration = 50},
		sub_effects = [],
		buffs = [{
			icon = "res://assets/images/iconsskills/takeposition.png",
			description = "TRAITEFFECTPOSITIONTAKEN",
		}]
	},
	#items
	e_i_shackles = rebuild_simple_dot(['loyalty'], [1], variables.TR_DAY),
	e_i_handcuffs = rebuild_simple_dot(['loyalty'], [0.5], variables.TR_DAY),
	e_i_collar = rebuild_simple_dot(['loyalty'], [5], variables.TR_DAY),
	e_i_pet_suit_bonus = {
		type = 'simple',
		conditions = [{code = 'has_profession', profession = 'pet', check = true}],
		descript = "TRAITEFFECTPETSUIT",
		statchanges = {charm_bonus = 10},
	},
	e_i_anal = {
		type = 'simple',
		conditions = [{code = 'trait', trait = 'anal', check = true}],
		descript = "TRAITEFFECTANAL",
		statchanges = {lusttick_add_part = 0.15},
	},
	e_handcuffs_effect = {
		type = 'trigger',
		conditions = [],
		trigger = [variables.TR_DAY],
		descript = "TRAITEFFECTHANDCUFFS",
		req_skill = false,
		sub_effects = [
			{
				type = 'oneshot',
				target = 'owner',
				args = {index = {obj = 'self', func = 'src', src = 1}, value = {obj = 'self', func = 'src', src = 10},},
				atomic = ['a_add_counter_args'],
			},
			{
				type = 'oneshot',
				target = 'owner',
				conditions = [
					{code = 'stat_index', stat = 'counters', index = 1, operant = 'gte', value = 100},
					{code = 'trait', trait = 'submissive', check = false},
				],
				atomic = [{type = 'add_sex_trait', trait = 'submissive'}],
			},
		],
		buffs = []
	},
	e_anal_trait_counter = {
		type = 'trigger',
		conditions = [],
		trigger = [variables.TR_DAY],
		descript = "TRAITEFFECTANALCOUNT",
		req_skill = false,
		args = {factor = {dynamic = true, obj = 'owner', func = 'stat', stat = 'sexuals_factor'}},
		sub_effects = [
			{
				type = 'oneshot',
				target = 'owner',
				args = {factor = {obj = 'factor', func = 'eq'}, mod = {obj = 'self', func = 'src', src = 12}},
				atomic = [
					{type = 'add_counter', index = 2, value = [['parent_args', 'factor'],'*',['parent_args', 'mod']]}
				],
			},
			{
				type = 'oneshot',
				target = 'owner',
				conditions = [
					{code = 'stat_index', stat = 'counters', index = 2, operant = 'gte', value = 100},
					{code = 'trait', trait = 'anal', check = false},
				],
				atomic = [{type = 'add_sex_trait', trait = 'anal'}],
			},
		],
	},
	e_res = {
		type = 'oneshot',
		target = 'target',
		args = {mod = {obj = 'process_value', func = 'eq'}},
		atomic = ['a_res'],
	},
	#temp items
	e_tail_plug_bonus = {
		type = 'simple',
		tags = ['recheck_item'],
		conditions = [{code = 'gear_equiped', value = 'pet_suit', check = true}],
		statchanges = {charm_bonus = 10},
		descript = "TRAITEFFECTTAILPLUGBONUS",
	},
	#core
	satisfaction_1 = {
		type = 'temp_s',
		target = 'target',
		stack = "satisfaction",
		tick_event = variables.TR_TICK,
		duration_only_tick = true,
		duration = 6,
		statchanges = {productivity = 0.1},
		buffs = [
			{
				icon = "res://assets/images/iconsskills/Reward_with_sex 3.png",
				description = "TRAITEFFECTSATISFIED",
				tags = ['mansion_only'],
			}
		],
	},
	satisfaction_2 = {
		type = 'temp_s',
		target = 'target',
		stack = "satisfaction",
		tick_event = variables.TR_TICK,
		duration_only_tick = true,
		duration = 6,
		statchanges = {productivity = 0.2},
		buffs = [
			{
				icon = "res://assets/images/iconsskills/Reward_with_sex 3.png",
				description = "TRAITEFFECTSATISFIED2",
				tags = ['mansion_only'],
			}
		],
	},
	
	celena_bless = {
		type = 'temp_s',
		duration = 2,
		stack = 'celena_bless',
		tick_event = [variables.TR_TICK],
		duration_only_tick = true,
		statchanges = {damage_reduction = 30},
		sub_effects = [{
				type = 'oneshot',
				atomic = [{type = 'remove_all_effects', value = 'injury'}],
			},],
		buffs = [{
			icon = "res://assets/images/iconsskills/icon_protective_shell.png",
			description = "TRAITEFFECTCELENABLESS",
		}]
	},
	freya_bless = {
		type = 'temp_s',
		duration = 4,
		stack = 'freya_bless',
		tick_event = [variables.TR_TICK],
		duration_only_tick = true,
		statchanges = {armorpenetration = 30, hitrate = 25},
		buffs = [{
			icon = "res://assets/images/iconsskills/heavyshot.png",
			description = "TRAITEFFECTFREYABLESS",
		}]
	},
	celena_curse = {
		type = 'temp_s',
		duration = 4,
		stack = 'celena_curse',
		tick_event = [variables.TR_TICK],
		duration_only_tick = true,
		statchanges = {hpmax_mul = 0.5},
		buffs = [{
			icon = "res://assets/images/iconsskills/BloodMagic.png",
			description = "TRAITEFFECTCELENACURSE",
		}]
	},
	hybris_curse = {
		type = 'temp_s',
		duration = 4,
		stack = 'hybris_curse',
		tick_event = [variables.TR_TICK],
		duration_only_tick = true,
		statchanges = {armor_mul = 0.5},
		buffs = [{
			icon = "res://assets/images/iconsskills/Acid-spit.png",
			description = "TRAITEFFECTHYBRISCURSE",
		}]
	},
	freya_curse = {
		type = 'temp_s',
		duration = 8,
		stack = 'freya_curse',
		tick_event = [variables.TR_TICK],
		duration_only_tick = true,
		statchanges = {evasion = -50, hitrate = -50},
		buffs = [{
			icon = "res://assets/images/iconsskills/BloodMagic.png",
			description = "TRAITEFFECTFREYACURSE",
		}]
	},
	e_coffin_bless = {
		type = 'temp_s',
		stack = 'coffin_bless',
		tick_event = variables.TR_TICK,
		duration_only_tick = true,
		duration = 2,
		statchanges = {exp_gain_mod = 0.2},
		buffs = [
			{
				icon = "res://assets/images/iconsskills/icon_mirror_image.png",
				description = "EFFECTCOFFIBLESS",
				tags = [],
			}
		],
	},
	e_pregnancy = {
		type = 'simple',
		tags = ['pregnant'],
		statchanges = {speed = -10, physics_bonus = -20},
		conditions = [
			{code = 'stat', stat = 'pregnancy_duration', operant = 'lte', value = variables.pregduration * 2 / 3},
			{code = 'stat', stat = 'pregnancy_duration', operant = 'gt', value = variables.pregduration / 3},
			{code = 'has_status', status = 'breeder', check = false}
		],
		buffs = [{
			icon = "res://assets/images/iconsskills/preg_icon1.png",
			description = "TRAITEFFECTISPREGNANT",
		}]
	},
	e_pregnancy1 = {
		type = 'simple',
		tags = ['pregnant', 'heavy_pregnant'],
		conditions = [
			{code = 'stat', stat = 'pregnancy_duration', operant = 'lte', value = variables.pregduration / 3},
			{code = 'stat', stat = 'pregnancy_duration', operant = 'gt', value = 0},
			{code = 'has_status', status = 'breeder', check = false}
		],
		statchanges = {speed = -20, physics_bonus = -40},
		buffs = [{
			icon = "res://assets/images/iconsskills/preg_icon2.png",
			description = "TRAITEFFECTISPREGNANT2",
		}]
	},
	e_pregnancy_breeder = {
		type = 'simple',
		tags = ['pregnant'],
		statchanges = {speed = -10, physics_bonus = -20},
		conditions = [
			{code = 'stat', stat = 'pregnancy_duration', operant = 'lte', value = variables.pregduration / 3},
			{code = 'stat', stat = 'pregnancy_duration', operant = 'gt', value = 0},
			{code = 'has_status', status = 'breeder', check = true}
		],
		buffs = [{
			icon = "res://assets/images/iconsskills/preg_icon1.png",
			description = "TRAITEFFECTISPREGNANT",
		}]
	},
	e_brand = rebuild_simple_dot(['loyalty'], [0.5], variables.TR_DAY),
	e_mkup = {
		type = 'simple',
		statchanges = {charm_bonus = 10},
	},
	e_tlust1 = {
		type = 'simple',
		statchanges = {lusttick_add_part = 0.1},
	},
	e_tlust2 = {
		type = 'simple',
		statchanges = {lusttick_add_part = 0.2},
	},
	e_thpr = {
		type = 'simple',
		statchanges = {hp_reg_add_part = 0.2},
	},
	e_tmpr = {
		type = 'simple',
		statchanges = {mp_reg_add_part = 0.1},
	},
	e_trib1 = {
		type = 'simple',
		statchanges = {physics_bonus = 3},
	},
	e_trib2 = {
		type = 'simple',
		statchanges = {hpmax_add = 5},
	},
	
	e_instant = {
		type = 'oneshot',
		target = 'skill',
		atomic = [{type = 'setup_instant'}],
	},
	
	e_no_fame = {
		type = 'simple',
		tags = ['no_fame'],
	},
	
	e_tr_metabolism = {
		type = 'trigger',
		trigger = [variables.TR_TURN_GET],
		req_skill = false,
		sub_effects = [
			{
				type = 'oneshot',
				target = 'owner',
				args = {value = {obj = 'owner', func = 'stat', stat = 'hp_reg'}},
				atomic = [
					{type = 'heal', value = ['parent_args', 'value']},
					],
			},
		]
	},
	#Troll Blood III: a twentieth of the body grows back at the start of every turn
	e_tr_troll_blood = {
		type = 'trigger',
		trigger = [variables.TR_TURN_GET],
		req_skill = false,
		sub_effects = [
			{
				type = 'oneshot',
				target = 'owner',
				args = {value = {obj = 'owner', func = 'stat', stat = 'hpmax'}},
				atomic = [
					{type = 'heal', value = [['parent_args', 'value'], '*', 0.05]},
					],
			},
		]
	},
	mark_for_escape = {
		type = 'temp_s',
		target = 'target',
		rem_event = [variables.TR_COMBAT_F, variables.TR_DEATH],
		conditions = [],
		buffs = [],
		statchanges = {},
		tags = ['mark_for_escape'],
	},
};

var atomic = {
	a_remove_buff = {type = 'remove_effect', value = 'buff'},
	a_self_kill = {type = 'kill'},
	a_add_counter_args = {type = 'add_counter', index = ['parent_args', 'index'], value = ['parent_args', 'value']},
	
	a_dot_new = {type = 'damage', source = ['parent_args', 'src'], value = [['parent_args', 'value'], '*', ['parent_args', 'mod'], '*', ['parent_args', 'mod_2'],]},
	a_damage_new = {type = 'damage', source = ['parent_args', 'src'], value = [['parent_args', 'value'], '*', ['parent_args', 'mod'],]},
	a_damage_simple = {type = 'damage', source = ['parent_args', 'src'], value = [['parent_args', 'value']]},
#	a_burn_new = {type = 'damage', source = 'fire', value = [['parent_args', 'value'], '*', ['parent_args', 'mod'], '*', ['parent_args', 'mod_2'],]},
#	a_darkflame = {type = 'damage', source = 'true', value = [['parent_args', 0], '*', ['parent_args', 1], '*', ['parent_args', 2],]},
#	a_poison_new = {type = 'damage', source = 'true', value = [['parent_args', 0], '*', ['parent_args', 1], '*', ['parent_args', 2],]},
#	a_bleed_new = {type = 'damage', source = 'true', value = [['parent_args', 0], '*', ['parent_args', 1], '*', ['parent_args', 2],]},
	a_sanctuary_heal = {type = 'heal', value = ['parent_args', 'value']},
	a_res = {type = 'resurrect', value = ['parent_args', 'mod']},
	a_manasiphon = {type = 'mana', value = ['parent_args', 'amount']},
	a_status_tick_burn = {type = 'sfx', value = 'status_tick', params = {status = 'burn'}},
	a_status_tick_poison = {type = 'sfx', value = 'status_tick', params = {status = 'poison'}},
	a_status_tick_bleed = {type = 'sfx', value = 'status_tick', params = {status = 'bleed'}},
};


var stacks = {
	default = {
		type = 'stack',
	}, #transparent buffs
	max_stats = {
		type = 'stack', 
		buff = 'b_factor_maxed'
	}, #unified buff
	dayoff = {}, #stack 1
	food = {
		type = 'stack',
	}, #transparent buffs
	coffin_bless = {}, #stack 1
	injury = {
		type = 'stack_c',
		stack = 1,
	},
	regen = {}, #stack 1
	fireburst = {}, #stack 1
	arrowrain = {}, #stack 1
	sstrike = {}, #stack 1
	blind = {}, #stack 1
	fear = {}, #stack 1
	shock = {}, #stack 1
	stun = {
		type = 'stack_a',
		stack = 1,
	}, #stack 1
	charm = {}, #stack 1
	wet = {}, #stack 1
	freeze = {}, #stack 1
	disarm = {}, #stack 1
	silence = {}, #stack 1
	growl = {}, #stack 1
	slam = {}, #stack 1
	confuse = {}, #stack 1
	cursed = {
		type = 'stack_a',
		stack = 1,
	}, #stack 1 merge dur
	holydebuff = {}, #stack 1
	taunt = {}, #stack 1
	hide = {}, #stack 1
	satisfaction = {}, #stack 1
	celena_bless = {}, #stack 1
	celena_curse = {}, #stack 1
	freya_bless = {}, #stack 1
	freya_curse = {}, #stack 1
	hybris_curse = {}, #stack 1
	stonewall = {}, #stack 1
	last_stand = {}, #stack 1
	rejuvenation = {}, #stack 1
	magicward = {}, #stack 1
	takeposition = {}, #stack 1
	burn = {
		type = 'stack_s',
		stack = 1,
		buff = 'b_burn'
	}, #stack 1, add dur
	bleed = {
		type = 'stack_s',
		stack = 1,
		buff = 'b_bleed'
	}, #stack 1, add dur
	poison = {
		type = 'stack_s',
		stack = 1,
		buff = 'b_poison'
	}, #stack 1, add dur
	darkflame = {
		type = 'stack_s',
		stack = 1,
		buff = 'b_darkflame'
	}, #stack 1, add dur
	shred = {
		type = 'stack_a',
		stack = 2,
		buff = 'b_shred'
	}, #stack 2, merge dur
	shatter = {
		type = 'stack_a',
		stack = 2,
		buff = 'b_shatter'
	}, #stack 2, merge dur
	sleep = {
		type = 'stack_a',
		stack = 1,
	}, 
	ensnare = {
		type = 'stack_a',
		stack = 1,
	}, 

}

#needs filling
var buffs = {
	#new part
	#icons are defined by path or by name in images.icons, do not load images here!
	b_stun = {
		icon = "res://assets/images/traits/experience.png", #?? mb to fix
		description = "BUFFDESCRIPTSTUN",
	},
	b_charm_c = {
		icon = "res://assets/images/iconsskills/Charm.png", #?? mb to fix
		description = "BUFFDESCRIPTCHARM2",
	},
	b_mirror = {
		icon = "res://assets/images/traits/hitrate.png",
		description = "BUFFDESCRIPTMIRROR",
	},
	b_taunt= {
		icon = "res://assets/images/traits/hitrate.png",
		description = "BUFFDESCRIPTTAUNT",
	},
	b_silence = {
		icon = "res://assets/images/iconsskills/Seduce.png",
		description = "BUFFDESCRIPTSILENCE",
	},
	b_wet = {
		icon = "res://assets/images/iconsskills/Barrier.png",
		description = "BUFFDESCRIPTWET", 
	},
	b_freeze = {
		icon = "res://assets/images/iconsskills/freeze.png",
		description = "BUFFDESCRIPTFROZEN", 
	},
	b_disarm = {
		icon = "res://assets/images/iconsskills/Shackle.png",
		description = "BUFFDESCRIPTDISARM",
	},
	b_regen = {
		icon = "res://assets/images/iconsskills/lesserheal.png",
		description = "BUFFDESCRIPTREGEN",
	},
	b_stonewall = {
		icon = "res://assets/images/iconsskills/icon_endure.png",
		description = "BUFFDESCRIPTSTONEWALL",
		tags = ['combat_only']
	},
	b_laststand = {
		icon = "res://assets/images/iconsskills/skill_last_stand.png",
		description = "BUFFDESCRIPTLASTSTAND",
		tags = ['combat_only']
	},
	b_burn = {
		icon = "res://assets/images/iconsskills/firebolt.png",
		description = "BUFFDESCRIPTBURNING",
	},
	b_darkflame = {
		icon = "res://assets/images/iconsskills/dark flame.png",
		description = "BUFFDESCRIPTDARKFLAME",
	},
	b_poison = {
		icon = "res://assets/images/iconsskills/skill_dip_poison.png",
		description = "BUFFDESCRIPTPOISON",
	},
	b_bleed = {
		icon = "res://assets/images/iconsskills/icon_blood_explosion.png",
		description = "BUFFDESCRIPTBLEEDING",
	},
	b_confuse = {
		icon = "res://assets/images/iconsskills/Sedate.png",
		description = "BUFFDESCRIPTCONFUSE",
	},
	b_command = {
		icon = "res://assets/images/iconsskills/Authority.png", 
		description = "BUFFDESCRIPTCOMMANDBONUS",
		tags = ['combat_only']
	},
	b_shred = {
		icon = "res://assets/images/iconsskills/Acid-spit.png",
		description = "BUFFDESCRIPTSHRED",
		tags = ['combat_only']
	},
	b_shatter = {
		icon = "res://assets/images/iconsskills/icon_elemental_protection.png",
		description = "BUFFDESCRIPTSHATTER",
		tags = ['combat_only']
	},
	
	b_sleep = {
		icon = "res://assets/images/iconsskills/Sedate.png",
		description = "BUFFDESCRIPTSLEEP",
		tags = ['combat_only']
	},
	b_blind = {
		icon = "res://assets/images/iconsskills/Sedate.png",
		description = "BUFFDESCRIPTBLIND",
		tags = ['combat_only']
	},
	b_fear = {
		icon = "res://assets/images/iconsskills/Fear.png",
		description = "BUFFDESCRIPTFEAR",
		tags = ['combat_only']
	},
	b_shock = {
		icon = "res://assets/images/iconsskills/Innervate.png",
		description = "BUFFDESCRIPTSHOCK",
		tags = ['combat_only']
	},
	b_ensnare = {
		icon = "res://assets/images/iconsskills/skill_ensnare.png",
		description = "BUFFDESCRIPTENSNARE",
		tags = ['combat_only']
	},
	b_growl = {
		icon = "res://assets/images/iconsskills/Sedate.png",
		description = "BUFFDESCRIPTGROWL",
		tags = ['combat_only']
	},
	
	b_magicward = {
		icon = "res://assets/images/iconsskills/Sedate.png",
		description = "BUFFDESCRIPTMAGICWARD",
		tags = ['combat_only']
	},
	b_slam = {
		icon = "res://assets/images/iconsskills/Sedate.png",
		description = "BUFFDESCRIPTSLAM",
		tags = ['combat_only']
	},
	
	b_atkpass = {
		icon = "res://assets/images/iconsskills/Sedate.png",
		description = "BUFFDESCRIPTATKPAS",
		tags = ['combat_only']
	},
	b_atkpass_src = {
		icon = "res://assets/images/iconsskills/Sedate.png",
		description = "BUFFDESCRIPTATTACKPASSSRC",
		tags = ['combat_only']
	},
	b_factor_maxed = {
		icon = "res://assets/images/iconsskills/Authority.png",
		description = "mfactor",
		tags = ['show_in_traits', 'mansion_only', 'unified_desc']
	},
	b_bold = {
		icon = "res://assets/images/iconsenchants/curse_mono_100.png",
		description = "BUFFDESCRIPTBOLD",
	},
	b_kind = {
		icon = "res://assets/images/iconsenchants/curse_mono_100.png",
		description = "BUFFDESCRIPTKIND",
	},
	b_shy = {
		icon = "res://assets/images/iconsenchants/curse_mono_100.png",
		description = "BUFFDESCRIPTSHY",
	},
	b_serious = {
		icon = "res://assets/images/iconsenchants/curse_mono_100.png",
		description = "BUFFDESCRIPTSERIOUS",
	},
	b_dayoff = {
		icon = "res://assets/images/iconsenchants/curse_mono_100.png",
		description = "",
		tags = ['mansion_only']
	},
	b_hide = {
		icon = "res://assets/images/iconsskills/icon_eyes.png",
		description = "TRAITEFFECTHIDE",
	},

};

var status_desc = {
	bleed = {
		text = "STATUSDESC_BLEED",
		icon = "res://assets/images/iconsskills/icon_blood_explosion.png"
	},
	poison = {
		text = "STATUSDESC_POISON",
		icon = "res://assets/images/iconsskills/skill_dip_poison.png"
	},
	burn = {
		text = "STATUSDESC_BURN",
		icon = "res://assets/images/iconsskills/firebolt.png",
	},
	shred = {
		text = "STATUSDESC_SHRED",
		icon = "res://assets/images/iconsskills/Acid-spit.png",
	},
	fear = {
		text = "STATUSDESC_FEAR",
		icon = "res://assets/images/iconsskills/Fear.png",
	},
	taunt = {
		text = "STATUSDESC_TAUNT",
		icon = "res://assets/images/traits/hitrate.png",
	},
	provoke = {
		text = "STATUSDESC_PROVOKE",
		icon = "res://assets/images/iconsskills/taunt.png"
	},
	disarm = {
		text = "STATUSDESC_DISARM",
		icon = "res://assets/images/iconsskills/Shackle.png",
	},
	silence = {
		text = "STATUSDESC_SILENCE",
		icon = "res://assets/images/iconsskills/Seduce.png",
	},
	stonewall = {
		text = "STATUSDESC_FORTIFIED",
		icon = "res://assets/images/iconsskills/icon_endure.png",
	},
#	e_t_hide = "STATUSDESC_HIDE",#this is a trait. Need it?
	hide = {
		text = "STATUSDESC_HIDE",
		icon = "res://assets/images/iconsskills/icon_eyes.png",
	},
	ensnare = {
		text = "STATUSDESC_ENSNARED",
		icon = "res://assets/images/iconsskills/skill_ensnare.png",
	},
	marked = {
		text = "STATUSDESC_MARKED",
		icon = "res://assets/images/iconsskills/Command.png"
	},
	wet = {
		text = "STATUSDESC_WET",
		icon = "res://assets/images/iconsskills/Barrier.png",
	},
	freeze = {
		text = "STATUSDESC_FREEZE",
		icon = "res://assets/images/iconsskills/Barrier.png",
	},
	shock = {
		text = "STATUSDESC_SHOCK",
		icon = "res://assets/images/iconsskills/Innervate.png",
	},
	blind = {
		text = "STATUSDESC_BLIND",
		icon = "res://assets/images/iconsskills/Sedate.png"
	},
	cursed = {
		text = "STATUSDESC_CURSED",
		icon = "res://assets/images/iconsskills/icon_elementa_weakness.png"
	},
	stun = {
		text = "STATUSDESC_STUN",
		icon = "res://assets/images/traits/experience.png"
	},
	shatter = {
		text = "STATUSDESC_SHATTER",
		icon = "res://assets/images/iconsskills/icon_elemental_protection.png"
	},
	#skill tree copies of the statuses above, with their own numbers
	stree_shred_one = {
		text = "STATUSDESC_STREE_SHRED_ONE",
		icon = "res://assets/images/iconsskills/Acid-spit.png",
	},
	stree_fortified_15 = {
		text = "STATUSDESC_STREE_FORTIFIED_15",
		icon = "res://assets/images/iconsskills/icon_endure.png",
	},
	stree_fortified_20 = {
		text = "STATUSDESC_STREE_FORTIFIED_20",
		icon = "res://assets/images/iconsskills/icon_endure.png",
	},
	stree_hide = {
		text = "STATUSDESC_STREE_HIDE",
		icon = "res://assets/images/iconsskills/icon_eyes.png",
	},
	stree_marked_10 = {
		text = "STATUSDESC_STREE_MARKED_10",
		icon = "res://assets/images/iconsskills/Command.png"
	},
	stree_cursed_20 = {
		text = "STATUSDESC_STREE_CURSED_20",
		icon = "res://assets/images/iconsskills/icon_elementa_weakness.png"
	},
	stree_cursed_30 = {
		text = "STATUSDESC_STREE_CURSED_30",
		icon = "res://assets/images/iconsskills/icon_elementa_weakness.png"
	},
	knock_prone = {
		text = "STATUSDESC_KNOCK_PRONE",
		icon = "res://assets/images/iconstraits/fall.png"
	},
	jd_deep_sleep = {
		text = "STATUSDESC_JD_DEEP_SLEEP",
		icon = "res://assets/images/iconsskills/Sedation.png"
	},
	jd_comatose = {
		text = "STATUSDESC_JD_COMATOSE",
		icon = "res://assets/images/iconsskills/icon_eyes.png"
	},
	jd_quicksand = {
		text = "STATUSDESC_JD_QUICKSAND",
		icon = "res://assets/images/iconsskills/skill_ensnare.png"
	},
	paralysis = {
		text = "STATUSDESC_PARALYSIS",
		icon = "res://assets/images/iconsskills/Magic Shackles.png"
	},
	contagious_calamity = {
		text = "STATUSDESC_CONTAGIOUS_CALAMITY",
		icon = "res://assets/images/iconsskills/skill_vapors.png"
	},
}

var status_desc_match = {
	coal_paralysis = "paralysis",
	coal_calamity = "contagious_calamity",
	e_s_shred = "shred",
	e_s_silence = "silence",
	e_s_stonewall = "stonewall",
	e_t_hide2 = "hide",
	e_s_ensnare = "ensnare",
	e_s_hmark = "marked",
	e_s_stun = "stun",
	e_s_shatter = "shatter",
	stree_s_shred_one = "stree_shred_one",
	stree_s_stonewall_15 = "stree_fortified_15",
	stree_s_stonewall_20 = "stree_fortified_20",
	stree_s_hide = "stree_hide",
	stree_s_hmark_10 = "stree_marked_10",
	stree_s_cursed_20 = "stree_cursed_20",
	stree_s_cursed_30 = "stree_cursed_30",
}

func rebuild_template(args):
	var res = {
		type = 'trigger',
		req_skill = true,
		trigger = [],
		conditions = [],
		buffs = [],
		sub_effects = [],
		args = {
			skill = {obj = 'skill', func = 'eq'},
			caster = {obj = 'caster', func = 'eq'},
			target = {obj = 'target', func = 'eq'},
			receiver = {obj = 'receiver', func = 'eq'},
		},
	}
	if args.has('trigger'): 
		res.trigger.push_back(args.trigger) #for simplicity only one trigger type can be passed
	else: 
		res.trigger.push_back(variables.TR_POSTDAMAGE)
		if args.has('res_condition'):
			res.conditions.push_back({type = 'skill', value = ['hit_res', 'mask', args.res_condition]})
		else:
			res.conditions.push_back({type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]})

	if args.has('target_reqs'): #arbitrary checks on the instance target, ex. state of its neighbours
		res.conditions.push_back({type = 'target', value = args.target_reqs.duplicate(true)})

	if args.has('checkres'):
		res.conditions.push_back({type = 'checkres', value = args.chance, resist = args.checkres})
	elif args.has('chance'):
		res.args.chance = {obj = 'self', func = 'chance', chance = args.chance}
#		res.conditions.push_back({type = 'random', value = args.chance})
	
	if args.has('duration'): 
		res.args.duration = {obj = 'self', func = 'dur', dur = args.duration}
	if args.has('push_value'):
		res.args.process_value = {obj = 'parent', func = 'get', arg = 'process_value'}
	
	if args.has('target'):
		res.sub_effects.push_back({status = args.effect, overload_target = args.target})
	else:
		res.sub_effects.push_back(args.effect)
	
	return res


func rebuild_template_globals(args):
	var res = {
		type = 'trigger',
		req_skill = true,
		trigger = [],
		conditions = [],
		buffs = [],
		sub_effects = [],
		args = {
			skill = {obj = 'skill', func = 'eq'},
			caster = {obj = 'caster', func = 'eq'},
			target = {obj = 'target', func = 'eq'},
		},
	}
	var targetcondition = {type = 'target', value = []}
	if args.has('trigger'): 
		res.trigger.push_back(args.trigger) #for simplicity only one trigger type can be passed
	else: 
		res.trigger.push_back(variables.TR_POSTDAMAGE)
		if args.has('res_condition'): 
			res.conditions.push_back({type = 'skill', value = ['hit_res', 'mask', args.res_condition]})
		else: 
			res.conditions.push_back({type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]})
	
	if args.has('target_status'):
		var tmp = targetcondition.duplicate(true)
		tmp.value.push_back({code = 'has_status', check = true, status = args.target_status})
		res.conditions.push_back(tmp)
	
	if args.has('checkres'):
		res.conditions.push_back({type = 'checkres', value = args.chance, resist = args.checkres})
	elif args.has('chance'):
		res.conditions.push_back({type = 'random', value = args.chance})
	
	if args.has('push_value'):
		res.args.process_value = {obj = 'parent', func = 'get', arg = 'process_value'}
	
	if args.has('target'):
		res.sub_effects.push_back({status = args.effect, overload_target = args.target})
	else:
		res.sub_effects.push_back(args.effect)
	
	return res


func rebuild_skillvalue_template(args):
	var trigger = {
		type = 'trigger',
		req_skill = true,
		trigger = [variables.TR_HIT],
#		reset = [variables.TR_CAST],
		conditions = [{type = 'skill', value = ['hit_res', 'mask', variables.RES_HITCRIT]}],
		args = {
			skill = {obj = 'skill', func = 'eq'},
			caster = {obj = 'caster', func = 'eq'},
			target = {obj = 'target', func = 'eq'},
		},
		sub_effects = []
	}
	var sub = {
		type = 'oneshot',
		target = 'skill',
		atomic = [],
	}
	var atomic = {type = 'stat_mul', stat = 'value', value = 1}
	var condition = {type = 'skill', value = []}
	var targetcondition = {type = 'target', value = []}
	if args.has('value'): #should be always true - for without it this makes no sence
		atomic.value = args.value
	
	sub.atomic.push_back(atomic)
	trigger.sub_effects.push_back(sub)
	
	if args.has('reset'):
		if args.reset is Array:
			trigger.reset = args.reset
		else:
			trigger.reset = [args.reset]
	
	if args.has('tag'):
		var tmp = condition.duplicate(true)
		tmp.value = ['tags', 'has', args.tag]
		trigger.conditions.push_back(tmp)
	
	if args.has('tags'):
		for tag in args.tags:
			var tmp = condition.duplicate(true)
			tmp.value = ['tags', 'has', tag]
			trigger.conditions.push_back(tmp)
	
	if args.has('skilltype'):
		var tmp = condition.duplicate(true)
		tmp.value = ['ability_type', 'eq', args.skilltype]
		trigger.conditions.push_back(tmp)
	
	if args.has('num_targets'):
		var tmp = condition.duplicate(true)
		tmp.value = ['target_number', 'eq', args.num_targets]
		trigger.conditions.push_back(tmp)
	
	if args.has('source'):
		var tmp = condition.duplicate(true)
		tmp.value = ['damage_type', 'eq', args.source]
		trigger.conditions.push_back(tmp)
	
	if args.has('target_race'):
		var tmp = targetcondition.duplicate(true)
		tmp.value.push_back({code = 'stat', stat = 'racegroup', operant = 'eq', value = args.target_race})
		trigger.conditions.push_back(tmp)
	
	if args.has('target_tag'):
		var tmp = targetcondition.duplicate(true)
		tmp.value.push_back({code = 'tags', operant = 'has', value = args.target_tag})
		trigger.conditions.push_back(tmp)
	
	if args.has('target_status'):
		var tmp = targetcondition.duplicate(true)
		tmp.value.push_back({code = 'has_status', check = true, status = args.target_status})
		trigger.conditions.push_back(tmp)
	
	if args.has('add_tag'):
		trigger.tags = args.add_tag.duplicate()
	
	return trigger


func rebuild_defvalue_template(args):
	var trigger = {
		type = 'trigger',
		req_skill = true,
		trigger = [variables.TR_DEF],
#		reset = [variables.TR_CAST],
		conditions = [],
		args = {
			skill = {obj = 'skill', func = 'eq'},
			caster = {obj = 'caster', func = 'eq'},
			target = {obj = 'target', func = 'eq'},
		},
		sub_effects = []
	}
	var sub = {
		type = 'oneshot',
		target = 'skill',
		atomic = [],
	}
	var atomic = {type = 'stat_mul', stat = 'value', value = 1}
	var condition = {type = 'skill', value = []}
	var castercondition = {type = 'caster', value = []}
	if args.has('value'): #should be always true - for without it this makes no sence
		atomic.value = args.value
	
	sub.atomic.push_back(atomic)
	trigger.sub_effects.push_back(sub)
	
	if args.has('tag'):
		var tmp = condition.duplicate(true)
		tmp.value = ['tags', 'has', args.tag]
		trigger.conditions.push_back(tmp)
	
	if args.has('tags'):
		for tag in args.tags:
			var tmp = condition.duplicate(true)
			tmp.value = ['tags', 'has', tag]
			trigger.conditions.push_back(tmp)
	
	if args.has('skilltype'):
		var tmp = condition.duplicate(true)
		tmp.value = ['ability_type', 'eq', args.skilltype]
		trigger.conditions.push_back(tmp)
	
	if args.has('num_targets'):
		var tmp = condition.duplicate(true)
		tmp.value = ['target_number', 'eq', args.num_targets]
		trigger.conditions.push_back(tmp)
	
	if args.has('source'):
		var tmp = condition.duplicate(true)
		tmp.value = ['damage_type', 'eq', args.source]
		trigger.conditions.push_back(tmp)
	
	if args.has('caster_race'):
		var tmp = castercondition.duplicate(true)
		tmp.value.push_back({code = 'stat', stat = 'racegroup', operant = 'eq', value = args.caster_race})
		trigger.conditions.push_back(tmp)
	
	if args.has('caster_tag'):
		var tmp = castercondition.duplicate(true)
		tmp.value.push_back({code = 'tags', operant = 'has', value = args.caster_tag})
		trigger.conditions.push_back(tmp)
	
	return trigger


func rebuild_stat_bonus(bonus, value, buff = null):
	var template = {
		type = 'base',
		buffs = [],
		statchanges = {bonus : value}
	}
	if buff != null:
		template.buffs.push_back(buff)
	return template


func rebuild_simple_dot(stat, value, trigger = variables.TR_TURN_F): #for non-damage atomics
	var template = {
		type = 'trigger',
		trigger = [],
		req_skill = false,
		conditions = [],
		args = {},
		sub_effects = [
			{
				type = 'oneshot',
				target = 'owner',
				args = {},
				atomic = [],
			}
		]
		}
	for i in range(stat.size()):
		var atomic_template = {type = 'stat_add', stat = '', value = ''}
		
		atomic_template.stat = stat[i]
		atomic_template.value = value[i]
		template.sub_effects[0].atomic.push_back(atomic_template)
	
	template.trigger.push_back(trigger)
	
	return template


func rebuild_remove_effect(eff, target = 'target'):
	var template = {
		type = 'oneshot',
		target = target,
		args = {},
		atomic = [{type = 'remove_all_effects', value = eff}],
	}
	
	return template


#a DoT's tick as its card shows it (CombatAnimations.status_tick); listed before e_dot_new, so it reaches the queue
#ahead of the damage it goes with
func rebuild_status_tick(status):
	return {
		type = 'trigger',
		trigger = [variables.TR_TURN_F],
		req_skill = false,
		conditions = [],
		sub_effects = [{type = 'oneshot', target = 'owner', conditions = [], atomic = ['a_status_tick_' + status]}],
	}


func rebuild_autocast(args):
	var template = {
		type = 'trigger',
		trigger = [],
		req_skill = false,
		conditions = [],
		args = {},
		sub_effects = []
		}
	var oneshot = {
		type = 'oneshot',
		target = 'owner',
		args = {},
		atomic = [],
		}
	var atomic = {type = 'use_combat_skill'}
	atomic.skill = args.skill
	oneshot.atomic.push_back(atomic)
	template.trigger = args.trigger.duplicate()
	template.sub_effects.push_back(oneshot)
	return template


func get_effect_for_status(status):
	match status:
		'':
			return ''
		'stun':
			return 'e_s_stun'
		'freeze':
			return 'e_s_freeze'
		'disarm':
			return 'e_s_disarm'
		'silence':
			return 'e_s_silence'
		'burn':
			return 'e_s_burn_new'
		'confuse':
			return 'e_s_confuse'
		'bleed':
			return 'e_s_bleed_new'
		'poison':
			return 'e_s_poison_new'
		'wet':
			return 'e_s_wet'
		'shock':
			return 'e_s_shock'
		'fear':
			return 'e_s_fear'
		'cursed':
			return 'e_s_cursed'
		'taunt':
			return 'e_s_taunt_new'
		'provoke':
			return 'e_s_taunt'
		'sleep':
			return 'e_s_sleep'
		'blind':
			return 'e_s_blind'
		'shred':
			return 'e_s_shred'
		'shatter':
			return 'e_s_shatter'
		'ensnare':
			return 'e_s_ensnare'
		_:
			return status


func fix_eff_data():
	for eid in effect_table:
		var eff = effect_table[eid]
		#tags go on every entry, not just the simple ones. Readers like StatsPanel.select_stat()
		#look tags up on this shared table, while base_effect.fix_template() only patches the
		#duplicate that each effect instance carries.
		if !eff.has('tags'):
			eff.tags = []
		if eff.type == 'simple':
			eff.name = eid
			if !eff.has('buffs'):
				eff.buffs = []
			if !eff.has('statchanges'):
				eff.statchanges = {}
		if eff.type == 'trigger':
			if !eff.has('conditions'):
				eff.conditions = []
#		if eff.type == 'temp_global':
#			print('EFFECTNAME_%s = "",' % eff.name.to_upper())
		if eff.has('duration'):
			if eff.duration is String:
				if !eff.has('args'):
					eff.args = {}
				eff.args.duration = {obj = 'duration', func = 'eq'}
		if eff.has('req_skill'):
			if eff.req_skill:
				if !eff.has('args'):
					eff.args = {}
				eff.args.skill = {obj = 'skill', func = 'eq'}
				eff.args.caster = {obj = 'caster', func = 'eq'}
				eff.args.target = {obj = 'target', func = 'eq'}
		if eff.has('tick_event') and eff.tick_event is int:
			eff.tick_event = [eff.tick_event]
		if eff.has('rem_event') and eff.rem_event is int:
			eff.rem_event = [eff.rem_event]
		if eff.has('sub_effects'):
			for teff in eff.sub_effects:
				if teff is String:
					continue
				#{status, overload_target} (rebuild_template's retargeting form) has no type
				if teff.get('type') == 'trigger':
					if !teff.has('conditions'):
						teff.conditions = []
				if teff.has('req_skill'):
					if teff.req_skill:
						if !teff.has('args'):
							teff.args = {}
						teff.args.skill = {obj = 'skill', func = 'eq'}
						teff.args.caster = {obj = 'caster', func = 'eq'}
						teff.args.target = {obj = 'target', func = 'eq'}
	for st in stacks:
#		print ('EFFECTNAME_%s = "",' % st.to_upper())
		if stacks[st].empty():
			stacks[st] = {
				type = 'stack_l',
				stack = 1
			}


func get_resist_message(person, eff):
	var tres = tr('LOGEFFECTRESIST')
	var eff_id = get_effect_for_status(eff)
	var eff_val = effect_table[eff_id]
	var e_name = ""
	if eff_val.has('name'):
		e_name = eff_val.name
	else:
		e_name = eff_val.stack
	
	return tres % [person.get_short_name(), tr('EFFECTNAME_' + e_name.to_upper())]
	


func get_immune_message(person, eff):
	var tres = tr('LOGEFFECTIMMUNE')
	var eff_id = get_effect_for_status(eff)
	var eff_val = effect_table[eff_id]
	var e_name = ""
	if eff_val.has('name'):
		e_name = eff_val.name
	else:
		e_name = eff_val.stack
	
	return tres % [person.get_short_name(), tr('EFFECTNAME_' + e_name.to_upper())]


func get_apply_message(person, eff): #for temp_global
	var tres = tr('LOGEFFECTAPPLY')
	var eff_val = effect_table[eff]
	var e_name = eff_val.name
	
	return tres % [person.get_short_name(), tr('EFFECTNAME_' + e_name.to_upper())]

func get_status_desc_id(status):
	if status_desc_match.has(status):
		return status_desc_match[status]
	if status_desc.has(status):
		return status
	return null

func ready_status_desc(status):
	return {
		text = tr(status_desc[status].text),
		icon = input_handler.loadimage(status_desc[status].icon, 'icons') #cached: every get_template of a status skill asks
	}
