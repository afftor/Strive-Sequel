extends Reference
var data = {
	fighters_introduction1 = {
		image = null,
		character = 'duncan',
		tags = ['dialogue_scene'],
		text = [
		{text = "FIGHTERSINTRODUCTION1", reqs = []},
		],
		options = [
		{code = 'fighters_introduction2', text = "FIGHTERSINTRODUCTION1REPLY1", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		{code = 'fighters_introduction2', text = "FIGHTERSINTRODUCTION1REPLY2", reqs = [], dialogue_argument = 2, type = 'next_dialogue'},
		],
		
	},

	fighters_questions = {
		image = null,
		character = 'duncan',
		tags = ['dialogue_scene'],
		text = [
		{text = "FIGHTERSQUESTIONS_1", reqs = [], previous_dialogue_option = 1},
		{text = "FIGHTERSQUESTIONS_2", reqs = [], previous_dialogue_option = 2},
		{text = "FIGHTERSQUESTIONS_3", reqs = [], previous_dialogue_option = 3},
		{text = "FIGHTERSQUESTIONS_4", reqs = [], previous_dialogue_option = 4},
		],
		options = [
		{code = 'fighters_questions', text = "FIGHTERSQUESTIONREPLY1", reqs = [], dialogue_argument = 2, remove_after_first_use = true},
		{code = 'fighters_questions', text = "FIGHTERSQUESTIONREPLY2", reqs = [], dialogue_argument = 3, remove_after_first_use = true},
		{code = 'fighters_questions', text = "FIGHTERSQUESTIONREPLY3", reqs = [], dialogue_argument = 4, remove_after_first_use = true},
		{code = 'fighters_introduction2', text = "FIGHTERSASKQUESTIONSRETURN", reqs = [], dialogue_argument = 5},
		],
		
	},

	lich_enc_initiate = {
		image = null,
		character = '$aire',
		tags = ['dialogue_scene'],
		text = [
		{text = tr("LICHENCINITIATE"), reqs = []}
		],
		options = [
		{code = 'lich_enc_fight', text = "LICHENCINITIATEREPLY1", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		{code = 'lich_ech_fight_scholar', text = "LICH_ENC_SCHOLAR_OPTION", reqs = [{type = 'master_check', value = [{code = 'has_profession', profession = 'scholar', check = true}]}], dialogue_argument = 3, type = 'next_dialogue'},
		{code = 'lich_enc_talk1', text = "LICHENCINITIATEREPLY2", reqs = [], dialogue_argument = 2, type = 'next_dialogue'},
		],
	},

	lich_ech_fight_scholar = {
		image = null,
		tags = ['dialogue_scene'],
		text = [
		{text = "LICH_ENC_FIGHT_SCHOLAR", reqs = []}
		],
		options = [
		{code = 'quest_fight', text = tr("DIALOGUEFIGHTOPTION"), reqs = [], args = 'lich_fight_easy', dialogue_argument = 1},
		],
	},

	lich_enc_fight = {
		image = null,
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHENCFIGHT", reqs = []}
		],
		options = [
		{code = 'quest_fight', text = tr("DIALOGUEFIGHTOPTION"), reqs = [], args = 'lich_fight_easy', 
		bonus_effects = [{code = 'decision', value = 'aire_is_dead'}], dialogue_argument = 1},
		],
	},

	lich_enc_talk1 = {
		image = null,
		tags = ['dialogue_scene'],
		text = "LICHENCTALK1",
		options = [
		{code = 'quest_fight', text = "LICHENCTALK1REPLY1", reqs = [], args = 'lich_fight_normal', dialogue_argument = 1, type = 'next_dialogue'},
		{code = 'lich_enc_talk2', text = "LICHENCTALK1REPLY2", reqs = [], dialogue_argument = 2, type = 'next_dialogue'},
		{code = 'lich_enc_talk2', text = "LICHENCTALK1REPLY3", reqs = [], dialogue_argument = 3, type = 'next_dialogue'},
		],
	},

	lich_enc_talk2 = {
		image = null,
		tags = ['dialogue_scene'],
		text = "LICHENCTALK2",
		options = [
		{code = 'quest_fight', text = "LICHENCTALK2REPLY1", reqs = [], args = 'lich_fight_normal', dialogue_argument = 1, type = 'next_dialogue'},
		{code = 'lich_enc_talk3', text = "LICHENCTALK2REPLY2", reqs = [], dialogue_argument = 2, type = 'next_dialogue'},
		{code = 'quest_fight', text = "LICHENCTALK2REPLY3", reqs = [], args = 'lich_fight_normal', dialogue_argument = 3, type = 'next_dialogue'},
		],
	},

	lich_enc_talk3 = {
		image = null,
		tags = ['dialogue_scene'],
		text = "LICHENCTALK3",
		options = [
		{code = 'quest_fight', text = "LICHENCTALK3REPLY1", reqs = [], args = 'lich_fight_normal', dialogue_argument = 1, type = 'next_dialogue'},
		{code = 'lich_enc_talk4', text = "LICHENCTALK3REPLY2", reqs = [], dialogue_argument = 2, type = 'next_dialogue'},
		{code = 'lich_enc_conclusion', text = "LICHENCTALK3REPLY3", reqs = [], dialogue_argument = 3, type = 'next_dialogue'},
		{code = 'lich_enc_talk5', text = "LICHENCTALK3REPLY4", reqs = [], dialogue_argument = 4},
		],
	},

	lich_enc_talk4 = {
		image = null,
		tags = ['dialogue_scene'],
		text = "LICHENCTALK4",
		common_effects = [{code = 'decision', value = 'lich_extra_reward'},{code = 'make_loot', pool = [['fighters_lich_bonus_loot',1]]},{code = 'open_loot'}],
		options = [
		{code = 'quest_fight', text = "LICHENCTALK4REPLY1", reqs = [], args = 'lich_fight_normal', dialogue_argument = 1, type = 'next_dialogue'},
		{code = 'lich_enc_conclusion', text = "LICHENCTALK4REPLY2", reqs = [], dialogue_argument = 2, type = 'next_dialogue'},
		{code = 'lich_enc_talk5', text = "LICHENCTALK4REPLY3", reqs = [], dialogue_argument = 3},
		],
	},

	lich_enc_talk5 = {
		image = null,
		tags = ['dialogue_scene'],
		text = "LICHENCTALK5",
		options = [
		{code = 'quest_fight', text = "LICHENCILLKILLYOU", reqs = [], args = 'lich_fight_normal', dialogue_argument = 1, type = 'next_dialogue'},
		{code = 'lich_enc_conclusion', text = "LICHENCFINE", reqs = [], dialogue_argument = 2, type = 'next_dialogue'},
		{code = 'lich_enc_talk6', text = "LICHENCTALK5REPLY3", reqs = [], dialogue_argument = 3, type = 'next_dialogue'},
		],
	},

	lich_enc_talk6 = {
		variations = [
		{reqs = [
			{type = 'master_check', value = [{code = 'stat', stat = 'physics_factor', operant = 'gte', value = 4}]},
			{type = 'group_size', operant = 'gte', value = 5, orflag = true}],
		image = null,
		tags = ['dialogue_scene'],
		text = [{text = "LICHENCTALK6", reqs = []}],
		options = [
		{code = 'lich_aire_talk1', text = "DIALOGUECONTINUE", reqs = [],
		bonus_effects = [
			{code = 'decision', value = 'aire_is_saved'},
			{code = 'decision', value = 'deal_with_lich'},
			{code = 'material_change', operant = '+', material = 'lich_skull', value = 1},
			{code = 'progress_quest', value = 'fighters_election_quest', stage = 'stage2'},
			], dialogue_argument = 1, type = 'next_dialogue'},
		],
		},
		{reqs = [],
		image = null,
		tags  = ['dialogue_scene'],
		text = [{text = "LICHENCTALK6_1", reqs = []}],
		options = [
		{code = 'quest_fight', text = "LICHENCILLKILLYOU", reqs = [], args = 'lich_fight_normal', dialogue_argument = 1},
		{code = 'lich_enc_conclusion', text = "LICHENCTALK6REPLY2", reqs = [], dialogue_argument = 2, type = 'next_dialogue'},
		],
		},
		],
	},

	lich_enc_win = {
		variations = [
		{reqs = [{type = 'decision', value = 'aire_is_dead', check = false}],
		image = null,
		character = '$aire',
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHENCWINAIRE", reqs = [],
		bonus_effects = [
			{code = 'decision', value = 'aire_is_saved'},
			{code = 'progress_quest', value = 'fighters_election_quest', stage = 'stage2'},
			]},
		],
		options = [
		{code = 'lich_aire_talk1', reqs = [], text = "LICHENCWINAIRENOTDEAD", dialogue_argument = 1},
		],
		},
		{reqs = [],
		image = null,
		tags  = [],
		text = [
		{text = "LICHENCWINELSE", reqs = [],
		bonus_effects = [
			{code = 'progress_quest', value = 'fighters_election_quest', stage = 'stage2'}]},
		],
		options = [
		{code = 'leave', reqs = [], text = tr("DIALOGUELEAVE"), bonus_effects = [{code = 'set_completed_active_location'}]},
		],
		},
		],
	},

	lich_aire_talk1 = {
		image = null,
		character = '$aire',
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK1", reqs = [{type = 'decision', value = 'deal_with_lich', check = false}]},
		{text = "LICHAIRETALK1_DEAL_WITH_LICH", reqs = [{type = 'decision', value = 'deal_with_lich', check = true}]},
		],
		options = [
		{code = 'lich_aire_talk2', text = "LICHAIRETALK1REPLY1", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		{code = 'lich_aire_leave', text = "LICHAIRETALK1REPLY2", reqs = [], dialogue_argument = 2, type = 'next_dialogue'},
		{code = 'lich_aire_talk3', text = "LICHAIRETALK1REPLY3", reqs = [], dialogue_argument = 3, type = 'next_dialogue'},
		{code = 'lich_aire_talk6_1', text = "LICHAIRETALK1REPLY4", reqs = [], dialogue_argument = 4, type = 'next_dialogue'},
		],
	},

	lich_aire_talk2 = {
		image = null,
		character = '$aire',
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK2", reqs = []},
		],
		options = [
		{code = 'lich_aire_talk5', text = "LICHAIRETALK2REPLY1", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		{code = 'lich_aire_talk3', text = "LICHAIRETALK2REPLY2", reqs = [], dialogue_argument = 2, type = 'next_dialogue'},
		{code = 'lich_aire_leave', text = "LICHAIRETALK2REPLY3", reqs = [], dialogue_argument = 3, type = 'next_dialogue'},
		],
	},

	lich_aire_talk3 = {
		image = null,
		unlocked_gallery_seq = "lich_aire_talkk",
		save_scene_to_gallery = true,
		character = '$aire',
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK3", reqs = []},
		],
		options = [
		{code = 'lich_aire_talk4', text = "LICHAIRETALK3REPLY1", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		{code = 'lich_aire_leave', text = "LICHAIRETALK3REPLY2", reqs = [], dialogue_argument = 2, type = 'next_dialogue'},
		],
	},

	lich_aire_talk4 = {
		variations = [
		{reqs = [
		{type = 'master_check', value = [{code = 'stat', stat = 'sexuals_factor', operant = 'gte', value = 4}]},
		],
#		dialogue_type = 2,
#		custom_background = "lich_aire_talk4",
#		scene_type = "ero_scene",
#		save_scene_to_gallery = true,
		image = null,
		character = '$aire',
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK4", reqs = []},
		],
		options = [
#		{code = 'leave', reqs = [], change_dialogue_type = 1, text = tr("DIALOGUELEAVE"), dialogue_argument = 1, bonus_effects = [{code = 'decision', value = 'aire_had_sex'},
#			{code = 'progress_quest', value = 'fighters_election_quest', stage = 'stage2'},
#			{code = 'remove_quest_location', value = 'quest_fighters_lich'}]
#		},
		{code = 'lich_aire_talk4_1', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue'}
		],
		},
		{reqs = [],
		image = null,
		character = '$aire',
		tags  = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK4_BAD", reqs = []},
		],
		options = [
		{code = 'lich_aire_leave', text = "LICHAIRETALK4_BADREPLY1", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		{code = 'lich_aire_talk6_1', text = "LICHAIRETALK4_BADREPLY2", reqs = [], dialogue_argument = 2, type = 'next_dialogue'},
		],
		},
		],
	},

	lich_aire_talk4_1 = {
		image = null,
		character = '$aire',
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK4_1", reqs = []},
		],
		options = [
		{code = 'lich_aire_talk4_2', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		],
	},

	lich_aire_talk4_2 = {
		image = null,
		character = '$aire',
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK4_2", reqs = []},
		],
		options = [
#		{code = 'lich_aire_talk4_3', text = tr("DIALOGUECONTINUE") + tr("DIALOGUESKIPSEXSCENE"), reqs = [], dialogue_argument = 1, type = 'next_dialogue', change_dialogue_type = 2},
		{code = 'lich_aire_talk4_3', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue', change_dialogue_type = 2},
		],
	},

	lich_aire_talk4_3 = {
		custom_background = "lich_aire_talk4",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		image = null,
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK4_3", reqs = []},
		],
		options = [
		{code = 'lich_aire_talk4_4', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		],
	},

	lich_aire_talk4_4 = {
		custom_background = "lich_aire_talk4",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		image = null,
		tags = [],
		text = [
		{text = "LICHAIRETALK4_4", reqs = []},
		],
		options = [
			{code = 'leave', reqs = [], text = tr("DIALOGUELEAVE"), dialogue_argument = 1, bonus_effects = [{code = 'decision', value = 'aire_had_sex'},
			{code = 'progress_quest', value = 'fighters_election_quest', stage = 'stage2'},
			{code = 'set_completed_active_location'}]
		},
		],
	},

	lich_aire_talk5 = {
		image = null,
		unlocked_gallery_seq = "lich_aire_talk",
		save_scene_to_gallery = true,
		character = '$aire',
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK5", reqs = []},
		],
		options = [
		{code = 'lich_aire_talk3', text = "LICHAIRETALK5REPLY1", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		{code = 'lich_aire_leave', text = "LICHAIRETALK5REPLY2", reqs = [], dialogue_argument = 2, type = 'next_dialogue'},
		{code = 'lich_aire_talk6_1', text = "LICHAIRETALK5REPLY3", reqs = [], dialogue_argument = 3, type = 'next_dialogue'},
		],
	},

	lich_aire_talk6_1 = {
		image = null,
		character = '$aire',
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK6_1", reqs = []},
		],
		options = [
		{code = 'lich_aire_talk6_2', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue', change_dialogue_type = 2}
		],
	},

	lich_aire_talk6_2 = {
		image = null,
		custom_background = "lich_aire_talk7",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK6_2", reqs = []},
		],
		options = [
		{code = 'lich_aire_talk6_3', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		],
	},

	lich_aire_talk6_3 = {
		image = null,
		custom_background = "lich_aire_talk7",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK6_3", reqs = []},
		],
		options = [
		{code = 'lich_aire_talk6_4', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		],
	},

	lich_aire_talk6_4 = {
		image = null,
		custom_background = "lich_aire_talk7",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK6_4", reqs = []},
		],
		options = [
		{code = 'lich_aire_talk6_5', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		],
	},

	lich_aire_talk6_5 = {
		image = null,
		custom_background = "lich_aire_talk7",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK6_5", reqs = []},
		],
		options = [
		{code = 'lich_aire_talk6_6', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		],
	},

	lich_aire_talk6_6 = {
		image = null,
		custom_background = "lich_aire_talk7",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		tags = ['dialogue_scene'],
		text = [
		{text = "LICHAIRETALK6_6", reqs = []},
		],
		options = [
		{code = 'lich_aire_talk7', text = "LICHAIRETALK6REPLY1", reqs = [],
		bonus_effects = [{code = 'decision', value = 'aire_is_dead'}], dialogue_argument = 1, type = 'next_dialogue', change_dialogue_type = 1},
		{code = 'lich_aire_leave', text = "LICHAIRETALK6REPLY2", reqs = [], dialogue_argument = 2, type = 'next_dialogue', change_dialogue_type = 1, bonus_effects = [{code = 'decision', value = 'aire_raped'}]},
		],
	},

	lich_aire_talk7 = {
		image = null,
		tags = [],
		text = [
		{text = "LICHAIRETALK7", reqs = []},
		],
		options = [
		{code = 'leave', text = tr("DIALOGUELEAVE"), reqs = [], bonus_effects = [{code = 'decision', value = 'aire_is_dead'},
			{code = 'progress_quest', value = 'fighters_election_quest', stage = 'stage2'},
			{code = 'set_completed_active_location'}]},
		],
	},
}
