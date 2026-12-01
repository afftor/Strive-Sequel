extends Reference
var data = {
	princess_persuation_init = {
		custom_background = "jail",
		image = null,
		music = "intimate_dark",
		character = "$anastasia",
		tags = ['dialogue_scene'],
		text = [
			{text = "ANASTASIA_PERSUASION_1", reqs = [], previous_dialogue_option = 0},
		],
		options = [
			{
				code = 'princess_recriut_early_1',
				text = "ANASTASIA_PERSUASION_OPTION_1",
				reqs = [],
				dialogue_argument = 1,
				remove_after_first_use = true,
				type = 'next_dialogue'
			},
			{
				code = 'princess_mindbreak_1',
				text = "ANASTASIA_PERSUASION_OPTION_2",
				reqs = [{type = 'decision', value = 'mindbreak_enabled', check = true}],
				dialogue_argument = 1,
				remove_after_first_use = true,
				type = 'next_dialogue'
			},
			{
				code = 'close',
				text = "DIALOGUECLOSE",
				reqs = [],
			},
		],
	},

	princess_mindbreak_1 = {
		custom_background = "jail",
		image = null,
		character = "$anastasia",
		tags = ['dialogue_scene'],
		text = [
			{text = "ANASTASIA_PERSUASION_2", reqs = [], previous_dialogue_option = 1},
		],
		options = [
			{
				code = 'princess_mindbreak_2',
				text = "DIALOGUECONTINUE",
				reqs = [],
				dialogue_argument = 1,
				type = 'next_dialogue'
			},
		],
	},

	princess_mindbreak_2 = {
		custom_background = "jail",
		image = null,
		character = "$anastasia",
		tags = ['dialogue_scene'],
		text = [
			{text = "ANASTASIA_PERSUASION_3", reqs = [{type = 'decision', value = 'enslave_bracelet', check = true}], previous_dialogue_option = 1},#stub req
			{text = "ANASTASIA_PERSUASION_4", reqs = [{type = 'decision', value = 'enslave_bracelet', check = false}], previous_dialogue_option = 1},#stub req
			{text = "ANASTASIA_PERSUASION_5", reqs = [], previous_dialogue_option = 1},
		],
		options = [
			{
				code = 'princess_declaration_1',
				text = 'DIALOGUECONTINUE',
				reqs = [],
				dialogue_argument = 1,
				bonus_effects = [{code = 'decision', value = 'mindbreak_completed'}, {code = 'complete_quest', value = 'princess_persuasion'}],
				type = 'next_dialogue'
			},
		],
	},

	princess_persuation_2_init = {
		variations = [
			{
				reqs = [{type = 'decision', value = 'persuade_1_completed', check = true}],
				image = null,
				character = "$anastasia",
				custom_background = "jail",
				tags = ['dialogue_scene', 'master_translate'],
				text = [
					{text = "ANASTASIA_PERSUASION_39", reqs = [], previous_dialogue_option = 0},
					{text = "ANASTASIA_PERSUASION_42", reqs = [], previous_dialogue_option = 0},
					{text = "ANASTASIA_PERSUASION_45", reqs = [], previous_dialogue_option = 1},
					{text = "ANASTASIA_PERSUASION_50", reqs = [], previous_dialogue_option = 2},
					{text = "ANASTASIA_PERSUASION_51", reqs = [], previous_dialogue_option = 3},
				],
				options = [
					{
						code = 'princess_persuation_2_aire_1',
						text = "ANASTASIA_PERSUASION_OPTION_36",
						reqs = [{type = 'decision', value = 'AireAnastasiaPersuasionAgree', check = true}],
						dialogue_argument = 1,
						type = 'next_dialogue',
						remove_after_first_use = true
					},
					{
						code = 'princess_persuation_2_init',#'princess_persuation_2_bracelet',
						text = "ANASTASIA_PERSUASION_OPTION_37",
						reqs = [{type = 'has_material', material = 'princess_bracelet', operant = 'gte', value = 1}],
						dialogue_argument = 3,
						remove_after_first_use = true,
						type = 'next_dialogue',
						bonus_effects = [
							{code = 'dialogue_counter', name = 'sympathy2', op = '+'},
							{code = 'decision', value = 'bracelet_returned'},
							{code = 'material_change', operant = '-', material = 'princess_bracelet', value = 1},
							{code = 'remove_decision', value = 'mindbreak_enabled'}
						]
					},
					{
						code = 'princess_persuation_2_2',
						text = "ANASTASIA_PERSUASION_OPTION_38",
						reqs = [],
						dialogue_argument = 1,
						type = 'next_dialogue',
						remove_after_first_use = true,
					},
					{
						code = 'princess_mindbreak_1',
						text = "ANASTASIA_PERSUASION_OPTION_2",
						reqs = [{type = 'decision', value = 'mindbreak_enabled', check = true}],
						dialogue_argument = 1,
						type = 'next_dialogue',
						remove_after_first_use = true
					},
					{
						code = 'close',
						text = "ANASTASIA_PERSUASION_OPTION_39",
						reqs = [],
						dialogue_argument = 1,
					},
				],
			},
			{
				reqs = [{type = 'decision', value = 'persuade_1_completed', check = false}],
				image = null,
				character = "$anastasia",
				custom_background = "jail",
				tags = ['dialogue_scene', 'master_translate'],
				text = [
					{text = "ANASTASIA_PERSUASION_39", reqs = []},
					{text = "ANASTASIA_PERSUASION_40", reqs = []},
					{text = "ANASTASIA_PERSUASION_40_1", reqs = [{type = 'decision', value = 'mindbreak_enabled', check = false}]},
				],
				options = [
					{
						code = 'princess_mindbreak_1',
						text = "ANASTASIA_PERSUASION_OPTION_2",
						reqs = [{type = 'decision', value = 'mindbreak_enabled', check = true}],
						dialogue_argument = 1,
						type = 'next_dialogue',
						remove_after_first_use = true
					},
					{
						code = 'princess_persuation_2_fail',
						text = "DIALOGUECONTINUE",
						reqs = [],
						dialogue_argument = 1,
						type = 'next_dialogue',
						bonus_effects = [],
					},
				],
			},
		]
	},

	princess_persuation_2_aire_1 = {
		image = null,
		character = "$anastasia",
		character2 = "$aire",
		custom_background = "jail",
		tags = ['dialogue_scene'],
		text = [
			{text = "ANASTASIA_PERSUASION_43", reqs = [], bonus_effects = [{code = 'decision', value = 'AireAnastasiaPersuasion'}]},
		],
		options = [
			{
				code = 'princess_persuation_2_aire_2',
				text = "DIALOGUECONTINUE",
				reqs = [],
				dialogue_argument = 1,
				type = 'next_dialogue',
			},
		],
	},

	princess_persuation_2_aire_2 = {
		variations = [
			{
				reqs = [{type = 'decision', value = 'aire_raped', check = true}],
				image = null,
				character = "$anastasia",
				character2 = "$aire",
				custom_background = "jail",
				tags = ['dialogue_scene', 'master_translate'],
				text = [
					{text = "ANASTASIA_PERSUASION_44", reqs = []},
				],
				options = [
					{
						code = 'princess_persuation_2_init',
						text = "DIALOGUECONTINUE",
						reqs = [],
						dialogue_argument = 1,
						bonus_effects = [
							{code = 'dialogue_counter', name = 'sympathy2', op = '-'},
							{code = 'dialogue_counter', name = 'sympathy2', op = '-'},
							],
						type = 'next_dialogue',
					},
				],
			},
			{
				reqs = [{type = 'decision', value = 'aire_raped', check = false}],
				image = null,
				character = "$anastasia",
				character2 = "$aire",
				custom_background = "jail",
				tags = ['dialogue_scene', 'master_translate'],
				text = [
					{text = "ANASTASIA_PERSUASION_46", reqs = []},
					{text = "ANASTASIA_PERSUASION_47", reqs = [{type = 'decision', value = 'aire_is_saved', check = true}, {type = 'decision', value = 'aire_is_dead', check = false},], bonus_effects = [
						{code = 'dialogue_counter', name = 'sympathy2', op = '+'},
						{code = 'dialogue_counter', name = 'sympathy2', op = '+'},
						{code = 'dialogue_counter', name = 'sympathy2', op = '+'},
					]},
					{text = "ANASTASIA_PERSUASION_48", reqs = [{type = 'decision', value = 'aire_is_saved', check = false}], bonus_effects = [
						{code = 'dialogue_counter', name = 'sympathy2', op = '+'},
						{code = 'dialogue_counter', name = 'sympathy2', op = '+'},
					]},
					{text = "ANASTASIA_PERSUASION_49", reqs = []},
				],
				options = [
					{
						code = 'princess_persuation_2_init',
						text = "DIALOGUECONTINUE",
						reqs = [],
						dialogue_argument = 2,
						bonus_effects = [],
						type = 'next_dialogue',
					},
				],
			},
		]
	},

	princess_persuation_2_2 = {
		image = null,
		character = "$anastasia",
		custom_background = "jail",
		tags = ['dialogue_scene'],
		text = [
			{text = "ANASTASIA_PERSUASION_52", reqs = []},
		],
		options = [
			{
				code = 'princess_persuation_2_2_1',
				text = "ANASTASIA_PERSUASION_OPTION_40",
				type = 'next_dialogue',
				reqs = [],
				dialogue_argument = 1,
			},
			{
				code = 'princess_persuation_2_2_1',
				text = "ANASTASIA_PERSUASION_OPTION_41",
				type = 'next_dialogue',
				reqs = [],
				dialogue_argument = 1,
				bonus_effects = [{code = 'dialogue_counter', name = 'sympathy2', op = '+'}]
			},
			{
				code = 'princess_persuation_2_2_1',
				text = "ANASTASIA_PERSUASION_OPTION_42",
				type = 'next_dialogue',
				reqs = [],
				dialogue_argument = 1,
			},
		],
	},

	princess_persuation_2_2_1 = {
		variations = [{
			reqs = [{type = 'decision', value = 'marry_option', check = true}],
			image = null,
			character = "$anastasia",
			custom_background = "jail",
			tags = ['dialogue_scene'],
			text = [
				{text = "ANASTASIA_PERSUASION_2_MARRY1", reqs = []},
			],
			options = [
				{
					code = 'princess_persuation_2_2_2',
					text = "ANASTASIA_PERSUASION_2_MARRY1_OPTION1",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 1,
				},
				{
					code = 'princess_persuation_2_2_2',
					text = "ANASTASIA_PERSUASION_2_MARRY1_OPTION2",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 2,
				},
				{
					code = 'princess_persuation_2_2_2',
					text = "ANASTASIA_PERSUASION_2_MARRY1_OPTION3",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 3,
				},
				{
					code = 'princess_persuation_2_2_2',
					text = "ANASTASIA_PERSUASION_2_MARRY1_OPTION4",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 4,
				},
			],
		},

		{
			reqs = [{type = 'decision', value = 'enslave_option', check = true}],
			image = null,
			character = "$anastasia",
			custom_background = "jail",
			tags = ['dialogue_scene'],
			text = [
				{text = "ANASTASIA_PERSUASION_2_ENSLAVE1", reqs = []},
			],
			options = [
				{
					code = 'princess_persuation_2_2_2',
					text = "ANASTASIA_PERSUASION_2_ENSLAVE1_OPTION1",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 1,
				},
				{
					code = 'princess_persuation_2_2_2',
					text = "ANASTASIA_PERSUASION_2_ENSLAVE1_OPTION2",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 2,
				},
				{
					code = 'princess_persuation_2_2_2',
					text = "ANASTASIA_PERSUASION_2_ENSLAVE1_OPTION3",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 3,
				},
				{
					code = 'princess_persuation_2_2_2',
					text = "ANASTASIA_PERSUASION_2_ENSLAVE1_OPTION4",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 4,
				},
			],
		},

		]

	},

	princess_persuation_2_2_2 = {
		variations = [{
			reqs = [{type = 'decision', value = 'marry_option', check = true}],
			image = null,
			character = "$anastasia",
			custom_background = "jail",
			tags = ['dialogue_scene'],
			text = [
				{text = "ANASTASIA_PERSUASION_2_MARRY2_1", reqs = [], previous_dialogue_option = 2},
				{text = "ANASTASIA_PERSUASION_2_MARRY2", reqs = []},
				{text = "", reqs = [{type = 'master_check', value = {code = 'stat', stat = 'charm_factor', operant = 'gte', value = 4}}], previous_dialogue_option = 1, bonus_effects = [{code = 'dialogue_counter', name = 'sympathy2', op = '+'},{code = 'dialogue_counter', name = 'sympathy2', op = '+'}]},
				{text = "", reqs = [{type = 'master_check', value = {code = 'stat', stat = 'sexuals_factor', operant = 'gte', value = 5}}], previous_dialogue_option = 2, bonus_effects = [{code = 'dialogue_counter', name = 'sympathy2', op = '+'},{code = 'dialogue_counter', name = 'sympathy2', op = '+'}]},
				{text = "", reqs = [], previous_dialogue_option = 3, bonus_effects = [{code = 'dialogue_counter', name = 'sympathy2', op = '+'}]},
			],
			options = [
				{
					code = 'princess_persuation_2_2_3',
					text = "ANASTASIA_PERSUASION_2_MARRY2_OPTION1",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 1,
				},
				{
					code = 'princess_persuation_2_2_3',
					text = "ANASTASIA_PERSUASION_2_MARRY2_OPTION2",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 2,
				},
				{
					code = 'princess_persuation_2_2_3',
					text = "ANASTASIA_PERSUASION_2_MARRY2_OPTION3",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 3,
				},
				{
					code = 'princess_persuation_2_2_3',
					text = "ANASTASIA_PERSUASION_2_MARRY2_OPTION4",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 4,
				},
			],
		},

		{
			reqs = [{type = 'decision', value = 'enslave_option', check = true}],
			image = null,
			character = "$anastasia",
			custom_background = "jail",
			tags = ['dialogue_scene'],
			text = [
				{text = "", reqs = [], previous_dialogue_option = 1,
				bonus_effects = [{code = 'dialogue_counter', name = 'sympathy2', op = '+'}]},
				{text = "ANASTASIA_PERSUASION_2_ENSLAVE2", reqs = []},
				{text = "ANASTASIA_PERSUASION_2_ENSLAVE2_1", reqs = [], previous_dialogue_option = 4},
			],
			options = [
				{
					code = 'princess_persuation_2_2_3',
					text = "ANASTASIA_PERSUASION_2_ENSLAVE2_OPTION1",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 1,
				},
				{
					code = 'princess_persuation_2_2_3',
					text = "ANASTASIA_PERSUASION_2_ENSLAVE2_OPTION2",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 2,
				},
				{
					code = 'princess_persuation_2_2_3',
					text = "ANASTASIA_PERSUASION_2_ENSLAVE2_OPTION3",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 3,
				},
				{
					code = 'princess_persuation_2_2_3',
					text = "ANASTASIA_PERSUASION_2_ENSLAVE2_OPTION4",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 4,
				},
			],
		},

		]

	},

	princess_persuation_2_2_3 = {
		variations = [{
			reqs = [{type = 'decision', value = 'marry_option', check = true}],
			image = null,
			character = "$anastasia",
			custom_background = "jail",
			tags = ['dialogue_scene'],
			text = [
				{text = "", reqs = []},
				{text = "", reqs = [{type = 'master_check', value = {code = 'stat', stat = 'charm_factor', operant = 'gte', value = 3}}], previous_dialogue_option = 1, bonus_effects = [{code = 'dialogue_counter', name = 'sympathy2', op = '+'},{code = 'dialogue_counter', name = 'sympathy2', op = '+'}]},
				{text = "", reqs = [{type = 'master_check', value = {code = 'stat', stat = 'sexuals_factor', operant = 'gte', value = 4}}], previous_dialogue_option = 2, bonus_effects = [{code = 'dialogue_counter', name = 'sympathy2', op = '+'},{code = 'dialogue_counter', name = 'sympathy2', op = '+'}]},
				{text = "", reqs = [], previous_dialogue_option = 4, bonus_effects = [{code = 'dialogue_counter', name = 'sympathy2', op = '+'}]},
			],
			options = [
				{
					code = 'princess_persuation_2_3',
					text = "DIALOGUECONTINUE",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 1,
				},
			],
		},

		{
			reqs = [{type = 'decision', value = 'enslave_option', check = true}],
			image = null,
			character = "$anastasia",
			custom_background = "jail",
			tags = ['dialogue_scene'],
			text = [
				{text = "", reqs = []},
				{text = "", reqs = [{type = 'master_check', value = {code = 'stat', stat = 'sexuals_factor', operant = 'gte', value = 4}}], previous_dialogue_option = 1, bonus_effects = [{code = 'dialogue_counter', name = 'sympathy2', op = '+'},{code = 'dialogue_counter', name = 'sympathy2', op = '+'}]},
				{text = "", reqs = [{type = 'master_check', value = {code = 'stat', stat = 'charm_factor', operant = 'gte', value = 4}}], previous_dialogue_option = 2, bonus_effects = [{code = 'dialogue_counter', name = 'sympathy2', op = '+'},{code = 'dialogue_counter', name = 'sympathy2', op = '+'}]},
			],
			options = [
				{
					code = 'princess_persuation_2_3',
					text = "DIALOGUECONTINUE",
					type = 'next_dialogue',
					reqs = [],
					dialogue_argument = 1,
				},
			],
		},

		]

	},

	princess_persuation_2_3 = {
		variations = [
			{
				reqs = [{type = 'local_counter', name = 'sympathy2', add_stat = 'sexuals_factor', operant = 'gte', value = 11, check = true},
				{type = 'decision', value = 'marry_option', check = true}],
				image = null,
				character = "$anastasia",
				custom_background = "jail",
				tags = ['dialogue_scene', 'master_translate'],
				text = [
					{text = "ANASTASIA_PERSUASION_53", reqs = []},
					{text = "ANASTASIA_ACCEPT_MARRY", reqs = [], bonus_effects = [{code = 'decision', value = 'AnastasiaMarry'}]}, #req same as variation's
					{text = "ANASTASIA_PERSUASION_57", reqs = [{type = 'decision', value = 'AireAnastasiaPersuasion', check = true}]},
				],
				options = [
					{
						code = 'princess_persuation_2_amelia',
						text = "DIALOGUECONTINUE",
						reqs = [{type = 'decision', value = 'AireAnastasiaPersuasion', check = true}],
						type = 'next_dialogue',
						dialogue_argument = 1,
						bonus_effects = [{code = 'decision', value = 'persuade_2_completed'}]
					},
					{
						code = 'princess_recriut_finish_1',
						text = "DIALOGUECONTINUE",
						reqs = [{type = 'decision', value = 'AireAnastasiaPersuasion', check = false}],
						type = 'next_dialogue',
						dialogue_argument = 1,
						bonus_effects = [{code = 'decision', value = 'persuade_2_completed'}]
					},
				],
			},
			{
				reqs = [
					{type = 'local_counter', name = 'sympathy2', add_stat = 'charm_factor', operant = 'gte', value = 8, check = true},
					{type = 'decision', value = 'enslave_option', check = true}],
				image = null,
				character = "$anastasia",
				custom_background = "jail",
				tags = ['dialogue_scene', 'master_translate'],
				text = [
					{text = "ANASTASIA_PERSUASION_53", reqs = []},
					{text = "ANASTASIA_ACCEPT_ENSLAVE", reqs = []}, #req same as variation's
					{text = "ANASTASIA_PERSUASION_57", reqs = [{type = 'decision', value = 'AireAnastasiaPersuasion', check = true}]},
				],
				options = [
					{
						code = 'princess_persuation_2_amelia',
						text = "DIALOGUECONTINUE",
						reqs = [{type = 'decision', value = 'AireAnastasiaPersuasion', check = true}],
						type = 'next_dialogue',
						dialogue_argument = 1,
						bonus_effects = [{code = 'decision', value = 'persuade_2_completed'}]
					},
					{
						code = 'princess_recriut_finish_1',
						text = "DIALOGUECONTINUE",
						reqs = [{type = 'decision', value = 'AireAnastasiaPersuasion', check = false}],
						type = 'next_dialogue',
						dialogue_argument = 1,
						bonus_effects = [{code = 'decision', value = 'persuade_2_completed'}]
					},
				],
			},
			{
				reqs = [], #failcase, abusing current variation selection in imm. should be last variation!
				image = null,
				character = "$anastasia",
				custom_background = "jail",
				tags = ['dialogue_scene', 'master_translate'],
				text = [
					{text = "ANASTASIA_PERSUASION_53", reqs = []},
					{text = "ANASTASIA_PERSUASION_54", reqs = []},
				],
				options = [
					{
						code = 'princess_persuation_2_fail',
						text = "DIALOGUECONTINUE",
						reqs = [],
						type = 'next_dialogue',
						dialogue_argument = 1,
						bonus_effects = [{code = 'decision', value = 'AnastasiaRejected'}] #this decision for some reason not added onto first persuation fail
					},
				],
			},
		]
	},

	princess_persuation_2_amelia = {
		image = null,
		custom_background = "jail",
		character = "$anastasia",
		character2 = "$amelia",
		tags = ['dialogue_scene', 'master_translate'],
		text = [
			{text = "ANASTASIA_PERSUASION_58", reqs = []},
		],
		options = [
			{
				code = 'princess_recriut_finish_1',
				text = "DIALOGUELEAVE",
				reqs = [],
				type = 'next_dialogue',
				dialogue_argument = 1,
			},
		],
	},

	princess_recriut_finish_1 = {
		image = null,
		custom_background = "jail",
		character = "$amelia",
		tags = ['dialogue_scene'],
		text = [
			{text = "ANASTASIA_PERSUASION_59", reqs = []},
		],
		options = [
			{
				code = 'princess_recriut_finish_2',
				text = "ANASTASIA_PERSUASION_OPTION_43",
				reqs = [],
				type = 'next_dialogue',
				dialogue_argument = 1,
			},
			{
				code = 'princess_recriut_finish_2',
				text = "ANASTASIA_PERSUASION_OPTION_44",
				reqs = [],
				type = 'next_dialogue',
				dialogue_argument = 2,
			},
			{
				code = 'princess_recriut_finish_2',
				text = "ANASTASIA_PERSUASION_OPTION_45",
				reqs = [],
				type = 'next_dialogue',
				dialogue_argument = 3,
			},
		],
	},

	princess_recriut_finish_2 = {
		image = null,
		custom_background = "jail",
		character = "$amelia",
		tags = ['dialogue_scene'],
		text = [
			{text = "ANASTASIA_PERSUASION_60", reqs = [], previous_dialogue_option = 1},
			{text = "ANASTASIA_PERSUASION_61", reqs = [], previous_dialogue_option = 2},
			{text = "ANASTASIA_PERSUASION_62", reqs = [], previous_dialogue_option = 3},
			{text = "ANASTASIA_PERSUASION_63", reqs = [],},
		],
		options = [
			{
				code = 'close',
				text = "DIALOGUECLOSE",
				type = 'next_dialogue',
				reqs = [],
				bonus_effects = [{code = 'add_timed_event', value = 'princess_declaration_1', args = [{type = 'add_to_date', date = [3,3], hour = 1}]}, {code = 'update_city'}, {code = 'complete_quest', value = 'princess_persuasion'}],
				dialogue_argument = 1,
			},
		],
	},

	princess_recriut_good_setup = {
		image = null,
		tags = ['dialogue_scene'],
		text = [
			{text = "DIALOGUECONTINUE", reqs = [], previous_dialogue_option = 0, bonus_effects = [
				{code = 'decision', value = 'mindbreak_enabled'},
				{code = 'decision', value = 'marry_option'},
				{code = 'decision', value = 'enslave_option'},
				{code = 'decision', value = 'enslave_bracelet'},
				{code = 'decision', value = 'aire_is_saved'},
				{code = 'decision', value = 'AireAnastasiaPersuasionAgree'},
				{code = 'decision', value = 'persuade_1_completed'},
				{code = 'decision', value = 'has_bracelet'},
			]},
		],
		options = [
			{
				code = 'princess_persuation_init',
				text = "DIALOGUECONTINUE",
				reqs = [],
				dialogue_argument = 0,
			},
			{
				code = 'princess_persuation_2_init',
				text = "DIALOGUECONTINUE",
				reqs = [],
				dialogue_argument = 0,
			},
		],
	},

	princess_recriut_bad_setup = {
		image = null,
		tags = ['dialogue_scene'],
		text = [
			{text = "DIALOGUECONTINUE", reqs = [], previous_dialogue_option = 0, bonus_effects = [
				{code = 'decision', value = 'mindbreak_enabled'},
				{code = 'decision', value = 'marry_option'},
				{code = 'decision', value = 'enslave_option'},
				{code = 'decision', value = 'aire_raped'},
				{code = 'decision', value = 'AireAnastasiaPersuasionAgree'},
			]},
		],
		options = [
			{
				code = 'princess_persuation_init',
				text = "DIALOGUECONTINUE",
				reqs = [],
				dialogue_argument = 0,
			},
			{
				code = 'princess_persuation_2_init',
				text = "DIALOGUECONTINUE",
				reqs = [],
				dialogue_argument = 0,
			},
		],
	},
}
