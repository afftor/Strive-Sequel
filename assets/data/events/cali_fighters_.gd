extends Reference
var data = {
	cali_goblins_1 = {
		variations = [ { # NO CALI
			image = null, tags = ['dialogue_scene'],
			reqs = [{type = "location_has_specific_slaves", check = false, location = 'quest_cali_goblins_location', reqs = [
					{code = 'unique', value = 'cali'}]}], 
			text = [{text = 'CALI_GOBLINS_NO_CALI', reqs = []}], 
			options = [ {
				code = 'close', text = "DIALOGUECLOSE", reqs = [], dialogue_argument = 1, type = 'next_dialogue', 
			} ]
		}, {
			image = null, music = "cali_theme", tags = ['dialogue_scene', 'master_translate'], reqs = [{type = "location_has_specific_slaves", check = true, location = 'quest_cali_goblins_location', reqs = [
					{code = 'unique', value = 'cali'}]}], character = "$cali",
			text = [ {text = "CALI_GOBLINS_1", reqs = []} ],
			options = [ {
				code = 'quest_fight', args = 'cali_goblins_first',
				text = "DIALOGUEFIGHTOPTION", reqs = [], dialogue_argument = 1, type = 'next_dialogue', 
			}, ],
		},
		]
	},

	cali_goblins_2 = {
		image = null, music = "cali_theme", tags = ['dialogue_scene'], reqs = [], 
		text = [ {text = "CALI_GOBLINS_2", reqs = []} ],
		options = [ {
			code = 'cali_goblins_3', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue',
		}, ],
	},

	cali_goblins_3 = {
		image = null, tags = ['dialogue_scene', 'master_translate'], reqs = [], 
		text = [ {text = "CALI_GOBLINS_3", reqs = []} ],
		options = [ {
			code = 'cali_goblins_4', text = "CALI_GOBLINS_3_OPTION_1", reqs = [], dialogue_argument = 1, type = 'next_dialogue',
			bonus_effects = [{code = "affect_unique_character", name = "cali", type = "stat", stat = "affection", value = 20}],
		}, {
			code = 'cali_goblins_4', text = "CALI_GOBLINS_3_OPTION_2", reqs = [], dialogue_argument = 2, type = 'next_dialogue',
			bonus_effects = [{code = "affect_unique_character", name = "cali", type = "stat", stat = "affection", value = -20}],
		}, ],
	},

	cali_goblins_4 = {
		image = null, tags = ['dialogue_scene', 'master_translate'], reqs = [], 
		text = [ {text = "CALI_GOBLINS_4_1", reqs = [], previous_dialogue_option = 1},
		{text = "CALI_GOBLINS_4_2", reqs = [], bonus_effects = [], previous_dialogue_option = 2}, ], # TODO apply 12 turn injury to cali
		options = [ {
			code = 'quest_fight', args = 'cali_goblins_second',
			text = "DIALOGUEFIGHTOPTION", reqs = [], dialogue_argument = 1, type = 'next_dialogue', 
		}, ],
	},

	cali_goblins_5 = {
		image = null, music = "cali_theme", tags = ['dialogue_scene'], reqs = [], character = "$cali",
		text = [ {text = "CALI_GOBLINS_5", reqs = []} ],
		options = [ {
			code = 'cali_goblins_6', text = "CALI_GOBLINS_5_OPTION_1", reqs = [], dialogue_argument = 1, type = 'next_dialogue',
		}, {
			code = 'cali_goblins_6', text = "CALI_GOBLINS_5_OPTION_2", reqs = [], dialogue_argument = 2, type = 'next_dialogue',
		}, {
			code = 'cali_goblins_6', text = "CALI_GOBLINS_5_OPTION_3", reqs = [], dialogue_argument = 3, type = 'next_dialogue',
		}, ],
	},

	cali_goblins_6 = {
		image = null, tags = ['dialogue_scene', 'master_translate'], reqs = [], character = "$cali",
		text = [ {text = "CALI_GOBLINS_6_1", reqs = [], previous_dialogue_option = 1},
		{text = "CALI_GOBLINS_6_2AND3", reqs = [], previous_dialogue_option = [2,3]} ],
		options = [ {
			code = 'cali_goblins_7', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue',
		}, ],
	},

	cali_goblins_7 = {
		image = null, tags = ['dialogue_scene'], reqs = [], character = "$cali",
		text = [ {text = "CALI_GOBLINS_7", reqs = []} ],
		options = [ {
			code = 'cali_goblins_8', text = "CALI_GOBLINS_7_OPTION_1", reqs = [], dialogue_argument = 1, type = 'next_dialogue',
		}, {
			code = 'cali_goblins_8', text = "CALI_GOBLINS_7_OPTION_2", reqs = [], dialogue_argument = 2, type = 'next_dialogue',
		}, {
			code = 'cali_goblins_8', text = "CALI_GOBLINS_7_OPTION_3", reqs = [], dialogue_argument = 3, type = 'next_dialogue',
		}, ],
	},

	cali_goblins_8 = {
		image = null, tags = ['dialogue_scene', 'master_translate'], reqs = [], character = "$cali",
		text = [ {text = "CALI_GOBLINS_8_1", reqs = [], previous_dialogue_option = 1},
		{text = "CALI_GOBLINS_8_2", reqs = [], previous_dialogue_option = 2}, 
		{text = "CALI_GOBLINS_8_3", reqs = [], previous_dialogue_option = 3},
		{text = "CALI_GOBLINS_8_ADDITIONAL", reqs = []},],
		options = [ {
			code = 'close', text = "DIALOGUECLOSE", reqs = [], dialogue_argument = 1, type = 'next_dialogue',
			bonus_effects = [ {code = 'progress_quest', value = 'cali_fighters_quest', stage = 'stage3'},
			{code = 'add_timed_event', value = "cali_sex_1_1", args = [{type = 'add_to_date', date = [1,1], hour = 3}]},
			{code = 'set_completed_active_location'}, ]
		}, ],
	},

	cali_sex_1_1 = {
		image = null,  music = "intimate", tags = ['dialogue_scene', 'master_translate'], reqs = [], 
		unlocked_gallery_seq = "cali_touching",
		text = [ {text = "CALI_SEX_1_1", reqs = []} ],
		dialogue_type = 2,
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		custom_background = "cali_touching_1",
		common_effects = [{code = 'unique_character_changes', value = 'cali', args = [
			{code = 'tag', operant = 'remove', value = 'no_sex'}]}],
		options = [ {
			code = 'cali_sex_1_2', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue',
		}, ],
	},

	cali_sex_1_2 = {
		image = null, tags = ['dialogue_scene', 'master_translate'], reqs = [], 
		text = [ {text = "CALI_SEX_1_2", reqs = []} ],
		dialogue_type = 2,
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		custom_background = "cali_touching_2",
		options = [ {
			code = 'cali_sex_2', text = "CALI_SEX_1_OPTION_1", reqs = [], dialogue_argument = 1, type = 'next_dialogue',
		}, {
			code = 'cali_sex_2', text = "CALI_SEX_1_OPTION_2", reqs = [], dialogue_argument = 2, type = 'next_dialogue',
		}, {
			code = 'cali_sex_2_3', text = "CALI_SEX_1_OPTION_3", reqs = [], dialogue_argument = 3, type = 'next_dialogue',
		}, ],
	},

	cali_sex_2 = {
		image = null, tags = ['dialogue_scene', 'master_translate'], reqs = [],
		text = [ {text = "CALI_SEX_2_1AND2", reqs = []} ],
		dialogue_type = 2,
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		custom_background = "cali_touching_3",
		options = [ {
			code = 'cali_sex_3_1', text = "CALI_SEX_2_1AND2_OPTION_1", reqs = [], dialogue_argument = 1, type = 'next_dialogue',
		}, {
			code = 'cali_sex_3_1', text = "CALI_SEX_2_1AND2_OPTION_2", reqs = [], dialogue_argument = 2, type = 'next_dialogue',
		},  ],
	},

	cali_sex_3_1 = {
		image = null, tags = ['dialogue_scene', 'master_translate'], reqs = [],
		text = [ {text = "CALI_SEX_3_1", reqs = []} ],
		dialogue_type = 2,
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		custom_background = "cali_touching_3",
		options = [ {
			code = 'cali_sex_3_2', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue',
		}, ],
	},

	cali_sex_3_2 = {
		image = null, tags = ['dialogue_scene', 'master_translate'], reqs = [],
		text = [ {text = "CALI_SEX_3_2", reqs = []} ],
		dialogue_type = 2,
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		custom_background = "cali_touching_4",
		options = [ {
			code = 'cali_sex_4', text = "CALI_SEX_3_OPTION_1", reqs = [], dialogue_argument = 1, type = 'next_dialogue',
		}, {
			code = 'cali_sex_4', text = "CALI_SEX_3_OPTION_2", reqs = [], dialogue_argument = 2, type = 'next_dialogue',
		},  ],
	},

	cali_sex_4 = {
		image = null,  music = "cali_theme", tags = ['dialogue_scene', 'master_translate'], reqs = [],character = "$cali",
		text = [ {text = "CALI_SEX_4_1", reqs = [], previous_dialogue_option = 1},
		{text = "CALI_SEX_4_2", reqs = [], previous_dialogue_option = 2}, 
		{text = "CALI_SEX_4_ADDITIONAL", reqs = []},],
		dialogue_type = 1,
		options = [ {
			code = 'close', text = "DIALOGUECLOSE", reqs = [], dialogue_argument = 2, type = 'next_dialogue',
		}, ],
	},

	cali_sex_2_3 = {
		image = null, tags = ['dialogue_scene', 'master_translate'], reqs = [], 
		text = [ {text = "CALI_SEX_2_3", reqs = []} ],
		dialogue_type = 1,
		options = [ {
			code = 'close', text = "CALI_SEX_2_3_OPTION_1", reqs = [], dialogue_argument = 1, type = 'next_dialogue',
			bonus_effects = [{code = 'add_timed_event', value = "cali_sex_1_1", args = [{type = 'add_to_date', date = [3,3], hour = 3}]}]
		}, {
			code = 'close', text = "CALI_SEX_2_3_OPTION_2", reqs = [], dialogue_argument = 2, type = 'next_dialogue',
		},  ],
	},
}
