extends Reference
var data = {
	xari_encounter7 = {
		variations = [
			{image = null,
			character = 'xari',
			tags = ['dialogue_scene'],
			text = [{text = "XARIENCOUNTER7_1", reqs = []}],
			reqs = [
				{type = 'master_check', value = [{code = 'one_of_races', value = ['Elf', 'TribalElf', 'DarkElf']}, {code = 'sex', operant = 'neq', value = 'female'}]},
				{type = 'censor_mode', check = false}
			],
			options = [
				{code = 'xari_encounter8', text = tr("DIALOGUECONTINUE"), reqs = [], type = 'next_dialogue', dialogue_argument = 1, change_dialogue_type = 2},
				{code = 'close', text = tr("DIALOGUECLOSE"), reqs = [{type = 'censor_mode', check = true}], bonus_effects = [{code = 'progress_quest', value = 'mages_election_quest', stage = 'stage1'}, {code = "update_location"}]},
			]
		},
			{image = null,
			character = 'xari',
			tags = ['dialogue_scene'],
			text = [{text = "XARIENCOUNTER7_2", reqs = []}], 
			reqs = [
				{type = 'master_check', value = [{code = 'sexuals_factor', operant = 'gte', value = 4}, {code = 'sex', operant = 'neq', value = 'female'}]},
				{type = 'censor_mode', check = false}
			],
			options = [
				{code = 'xari_encounter8', text = tr("DIALOGUECONTINUE"), reqs = [], type = 'next_dialogue', dialogue_argument = 1, change_dialogue_type = 2},
				{code = 'close', text = tr("DIALOGUECLOSE"), reqs = [{type = 'censor_mode', check = true}], bonus_effects = [{code = 'progress_quest', value = 'mages_election_quest', stage = 'stage1'}, {code = "update_location"}]},
			]
		},
			{image = null,
			character = 'xari',
			tags = [],
			text = [{text = "XARIENCOUNTER7_3", reqs = []}], 
			reqs = [{type = 'master_check', value = [{code = 'sex', operant = 'eq', value = 'female'}]}],
			options = [
				{code = 'close', text = tr("DIALOGUECLOSE"), reqs = [], bonus_effects = [{code = 'progress_quest', value = 'mages_election_quest', stage = 'stage1'}, {code = "update_location"}]},
			]
		},
			{image = null,
			character = 'xari',
			tags = ['dialogue_scene'],
			text = [{ text = "XARIENCOUNTER7_4", reqs = [] }],
			reqs = [{type = 'master_check', value = [{code = 'sexuals_factor', operant = 'lt', value = 4}]}],
			options = [
				{code = 'close', text = tr("DIALOGUECLOSE"), reqs = [], bonus_effects = [{code = "update_location"}]},
			]
		},
	],
	},
	
	xari_encounter8 = {
		image = null,
		custom_background = "xari_encounter8",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
#		dialogue_type = 2,
#		character = 'xari',
		tags = ['dialogue_scene'],
		text = [
			{text = "XARIENCOUNTER8_1", reqs = [{type = 'master_check', value = [{code = 'stat', stat = 'sexuals_factor', operant = 'gte', value = 3}]}]},
			{text = "XARIENCOUNTER8_2", reqs = [{type = 'master_check', value = [{code = 'stat', stat = 'sexuals_factor', operant = 'lt', value = 3}]}]},
			{text = "XARIENCOUNTER8_3", reqs = []},
		],
		options = [
			{code = 'close' , text = tr("DIALOGUECLOSE"), reqs = [], bonus_effects = [{code = 'progress_quest', value = 'mages_election_quest', stage = 'stage2'}, {code = 'screen_black_transition', value = 1}, {code = 'decision', value = 'slept_with_xari'}]}
		]
	},
}
