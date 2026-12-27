extends Node

var scenedict = {
	menu = "res://gui_modules/Universal/Modules/Menu.tscn",
	mansion = "res://gui_modules/Mansion/Modules/MansionMainModule.tscn",
	loadscreen = "res://src/LoadScreen.tscn",
	combat = "res://gui_modules/Universal/Modules/CombatV2Animated.tscn",
	itemselect = "res://gui_modules/Universal/Modules/ItemSelect.tscn",
	black = "res://assets/sfx/BlackScreen.tscn",
	white = "res://assets/sfx/WhiteScreen.tscn",
	close = "res://src/scenes/CloseButton.tscn",
	interaction = "res://src/interactionpanel.tscn",
}

var scriptdict = {
	descriptions = "res://assets/data/descriptions.gd",
	custom_effects = "res://src/core/custom_effects.gd",
	core_animations = "res://src/core/core_animations.gd",
	game_globals = "res://src/core/game_globals.gd",
	game_party = "res://src/core/game_party.gd",
	game_progress = "res://src/core/game_progress.gd",
	game_res = "res://src/core/game_res.gd",
	game_world = "res://src/core/game_world.gd",
	ch_statlist = "res://src/character/ch_stats.gd",
	ch_statlist_dynamic = "res://src/character/ch_dyn_stats.gd",
	ch_leveling = "res://src/character/ch_leveling.gd",
	ch_equipment = "res://src/character/ch_equip.gd",
	ch_skills = "res://src/character/ch_skills.gd",
	ch_travel = "res://src/character/ch_travelling.gd",
	ch_effects = "res://src/character/ch_effects.gd",
	ch_food = "res://src/character/ch_food.gd",
	ch_training = "res://src/character/ch_training.gd",
	ch_enthrall = "res://src/character/ch_enthrall.gd",
	combat_animation = "res://src/combat/CombatAnimations.gd",
	sexinteraction_parser = "res://src/sexdescriptions.gd",
	sexinteraction_member = "res://src/interaction_member.gd",
	sexinteraction_sexdict = "res://src/newsexdictionary.gd",
	class_slave = "res://src/character/CharacterClass.gd",
	class_sskill = "res://src/classes/short_skill_new.gd",
	class_sskill_legacy = "res://src/classes/short_skill.gd",
	class_sskill_value = "res://src/classes/short_skill_value.gd",
	class_sskill_value_combat = "res://src/combat/short_skill_value_combat.gd",
	class_ai_base = "res://src/classes/AI_base.gd",
	world_gen = "res://src/core/world_gen.gd",
	custom_text = "res://src/core/custom_text.gd",
#	slavelistmodule = "res://GUI_New/Mansion/MansionSlaveListModule.gd",
	fighternode = "res://src/combat/FighterNode.gd",
	closingpanel = "res://src/scenes/ClosingPanel.gd",
	gamestart = "res://src/GameStart.gd",
	rclickbutton = "res://src/scenes/RightClickReactButton.gd",
	gallery = "res://src/core/gallery.gd",
	event_validator = "res://src/core/event_validator.gd",
	effect_validator = "res://src/core/effect_validator.gd",
	rnd_portrait = "res://src/randomportraits/portrait.gd",
	rnd_main = "res://src/randomportraits/randomportraits.gd",
	#sex_scenes = "res://assets/data/SexScenes.gd"
	char_events = "res://src/core/char_events.gd",
	slave_quests = "res://src/core/slave_quests.gd",
	expeditions = "res://src/core/expeditions.gd",
	hard_tutorial = "res://gui_modules/Universal/Scripts/hard_tutorial.gd",
	}

onready var node_data = {
	input_handler.NODE_CLASSINFO : {name = 'classinfo', mode = 'scene', scene = preload("res://src/scenes/ClassInformationPanel.tscn")},
	input_handler.NODE_CHAT : {name = 'chatwindow', mode = 'scene', scene = preload("res://src/scenes/ChatNode.tscn")},
	input_handler.NODE_LOOTTABLE : {name = 'lootwindow', mode = 'scene', scene = preload("res://src/scenes/LootWindow.tscn")},
	input_handler.NODE_DIALOGUE : {name = 'dialogue', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/InteractiveMessageModuleAnimated.tscn")},
#	input_handler.NODE_DIALOGUE_T2 : {name = 'dialogue_t2', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/QuestDialogue.tscn")},
	# input_handler.NODE_INVENTORY : {name = 'inventory', mode = 'scene', scene = preload("res://src/main/Inventory.tscn"), calls = 'open'},
	input_handler.NODE_POPUP : {name = 'PopupPanel', mode = 'scene', scene = preload("res://src/scenes/PopupPanel.tscn"), calls = 'open'},
	#'layer' puts the window on a canvas layer of its own (input_handler.get_spec_node_parent).
	#The questions and the game menu need it to clear the mansion's room card, which draws on
	#layer 3; the questions sit above the menu because the menu asks one of them on the way out.
	input_handler.NODE_ALERT_PANEL : {name = 'AlertPanel', mode = 'scene', scene = preload("res://src/scenes/AlertPanel.tscn"), calls = 'Show', layer = 15},
	input_handler.NODE_CONFIRMPANEL : {name = 'AlertPanel', mode = 'scene', scene = preload("res://src/scenes/AlertPanel.tscn"), calls = 'ShowConfirmCancel', layer = 15},
	input_handler.NODE_YESNOPANEL : {name = 'AlertPanel', mode = 'scene', scene = preload("res://src/scenes/AlertPanel.tscn"), calls = 'ShowYesNo', layer = 15},
	input_handler.NODE_YESORNOPANEL : {name = 'AlertPanel', mode = 'scene', scene = preload("res://src/scenes/AlertPanel.tscn"), calls = 'ShowYesOrNo', layer = 15},
	input_handler.NODE_SLAVESELECT : {name = 'SlaveSelectMenu', mode = 'scene', scene = preload("res://src/scenes/SlaveSelectMenu.tscn")},
	input_handler.NODE_SKILLSELECT : {name = 'SelectSkillMenu', mode = 'scene', scene = preload("res://src/scenes/SkillSelectMenu.tscn")},
	input_handler.NODE_MUSIC : {name = 'music', mode = 'node', node = AudioStreamPlayer, args = {'bus':"Music"}},
	input_handler.NODE_SOUND : {name = 'sound', mode = 'node', no_return = true, node = AudioStreamPlayer, args = {'bus':"Sound"}},
	input_handler.NODE_BACKGROUND_SOUND : {name = 'BGSound', mode = 'node', node = AudioStreamPlayer, args = {'bus':"Ambient"}},
	input_handler.NODE_TEXTEDIT : {name = 'texteditnode', mode = 'scene', scene = preload("res://src/scenes/TextEditField.tscn")},
	input_handler.NODE_SLAVETOOLTIP : {name = 'slavetooltip', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/SlaveTooltip.tscn")},
	input_handler.NODE_SKILLTOOLTIP : {name = 'skilltooltip', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/SkillToolTip.tscn")},
	input_handler.NODE_ITEMTOOLTIP : {name = 'itemtooltip', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/ItemTooltipV3.tscn")},
	input_handler.NODE_TEXTTOOLTIP : {name = 'texttooltip', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/TextTooltipPanel.tscn")},
	input_handler.NODE_RACETOOLTIP : {name = 'racetooltip', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/RaceTooltipPanel.tscn")},
	input_handler.NODE_GALLERYTOOLTIP : {name = 'gallerytooltip', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/GalleryTooltip.tscn")},
	input_handler.NODE_CLASSTOOLTIP : {name = 'classtooltip', mode = 'scene', scene = preload("res://gui_modules/classtooltip.tscn")},
	input_handler.NODE_CHARCREATE : {name = 'charcreationpanel', mode = 'scene', scene = preload("res://gui_modules/CharacterCreation/CharacterCreationMainModule.tscn"), calls = 'open'},
	input_handler.NODE_CHAREDIT : {name = 'charcreationpanel', mode = 'scene', scene = preload("res://gui_modules/CharacterCreation/CharacterCreationMainModule.tscn"), calls = 'open_freemode'},
	input_handler.NODE_COMBATPOSITIONS : {name = 'combatpositions', mode = 'scene', scene = preload("res://src/scenes/PositionSelectMenu.tscn"), calls = 'open'},
	input_handler.NODE_COMBATPOSITIONS_DUEL : {name = 'combatpositions', mode = 'scene', scene = preload("res://src/scenes/PositionSelectMenu.tscn"), calls = 'open_duel'},
	input_handler.NODE_SYSMESSAGE : {name = 'SysMessage', mode = 'scene', scene = preload("res://src/scenes/SysMessage.tscn") },
	input_handler.NODE_SLAVEMODULE : {name = 'slavemodule', mode = 'scene', scene = preload("res://gui_modules/CharacterInfo/CharInfoMainModule.tscn") },
	input_handler.NODE_INVENTORY_NEW : {name = 'inventory_new', mode = 'scene', scene = preload("res://gui_modules/Inventory/Modules/InventoryMainModule.tscn") },
	input_handler.NODE_SPELLS : {name = 'spells', mode = 'scene', scene = preload("res://gui_modules/spellcasting/Spellcasting.tscn") },
	input_handler.NODE_MANSION_NEW : {name = 'Dmansion', mode = 'scene', scene = preload("res://gui_modules/Mansion/Modules/MansionMainModule.tscn") },
	input_handler.NODE_CLOCK : {name = 'clock', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/ClockModule.tscn") },
	input_handler.NODE_EXPLORATION : {name = 'exploration', mode = 'scene', scene = preload("res://gui_modules/Exploration/Modules/ExplorationModule.tscn") },
	input_handler.NODE_EXPLORATION_CITY : {name = 'exploration_city', mode = 'scene', scene = preload("res://gui_modules/Exploration/Modules/ExplorationCityModule.tscn") },
	input_handler.NODE_EXPLORATION_DUNGEON : {name = 'exploration_dungeon', mode = 'scene', scene = preload("res://gui_modules/Exploration/Modules/ExplorationDungeon.tscn") },
	input_handler.NODE_EXPLORE_SLAVEINFO : {name = 'explore_slaveinfo', mode = 'scene', scene = preload("res://gui_modules/Exploration/Modules/ExploreFullSlaveInfo.tscn") },
	input_handler.NODE_GAMEMENU : {name = 'gamemenu', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/GameMenuPanel.tscn"), layer = 10 },
	input_handler.NODE_SEX : {name = 'sex_panel', mode = 'scene', scene = preload("res://gui_modules/Interaction/Modules/InteractionMainModule.tscn") },
	input_handler.NODE_DATE : {name = 'date_panel', mode = 'scene', scene = preload("res://gui_modules/Interaction/Modules/date.tscn") },
	input_handler.NODE_TUTORIAL_PANEL : {name = 'tutorial_panel', mode = 'scene', scene = preload("res://gui_modules/Mansion/Modules/Tutorial.tscn") },
	input_handler.NODE_ARENA : {name = 'arena', mode = 'scene', scene = preload("res://gui_modules/arena/arena.tscn"), calls = 'open'},
	input_handler.NODE_HARD_TUTORIAL_PANEL : {name = 'hard_tutorial_panel', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/hard_tutorial_panel.tscn")},
	input_handler.NODE_HARD_TUTORIAL_LIST : {name = 'hard_tutorial_list', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/hard_tutorial_list.tscn")},
	input_handler.NODE_ACHI_UNLOCK : {name = 'achi_unlock', mode = 'scene', scene = preload("res://gui_modules/achievements/unlock.tscn")},#calls = 'open'
	input_handler.NODE_NUMBERSELECT : {name = 'number_select', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/NumberSelectPanel.tscn"), calls = 'open'},
	#over the game menu (10), under the questions (15): it may open in the middle of anything
	input_handler.NODE_TRAIT_REPLACE : {name = 'trait_replace', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/TraitReplacePanel.tscn"), layer = 14},
	input_handler.NODE_TRAIT_TRANSFER : {name = 'trait_transfer', mode = 'scene', scene = preload("res://gui_modules/Universal/Modules/TraitTransferPanel.tscn")},
	input_handler.NODE_STARTING_TRAITS : {name = 'starting_traits', mode = 'scene', scene = preload("res://gui_modules/CharacterCreation/StartingTraitsPanel.tscn")},
	#Animations
	input_handler.ANIM_TASK_AQUARED : {name = 'ANIMTaskAquared', mode = 'scene', scene = preload("res://gui_modules/Animations/Animation_task_aquired.tscn") },
	input_handler.ANIM_BATTLE_START : {name = 'ANIMBattleStart', mode = 'scene', scene = preload("res://gui_modules/Animations/Animation_battle_start.tscn") },
	input_handler.ANIM_BATTLE_DEFEAT : {name = 'ANIMBattleDefeat', mode = 'scene', scene = preload("res://gui_modules/Animations/Animation_defeated.tscn") },
	input_handler.ANIM_BATTLE_RUNAWAY : {name = 'ANIMBattleRunaway', mode = 'scene', scene = preload("res://gui_modules/Animations/Animation_runaway.tscn") },
	#On its own CanvasLayer: the body rites panel plays it from the mansion view's Overlay (layer 3), which
	#would otherwise cover it. Still under the game menu (10) and alerts (15).
	input_handler.ANIM_CLASS_ACHIEVED : {name = 'ANIMClassAchieved', mode = 'scene', scene = preload("res://gui_modules/Animations/Animation_class_achieved.tscn"), layer = 5 },
	input_handler.ANIM_CLASS_UNLOCKED : {name = 'ANIMTaskAquared', mode = 'scene', scene = preload("res://gui_modules/Animations/Animation_class_unlocked.tscn") },
	input_handler.ANIM_TASK_COMPLETED : {name = 'ANIMTaskCompleted', mode = 'scene', scene = preload("res://gui_modules/Animations/Animation_task_completed.tscn") },
	input_handler.ANIM_LOOT : {name = 'ANIMLoot', mode = 'scene', scene = preload("res://gui_modules/Animations/Animation_loot.tscn") },
	input_handler.ANIM_SKILL_UNLOCKED : {name = 'ANIMSkillUnlocked', mode = 'scene', scene = preload("res://gui_modules/Animations/Animation_ability_unlocked.tscn") },
	input_handler.ANIM_MASTER_POINT: {name = 'ANIMMasterPoint', mode = 'scene', scene = preload("res://gui_modules/Animations/Animation_master_point.tscn") },
	input_handler.ANIM_ITEM_FLIGHT: {name = 'ANIMItemFlight', mode = 'node', node = preload("res://src/core/item_flight.gd") },
	input_handler.ANIM_FACTOR_UPGRADE: {name = 'ANIMFactorUpgrade', mode = 'scene', scene = preload("res://gui_modules/Animations/Animation_factor_upgrade.tscn") },
}


var singletones = ['descriptions','custom_effects', "core_animations", "world_gen", "custom_text", "gallery", "event_validator", "effect_validator", 'rnd_main', "char_events", "slave_quests", "expeditions"]
#singletones
var descriptions
var custom_effects
var core_animations
var world_gen
var custom_text
var gallery
var event_validator
var effect_validator
var rnd_main
var char_events
var slave_quests
var expeditions

var gamestate = ['game_globals', 'game_party', 'game_progress', 'game_res', 'game_world']
#gamestate
var game_globals
var game_party
var game_progress
var game_res
var game_world

func load_scripts():
	for s in scriptdict:
		scriptdict[s] = load(scriptdict[s])

func recreate_singletons():
	for n in get_children():
		remove_child(n)
		n.free()
	for s in singletones:
		set(s, scriptdict[s].new())
		add_child(get(s))

func revert_gamestate():
	input_handler.clear_portrait_cache()
	characters_pool.cleanup(true)
	for s in gamestate:
		set(s, scriptdict[s].new())
	input_handler.connect("EnemyKilled", game_world, "quest_kill_receiver")
	Traitdata.refresh_story_names()
