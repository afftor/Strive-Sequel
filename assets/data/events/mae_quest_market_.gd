extends Reference
var data = {
	mae_initiate_start = {
		image = null,
		tags = ["dialogue_scene"],
		music = 'mae_theme',
		reqs = [],
		character = "$mae",
		text = "MAE_QUEST_INITIATE_START",
		options = [
			{
				code = "mae_initiate_start_followup",
				text = "MAE_QUEST_INITIATE_OPTION_1",
				reqs = [],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "mae_initiate_start_followup",
				text = "MAE_QUEST_INITIATE_OPTION_2",
				reqs = [],
				dialogue_argument = 2,
				type = "next_dialogue"
			}
		]
	},

	mae_initiate_start_followup = {
		image = null,
		tags = ["dialogue_scene"],
		reqs = [],
		character = "$mae",
		text = [
			{text = "MAE_QUEST_INITIATE_REPLY_1", reqs = [], previous_dialogue_option = 1},
			{text = "MAE_QUEST_INITIATE_REPLY_2", reqs = [], previous_dialogue_option = 2},
			{text = "MAE_QUEST_INITIATE_FAVOR", reqs = [], previous_dialogue_option = [1, 2]},
			{text = "MAE_QUEST_INITIATE_FAVOR_RETURN", reqs = [], previous_dialogue_option = 3}
		],
		options = [
			{
				code = "mae_initiate_start_followup",
				text = "MAE_QUEST_INITIATE_FAVOR_OPTION_1",
				reqs = [],
				dialogue_argument = 3,
				remove_after_first_use = true
			},
			{
				code = "mae_initiate_request",
				text = "MAE_QUEST_INITIATE_FAVOR_OPTION_2",
				reqs = [],
				dialogue_argument = 1,
				type = "next_dialogue"
			}
		]
	},

	mae_initiate_request = {
		image = null,
		tags = ["dialogue_scene"],
		reqs = [],
		character = "$mae",
		text = "MAE_QUEST_INITIATE_REQUEST",
		options = [
			{
				code = "mae_initiate_close",
				text = "MAE_QUEST_INITIATE_REQUEST_OPTION_1",
				reqs = [],
				dialogue_argument = 1,
				type = "next_dialogue"
			},
			{
				code = "mae_initiate_close",
				text = "MAE_QUEST_INITIATE_REQUEST_OPTION_2",
				reqs = [],
				dialogue_argument = 2,
				type = "next_dialogue"
			}
		]
	},

	mae_initiate_close = {
		image = null,
		tags = ["dialogue_scene"],
		reqs = [],
		character = "$mae",
		text = "MAE_QUEST_INITIATE_CLOSE",
		options = [
			{
				code = "close",
				text = "DIALOGUECLOSE",
				reqs = [],
				dialogue_argument = 1,
				type = "next_dialogue",
				bonus_effects = [{code = "progress_quest", value = "mae_city_quest", stage = "stage0"}]
			}
		]
	},
}
