extends Reference
#Act 5, page 03 of helper stuff/Act 5: the road into Eldewyn, Heleviel's and Lira's temple
#The high priestess is the act 2 decision (LiraPriestess / HelevielPriestess), not household membership
var data = {
	act5_eldewyn_1 = {
		reqs = [],
		image = null,
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_ELDEWYN_1",
		options = [
			{code = "act5_eldewyn_2", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"},
			{code = "close", text = "ACT5_OPT_LEAVE_FOR_NOW", reqs = [], type = "next_dialogue"}
		]
	},
	act5_eldewyn_2 = {
		reqs = [],
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_ELDEWYN_2",
		options = [
			{code = "quest_fight", args = "act5_passage_ambush", text = "DIALOGUEFIGHTOPTION", reqs = [{type = "decision", value = "LiraPriestess", check = false}], type = "next_dialogue"},
			{code = "act5_erlen_passage", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "LiraPriestess", check = true}], type = "next_dialogue"}
		]
	},
	act5_erlen_passage = {
		reqs = [],
		character = "erlen",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_ERLEN_PASSAGE",
		options = [
			{code = "act5_erlen_fight", text = "ACT5_ERLEN_OPT_FIGHT", reqs = [], type = "next_dialogue"},
			{code = "act5_lira_1", text = "ACT5_ERLEN_OPT_LEAVE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_erlen_fight = {
		reqs = [],
		character = "erlen",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_ERLEN_FIGHT",
		options = [
			{code = "quest_fight", args = "act5_passage_ambush_erlen", text = "DIALOGUEFIGHTOPTION", reqs = [], type = "next_dialogue"}
		]
	},
	act5_erlen_after = {
		reqs = [],
		character = "erlen",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_ERLEN_AFTER",
		options = [
			{code = "act5_lira_1", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_heleviel_1 = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_1",
		options = [
			{code = "act5_heleviel_offer", text = "ACT5_HELEVIEL_OPT_DISCUSS", reqs = [], type = "next_dialogue"},
			{code = "act5_heleviel_refuse", text = "ACT5_HELEVIEL_OPT_YOUR_WAR", reqs = [], type = "next_dialogue"}
		]
	},
	act5_heleviel_offer = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_OFFER",
		options = [
			{code = "act5_heleviel_price", text = "ACT5_HELEVIEL_OPT_WORTH", reqs = [], type = "next_dialogue"},
			{code = "act5_heleviel_allies", text = "ACT5_HELEVIEL_OPT_FIND", reqs = [], type = "next_dialogue", dialogue_argument = 2},
			{code = "act5_heleviel_refuse", text = "ACT5_HELEVIEL_OPT_ALTAR", reqs = [], type = "next_dialogue"}
		]
	},
	act5_heleviel_price = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_PRICE",
		options = [
			#gone after one try, so a refusal returns here with only the terms and the change of mind
			{code = "act5_heleviel_body", text = "ACT5_HELEVIEL_OPT_BODY", reqs = [], type = "next_dialogue", remove_after_first_use = true},
			{code = "act5_heleviel_terms", text = "ACT5_HELEVIEL_OPT_TERMS", reqs = [], type = "next_dialogue", bonus_effects = [{code = "decision", value = "Act5HelevielTerms"}]},
			{code = "act5_heleviel_allies", text = "ACT5_HELEVIEL_OPT_CHANGED", reqs = [], type = "next_dialogue", dialogue_argument = 1}
		]
	},
	act5_heleviel_body = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = [
			{text = "ACT5_HELEVIEL_BODY_YES", reqs = [{type = "master_check", value = [{code = "stat", stat = "sexuals_factor", operant = "gte", value = 5}]}]},
			{text = "ACT5_HELEVIEL_BODY_NO", reqs = [{type = "master_check", value = [{code = "stat", stat = "sexuals_factor", operant = "lt", value = 5}]}]}
		],
		options = [
			{code = "act5_heleviel_allies", text = "DIALOGUECONTINUE", reqs = [{type = "master_check", value = [{code = "stat", stat = "sexuals_factor", operant = "gte", value = 5}]}], type = "next_dialogue", dialogue_argument = 2, bonus_effects = [{code = "decision", value = "Act5HelevielBodyPrice"}]},
			{code = "act5_heleviel_price", text = "DIALOGUECONTINUE", reqs = [{type = "master_check", value = [{code = "stat", stat = "sexuals_factor", operant = "lt", value = 5}]}], type = "next_dialogue"}
		]
	},
	act5_heleviel_terms = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_TERMS",
		options = [
			{code = "act5_heleviel_allies", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue", dialogue_argument = 2}
		]
	},
	act5_heleviel_allies = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "progress_quest", value = "act5_main_quest", stage = "find_allies"}
		],
		text = [
			{text = "ACT5_HELEVIEL_ALLIES_DROP", reqs = [], previous_dialogue_option = 1},
			{text = "ACT5_HELEVIEL_ALLIES_GOOD", reqs = [], previous_dialogue_option = 2},
			{text = "ACT5_HELEVIEL_ALLIES", reqs = []}
		],
		options = [
			{code = "close", text = "DIALOGUECLOSE", reqs = [], type = "next_dialogue", bonus_effects = [{code = "update_city"}]}
		]
	},
	act5_heleviel_refuse = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_REFUSE",
		options = [
			{code = "act5_heleviel_duel", text = "ACT5_OPT_FORCE", reqs = [], type = "next_dialogue"},
			{code = "act5_heleviel_offer", text = "ACT5_HELEVIEL_OPT_DISCUSS_AGAIN", reqs = [], type = "next_dialogue"}
		]
	},
	act5_heleviel_duel = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_DUEL",
		options = [
			{code = "quest_fight", args = "act5_heleviel_duel", text = "DIALOGUEFIGHTOPTION", reqs = [], type = "next_dialogue"}
		]
	},
	act5_heleviel_duress_1 = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_DURESS_1",
		options = [
			{code = "act5_heleviel_duress_2", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue", bonus_effects = [{code = "screen_black_transition", value = 1}]}
		]
	},
	act5_heleviel_duress_2 = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "decision", value = "Act5RiteForced"}
		],
		text = "ACT5_HELEVIEL_DURESS_2",
		options = [
			{code = "act5_set_out_dwarves", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_lira_1 = {
		reqs = [],
		character = "lira_priestess",
		tags = ["dialogue_scene", "master_translate"],
		text = [
			{text = "ACT5_LIRA_1", reqs = []},
			{text = "ACT5_LIRA_1_HELEVIEL", reqs = [{type = "unique_character_at_location", name = "heleviel", location = "elf_capital", check = true}]},
			{text = "ACT5_LIRA_1_ASK", reqs = []}
		],
		options = [
			{code = "act5_lira_look", text = "ACT5_LIRA_OPT_HELP", reqs = [], type = "next_dialogue"},
			{code = "act5_lira_not_now", text = "ACT5_LIRA_OPT_ALTAR", reqs = [], type = "next_dialogue"}
		]
	},
	act5_lira_not_now = {
		reqs = [],
		character = "lira_priestess",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_LIRA_NOT_NOW",
		options = [
			{code = "act5_lira_surrender_1", text = "ACT5_OPT_FORCE", reqs = [], type = "next_dialogue"},
			{code = "act5_lira_look", text = "ACT5_LIRA_OPT_FINE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_lira_look = {
		reqs = [],
		character = "lira_priestess",
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "progress_quest", value = "act5_main_quest", stage = "find_allies"}
		],
		text = "ACT5_LIRA_LOOK",
		options = [
			{code = "close", text = "DIALOGUECLOSE", reqs = [], type = "next_dialogue", bonus_effects = [{code = "update_city"}]}
		]
	},
	act5_lira_surrender_1 = {
		reqs = [],
		character = "lira_priestess",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_LIRA_SURRENDER_1",
		options = [
			{code = "act5_lira_surrender_2", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue", bonus_effects = [{code = "screen_black_transition", value = 1}]}
		]
	},
	act5_lira_surrender_2 = {
		reqs = [],
		character = "lira_priestess",
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "decision", value = "Act5RiteForced"}
		],
		text = "ACT5_LIRA_SURRENDER_2",
		options = [
			{code = "act5_set_out_dwarves", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
}
