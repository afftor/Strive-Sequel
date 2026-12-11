extends Reference
#Act 5, page 01 of helper stuff/Act 5: out of the palace, Senerus, the ruin and the cultists
var data = {
	act5_opening_1 = {
		reqs = [],
		image = null,
		character = null,
		character2 = null,
		tags = ["dialogue_scene", "master_translate"],
		#on opening, not on a button: a letter that leaves without its button loses the act
		common_effects = [
			{code = "complete_quest", value = "act4_road_project_quest"},
			{code = "progress_quest", value = "act5_main_quest", stage = "find_sword"}
		],
		text = "ACT5_OPENING_1",
		options = [
			{code = "act5_opening_rouge", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act4RougeDismissed", check = false}, {type = "unique_character_exists", name = "rouge", check = true}], type = "next_dialogue"},
			{code = "act5_opening_2", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act4RougeDismissed", check = true}, {type = "unique_character_exists", name = "rouge", check = false, orflag = true}], type = "next_dialogue"}
		]
	},
	act5_opening_rouge = {
		reqs = [],
		character = "$rouge",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_OPENING_ROUGE",
		options = [
			{code = "act5_opening_2", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_opening_2 = {
		reqs = [],
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_OPENING_2",
		options = [
			{code = "act5_senerus_1", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue", bonus_effects = [{code = "screen_black_transition", value = 1}]}
		]
	},
	act5_senerus_1 = {
		reqs = [],
		character = "senerus",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SENERUS_1",
		options = [
			{code = "act5_senerus_2", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_senerus_2 = {
		reqs = [],
		character = "senerus",
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "make_quest_location", value = "quest_act5_cult_ruin"},
			{code = "update_city"}
		],
		text = "ACT5_SENERUS_2",
		options = [
			{code = "close", text = "DIALOGUECLOSE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_ruin_1 = {
		reqs = [],
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_RUIN_1",
		options = [
			{code = "act5_ruin_2", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"},
			{code = "close", text = "ACT5_OPT_LEAVE_FOR_NOW", reqs = [], type = "next_dialogue"}
		]
	},
	act5_ruin_2 = {
		reqs = [],
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_RUIN_2",
		options = [
			{code = "quest_fight", args = "act5_sanctuary_cultists", text = "DIALOGUEFIGHTOPTION", reqs = [], type = "next_dialogue"}
		]
	},
	act5_ruin_after = {
		reqs = [],
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_RUIN_AFTER",
		options = [
			{code = "act5_elisia_1", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
}
