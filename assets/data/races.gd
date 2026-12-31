extends Node

#warning-ignore-all:unused_class_variable


func fill_racegroups():
	for i in racelist:
		for tag in racelist[i].race_tags:
			if race_groups.has(tag):
				race_groups[tag].append(racelist[i].code)
			else:
				race_groups[tag] = [racelist[i].code]

var race_groups = {}



var racelist = {
	Human = {
		code = "Human",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/human.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [2,4],
			magic_factor = [1,3],
			tame_factor = [2,3],
			authority_factor = [2,4],
			sexuals_factor = [1,5],
			charm_factor = [1,4],
			wits_factor = [1,4],
		},
		race_bonus = {hpmax_mul2 = 1.15, mod_collect = 0.1, price = 100, mastery_point_universal = 1, manhunt = 1},
		social_skills = ['class_copy'],
		traits = ['refund_class_copy'],
		personality = {kind = 1, bold = 1, shy = 1, serious = 1},
		diet_love = {vege = 1, meat = 1, fish = 1, grain = 1}, #weight for 1 random prefered food type
		diet_hate = {vege = 10, meat = 10, fish = 10, grain = 10},#%chance for each food type to be refused
		tags = [],
		race_tags = ['common'],
		bodyparts = {
			height = [['petite',1],['short',3],['average',10],['tall',2],['towering',1]],
			head_size = [['tiny',1],['small',3],['average',12],['big',3],['huge',1]],
			ears = ['normal'],
			skin = [['pale',3],['fair',10],['olive',3],['tan',2],['brown',1]],
			body_shape = ['humanoid'],
			hair_color = ['blond','red','auburn','brown','black'],
			eye_color = ['blue','green','grey','brown','black'],
			#hair_length is rolled per sex in descriptions.gd, with weights and a
			#shorter cut for men.  Rolling it here as well overwrote that - and did
			#it after the style had already been expanded from the first roll, so
			#the layers a character wore were cut for a length they no longer had.
			eye_shape = ['normal'],
			penis_type = ['human'],
			penis_size = ['small','average','big'],
			balls_size = ['small','average','big'],
			chin = ['default', 'curve', 'small', 'skinny', 'short', 'male', 'muscle'],
			eye_tex = ['eyes1', 'eyes2', 'eyes3', 'eyes5', 'eyes5m'],
			eyeshape = ['face6','face7','face8','face_m1','face_m2','face_m3','face_m4','face_m5',],
			nose = ['default', 'small', 'straight', 'feature', 'point'],
			eyebrows = ['style1', 'style2', 'style3', 'style4', 'style5', 'style6', 'style7', 'style8'],
			#Two mouths are deliberately absent.  `style12` names `lips_s3`, which was
			#never drawn for either rig, so picking it left a face with no mouth on it;
			#`style11` is the round open one, which is a face a player may choose on the
			#doll rather than one to be born with.
			lips = ['style1', 'style2', 'style3', 'style4', 'style5', 'style6', 'style7', 'style8', 'style9', 'style10'],
			tits_size = ['flat', 'small', 'average', 'big', 'huge', 'masculine'], #add variants
			ass_size = ['flat', 'small', 'average', 'big', 'huge', 'masculine'],
			hair_base_color_1 = ['yellow_1','red_1', 'red_2', 'red_3','brown_1','brown_2', 'brown_3', 'dark_1', 'dark_2', 'dark_3'],
			body_color_wings = [], 
			body_color_tail = [], 
			body_color_horns = [], 
			body_color_animal = [], 
			hair_base_length = ['bald', 'short', 'default', 'middle', 'long'], 
			hair_fringe_length = ['bald', 'short', 'default', 'middle', 'long'], 
			hair_back_length = ['short', 'default', 'middle', 'long'], 
			hair_assist_length = ['short', 'default', 'middle', 'long'],
			body_color_skin = ['human1', 'human2', 'human3', 'human4', 'human5'],
			penis_virgin = [true, false],
			vaginal_virgin = [true, false],
			anal_virgin = [true, false],
			mouth_virgin = [true, false],
			beard = [['no',20],['style1',1], ['style2',1], ['style3',1], ['style4',1], ['style5',1], ['style6',1], ['style7',1], ['style8',1], ['style9',1], ['style10',1], ['style11',1], ['style12',1]],
			},
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',3],['kink',1]],
			physical = [['resist', 5],['neutral', 5],['weak',5],['kink',0.2]],
			sexual = [['resist', 7],['neutral', 5],['weak',2],['kink',2]],
			social = [['resist', 7],['neutral', 8],['weak',3],['kink',1]],
			positive = [['resist', 5],['neutral', 10],['weak',3],['kink',0.1]],
			magic = [['neutral', 3],['weak',8],['kink',1]],
		},

		global_weight = 100,
	},
	Elf = {
		code = "Elf",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/elf1.png",
		basestats = {
			food_consumption = [2,3],
			physics_factor = [1,3],
			magic_factor = [2,4],
			tame_factor = [2,3],
			authority_factor = [2,4],
			sexuals_factor = [1,2],
			charm_factor = [2,3],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 0.9, mpmax = 5, mastery_earth = 1, price = 150},
		personality = {kind = 0.3, bold = 0.2, shy = 0.5, serious = 1},
		diet_love = {vege = 1, meat = 0.2, fish = 0.3, grain = 1},
		diet_hate = {vege = 0, meat = 75, fish = 25, grain = 10},
		tags = [],
		race_tags = ['common','elf'],
		bodyparts = {
			skin = ['pale','fair'],
			ears = ['elven', 'elven2', 'elven3', 'elven4', 'elven5'],
			hair_color = ['blond','green','brown','white'],
			body_color_skin = ['human1', 'human2'],
			hair_base_color_1 = ['yellow_1','green_2', 'green_3', 'brown_1','brown_2', 'brown_3', 'white_1', 'white_2'],
			beard = ['no'],
			},
		global_weight = 40,
		training_disposition = {
			humiliation = [['resist', 5],['neutral', 10],['weak',5],['kink',0.1]],
			physical = [['resist', 5],['neutral', 5],['weak',3],['kink',0.2]],
			sexual = [['resist', 7],['neutral', 5],['weak',4],['kink',1]],
			social = [['resist', 1],['neutral', 1],['weak',5],['kink',4]],
			positive = [['resist', 10],['neutral', 10],['weak',1],['kink',0.5]],
			magic = [['resist', 2],['neutral', 5],['weak',5],['kink',5]],
		},
	},
	TribalElf = {
		code = "TribalElf",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/elf2.png",
		basestats = {
			food_consumption = [2,3],
			physics_factor = [2,3],
			magic_factor = [1,3],
			tame_factor = [2,3],
			authority_factor = [2,4],
			sexuals_factor = [2,3],
			charm_factor = [1,3],
			wits_factor = [2,3],
		},
		race_bonus = {hitrate = 5, mastery_marksmanship = 1, price = 130},
		personality = {kind = 0.5, bold = 1, shy = 0.3, serious = 0.5},
		diet_love = {vege = 1, meat = 0.2, fish = 0.5, grain = 1},
		diet_hate = {vege = 5, meat = 45, fish = 15, grain = 5},
		tags = [],
		race_tags = ['elf','uncommon'],
		bodyparts = {
			ears = ['elven', 'elven2', 'elven3', 'elven4', 'elven5'],
			skin = ['dark','brown','olive'],
			hair_color = ['blond','red','auburn','brown','black','white'],
			body_color_skin = ['human3', 'human4', 'human5'],
			hair_base_color_1 = ['yellow_1','red_1', 'red_2', 'red_3','brown_1','brown_2', 'brown_3', 'dark_1', 'dark_2', 'dark_3', 'white_1', 'white_2', 'white_3'],
			beard = ['no'],
			},
		global_weight = 30,
		training_disposition = {
			humiliation = [['resist', 5],['neutral', 10],['weak',5],['kink',0.1]],
			physical = [['resist', 5],['neutral', 5],['weak',3],['kink',0.2]],
			sexual = [['resist', 7],['neutral', 5],['weak',4],['kink',1]],
			social = [['resist', 1],['neutral', 1],['weak',5],['kink',4]],
			positive = [['resist', 10],['neutral', 10],['weak',1],['kink',0.5]],
			magic = [['resist', 2],['neutral', 5],['weak',5],['kink',5]],
		},
	},
	DarkElf = {
		code = "DarkElf",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/elf3.png",
		basestats = {
			food_consumption = [3,4],
			physics_factor = [2,4],
			magic_factor = [3,4],
			tame_factor = [1,2],
			authority_factor = [3,5],
			sexuals_factor = [2,4],
			charm_factor = [1,3],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 1.1, matk = 4, mastery_dark = 1, price = 165},
		personality = {kind = 0.2, bold = 1, shy = 0.3, serious = 0.6},
		diet_love = {vege = 1, meat = 0.5, fish = 0.5, grain = 1},
		diet_hate = {vege = 10, meat = 20, fish = 20, grain = 10},
		tags = [],
		race_tags = ['elf','rare'],
		bodyparts = {
			ears = ['elven', 'elven2', 'elven3', 'elven4', 'elven5'],
			skin = ['grey','purple','teal'],
			hair_color = ['purple','green','white'],
			eye_color = ['red','yellow'],
			body_color_skin = ['darkelf1','darkelf2','darkelf3','darkelf4'],
			hair_base_color_1 = ['purple_1','purple_3', 'green_2', 'green_3','white_1','white_2', 'white_3'],
			beard = ['no'],
			},
		global_weight = 10,
		training_disposition = {
			humiliation = [['resist', 5],['neutral', 10],['weak',5],['kink',0.1]],
			physical = [['resist', 1],['neutral', 3],['weak',10],['kink',3]],
			sexual = [['resist', 7],['neutral', 5],['weak',4],['kink',2]],
			social = [['resist', 10],['neutral', 10],['weak',1],['kink',1]],
			positive = [['resist', 10],['neutral', 10],['weak',1],['kink',0.1]],
			magic = [['resist', 4],['neutral', 5],['weak',5],['kink',2]],
		},
	},
	Orc = {
		code = "Orc",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/orc.png",
		basestats = {
			food_consumption = [3,5],
			physics_factor = [3,4],
			magic_factor = [1,1],
			tame_factor = [1,3],
			authority_factor = [3,5],
			sexuals_factor = [2,4],
			charm_factor = [1,2],
			wits_factor = [1,3],
		},
		race_bonus = {hpmax_mul2 = 1.4, mastery_warfare = 1, price = 110},
		personality = {kind = 0.2, bold = 1, shy = 0.2, serious = 0.5},
		diet_love = {vege = 0.1, meat = 2, fish = 0.5, grain = 0.4},
		diet_hate = {vege = 45, meat = 0, fish = 15, grain = 25},
		tags = [],
		race_tags = ['common'],
		bodyparts = {
			ears = ['orcish'],
			skin = [['orc1',2],['orc2',5],['orc3',3],['orc4',1]],
			height = ['average','tall','towering'],
			lips = ['orcish', 'orcish_1', 'orcish_2', 'orcish_3'],
			body_color_skin = [['orc1',2],['orc2',5],['orc3',3],['orc4',1]],
			hair_base_color_1 = ['red_1', 'red_2', 'red_3', 'brown_1', 'brown_2', 'brown_3', 'dark_1', 'dark_2', 'dark_3'],
			},
		global_weight = 45,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',3],['kink',1]],
			physical = [['resist', 5],['neutral', 5],['weak',5],['kink',0.2]],
			sexual = [['resist', 7],['neutral', 5],['weak',2],['kink',2]],
			social = [['resist', 7],['neutral', 8],['weak',3],['kink',1]],
			positive = [['resist', 5],['neutral', 10],['weak',3],['kink',0.1]],
			magic = [['neutral', 3],['weak',8],['kink',1]],
		},
	},
	Goblin = {
		code = "Goblin",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/goblin.png",
		basestats = {
			food_consumption = [1,3],
			physics_factor = [2,3],
			magic_factor = [1,2],
			tame_factor = [1,3],
			authority_factor = [1,4],
			sexuals_factor = [3,4],
			charm_factor = [1,3],
			wits_factor = [1,3],
		},
		race_bonus = {hpmax_mul2 = 0.8, evasion = 20, damage_mod_melee = -0.1, mod_collect = -0.1, price = 85},
		personality = {kind = 0.7, bold = 0.7, shy = 1, serious = 0.5},
		diet_love = {vege = 0.4, meat = 2, fish = 1, grain = 0.7},
		diet_hate = {vege = 55, meat = 1, fish = 10, grain = 25},
		tags = [],
		race_tags = ['midget','common'],
		bodyparts = {
			ears = ['orcish', 'goblin', 'goblin2'],
			skin = [['green',8],['grey',1],['brown',1]],
			height = ['tiny','petite'],
			body_shape = ['shortstack'],
			lips = ['orcish', 'orcish_1', 'orcish_2', 'orcish_3'],
			body_color_skin = ['orc1', 'orc2', 'orc3', 'orc4'],
			beard = ['no'],
			hair_base_color_1 = ['red_1', 'red_2', 'red_3', 'brown_1', 'brown_2', 'brown_3', 'dark_1', 'dark_2', 'dark_3'],
			},
		global_weight = 20,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',3],['kink',0.1]],
			physical = [['resist', 5],['neutral', 5],['weak',5],['kink',5]],
			sexual = [['resist', 7],['neutral', 5],['weak',2],['kink',10]],
			social = [['resist', 7],['neutral', 8],['weak',3],['kink',3]],
			positive = [['resist', 5],['neutral', 10]],
			magic = [['neutral', 3],['weak',8]],
		},
	},
	Kobold = {
		code = "Kobold",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/kobold.png",
		basestats = {
			food_consumption = [1,2],
			physics_factor = [1,3],
			magic_factor = [1,3],
			tame_factor = [1,4],
			authority_factor = [1,3],
			sexuals_factor = [2,4],
			charm_factor = [1,2],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 0.8, mod_collect = 0.1, mastery_stealth = 1, damage_mod_melee = -0.1, evasion = 15, price = 90},
		personality = {kind = 0.5, bold = 1, shy = 0.3, serious = 0.5},
		diet_love = {vege = 0.1, meat = 2, fish = 1, grain = 0.2},
		diet_hate = {vege = 55, meat = 0, fish = 1, grain = 25},
		tags = [],
		race_tags = ['midget','uncommon'],
		bodyparts = {
			hair_base_color_1 = ['yellow_1','orange_1','orange_2','orange_3','brown_1','brown_2','brown_3','dark_1','dark_2','dark_3'],
			skin = ['green','brown'],
			height = ['tiny','petite'],
			tail = ['kobold'],
			horns = ['short'],
			body_shape = ['shortstack'],
			nose = ['kobold', 'kobold_2'],
			chin = ['kobold', 'kobold_2'],
			body_color_skin = ['kobold1', 'kobold2', 'kobold3', 'kobold4'],
			skin_coverage = ['kobold', 'kobold_spots'],
			beard = ['no'],
			},
		global_weight = 20,
	},
	Gnome = {
		code = "Gnome",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/gnome.png",
		basestats = {
			food_consumption = [1,2],
			physics_factor = [1,1],
			magic_factor = [2,4],
			tame_factor = [3,5],
			authority_factor = [1,3],
			sexuals_factor = [2,4],
			charm_factor = [3,5],
			wits_factor = [2,5],
		},
		race_bonus = {hpmax_mul2 = 0.75, evasion = 20, mastery_point_magic = 1, damage_mod_melee = -0.1, mod_collect = -0.1, wits_bonus = 10, price = 125},
		personality = {kind = 1, bold = 0.5, shy = 1, serious = 0.2},
		diet_love = {vege = 1, meat = 1, fish = 1, grain = 1},
		diet_hate = {vege = 10, meat = 25, fish = 10, grain = 15},
		tags = [],
		race_tags = ['midget','uncommon'],
		bodyparts = {
			hair_base_color_1 = ['yellow_1','yellow_2','orange_1','orange_2','brown_1','brown_2','brown_3','dark_1','dark_2','dark_3','white_1'],
			height = ['tiny','petite'],
			body_shape = ['shortstack'],
			ears = ['goblin', 'goblin2'],
			beard = ['no'],
			},
		global_weight = 15,
	},
	Dwarf = {
		code = "Dwarf",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/dwarf.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [3,5],
			magic_factor = [1,1],
			tame_factor = [1,3],
			authority_factor = [2,4],
			sexuals_factor = [1,3],
			charm_factor = [1,3],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 1.25, mod_smith = 0.15, mastery_warfare = 1, price = 120},
		personality = {kind = 0.5, bold = 1, shy = 0.2, serious = 0.8},
		diet_love = {vege = 0.3, meat = 1, fish = 1, grain = 1},
		diet_hate = {vege = 35, meat = 10, fish = 15, grain = 15},
		tags = [],
		race_tags = ['midget','uncommon'],
		bodyparts = {
			hair_base_color_1 = ['red_1','red_2','red_3','orange_1','orange_2','orange_3','brown_1','brown_2','brown_3','dark_1','dark_2','dark_3','white_2'],
			height = ['short','petite'],
			body_shape = ['shortstack'],
			ears = ['normal'],
			beard = [['style1',1], ['style2',1], ['style3',1], ['style4',1], ['style5',1], ['style6',1], ['style7',1], ['style8',1], ['style9',1], ['style10',1], ['style11',1], ['style12',1]],
			},
		global_weight = 60,
	},
	Fairy = {
		code = "Fairy",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/faery.png",
		basestats = {
			food_consumption = [1,2],
			physics_factor = [1,1],
			magic_factor = [4,5],
			tame_factor = [2,4],
			authority_factor = [1,2],
			sexuals_factor = [3,5],
			charm_factor = [3,5],
			wits_factor = [1,3],
		},
		race_bonus = {hpmax_mul2 = 0.7, matk = 4, damage_mod_melee = -0.2, mastery_air = 1, evasion = 25, mod_collect = -0.2, price = 175},
		personality = {kind = 1, bold = 0.7, shy = 1, serious = 0.2},
		diet_love = {vege = 1, meat = 0.1, fish = 1, grain = 1.5},
		diet_hate = {vege = 10, meat = 80, fish = 30, grain = 10},
		tags = [],
		race_tags = ['midget','uncommon'],
		combat_skills = ['fairy_heal', 'flight'],
		bodyparts = {
			ears = ['elven'],
			hair_color = ['green','blond','purple','white','gradient'],
			eye_color = ['red', 'yellow', 'blue', 'green', 'purple'],
			height = ['tiny','petite'],
			wings = ['fairy'],
			body_color_wings = ['cyan1','cyan2','cyan3','pink1','pink2','pink3','purple1','purple2','purple3'],
			body_shape = ['shortstack'],
			hair_base_color_1 = ['green_1','green_3', 'yellow_1', 'yellow_2','purple_1','purple_3', 'white_2',],
			beard = ['no'],
			},
		global_weight = 10,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',5]],
			physical = [['resist', 5],['neutral', 5],['weak',5],['kink',0.2]],
			sexual = [['resist', 7],['neutral', 5],['weak',2],['kink',3]],
			social = [['resist', 7],['neutral', 8],['weak',3],['kink',0.1]],
			positive = [['resist', 1],['neutral', 1],['weak',5],['kink',5]],
			magic = [['resist', 10],['neutral', 3],['weak',10],['kink',5]],
		},
	},
	Dryad = {
		code = "Dryad",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/dryad.png",
		basestats = {
			food_consumption = [1,3],
			physics_factor = [2,4],
			magic_factor = [2,4],
			tame_factor = [1,3],
			authority_factor = [1,3],
			sexuals_factor = [1,3],
			charm_factor = [1,3],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 0.9, resist_earth = 10, mastery_earth = 1, mod_farm = 0.1, price = 160},
		personality = {kind = 0.3, bold = 0.3, shy = 1, serious = 1},
		diet_love = {vege = 2, meat = 0.1, fish = 1, grain = 1.5},
		diet_hate = {vege = 10, meat = 80, fish = 45, grain = 10},
		tags = [],
		race_tags = ['uncommon'],
		combat_skills = ['entangle'],
		bodyparts = {
			ears = ['elven'],
			skin = ['green','purple','brown'],
			skin_coverage = ['plant'],
			hair_color = ['green','purple'],
			body_color_skin = ['orc2','orc3','dryad1'],
			hair_base_color_1 = ['green_1','green_2', 'green_3', 'purple_1','purple_2','purple_3',],
			beard = ['no'],
			},
		global_weight = 12,
	},
	Demon = {
		code = "Demon",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/demon.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [2,5],
			magic_factor = [2,5],
			tame_factor = [1,2],
			authority_factor = [2,5],
			sexuals_factor = [4,5],
			charm_factor = [1,4],
			wits_factor = [2,5],
		},
		race_bonus = {hpmax_mul2 = 1.3, resist_dark = 15, mastery_dark = 1, price = 200},
		combat_skills = ['fly_evasion'],
		personality = {kind = 0.2, bold = 1, shy = 0.3, serious = 1},
		diet_love = {vege = 0.5, meat = 2, fish = 1, grain = 1},
		diet_hate = {vege = 20, meat = 5, fish = 10, grain = 15},
		tags = [],
		race_tags = ['rare', 'top'],
		bodyparts = {
			hair_base_color_1 = ['dark_1','dark_2','dark_3','red_1','red_2','red_3','purple_1','purple_2','purple_3','pink_1','pink_2','pink_3','white_1'],
			eye_shape = ['slit'],
			eye_color = ['yellow','red','black', 'green'],
			skin = [['pale',3],['fair',10],['olive',3],['tan',2],['brown',1],['red', 2]],
			body_color_skin = ['demon1','demon2'],
			ears = ['demon'],
			horns = ['curved', 'curved_top', 'curved_down', 'straight', 'short', 'spiral'],
			wings = ["demon"],
			body_color_wings = ['demon1','demon2'],
			tail = ['demon'],
			},
		global_weight = 5,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',1],['kink',1]],
			physical = [['resist', 5],['neutral', 5],['weak',5],['kink',3]],
			sexual = [['resist', 7],['neutral', 5],['weak',2],['kink',5]],
			social = [['resist', 7],['neutral', 8]],
			positive = [['resist', 5],['neutral', 5],['weak',1],['kink',3]],
			magic = [['resist', 5],['neutral', 3],['weak',5],['kink',2]],
		},
	},
	Seraph = {
		code = "Seraph",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/angel.png",
		basestats = {
			food_consumption = [1,3],
			physics_factor = [2,3],
			magic_factor = [3,4],
			tame_factor = [2,3],
			authority_factor = [2,5],
			sexuals_factor = [1,2],
			charm_factor = [3,5],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 1.4, resist_light = 10, mastery_light = 1, price = 210},
		combat_skills = ['fly_evasion'],
		diet_love = {vege = 1, meat = 0.3, fish = 0.7, grain = 1},
		diet_hate = {vege = 5, meat = 15, fish = 10, grain = 5},
		personality = {kind = 1, bold = 0.3, shy = 0.5, serious = 1},
		tags = [],
		race_tags = ['rare','top'],
		bodyparts = {
			hair_base_color_1 = ['white_1','white_2','white_3','yellow_1','yellow_2','pink_1','blue_1','cyan_1'],
			wings = ["seraph"],
			beard = ['no'],
			},
		global_weight = 5,
		training_disposition = {
			humiliation = [['resist', 1],['neutral', 1],['weak',5],['kink',3]],
			physical = [['resist', 5],['neutral', 5],['weak',5]],
			sexual = [['neutral', 4],['weak',7],['kink',1]],
			social = [['neutral', 5],['weak',5],['kink',1]],
			positive = [['resist', 5],['neutral', 5],['weak',1]],
			magic = [['resist',1],['neutral', 5],['weak',5],['kink',1]],
		},
	},
	Dragonkin = {
		code = "Dragonkin",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/dragon.png",
		basestats = {
			food_consumption = [4,6],
			physics_factor = [4,6],
			magic_factor = [3,5],
			tame_factor = [1,2],
			authority_factor = [4,6],
			sexuals_factor = [2,4],
			charm_factor = [1,3],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 1.5, damage_mod_melee = 0.10, resist_fire = 20, mastery_point_combat = 1, price = 300},
		combat_skills = ['fly_evasion'],
		personality = {kind = 0.3, bold = 1, shy = 0.2, serious = 0.5},
		diet_love = {vege = 1, meat = 3, fish = 1, grain = 1},
		diet_hate = {vege = 35, meat = 5, fish = 10, grain = 30},
		tags = [],
		race_tags = ['rare','top'],
		bodyparts = {
			hair_base_color_1 = ['dark_1','dark_2','dark_3','white_1','white_2','red_1','red_2','red_3','blue_1','blue_2','blue_3','green_2','green_3','yellow_1'],
			eye_shape = ['slit'],
			eye_color = ['red','yellow'],
			ears = ['elven'],
			skin_coverage = ['scale', 'scale2', 'scale3'],
			tail = ['dragon'],
			horns = ['curved', 'curved_top', 'curved_down', 'straight', 'short', 'spiral', 'dragon'],
			wings = ['dragon'],
			body_color_wings = ['demon1','demon2'],
			body_color_skin = ['human1', 'human2', 'human3', 'human4', 'human5'],
			},
		global_weight = 5,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',1]],
			physical = [['resist', 10],['neutral', 10],['weak',1],['kink',3]],
			sexual = [['resist', 10],['neutral', 10],['weak',5],['kink',2]],
			social = [['resist', 10],['neutral', 10],['weak',1]],
			positive = [['resist', 5],['neutral', 5],['kink',1]],
			magic = [['resist', 1],['neutral', 2],['weak',10],['kink',5]],
		},
	},
	Centaur = {
		code = "Centaur",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/centaurus.png",
		basestats = {
			food_consumption = [4,5],
			physics_factor = [3,5],
			magic_factor = [1,2],
			tame_factor = [3,4],
			authority_factor = [2,4],
			sexuals_factor = [2,3],
			charm_factor = [1,3],
			wits_factor = [1,3],
		},
		race_bonus = {hpmax_mul2 = 1.6, mastery_point_combat = 1, disabled_masteries = ['stealth'], price = 115},
		personality = {kind = 1, bold = 1, shy = 0.3, serious = 0.4},
		diet_love = {vege = 1, meat = 1, fish = 1, grain = 2},
		diet_hate = {vege = 5, meat = 15, fish = 10, grain = 5},
		tags = [],
		race_tags = ['monster'],
		bodyparts = {
			hair_base_color_1 = ['brown_1','brown_2','brown_3','dark_1','dark_2','dark_3','yellow_1','yellow_2','red_1','red_2','white_2'],
			body_lower = ['horse'],
			body_shape = ['halfhorse'],
			tail = ['horse'],
			height = ['tall', 'towering'],
			penis_type = ['equine'],
			},
		global_weight = 20,
	},
	Taurus = {
		code = "Taurus",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/bull.png",
		basestats = {
			food_consumption = [3,5],
			physics_factor = [3,5],
			magic_factor = [1,2],
			tame_factor = [4,5],
			authority_factor = [2,4],
			sexuals_factor = [2,4],
			charm_factor = [1,3],
			wits_factor = [1,2],
		},
		race_bonus = {hpmax_mul2 = 1.35, mastery_point_combat = 1, price = 110},
		personality = {kind = 1, bold = 1, shy = 0.5, serious = 0.5},
		diet_love = {vege = 2, meat = 0.1, fish = 0.5, grain = 3},
		diet_hate = {vege = 5, meat = 75, fish = 50, grain = 5},
		tags = ['large_tits'],
		race_tags = ['uncommon'],
		bodyparts = {
			hair_base_color_1 = ['brown_1','brown_2','brown_3','dark_1','dark_2','dark_3','white_1','white_2','orange_2','red_2'],
			tail = ['cow'],
			ears = ['cow'],
			horns = ['curved', 'curved_down', 'curved_top', 'short'],
			body_color_horns = ['white1', 'white2', 'white3', 'dark1', 'dark2', 'dark3', 'brown2', 'brown3'],
			},
		global_weight = 25,
	},

	Harpy = {
		code = "Harpy",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/harpy.png",
		basestats = {
			food_consumption = [2,3],
			physics_factor = [2,3],
			magic_factor = [2,3],
			tame_factor = [2,3],
			authority_factor = [1,4],
			sexuals_factor = [3,4],
			charm_factor = [2,4],
			wits_factor = [1,2],
		},
		race_bonus = {hpmax_mul2 = 1.1, mastery_air = 1, charm_bonus = 10, price = 125},
		personality = {kind = 0.7, bold = 1, shy = 1, serious = 0.3},
		diet_love = {vege = 1, meat = 1, fish = 1, grain = 1},
		diet_hate = {vege = 15, meat = 10, fish = 5, grain = 5},
		tags = [],
		race_tags = ['monster'],
		combat_skills = ['flight'],
		bodyparts = {
			hair_base_color_1 = ['brown_1','brown_2','brown_3','dark_1','dark_2','dark_3','white_1','white_2','blue_1','blue_2','cyan_1','cyan_2','yellow_1'],
			body_lower = ['avian'],
			body_shape = ['halfbird'],
			tail = ['avian'],
			ears = ['feathered'],
			arms = ['wings'],
			beard = ['no'],
			wings = ["harpy"],
			body_color_wings = ['brown1', 'brown2', 'brown3', 'dark1', 'dark2', 'dark3', 'white1', 'white2', 'white3', 'orange2', 'red3'],
			},
		global_weight = 25,
		traits = ['racial_oviposition']
	},
	Slime = {
		code = "Slime",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/slime.png",
		basestats = {
			food_consumption = [3,4],
			physics_factor = [1,2],
			magic_factor = [3,5],
			tame_factor = [1,2],
			authority_factor = [1,4],
			sexuals_factor = [3,5],
			charm_factor = [1,2],
			wits_factor = [1,2],
		},
		race_bonus = {hpmax_mul2 = 1.1, mastery_water = 2, disabled_masteries = ['fire'], resist_normal = 30, price = 105},
		personality = {kind = 0.5, bold = 0.5, shy = 1, serious = 0.7},
		diet_love = {vege = 1, meat = 1, fish = 1, grain = 1},
		diet_hate = {vege = 15, meat = 15, fish = 15, grain = 15},
		tags = [],
		race_tags = ['monster'],
		bodyparts = {
			hair_base_color_1 = ['blue_1','blue_2','blue_3','green_1','green_2','green_3','pink_1','pink_2','pink_3','cyan_1','cyan_2','cyan_3','purple_1','purple_2','purple_3'],
			skin = ['slime'],
			body_shape = ['jelly'],
			beard = ['no'],
			},
		global_weight = 15,
	},
	Lamia = {
		code = "Lamia",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/lamia.png",
		basestats = {
			food_consumption = [3,5],
			physics_factor = [4,5],
			magic_factor = [2,4],
			tame_factor = [1,1],
			authority_factor = [3,5],
			sexuals_factor = [3,4],
			charm_factor = [1,3],
			wits_factor = [1,4],
		},
		race_bonus = {hpmax_mul2 = 1.25, mastery_stealth = 1, price = 140},
		personality = {kind = 0.3, bold = 0.7, shy = 0.5, serious = 1},
		diet_love = {vege = 0.1, meat = 2, fish = 1, grain = 0.2},
		diet_hate = {vege = 75, meat = 5, fish = 5, grain = 50},
		tags = [],
		race_tags = ['monster'],
		bodyparts = {
			hair_base_color_1 = ['green_1','green_2','green_3','dark_1','dark_2','dark_3','purple_1','purple_2','purple_3','yellow_1','yellow_2'],
			eye_shape = ['slit'],
			body_shape = ['halfsnake'],
			body_lower = ['snake'],
			tail = ['snake'],
			ears = ['elven'],
			beard = ['no'],
			},
		global_weight = 5,
		traits = ['racial_oviposition']
	},
	Arachna = {
		code = "Arachna",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/spider.png",
		basestats = {
			food_consumption = [3,5],
			physics_factor = [3,4],
			magic_factor = [3,4],
			tame_factor = [1,1],
			authority_factor = [2,4],
			sexuals_factor = [1,3],
			charm_factor = [1,2],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 1.20, mod_tailor = 0.25, mastery_dark = 1, resist_dark = 10, price = 90},
		personality = {kind = 0.3, bold = 0.7, shy = 0.5, serious = 1},
		diet_love = {vege = 0.1, meat = 2, fish = 1, grain = 0.2},
		diet_hate = {vege = 75, meat = 5, fish = 5, grain = 50},
		tags = [],
		race_tags = ['monster'],
		bodyparts = {
			hair_base_color_1 = ['dark_1','dark_2','dark_3','purple_1','purple_2','purple_3','red_2','red_3','white_2'],
			eye_shape = ['slit'],
			body_shape = ['halfspider'],
			body_lower = ['spider'],
			ears = ['elven'],
			beard = ['no'],
			},
		global_weight = 5,
		traits = ['racial_silksecretion']
	},
	Scylla = {
		code = "Scylla",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/octopus.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [3,5],
			magic_factor = [3,4],
			tame_factor = [1,2],
			authority_factor = [2,4],
			sexuals_factor = [2,4],
			charm_factor = [1,3],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 1.15, resist_water = 10, mastery_water = 1, price = 120},
		personality = {kind = 0.5, bold = 0.7, shy = 1, serious = 0.5},
		diet_love = {vege = 1, meat = 1, fish = 3, grain = 0.5},
		diet_hate = {vege = 10, meat = 15, fish = 5, grain = 10},
		tags = [],
		race_tags = ['monster'],
		bodyparts = {
			hair_base_color_1 = ['blue_1','blue_2','blue_3','cyan_1','cyan_2','cyan_3','purple_1','purple_2','purple_3','green_2','green_3'],
			eye_shape = ['slit'],
			body_shape = ['halfsquid'],
			body_lower = ['tentacle'],
			beard = ['no'],
			},
		global_weight = 5,
	},
	Nereid = {
		code = "Nereid",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/nereid.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [2,4],
			magic_factor = [3,5],
			tame_factor = [2,4],
			authority_factor = [1,3],
			sexuals_factor = [2,4],
			charm_factor = [2,4],
			wits_factor = [1,3],
		},
		personality = {kind = 1, bold = 0.5, shy = 1, serious = 0.5},
		race_bonus = {hpmax_mul2 = 0.85, mod_fish = 0.2, mastery_water = 2, disabled_masteries = ['air'], price = 140},
		diet_love = {vege = 0.5, meat = 1, fish = 3, grain = 1.5},
		diet_hate = {vege = 15, meat = 15, fish = 0, grain = 5},
		tags = [],
		race_tags = ['monster'],
		bodyparts = {
			hair_base_color_1 = ['cyan_1','cyan_2','cyan_3','blue_1','blue_2','blue_3','white_1','white_2','green_1','green_2'],
			eye_shape = ['slit'],
			skin = ['teal','green'],
			tail = ['fish'],
			ears = ['fish'],
			arms = ['webbed'],
			body_color_skin = ['nereid1', 'nereid2', 'nereid3'],
			beard = ['no'],
			},
		global_weight = 5,
	},

	BeastkinCat = {
		code = "BeastkinCat",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/cat.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [2,5],
			magic_factor = [1,2],
			tame_factor = [3,5],
			authority_factor = [2,4],
			sexuals_factor = [3,5],
			charm_factor = [2,5],
			wits_factor = [1,3],
		},
		race_bonus = {hpmax_mul2 = 1.05, evasion = 10, mastery_stealth = 1, price = 115},
		personality = {kind = 0.5, bold = 1, shy = 0.7, serious = 0.2},
		diet_love = {vege = 0.5, meat = 2, fish = 2, grain = 1.5},
		diet_hate = {vege = 80, meat = 5, fish = 5, grain = 40},
		tags = ['has_halfkin_counterpart','multibreasts','beast'],
		race_tags = ['common','beast'],
		bodyparts = {
			hair_base_color_1 = ['dark_1','dark_2','dark_3','brown_1','brown_2','brown_3','orange_1','orange_2','orange_3','white_1','white_2','yellow_1'],
			eye_shape = ['slit'],
			skin_coverage = ['fur_white','fur_grey','fur_brown','fur_striped','fur_black'],
			tail = ['cat'],
			ears = ['cat'],
			arms = ['fur'],
			legs = ['fur'],
			penis_type = ['feline'],
			chin = ['beastkin'],
			nose = ['beastkin'],
			lips = ['beastkin_cry','beastkin_open','beastkin_smile']
			},
		global_weight = 10,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',3],['kink',1]],
			physical = [['resist', 5],['neutral', 5],['weak',5],['kink',1]],
			sexual = [['resist', 1],['neutral', 5],['weak',5],['kink',2]],
			social = [['resist', 7],['neutral', 8],['weak',3],['kink',1]],
			positive = [['resist', 5],['neutral', 10],['weak',3],['kink',3]],
			magic = [['neutral', 3],['weak',8],['kink',1]],
		},
	},
	BeastkinWolf = {
		code = "BeastkinWolf",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/wolf.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [2,5],
			magic_factor = [1,1],
			tame_factor = [2,4],
			authority_factor = [2,5],
			sexuals_factor = [1,3],
			charm_factor = [2,3],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 1.25, mod_hunt = 0.10, mastery_point_combat = 1, price = 110},
		personality = {kind = 0.5, bold = 1, shy = 0.2, serious = 0.5},
		diet_love = {vege = 0.5, meat = 4, fish = 1, grain = 1},
		diet_hate = {vege = 50, meat = 5, fish = 15, grain = 20},
		tags = ['has_halfkin_counterpart','multibreasts','beast'],
		race_tags = ['uncommon','beast'],
		bodyparts = {
			hair_base_color_1 = ['dark_1','dark_2','dark_3','brown_1','brown_2','brown_3','white_1','white_2','white_3','yellow_2'],
			eye_shape = ['slit'],
			skin_coverage = ['fur_grey','fur_brown','fur_black'],
			tail = ['wolf', 'wolf_2'],
			ears = ['wolf'],
			arms = ['fur'],
			legs = ['fur'],
			penis_type = ['canine'],
			chin = ['muzzle1','muzzle2','muzzle3'],
			nose = ['beastkin'],
			lips = ['beastkin_cry','beastkin_open','beastkin_smile']
			},
		global_weight = 10,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',3],['kink',1]],
			physical = [['resist', 5],['neutral', 5],['weak',5],['kink',2]],
			sexual = [['resist', 7],['neutral', 5],['weak',2],['kink',2]],
			social = [['resist', 7],['neutral', 8],['weak',3],['kink',3]],
			positive = [['resist', 5],['neutral', 10],['weak',3],['kink',1]],
			magic = [['neutral', 3],['weak',8],['kink',1]],
		},
	},
	BeastkinFox = {
		code = "BeastkinFox",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/fox.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [1,3],
			magic_factor = [2,5],
			tame_factor = [2,4],
			authority_factor = [2,3],
			sexuals_factor = [3,5],
			charm_factor = [3,5],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 1.1, charm_bonus = 5, mastery_light = 1, price = 120},
		personality = {kind = 1, bold = 0.5, shy = 1, serious = 0.5},
		diet_love = {vege = 0.5, meat = 2, fish = 1, grain = 1},
		diet_hate = {vege = 70, meat = 5, fish = 15, grain = 35},
		tags = ['has_halfkin_counterpart','multibreasts','beast'],
		race_tags = ['uncommon','beast'],
		bodyparts = {
			hair_base_color_1 = ['orange_1','orange_2','orange_3','red_1','red_2','red_3','white_1','white_2','brown_1','brown_2','yellow_1','dark_1','dark_2','dark_3'],
			eye_shape = ['slit'],
			skin_coverage = [['fur_orange_white',8],['fur_white',2],['fur_black',1]],
			tail = ['fox', 'fox_2', 'fox_3'],
			ears = ['fox_n1', 'fox_n2', 'fox_n3', 'fox_n4', 'fox_n5', 'fox_n6'],
			arms = ['fur'],
			legs = ['fur'],
			penis_type = ['canine'],
			chin = ['muzzle1','muzzle2','muzzle3'],
			nose = ['beastkin'],
			lips = ['beastkin_cry','beastkin_open','beastkin_smile']
			},
		global_weight = 10,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',3],['kink',1]],
			physical = [['resist', 5],['neutral', 5],['weak',5],['kink',0.2]],
			sexual = [['resist', 7],['neutral', 5],['weak',2],['kink',4]],
			social = [['resist', 7],['neutral', 8],['weak',3],['kink',1]],
			positive = [['resist', 5],['neutral', 10],['weak',3],['kink',2]],
			magic = [['neutral', 3],['weak',8],['kink',1]],
		},
	},
	BeastkinBunny = {
		code = "BeastkinBunny",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/bunny.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [1,3],
			magic_factor = [1,3],
			tame_factor = [4,5],
			authority_factor = [1,2],
			sexuals_factor = [4,6],
			charm_factor = [2,5],
			wits_factor = [1,2],
		},
		race_bonus = {sex_stamina = 2, mastery_point_magic = 1, price = 100},
		personality = {kind = 1, bold = 0.2, shy = 1, serious = 0.3},
		diet_love = {vege = 3, meat = 0.3, fish = 0.5, grain = 2},
		diet_hate = {vege = 5, meat = 40, fish = 30, grain = 5},
		tags = ['has_halfkin_counterpart','multibreasts','beast'],
		race_tags = ['uncommon','beast'],
		bodyparts = {
			hair_base_color_1 = ['white_1','white_2','white_3','brown_1','brown_2','brown_3','dark_1','dark_2','dark_3','pink_1'],
			skin_coverage = ['fur_white','fur_grey'],
			tail = ['bunny'],
			ears = ['bunny_standing','bunny_drooping', 'bunny'],
			arms = ['fur'],
			legs = ['fur'],
			chin = ['beastkin'],
			nose = ['beastkin'],
			lips = ['beastkin_cry','beastkin_open','beastkin_smile']
			},
		global_weight = 10,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',3],['kink',1]],
			physical = [['neutral', 5],['weak',5],['kink',1]],
			sexual = [['neutral', 2],['weak',5],['kink',5]],
			social = [['resist', 7],['neutral', 8],['weak',3],['kink',2]],
			positive = [['resist', 5],['neutral', 10],['weak',3],['kink',0.1]],
			magic = [['neutral', 3],['weak',8],['kink',1]],
		},
	},
	BeastkinTanuki = {
		code = "BeastkinTanuki",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/tanuki.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [2,4],
			magic_factor = [2,4],
			tame_factor = [2,4],
			authority_factor = [2,4],
			sexuals_factor = [2,4],
			charm_factor = [2,4],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 1.15, wits_bonus = 5, mastery_dark = 1, price = 105},
		personality = {kind = 0.7, bold = 1, shy = 1, serious = 1},
		diet_love = {vege = 1, meat = 1, fish = 1, grain = 1},
		diet_hate = {vege = 10, meat = 15, fish = 5, grain = 10},
		tags = ['has_halfkin_counterpart','multibreasts','beast'],
		race_tags = ['uncommon','beast'],
		bodyparts = {
			hair_base_color_1 = ['brown_1','brown_2','brown_3','dark_1','dark_2','dark_3','orange_2','orange_3','white_2'],
			skin_coverage = ['fur_brown','fur_striped'],
			tail = ['tanuki'],
			ears = ['tanuki'],
			arms = ['fur'],
			legs = ['fur'],
			chin = ['muzzle1','muzzle2','muzzle3'],
			nose = ['beastkin'],
			lips = ['beastkin_cry','beastkin_open','beastkin_smile']
			},
		global_weight = 10,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',3],['kink',1]],
			physical = [['resist', 5],['neutral', 5],['weak',5],['kink',0.2]],
			sexual = [['resist', 7],['neutral', 5],['weak',2],['kink',2]],
			social = [['neutral', 8],['weak',3],['kink',3]],
			positive = [['resist', 5],['neutral', 10],['weak',3],['kink',1]],
			magic = [['neutral', 3],['weak',8],['kink',1]],
		},
	},
	HalfkinCat = {
		code = "HalfkinCat",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/halfcat.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [2,5],
			magic_factor = [1,2],
			tame_factor = [3,5],
			authority_factor = [2,4],
			sexuals_factor = [3,5],
			charm_factor = [2,5],
			wits_factor = [1,3],
		},
		race_bonus = {hpmax_mul2 = 1.05, evasion = 10, mastery_stealth = 1, price = 115},
		personality = {kind = 0.5, bold = 1, shy = 0.7, serious = 0.2},
		diet_love = {vege = 0.5, meat = 2, fish = 2, grain = 1.5},
		diet_hate = {vege = 80, meat = 5, fish = 5, grain = 40},
		tags = ['beast'],
		race_tags = ['common','halfbeast'],
		bodyparts = {
			hair_base_color_1 = ['dark_1','dark_2','dark_3','brown_1','brown_2','brown_3','orange_1','orange_2','orange_3','white_1','white_2','yellow_1'],
			eye_shape = ['slit'],
			tail = ['cat'],
			ears = ['cat'],
			},
		global_weight = 10,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',3],['kink',1]],
			physical = [['resist', 5],['neutral', 5],['weak',5],['kink',1]],
			sexual = [['resist', 1],['neutral', 5],['weak',5],['kink',2]],
			social = [['resist', 7],['neutral', 8],['weak',3],['kink',1]],
			positive = [['resist', 5],['neutral', 10],['weak',3],['kink',3]],
			magic = [['neutral', 3],['weak',8],['kink',1]],
		},
	},
	HalfkinWolf = {
		code = "HalfkinWolf",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/halfwolf.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [2,5],
			magic_factor = [1,1],
			tame_factor = [2,4],
			authority_factor = [2,5],
			sexuals_factor = [1,3],
			charm_factor = [2,3],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 1.25, mod_hunt = 0.1, mastery_point_combat = 1, price = 110},
		personality = {kind = 0.5, bold = 1, shy = 0.2, serious = 0.5},
		diet_love = {vege = 0.5, meat = 4, fish = 1, grain = 1},
		diet_hate = {vege = 50, meat = 5, fish = 15, grain = 20},
		tags = ['beast'],
		race_tags = ['uncommon','halfbeast'],
		bodyparts = {
			hair_base_color_1 = ['dark_1','dark_2','dark_3','brown_1','brown_2','brown_3','white_1','white_2','white_3','yellow_2'],
			eye_shape = ['slit'],
			tail = ['wolf', 'wolf_2'],
			ears = ['wolf'],
			},
		global_weight = 10,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',3],['kink',1]],
			physical = [['resist', 5],['neutral', 5],['weak',5],['kink',2]],
			sexual = [['resist', 7],['neutral', 5],['weak',2],['kink',2]],
			social = [['resist', 7],['neutral', 8],['weak',3],['kink',3]],
			positive = [['resist', 5],['neutral', 10],['weak',3],['kink',1]],
			magic = [['neutral', 3],['weak',8],['kink',1]],
		},
	},
	HalfkinFox = {
		code = "HalfkinFox",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/halffox.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [1,3],
			magic_factor = [2,5],
			tame_factor = [2,4],
			authority_factor = [2,3],
			sexuals_factor = [3,5],
			charm_factor = [3,5],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 1.1, charm_bonus = 5, mastery_light = 1, price = 120},
		personality = {kind = 1, bold = 0.5, shy = 1, serious = 0.5},
		diet_love = {vege = 0.5, meat = 2, fish = 1, grain = 1},
		diet_hate = {vege = 70, meat = 5, fish = 15, grain = 35},
		tags = ['beast'],
		race_tags = ['uncommon','halfbeast'],
		bodyparts = {
			hair_base_color_1 = ['orange_1','orange_2','orange_3','red_1','red_2','red_3','white_1','white_2','brown_1','brown_2','yellow_1','dark_1','dark_2','dark_3'],
			eye_shape = ['slit'],
			tail = ['fox', 'fox_2', 'fox_3'],
			ears = ['fox_n1', 'fox_n2', 'fox_n3', 'fox_n4', 'fox_n5', 'fox_n6'],
			},
		global_weight = 10,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',3],['kink',1]],
			physical = [['resist', 5],['neutral', 5],['weak',5],['kink',0.2]],
			sexual = [['resist', 7],['neutral', 5],['weak',2],['kink',4]],
			social = [['resist', 7],['neutral', 8],['weak',3],['kink',1]],
			positive = [['resist', 5],['neutral', 10],['weak',3],['kink',2]],
			magic = [['neutral', 3],['weak',8],['kink',1]],
		},
	},
	HalfkinBunny = {
		code = "HalfkinBunny",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/halfbunny.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [1,3],
			magic_factor = [1,3],
			tame_factor = [4,5],
			authority_factor = [1,2],
			sexuals_factor = [4,6],
			charm_factor = [2,5],
			wits_factor = [1,2],
		},
		race_bonus = {sex_stamina = 2, mastery_point_magic = 1, price = 100},
		personality = {kind = 1, bold = 0.2, shy = 1, serious = 0.3},
		diet_love = {vege = 3, meat = 0.3, fish = 0.5, grain = 2},
		diet_hate = {vege = 5, meat = 40, fish = 30, grain = 5},
		tags = ['beast'],
		race_tags = ['uncommon','halfbeast'],
		bodyparts = {
			hair_base_color_1 = ['white_1','white_2','white_3','brown_1','brown_2','brown_3','dark_1','dark_2','dark_3','pink_1'],
			tail = ['bunny'],
			ears = ['bunny_standing','bunny_drooping', 'bunny'],
			},
		global_weight = 10,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',3],['kink',1]],
			physical = [['neutral', 5],['weak',5],['kink',1]],
			sexual = [['neutral', 2],['weak',5],['kink',5]],
			social = [['resist', 7],['neutral', 8],['weak',3],['kink',2]],
			positive = [['resist', 5],['neutral', 10],['weak',3],['kink',0.1]],
			magic = [['neutral', 3],['weak',8],['kink',1]],
		},
	},
	HalfkinTanuki = {
		code = "HalfkinTanuki",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/halftanuki.png",
		basestats = {
			food_consumption = [2,4],
			physics_factor = [2,4],
			magic_factor = [2,4],
			tame_factor = [2,4],
			sexuals_factor = [2,4],
			authority_factor = [2,4],
			charm_factor = [2,4],
			wits_factor = [2,4],
		},
		race_bonus = {hpmax_mul2 = 1.15, wits_bonus = 5, mastery_dark = 1, price = 105},
		personality = {kind = 0.7, bold = 1, shy = 1, serious = 1},
		diet_love = {vege = 1, meat = 1, fish = 1, grain = 1},
		diet_hate = {vege = 10, meat = 15, fish = 5, grain = 10},
		tags = ['beast'],
		race_tags = ['uncommon','halfbeast'],
		bodyparts = {
			hair_base_color_1 = ['brown_1','brown_2','brown_3','dark_1','dark_2','dark_3','orange_2','orange_3','white_2'],
			tail = ['tanuki'],
			ears = ['tanuki'],
			},
		global_weight = 10,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',3],['kink',1]],
			physical = [['resist', 5],['neutral', 5],['weak',5],['kink',0.2]],
			sexual = [['resist', 7],['neutral', 5],['weak',2],['kink',2]],
			social = [['neutral', 8],['weak',3],['kink',3]],
			positive = [['resist', 5],['neutral', 10],['weak',3],['kink',1]],
			magic = [['neutral', 3],['weak',8],['kink',1]],
		},
	},
	
	
	Ratkin = {
		code = "Ratkin",
		name = '',
		descript = '',
		adjective = '',
		icon = "res://assets/images/iconsraces/ratkin.png",
		basestats = {
			food_consumption = [1,3],
			physics_factor = [1,3],
			magic_factor = [2,4],
			tame_factor = [2,4],
			authority_factor = [1,3],
			sexuals_factor = [2,4],
			charm_factor = [2,3],
			wits_factor = [3,4],
		},
		race_bonus = {hpmax_mul2 = 0.9, resist_water = 10, evasion = 25, mastery_stealth = 2, price = 90},
		personality = {kind = 0.4, bold = 0.1, shy = 1, serious = 0.2},
		diet_love = {vege = 1, meat = 1, fish = 0.5, grain = 3},
		diet_hate = {vege = 2, meat = 1, fish = 3, grain = 0.5},
		tags = [],
		race_tags = ['midget', 'uncommon'],
		bodyparts = {
			hair_base_color_1 = ['dark_1','dark_2','dark_3','brown_1','brown_2','brown_3','white_1','white_2','white_3','orange_3'],
			ears = ['rat'],
			tail = ['rat'],
			height = ['tiny','petite', 'short'],
			body_shape = ['shortstack'],
			beard = ['no'],
			},
		global_weight = 8,
		training_disposition = {
			humiliation = [['resist', 10],['neutral', 10],['weak',3],['kink',1]],
			physical = [['neutral', 2],['weak',5],['kink',1]],
			sexual = [['resist', 7],['neutral', 5],['weak',2],['kink',2]],
			social = [['resist', 7],['neutral', 8],['weak',3],['kink',1]],
			positive = [['resist', 5],['neutral', 10],['weak',3],['kink',1]],
			magic = [['neutral', 3],['weak',8],['kink',3]],
		},
		traits = ['ratkin_hide']
	},
	
}

var short_race_names = {
	Human = ['RACEHUMAN'],
	Elf = ['RACEELF'],
	TribalElf = ['RACEELF', 'RACETRIBALELF'],
	DarkElf = ['RACEELF', 'RACEDARKELF'],
	Orc = ['RACEORC','SHORT_RACE_GREEN_SKIN'],
	Goblin = ['RACEGOBLIN','SHORT_RACE_GREEN_SKIN'],
	Gnome = ['RACEGNOME'],
	Dwarf = ['RACEDWARF'],
	Fairy = ['RACEFAIRY'],
	Kobold = ['RACEKOBOLD'],
	Dryad = ['RACEDRYAD'],
	Centaur = ['RACECENTAUR','SHORT_RACE_HORSE'],
	Arachna = ['SHORT_RACE_SPIDER'],
	Slime = ['RACESLIME'],
	Dragonkin = ['SHORT_RACE_DRAGON'],
	Demon = ['RACEDEMONADJ'],
	Seraph = ['SHORT_RACE_ANGEL'],
	Taurus = ['SHORT_RACE_COW'],
	Harpy = ['RACEHARPY'],
	Scylla = ['SHORT_RACE_SQUID','SHORT_RACE_SCYLA'],
	Nereid = ['SHORT_RACE_FISH', 'RACENEREID'],
	Lamia = ['SHORT_RACE_SNAKE','RACELAMIA'],
	BeastkinWolf = ['SHORT_RACE_WOLF'],
	BeastkinFox = ['SHORT_RACE_FOX'],
	BeastkinBunny = ['SHORT_RACE_BUNNY'],
	BeastkinTanuki = ['SHORT_RACE_TANUKI'],
	BeastkinCat = ['SHORT_RACE_CAT','SHORT_RACE_FELINE'],
	HalfkinWolf = ['SHORT_RACE_WOLF'],
	HalfkinFox = ['SHORT_RACE_FOX'],
	HalfkinBunny = ['SHORT_RACE_BUNNY'],
	HalfkinTanuki = ['SHORT_RACE_TANUKI','SHORT_RACE_RACCOON'],
	HalfkinCat = ['SHORT_RACE_CAT','SHORT_RACE_FELINE'],
	Ratkin = ['SHORT_RACE_RAT']

}

func get_short_race_name(race_code):
	if race_code == "" or !racelist.has(race_code):
		return ""
	var short_name = input_handler.random_from_array(short_race_names[racelist[race_code].code])
	var translated_name = tr(short_name)
	return translated_name.to_lower() if translated_name != short_name else short_name


#a Beastkin and its Halfkin counterpart count as one race wherever a requirement names one
func kin_counterpart(race_code):
	var other = ''
	if race_code.begins_with('Beastkin'):
		other = race_code.replace('Beastkin', 'Halfkin')
	elif race_code.begins_with('Halfkin'):
		other = race_code.replace('Halfkin', 'Beastkin')
	return other if racelist.has(other) else ''


func kin_races(race_code):
	var other = kin_counterpart(race_code)
	if other == '' or !input_handler.globalsettings.furry:
		return [race_code]
	return [race_code, other] if race_code.begins_with('Beastkin') else [other, race_code]


func with_kin(race_list):
	var res = []
	for race_code in race_list:
		for kin in kin_races(race_code):
			if !res.has(kin):
				res.append(kin)
	return res


#one entry per kin pair, so a list naming both halves does not roll the pair twice
func kin_dedupe(race_list):
	var res = []
	for race_code in race_list:
		var other = kin_counterpart(race_code)
		if other != '' and !input_handler.globalsettings.furry and race_code.begins_with('Beastkin'):
			race_code = other
		if res.has(race_code) or res.has(other):
			continue
		res.append(race_code)
	return res


#what only this race gets - shown in character creation and in the race tooltip
func get_exclusive_skills(race_id):
	var race = racelist[race_id]
	var skill_list = []
	for group in ['social_skills', 'combat_skills', 'explore_skills']:
		if !race.has(group):
			continue
		for skill_id in race[group]:
			if !skill_list.has(skill_id):
				skill_list.append(skill_id)
	return skill_list


#cached: the mansion list builds the race tooltip for every card
var exclusive_classes_cache = {}

func get_exclusive_classes(race_id):
	if exclusive_classes_cache.has(race_id):
		return exclusive_classes_cache[race_id]
	var class_list = []
	var race_is_beast = racelist[race_id].tags.has('beast')
	for class_id in classesdata.professions:
		var classdata = classesdata.professions[class_id]
		if _is_disabled_class(classdata):
			continue
		if class_id == 'pet':
			continue
		if _has_matching_race_requirement(classdata.showupreqs, race_id, race_is_beast) or _has_matching_race_requirement(classdata.reqs, race_id, race_is_beast):
			class_list.append(class_id)
	class_list.sort()
	exclusive_classes_cache[race_id] = class_list
	return class_list


func _has_matching_race_requirement(reqs, race_id, race_is_beast):
	for req in reqs:
		match req.code:
			'race':
				if req.check and req.race == race_id:
					return true
			'one_of_races':
				if req.value.has(race_id):
					return true
			'race_is_beast':
				if req.check == race_is_beast:
					return true
	return false


func _is_disabled_class(classdata):
	if classdata.tags.has('obsolete'):
		return true
	for req_group in ['showupreqs', 'reqs']:
		for req in classdata[req_group]:
			if req.code == 'disabled' and req.check:
				return true
	return false


func get_random_race():
	var array = []
	for i in racelist.values():
		array.append([i.code, i.global_weight])
	return input_handler.weightedrandom(array)

#MIND! "starting_race" is not a race_tag, but this func can take it as such
#for the sake of simplification of external call.
#Refactor if possible
func get_random_race_by_tags_noweight(tags, num = 1):
	var array = []
	for tag in tags:
		var array_to_add
		if tag == 'starting_race':
			if !input_handler.globalsettings.furry:
				array_to_add = []
				for race in variables.starting_races_array:
					if !('beast' in racelist[race].race_tags):
						array_to_add.append(race)
			else:
				array_to_add = variables.starting_races_array
		else:#tag is valid race_tag
			if tag == 'beast' and !input_handler.globalsettings.furry:
				continue
			if !race_groups.has(tag):
				continue
			array_to_add = race_groups[tag]
		for race in array_to_add:
			if !array.has(race):
				array.append(race)
	if array.size() < num:
		push_error("there is less then %s race for tag list: %s" % [num, String(tags)])
		if num == 1:
			return 'Human'
		else:
			return ['Human']
	if num == 1:
		return input_handler.random_from_array(array)
	
	var result = []
	for i in num:
		var idx = randi() % array.size()
		result.append(array[idx])
		array.remove(idx)
	return result
	

func get_random_starting_race():
	return get_random_race_by_tags_noweight(['starting_race'])
