extends Reference
#Act 5, page 05 of helper stuff/Act 5: the siege of Eldewyn, three fights in a row.
#Allies change the fights instead of fighting beside the party: there is no ally-unit system.
var data = {
	act5_siege_gate_0 = {
		reqs = [],
		image = null,
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SIEGE_GATE_0",
		options = [
			#starting the siege ends the recruiting; an unfinished forest request is closed with it
			{code = "act5_siege_gate_hel", text = "ACT5_SIEGE_OPT_START", reqs = [{type = "decision", value = "LiraPriestess", check = false}, {type = "has_active_quest", name = "act5_forest_quest", check = false}], type = "next_dialogue", bonus_effects = [{code = "progress_quest", value = "act5_main_quest", stage = "defend"}]},
			{code = "act5_siege_gate_hel", text = "ACT5_SIEGE_OPT_START", reqs = [{type = "decision", value = "LiraPriestess", check = false}, {type = "has_active_quest", name = "act5_forest_quest", check = true}], type = "next_dialogue", bonus_effects = [{code = "progress_quest", value = "act5_main_quest", stage = "defend"}, {code = "complete_quest", value = "act5_forest_quest"}, {code = "remove_quest_location", value = "quest_act5_blighted_grove"}]},
			{code = "act5_siege_gate_lira", text = "ACT5_SIEGE_OPT_START", reqs = [{type = "decision", value = "LiraPriestess", check = true}, {type = "has_active_quest", name = "act5_forest_quest", check = false}], type = "next_dialogue", bonus_effects = [{code = "progress_quest", value = "act5_main_quest", stage = "defend"}]},
			{code = "act5_siege_gate_lira", text = "ACT5_SIEGE_OPT_START", reqs = [{type = "decision", value = "LiraPriestess", check = true}, {type = "has_active_quest", name = "act5_forest_quest", check = true}], type = "next_dialogue", bonus_effects = [{code = "progress_quest", value = "act5_main_quest", stage = "defend"}, {code = "complete_quest", value = "act5_forest_quest"}, {code = "remove_quest_location", value = "quest_act5_blighted_grove"}]},
			{code = "close", text = "ACT5_SIEGE_OPT_LATER", reqs = [], type = "next_dialogue"}
		]
	},
	act5_siege_gate_hel = {
		reqs = [],
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = [
			{text = "ACT5_SIEGE_GATE_HELEVIEL", reqs = []},
			{text = "ACT5_SIEGE_GATE_DUSK", reqs = []}
		],
		options = [
			{code = "quest_fight", args = "act5_siege_gate", text = "DIALOGUEFIGHTOPTION", reqs = [], type = "next_dialogue"}
		]
	},
	act5_siege_gate_lira = {
		reqs = [],
		character = "erlen",
		tags = ["dialogue_scene", "master_translate"],
		text = [
			{text = "ACT5_SIEGE_GATE_LIRA", reqs = []},
			{text = "ACT5_SIEGE_GATE_DUSK", reqs = []}
		],
		options = [
			{code = "quest_fight", args = "act5_siege_gate", text = "DIALOGUEFIGHTOPTION", reqs = [], type = "next_dialogue"}
		]
	},
	act5_siege_wall = {
		reqs = [],
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SIEGE_WALL",
		options = [
			{code = "act5_siege_wall_thalendir", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act5ThalendirJoined", check = true}], type = "next_dialogue"},
			{code = "act5_siege_wall_alone", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "Act5ThalendirJoined", check = false}], type = "next_dialogue"}
		]
	},
	act5_siege_wall_thalendir = {
		reqs = [],
		character = "vaeloria",
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SIEGE_WALL_THALENDIR",
		options = [
			{code = "quest_fight", args = "act5_siege_wall_thalendir", text = "DIALOGUEFIGHTOPTION", reqs = [], type = "next_dialogue"}
		]
	},
	act5_siege_wall_alone = {
		reqs = [],
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SIEGE_WALL_ALONE",
		options = [
			{code = "quest_fight", args = "act5_siege_wall", text = "DIALOGUEFIGHTOPTION", reqs = [], type = "next_dialogue"}
		]
	},
	act5_siege_commander = {
		reqs = [],
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = "ACT5_SIEGE_COMMANDER",
		options = [
			{code = "act5_siege_arrivals", text = "DIALOGUECONTINUE", reqs = [], type = "next_dialogue"}
		]
	},
	act5_siege_arrivals = {
		reqs = [],
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		text = [
			{text = "ACT5_SIEGE_HUNTERS", reqs = [{type = "decision", value = "Act5BeastkinJoined", check = true}]},
			{text = "ACT5_SIEGE_HUNTERS_MAE", reqs = [{type = "decision", value = "Act5BeastkinJoined", check = true}, {type = "unique_character_at_location", name = "mae", location = "elf_capital", check = true}]},
			{text = "ACT5_SIEGE_STAG", reqs = [{type = "decision", value = "Act5StagFreed", check = true}, {type = "decision", value = "Act5BeastkinJoined", check = true}]},
			{text = "ACT5_SIEGE_STAG_FIRST", reqs = [{type = "decision", value = "Act5StagFreed", check = true}, {type = "decision", value = "Act5BeastkinJoined", check = false}]},
			{text = "ACT5_SIEGE_NO_HELP", reqs = [{type = "decision", value = "Act5StagFreed", check = false}, {type = "decision", value = "Act5BeastkinJoined", check = false}]}
		],
		options = [
			#the hunters take away his rear guard, the Stag drains his rift power
			{code = "quest_fight", args = "act5_siege_commander", text = "DIALOGUEFIGHTOPTION", reqs = [{type = "decision", value = "Act5BeastkinJoined", check = false}, {type = "decision", value = "Act5StagFreed", check = false}], type = "next_dialogue"},
			{code = "quest_fight", args = "act5_siege_commander_hunters", text = "DIALOGUEFIGHTOPTION", reqs = [{type = "decision", value = "Act5BeastkinJoined", check = true}, {type = "decision", value = "Act5StagFreed", check = false}], type = "next_dialogue"},
			{code = "quest_fight", args = "act5_siege_commander_stag", text = "DIALOGUEFIGHTOPTION", reqs = [{type = "decision", value = "Act5BeastkinJoined", check = false}, {type = "decision", value = "Act5StagFreed", check = true}], type = "next_dialogue"},
			{code = "quest_fight", args = "act5_siege_commander_both", text = "DIALOGUEFIGHTOPTION", reqs = [{type = "decision", value = "Act5BeastkinJoined", check = true}, {type = "decision", value = "Act5StagFreed", check = true}], type = "next_dialogue"}
		]
	},
	act5_siege_break = {
		reqs = [],
		character = null,
		tags = ["dialogue_scene", "master_translate"],
		common_effects = [
			{code = "decision", value = "Act5EldewynDefended"}
		],
		text = [
			{text = "ACT5_SIEGE_BREAK", reqs = []},
			{text = "ACT5_SIEGE_BREAK_THALENDIR", reqs = [{type = "decision", value = "Act5ThalendirJoined", check = true}]},
			{text = "ACT5_SIEGE_BREAK_HUNTERS", reqs = [{type = "decision", value = "Act5BeastkinJoined", check = true}]},
			{text = "ACT5_SIEGE_BREAK_STAG", reqs = [{type = "decision", value = "Act5StagFreed", check = true}]}
		],
		options = [
			{code = "act5_heleviel_after_1", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "LiraPriestess", check = false}], type = "next_dialogue"},
			{code = "act5_lira_after_1", text = "DIALOGUECONTINUE", reqs = [{type = "decision", value = "LiraPriestess", check = true}], type = "next_dialogue"}
		]
	},
}
