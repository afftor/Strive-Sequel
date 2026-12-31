extends Node
var in_censor_mode = false #emulate censored export, initialize at maximum priority


var GUISounds = {
	#<node group>: <sound name>
	test = 'ding',
}

var tooltip_delay = 0.2

#Game Settings
#timeflow
var HoursPerDay = 4
var DaysPerWeek = 7
var shop_restock_days = 1
var timeword = {
	1:"MORNING",
	2:"NOON",
	3:"EVENING",
	4:"NIGHT",
	0:"NIGHT",
}

var SecndsPerTransition = 1.0
var SecondsPerHour = 3
#how much turn processing may run in a single frame while the clock advances time.
#lower = smoother day-passing animation but a longer turn, higher = the reverse
var turn_frame_budget_msec = 18
var NoScenes = false
var CombatAllyHpAlwaysVisible = true

var timeforinteraction = 20

var relationship_base = {
	default = 50,
	acquintances = 50,
	acquaintances = 50,
	friends = 60,
	lovers = 85,
	freelovers = 85,
	rivals = 10
}

var debug_mode = false
var translation_check = false
var no_obedience_drain = false
var use_log_alert = true

#var hour_turn_limit = 8

enum {PANEL_SOC, PANEL_COM}

enum {RES_MISS = 1, RES_HIT = 2, RES_CRIT = 4, RES_HITCRIT = 6};
enum {TR_CAST,TR_CAST_TARGET, TR_PREHIT, TR_PREDEF, TR_HIT, TR_DEF, TR_TURN_S, TR_TURN_GET, TR_TURN_F, TR_DEATH, TR_KILL, TR_DMG, TR_POSTDAMAGE, TR_POST_TARG, TR_SKILL_FINISH, TR_HEAL, TR_COMBAT_S, TR_COMBAT_F, TR_SHIELD_DOWN, TR_TAUNT_FAIL, TR_DAY, TR_S_CAST, TR_S_HIT, TR_S_TARGET, TR_SHACKLES_OFF, TR_TICK, TR_RES, TR_SOC_SPEC, TR_MOVE, TR_REMOVE, TR_CUSTOM, TR_CUSTOM1, TR_EXPLORE_POSTDAMAGE, TR_NONE, TR_STACK, TR_VICTORY, TR_WEAPON, TR_ARMOR, TR_OBLIVION, TR_DEF_HIT};
enum {SKILL_BASE, SKILL_ITEM, SKILL_COPY, SKILL_FA, SKILL_AUTO, SKILL_EFFECT}

enum {TARGET_FORCED, TARGET_KEEP, TARGET_KEEPFIRST, TARGET_NOKEEP, TARGET_MOVEFIRST};
enum {NT_MELEE, NT_ANY, NT_ANY_NOREPEAT, NT_WEAK, NT_WEAK_MELEE, NT_BACK, NT_CASTER, NT_WEAPON, NT_INDISCRIMINATE, NT_STRONG, NT_STRONG_MELEE, NT_OTHER_ALLY};

enum {TE_RES_INACTIVE, TE_RES_NOACT, TE_RES_TICK, TE_RES_UPGRADE, TE_RES_DGRADE, TE_RES_REMOVE}
enum {DYN_STATS_REBUILD, DYN_STATS_FACTORS, DYN_STATS_PREAREA, DYN_STATS_FULL}



#list for values modified by crits, effects etc
var dmg_mod_list = ['+damage_hp', "+hp", '+restore_mana', '+lust', '+consent', '-damage_hp', "-hp", '-restore_mana', '-lust','no_stat'] #not sure about these
#list for values modified by random_mod
var dmg_rnd_list = ['damage_hp', 'restore_mana', 'hp', 'mp', 'lust']

var resists_list = ['normal','fire','earth','air','water','light','dark','mind']
var fighter_stats_list = ['hpmax','mpmax','atk','matk','armor','mdef','hitrate','evasion','armorpenetration','speed', 'critchance','critmod']

var fighter_stat_icons = {
	hpmax = 'stat_hp',
	mpmax = 'stat_mp',
	atk = 'stat_atk',
	matk = 'stat_matk',
	armor = 'stat_def',
	mdef = 'stat_mdef',
	hitrate = 'stat_hit',
	evasion = 'stat_evas',
	armorpenetration = 'stat_apen',
	speed = 'stat_speed',
	critchance = 'stat_crt',
	critmod = 'stat_cmod',
}

var skill_args_checking_list_1 = ['target_range', 'target_number', 'ability_type', 'damage_type', 'tags', 'mode', 'follow_up', 'is_qualified_for_spellsword_followup']
var skill_args_checking_list_2 = ['damage_type']
var skill_args_checking_list_3 = ['chance', 'evade', 'critchance', 'armor_p', 'hit_res', 'damage_type', 'can_target_counterattack_in_melee', 'skill_code']


var enemy_rarechance = 0.1
var enemy_doublerarechance = 0.1
var rare_enemy_traits = ['rare_sturdy', 'rare_nimble', 'rare_strong', 'rare_deadly', 'rare_precise']

var productivity_mods = ['mod_build','mod_hunt', 'mod_fish','mod_collect','mod_cook','mod_smith','mod_tailor','mod_alchemy','mod_farm','mod_pros', 'mod_service']

var longtails = ['fox','fox_2','fox_3','cat','wolf','wolf_2','dragon','demon','tanuki','fish','lizard','kobold','rat']
var longears = ['fox','fox2','fox_n1','fox_n2','fox_n3','fox_n4','fox_n5','fox_n6','cat','wolf','bunny','bunny_standing','bunny_drooping','elven','elven2','elven3','elven4','elven5','tanuki']

var impregnation_compatibility = ['Human','Elf','DarkElf','TribalElf','Beastkin','Halfkin'] #the rest is only for same race
var inheritedassets = ['ears','eye_color','eye_shape', 'hair_color', 'horns', 'tail', 'wings', 'skin_coverage', 'arms', 'legs', 'body_shape']
var inheritedstats = ['growth_factor','magic_factor','physics_factor','wits_factor','charm_factor','sexuals_factor']
var work_rules = ['lock', 'hide', 'ration', 'shifts', 'constrain', 'contraceptive', 'nudity', 'relationship', 'masturbation']
var brothel_rules = ['waitress', 'hostess', 'dancer', 'stripper', 'petting', 'oral', 'anal', 'penetration', 'pussy', 'group', 'sextoy', 'males', 'females','futa']
var brothel_non_sex_options = ['waitress','hostess','dancer','stripper']
var farming_rules = ['milk', 'pheromones', 'seed', 'eggs', 'magic_dust', 'reptile_blood', 'spider_silk', 'draconic_scales', 'light_essence', 'dark_essence', 'lizard_skin', 'leatherdragon']

var skin_coverage_false = ['scale','fur_white','fur_grey','fur_brown','fur_stripped','fur_black','fur_orange','fur_orange_white'] #list of skincoverage blocking skin desription


var personal_stats = ['hair_color', 'hair_style', 'hair_length', 'name', "nickname", 'race', 'sex', 'age', 'height', 'eye_color', "eye_shape", 'ears', 'skin', "horns", "wings","tail", "body_lower", "body_shape", "penis_size", "penis_type", "balls_size", "tits_size", "ass_size", "multiple_tits", "multiple_tits_developed","skin_coverage", 'eyeshape', 'eye_tex', 'eyebrows', 'lips', 'chin', 'nose', 'body_color_skin', 'body_color_wings', 'body_color_tail', 'body_color_horns', 'body_color_animal', 'hair_base', 'hair_base_length', 'hair_fringe', 'hair_fringe_length', 'hair_assist', 'hair_assist_length', 'hair_back', 'hair_back_length', 'hair_back_color_1', 'hair_back_color_2', 'hair_assist_color_1', 'hair_assist_color_2', 'hair_base_color_1', 'hair_base_color_2', 'beard', 'hair_facial_color', 'icon_image', 'body_image', ] #stats used to fully change appearance

var booster_tiers = {
	1:['milk', 'pheromones', 'seed'],
	2:['eggs', 'magic_dust', 'reptile_blood', 'spider_silk'],
	3:['draconic_scales', 'light_essence', 'dark_essence']
}
var booster_value = [2.0, 4.0, 8.0]
var farm_produce_slots = 2
var farm_produce_slots_per_upgrade = 1

#desirability & sex service gold
var desirability_base = 25.0
var desirability_per_charm_factor = 7.0
var desirability_per_charm_stat = 0.3
var desirability_per_enabled_action = 4.0
var desirability_gold_cap = 100.0 #desirability above this no longer affects full-gold chance, only the gold bonus below
var desirability_overcap_gold_bonus = 0.01 #gold income % per point of desirability above desirability_gold_cap
var sex_service_base_income_mult = 8.0
var sex_service_partial_gold_mult = 0.5 #gold received when the desirability roll fails
var sex_service_work_gain_mult = 0.5 #share of the usual work experience and stat gain a sex service action gives
var sex_service_work_stats = ['physics', 'charm'] #stats every sex service action trains, each at sex_service_work_gain_mult
var sex_service_fluctuation = 0.2 #+-20% randomness on sex service base value
var consent_lock_gold_mult = 0.6 #gold received when performing a sex action above the character's consent level
var sex_training_gold_multiplier = {
	'novice': 0.75,
	'skilled': 1.0,
	'mastered': 1.2,
}
var group_base_mult = 1.5
var group_skill_income_bonus = {
	'novice': 0.0,
	'skilled': 0.05,
	'mastered': 0.10,
}
var sextoy_base_mult = 0.9
var sextoy_tame_factor_bonus = 0.10 #income % per point of tame factor above 1

#non-sex service gold
var non_sex_service_charm_factor_mult = 3.0
var non_sex_service_tame_factor_mult = 2.5
var non_sex_desirability_threshold = 50.0 #desirability above this boosts non-sex service income
var non_sex_desirability_gold_bonus = 0.01 #gold income % per point of desirability above non_sex_desirability_threshold
var waitress_training_point_chance = 0.5 #chance for a slave currently in training to gain 1 training point from waitress work
var petbeast_desirability_per_tame_factor = 2.0 #extra desirability per tame factor, petbeast class only
var petbeast_service_tame_factor_mult = 1.0 #extra non-sex service income per tame factor, petbeast class only

#service gold pool: what a settlement's clients can pay out over one week, refilled every week start.
#max = base + randi_range(0, random), rolled again at every refill. A settlement with no entry here has no limit.
var service_gold_limits = {
	aliron = {base = 5000, random = 500},
	elf_capital = {base = 4000, random = 400},
	dwarf_capital = {base = 6500, random = 650},
	empire_capital = {base = 12000, random = 1200},
	beastkin_capital = {base = 2500, random = 250},
}
#each Tavern level a capital buys at its Settlement Management adds this share to its pool's max
var settlement_tavern_service_bonus = 0.25
var service_gold_exhausted_mult = 0.1 #share of a payout still paid for the part the settlement's pool cannot cover

#What a settlement will not buy and whom it will not take. No entry here means it buys everything from anybody.
var service_settlement_limits = {
	elf_capital = {
		banned_rules = ['hostess', 'stripper', 'petting', 'oral', 'anal', 'penetration', 'pussy', 'group', 'sextoy'],
		races = ['Elf', 'TribalElf', 'Fairy', 'Dryad'],
		no_race_bonus = true,
	},
	beastkin_capital = {
		banned_rules = ['waitress', 'hostess', 'petting'],
	},
	dwarf_capital = {
		banned_rules = ['group'],
		races = ['Dwarf', 'Gnome', 'Fairy', 'Kobold', 'Goblin'],
	},
}

#Every week a settlement's clients are after something in particular, and whoever fits earns more.
var service_bonus_types = ['race', 'personality', 'rule', 'factor']
var service_bonus_two_chance = 0.7 #the week rolls two bonuses instead of one
var service_bonus_gold_mult = {1: 0.4, 2: 0.7} #extra gold for matching one of them, or both
var service_bonus_picks = [2, 3] #how many races or rules a bonus of that kind names
var service_bonus_monster_chance = 0.25 #a race bonus asks for the monster races as one instead of naming some
var service_bonus_factors = ['physics_factor', 'charm_factor', 'sexuals_factor', 'tame_factor', 'authority_factor']
var service_bonus_factor_level = 5 #factor a character needs to match a factor bonus

#Gear that takes a service action off the table for whoever wears it, whatever the settlement allows.
var service_gear_blocks = {chastity_belt = ['pussy']}

#A client who would rather buy what the house is not selling. Offered after a turn of sex work to
#somebody who sells no penetration at all and still has her maidenhead.
var penetrative_service_rules = ['pussy', 'anal', 'group', 'sextoy']
var virginity_offer_chance = 0.1
var virginity_offer_mult = [6.0, 8.0] #what he pays, as a multiple of what that turn was worth
var virginity_offer_affection_loss = 50
var virginity_offer_affection_gain = 20

#harlot & courtesan trait perks
var harlot_desirability_cap = 75.0
var harlot_proc_chance = 0.5
var harlot_proc_multiplier = {
	'skilled': 2.0, #+100% end value
	'mastered': 3.0, #+200% end value
}
var courtesan_fame_rise_service_cap = 5
var courtesan_fame_desirability_mult = 2.0

var system_messages = {
	no_resources = "MESSAGE_NORESOURCE",
	no_crafting_item = "MESSAGE_NOCRAFTINGITEM",

}
var enemy_types = {
	bandit = "ENEMYTYPEBANDITS",
	wolf = "ENEMYTYPEWOLVES",
	undead = "ENEMYTYPEUNDEAD",
	goblin = "ENEMYTYPEGOBLIN"
}

var hexcolordict = {
	red = '#ff5e5e',
	yellow = "#ffff00",
	brown = "#8B572A",
	gray = "#4B4B4B",
	gray_text_dialogue = "#90d4aa",
	green = '#00b700',
	white = '#ffffff',
	aqua = '#24ffdb',
	pink = '#f824ff',
	factor1 = '#ff5e5e',
	factor2 = '#f6922a',
	factor3 = '#4dff83',
	factor4 = '#13a40d',
	factor5 = '#25b8ff',
	factor6 = '#bc53ff',
	levelup_text_color = "#10ff10",
	k_yellow = "#f9e181",
	k_yellow_dark = "#99836f",
	k_gray = "#e0e0e0",
	k_green = "#51fe84",
	k_red = "#fe515d",
	magenta = "#ff84ff",
	unique = '#D4AF37',
	quality_poor = '#4B4B4B',
	quality_average = '#ffffff',
	quality_good = '#00b700',
	quality_epic = '#ff84ff',
	quality_legendary = '#D4AF37',
	
}


var textcodedict = { #not used for some reason...
	color = {start = '[color=', end = '[/color]'},
	url = {start = '[url=',end = '[/url]'}
}

var gearlist = ['chest', 'gloves', 'boots', 'rhand', 'lhand', 'neck', 'ring1', 'ring2']
#var punishcategories = ['spanking', 'whipping', 'nippleclap', 'clitclap', 'nosehook', 'mashshow', 'facesit', 'afacesit', 'grovel']

var LocalizationFolder = "res://localization/"
var SkilldataFolder = "res://assets/data/skilldata/"
#var state

var userfolder = 'user://'
var portraits_folder = 'user://userportraits/'
var portrait_width = 250
var portrait_height = 250

#mode for applying absolute random damage mod
const relative_random_add = true

const playerparty = [1, 2, 3, 4, 5, 6]
const enemyparty = [7, 8, 9, 10, 11, 12]
const rows = {
	1:[1,4],
	2:[2,5],
	3:[3,6],
	4:[7,10],
	5:[8,11],
	6:[9,12],
}
const lines = {
	1 : [1,2,3],
	2 : [4,5,6],
	3 : [7,8,9],
	4 : [10,11,12],
}

var sex_factor_skill_multiplier = {
	1 : 0.5,
	2 : 0.75,
	3 : 1.0,
	4 : 1.33,
	5 : 1.75,
	6 : 2.2,
}

#var growth_factor = {
#1 : 150,
#2 : 70,
#3 : 30,
#4 : 10,
#5 : 3,
#6 : 1,
#}

var basestats_factor_mod = {
1 : 0.5,
2 : 0.67,
3 : 1,
4 : 1.3,
5 : 1.65,
6 : 2,
}

var growth_factor_upgrade = {
1 : 0,
2 : 1000,
3 : 2000,
4 : 3500,
5 : 5000,
6 : 10000,
}

var growth_factor_cost_mod = {
	1 : 1,
	2 : 1.2,
	3 : 1.7,
	4 : 2.5,
	5 : 3.5,
	6 : 5
}

#slave & quest timings

var guild_slave_update_time = 7
var guild_quest_update_time = 3

#locations
var location_cap_per_area = 8
#A cleared location is removed once it has stood empty this long. Anything still worth a visit -
#unexplored rooms, resources, captives - buys it the longer wait.
var location_removal_days_empty = 1
var location_removal_days_leftovers = 3


#mansion & ugprades
var base_population_cap = 6
var population_cap_per_room_upgrade = 6
var stable_boost_per_level = 1

#Items

var material_sell_multiplier = 0.5
var crafter_material_sell_multiplier = 0.5
var item_sell_multiplier = 0.75

#Heroes
var all_races_array = []
var starting_races_array = ['Human','Elf','TribalElf','Orc','BeastkinCat', 'BeastkinFox', 'BeastkinWolf', 'BeastkinBunny','HalfkinCat', 'HalfkinFox', 'HalfkinWolf', 'HalfkinBunny']
var player_starting_races_array = ['Human', 'Elf', 'TribalElf', 'Orc', 'Dwarf', 'BeastkinCat', 'BeastkinFox', 'BeastkinWolf', 'BeastkinBunny', 'BeastkinTanuki', 'HalfkinCat', 'HalfkinFox', 'HalfkinWolf', 'HalfkinBunny', 'HalfkinTanuki']

var master_starting_classes = ['fighter','archer','worker','rogue','apprentice','scholar','hunter','acolyte']
var slave_starting_classes = ['attendant', 'fighter', 'archer', 'worker', 'harlot', 'apprentice','hunter','acolyte']

var fighters_starting_classes = ['fighter','archer','rogue']
var mages_starting_classes = ['apprentice','scholar','acolyte']
var servants_starting_classes = ['harlot','pet','petbeast','thief','attendant']
var workers_starting_classes = ['worker','hunter','farmer']

var guild_order = ['fighters','workers','servants','mages','slavemarket']

var master_starting_stats = 10
var slave_starting_stats = 15

var minimum_factor_value = 1
var maximum_factor_value = 6
#Ceiling on the factors a captive taken in a dungeon is rolled with, keyed by that dungeon's own
#difficulty tier (char_roll_data.diff). Applied once, after the difficulty bonus loop has run -
#see ch_dyn_stats.generate_random_character_from_data(). A tier left out of this dict is not
#capped beyond maximum_factor_value. Combat that never names a tier falls back to 'medium',
#which is the same default its difficulty already uses.
var dungeon_factor_caps = {
	easy = 4,
	medium = 5,
}
var body_upgrade_points_per_growth_factor = 25

var basic_character_atk = 15
var basic_character_matk = 15

var enslavement_price = 100

var basestat_cap = 100

var power_adjustments_per_difficulty = {
	easy = [1,2],
	medium = [2,4],
	hard = [3,6]
}
var difficulty_per_level = 0.05 #% enemy stat increase
var difficulty_per_level_survival = 0.1 #% enemy stat increase
var survival_cap_main = 2.5 # added base 1 to max + 300%
var survival_cap_secondary = 1.5 # added base 1 to max + 150%

var slave_class_list = ['slave', 'slave_trained', 'servant', 'heir', 'master']
var servant_unlock_traits = ['training_s_working', 'training_s_combat', 'training_s_relation', 'training_s_sexservice', 'training_s_sexservice_adv']
#the slave-side equivalent. The training courses in ch_leveling grant exactly this set, and
#finishing training under a trainer now does the same - it used to be bought a trait at a time.
var slave_unlock_traits = ['training_relation', 'training_callmaster', 'training_sexservice', 'training_sexservice_adv']
#sex chances

var teen_age_weight = 1
var adult_age_weight = 1
var mature_age_weight = 1

var furry_multiple_nipples_number = 3

var female_vagina_virgin_default_chance = 50
var male_penis_virgin_default_chance = 50
var female_ass_virgin_default_chance = 90
var male_ass_virgin_default_chance = 90

var hard_level_reqs = [150,250,400,650,900,1250,1750,2500,3350,4100,5000]

#Slave values
var slave_basic_sizes = ['masculine','flat','small','average','big','huge']
var slave_genital_sizes = ['small','average','big']
var slave_heights = ['tiny','petite','short','average','tall','towering']

var stat_description = {
	1:"[color=white]Very Low[/color]",
	2:'[color=green]Low[/color]',
	3:"[color=blue]Average[/color]",
	4:"[color=purple]Good[/color]",
	5:"[color=yellow]Great[/color]",
	6:"[color=red]Superb[/color]"
}

var basic_max_hp = 100
var basic_max_mp = 30
var basic_hp_regen = 6
var basic_mp_regen = 1.5
var mp_regen_per_magic = 0.5
var max_mp_per_magic_factor = 10
var basic_obed_drain = 20
var basic_max_obed = 100

var basic_lust_per_tick = 3.5

var authority_lines = { #possibly obsolete
	low = "Defiance",
	medium = "Respect",
	high = 'Reverence',
}


var base_loan_sum = [1000, 3000, 10000, 30000]
var base_loan_dates = [15, 29, 50, 99]

# obsolete
#var obed_mod_per_difficuty = {
#	easy = 1.0,
#	medium = 0.5,
#	hard = 0.25
#}
#
#
#var authority_threshold_base = 200
#var authority_threshold_per_timid = 25


#the same scale as the reputation bonus below
var master_charm_quests_gold_bonus = {
	1 : 0,
	2 : 0.05,
	3 : 0.1,
	4 : 0.15,
	5 : 0.2,
	6 : 0.25,
}
var master_charm_quests_rep_bonus = {
	1 : 0,
	2 : 0.05,
	3 : 0.1,
	4 : 0.15,
	5 : 0.2,
	6 : 0.25,
}


#World settings
var exp_scroll_quest_reward = false

var subroom_chance = 0.7
#var additional_subroom_chance = 0.9 #0.2
var additional_subroom_chance = 0.2

#debug_only
var allow_remote_intereaction = false
var no_event_wait_time = false
var ignore_quest_requirements = false
#Animation sandbox: combat never ends and never moves on. The turn stays with
#the same fighter, enemies never act, the dead are revived once the queue drains,
#and skills cost nothing and never go on cooldown. Set by the checkbox in
#test_combat; always false in a normal game.
var anim_sandbox = false
#Forces every hit roll while set: 'hit', 'crit' or 'miss'. The combat lab's trace runs use
#it, because the roll draws from the global RNG that ShakeAnimation also burns once per
#frame - so the same seed gives a crit on one run and not on the next. Null in the game.
var anim_force_outcome = null
#Animation trace: dumps the queue and every card's transform, frame by frame, to
#stdout. Read the log to check timings as numbers instead of by eye. Noisy, so
#it is its own checkbox in test_combat rather than part of the sandbox.
var anim_trace = false

var generate_test_chars = true
var combat_tests = false #for combat testing
var ai_setup = 'old' # 'off' - no setup, 'old' - using data convertion, 'new' - pass data as is



var base_work_increment = 0.85
var stat_work_increment = 1.4

var pregenabled = true
var brothel_pregnancy_chance = 0.1
var pregduration = 120
var tutduration = 14 #days

var slave_classes_per_difficulty = {
	0 : [0, 0],
	1 : [0, 0],
	2 : [0, 1],
	3 : [0, 1],
	4 : [0, 2],
	5 : [0, 2],
	6 : [0, 2],
	7 : [0, 3],
	8 : [0, 3],
	9 : [0, 3],
	10 : [0, 4],
	11 : [0, 4],
	12 : [0, 4],
	13 : [0, 4],
	14 : [0, 4],
	15 : [0, 4],
}



var autosave_number_min = 0
var autosave_number_max = 10
var autosave_frequency_min = 1
var autosave_frequency_max = 30


var personality_array = ['kind','bold','shy','serious']
#dynamic_text_vars probably obsolete, use text_pronouns in new cases
var dynamic_text_vars = ['name', 'He','he', 'his', 'him', "His", 'raceadj', 'race','age', 'male', 'eye_color','hair_color', 'boy']
var text_pronouns = ['He', 'he', 'his', 'him', 'His', 'Sir', 'sir', 'mister', 'Succubus', 'succubus', 'son', 'father', 'brother', 'gentleman', 'raceadj', 'race', 'race_short', 'name', 'surname', 'age', 'male', 'eye_color', 'hair_color', 'man', 'guy', 'husband', 'groom', 'master', 'Master', 'boygirlfuta', 'boy', 'himself', 'mastername']

#editor data
var atomic_types = ['kill','damage','heal','mana','stat_set','stat_set_revert','stat_add','stat_mul','stat_add_p','bonus','remove_effect','remove_all_effects','add_trait','add_sex_trait','unlock_sex_trait','resurrect','use_combat_skill','use_social_skill','add_soc_skill','add_combat_skill','sfx', 'add_tag']
var char_dmg_stats = ['no_stat//prev value', 'hp', 'mp', 'lust', 'fear', 'loyal', 'fatigue', 'exhaustion', 'energy', 'physics_bonus', 'taunt', 'shield', 'damage_hp', 'restore_mana', 'wits_bonus','charm_bonus','sexuals_bonus','physics_factor','wits_factor','charm_factor','tame_factor',
'sexuals_factor','magic_factor','growth_factor', 'food_consumption']#incomplete
var ss_dmg_stats = ['value']
var damagestat_list = ['no_stat', 'hp', 'mp', 'lust', 'fear', 'loyal', 'fatigue', 'exhaustion',  'energy', 'physics_bonus', 'taunt', 'shield', 'damage_hp', 'restore_mana']#possibly incomplete
var condtypes = ['conditional static//oneshot', 'random', 'skill', 'caster', 'target', 'owner(skill)', 'owner(character)']
#var char_condtypes = ['stats', 'stat_index', 'gear', 'race', 'trait', 'class', 'dead']
var ops = ['==', '!=', '>=', '>', '<=', '<', 'has', '!has']
var real_ops = ['eq', 'neq', 'gte', 'gt', 'lte', 'lt', 'has', 'hasno']
var skill_condstats = ['name', 'type', 'ability_type', 'tags', 'damage_type']
var char_condstats = ['hp', 'hpmax', 'mp', 'mpmax', 'is_players_character', 'age', 'sex', 'physics_factor', 'magic_factor', 'tame_factor', 'brave_factor', 'growth_factor', 'charm_factor', 'wits_factor', 'sexuals_factor']#incomplete
var char_indexstats = ['counters', 'bonuses']#possibly incomplete
var eventlist = ['TR_CAST','TR_HIT', 'TR_DEF', 'TR_DEF_HIT', 'TR_TURN_S', 'TR_TURN_GET', 'TR_TURN_F', 'TR_DEATH', 'TR_KILL', 'TR_DMG', 'TR_POSTDAMAGE', 'TR_SKILL_FINISH', 'TR_HEAL', 'TR_COMBAT_S', 'TR_COMBAT_F', 'TR_DAY', 'TR_S_CAST', 'TR_S_TARGET', 'TR_TICK', 'TR_MOVE', 'TR_REMOVE']
var eventhelp = [self.TR_CAST, self.TR_HIT, self.TR_DEF, self.TR_DEF_HIT, self.TR_TURN_S, self.TR_TURN_GET, self.TR_TURN_F, self.TR_DEATH, self.TR_KILL, self.TR_DMG, self.TR_POSTDAMAGE, self.TR_SKILL_FINISH, self.TR_HEAL, self.TR_COMBAT_S, self.TR_COMBAT_F, self.TR_DAY, self.TR_S_CAST, self.TR_S_TARGET, self.TR_TICK, self.TR_MOVE, self.TR_REMOVE]
var short_res = [self.RES_HITCRIT, self.RES_CRIT, self.RES_MISS]
var eventdesc = ['skill used by caster','before skill take effect per target', 'before skill take effect on target', 'after defender retarget is resolved', 'beginning of combat turn', 'character get action', 'character ends action', 'character is dead', 'character kills opponent', 'character is damaged', 'after skill take effect per target', 'skill using is completed', 'character is healed', 'combat start', 'combat end', 'per day', 'social skill is used', 'social skill used on target', 'per hour', 'character changes location', 'character is removed from player']
var targetlist = ['not a trigger child', 'self', 'skill', 'caster', 'target', 'receiver', 'owner', 'parent']
var effecttypes = ['oneshot', 'static', 'trigger','temp_s','temp_p','temp_u','c_static', 'dynamic']
var effectdesc = ['oneshot', 'static', 'trigger','temp_s','temp_p','temp_u','c_static', 'dynamic']
var argtypes = ['self','parent','template','app_obj','parent_args','parent_arg_get']
var argtypesdesc = ['outside assigned argument of effect instance',"parameter of effect's parent",'argument defined in effect template','parameter of object effect applied to','runtime argument of parent effect','parameter of runtime argument of parent effect']
var receiver_list = ['target', 'caster', 'all']
var bodypart_list = ['skin', 'height', 'hair_length', 'hair_color', 'hair_style', 'ears', 'eye_color', 'eye_shape', 'horns', 'wings', 'tail', 'arms', 'legs', 'body_lower', 'body_shape', 'skin_coverage', 'fur', 'facial_hair', 'penis_size', 'penis_type', 'balls_size', 'tits_size', 'vagina', 'ass_size', 'has_pussy', 'multiple_tits', 'multiple_tits_developed', 'has_womb','lactation', 'penis_virgin_lost', 'vaginal_virgin_lost', 'anal_virgin_lost', 'mouth_virgin']
var slots = ["chest","underwear", "legs", "hands", "rhand", "lhand", "neck", "head", "ass", "croach"]
var interactioneffs = ['alcohol','aphrodisiac','sensitivity_pot']


var personality_conversion_rates = {
	bold = 0.65,
	shy = 0.1,
	kind = 0.2,
	serious = 0.5,
	neutral = 0.3
}

var reputation_tresholds = [0, 300, 500, 1000, 1500]

var itemquality_multiplier = {
	"" : 1.0,
	poor = 1.0,
	average = 1.1,
	good = 1.25,
	epic = 1.4,
	legendary = 1.75
}

var enchantment_chance = 0.15
var enchantment_chance_2 = 0.4
var enchantment_chance_3 = 0.2
var curse_chance = 0.25
var majorcurse_chance = 0.3

var roman_numbers = {
	1: "I",
	2: "II",
	3: "III",
	4: "IV",
	5: "V",
	6: "VI",
	7: "VII",
	8: "VIII",
	9: "IX",
	10: "X",
	
}

var quality_colors = {
	poor = load("res://assets/images/iconsitems/quality_bg/gray.png"),
	average = load("res://assets/images/iconsitems/quality_bg/green.png"),
	good = load("res://assets/images/iconsitems/quality_bg/blue.png"),
	epic = load("res://assets/images/iconsitems/quality_bg/purple.png"),
	legendary = load("res://assets/images/iconsitems/quality_bg/orange.png"),
	
}

var itemrairity = {
	poor = 10000,
	average = 5000,
	good = 2500,
	epic = 500,
	legendary = 25
}


var dungeon_character_chances = {
	initial_char_chance = 0.1,
	initial_second_char_chance = 0.1,
	rare_char_chance = 0.5,
	rare_second_char_chance = 0.15,
	mboss_chance = 0.5,
	mboss_second_chance = 0.0,
	boss_chance = 1.0,
	event_diff_bonus = 2,
	mboss_diff_bonus = 2
	
}

var factor_personality_changes = { #chance of change of primary and seondary axies based on tame/timid factors
	1 : [50, 100],
	2 : [60, 50],
	3 : [70, 33],
	4 : [80, 25],
	5 : [90, 10],
	6 : [100, 0]
}

var consent_dict = {
	0: tr("CONSENT0"), #no consent, needs dating
	1: tr("CONSENT1"), #kiss
	2: tr("CONSENT2"), #handjob
	3: tr("CONSENT3"), #blowjob
	4: tr("CONSENT4"), #penetration
	5: tr("CONSENT5"), #anal/group
	6: tr("CONSENT6"), #anal with group
}


var resist_text_chancce = 0.25 #chance to display text of resisting actions during sex minigame

var sex_actions_base = 9 #base action pool per character in sex minigame
var sex_actions_stamina_cap = 10 #max sex_stamina stat value
var sex_actions_per_factor = 1 #actions added per sexuals_factor point


var disposition_results = {
	resist = {fail = 50, resist = 50, success = 0, crit_success = 0},
	neutral = {fail = 45, resist = 10, success = 45, crit_success = 0},
	weak = {fail = 15, resist = 0, success = 75, crit_success = 10},
	kink = {fail = 0, resist = 10, success = 45, crit_success = 45},
}

var training_stat_list = ['loyalty', 'training_points']
var training_results_base = {
	fail = {loyalty = [12, 15], training_points = [4, 6]},
	resist = {loyalty = [8, 10], training_points = 0},
	success = {loyalty = [12, 15], training_points = [6, 9]},
	crit_success = {loyalty = [12, 16], training_points = [8, 12]}
	}
var training_costs = [15, 25, 35]
var training_costs_gold = [500, 1000, 2000]

var breakdown_info = {
	brk_lose_friend = {chance = 0.1, text = "BREAKDOWN_LFRIEND"}, 
	brk_lose_lover = {chance = 0.2, text = "BREAKDOWN_LLOVER"},
	brk_lose_relative = {chance = 0.25, text = "BREAKDOWN_LRELATIVE"},
	brk_dislike_food = {chance = 0.005, text = "BREAKDOWN_FOOD"},
	brk_lose_virginity = {chance = 0.15, text = "BREAKDOWN_LVIRGINITY"},
	brk_grave_injury = {chance = 0.2, text = "BREAKDOWN_GRAVEIN"},
	brk_grave_injury_res = {chance = 0.02, text = "BREAKDOWN_GRAVEIN_RES"},
	brk_terrible_date = {chance = 0.1, text = "BREAKDOWN_DATE"},
	brk_training_reset = {chance = 1.0, text = "BREAKDOWN_RESET"},
	brk_soul_stone = {chance = 0.5, text = "BREAKDOWN_SOUL"},
	brk_oblivion = {chance = 1.0, text = "BREAKDOWN_OBLIVION"},
	brk_shrine_enslave = {chance = 1.0, text = "BREAKDOWN_SHRINE"},
	#certain: the night's own roll has already decided it
	brk_no_bed = {chance = 1.0, text = "BREAKDOWN_NOBED"},
}

#a night without a bed: the chance it brings trouble, and the share of that which is an escape
var unhoused_night_trouble_chance = 0.2
var unhoused_night_escape_share = 0.25

const mastery_train_limit = 8

var value_upkeep_rate = 0.1

var fame_tiers = {
	0 : {
		name = "FAME0_NAME",
		desc = "FAME0_DESC",
		price_bonus = 0.0,
		upkeep = 5,
		desirability_bonus = 0
	},
	1 : {
		name = "FAME1_NAME",
		desc = "FAME1_DESC",
		price_bonus = 0.15,
		upkeep = 15,
		desirability_bonus = 0
	},
	2 : {
		name = "FAME2_NAME",
		desc = "FAME2_DESC",
		price_bonus = 0.25,
		upkeep = 30,
		loyalty_bonus = 0.1,
		desirability_bonus = 5
	},
	3 : {
		name = "FAME3_NAME",
		desc = "FAME3_DESC",
		price_bonus = 0.4,
		upkeep = 60,
		loyalty_bonus = 0.2,
		manhunt_bonus = 1,
		desirability_bonus = 10
	},
	4 : {
		name = "FAME4_NAME",
		desc = "FAME4_DESC",
		price_bonus = 0.6,
		upkeep = 80,
		loyalty_bonus = 0.3,
		manhunt_bonus = 2,
		desirability_bonus = 15
	},
	5 : {
		name = "FAME5_NAME",
		desc = "FAME5_DESC",
		price_bonus = 0.75,
		upkeep = 125,
		loyalty_bonus = 0.4,
		manhunt_bonus = 3,
		desirability_bonus = 20
	},
	6 : {
		name = "FAME6_NAME",
		desc = "FAME6_DESC",
		price_bonus = 0.75,
		upkeep = 175,
		loyalty_bonus = 0.5,
		manhunt_bonus = 5,
		desirability_bonus = 20
	}
}
const fame_degrade_time = 7
var fame_rise_events = {#and max fame
	service = 2,
	dung_boss = 3,
	craft_epic = 3,
	craft_legend = 4,
	arena_win = 4,
	arena_win_inrow = 5,
	expedition_lead = 4,
	story = 6
}
const fame_rise_chance_service = 0.05

var damage_shake = [#order matters! Low max_damage first. No max_damage means infinity
	{max_damage = 15, time = 0.1, magnitude = 1},
	{max_damage = 120, time = 0.1, magnitude = 3},
	{time = 0.15, magnitude = 5},
]

#food mechanic
var food_types = ['meat', 'fish', 'vege', 'grain']
#worst to best - index is used as the rank when comparing a meal against a demand
var food_demand_order = ['basic', 'refined', 'premium']
var food_demand_colors = {basic = 'k_gray', refined = 'aqua', premium = 'unique'}
#a demand tier is claimed once either condition is met, the highest one wins
var food_demand_by_fame = {refined = 3, premium = 5}
var food_demand_by_value = {refined = 500, premium = 1500}
#eating a liked food type stretches the meal by this much (rounded up)
var food_liked_value_mod = 1.5
#failing to eat
var food_starve_respect = -10
var food_starve_affection = -5
#eating below the demanded tier
var food_demand_respect = [-5, -3]
#the extra rations work rule burns through food faster
var food_ration_drain = 2
#units of food a meal takes for a character with an extreme metabolism (upgrade_metabolism)
var food_metabolism_portion = 3

var minor_trainings_base = 3
var minor_trainings_per_growth = 0.5

var minor_trainings_time_base = 16
var minor_trainings_time_per_wits = 2 #reduction


var combat_panel_row_size = 20
var combat_panel_rows = 6
