extends Reference
var data = {
	ritual_start = { #censored version
		image = null,
		music = "intimate_dark",
		tags = ["dialogue_scene", "master_translate"],
		reqs = [],
		text = "RITUAL_PLACEHOLDER", #2add
		options = [
			{
				code = "close",
				text = "DIALOGUELEAVE",
				reqs = [],
				dialogue_argument = 1,
				type = "next_dialogue",
				bonus_effects = [
					{code = "make_story_character", value = "Mae", recruit_from_location = true},
					{code = "progress_quest", value = "sword_artifact_quest", stage = "stage8"},
					{code = "update_city"},
					{
						code = "add_timed_event",
						value = "canVisitLeon",
						args = [
							{
								type = "action_to_date",
								date = [
									1,
									1
								],
								hour = 1,
								action = "decision"
							}
						]
					},
					{
						code = "add_timed_event",
						value = "mae_initiate_start",
						args = [
							{
								type = "add_to_date",
								date = [
									3,
									3
								],
								hour = 1
							}
						]
					}
				]
			},
		]
	},
	leon_visit_start = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "LEON_VISIT_START",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "leon_visit_1_1",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},
	leon_visit_1_1 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate",
			"blackscreen_transition_common"
		],
		reqs = [

		],
		character = "savra",
		text = [
			{
				text = "LEON_VISIT_1_1",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "close",
				text = "DIALOGUECLOSE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue",
				bonus_effects = [
					{
						code = "progress_quest",
						value = "sword_artifact_quest",
						stage = "stage9"
					},
					{
						code = "update_city"
					}
				]
			}
		]
	},
	leon_visit_1_2 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "LEON_VISIT_1_2",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "close",
				text = "DIALOGUECLOSE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},
	ritual_ask_around = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "RITUAL_ASK_AROUND",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "close",
				text = "DIALOGUECLOSE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue",
				bonus_effects = [
					{
						code = "progress_quest",
						value = "sword_artifact_quest",
						stage = "stage10"
					},
					{
						code = "update_city"
					},
					{
						code = "make_quest_location",
						value = "quest_leon_forest"
					}
				]
			}
		]
	},
	leon_fight_1 = {
		image = "leon",
		music = "threat",
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "LEON_FIGHT_1",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "leon_fight_2",
				text = "LEON_FIGHT_1_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "leon_fight_2",
				text = "LEON_FIGHT_1_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			}
		]
	},
	leon_fight_2 = {
		image = "leon",
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "LEON_FIGHT_2_1",
				reqs = [

				],
				previous_dialogue_option = 1
			},
			{
				text = "LEON_FIGHT_2_2",
				reqs = [

				],
				previous_dialogue_option = 2
			}
		],
		options = [
			{
				code = "quest_fight",
				args = "leon",
				text = "DIALOGUEFIGHTOPTION",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},
	leon_fight_3 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "leon",
		text = [
			{
				text = "LEON_FIGHT_3",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "demon_priestess_1",
				text = "DIALOGUECLOSE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue",
				bonus_effects = [
					{
						code = "progress_quest",
						value = "sword_artifact_quest",
						stage = "stage11"
					},
					{
						code = "set_completed_active_location"
					}
				]
			}
		]
	},
	savra_talk_start = {
		variations = [
			{
				image = null,
				tags = [
					"dialogue_scene",
					"master_translate"
				],
				reqs = [
					{
						type = "active_quest_stage",
						value = "sword_artifact_quest",
						stage = "stage11",
						state = true
					}
				],
				character = "savra",
				text = [
					{
						text = "SAVRA_TALK",
						reqs = [

						]
					}
				],
				options = [
					{
						code = "savra_talk_1",
						text = "SAVRA_TALK_OPTION_1",
						reqs = [

						],
						dialogue_argument = 0,
						type = "next_dialogue"
					},
					{
						code = "close",
						text = "DIALOGUELEAVE",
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
						type = "active_quest_stage",
						value = "sword_artifact_quest",
						stage = "stage12",
						state = true
					}
				],
				character = "savra",
				text = [
					{
						text = "SAVRA_TALK",
						reqs = [

						]
					}
				],
				options = [
					{
						code = "savra_talk_4",
						text = "SAVRA_TALK_OPTION_2",
						reqs = [
							{
								type = "has_material",
								material = "woodmagic",
								operant = "gte",
								value = 50
							},
							{
								type = "has_material",
								material = "woodiron",
								operant = "gte",
								value = 25
							},
							{
								type = "has_material",
								material = "leathermythic",
								operant = "gte",
								value = 15
							}
						],
						dialogue_argument = 0,
						type = "next_dialogue"
					},
					{
						code = "close",
						text = "DIALOGUELEAVE",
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
						type = "active_quest_stage",
						value = "sword_artifact_quest",
						stage = "stage13",
						state = true
					}
				],
				character = "savra",
				text = [
					{
						text = "SAVRA_TALK",
						reqs = [

						]
					}
				],
				options = [
					{
						code = "savra_talk_5",
						text = "SAVRA_TALK_OPTION_3",
						select_person = true,
						reqs = [

						],
						dialogue_argument = 0,
						type = "next_dialogue"
					},
					{
						code = "close",
						text = "DIALOGUELEAVE",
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
						type = "active_quest_stage",
						value = "sword_artifact_quest",
						stage = "stage15",
						state = true
					}
				],
				character = "savra",
				text = [
					{
						text = "SAVRA_TALK",
						reqs = [

						]
					}
				],
				options = [
					{
						code = "savra_talk_white_stag",
						text = "SAVRA_STAG_QUESTION",
						reqs = [

						],
						dialogue_argument = 0,
						type = "next_dialogue"
					},
					{
						code = "close",
						text = "DIALOGUELEAVE",
						reqs = [

						],
						dialogue_argument = 1,
						type = "next_dialogue",
						bonus_effects = [
							{
								code = "update_city"
							}
						]
					}
				]
			}
		]
	},
	savra_talk_1 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "savra",
		text = [
			{
				text = "SAVRA_TALK_1",
				reqs = [

				],
				previous_dialogue_option = 0
			},
			{
				text = "SAVRA_TALK_2_1",
				reqs = [

				],
				previous_dialogue_option = 1
			}
		],
		options = [
			{
				code = "savra_talk_1",
				text = "SAVRA_TALK_1_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				remove_after_first_use = true
			},
			{
				code = "savra_talk_2",
				text = "SAVRA_TALK_1_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			}
		]
	},
	savra_talk_2 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "savra",
		text = [
			{
				text = "SAVRA_TALK_2_2",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "savra_talk_3",
				text = "SAVRA_TALK_2_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "savra_talk_3",
				text = "SAVRA_TALK_2_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			},
			{
				code = "savra_talk_3",
				text = "SAVRA_TALK_2_OPTION_3",
				reqs = [

				],
				dialogue_argument = 3,
				type = "next_dialogue"
			}
		]
	},
	savra_talk_3 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "savra",
		text = [
			{
				text = "SAVRA_TALK_3",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "close",
				text = "DIALOGUECLOSE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue",
				bonus_effects = [
					{
						code = "progress_quest",
						value = "sword_artifact_quest",
						stage = "stage12"
					},
					{
						code = "update_city"
					}
				]
			}
		]
	},
	savra_talk_4 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "savra",
		text = [
			{
				text = "SAVRA_TALK_4",
				reqs = [

				]
			}
		],
		common_effects = [
			{
				code = "material_change",
				operant = "-",
				material = "woodmagic",
				value = 50
			},
			{
				code = "material_change",
				operant = "-",
				material = "woodiron",
				value = 25
			},
			{
				code = "material_change",
				operant = "-",
				material = "leathermythic",
				value = 15
			}
		],
		options = [
			{
				code = "close",
				text = "DIALOGUECLOSE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue",
				bonus_effects = [
					{
						code = "progress_quest",
						value = "sword_artifact_quest",
						stage = "stage13"
					},
					{
						code = "update_city"
					}
				]
			}
		]
	},
	savra_talk_5 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "savra",
		text = [
			{
				text = "SAVRA_TALK_5",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "savra_talk_6",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 0,
				type = "next_dialogue"
			}
		]
	},
	savra_talk_6 = {
		tags = [
			"dialogue_scene",
			"active_character_translate",
			"blackscreen_transition_common"
		],
		reqs = [

		],
		character = "savra",
		text = [
			{
				text = "SAVRA_TALK_6",
				reqs = [

				]
			},
			{
				text = "SAVRA_TALK_7_1",
				reqs = [

				],
				previous_dialogue_option = 1
			},
			{
				text = "SAVRA_TALK_7_2",
				reqs = [

				],
				previous_dialogue_option = 2
			}
		],
		options = [
			{
				code = "savra_talk_6_1",
				text = "SAVRA_TALK_6_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				remove_after_first_use = true
			},
			{
				code = "savra_talk_6_2",
				text = "SAVRA_TALK_6_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				remove_after_first_use = true
			},
			{
				code = "close",
				text = "SAVRA_TALK_6_OPTION_3",
				reqs = [

				],
				dialogue_argument = 3,
				type = "next_dialogue",
				bonus_effects = [
					{
						code = "progress_quest",
						value = "sword_artifact_quest",
						stage = "stage14"
					},
					{
						code = "update_city"
					},
					{
						code = "make_quest_location",
						value = "quest_leon_forest_2"
					}
				]
			}
		]
	},
	savra_talk_6_1 = {
		tags = [
			"dialogue_scene",
			"active_character_translate"
		],
		reqs = [

		],
		character = "savra",
		text = [
			{
				text = "SAVRA_TALK_7_1",
				reqs = [

				],
				previous_dialogue_option = 1
			},
			{
				text = "SAVRA_TALK_7_2",
				reqs = [

				],
				previous_dialogue_option = 2
			}
		],
		options = [
			{
				code = "savra_talk_6_1",
				text = "SAVRA_TALK_6_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				remove_after_first_use = true
			},
			{
				code = "close",
				text = "SAVRA_TALK_6_OPTION_3",
				reqs = [

				],
				dialogue_argument = 3,
				type = "next_dialogue",
				bonus_effects = [
					{
						code = "progress_quest",
						value = "sword_artifact_quest",
						stage = "stage14"
					},
					{
						code = "update_city"
					},
					{
						code = "make_quest_location",
						value = "quest_leon_forest_2"
					}
				]
			}
		]
	},
	savra_talk_6_2 = {
		tags = [
			"dialogue_scene",
			"active_character_translate"
		],
		reqs = [

		],
		character = "savra",
		text = [
			{
				text = "SAVRA_TALK_7_1",
				reqs = [

				],
				previous_dialogue_option = 1
			},
			{
				text = "SAVRA_TALK_7_2",
				reqs = [

				],
				previous_dialogue_option = 2
			}
		],
		options = [
			{
				code = "savra_talk_6_2",
				text = "SAVRA_TALK_6_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				remove_after_first_use = true
			},
			{
				code = "close",
				text = "SAVRA_TALK_6_OPTION_3",
				reqs = [

				],
				dialogue_argument = 3,
				type = "next_dialogue",
				bonus_effects = [
					{
						code = "progress_quest",
						value = "sword_artifact_quest",
						stage = "stage14"
					},
					{
						code = "update_city"
					},
					{
						code = "make_quest_location",
						value = "quest_leon_forest_2"
					}
				]
			}
		]
	},
	savra_talk_white_stag = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "savra",
		text = [
			{
				text = "SAVRA_STAG_ANSWER",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "close",
				text = "DIALOGUECLOSE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue",
				bonus_effects = [
					{
						code = "update_city"
					}
				]
			}
		]
	}
}
