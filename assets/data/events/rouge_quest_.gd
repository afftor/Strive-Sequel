extends Reference
var data = {
	rouge_workers_furniture_start = {
		reqs = [],
		image = null,
		music = 'rouge_theme',
		character = "$rouge",
		character2 = "sigmund",
		tags = ["dialogue_scene", "master_translate"],
		text = "ROUGE_WORKERS_FURNITURE_START",
		options = [
			{
				code = "rouge_workers_furniture_terms",
				text = "DIALOGUECONTINUE",
				reqs = [],
				type = "next_dialogue",
				dialogue_argument = 1,
				bonus_effects = [{code = "screen_black_transition", value = 1}]
			}
		]
	},

	rouge_workers_furniture_terms = {
		reqs = [],
		image = null,
		character = "$rouge",
		character2 = "sigmund",
		tags = ["dialogue_scene", "master_translate"],
		text = [
			{text = "ROUGE_WORKERS_FURNITURE_TERMS", reqs = [], previous_dialogue_option = 1},
			{text = "ROUGE_WORKERS_FURNITURE_REENTER", reqs = [], previous_dialogue_option = 0},
			{text = "ROUGE_WORKERS_FURNITURE_MATERIALS_OFFER", reqs = [], previous_dialogue_option = 2},
			{text = "ROUGE_WORKERS_FURNITURE_RECONSIDER", reqs = [], previous_dialogue_option = 3},
		],
		options = [
			{
				code = "rouge_workers_furniture_paid",
				text = "ROUGE_WORKERS_OPTION_PAY_GOLD",
				reqs = [{type = "has_money", value = 10000}],
				type = "next_dialogue",
				not_hide = true,
				dialogue_argument = 1,
				bonus_effects = [
					{code = "money_change", operant = "-", value = 10000},
#					{code = "progress_quest", value = "rouge_quest", stage = "letter"},
				]
			},
			{code = "rouge_workers_furniture_cannot_afford", text = "ROUGE_WORKERS_OPTION_CANNOT_AFFORD", reqs = [], type = "next_dialogue", remove_after_first_use = true},
			{
				code = "rouge_workers_furniture_terms",
				text = "ROUGE_WORKERS_OPTION_DISCUSS",
				reqs = [],
				type = "next_dialogue",
				dialogue_argument = 2,
				bonus_effects = [{code = "decision", value = "rouge_furniture_bargained"}]
			},
			{
				code = "rouge_workers_furniture_paid",
				text = "ROUGE_WORKERS_OPTION_MATERIALS",
				reqs = [
					{type = "decision", value = "rouge_furniture_bargained", check = true},
					{type = "has_material", material = "leatherthick", operant = "gte", value = 150},
					{type = "has_material", material = "woodiron", operant = "gte", value = 100},
				],
				type = "next_dialogue",
				dialogue_argument = 2,
				bonus_effects = [
					{code = "material_change", operant = "-", material = "leatherthick", value = 150},
					{code = "material_change", operant = "-", material = "woodiron", value = 100},
				]
			},
			{
				code = "close",
				text = "ROUGE_WORKERS_OPTION_NEED_TIME",
				reqs = [],
				type = "next_dialogue",
				bonus_effects = [
					{code = "progress_quest", value = "rouge_quest", stage = "furniture_get"},
				]
			}
		]
	},

	rouge_workers_furniture_paid = {
		reqs = [],
		image = null,
		character = "$rouge",
		character2 = "sigmund",
		tags = ["dialogue_scene",'master_translate'],
		text = [
			{text = "ROUGE_WORKERS_FURNITURE_PAID_GOLD", reqs = [], previous_dialogue_option = 1},
			{text = "ROUGE_WORKERS_FURNITURE_PAID_MATERIALS", reqs = [], previous_dialogue_option = 2},
		],
		common_effects = [{code = "unique_character_changes", value = "rouge", args = [
			{code = "add_trait", trait = "training_s_combat", reqs = [{code = "stat", stat = "slave_class", operant = "eq", value = "servant"}]},
			{code = "add_trait", trait = "training_s_relation", reqs = [{code = "stat", stat = "slave_class", operant = "eq", value = "servant"}]},
			{code = "add_trait", trait = "training_s_sexservice", reqs = [{code = "stat", stat = "slave_class", operant = "eq", value = "servant"}]},
			{code = "add_trait", trait = "training_relation", reqs = [{code = "stat", stat = "slave_class", operant = "eq", value = "slave"}]},
			{code = "add_trait", trait = "training_sexservice", reqs = [{code = "stat", stat = "slave_class", operant = "eq", value = "slave"}]},
		]}],
		options = [
			{
				code = "close",
				text = "DIALOGUECLOSE",
				reqs = [],
				type = "next_dialogue",
				bonus_effects = [
					{code = "progress_quest", value = "rouge_quest", stage = "letter"},
					{code = "add_timed_event", value = "rouge_letter_request", args = [{type = "add_to_date", date = [2,2], hour = 3}]},
					{code = "plan_mansion_event", value = "rouge_furniture_reward"},
					{code = "update_city"}
				]
			}
		]
	},

	rouge_workers_furniture_cannot_afford = {
		reqs = [],
		image = null,
		character = "$rouge",
		tags = ["dialogue_scene"],
		text = "ROUGE_WORKERS_FURNITURE_CANNOT_AFFORD",
		options = [
			{code = "rouge_workers_furniture_terms", text = "ROUGE_WORKERS_OPTION_RECONSIDER", reqs = [], type = "next_dialogue", dialogue_argument = 3},
			{
				code = "rouge_workers_furniture_charm_success",
				text = "ROUGE_WORKERS_OPTION_NO_INDULGE",
				reqs = [
					{
						type = "master_check",
						value = [{code = "stat", stat = "charm_factor", operant = "gte", value = 5}]
					}
				],
				type = "next_dialogue"},
			{
				code = "rouge_workers_furniture_charm_fail",
				text = "ROUGE_WORKERS_OPTION_NO_INDULGE",
				reqs = [
					{
						type = "master_check",
						value = [{code = "stat", stat = "charm_factor", operant = "lt", value = 5}]
					}
				],
				type = "next_dialogue"
			}
		]
	},

	rouge_furniture_reward = {
		image = null,
		reqs = [{type = "unique_character_at_mansion", name = "rouge", check = true}],
		character = "$rouge",
		tags = ["dialogue_scene", "master_translate"],
		text = "ROUGE_FURNITURE_REWARD",
		options = [
			{code = "rouge_sex_1", text = "ROUGE_FURNITURE_REWARD_OPTION_ACCEPT", type = "next_dialogue", reqs = [], dialogue_argument = 1},
			{code = "rouge_furniture_reward_refuse", text = "ROUGE_FURNITURE_REWARD_OPTION_REFUSE", type = "next_dialogue", reqs = [], dialogue_argument = 1}
		]
	},

	rouge_sex_1 = {
		image = null,
		reqs = [],
		music = 'intimate_dark',
		tags = ["dialogue_scene"],
		custom_background = "rouge_sex_1",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		unlocked_gallery_seq = "rouge_sex",
		text = "ROUGE_SEX_1",
		options = [{code = "rouge_sex_2", text = "DIALOGUECONTINUE", type = "next_dialogue", reqs = [], dialogue_argument = 1}]
	},

	rouge_sex_2 = {
		image = null,
		reqs = [],
		tags = ["dialogue_scene"],
		custom_background = "rouge_sex_2",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		text = "ROUGE_SEX_2",
		options = [{code = "rouge_sex_3", text = "DIALOGUECONTINUE", type = "next_dialogue", reqs = [], dialogue_argument = 1}]
	},

	rouge_sex_3 = {
		image = null,
		reqs = [],
		tags = ["dialogue_scene"],
		custom_background = "rouge_sex_3",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		text = "ROUGE_SEX_3",
		options = [{code = "rouge_sex_4", text = "DIALOGUECONTINUE", type = "next_dialogue", reqs = [], dialogue_argument = 1}]
	},

	rouge_sex_4 = {
		image = null,
		reqs = [],
		tags = ["dialogue_scene"],
		custom_background = "rouge_sex_4",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		text = "ROUGE_SEX_4",
		options = [{code = "rouge_sex_5", text = "DIALOGUECONTINUE", type = "next_dialogue", reqs = [], dialogue_argument = 1}]
	},

	rouge_sex_5 = {
		image = null,
		reqs = [],
		tags = ["dialogue_scene"],
		custom_background = "rouge_sex_5",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		text = "ROUGE_SEX_5",
		options = [{code = "rouge_sex_6", text = "DIALOGUECONTINUE", type = "next_dialogue", reqs = [], dialogue_argument = 1}]
	},

	rouge_sex_6 = {
		image = null,
		reqs = [],
		tags = ["dialogue_scene"],
		custom_background = "rouge_sex_6",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		text = "ROUGE_SEX_6",
		options = [{code = "rouge_sex_7", text = "DIALOGUECONTINUE", type = "next_dialogue", reqs = [], dialogue_argument = 1}]
	},

	rouge_sex_7 = {
		image = null,
		reqs = [],
		tags = ["dialogue_scene"],
		custom_background = "rouge_sex_7",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		text = "ROUGE_SEX_7",
		options = [{code = "rouge_sex_8", text = "DIALOGUECONTINUE", type = "next_dialogue", reqs = [], dialogue_argument = 1}]
	},

	rouge_sex_8 = {
		image = null,
		reqs = [],
		tags = ["dialogue_scene", "master_translate"],
		custom_background = "rouge_sex_8",
		scene_type = "ero_scene",
		save_scene_to_gallery = true,
		text = "ROUGE_SEX_8",
		options = [{code = "close", text = "DIALOGUECLOSE", reqs = [], type = "next_dialogue"}]
	},
}
