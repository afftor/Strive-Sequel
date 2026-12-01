extends Reference
var data = {
	daisy_training_new_leader_1 = {
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		text = [
			{
				text = "DAISY_TRAINING_NEW_LEADER_REPLY_1",
				reqs = [

				],
				previous_dialogue_option = 1
			},
			{
				text = "DAISY_TRAINING_NEW_LEADER_REPLY_2_2",
				reqs = [

				],
				previous_dialogue_option = 2
			},
			{
				text = "DAISY_TRAINING_NEW_LEADER_REPLY_2_3",
				reqs = [

				],
				previous_dialogue_option = 3
			}
		],
		options = [
			{
				code = "daisy_training_new_leader_2",
				text = "DAISY_TRAINING_NEW_LEADER_OPTION_2_1",
				reqs = [
					{
						type = "has_money",
						value = 200
					}
				],
				dialogue_argument = 1,
				type = "next_dialogue",
				bonus_effects = [
					{
						code = "add_timed_event",
						value = "training_complete_serve_1",
						args = [
							{
								type = "add_to_date",
								date = [
									5,
									5
								],
								hour = 2
							}
						]
					},
					{
						code = "money_change",
						operant = "-",
						value = 200
					}
				]
			},
			{
				code = "daisy_training_new_leader_2",
				text = "DAISY_TRAINING_NEW_LEADER_OPTION_2_4",
				reqs = [
					{
						type = "has_money",
						value = 300
					},
					{
						type = "dialogue_selected",
						check = true,
						value = "DAISY_TRAINING_NEW_LEADER_OPTION_2_2"
					}
				],
				dialogue_argument = 4,
				type = "next_dialogue",
				bonus_effects = [
					{
						code = "add_timed_event",
						value = "training_complete_sex_1",
						args = [
							{
								type = "add_to_date",
								date = [
									5,
									5
								],
								hour = 2
							}
						]
					},
					{
						code = "money_change",
						operant = "-",
						value = 300
					}
				]
			},
			{
				code = "daisy_training_new_leader_2",
				text = "DAISY_TRAINING_NEW_LEADER_OPTION_2_5",
				reqs = [
					{
						type = "has_money",
						value = 400
					},
					{
						type = "dialogue_selected",
						check = true,
						value = "DAISY_TRAINING_NEW_LEADER_OPTION_2_3"
					}
				],
				dialogue_argument = 5,
				type = "next_dialogue",
				bonus_effects = [
					{
						code = "add_timed_event",
						value = "daisy_training_intermission_1",
						args = [
							{
								type = "add_to_date",
								date = [
									3,
									3
								],
								hour = 2
							}
						]
					},
					{
						code = "add_timed_event",
						value = "training_complete_fucktoy_1",
						args = [
							{
								type = "add_to_date",
								date = [
									5,
									5
								],
								hour = 2
							}
						]
					},
					{
						code = "money_change",
						operant = "-",
						value = 400
					}
				]
			},
			{
				code = "daisy_training_new_leader_1",
				text = "DAISY_TRAINING_NEW_LEADER_OPTION_2_2",
				reqs = [

				],
				dialogue_argument = 2,
				remove_after_first_use = true
			},
			{
				code = "daisy_training_new_leader_1",
				text = "DAISY_TRAINING_NEW_LEADER_OPTION_2_3",
				reqs = [
					{
						type = "dialogue_selected",
						check = true,
						value = "DAISY_NEW_LEADER_TRAINING_OPTION_2_2"
					}
				],
				dialogue_argument = 3,
				remove_after_first_use = true
			},
			{
				code = "close",
				text = "DAISY_TRAINING_NEW_LEADER_OPTION_2_6",
				reqs = [

				],
				dialogue_argument = 6
			}
		],
		character = "alise"
	},

	cali_servants_new_leader_1 = {
		image = null,
		music = "cali_theme",
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "$cali",
		text = [
			{
				text = "CALI_SERVANTS_NEW_LEADER_1",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "cali_servants_new_leader_2",
				text = "CALI_SERVANTS_NEW_LEADER_1_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "cali_servants_new_leader_2",
				text = "CALI_SERVANTS_NEW_LEADER_1_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			},
			{
				code = "cali_servants_new_leader_2",
				text = "CALI_SERVANTS_NEW_LEADER_1_OPTION_3",
				reqs = [

				],
				dialogue_argument = 3,
				type = "next_dialogue"
			}
		]
	},

	cali_servants_new_leader_2 = {
		character = "$cali",
		image = null,
		tags = [
			"dialogue_scene"
		],
		reqs = [

		],
		text = [
			{
				text = "CALI_SERVANTS_NEW_LEADER_2",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "cali_servants_new_leader_3",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	cali_servants_new_leader_3 = {
		character = "$cali",
		image = null,
		tags = [
			"dialogue_scene",
			"blackscreen_transition_common"
		],
		reqs = [

		],
		text = [
			{
				text = "CALI_SERVANTS_NEW_LEADER_3",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "cali_servants_new_leader_4",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	cali_servants_new_leader_4 = {
		image = null,
		tags = [
			"dialogue_scene",
			"blackscreen_transition_common"
		],
		reqs = [

		],
		character = "$cali",
		common_effects = [
			{
				code = "money_change",
				operant = "-",
				value = 500
			}
		],
		text = [
			{
				text = "CALI_SERVANTS_NEW_LEADER_4",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "cali_servants_new_leader_5",
				text = "DIALOGUECONTINUE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue",
				bonus_effects = [

				]
			}
		]
	},

	cali_servants_new_leader_5 = {
		image = null,
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "$cali",
		text = [
			{
				text = "CALI_SERVANTS_NEW_LEADER_5",
				reqs = [

				]
			}
		],
		options = [
			{
				code = "cali_servants_new_leader_end_dialogue",
				text = "CALI_SERVANTS_NEW_LEADER_5_OPTION_1",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "cali_servants_new_leader_end_dialogue",
				text = "CALI_SERVANTS_NEW_LEADER_5_OPTION_2",
				reqs = [

				],
				dialogue_argument = 2,
				type = "next_dialogue"
			}
		]
	},

	cali_servants_new_leader_end_dialogue = {
		tags = [
			"dialogue_scene",
			"master_translate"
		],
		reqs = [

		],
		character = "$cali",
		text = "CALI_SERVANTS_NEW_LEADER_END_DIALOGUE",
		options = [
			{
				code = "close",
				text = "DIALOGUELEAVE",
				reqs = [

				],
				dialogue_argument = 1,
				type = "next_dialogue",
				bonus_effects = [
					{
						code = "update_guild"
					},
					{
						code = "decision",
						value = "CaliAmeliaBonus"
					},
					{
						code = "complete_quest",
						value = "cali_servants_quest"
					},
					{
						code = "add_timed_event",
						value = "cali_sex_5",
						args = [
							{
								type = "add_to_date",
								date = [
									2,
									2
								],
								hour = 2
							}
						]
					},
					{
						code = "add_timed_event",
						value = "cali_heirloom_1",
						args = [
							{
								type = "add_to_date",
								date = [
									5,
									5
								],
								hour = 2
							}
						]
					}
				]
			}
		]
	},

	daisy_clothes_amelia_new_leader_1 = {
		tags = [
			"dialogue_scene"
		],
		reqs = [

		],
		text = [
			{
				text = "DAISY_CLOTHES_AMELIA_NEW_LEADER_REPLY_1",
				reqs = [

				],
				previous_dialogue_option = 1
			}
		],
		options = [
			{
				code = "daisy_clothes_amelia_new_leader_2_1",
				text = "DAISY_CLOTHES_AMELIA_NEW_LEADER_OPTION_2_1",
				reqs = [

				],
				dialogue_argument = 1
			},
			{
				code = "daisy_clothes_amelia_new_leader_2_2",
				text = "DAISY_CLOTHES_AMELIA_NEW_LEADER_OPTION_2_2",
				reqs = [

				],
				dialogue_argument = 2
			},
			{
				code = "close",
				text = "DAISY_CLOTHES_AMELIA_NEW_LEADER_OPTION_2_3",
				reqs = [

				],
				dialogue_argument = 3
			}
		],
		character = "alise"
	},

	daisy_clothes_amelia_new_leader_2_1 = {
		tags = [
			"dialogue_scene"
		],
		reqs = [

		],
		text = "DAISY_CLOTHES_AMELIA_NEW_LEADER_REPLY_2_1",
		options = [
			{
				code = "daisy_clothes_amelia_new_leader_3_1",
				text = "DAISY_CLOTHES_AMELIA_NEW_LEADER_OPTION_2_1_1",
				reqs = [
					{
						type = "has_money",
						value = 150
					}
				],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "daisy_clothes_amelia_new_leader_1",
				text = "DAISY_CLOTHES_AMELIA_NEW_LEADER_OPTION_2_REFUSE",
				reqs = [

				],
				dialogue_argument = 3
			}
		],
		character = "alise"
	},

	daisy_clothes_amelia_new_leader_2_2 = {
		tags = [
			"dialogue_scene"
		],
		reqs = [

		],
		text = "DAISY_CLOTHES_AMELIA_NEW_LEADER_REPLY_2_2",
		options = [
			{
				code = "daisy_clothes_amelia_new_leader_3_2",
				text = "DAISY_CLOTHES_AMELIA_NEW_LEADER_OPTION_2_2_1",
				reqs = [
					{
						type = "has_money",
						value = 250
					}
				],
				dialogue_argument = 2,
				type = "next_dialogue"
			},
			{
				code = "daisy_clothes_amelia_new_leader_1",
				text = "DAISY_CLOTHES_AMELIA_NEW_LEADER_OPTION_2_REFUSE",
				reqs = [

				],
				dialogue_argument = 3
			}
		],
		character = "alise"
	},

	daisy_clothes_amelia_new_leader_3_1 = {
		reqs = [

		],
		tags = [
			"dialogue_scene"
		],
		text = "DAISY_CLOTHES_AMELIA_NEW_LEADER_REPLY_3_150",
		common_effects = [
			{
				code = "money_change",
				operant = "-",
				value = 150
			},
			{
				code = "decision",
				value = "DaisyDressNormal"
			}
		],
		options = [
			{
				code = "close",
				text = "DIALOGUECLOSE",
				reqs = [

				],
				dialogue_argument = 1,
				bonus_effects = [
					{
						code = "add_timed_event",
						value = "daisy_dress_acquired_normal_1",
						args = [
							{
								type = "add_to_date",
								date = [
									2,
									2
								],
								hour = 2
							}
						]
					},
					{
						code = "progress_quest",
						value = "daisy_clothes",
						stage = "stage3"
					}
				]
			}
		],
		character = "alise"
	},

	daisy_clothes_amelia_new_leader_3_2 = {
		reqs = [

		],
		tags = [
			"dialogue_scene"
		],
		text = "DAISY_CLOTHES_AMELIA_NEW_LEADER_REPLY_3_250",
		common_effects = [
			{
				code = "money_change",
				operant = "-",
				value = 250
			},
			{
				code = "decision",
				value = "DaisyDressLewd"
			}
		],
		options = [
			{
				code = "close",
				text = "DIALOGUECLOSE",
				reqs = [

				],
				dialogue_argument = 1,
				bonus_effects = [
					{
						code = "add_timed_event",
						value = "daisy_dress_acquired_lewd_1",
						args = [
							{
								type = "add_to_date",
								date = [
									2,
									2
								],
								hour = 2
							}
						]
					},
					{
						code = "progress_quest",
						value = "daisy_clothes",
						stage = "stage3"
					}
				]
			}
		],
		character = "alise"
	},
}
