extends Reference
var data = {
	pre_ritual_1 = {
		image = null,
		music = "dungeon",
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "PRE_RITUAL_1",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "pre_ritual_2_1",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	pre_ritual_2_1 = {
		image = "mae_camp",
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "PRE_RITUAL_2_1",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "pre_ritual_2_2",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	pre_ritual_2_2 = {
		image = "mae_camp",
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "PRE_RITUAL_2_2",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "pre_ritual_3",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	pre_ritual_3 = {
		image = "mae_camp",
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "PRE_RITUAL_3",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "pre_ritual_4_1",
				text = "PRE_RITUAL_3_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "pre_ritual_4_2",
				text = "PRE_RITUAL_3_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			},
			{
				code = "pre_ritual_4_3",
				text = "PRE_RITUAL_3_OPTION_3",
				reqs = [

				],
				dialogue_argument = 3,
				type = "next_dialogue"
			}
		]
	},

	pre_ritual_4_1 = {
		image = "mae_camp",
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "PRE_RITUAL_4_1_1_300",
				reqs = [
					{
						type = "master_check",
						value = [
							{
								code = "stat",
								stat = "charm",
								operant = "gte",
								value = 100
							}
						]
					}
				]
			},
			{
				text = "PRE_RITUAL_4_1_1_500",
				reqs = [
					{
						type = "master_check",
						value = [
							{
								code = "stat",
								stat = "charm",
								operant = "lt",
								value = 100
							}
						]
					}
				]
			}
		],
		options = [
			{
				code = "pre_ritual_4_1_2",
				text = "PRE_RITUAL_4_1_1_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "quest_fight",
				args = "mae_slavers",
				text = "DIALOGUEFIGHTOPTION",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	pre_ritual_4_1_2 = {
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
								code = "stat",
								stat = "charm",
								operant = "lt",
								value = 100
							}
						]
					}
				],
				text = [
					{
						text = "PRE_RITUAL_4_1_2",
						reqs = [

						]
					}
				],
				common_effects = [
					{
						code = "money_change",
						operant = "-",
						value = 500
					}
				],
				options = [
					{
						code = "pre_ritual_6",
						text = "DIALOGUECONTINUE",
						reqs = [

						],
						dialogue_argument = 1,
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
					{
						type = "master_check",
						value = [
							{
								code = "stat",
								stat = "charm",
								operant = "gte",
								value = 100
							}
						]
					}
				],
				text = [
					{
						text = "PRE_RITUAL_4_1_2",
						reqs = [

						]
					}
				],
				common_effects = [
					{
						code = "money_change",
						operant = "-",
						value = 300
					}
				],
				options = [
					{
						code = "pre_ritual_6",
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

	pre_ritual_4_2 = {
		variations = [
			{
				image = "mae_camp",
				tags = [
					"dialogue_scene",
					"master_translate"
				],
				reqs = [
					{
						type = "master_check",
						value = [
							{
								code = "stat",
								stat = "physics",
								operant = "gte",
								value = 75
							}
						]
					}
				],
				text = [
					{
						text = "PRE_RITUAL_4_2_1",
						reqs = [

						]
					}
				],
				options = [
					{
						code = "pre_ritual_6",
						text = "DIALOGUECONTINUE",
						reqs = [

						],
						dialogue_argument = 1,
						type = "next_dialogue"
					}
				]
			},
			{
				image = "mae_camp",
				tags = [
					"dialogue_scene",
					"master_translate"
				],
				reqs = [
					{
						type = "master_check",
						value = [
							{
								code = "stat",
								stat = "physics",
								operant = "lt",
								value = 75
							}
						]
					}
				],
				text = [
					{
						text = "PRE_RITUAL_4_2_2",
						reqs = [

						]
					}
				],
				options = [
					{
						code = "quest_fight",
						args = "mae_slavers",
						text = "DIALOGUEFIGHTOPTION",
						reqs = [

						],
						dialogue_argument = 1,
						type = "next_dialogue"
					}
				]
			}
		]
	},

	pre_ritual_4_3 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "PRE_RITUAL_4_3",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "quest_fight",
				args = "mae_slavers",
				text = "DIALOGUEFIGHTOPTION",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	pre_ritual_5 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "PRE_RITUAL_5",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "pre_ritual_6",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	pre_ritual_6 = {
		image = null,
		music = "mae_theme",
		tags = [
			"dialogue_scene",
			"master_translate",
			"blackscreen_transition_common"
		],
		reqs = [

		],
		character = "$mae",
		text = [
			{
				text = "PRE_RITUAL_6",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "pre_ritual_7_1and2and4",
				text = "PRE_RITUAL_6_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "pre_ritual_7_1and2and4",
				text = "PRE_RITUAL_6_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			},
			{
				code = "pre_ritual_7_3_1",
				text = "PRE_RITUAL_6_OPTION_3",
				reqs = [
					{
						type = "master_check",
						value = [
							{
								code = "stat",
								stat = "sexuals_factor",
								operant = "gte",
								value = 4
							}
						]
					}
				],
				dialogue_argument = 3,
				type = "next_dialogue"
			},
			{
				code = "pre_ritual_7_1and2and4",
				text = "PRE_RITUAL_6_OPTION_3",
				reqs = [
					{
						type = "master_check",
						value = [
							{
								code = "stat",
								stat = "sexuals_factor",
								operant = "lt",
								value = 4
							}
						]
					}
				],
				dialogue_argument = 3,
				type = "next_dialogue"
			},
			{
				code = "pre_ritual_7_1and2and4",
				text = "PRE_RITUAL_6_OPTION_4",
				reqs = [

				],
				dialogue_argument = 4,
				type = "next_dialogue"
			}
		]
	},

	pre_ritual_7_3_1 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "$mae",
		text = [
			{
				text = "PRE_RITUAL_7_3_1",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "pre_ritual_blow_1",
				text = "PRE_RITUAL_7_3_1_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "pre_ritual_blow_1",
				text = "PRE_RITUAL_7_3_1_OPTION_2",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	pre_ritual_blow_1 = {
		image = null,
		music = "intimate",
		tags = [
			"dialogue_scene",
			"master_translate",
			"blackscreen_transition_common"
		],
		unlocked_gallery_seq = "pre_ritual_blow",
		save_scene_to_gallery = true,
		reqs = [

		],
		character = "$mae",
		text = [
			{
				text = "PRE_RITUAL_BLOW_1",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "pre_ritual_blow_2",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue",
				change_dialogue_type = 2
			}
		]
	},

	pre_ritual_blow_2 = {
		custom_background = "mae_scene1",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		image = null,
		tags = [
			"dialogue_scene"
		],
		reqs = [

		],
		text = [
			{
				text = "PRE_RITUAL_BLOW_2",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "pre_ritual_blow_3",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	pre_ritual_blow_3 = {
		custom_background = "mae_scene1",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		image = null,
		tags = [
			"dialogue_scene"
		],
		reqs = [

		],
		text = [
			{
				text = "PRE_RITUAL_BLOW_3",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "pre_ritual_blow_4",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	pre_ritual_blow_4 = {
		custom_background = "mae_scene2",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		image = null,
		tags = [
			"dialogue_scene"
		],
		reqs = [

		],
		text = [
			{
				text = "PRE_RITUAL_BLOW_4",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "pre_ritual_7_3_3",
				text = "DIALOGUECONTINUE",
				reqs = [],
				dialogue_argument = 1,
				type = "next_dialogue",
				change_dialogue_type = 1,
				bonus_effects = [
					{code = "dialogue_counter", name = "mae_perverted_actions", op = "+"},
					{code = "dialogue_counter", name = "mae_sex_actions", op = "+"},
					{code = 'decision', value = 'MaeBlow'}
				]
			}
		]
	},

	pre_ritual_7_3_3 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate",
			"blackscreen_transition_slow"
		],
		reqs = [

		],
		character = "$mae",
		text = [
			{
				text = "PRE_RITUAL_7_3_3",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "pre_ritual_8",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 0,
				type = "next_dialogue"
			}
		]
	},
}
