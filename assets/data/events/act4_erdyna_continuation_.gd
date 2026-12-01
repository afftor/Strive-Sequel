extends Reference
var data = {
	act4_erdyna_visit_1 = {
		image = null,
		character = "$erdyna",
		music = "erdyna_theme",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_ERDYNA_VISIT_1",
		options = [
			{
				code = "act4_erdyna_visit_2",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_erdyna_visit_2 = {
		image = "erdyna_hostage",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_ERDYNA_VISIT_2",
		options = [
			{
				code = "act4_erdyna_visit_entry_reply",
				text = "ACT4_ERDYNA_VISIT_2_OPTION_CALM",
				reqs = [],
				type = "next_dialogue",
				dialogue_argument = 1
			},
			{
				code = "act4_erdyna_visit_entry_reply",
				text = "ACT4_ERDYNA_VISIT_2_OPTION_WEAPON",
				reqs = [],
				type = "next_dialogue",
				dialogue_argument = 2
			}
		]
	},

	act4_erdyna_visit_entry_reply = {
		image = null,
		character = "$erdyna",
		character2 = "vaeloria",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = [
			{
				text = "ACT4_ERDYNA_VISIT_ENTRY_REPLY_CALM",
				reqs = [],
				previous_dialogue_option = 1
			},
			{
				text = "ACT4_ERDYNA_VISIT_ENTRY_REPLY_WEAPON",
				reqs = [],
				previous_dialogue_option = 2
			},
			{
				text = "ACT4_ERDYNA_VISIT_ENTRY_REPLY_ANY",
				reqs = []
			}
		],
		options = [
			{
				code = "act4_erdyna_ward_reply",
				text = "ACT4_ERDYNA_WARD_OPTION_WHAT",
				reqs = [],
				type = "next_dialogue",
				dialogue_argument = 1
			},
			{
				code = "act4_erdyna_ward_reply",
				text = "ACT4_ERDYNA_WARD_OPTION_RELEASE",
				reqs = [],
				type = "next_dialogue",
				dialogue_argument = 2
			},
			{
				code = "act4_erdyna_ward_reply",
				text = "ACT4_ERDYNA_WARD_OPTION_DRAGONKIN",
				reqs = [{type = "master_check", value = [{code = "race", race = "dragonkin", check = true}]}],
				type = "next_dialogue",
				dialogue_argument = 3
			}
		]
	},

	act4_erdyna_ward_reply = {
		image = null,
		character = "$erdyna",
		character2 = "vaeloria",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = [
			{
				text = "ACT4_ERDYNA_WARD_REPLY_1",
				reqs = [],
				previous_dialogue_option = 1
			},
			{
				text = "ACT4_ERDYNA_WARD_REPLY_2",
				reqs = [],
				previous_dialogue_option = 2
			},
			{
				text = "ACT4_ERDYNA_WARD_REPLY_3",
				reqs = [],
				previous_dialogue_option = 3
			},
			{
				text = "ACT4_ERDYNA_WARD_REPLY_ANY",
				reqs = []
			}
		],
		options = [
			{
				code = "act4_erdyna_negotiate_intro",
				text = "ACT4_ERDYNA_WARD_OPTION_NEGOTIATE",
				reqs = [],
				type = "next_dialogue"
			},
			{
				code = "act4_erdyna_fight_entry",
				text = "ACT4_ERDYNA_WARD_OPTION_FIGHT",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_erdyna_negotiate_intro = {
		image = null,
		character = "$erdyna",
		character2 = "vaeloria",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_ERDYNA_NEGOTIATE_INTRO",
		options = [
			{
				code = "act4_erdyna_negotiate_hub",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_erdyna_negotiate_hub = {
		image = null,
		character = "$erdyna",
		character2 = "vaeloria",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = [
			{
				text = "ACT4_ERDYNA_NEGOTIATE_HUB_0",
				reqs = [],
				previous_dialogue_option = 0
			},
			{
				text = "ACT4_ERDYNA_NEGOTIATE_HUB_1",
				reqs = [],
				previous_dialogue_option = 1
			},
			{
				text = "ACT4_ERDYNA_NEGOTIATE_HUB_4",
				reqs = [],
				previous_dialogue_option = 4
			}
		],
		options = [
			{
				code = "act4_erdyna_negotiate_hub",
				text = "ACT4_ERDYNA_NEGOTIATE_OPTION_FATE",
				reqs = [],
				dialogue_argument = 1,
				remove_after_first_use = true
			},
			{
				code = "act4_erdyna_fight_entry",
				text = "ACT4_ERDYNA_NEGOTIATE_OPTION_FORCE",
				reqs = [],
				type = "next_dialogue"
			},
			{
				code = "act4_erdyna_archive_request_1",
				text = "ACT4_ERDYNA_NEGOTIATE_OPTION_GATES",
				reqs = [],
				type = "next_dialogue",
				remove_after_first_use = true
			},
			{
				code = "act4_erdyna_negotiate_hub",
				text = "ACT4_ERDYNA_NEGOTIATE_OPTION_FREE",
				reqs = [{type = "dialogue_selected", value = "ACT4_ERDYNA_NEGOTIATE_OPTION_FATE", check = true}],
				dialogue_argument = 4,
				remove_after_first_use = true
			},
			{
				code = "close",
				text = "ACT4_ERDYNA_NEGOTIATE_OPTION_LEAVE",
				reqs = [],
				type = "next_dialogue",
				bonus_effects = [{code = "update_city"}]
			}
		]
	},

	act4_erdyna_fight_entry = {
		image = null,
		character = "vaeloria",
		character2 = "$erdyna",
		music = "threat",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_ERDYNA_FIGHT_ENTRY",
		options = [
			{
				code = "act4_erdyna_negotiate_hub",
				text = "ACT4_ERDYNA_FIGHT_ENTRY_OPTION_DOWN",
				reqs = [],
				type = "next_dialogue"
			},
			{
				code = "quest_fight",
				args = "act4_erdyna_estate_fight",
				text = "DIALOGUEFIGHTOPTION",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_erdyna_fight_win_1 = {
		image = null,
		music = "erdyna_theme",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_ERDYNA_FIGHT_WIN_1",
		options = [
			{
				code = "act4_erdyna_fight_win_2",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_erdyna_fight_win_2 = {
		image = null,
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_ERDYNA_FIGHT_WIN_2",
		options = [
			{
				code = "act4_erdyna_fight_win_3",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_erdyna_fight_win_3 = {
		image = null,
		character = "$erdyna",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_ERDYNA_FIGHT_WIN_3",
		options = [
			{
				code = "act4_erdyna_after_leave_1",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue",
				bonus_effects = [{code = "decision", value = "ThalendirTakenByForce"}]
			}
		]
	},

	act4_erdyna_return_1 = {
		image = null,
		character = "vaeloria",
		music = "erdyna_theme",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_ERDYNA_RETURN_1",
		options = [
			{
				code = "act4_erdyna_records_result_1",
				text = "ACT4_3_RECORDS_RETURN_OPTION_HAND_OVER",
				reqs = [{type = "active_quest_stage", value = "erdyna_quest", stage = "act4_erdyna_records", state = true}],
				type = "next_dialogue"
			},
			{
				code = "close",
				text = "DIALOGUELEAVE",
				reqs = [],
				type = "next_dialogue"
			},
		]
	},

	act4_erdyna_records_result_1 = {
		image = null,
		character = "vaeloria",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_ERDYNA_RECORDS_RESULT_1",
		options = [
			{
				code = "act4_3_records_result_2",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_3_records_result_2 = {
		image = null,
		character = "vaeloria",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_3_RECORDS_RESULT_2",
		options = [
			{
				code = "act4_3_records_negotiation",
				text = "ACT4_3_RECORDS_RESULT_OPTION_ERDYNA",
				reqs = [],
				type = "next_dialogue"
			},
			{
				code = "act4_3_records_fight_entry",
				text = "DIALOGUEFIGHTOPTION",
				reqs = [],
				type = "next_dialogue"
			},
			{
				code = "act4_3_records_leave_erdyna",
				text = "DIALOGUELEAVE",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_3_records_negotiation = {
		image = null,
		character = "vaeloria",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = [
			{
				text = "ACT4_3_RECORDS_NEGOTIATION_0",
				reqs = [],
				previous_dialogue_option = 0
			},
			{
				text = "ACT4_3_RECORDS_CHARM_FAIL",
				reqs = [],
				previous_dialogue_option = 1
			}
		],
		options = [
			{
				code = "act4_3_records_charm_result",
				text = "ACT4_3_RECORDS_OPTION_CHARM",
				reqs = [],
				type = "next_dialogue",
				remove_after_first_use = true
			},
			{
				code = "act4_3_records_bribe",
				text = "ACT4_3_RECORDS_OPTION_BRIBE",
				reqs = [{type = "has_money", value = 5000}],
				type = "next_dialogue",
				bonus_effects = [{code = "money_change", operant = "-", value = 5000}]
			},
			{
				code = "act4_3_records_leave_erdyna",
				text = "ACT4_3_RECORDS_OPTION_LEAVE_ERDYNA",
				reqs = [],
				type = "next_dialogue"
			},
			{
				code = "act4_3_records_fight_entry",
				text = "DIALOGUEFIGHTOPTION",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_3_records_charm_result = {
		image = null,
		character = "vaeloria",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = [
			{
				text = "ACT4_3_RECORDS_CHARM_SUCCESS",
				reqs = [{type = "master_check", value = [{code = "stat", stat = "charm_factor", operant = "gte", value = 6}]}]
			},
			{
				text = "ACT4_3_RECORDS_CHARM_FAIL",
				reqs = [{type = "master_check", value = [{code = "stat", stat = "charm_factor", operant = "lt", value = 6}]}]
			}
		],
		options = [
			{
				code = "act4_3_erdyna_released_1",
				text = "DIALOGUECONTINUE",
				reqs = [{type = "master_check", value = [{code = "stat", stat = "charm_factor", operant = "gte", value = 6}]}],
				type = "next_dialogue",
				bonus_effects = [{code = "decision", value = "ThalendirFreedByRecords"}]
			},
			{
				code = "act4_3_records_negotiation",
				text = "DIALOGUECONTINUE",
				reqs = [{type = "master_check", value = [{code = "stat", stat = "charm_factor", operant = "lt", value = 6}]}],
				type = "next_dialogue",
				dialogue_argument = 1
			}
		]
	},

	act4_3_records_bribe = {
		image = null,
		character = "vaeloria",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_3_RECORDS_BRIBE",
		options = [
			{
				code = "act4_3_erdyna_released_1",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue",
				bonus_effects = [{code = "decision", value = "ThalendirFreedByBribe"}]
			}
		]
	},

	act4_3_records_fight_entry = {
		image = null,
		character = "vaeloria",
		music = "threat",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_3_RECORDS_FIGHT_ENTRY",
		options = [
			{
				code = "quest_fight",
				args = "act4_erdyna_estate_fight",
				text = "DIALOGUEFIGHTOPTION",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_3_erdyna_released_1 = {
		image = null,
		character = "vaeloria",
		character2 = "$erdyna",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_3_ERDYNA_RELEASED_1",
		options = [
			{
				code = "act4_3_erdyna_released_2",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_3_erdyna_released_2 = {
		image = null,
		character = "vaeloria",
		character2 = "$erdyna",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_3_ERDYNA_RELEASED_2",
		options = [
			{
				code = "act4_3_erdyna_released_3",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_3_erdyna_released_3 = {
		image = null,
		character = "$erdyna",
		music = "erdyna_theme",
		tags = ["dialogue_scene", "blackscreen_transition_common", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_3_ERDYNA_RELEASED_3",
		options = [
			{
				code = "act4_erdyna_after_leave_1",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_erdyna_after_leave_1 = {
		image = null,
		character = "$erdyna",
		music = "erdyna_theme",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_ERDYNA_AFTER_LEAVE_1",
		options = [
			{
				code = "act4_erdyna_after_leave_2",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_erdyna_after_leave_2 = {
		image = null,
		character = "$erdyna",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_ERDYNA_AFTER_LEAVE_2",
		options = [
			{
				code = "act4_erdyna_after_leave_reveal",
				text = "ACT4_ERDYNA_AFTER_LEAVE_OPTION_QUIET",
				reqs = [],
				type = "next_dialogue",
				dialogue_argument = 1
			},
			{
				code = "act4_erdyna_after_leave_reveal",
				text = "ACT4_ERDYNA_AFTER_LEAVE_OPTION_DRAGONKIN",
				reqs = [],
				type = "next_dialogue",
				dialogue_argument = 2
			}
		]
	},

	act4_erdyna_after_leave_reveal = {
		image = "erdyna_scars",
		music = 'tragic',
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = [
			{
				text = "ACT4_ERDYNA_AFTER_LEAVE_REVEAL_1",
				reqs = [],
				previous_dialogue_option = 1
			},
			{
				text = "ACT4_ERDYNA_AFTER_LEAVE_REVEAL_2",
				reqs = [],
				previous_dialogue_option = 2
			},
			{
				text = "ACT4_ERDYNA_AFTER_LEAVE_REVEAL_ANY_1",
				reqs = []
			}
		],
		options = [
			{
				code = "act4_erdyna_after_leave_reveal_1b",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_erdyna_after_leave_reveal_1b = {
		image = "erdyna_scars",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_ERDYNA_AFTER_LEAVE_REVEAL_ANY_1B",
		options = [
			{
				code = "act4_erdyna_after_leave_reveal_2",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_erdyna_after_leave_reveal_2 = {
		image = null,
		character = "$erdyna",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = "ACT4_ERDYNA_AFTER_LEAVE_REVEAL_ANY_2",
		options = [
			{
				code = "act4_erdyna_after_leave_hub",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_erdyna_after_leave_hub = {
		image = null,
		character = "$erdyna",
		tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
		reqs = [],
		text = [
			{
				text = "ACT4_ERDYNA_AFTER_LEAVE_HUB_0",
				reqs = [],
				previous_dialogue_option = 0
			},
			{
				text = "ACT4_ERDYNA_AFTER_LEAVE_HUB_1",
				reqs = [],
				previous_dialogue_option = 1
			},
			{
				text = "ACT4_ERDYNA_AFTER_LEAVE_HUB_2",
				reqs = [],
				previous_dialogue_option = 2
			},
			{
				text = "ACT4_ERDYNA_AFTER_LEAVE_HUB_3",
				reqs = [],
				previous_dialogue_option = 3
			},
		],
		options = [
			{
				code = "act4_erdyna_after_leave_hub",
				text = "ACT4_ERDYNA_AFTER_LEAVE_OPTION_GANG",
				reqs = [],
				dialogue_argument = 1,
				remove_after_first_use = true
			},
			{
				code = "act4_erdyna_after_leave_hub",
				text = "ACT4_ERDYNA_AFTER_LEAVE_OPTION_SORRY",
				reqs = [],
				dialogue_argument = 2,
				remove_after_first_use = true
			},
			{
				code = "act4_erdyna_after_leave_hub",
				text = "ACT4_ERDYNA_AFTER_LEAVE_OPTION_HONOR",
				reqs = [],
				dialogue_argument = 3,
				remove_after_first_use = true
			},
			{
				code = "act4_erdyna_flirt_result",
				text = "ACT4_ERDYNA_AFTER_LEAVE_OPTION_FLIRT",
				reqs = [],
				type = "next_dialogue",
				remove_after_first_use = true
			},
			{
				code = "act4_erdyna_campfire_nonflirt",
				text = "ACT4_ERDYNA_AFTER_LEAVE_OPTION_REST",
				reqs = [],
				type = "next_dialogue"
			}
		]
	},

	act4_erdyna_flirt_result = {
		variations = [
			{
				reqs = [{type = "master_check", value = [{code = "stat", stat = "sexuals_factor", operant = "gte", value = 5}]}],
				image = null,
				character = "$erdyna",
				tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
				text = "ACT4_ERDYNA_AFTER_LEAVE_HUB_4_SUCCESS",
				options = [
					{
						code = "erdyna_campfire_1",
						text = "DIALOGUECONTINUE",
						reqs = [],
						type = "next_dialogue"
					}
				]
			},
			{
				reqs = [{type = "master_check", value = [{code = "stat", stat = "sexuals_factor", operant = "lt", value = 5}]}],
				image = null,
				character = "$erdyna",
				tags = ["dialogue_scene", "master_translate", "act4_erdyna"],
				text = "ACT4_ERDYNA_AFTER_LEAVE_HUB_4_FAIL",
				options = [
					{
						code = "act4_erdyna_after_leave_hub",
						text = "DIALOGUECONTINUE",
						reqs = [],
						type = "next_dialogue"
					}
				]
			}
		]
	},
}
