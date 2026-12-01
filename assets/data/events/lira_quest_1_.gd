extends Reference
var data = {
	lira_quest_1_search_grove = {
		image = null, character = '$lira',
		tags = ['dialogue_scene'],
		reqs = [],
		text = [{text = "LIRA_QUEST_1_SEARCH_GROVE", reqs = []}],
		options = [
			{code = 'lira_quest_1_patrol_confrontation', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		],
	},

	lira_quest_1_patrol_confrontation = {
		image = "lira_forest_patrol",
		tags = ['dialogue_scene', 'master_translate'],
		reqs = [],
		text = [{text = "LIRA_QUEST_1_PATROL_CONFRONTATION", reqs = []}],
		options = [
			{code = 'lira_quest_1_patrol_result', text = "LIRA_QUEST_1_OPTION_SHE_IS_NOT_A_PRIESTESS", reqs = [], dialogue_argument = 1, type = 'next_dialogue',
				bonus_effects = [{code = 'dialogue_counter', name = 'df_balance', op = '+'}]},
			{code = 'lira_quest_1_patrol_result', text = "LIRA_QUEST_1_OPTION_EXILED_MEANS", reqs = [], dialogue_argument = 2, type = 'next_dialogue',
				bonus_effects = [{code = 'dialogue_counter', name = 'df_balance', op = '-'}]},
		],
	},

	lira_quest_1_patrol_result = {
		image = "lira_forest_patrol",
		tags = ['dialogue_scene', 'master_translate'],
		reqs = [],
		text = [
			{text = "LIRA_QUEST_1_PATROL_DEPENDENCY", reqs = [], previous_dialogue_option = 1},
			{text = "LIRA_QUEST_1_PATROL_FREEDOM", reqs = [], previous_dialogue_option = 2},
			{text = "LIRA_QUEST_1_PATROL", reqs = []},
		],
		options = [
			{code = 'lira_quest_1_grove_arrival', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		],
	},

	lira_quest_1_grove_arrival = {
		image = null, character = '$lira',
		tags = ['dialogue_scene'],
		reqs = [],
		text = [{text = "LIRA_QUEST_1_GROVE_ARRIVAL", reqs = []}],
		options = [
			{code = 'lira_quest_1_centipede_warning', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		],
	},

	lira_quest_1_centipede_warning = {
		music = "threat",
		image = null, character = '$lira',
		tags = ['dialogue_scene'],
		reqs = [],
		text = [{text = "LIRA_QUEST_1_CENTIPEDE_WARNING", reqs = []}],
		options = [
			{code = 'lira_quest_1_fight_ready', text = "LIRA_QUEST_1_OPTION_STAY_BACK_AND_HELP", reqs = [], dialogue_argument = 1, type = 'next_dialogue', bonus_effects = [{code = 'dialogue_counter', name = 'df_balance', op = '+'}]},
			{code = 'lira_quest_1_fight_ready', text = "LIRA_QUEST_1_OPTION_WE_FIGHT_TOGETHER", reqs = [], dialogue_argument = 2, type = 'next_dialogue', bonus_effects = [{code = 'dialogue_counter', name = 'df_balance', op = '-'}]},
		],
	},

	lira_quest_1_fight_ready = {
		image = null, character = '$lira',
		tags = ['dialogue_scene'],
		reqs = [],
		text = "LIRA_QUEST_1_FIGHT_READY",
		options = [
			{code = 'quest_fight', text = "DIALOGUEFIGHTOPTION", reqs = [], args = 'lira_grove_centipedes', dialogue_argument = 1, type = 'next_dialogue'},
		],
	},

	lira_quest_1_fight_aftermath_1 = {
		image = null, character = '$lira',
		tags = ['dialogue_scene', 'master_translate'],
		reqs = [],
		text = [
			{text = "LIRA_QUEST_1_FIGHT_AFTERMATH", reqs = []},
			{text = "LIRA_QUEST_1_DEPENDENCY_FIGHT_AFTERMATH", reqs = [{type = 'local_counter', name = 'df_balance', operant = 'gte', value = 0, check = true}]},
			{text = "LIRA_QUEST_1_FREEDOM_FIGHT_AFTERMATH", reqs = [{type = 'local_counter', name = 'df_balance', operant = 'lt', value = 0, check = true}]},
		],
		options = [
			{code = 'lira_quest_1_fight_aftermath_2', text = "LIRA_QUEST_1_OPTION_YOU_DID_GREAT", reqs = [{type = 'local_counter', name = 'df_balance', operant = 'gte', value = 0, check = true}], dialogue_argument = 1, type = 'next_dialogue'},
			{code = 'lira_quest_1_fight_aftermath_2', text = "LIRA_QUEST_1_OPTION_NATURAL_WITH_THIS_MAGIC", reqs = [{type = 'local_counter', name = 'df_balance', operant = 'gte', value = 0, check = true}], dialogue_argument = 1, type = 'next_dialogue'},
			{code = 'lira_quest_1_fight_aftermath_2', text = "LIRA_QUEST_1_OPTION_PENT_UP_RAGE", reqs = [{type = 'local_counter', name = 'df_balance', operant = 'lt', value = 0, check = true}], dialogue_argument = 2, type = 'next_dialogue'},
			{code = 'lira_quest_1_fight_aftermath_2', text = "LIRA_QUEST_1_OPTION_SOMETHING_TO_DO_WITH_RACE", reqs = [{type = 'local_counter', name = 'df_balance', operant = 'lt', value = 0, check = true}], dialogue_argument = 2, type = 'next_dialogue'},
		],
	},

	lira_quest_1_fight_aftermath_2 = {
		image = null, character = '$lira',
		tags = ['dialogue_scene'],
		reqs = [],
		text = [
			{text = "LIRA_QUEST_1_DEPENDENCY_FIGHT_PRAISE", reqs = [], previous_dialogue_option = 1},
			{text = "LIRA_QUEST_1_FREEDOM_FIGHT_REFLECTION", reqs = [], previous_dialogue_option = 2},
			{text = "LIRA_QUEST_1_FIGHT_AFTERMATH_2", reqs = []},
		],
		options = [
			{code = 'lira_quest_1_belongings_root', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		],
	},

	lira_quest_1_belongings_root = {
		image = null, character = '$lira',
		tags = ['dialogue_scene'],
		reqs = [],
		text = [
			{text = "LIRA_QUEST_1_BELONGINGS_ROOT", reqs = [], previous_dialogue_option = 1},
			{text = "LIRA_QUEST_1_DIARY_PART_2", reqs = [], previous_dialogue_option = 2},
			{text = "LIRA_QUEST_1_HIDDEN_BELONGINGS_2", reqs = [], previous_dialogue_option = 3},
			{text = "LIRA_QUEST_1_FEEL_BETTER_2", reqs = [], previous_dialogue_option = 4},
		],
		options = [
			{code = 'lira_quest_1_diary_part_1', text = "LIRA_QUEST_1_OPTION_WHAT_DID_YOU_WRITE", reqs = [], dialogue_argument = 1},
			{code = 'lira_quest_1_belongings_part_1', text = "LIRA_QUEST_1_OPTION_WHY_DID_YOU_HIDE_THESE", reqs = [], dialogue_argument = 1},
			{code = 'lira_quest_1_feel_better_part_1', text = "LIRA_QUEST_1_OPTION_DO_YOU_FEEL_BETTER", reqs = [], dialogue_argument = 1},
			{code = 'lira_quest_1_head_back', text = "LIRA_QUEST_1_OPTION_TIME_TO_HEAD_BACK", reqs = [], dialogue_argument = 1, type = 'next_dialogue'},
		],
	},

	lira_quest_1_diary_part_1 = {
		image = null, character = '$lira',
		tags = ['dialogue_scene'],
		reqs = [],
		text = "LIRA_QUEST_1_DIARY_PART_1", 
		options = [
			{code = 'lira_quest_1_belongings_root', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 2, type = 'next_dialogue'},
		],
	},

	lira_quest_1_belongings_part_1 = {
		image = null, character = '$lira',
		tags = ['dialogue_scene'],
		reqs = [],
		text = "LIRA_QUEST_1_HIDDEN_BELONGINGS_1", 
		options = [
			{code = 'lira_quest_1_belongings_root', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 3, type = 'next_dialogue'},
		],
	},

	lira_quest_1_feel_better_part_1 = {
		image = null, character = '$lira',
		tags = ['dialogue_scene'],
		reqs = [],
		text = "LIRA_QUEST_1_FEEL_BETTER_1", 
		options = [
			{code = 'lira_quest_1_belongings_root', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 4, type = 'next_dialogue'},
		],
	},

	lira_quest_1_head_back = {
		image = null, character = '$lira',
		tags = ['dialogue_scene', 'master_translate'],
		reqs = [],
		text = "LIRA_QUEST_1_HEAD_BACK", 
		common_effects = [
			{code = 'complete_quest', value = 'lira_quest_1'},
			{code = 'remove_quest_location', value = 'quest_lira_grove_location'},
			{code = "plan_loc_event", loc = "aliron", event = "lira_quest2_day_usual_step_outside_mansion"},
			{code = "add_timed_event", value = "canVisitFair", args = [{type = "action_to_date", date = [1, 1], hour = 1, action = "decision"}]},
#					{code = 'progress_quest', value = 'lira_quest_2', stage = 'start'}, #need adding a timed planned event instead
			{code = 'update_location'}
		],
		options = [
			{code = 'lira_bonus1_1', text = "DIALOGUECONTINUE", reqs = [], dialogue_argument = 1,},
			{code = 'close', text = "DIALOGUECLOSE", reqs = [], dialogue_argument = 1,},
		],
	},
}
