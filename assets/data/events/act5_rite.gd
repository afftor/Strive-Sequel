extends Reference
#Act 5, page 06 of helper stuff/Act 5: the rite after the defense, the White Stag at the wayside, the road south.
#Every scene that ends the temple goes on to the Stag if she was freed (the siege happened), else straight to the road.
#The intimate scenes have no art yet and fade out with a black transition.
var data = {
	act5_heleviel_after_1 = {
		reqs = [],
		image = null,
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_AFTER_1",
		options = [
			{code = "act5_heleviel_after_2", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue", bonus_effects = [{code = "screen_black_transition", value = 1}]}
		]
	},
	act5_heleviel_after_2 = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_AFTER_2",
		options = [
			{code = "act5_heleviel_after_3", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_heleviel_after_3 = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_AFTER_3",
		options = [
			#the border and payment terms: the draft names no sum, 3000 is a placeholder
			{code = "act5_heleviel_after_4", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act5HelevielTerms", check = true}], type = "next_dialogue", bonus_effects = [{code = "money_change", operant = "+", value = 3000}]},
			{code = "act5_heleviel_after_4", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act5HelevielTerms", check = false}], type = "next_dialogue"}
		]
	},
	act5_heleviel_after_4 = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = [
			{text = "ACT5_HELEVIEL_AFTER_4", reqs = []},
			{text = "ACT5_HELEVIEL_AFTER_TERMS", reqs = [{type = "decision", value = "Act5HelevielTerms", check = true}]},
			{text = "ACT5_HELEVIEL_AFTER_BODY", reqs = [{type = "decision", value = "Act5HelevielBodyPrice", check = true}]}
		],
		options = [
			{code = "act5_stag_wayside", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act5HelevielBodyPrice", check = false}, {type = "decision", value = "Act5StagFreed", check = true}], type = "next_dialogue"},
			{code = "act5_set_out_dwarves", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act5HelevielBodyPrice", check = false}, {type = "decision", value = "Act5StagFreed", check = false}], type = "next_dialogue"},
			{code = "act5_heleviel_altar", text = "ACT5_HELEVIEL_OPT_PROMISE", reqs = [{type = "decision", value = "Act5HelevielBodyPrice", check = true}], type = "next_dialogue"},
			{code = "act5_heleviel_leave", text = "ACT5_HELEVIEL_OPT_HURRY", reqs = [{type = "decision", value = "Act5HelevielBodyPrice", check = true}], type = "next_dialogue"}
		]
	},
	act5_heleviel_altar = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_ALTAR",
		options = [
			{code = "act5_stag_wayside", text = "ACT5_HELEVIEL_OPT_STOPPED", reqs = [{type = "decision", value = "Act5StagFreed", check = true}], type = "next_dialogue", bonus_effects = [{code = "screen_black_transition", value = 1}]},
			{code = "act5_set_out_dwarves", text = "ACT5_HELEVIEL_OPT_STOPPED", reqs = [{type = "decision", value = "Act5StagFreed", check = false}], type = "next_dialogue", bonus_effects = [{code = "screen_black_transition", value = 1}]},
			{code = "act5_stag_wayside", text = "ACT5_HELEVIEL_OPT_QUIET", reqs = [{type = "decision", value = "Act5StagFreed", check = true}], type = "next_dialogue", bonus_effects = [{code = "screen_black_transition", value = 1}]},
			{code = "act5_set_out_dwarves", text = "ACT5_HELEVIEL_OPT_QUIET", reqs = [{type = "decision", value = "Act5StagFreed", check = false}], type = "next_dialogue", bonus_effects = [{code = "screen_black_transition", value = 1}]}
		]
	},
	act5_heleviel_leave = {
		reqs = [],
		character = "heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_LEAVE",
		options = [
			{code = "act5_stag_wayside", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act5StagFreed", check = true}], type = "next_dialogue"},
			{code = "act5_set_out_dwarves", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act5StagFreed", check = false}], type = "next_dialogue"}
		]
	},
	act5_lira_after_1 = {
		reqs = [],
		character = "lira_priestess",
		tags = ["dialogue_scene", "master_translate"],
		text = [
			{text = "ACT5_LIRA_AFTER_1", reqs = []},
			{text = "ACT5_LIRA_AFTER_1_HELEVIEL", reqs = [{type = "unique_character_at_location", name = "heleviel", location = "elf_capital", check = true}]},
			{text = "ACT5_LIRA_AFTER_1_MEET", reqs = []}
		],
		options = [
			{code = "act5_lira_after_2", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_lira_after_2 = {
		reqs = [],
		character = "lira_priestess",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_LIRA_AFTER_2",
		options = [
			{code = "act5_lira_alone", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_lira_alone = {
		reqs = [],
		character = "lira_priestess",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_LIRA_ALONE",
		options = [
			{code = "act5_lira_quiet", text = "ACT5_LIRA_OPT_HOLD", reqs = [], type = "next_dialogue"},
			{code = "act5_lira_stay", text = "ACT5_LIRA_OPT_KISS", reqs = [], type = "next_dialogue"},
			{code = "act5_stag_wayside", text = "ACT5_LIRA_OPT_GO", reqs = [{type = "decision", value = "Act5StagFreed", check = true}], type = "next_dialogue"},
			{code = "act5_set_out_dwarves", text = "ACT5_LIRA_OPT_GO", reqs = [{type = "decision", value = "Act5StagFreed", check = false}], type = "next_dialogue"}
		]
	},
	act5_lira_quiet = {
		reqs = [],
		character = "lira_priestess",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_LIRA_QUIET",
		options = [
			{code = "act5_stag_wayside", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act5StagFreed", check = true}], type = "next_dialogue"},
			{code = "act5_set_out_dwarves", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act5StagFreed", check = false}], type = "next_dialogue"}
		]
	},
	act5_lira_stay = {
		reqs = [],
		character = "lira_priestess",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_LIRA_STAY",
		options = [
			#Heleviel walks in only if she came to Eldewyn with the party and her own questline is done
			{code = "act5_heleviel_interrupt", text = "DIALOGUECONTINUE", reqs = [{type = "unique_character_at_location", name = "heleviel", location = "elf_capital", check = true}, {type = "decision", value = "HelevielTrainingFinished", check = true}], type = "next_dialogue"},
			{code = "act5_stag_wayside", text = "DIALOGUECONTINUE", reqs = [{type = "unique_character_at_location", name = "heleviel", location = "elf_capital", check = false}, {type = "decision", value = "HelevielTrainingFinished", check = false, orflag = true}, {type = "decision", value = "Act5StagFreed", check = true}], type = "next_dialogue", bonus_effects = [{code = "screen_black_transition", value = 1}]},
			{code = "act5_set_out_dwarves", text = "DIALOGUECONTINUE", reqs = [{type = "unique_character_at_location", name = "heleviel", location = "elf_capital", check = false}, {type = "decision", value = "HelevielTrainingFinished", check = false, orflag = true}, {type = "decision", value = "Act5StagFreed", check = false}], type = "next_dialogue", bonus_effects = [{code = "screen_black_transition", value = 1}]}
		]
	},
	act5_heleviel_interrupt = {
		reqs = [],
		character = "$heleviel",
		character2 = "lira_priestess",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_INTERRUPT",
		options = [
			{code = "act5_lira_answer", text = "ACT5_HELEVIEL_INTERRUPT_OPT_FREYA", reqs = [], type = "next_dialogue"},
			{code = "act5_stag_wayside", text = "ACT5_HELEVIEL_INTERRUPT_OPT_STOP", reqs = [{type = "decision", value = "Act5StagFreed", check = true}], type = "next_dialogue"},
			{code = "act5_set_out_dwarves", text = "ACT5_HELEVIEL_INTERRUPT_OPT_STOP", reqs = [{type = "decision", value = "Act5StagFreed", check = false}], type = "next_dialogue"}
		]
	},
	act5_lira_answer = {
		reqs = [],
		character = "lira_priestess",
		character2 = "$heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_LIRA_ANSWER",
		options = [
			{code = "act5_heleviel_stays", text = "ACT5_LIRA_OPT_INVITE", reqs = [{type = "unique_character_checks", name = "heleviel", value = [{code = "stat", stat = "consent", operant = "gte", value = 5}]}], type = "next_dialogue"},
			{code = "act5_heleviel_leaves", text = "ACT5_LIRA_OPT_MOMENT", reqs = [{type = "unique_character_checks", name = "heleviel", value = [{code = "stat", stat = "consent", operant = "gte", value = 5}]}], type = "next_dialogue"},
			{code = "act5_heleviel_leaves", text = "DIALOGUECONTINUE", reqs = [{type = "unique_character_checks", name = "heleviel", value = [{code = "stat", stat = "consent", operant = "lt", value = 5}]}], type = "next_dialogue"}
		]
	},
	act5_heleviel_stays = {
		reqs = [],
		character = "$heleviel",
		character2 = "lira_priestess",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_STAYS",
		options = [
			{code = "act5_stag_wayside", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act5StagFreed", check = true}], type = "next_dialogue", bonus_effects = [{code = "screen_black_transition", value = 1}]},
			{code = "act5_set_out_dwarves", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act5StagFreed", check = false}], type = "next_dialogue", bonus_effects = [{code = "screen_black_transition", value = 1}]}
		]
	},
	act5_heleviel_leaves = {
		reqs = [],
		character = "lira_priestess",
		character2 = "$heleviel",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_HELEVIEL_LEAVES",
		options = [
			{code = "act5_stag_wayside", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act5StagFreed", check = true}], type = "next_dialogue", bonus_effects = [{code = "screen_black_transition", value = 1}]},
			{code = "act5_set_out_dwarves", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act5StagFreed", check = false}], type = "next_dialogue", bonus_effects = [{code = "screen_black_transition", value = 1}]}
		]
	},
	act5_stag_wayside = {
		reqs = [],
		character = "white_stag",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_STAG_WAYSIDE",
		options = [
			#a persuasion challenge; with no one able to persuade, only "go home" is left
			{code = "act5_stag_joins", text = "ACT5_STAG_OPT_PERSUADE", reqs = [], type = "next_dialogue", select_person = true, person_reqs = [{code = "is_at_location", value = "elf_capital", check = true}], challenge = "persuasion", not_hide = true},
			{code = "act5_stag_home", text = "ACT5_STAG_OPT_HOME", reqs = [], type = "next_dialogue"}
		]
	},
	#recruiting her is a separate task (a new unique character); for now only the decision is kept
	act5_stag_joins = {
		reqs = [],
		character = "white_stag",
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "decision", value = "Act5StagRecruited"}
		],
		text = "ACT5_STAG_JOINS",
		options = [
			{code = "act5_set_out_dwarves", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_stag_home = {
		reqs = [],
		character = "white_stag",
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "decision", value = "Act5StagReturned"}
		],
		text = "ACT5_STAG_HOME",
		options = [
			{code = "act5_set_out_dwarves", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_set_out_dwarves = {
		reqs = [],
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "progress_quest", value = "act5_main_quest", stage = "go_dwarves"}
		],
		text = "ACT5_SET_OUT_DWARVES",
		options = [
			{code = "close", text = "DIALOGUECLOSE", reqs = [], type = "next_dialogue", bonus_effects = [{code = "update_city"}]}
		]
	},
}
