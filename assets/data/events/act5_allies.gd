extends Reference
#Act 5, page 04 of helper stuff/Act 5: House Thalendir, Savra and Mae, the rot in the forest
var data = {
	#three entries from the elf capital's "Ask House Thalendir for help" (worlddata elf_capital)
	act5_thalendir_force = {
		reqs = [],
		image = null,
		character = "vaeloria",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_THALENDIR_FORCE",
		options = [
			{code = "close", text = "DIALOGUECLOSE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_thalendir_heleviel = {
		reqs = [],
		character = "vaeloria",
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "decision", value = "Act5ThalendirJoined"}
		],
		text = [
			{text = "ACT5_THALENDIR_HALL", reqs = []},
			{text = "ACT5_THALENDIR_HELEVIEL", reqs = []}
		],
		options = [
			{code = "close", text = "DIALOGUECLOSE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_thalendir_lira = {
		reqs = [],
		character = "vaeloria",
		tags = ["dialogue_scene", "master_translate"],
		text = [
			{text = "ACT5_THALENDIR_HALL", reqs = []},
			{text = "ACT5_THALENDIR_LIRA", reqs = []}
		],
		options = [
			{code = "close", text = "DIALOGUECLOSE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_savra_1 = {
		reqs = [],
		character = "savra",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SAVRA_1",
		options = [
			#Mae's shaman questline done: help without a check or a price, in person or by her note
			{code = "act5_savra_mae", text = "DIALOGUECONTINUE", reqs = [{type = "quest_completed", name = "mae_spirit_quest", check = true}, {type = "unique_character_at_location", name = "mae", location = "beastkin_capital", check = true}], type = "next_dialogue"},
			{code = "act5_savra_note", text = "DIALOGUECONTINUE", reqs = [{type = "unique_character_at_location", name = "mae", location = "beastkin_capital", check = false}, {type = "quest_completed", name = "mae_spirit_quest", check = true}], type = "next_dialogue"},
			{code = "act5_savra_ask", text = "DIALOGUECONTINUE", reqs = [{type = "quest_completed", name = "mae_spirit_quest", check = false}], type = "next_dialogue"}
		]
	},
	act5_savra_mae = {
		reqs = [],
		character = "savra",
		character2 = "$mae",
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "decision", value = "Act5BeastkinJoined"}
		],
		text = "ACT5_SAVRA_MAE",
		options = [
			{code = "act5_savra_forest", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_savra_note = {
		reqs = [],
		character = "savra",
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "decision", value = "Act5BeastkinJoined"}
		],
		text = "ACT5_SAVRA_NOTE",
		options = [
			{code = "act5_savra_forest", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_savra_ask = {
		reqs = [],
		character = "savra",
		tags = ["dialogue_scene", "master_translate"],
		text = [
			{text = "ACT5_SAVRA_ASK", reqs = []},
			{text = "ACT5_SAVRA_ASK_HELEVIEL", reqs = [{type = "decision", value = "LiraPriestess", check = false}]},
			{text = "ACT5_SAVRA_ASK_LIRA", reqs = [{type = "decision", value = "LiraPriestess", check = true}]}
		],
		options = [
			#a persuasion challenge: someone in the party with a persuasion attempt left speaks for you
			{code = "act5_savra_agrees", text = "ACT5_SAVRA_OPT_PERSUADE", reqs = [], type = "next_dialogue", dialogue_argument = 1, select_person = true, person_reqs = [{code = "is_at_location", value = "beastkin_capital", check = true}], challenge = "persuasion", not_hide = true},
			{code = "act5_savra_agrees", text = "ACT5_SAVRA_OPT_PAY", reqs = [{type = "has_money", value = 10000}], type = "next_dialogue", dialogue_argument = 2, not_hide = true, bonus_effects = [{code = "money_change", operant = "-", value = 10000}]},
			{code = "act5_savra_forest", text = "ACT5_SAVRA_OPT_NEVERMIND", reqs = [], type = "next_dialogue"}
		]
	},
	#a later visit, until the hunters agree (the beastkin_capital action stays while they have not)
	act5_savra_return = {
		reqs = [],
		character = "savra",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SAVRA_RETURN",
		options = [
			{code = "act5_savra_agrees", text = "ACT5_SAVRA_OPT_PERSUADE", reqs = [], type = "next_dialogue", dialogue_argument = 1, select_person = true, person_reqs = [{code = "is_at_location", value = "beastkin_capital", check = true}], challenge = "persuasion", not_hide = true},
			{code = "act5_savra_agrees", text = "ACT5_SAVRA_OPT_PAY", reqs = [{type = "has_money", value = 10000}], type = "next_dialogue", dialogue_argument = 2, not_hide = true, bonus_effects = [{code = "money_change", operant = "-", value = 10000}]},
			{code = "close", text = "ACT5_SAVRA_OPT_NEVERMIND", reqs = [], type = "next_dialogue"}
		]
	},
	act5_savra_agrees = {
		reqs = [],
		character = "savra",
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "decision", value = "Act5BeastkinJoined"}
		],
		text = [
			{text = "ACT5_SAVRA_AGREES_PERSUADED", reqs = [], previous_dialogue_option = 1},
			{text = "ACT5_SAVRA_AGREES_GOLD", reqs = [], previous_dialogue_option = 2}
		],
		options = [
			{code = "act5_savra_forest", text = "DIALOGUECONTINUE", reqs = [{type = "dialogue_seen", value = "ACT5_SAVRA_FOREST", check = false}], type = "next_dialogue"},
			{code = "close", text = "DIALOGUECLOSE", reqs = [{type = "dialogue_seen", value = "ACT5_SAVRA_FOREST", check = true}], type = "next_dialogue"}
		]
	},
	act5_savra_forest = {
		reqs = [],
		character = "savra",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SAVRA_FOREST",
		options = [
			{code = "act5_savra_trail", text = "ACT5_SAVRA_OPT_LOOK", reqs = [], type = "next_dialogue"},
			{code = "close", text = "ACT5_SAVRA_OPT_NO_TIME", reqs = [], type = "next_dialogue"}
		]
	},
	act5_savra_trail = {
		reqs = [],
		character = "savra",
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "progress_quest", value = "act5_forest_quest", stage = "find_rot"},
			{code = "make_quest_location", value = "quest_act5_blighted_grove"}
		],
		text = "ACT5_SAVRA_TRAIL",
		options = [
			{code = "close", text = "DIALOGUECLOSE", reqs = [], type = "next_dialogue", bonus_effects = [{code = "update_city"}]}
		]
	},
	act5_grove_1 = {
		reqs = [],
		image = null,
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_GROVE_1",
		options = [
			{code = "quest_fight", args = "act5_grove_demons", text = "DIALOGUEFIGHTOPTION", reqs = [], type = "next_dialogue"},
			{code = "close", text = "ACT5_OPT_LEAVE_FOR_NOW", reqs = [], type = "next_dialogue"}
		]
	},
	#the act 2 White Stag (white_stag_encounter_* in act2_finish.gd)
	act5_grove_stag = {
		reqs = [],
		character = "white_stag",
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "decision", value = "Act5StagFreed"},
			{code = "complete_quest", value = "act5_forest_quest"}
		],
		text = "ACT5_GROVE_STAG",
		options = [
			{code = "close", text = "DIALOGUECLOSE", reqs = [], type = "next_dialogue", bonus_effects = [{code = "remove_quest_location", value = "quest_act5_blighted_grove"}, {code = "update_city"}]}
		]
	},
}
