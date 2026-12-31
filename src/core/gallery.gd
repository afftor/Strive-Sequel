extends Node
#it is important for scenes seqs to have scenes with correct and actual change_dialogue_type commands - for it is currently difficult to analyse those changes and adding commands to option accordingly
#so in a sample seq _8 and _4 are the most important
var scenes = {
	anastasia_execution = ["anastasia_execution_start","anastasia_execution_1","anastasia_execution_2","anastasia_execution_3","anastasia_execution_4","anastasia_execution_5","anastasia_execution_6","anastasia_execution_7","anastasia_execution_8"],
	lich_aire_talk = ["lich_aire_talk1","lich_aire_talk2","lich_aire_talk5","lich_aire_talk6_1","lich_aire_talk6_2","lich_aire_talk6_3","lich_aire_talk6_4","lich_aire_talk6_5","lich_aire_talk6_6","lich_aire_talk7"],
	lich_aire_talkk = ["lich_aire_talk1","lich_aire_talk2","lich_aire_talk3",{scene = "lich_aire_talk4",variant = 0},"lich_aire_talk4_1","lich_aire_talk4_2","lich_aire_talk4_3","lich_aire_talk4_4"],
	xari_encounter = ["xari_encounter1","xari_encounter2","xari_encounter3","xari_encounter4","xari_encounter5","xari_encounter6",{scene = "xari_encounter7", variant = 1},"xari_encounter8"],
	daisy_admirer = ["daisy_admirer_message","daisy_admirer_message_1_3",{scene = "daisy_admirer_first_event_1",variant = 0},"daisy_admirer_first_event_2","daisy_admirer_first_event_3","daisy_admirer_first_event_4","daisy_admirer_first_event_5"],
	daisy_dress_acquired_normal = ["daisy_dress_acquired_normal_1","daisy_dress_acquired_normal_2",{scene = "daisy_dress_acquired_normal_3",variant = 0},"daisy_dress_acquired_normal_4_1","daisy_dress_acquired_normal_4_2","daisy_dress_acquired_normal_4_3","daisy_dress_acquired_normal_4_4","daisy_dress_acquired_normal_4_5"],
	daisy_training = ["daisy_training_intermission_1","daisy_training_intermission_2","daisy_training_intermission_3","daisy_training_intermission_4","daisy_training_intermission_5","daisy_training_intermission_6","daisy_training_intermission_7"],
	daisy_public = ["training_complete_fucktoy_1","training_complete_fucktoy_2","training_complete_fucktoy_3_1_1","training_complete_fucktoy_3_1_2","training_complete_fucktoy_3_1_3","training_complete_fucktoy_3_1_4"],
	daisy_consensual = ["daisy_consensual_1","daisy_consensual_2","daisy_consensual_3","daisy_consensual_4","daisy_consensual_5"],
	anastasia_sex = ["princess_cutscene_good_1","princess_cutscene_good_2", "princess_cutscene_pre_sex_good_1", "princess_sex_good_2", "princess_sex_good_3", "princess_sex_good_4", "princess_sex_good_5", "princess_sex_good_6", "princess_sex_good_7", "princess_sex_good_8"],
	anastasia_rape = ["princess_cutscene_mindbreak_1", "princess_cutscene_mindbreak_2","princess_cutscene_mindbreak_3","princess_cutscene_mindbreak_4","princess_cutscene_mindbreak_5","princess_cutscene_mindbreak_6","princess_cutscene_mindbreak_7","princess_cutscene_mindbreak_8"],
	aire_amelia1 = ["aire_amelia1","aire_amelia2","aire_amelia3","aire_amelia4","aire_amelia5","aire_amelia6"],
	amelia_titjob = ["amelia_silk_1","amelia_silk_2","amelia_silk_3","amelia_silk_4","amelia_silk_5","amelia_silk_6","amelia_silk_7","amelia_silk_8","amelia_silk_9","amelia_silk_10"],
	amelia_bondage = ["amelia_bondage_1","amelia_bondage_2","amelia_bondage_3","amelia_bondage_4","amelia_bondage_5","amelia_bondage_6","amelia_bondage_7","amelia_bondage_8","amelia_bondage_9"],
	anastasia_aire = ["aire_anastasia1","aire_anastasia2","aire_anastasia3"],
	aire_gryphon = ["ana_gryphon_sex_1","ana_gryphon_sex_2","ana_gryphon_sex_3","ana_gryphon_sex_4","ana_gryphon_sex_5","ana_gryphon_sex_6","ana_gryphon_sex_7","ana_gryphon_sex_8","ana_gryphon_sex_9","ana_gryphon_sex_10"],
	force_cali = ["force_cali_1","force_cali_2","force_cali_3","force_cali_4","force_cali_5","force_cali_6"],
	heleviel = ["after_temple_priestess_3","after_temple_priestess_4",{scene = "after_temple_priestess_5_1",variant = 1},"after_temple_priestess_5_1_2","after_temple_priestess_5_1_3","after_temple_priestess_5_1_4","after_temple_priestess_5_1_5","after_temple_priestess_5_1_6","after_temple_priestess_5_1and2"],
	lilia_sex = ["lilia_sex_scene_1","lilia_sex_scene_1_1","lilia_sex_scene_1_2","lilia_sex_scene_2","lilia_sex_scene_3","lilia_starting_2"],
	lilia_sex_2 = ["lilia_mansion_1","lilia_mansion_2","lilia_mansion_3","lilia_mansion_4","lilia_mansion_5"],
	cali_touching = ["cali_sex_1_1","cali_sex_1_2","cali_sex_2_3","cali_sex_2","cali_sex_3_1","cali_sex_3_2","cali_sex_4"],
	cali_bj_happy = ["cali_sex_5","cali_sex_6","cali_sex_7","cali_sex_8","cali_sex_9","cali_sex_10","cali_sex_11","cali_sex_12","cali_sex_13"],
	cali_riding = ["cali_serve_start","cali_serve_2_1","cali_serve_2_2","cali_serve_2_3"],
	
	amelia_cali = ["cali_amelia_4_1","cali_amelia_5","cali_amelia_6"],
	cali_william_evening = ["cali_william_evening_1","cali_william_evening_2","cali_william_evening_3","cali_william_evening_4","cali_william_evening_5"],
	halloween_start = ["halloween_start","halloween_1","halloween_2","halloween_3","halloween_4","halloween_5","halloween_6","halloween_7","halloween_8","halloween_9","halloween_10","halloween_11","halloween_12"],
	christmas = ["christmas_pre_start","christmas_start","christmas_1","christmas_2","christmas_3","christmas_4","christmas_5","christmas_6","christmas_7","christmas_8","christmas_9","christmas_10"],
	heleviel_mansion = ["heleviel_mansion_1","heleviel_mansion_2","heleviel_mansion_3","heleviel_mansion_4","heleviel_mansion_5","heleviel_mansion_6","heleviel_mansion_7","heleviel_mansion_8"],
	lira_mansion = ["lira_mansion_1","lira_mansion_2","lira_mansion_3","lira_mansion_4","lira_mansion_5","lira_mansion_6","lira_mansion_7","lira_mansion_8","lira_mansion_9"],
	cali_zephyra = ["ZCEvent_9","ZCEvent_10","ZCEvent_11",],
	cali_act5_pet = ["cali_act5_pet_1","cali_act5_pet_2","cali_act5_pet_3","cali_act5_pet_4","cali_act5_pet_5","cali_act5_pet_6","cali_act5_pet_7","cali_act5_pet_8","cali_act5_pet_9_1","cali_act5_pet_9_2","cali_act5_pet_10"],
	cali_act6_naked = ["cali_act6_naked_1","cali_act6_naked_2","cali_act6_naked_3","cali_act6_naked_4","cali_act6_naked_5","cali_act6_naked_6","cali_act6_naked_7"],
	pre_ritual_blow = ["pre_ritual_blow_1","pre_ritual_blow_2","pre_ritual_blow_3","pre_ritual_blow_4","pre_ritual_7_3_3","pre_ritual_8","pre_ritual_10"],
	zephyra_lilia = ['zephyra_lilia_5', 'zephyra_lilia_6', 'zephyra_lilia_7', 'zephyra_lilia_8', 'zephyra_lilia_9'],
	amelia_sex = ['amelia_sex_1', 'amelia_sex_2', 'amelia_sex_3', 'amelia_sex_4', 'amelia_sex_5'],
	zephyra_disappearance_sex = ['zephyra_disappearance_sex_1', 'zephyra_disappearance_sex_2', 'zephyra_disappearance_sex_3', 'zephyra_disappearance_sex_4', 'zephyra_disappearance_sex_5'],
	zephyra_disappearance_guards = ['zephyra_disappearance_guards_1', 'zephyra_disappearance_guards_2', 'zephyra_disappearance_guards_3', 'zephyra_disappearance_guards_4', 'zephyra_disappearance_guards_5'],
	daisy_wedding = ['daisy_wedding_2_1', 'daisy_wedding_3', 'daisy_wedding_4', 'daisy_wedding_5', 'daisy_wedding_6'],
	cali_wedding = ['cali_wedding_2_1', 'cali_wedding_3', 'cali_wedding_4', 'cali_wedding_5', 'cali_wedding_6'],
	amelia_wedding = ['amelia_wedding_2_1', 'amelia_wedding_3', 'amelia_wedding_4_1', 'amelia_wedding_5', 'amelia_wedding_6'],
	lilia_transform_t = ['lilia_transform_1','lilia_transform_2','lilia_transform_3','lilia_transform_4'],
	lilia_transform_mc = ['lilia_transform_1','lilia_transform_5','lilia_transform_6','lilia_transform_7','lilia_transform_8'],
	lilith_blow = ['lilith_blow_1','lilith_blow_2','lilith_blow_3','lilith_blow_4','lilith_blow_5'],
	lilith_ride = ['lilith_ride_1', 'lilith_ride_2', 'lilith_ride_3', 'lilith_ride_4'],
	lilia_wedding = ['lilia_wedding_2', 'lilia_wedding_3', 'lilia_wedding_4', 'lilia_wedding_5', 'lilia_wedding_6', 'lilia_wedding_7'],
	lilith_wedding = ['lilith_wedding_1', 'lilith_wedding_2', 'lilith_wedding_3', 'lilith_wedding_4', 'lilith_wedding_5', 'lilith_wedding_6'],
	kuro_tome = ['kuro_tome_sex', 'kuro_tome_sex2', 'kuro_tome_sex3', 'kuro_tome_sex4', 'kuro_tome_sex5', 'kuro_tome_sex6', 'kuro_tome_sex7'],
	kuro_hideout = ['kuro_hideout_sex2', 'kuro_hideout_sex3', 'kuro_hideout_sex4', 'kuro_hideout_sex5', 'kuro_hideout_sex6'],
	kuro_zeph_tailjob = ['kuro_zeph_tailjob3', 'kuro_zeph_tailjob4', 'kuro_zeph_tailjob5', 'kuro_zeph_tailjob6', 'kuro_zeph_tailjob7', 'kuro_zeph_tailjob8'],
	kuro_wedding_pussy = ['kuro_wedding_1', 'kuro_wedding_2', 'kuro_wedding_pussy', 'kuro_wedding_pussy2'],
	ana_blow = ['ana_blow_1', 'ana_blow_2', 'ana_blow_3', 'ana_blow_4', 'ana_blow_5'],
	ana_wed = ['anastasia_wedding_1', 'ana_wed_2', 'ana_wed_3', 'ana_wed_4'],
	zephyra_wed = ['zephyra_wedding_1', 'zephyra_wed_2', 'zephyra_wed_3', 'zephyra_wed_4'],
	heleviel_bar_sex = ['heleviel_bar_sex_1', 'heleviel_bar_sex_2', 'heleviel_bar_sex_3', 'heleviel_bar_sex_4', 'heleviel_bar_sex_5', 'heleviel_bar_sex_6', 'heleviel_bar_sex_7', 'heleviel_bar_sex_8', ],
	heleviel_forest_sex = ['heleviel_forest_sex_1', 'heleviel_forest_sex_2', 'heleviel_forest_sex_3', 'heleviel_forest_sex_4'],
	heleviel_wedding = ['heleviel_wedding_1', 'heleviel_wedding_2', 'heleviel_wedding_3', 'heleviel_wedding_4', 'heleviel_wedding_5', 'heleviel_wedding_6', ],
	mae_sex_behind = ['mae_sex_behind_1', 'mae_sex_behind_2', 'mae_sex_behind_3', 'mae_sex_behind_4'],
	mae_sex_ritual = ['mae_ancient_jungle_ritual_1', 'mae_ancient_jungle_ritual_2', 'mae_ancient_jungle_ritual_3', ],
	mae_spirit_northern_ritual = ['mae_spirit_northern_ritual_scene_1', 'mae_spirit_northern_ritual_scene_2', 'mae_spirit_northern_ritual_scene_3', 'mae_spirit_northern_ritual_scene_4', 'mae_spirit_northern_ritual_scene_5', ],
	mae_wedding = ['mae_wedding_1', 'mae_wed_2', 'mae_wed_3', 'mae_wed_4', 'mae_wed_5',],
	jean_wedding = ['jean_wedding_1', 'jean_wed_2', 'jean_wed_3', 'jean_wed_4', 'jean_wed_5', 'jean_wed_6',],
	jean_dream = ['jean_dream_1', 'jean_dream_2', 'jean_dream_3', 'jean_dream_4', 'jean_dream_5', 'jean_dream_6', ],
	rouge_sex = ['rouge_sex_1', 'rouge_sex_2', 'rouge_sex_3', 'rouge_sex_4', 'rouge_sex_5', 'rouge_sex_6', 'rouge_sex_7', 'rouge_sex_8', ],
	erdyna_campfire = ["erdyna_campfire_1","erdyna_campfire_2","erdyna_campfire_3","erdyna_campfire_4","erdyna_campfire_5","erdyna_campfire_6"],
	erdyna_wedding = ["erdyna_wedding_2","erdyna_wedding_3","erdyna_wedding_4","erdyna_wedding_5","erdyna_wedding_6","erdyna_wedding_7","erdyna_wedding_8","erdyna_wedding_9","erdyna_wedding_10","erdyna_wedding_11"],
	lira_bonus_scene1 = ["lira_bonus1_1","lira_bonus1_2","lira_bonus1_3","lira_bonus1_4","lira_bonus1_5"],
	lira_bonus_scene2 = ["lira_bonus2_1","lira_bonus2_2","lira_bonus2_3","lira_bonus2_4","lira_bonus2_5","lira_bonus2_6"],
	kuro_seaside = ["kuro_seaside_leisure_start","kuro_seaside_leisure_office_2","kuro_seaside_leisure_accept","kuro_seaside_leisure_accept_2","kuro_seaside_leisure_refuse","kuro_seaside_leisure_refuse_2","kuro_seaside_leisure_resort","kuro_seaside_leisure_reveal","kuro_seaside_leisure_thanks","kuro_seaside_leisure_thanks_glad","kuro_seaside_leisure_thanks_refused","kuro_seaside_leisure_evening","kuro_seaside_leisure_wits","kuro_seaside_leisure_wits_2","kuro_seaside_leisure_wits_converge","kuro_seaside_leisure_end_company","kuro_seaside_leisure_end_leave"],
}

# These routes already save a distinct CG. Use it for both the thumbnail and
# the unlock so existing profiles can replay exactly the branches they saw.
var cg_replays = {
	daisy_dress_acquired_lewd = {
		cover = "daisy_bj5",
		scenes = ["daisy_dress_acquired_lewd_1", "daisy_dress_acquired_lewd_3", "daisy_dress_acquired_lewd_4_1", "daisy_dress_acquired_lewd_4_2", "daisy_dress_acquired_lewd_4_3", "daisy_dress_acquired_lewd_4_4", "daisy_dress_acquired_lewd_4_5", "daisy_dress_acquired_lewd_4_6"],
	},
	daisy_serve = {
		cover = "daisy_bj4",
		scenes = ["daisy_serve_1_1", "daisy_serve_1_2", "daisy_serve_1_3", "daisy_serve_1_4", "daisy_serve_1_5"],
	},
	daisy_public_2 = {
		cover = "daisy_public3",
		scenes = ["training_complete_fucktoy_1", "training_complete_fucktoy_2", "training_complete_fucktoy_3_2_1", "training_complete_fucktoy_3_2_2", "training_complete_fucktoy_3_2_3", "training_complete_fucktoy_3_2_4"],
	},
	daisy_public_3 = {
		cover = "daisy_public5",
		scenes = ["training_complete_fucktoy_1", "training_complete_fucktoy_2", "training_complete_fucktoy_3_3_1", "training_complete_fucktoy_3_3_2", "training_complete_fucktoy_3_3_3", "training_complete_fucktoy_3_3_4"],
	},
	cali_act4 = {
		cover = "cali_fuck_1",
		scenes = ["cali_act4_mast_1", "cali_act4_mast_2", "cali_act4_mast_3", "cali_act4_mast_4", "cali_act4_mast_5", "cali_act4_mast_6", "cali_act4_fuck_1", "cali_act4_fuck_2"],
	},
	zephyra_bath = {
		cover = "zephyra_bath_1",
		scenes = ["zephyra_bath_1", "zephyra_bath_2", "zephyra_bath_3", "zephyra_bath_4", "zephyra_bath_5"],
	},
	goblin_quest_sex = {
		cover = "stag_sex_1",
		scenes = ["goblin_quest_sex_1", "goblin_quest_sex_2", "goblin_quest_sex_3"],
	},
	mae_act2_ritual = {
		cover = "mae_scene6",
		scenes = ["ritual_2", "ritual_3", "ritual_4", "ritual_5", "ritual_6_1_1", "ritual_6_1_2"],
	},
	mae_ritual_velhorn = {
		cover = "mae_ritual_4",
		scenes = ["mae_ancient_jungle_ritual_1", "mae_ancient_jungle_ritual_2", "mae_ancient_jungle_ritual_3", "mae_ancient_jungle_ritual_4", "mae_ancient_jungle_ritual_5", "mae_ancient_jungle_ritual_6", "mae_ancient_jungle_ritual_7"],
	},
	kuro_wedding_ass = {
		cover = "kuro_wedding_5",
		scenes = ["kuro_wedding_1", "kuro_wedding_2", "kuro_wedding_ass", "kuro_wedding_ass2"],
	},
	ana_wed_alt = {
		cover = "ana_wed_5",
		scenes = ["anastasia_wedding_1", "ana_wed_5", "ana_wed_6", "ana_wed_7", "ana_wed_8"],
	},
	zephyra_wed_alt = {
		cover = "zephyra_wed_5",
		scenes = ["zephyra_wedding_1", "zephyra_wed_5", "zephyra_wed_6", "zephyra_wed_7"],
	},
}

# These lists contain alternative answers. Keep their original links within the replay.
const BRANCHING_REPLAYS = ["kuro_seaside", "cali_touching", "cali_act4"]

var scenes_order = [
	"anastasia_sex","anastasia_rape","anastasia_execution","lich_aire_talk","lich_aire_talkk","halloween_start",
	"daisy_public","daisy_consensual","daisy_training","amelia_titjob","aire_amelia1","amelia_bondage",
	"anastasia_aire","aire_gryphon","force_cali","cali_touching","xari_encounter","daisy_admirer",
	"daisy_dress_acquired_normal","cali_bj_happy","cali_riding","cali_william_evening","amelia_cali",
	"heleviel", "lilia_sex", "lilia_sex_2", "christmas",
	"heleviel_mansion","lira_mansion", "cali_zephyra","cali_act5_pet","cali_act6_naked","pre_ritual_blow",
	"zephyra_lilia", 'amelia_sex', 'zephyra_disappearance_sex', 'zephyra_disappearance_guards', 'daisy_wedding', 'cali_wedding', 'amelia_wedding', 'lilia_transform_t', 'lilia_transform_mc', 'lilith_blow', 'lilith_ride', 'lilia_wedding', 'lilith_wedding',
	'kuro_tome', 'kuro_hideout', 'kuro_zeph_tailjob', 'kuro_wedding_pussy',
	'ana_blow','ana_wed','zephyra_wed',
	'heleviel_bar_sex', 'heleviel_forest_sex', 'heleviel_wedding',
	'mae_sex_behind', 'mae_sex_ritual', 'mae_spirit_northern_ritual', 'mae_wedding',
	'jean_wedding', 'jean_dream', 'rouge_sex',
	'erdyna_campfire', 'erdyna_wedding', 'lira_bonus_scene1', 'lira_bonus_scene2', 'kuro_seaside'
	]
var story_scenes = ['anastasia_event_alive', 'elven_temple_scene', 'act1_art', 'act2_art', 'act3_art', 'anastasia_event_dead', 'tower', 'christmas25']
var ero_scenes = [
 'anastasia_execution1',
 'lich_aire_talk4',
 'xari_encounter8',
 'daisy_discipline',
 'daisy_bj1',
 'daisy_bj_old_1',
 'daisy_training1',
 'daisy_public1',
 'daisy_bent1',
 'anastasia_sex_1',
 'anastasia_rape_1', 
 'aire_amelia1',
 'amelia_titjob1',
 'amelia_bondage1',
# 'anastasia_aire1', uncomment it when it's possible to unlock this scene in-game
 'aire_ana1',
 'aire_ana4',
 'force_cali1',
 'mae_scene1',
 'mae_scene3',
 'heleviel_bj_1',
 'heleviel1',
 'lilia_sex_1_1',
 'lilia_sex_2_1',
'cali_touching_1',
'cali_fuck_1',
'cali_bj_happy_1',
'cali_riding_1',
'amelia_cali_1',
'halloween_scene',
'christmas_scene',
'lira_sex_1',
'cali_zephyra_1',
'cali_bowl_1',
'cali_bowl_naked_1',
'cali_william_evening_1',
'zephyra_bath_1',
'stag_sex_1',
'zephyra_lilia_1',
'amelia_sex1',
'zephyra_back_1',
'zephyra_facefuck_1',
'daisy_wedding1',
'cali_wedding1',
'amelia_wedding1',
'lilia_transform_1',
'lilith_blow_1',
'lilith_ride_1',
'lilia_wedding_1',
'lilith_wedding_1',
'kuro_book_0_1',
'kuro_top_1',
'kuro_zephyra_1',
'kuro_wedding_1',
'ana_blow_1',
'ana_wed_1',
'zephyra_wed_1',
'heleviel_bar_1' ,
'heleviel_forest_1',
'heleviel_wed_1' ,
'mae_scene8',
'mae_ritual_1',
'mae_northern_1',
'mae_wedding_1',
'jean_wedding_1',
'jean_dream_1',
'rouge_sex_1',
'erdyna_campfire1',
'lira_deflor_1',
'lira_tribal_sex_1',
]
#fill next 2 arrays manually, if needed certain list
var mono_scenes
var char_scenes

var ero_scenes_collection = {
	"anastasia_execution":["anastasia_execution1","anastasia_execution2","anastasia_execution3"],
	"lich_aire_talk":["lich_aire_talk4","lich_aire_talk7"],
	"xari_encounter":["xari_encounter8"],
	"daisy_discipline":["daisy_discipline"],
	"daisy_bj":["daisy_bj1","daisy_bj2","daisy_bj3","daisy_bj4","daisy_bj5","daisy_bj6","daisy_bj8"],
	"daisy_bj_old_":["daisy_bj_old_1","daisy_bj_old_2","daisy_bj_old_3","daisy_bj_old_4","daisy_bj_old_5","daisy_bj_old_6"],
	"daisy_training":["daisy_training1","daisy_training2","daisy_training3","daisy_training4","daisy_training5"],
	"daisy_public":["daisy_public1","daisy_public2","daisy_public3","daisy_public4","daisy_public5"],
	"daisy_bent":['daisy_bent1', 'daisy_bent2', 'daisy_bent3'],
	"anastasia_sex_":['anastasia_sex_1', 'anastasia_sex_2', 'anastasia_sex_3'],
	"anastasia_rape_":['anastasia_rape_1', 'anastasia_rape_2'],
	"aire_amelia":[ 'aire_amelia1', 'aire_amelia2'],
	"amelia_titjob":['amelia_titjob1', 'amelia_titjob2', 'amelia_titjob3'],
	"amelia_bondage":['amelia_bondage1', 'amelia_bondage2', 'amelia_bondage3'],
	"anastasia_aire":['anastasia_aire1', 'anastasia_aire2', 'anastasia_aire3'],
	"aire_ana":['aire_ana1', 'aire_ana2', 'aire_ana3','aire_ana4', 'aire_ana5', 'aire_ana6'],
	"force_cali":['force_cali1', 'force_cali2', 'force_cali3', 'force_cali4', 'force_cali5', 'force_cali6'],
	"mae_scene":['mae_scene1', 'mae_scene2'],
	"mae_scene_ritual":['mae_scene3', 'mae_scene4', 'mae_scene5', 'mae_scene6', 'mae_scene7'],
	"heleviel":[ 'heleviel1', 'heleviel2', 'heleviel3', 'heleviel4'],
	"heleviel_bj_":[ 'heleviel_bj_1', 'heleviel_bj_2', 'heleviel_bj_3'],
	"lilia_sex_1_":['lilia_sex_1_1', 'lilia_sex_1_2', 'lilia_sex_1_3', 'lilia_sex_1_4'],
	"lilia_sex_2_":['lilia_sex_2_1', 'lilia_sex_2_2'],
	"cali_touching_":['cali_touching_1','cali_touching_2','cali_touching_3','cali_touching_4'],
	"cali_fuck_":['cali_fuck_1','cali_fuck_2'],
	"cali_bj_happy_":['cali_bj_happy_1','cali_bj_happy_2','cali_bj_happy_3'],
	"amelia_cali_":['amelia_cali_1','amelia_cali_2','amelia_cali_3'],
	"cali_riding_":['cali_riding_1','cali_riding_2','cali_riding_3'],
	"halloween_scene":["halloween_scene"],
	"christmas_scene":["christmas_scene"],
	"lira_sex_":["lira_sex_1","lira_sex_2","lira_sex_3"],
	"cali_zephyra_":["cali_zephyra_1","cali_zephyra_2"],
	"cali_bowl_":["cali_bowl_1","cali_bowl_2"],
	"cali_bowl_naked_":["cali_bowl_naked_1","cali_bowl_naked_2","cali_bowl_naked_3","cali_bowl_naked_4"],
	"zephyra_bath_":["zephyra_bath_1","zephyra_bath_2","zephyra_bath_4"],
	"stag_sex_":["stag_sex_1","stag_sex_2","stag_sex_3"],
	'zephyra_lilia_' :['zephyra_lilia_1', 'zephyra_lilia_2','zephyra_lilia_3'],
	'amelia_sex':['amelia_sex1', 'amelia_sex2', 'amelia_sex3'],
	'zephyra_back_':['zephyra_back_1', 'zephyra_back_2', 'zephyra_back_3', 'zephyra_back_4'],
	'zephyra_facefuck_':['zephyra_facefuck_1', 'zephyra_facefuck_2', 'zephyra_facefuck_3', 'zephyra_facefuck_4'],
	'daisy_wedding': ['daisy_wedding1', 'daisy_wedding2', 'daisy_wedding3', 'daisy_wedding4'],
	'cali_wedding': ['cali_wedding1', 'cali_wedding2', 'cali_wedding3', 'cali_wedding4'],
	"cali_william_evening_":['cali_william_evening_1','cali_william_evening_2','cali_william_evening_3','cali_william_evening_4','cali_william_evening_5'],
	'amelia_wedding': ['amelia_wedding1', 'amelia_wedding2', 'amelia_wedding3', 'amelia_wedding4'],
	'lilia_transform_' : ['lilia_transform_1','lilia_transform_2','lilia_transform_3','lilia_transform_4','lilia_transform_5','lilia_transform_6','lilia_transform_7'],
	'lilith_blow_' : ['lilith_blow_1','lilith_blow_2','lilith_blow_3','lilith_blow_4'],
	'lilith_ride_' : ['lilith_ride_1', 'lilith_ride_2', 'lilith_ride_3'],
	'lilia_wedding_' : ['lilia_wedding_1', 'lilia_wedding_2', 'lilia_wedding_3', 'lilia_wedding_4', 'lilia_wedding_5', 'lilia_wedding_6', 'lilia_wedding_7', ],
	'lilith_wedding_' : ['lilith_wedding_1', 'lilith_wedding_2', 'lilith_wedding_3', 'lilith_wedding_4', 'lilith_wedding_5',],
	'kuro_book_0_' : ['kuro_book_0_1', 'kuro_book_0_2', 'kuro_book_0_3', 'kuro_book_0_4', 'kuro_book_0_5'],
	'kuro_top_' : ['kuro_top_1', 'kuro_top_2', 'kuro_top_3', 'kuro_top_4', 'kuro_top_5'],
	'kuro_zephyra_' : ['kuro_zephyra_1', 'kuro_zephyra_2', 'kuro_zephyra_3', 'kuro_zephyra_4', 'kuro_zephyra_5'],
	'kuro_wedding_' : ['kuro_wedding_1', 'kuro_wedding_2', 'kuro_wedding_3', 'kuro_wedding_4', 'kuro_wedding_5', 'kuro_wedding_6'],
	'ana_blow_': ['ana_blow_1', 'ana_blow_2', 'ana_blow_4', 'ana_blow_5'],
	'ana_wed_': ['ana_wed_1', 'ana_wed_2', 'ana_wed_3', 'ana_wed_4', 'ana_wed_5', 'ana_wed_6', 'ana_wed_7'],
	'zephyra_wed_': ['zephyra_wed_1', 'zephyra_wed_2', 'zephyra_wed_3', 'zephyra_wed_4', 'zephyra_wed_5', 'zephyra_wed_6', 'zephyra_wed_7'],
	'heleviel_bar_' : ['heleviel_bar_1', 'heleviel_bar_2', 'heleviel_bar_3','heleviel_bar_4'],
	'heleviel_forest_' : ['heleviel_forest_1', 'heleviel_forest_2', 'heleviel_forest_3', 'heleviel_forest_4'],
	'heleviel_wed_': ['heleviel_wed_1', 'heleviel_wed_2', 'heleviel_wed_3', 'heleviel_wed_4',],
	'mae_scene_behind': ['mae_scene8','mae_scene9','mae_scene10'],
	'mae_ritual_': ['mae_ritual_1', 'mae_ritual_2', 'mae_ritual_3', 'mae_ritual_4', 'mae_ritual_5', 'mae_ritual_6', 'mae_ritual_7', ],
	'mae_northern_': ['mae_northern_1', 'mae_northern_2', 'mae_northern_3', 'mae_northern_4', 'mae_northern_5', ],
	'mae_wedding_': ['mae_wedding_1', 'mae_wedding_2', 'mae_wedding_4', 'mae_wedding_5', 'mae_wedding_7'],
	'jean_wedding_': ['jean_wedding_1', 'jean_wedding_2', 'jean_wedding_3', 'jean_wedding_4'],
	'jean_dream_': ['jean_dream_1', 'jean_dream_2', 'jean_dream_3', 'jean_dream_4'],
	'rouge_sex_': ['rouge_sex_1', 'rouge_sex_2', 'rouge_sex_3', 'rouge_sex_4', 'rouge_sex_5', 'rouge_sex_6', 'rouge_sex_7', 'rouge_sex_8',],
	'erdyna_campfire': ['erdyna_campfire1', 'erdyna_campfire2', 'erdyna_campfire3', 'erdyna_campfire4'],
	'lira_deflor_': ['lira_deflor_1', 'lira_deflor_2', 'lira_deflor_3', 'lira_deflor_4'],
	'lira_tribal_sex_': ['lira_tribal_sex_1', 'lira_tribal_sex_2', 'lira_tribal_sex_3', 'lira_tribal_sex_4'],
}
#so these arrays are needed for storing order 

var scene_tooltips = {
	anastasia_execution1 = "ANASTASIA_EXECUTION1_SS",
	lich_aire_talk4 = "LICH_AIRE_TALK4_SS",
	xari_encounter8 = "XARI_ENCOUNTER8_SS",
	daisy_discipline = "DAISY_DISCIPLINE_SS", 
	daisy_bj1 = "DAISY_BJ1_SS",
	daisy_bj_old_1 = "DAISY_BJ1_SS",
	daisy_training1 = "DAISY_TRAINING1_SS",
	daisy_public1 = "DAISY_PUBLIC1_SS",
	daisy_bent1 = "DAISY_BENT1_SS",
	anastasia_sex_1 = "ANASTASIA_SEX_1_SS",
	anastasia_rape_1 = "ANASTASIA_RAPE_1_SS",
	aire_amelia1 = "AIRE_AMELIA1_SS",
	amelia_titjob1 = "AMELIA_TITJOB1_SS",
	amelia_bondage1 = "AMELIA_BONDAGE1_SS",
	anastasia_aire1 = "ANASTASIA_AIRE1_SS",
	aire_ana1 = "AIRE_ANA1_SS",
	aire_ana4 = "AIRE_ANA4_SS",
	force_cali1 = "FORCE_CALI1_SS",
	mae_scene1 = "MAE_SCENE1_SS",
	mae_scene3 = "MAE_SCENE3_SS",
	heleviel1 = "HELEVIEL1_SS",
	lilia_sex_1_1 = "LILIA_SEX_1_3_SS",
	lilia_sex_2_1 = "LILIA_SEX_2_1_SS",
	cali_touching_1 = "CALI_TOUCHING_1_SS",
	cali_fuck_1 = "CALI_TAMING_QUEST_NAME",
	cali_bj_happy_1 = "CALI_BJ_HAPPY_1_SS",
	cali_riding_1 = "CALI_RIDING_1_SS",
	amelia_cali_1 = "CALI_AMELIA_SS",
	halloween_scene = "HALLOWEEN_SCENE_SS",
	christmas_scene = "CHRISTMAS_SCENE_SS",
	heleviel_bj_1 = "HELEVIEL_MANSION_SS",
	lira_sex_1 = "LIRA_SEX_1_SS",
	cali_zephyra_1 = "CALI_ZEPHYRA_1_SS",
	cali_bowl_1 = "CALI_BOWL_1_SS",
	cali_bowl_naked_1 = "CALI_BOWL_NAKED_1_SS",
	zephyra_bath_1 = "ZEPHYRA_BATH_1_SS",
	stag_sex_1 = "STAG_SEX_1_SS",
	zephyra_lilia_1 = "ZEPHYRA_LILIA_1_SS",
	amelia_sex1 = "AMELIA_SEX_1_SS",
	zephyra_back_1 = "ZEPHYRA_DISAPPEARANCE_SEX_1_SS",
	zephyra_facefuck_1 = "ZEPHYRA_DISAPPEARANCE_GUARDS_1_SS",
	daisy_wedding1 = "DAISY_WEDDING_SS",
	cali_wedding1 = "CALI_WEDDING_SS",
	cali_william_evening_1 = "CALI_WILLIAM_SS",
	anastasia_event_alive = "ANASTASIA_EVENT_ALIVE_SS",
	elven_temple_scene = "ELVEN_TEMPLE_SCENE_SS",
	act1_art = "ACT1_ART_SS",
	act2_art = "ACT2_ART_SS",
	amelia_wedding1 = "AMELIA_WEDDING_SS",
	lilia_transform_1 = "LILIA_TRANSFORM_SS",
	lilith_blow_1 = "LILITH_BLOW_SS",
	lilith_ride_1 = "LILITH_RIDE_SS",
	lilia_wedding_1 = "LILIA_WEDDING_SS",
	lilith_wedding_1 = "LILITH_WEDDING_SS",
	kuro_book_0_1 = "KURO_BOOK_SS",
	kuro_top_1 = "KURO_TOP_SS",
	kuro_zephyra_1 = "KURO_ZEPHYRA_SS",
	kuro_wedding_1 = "KURO_WEDDING_SS",
	ana_blow_1 = "ANASTASIA_BLOWJOB_SS",
	ana_wed_1 = "ANASTASIA_WEDDING_SS",
	zephyra_wed_1 = "ZEPHYRA_WEDDING_SS",
	heleviel_bar_1 = "HELEVIEL_BAR_SS",
	heleviel_forest_1 = "HELEVIEL_FOREST_SS",
	heleviel_wed_1 = "HELEVIEL_WEDDING_SS",
	mae_scene8 = "MAE_BEHIND_SS",
	mae_ritual_1 = "MAE_RITUAL_SS",
	mae_northern_1 = "MAE_NORTHERN_SS",
	mae_wedding_1 = "MAE_WEDDING_SS",
	jean_wedding_1 = "JEAN_WEDDING_SS",
	jean_dream_1 = "JEAN_DREAM_SS",
	rouge_sex_1 = "ROUGE_SEX_SS",
	erdyna_campfire1 = "ERDYNA_CAMPFIRE_SS",
	lira_deflor_1 = _quest_tooltip("LIRA_BONUS1_SS", "LIRA_QUEST_1_NAME"),
	lira_tribal_sex_1 = _quest_tooltip("LIRA_BONUS2_SS", "LIRA_QUEST2_QUEST_NAME"),
}


var close_template = {
	code = 'close',
	text = "DIALOGUECLOSE",
	type = 'next_dialogue',
	reqs = [],
	dialogue_argument = 1,
}
var continue_template = {
	code = '',
	text = "DIALOGUECONTINUE",
	type = 'next_dialogue',
	reqs = [],
	dialogue_argument = 1,
}

func _quest_tooltip(hint_key, quest_name_key):
	return quest_name_key if tr(hint_key) == hint_key else hint_key


func _ready():
	if globals.CENSORMODE:
		return
	for list in scenes.values():
		process_scene_seq(list)
	for id in cg_replays:
		scenes[id] = cg_replays[id].scenes
		scenes_order.append(id)
	for id in scenes:
		process_scene_seq(id)
	if mono_scenes == null:
		mono_scenes = images.scenes.keys()
	if char_scenes == null:
		char_scenes = images.sprites.keys()


func unlocked_replays():
	var progress = input_handler.progress_data
	var unlocked = progress.gallery_seq.duplicate()
	for id in cg_replays:
		if progress.ero_scenes.has(cg_replays[id].cover):
			input_handler.append_not_duplicate(unlocked, id)
	# Earlier builds saved the short wedding IDs and only the beach sprite and outfit.
	# Resetting the gallery clears characters but deliberately keeps outfits.
	if unlocked.has("mae_wed"):
		input_handler.append_not_duplicate(unlocked, "mae_wedding")
	if unlocked.has("jean_wed"):
		input_handler.append_not_duplicate(unlocked, "jean_wedding")
	if progress.characters.has("kuro_beach") and input_handler.is_unique_sprite_unlocked("kuro", "beach"):
		input_handler.append_not_duplicate(unlocked, "kuro_seaside")
	return unlocked


func unlocked_cgs(start):
	# Mae has three series with the same prefix. Aire has two entry points into one series.
	for series in ero_scenes_collection.values():
		var first = series.find(start)
		if first < 0:
			continue
		var unlocked = []
		for i in range(first, series.size()):
			if input_handler.progress_data.ero_scenes.has(series[i]):
				unlocked.append(series[i])
		return unlocked
	return []


# Shared opening scenes must point to the next step of their own replay.
func replay_code(id, scene):
	var code = scene.scene if scene is Dictionary else scene
	return id + "__" + code + "_gallery"


func process_scene_seq(id):
	var scene_list = scenes[id]
	for i in range(scene_list.size()):
		var scene = scene_list[i]
		var data
		var scname
		if typeof(scene) == TYPE_STRING:
			scname = scene
			data = scenedata.scenedict[scname].duplicate(true)
		elif typeof(scene) == TYPE_DICTIONARY:
			scname = scene.scene
			data = scenedata.scenedict[scname].duplicate(true)
			if scene.has("variant"):
				data = data.variations[scene.variant]
				data.erase("reqs")
			if scene.has("previous_option"):
				var temp_text = []
				for line in data.text:
					if line.has("previous_dialogue_option") and line.previous_dialogue_option != data.previous_option: continue
					if line.has("previous_dialogue_option"): line.erase("previous_dialogue_option")
					
					temp_text.push_back(line)
				data.text = temp_text
			#2add syntax for passing reqs
		else:
			print("error in template")
			return
		for line in data.text: # doesnt work with variations
			if line is Dictionary and line.has("reqs"): 
				line.reqs.clear()
		for line in data.text:
			if line is Dictionary and line.has("bonus_effects"): 
				line.erase("bonus_effects")
		data.erase("save_scene_to_gallery")
		data.erase("unlocked_char_sprites")
		data.erase("common_effects")
		data.erase("bonus_effects")
		var next = scene_list[i + 1] if i + 1 < scene_list.size() else "close"
		if next is Dictionary:
			next = next.scene
		var new_options = []
		for option in data.options:
			if id in BRANCHING_REPLAYS:
				if option.get("disabled", false): continue
				if option.code != "close" and !scene_list.has(option.code): continue
			elif option.code != next or !new_options.empty():
				continue
			var toption = option.duplicate(true)
			if toption.has("reqs"): toption.reqs.clear()
			toption.erase("bonus_effects")
			if toption.code != "close":
				toption.code = replay_code(id, toption.code)
			new_options.push_back(toption)
		if new_options.empty():
			if next == "close":
				new_options.push_back(close_template.duplicate())
			else:
				var option = continue_template.duplicate()
				option.code = replay_code(id, next)
				new_options.push_back(option)
		data.options = new_options
		scenedata.scenedict[replay_code(id, scname)] = data


func play_scene(index):
	input_handler.interactive_message(replay_code(index, scenes[index][0]), '', {})


func get_image_for_seq(id):
	if cg_replays.has(id):
		return cg_replays[id].cover
	for scene in scenes[id]:
		var data = scenedata.scenedict[replay_code(id, scene)]
		if data.has("custom_background"):
			if data.custom_background in ['whitescreen', 'blackscreen']:
				continue
			return data.custom_background
	return null


func get_replay_thumbnail(id):
	var background = get_image_for_seq(id)
	if background != null:
		return images.get_background(background)
	# Sprite-only scenes such as Erdyna's wedding have no fullscreen artwork.
	var first = scenedata.scenedict[replay_code(id, scenes[id][0])]
	return images.get_portrait(first.get("character", ""))


func unlock_all():
	for sc in story_scenes:
		if !input_handler.progress_data.story_scenes.has(sc):
			input_handler.progress_data.story_scenes.push_back(sc)
	for collection in ero_scenes_collection.values():
		for sc in collection:
			if !input_handler.progress_data.ero_scenes.has(sc):
				input_handler.progress_data.ero_scenes.push_back(sc)
	for sc in scenes_order:
		if !input_handler.progress_data.gallery_seq.has(sc):
			input_handler.progress_data.gallery_seq.push_back(sc)
	for sc in mono_scenes:
		if !input_handler.progress_data.monochrome.has(sc):
			input_handler.progress_data.monochrome.push_back(sc)
	for sc in char_scenes:
		if !input_handler.progress_data.characters.has(sc):
			input_handler.progress_data.characters.push_back(sc)
	input_handler.store_progress()
