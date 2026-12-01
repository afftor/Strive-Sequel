extends Reference
var data = {
	after_temple_priestess_3 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "$heleviel",
		text = [
			{
				text = "AFTER_TEMPLE_PRIESTESS_3",
				reqs = [

				]
			}
		],
		common_effects = [
			{
				code = "complete_quest",
				value = "temple_quest"
			}
		],
		options = [
			{
				code = "after_temple_priestess_4",
				text = "AFTER_TEMPLE_PRIESTESS_3_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "after_temple_priestess_4",
				text = "AFTER_TEMPLE_PRIESTESS_3_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			}
		]
	},

	after_temple_priestess_4 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "$heleviel",
		text = [
			{
				text = "AFTER_TEMPLE_PRIESTESS_4",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "after_temple_priestess_5_1",
				text = "AFTER_TEMPLE_PRIESTESS_4_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				remove_after_first_use = true
			},
			{
				code = "after_temple_priestess_5_1and2",
				text = "AFTER_TEMPLE_PRIESTESS_4_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			},
			{
				code = "after_temple_priestess_5_1and2",
				text = "AFTER_TEMPLE_PRIESTESS_4_OPTION_3",
				reqs = [

				],
				dialogue_argument = 3,
				type = "next_dialogue"
			}
		]
	},

	after_temple_priestess_5_1 = {
		variations = [
			{
				image = null,
				tags = [
					"dialogue_scene",
					"master_translate"
				],
				reqs = [
					{
						type = "master_check",
						value = [
							{
								code = "sex",
								operant = "neq",
								value = "female"
							}
						]
					}
				],
				character = "$heleviel",
				text = [
					{
						text = "AFTER_TEMPLE_PRIESTESS_5_1_1_BAD",
						reqs = [

						]
					}
				],
				options = [
					{
						code = "after_temple_priestess_5_1and2",
						text = "AFTER_TEMPLE_PRIESTESS_4_OPTION_2",
						reqs = [

						],
						dialogue_argument = 2,
						type = "next_dialogue"
					},
					{
						code = "after_temple_priestess_5_1and2",
						text = "AFTER_TEMPLE_PRIESTESS_4_OPTION_3",
						reqs = [

						],
						dialogue_argument = 3,
						type = "next_dialogue"
					}
				]
			},
			{
				image = null,
				tags = [
					"dialogue_scene",
					"master_translate"
				],
				reqs = [

				],
				character = "$heleviel",
				text = [
					{
						text = "AFTER_TEMPLE_PRIESTESS_5_1_1",
						reqs = [

						]
					}
				],
				options = [
					{
						code = "after_temple_priestess_5_1_2",
						text = "DIALOGUECONTINUE",
						reqs = [

						],
						dialogue_argument = 1,
						type = "next_dialogue"
					}
				]
			}
		]
	},

	after_temple_priestess_5_1_2 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "$heleviel",
		text = [
			{
				text = "AFTER_TEMPLE_PRIESTESS_5_1_2",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "after_temple_priestess_5_1_3",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue",
				change_dialogue_type = 2
			}
		]
	},

	after_temple_priestess_5_1_3 = {
		custom_background = "heleviel1",
		music = 'intimate',
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		common_effects = [
			{
				code = "unique_character_changes",
				value = "heleviel",
				args = [
					{
						code = "tag",
						operant = "remove",
						value = "no_sex"
					}
				]
			}
		],
		text = [
			{
				text = "AFTER_TEMPLE_PRIESTESS_5_1_3",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "after_temple_priestess_5_1_4",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	after_temple_priestess_5_1_4 = {
		custom_background = "heleviel2",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "AFTER_TEMPLE_PRIESTESS_5_1_4",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "after_temple_priestess_5_1_5",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	after_temple_priestess_5_1_5 = {
		custom_background = "heleviel3",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "AFTER_TEMPLE_PRIESTESS_5_1_5",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "after_temple_priestess_5_1_6",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	after_temple_priestess_5_1_6 = {
		custom_background = "heleviel4",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "AFTER_TEMPLE_PRIESTESS_5_1_6",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "after_temple_priestess_5_1and2",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue",
				change_dialogue_type = 1,
				close_speed = 1
			}
		]
	},

	erlen_leon_1 = {
		image = null,
		music = "threat",
		tags = [
			"dialogue_scene",
			"master_translate",
			"blackscreen_transition_common"
		],
		reqs = [

		],
		character = "erlen",
		character2 = "leon",
		text = [
			{
				text = "ERLEN_LEON_1",
				reqs = [

				]
			}
		],
		common_effects = [
			{
				code = "remove_quest_location",
				value = "quest_erlen_location"
			}
		],
		options = [
			{
				code = "erlen_leon_2",
				text = "ERLEN_LEON_1_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "erlen_leon_2",
				text = "ERLEN_LEON_1_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			}
		]
	},

	erlen_leon_2 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "erlen",
		character2 = "leon",
		text = [
			{
				text = "ERLEN_LEON_2",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "erlen_leon_3",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	erlen_leon_3 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate",
			"blackscreen_transition_common"
		],
		reqs = [

		],
		character = "erlen",
		text = [
			{
				text = "ERLEN_LEON_3",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "quest_fight",
				args = "bridge_guards",
				text = "DIALOGUEFIGHTOPTION",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	erlen_leon_4 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "erlen",
		character2 = "leon",
		text = [
			{
				text = "ERLEN_LEON_4",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "ceremony_1",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	ceremony_1 = {
		image = null,
		music = "threat",
		tags = [
			"dialogue_scene",
			"master_translate",
			"blackscreen_transition_common"
		],
		reqs = [

		],
		character = "$heleviel",
		text = [
			{
				text = "CEREMONY_1",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "ceremony_2",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue",
				change_dialogue_type = 2
			}
		]
	},

	ceremony_2 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate",
			"blackscreen_transition_common"
		],
		reqs = [

		],
		custom_background = "elven_temple_scene",
		scene_type = "story_scene",
		save_scene_to_gallery = true,
		common_effects = [
			{
				code = "play_sound",
				value = "doorsmash"
			},
			{
				code = "screen_shake",
				strength = 3,
				length = 0.3
			}
		],
		text = [
			{
				text = "CEREMONY_2",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "ceremony_3",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	ceremony_3 = {
		image = null,
		music = "stop",
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "$heleviel",
		character_alpha = 180,
		character2 = "$lira",
		character2_alpha = 180,
		custom_background = "whitescreen",
		scene_type = "technical_scene",
		save_scene_to_gallery = false,
		text = [
			{
				text = "CEREMONY_3",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "ceremony_heleviel_1",
				text = "CEREMONY_3_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue",
				change_dialogue_type = 1,
				bonus_effects = [
					{
						code = "decision",
						value = "HelevielPriestess"
					}
				]
			},
			{
				code = "ceremony_lira_1",
				text = "CEREMONY_3_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue",
				change_dialogue_type = 1,
				bonus_effects = [
					{
						code = "decision",
						value = "LiraPriestess"
					}
				]
			}
		]
	},

	ceremony_heleviel_1 = {
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		music = "heleviel_theme",
		reqs = [

		],
		character = "erlen",
		character2 = "$heleviel",
		text = "CEREMONY_HELEVIEL_1",
		options = [
			{
				code = "ceremony_heleviel_2",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		],
		common_effects = [
			{
				code = "decision",
				value = "act2_finish"
			},
			{
				code = "achievement",
				value = "act2"
			}
		]
	},

	ceremony_heleviel_2 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "erlen",
		character2 = "$heleviel",
		text = [
			{
				text = "CEREMONY_HELEVIEL_2",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "ceremony_heleviel_3_1_1",
				text = "CEREMONY_HELEVIEL_2_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "ceremony_heleviel_3_2",
				text = "CEREMONY_HELEVIEL_2_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			}
		]
	},

	ceremony_heleviel_3_1_1 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "erlen",
		character2 = "$heleviel",
		text = [
			{
				text = "CEREMONY_HELEVIEL_3_1",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "ceremony_heleviel_3_1_2",
				text = "CEREMONY_HELEVIEL_3_1_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "ceremony_heleviel_3_1_2",
				text = "CEREMONY_HELEVIEL_3_1_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			},
			{
				code = "ceremony_heleviel_3_2",
				text = "CEREMONY_HELEVIEL_3_1_OPTION_3",
				reqs = [

				],
				dialogue_argument = 3,
				type = "next_dialogue"
			}
		]
	},

	ceremony_heleviel_3_1_2 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "erlen",
		character2 = "$heleviel",
		text = [
			{
				text = "CEREMONY_HELEVIEL_3_1_1",
				reqs = [

				],
				previous_dialogue_option = 1
			},
			{
				text = "CEREMONY_HELEVIEL_3_1_2",
				reqs = [

				],
				previous_dialogue_option = 2,
				bonus_effects = [
					{code = "make_story_character", value = "Lira", recruit_from_location = true},
					{code = "add_timed_event", value = "lira_quest_1_intro", args = [{type = "add_to_date", date = [3, 3], hour = 1}]},
				]
			}
		],
		options = [
			{
				code = "ceremony_heleviel_4",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue",
				bonus_effects = [
					{
						code = "plan_mansion_event",
						value = "lira_mansion_1"
					}
				]
			}
		]
	},

	ceremony_lira_1 = {
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		music = "lira_theme",
		reqs = [

		],
		character = "erlen",
		character2 = "$heleviel",
		text = "CEREMONY_LIRA_1",
		options = [
			{
				code = "ceremony_lira_2",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		],
		common_effects = [
			{
				code = "decision",
				value = "act2_finish"
			},
			{
				code = "achievement",
				value = "act2"
			}
		]
	},

	ceremony_lira_2 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate",
			"blackscreen_transition_common"
		],
		reqs = [

		],
		text = [
			{
				text = "CEREMONY_LIRA_2",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "ceremony_lira_3",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	ceremony_lira_3 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate",
			"blackscreen_transition_common"
		],
		reqs = [

		],
		character = "erlen",
		text = [
			{
				text = "CEREMONY_LIRA_3",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "ceremony_lira_4_1",
				text = "CEREMONY_LIRA_3_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "ceremony_lira_4_2",
				text = "CEREMONY_LIRA_3_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			}
		]
	},

	ceremony_lira_4_1 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "erlen",
		text = [
			{
				text = "CEREMONY_LIRA_4_1",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "ceremony_lira_4_1_1",
				text = "CEREMONY_LIRA_4_1_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "ceremony_lira_4_2",
				text = "CEREMONY_LIRA_4_1_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			}
		]
	},

	ceremony_lira_4_1_1 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "erlen",
		text = [
			{
				text = "CEREMONY_LIRA_4_1_1",
				reqs = [

				]
			}
		],
		common_effects = [
			{code = "make_story_character", value = "Heleviel", recruit_from_location = true},
			{code = "plan_mansion_event", value = "heleviel_quest_1"
#				value = "heleviel_mansion_1"
			}
		],
		options = [
			{
				code = "ceremony_lira_4_2",
				text = "CEREMONY_LIRA_4_1_1_OPTION",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			}
		]
	},
}
