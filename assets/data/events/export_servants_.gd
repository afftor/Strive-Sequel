extends Reference
var data = {
	servants_questions = {
		image = null,
		character = "$amelia",
		tags = [
			"dialogue_scene"
		],
		text = [
			{
				text = "SERVANTSQUESTIONS_1",
				reqs = [

				],
				previous_dialogue_option = 1
			},
			{
				text = "SERVANTSQUESTIONS_2",
				reqs = [

				],
				previous_dialogue_option = 2
			},
			{
				text = "SERVANTSQUESTIONS_3",
				reqs = [

				],
				previous_dialogue_option = 3
			},
			{
				text = "SERVANTSQUESTIONS_4",
				reqs = [

				],
				previous_dialogue_option = 4
			}
		],
		options = [
			{
				code = "servants_questions",
				text = "SERVANTSQUESTIONREPLY1",
				reqs = [

				],
				dialogue_argument = 2,
				remove_after_first_use = true
			},
			{
				code = "servants_questions",
				text = "SERVANTSQUESTIONREPLY2",
				reqs = [

				],
				dialogue_argument = 3,
				remove_after_first_use = true
			},
			{
				code = "servants_questions",
				text = "SERVANTSQUESTIONREPLY3",
				reqs = [

				],
				dialogue_argument = 4,
				remove_after_first_use = true
			},
			{
				code = "servants_introduction",
				text = "SERVANTSASKQUESTIONSRETURN",
				reqs = [

				],
				dialogue_argument = 4
			}
		]
	},
}
