extends Reference
#Act 5, page 02 of helper stuff/Act 5: Elisia, the vessel, the sword
var data = {
	act5_elisia_1 = {
		reqs = [],
		image = null,
		character = "elisia",
		tags = ["dialogue_scene", "master_translate"],
		text = [
			{text = "ACT5_ELISIA_1", reqs = []},
			{text = "ACT5_ELISIA_1_ZEPHYRA", reqs = [{type = "quest_completed", name = "zephyra_disappearance_quest", check = true}, {type = "event_seen", value = "kuro3_win", check = false}]},
			{text = "ACT5_ELISIA_1_KURO", reqs = [{type = "quest_completed", name = "zephyra_disappearance_quest", check = false}, {type = "event_seen", value = "kuro3_win", check = true}]},
			{text = "ACT5_ELISIA_1_BOTH", reqs = [{type = "quest_completed", name = "zephyra_disappearance_quest", check = true}, {type = "event_seen", value = "kuro3_win", check = true}]},
			{text = "ACT5_ELISIA_1_WOMAN", reqs = []}
		],
		options = [
			{code = "act5_elisia_hub", text = "ACT5_ELISIA_OPT_WHO", reqs = [], type = "next_dialogue", dialogue_argument = 1},
			{code = "act5_elisia_hub", text = "ACT5_ELISIA_OPT_FAMILIAR", reqs = [], type = "next_dialogue", dialogue_argument = 1}
		]
	},
	act5_elisia_hub = {
		reqs = [],
		character = "elisia",
		tags = ["dialogue_scene", "master_translate"],
		text = [
			{text = "ACT5_ELISIA_INTRO", reqs = [], previous_dialogue_option = 1},
			{text = "ACT5_ELISIA_ANSWER_SWORD", reqs = [], previous_dialogue_option = 2},
			{text = "ACT5_ELISIA_ANSWER_BODY", reqs = [], previous_dialogue_option = 3}
		],
		options = [
			{code = "act5_elisia_hub", text = "ACT5_ELISIA_OPT_SWORD", reqs = [], type = "next_dialogue", dialogue_argument = 2, remove_after_first_use = true},
			{code = "act5_elisia_hub", text = "ACT5_ELISIA_OPT_BODY", reqs = [], type = "next_dialogue", dialogue_argument = 3, remove_after_first_use = true},
			{code = "act5_elisia_stop", text = "ACT5_ELISIA_OPT_STOP", reqs = [], type = "next_dialogue"}
		]
	},
	act5_elisia_stop = {
		reqs = [],
		character = "elisia",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_ELISIA_ANSWER_STOP",
		options = [
			{code = "act5_elisia_choose", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	#the vessel is chosen among the sisters still in the household; Rouge is gone if dismissed in act 4
	act5_elisia_choose = {
		reqs = [],
		character = "elisia",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_ELISIA_CHOOSE",
		options = [
			{code = "act5_sister_zephyra", text = "ACT5_ELISIA_OPT_ZEPHYRA", reqs = [{type = "unique_character_exists", name = "zephyra", check = true}], type = "next_dialogue", bonus_effects = [{code = "decision", value = "Act5SisterZephyra"}]},
			{code = "act5_sister_kuro", text = "ACT5_ELISIA_OPT_KURO", reqs = [{type = "unique_character_exists", name = "kuro", check = true}], type = "next_dialogue", bonus_effects = [{code = "decision", value = "Act5SisterKuro"}]},
			{code = "act5_sister_rouge", text = "ACT5_ELISIA_OPT_ROUGE", reqs = [{type = "unique_character_exists", name = "rouge", check = true}, {type = "decision", value = "Act4RougeDismissed", check = false}], type = "next_dialogue", bonus_effects = [{code = "decision", value = "Act5SisterRouge"}]},
			#no sister left in the household: the scene must still end
			{code = "act5_elisia_final", text = "DIALOGUECONTINUE", reqs = [{type = "unique_character_exists", name = "zephyra", check = false}, {type = "unique_character_exists", name = "kuro", check = false}, {type = "unique_character_exists", name = "rouge", check = false}], type = "next_dialogue"}
		]
	},
	act5_sister_zephyra = {
		reqs = [],
		character = "elisia",
		character2 = "$zephyra",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SISTER_ZEPHYRA",
		options = [
			{code = "act5_elisia_final", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_sister_kuro = {
		reqs = [],
		character = "elisia",
		character2 = "$kuro",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SISTER_KURO",
		options = [
			{code = "act5_elisia_final", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_sister_rouge = {
		reqs = [],
		character = "elisia",
		character2 = "$rouge",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SISTER_ROUGE",
		options = [
			{code = "act5_elisia_final", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_elisia_final = {
		reqs = [],
		character = "elisia",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_ELISIA_FINAL",
		options = [
			{code = "act5_sword_1", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_sword_1 = {
		reqs = [],
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SWORD_1",
		options = [
			{code = "act5_sword_anastasia", text = "DIALOGUECONTINUE", reqs = [{type = "unique_character_exists", name = "anastasia", check = true}], type = "next_dialogue"},
			{code = "act5_set_out_eldewyn", text = "DIALOGUECONTINUE", reqs = [{type = "unique_character_exists", name = "anastasia", check = false}], type = "next_dialogue"}
		]
	},
	act5_sword_anastasia = {
		reqs = [],
		character = "$anastasia",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SWORD_ANASTASIA",
		options = [
			{code = "act5_sword_given", text = "ACT5_SWORD_OPT_GIVE", reqs = [], type = "next_dialogue", bonus_effects = [{code = "decision", value = "Act5SwordAnastasia"}]},
			{code = "act5_sword_kept", text = "ACT5_SWORD_OPT_KEEP", reqs = [], type = "next_dialogue"}
		]
	},
	act5_sword_given = {
		reqs = [],
		character = "$anastasia",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SWORD_GIVEN",
		options = [
			{code = "act5_set_out_eldewyn", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_sword_kept = {
		reqs = [],
		character = "$anastasia",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SWORD_KEPT",
		options = [
			{code = "act5_set_out_eldewyn", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_set_out_eldewyn = {
		reqs = [],
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "progress_quest", value = "act5_main_quest", stage = "go_eldewyn"}
		],
		text = "ACT5_SET_OUT_ELDEWYN",
		options = [
			#the player is still standing in the ruin, so it is removed only on leaving, as act 1 does
			{code = "close", text = "DIALOGUECLOSE", reqs = [], type = "next_dialogue", bonus_effects = [{code = "remove_quest_location", value = "quest_act5_cult_ruin"}, {code = "update_city"}]}
		]
	},
}
